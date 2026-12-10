#!/usr/bin/env python3
"""Minimaler Linux Config Installer mit TUI-Auswahl (Python 3.11+)."""

import curses, getpass, os, re, shutil, subprocess, sys, tomllib
from pathlib import Path

def bdelta(s: str) -> int:
    s = re.sub(r'"[^"]*"|\x27[^\x27]*\x27|#.*', "", s)
    return sum(1 for c in s if c in "[{(") - sum(1 for c in s if c in "]})")

def block_key(line: str) -> str:
    t = line.strip()
    return t.split("=", 1)[0].strip() if "=" in t else t

def parse_blocks(content: str) -> list[tuple[str, str, list[str]]]:
    lines, blocks, sec, i = content.splitlines(), [], "", 0
    while i < len(lines):
        t = lines[i].strip()
        if not t or t.startswith("#"):
            i += 1
            continue
        if m := re.match(r"^\[([^\]]+)\]$", t):
            sec = m.group(1).strip()
            i += 1
            continue
        key = block_key(lines[i])
        blk, d, i = [lines[i]], bdelta(lines[i]), i + 1
        while i < len(lines):
            nxt = lines[i]
            nt = nxt.strip()
            if d > 0 or (nxt[:1] in (" ", "\t")):
                blk.append(nxt)
                d += bdelta(nxt)
                i += 1
            elif len(blk) > 1 and nt in ("end", "}", "]", ")"):
                blk.append(nxt)
                i += 1
                break
            else:
                break
        blocks.append((sec, key, blk))
    return blocks

def find_span(lines: list[str], start: int, end: int, key: str, is_assign: bool):
    ek = re.escape(key)
    pat_act = rf"^{ek}\s*=.*$" if is_assign else rf"^{ek}$"
    pat_com = rf"^#+\s*{ek}\s*=.*$" if is_assign else rf"^#+\s*{ek}$"
    com, i = None, start
    while i < end:
        t = lines[i].strip()
        act = bool(re.match(pat_act, t))
        cmm = not act and bool(re.match(pat_com, t))
        if act or cmm:
            d = bdelta(re.sub(r"^#+\s*", "", t) if cmm else t)
            e = i
            while e + 1 < end:
                nxt = re.sub(r"^#+\s*", "", lines[e + 1].strip()) if cmm else lines[e + 1]
                nt = nxt.strip()
                if d > 0 or (lines[e + 1][:1] in (" ", "\t")):
                    e += 1
                    d += bdelta(nxt)
                elif e > i and nt in ("end", "}", "]", ")"):
                    e += 1
                    break
                else:
                    break
            if act:
                return (i, e), com
            com = com or (i, e)
            i = e + 1
            continue
        i += 1
    return None, com

def patch_text(original: str | None, content: str) -> str:
    if original is None:
        return content.rstrip("\n") + ("\n" if content.strip() else "")
    lines = original.splitlines()
    for sec, key, blk in parse_blocks(content):
        s_idx, s_end = -1, len(lines)
        if sec:
            ml = 0
            for idx, ln in enumerate(lines):
                if ml > 0:
                    ml += bdelta(ln)
                    continue
                if m := re.match(r"^(?:#+\s*)?\[([^\]]+)\]$", ln.strip()):
                    if s_idx != -1:
                        s_end = idx
                        break
                    if m.group(1).strip() == sec:
                        s_idx, lines[idx] = idx, f"[{sec}]"
                else:
                    ml = max(0, bdelta(ln))

        start = s_idx + 1 if (sec and s_idx != -1) else (len(lines) if sec else 0)
        end = s_end if sec else len(lines)
        act, com = find_span(lines, start, end, key, "=" in blk[0])

        if act:
            s, e = act
            if lines[s : e + 1] != blk:
                lines[s : e + 1] = blk
                print(f"  [UPD] {key}")
            else:
                print(f"  [OK]  {key}")
        elif com:
            s, e = com
            lines[s : e + 1] = blk
            print(f"  [ACT] {key}")
        elif sec and s_idx == -1:
            if lines and lines[-1].strip():
                lines.append("")
            lines.extend([f"[{sec}]", *blk])
            print(f"  [NEW] [{sec}] {key}")
        else:
            ins = end
            while ins > start and not lines[ins - 1].strip():
                ins -= 1
            lines[ins:ins] = blk
            print(f"  [NEW] {key}")
    return "\n".join(lines) + ("\n" if lines else "")

def tui_select(stdscr, names: list[str]) -> list[str]:
    curses.curs_set(0)
    sel, idx = [True] * len(names), 0
    while True:
        stdscr.clear()
        h, w = stdscr.getmaxyx()
        stdscr.addnstr(0, 0, "Configs (Space: [x], a: Alle, Enter: OK, q: Abbruch)", w - 1)
        for i, name in enumerate(names):
            if i + 2 >= h:
                break
            attr = curses.A_REVERSE if i == idx else curses.A_NORMAL
            stdscr.addnstr(i + 2, 2, f"{'[x]' if sel[i] else '[ ]'} {name}", w - 3, attr)
        k = stdscr.getch()
        if k in (curses.KEY_UP, ord("k")) and idx > 0:
            idx -= 1
        elif k in (curses.KEY_DOWN, ord("j")) and idx < len(names) - 1:
            idx += 1
        elif k == ord(" "):
            sel[idx] = not sel[idx]
        elif k == ord("a"):
            sel = [not all(sel)] * len(names)
        elif k in (10, 13, curses.KEY_ENTER):
            return [n for n, s in zip(names, sel) if s]
        elif k in (27, ord("q")):
            return []

def write_file(target: Path, text: str, pw: str | None) -> str | None:
    need_sudo = str(target).startswith("/etc") or (target.exists() and not os.access(target, os.W_OK))
    if not need_sudo or os.geteuid() == 0:
        target.parent.mkdir(parents=True, exist_ok=True)
        if target.exists():
            shutil.copy2(target, f"{target}.bak")
        target.write_text(text, encoding="utf-8")
        return pw
    if pw is None:
        pw = getpass.getpass(f"[sudo] Root-Passwort für {target}: ")
    inp = f"{pw}\n"
    subprocess.run(["sudo", "-S", "mkdir", "-p", str(target.parent)], input=inp, text=True, check=True)
    if target.exists():
        subprocess.run(["sudo", "-S", "cp", "-p", str(target), f"{target}.bak"], input=inp, text=True, check=True)
    subprocess.run(["sudo", "-S", "tee", str(target)], input=inp + text, text=True, stdout=subprocess.DEVNULL, check=True)
    return pw

def main() -> None:
    spec = Path("configs.toml")
    if not spec.exists():
        spec = Path(__file__).with_name("configs.toml")
    if not spec.exists():
        print("Fehler: 'configs.toml' nicht gefunden.", file=sys.stderr)
        sys.exit(1)

    data = tomllib.loads(spec.read_text(encoding="utf-8"))
    names = [k for k, v in data.items() if isinstance(v, dict) and "path" in v]
    chosen = curses.wrapper(tui_select, names) if names else []
    pw: str | None = None
    for name in chosen:
        target = Path(os.path.expanduser(data[name]["path"]))
        print(f"\n==> {name}")
        orig = target.read_text(encoding="utf-8") if target.exists() else None
        patched = patch_text(orig, data[name].get("content", ""))
        if orig != patched:
            pw = write_file(target, patched, pw)
            print(f"  [DONE] {target}")

if __name__ == "__main__":
    main()
