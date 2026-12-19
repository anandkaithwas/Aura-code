#!/usr/bin/env python3
"""Puts the Aura-Code name on the texts people see in AntiGem's source. Used by .github/workflows/antigem-sync.yml.

Only visible texts change: package names, markers in saved files, User-Agents, the mini app SDK (AntiGem.storage, …) and
the names of AntiGem's own projects (its PC extension, plugin and pet repositories, donations) stay. Running it twice
changes nothing more.

Usage:
  rebrand.py tree                     rename in the whole checkout
  rebrand.py merge <base> <ours> <theirs> <path>
                                      git merge driver: renames AntiGem's two sides first, so a text that differs only
                                      by the name is no conflict
  rebrand.py check                    fails when the name, icon or update source of Aura-Code is missing
"""
import os
import re
import subprocess
import sys

NAME = "Aura-Code"
KT = "app/src/main/java/ai/antigem/"

# texts that mean AntiGem's own products and sources, or code
KEEP = re.compile("|".join([
    r"AntiGem (?:in|for) VS Code", r"AntiGem on the PC", r"VS Code and AntiGem", r"VS Code › AntiGem", r"VS Code with AntiGem",
    r"AntiGem's (?:own )?(?:Termux:(?:API|X11)|build)", r"AntiGem's prebuilt", r"AntiGem Ubuntu \(prebuilt\)", r"AntiGem prebuilt",
    r"AntiGem Rootfs", r"AntiGem rootfs", r"AntiGem's GitHub release", r"AntiGem plugins repository", r"AntiGem Pets",
    r"AntiGem-v", r"AntiGem certificate", r"AntiGem Network Interceptor", r"AntiGem\.\w", r"AntiGem\.\*", r"AntiGem[A-Z]\w*",
    r"antiGemini", r"AntiGem/\$\{BuildConfig", r"antiGem[-/_]\w+", r"AntiGem-Chroot", r"AntiGem repository", r"Based on AntiGem",
    r"AntiGem v\{",
]))
WORD = re.compile(r"[aA]ntiGem(?![A-Za-z0-9_])")
LITERAL = re.compile(r'"(?:[^"\\\n]|\\.)*"')
# code lines whose texts are not for people, or must stay the same for saved data and servers
SKIP = re.compile(
    r"TAG\b.*=|Log\.[a-z]+\(|User-Agent|newWakeLock|serviceName|X-AntiGem|[Ww]ritten by AntiGem|MARKER = |MediaSession\("
    r'|from: \\?"AntiGem|X-Title|github\.com/antigem|sdcard/antiGem|userAgent')
# files whose long texts (prompts, guides) are renamed on every line, not only inside "…"
WHOLE = {KT + "data/jarvis/JarvisAppGuide.kt", KT + "data/jarvis/JarvisSkill.kt", KT + "data/remote/CustomSlashCommands.kt",
         KT + "data/egm/EgmManager.kt"}
GO = {"agy_ide_bridge/pkg/hub/webproxy.go", "agy_ide_bridge/pkg/dsh/plugins.go"}


def ren(text):
    held = []

    def hold(m):
        held.append(m.group(0))
        return "\0%d\0" % (len(held) - 1)

    return re.sub("\0(\\d+)\0", lambda m: held[int(m.group(1))], WORD.sub(NAME, KEEP.sub(hold, text)))


def literals(line):
    return LITERAL.sub(lambda m: ren(m.group(0)), line)


def kotlin(path, line):
    line = line.replace('"AntiTerm"', '"AuraTerm"')
    code = line.strip()
    if "ntiGem" not in line or code.startswith(("//", "*", "/*", "|#", "|//")) or SKIP.search(line):
        return line
    if path in WHOLE or re.match(r'\s*\|.*echo "', line) or "# AntiGem Local Linux" in line:
        return ren(line)
    return literals(line)


def english(line):
    m = re.match(r'(\s*"([^"]+)": )(".*)$', line, re.S)
    # donations go to AntiGem's maintainer
    if not m or m.group(2).startswith("donate.") or m.group(2) == "settings.dialog.donateSubtitle":
        return line
    return m.group(1) + ren(m.group(3))


def rebrand(path, text):
    """[text] of the file at [path] (relative to the repository) with Aura-Code's name."""
    if "ntiGem" not in text and "AntiTerm" not in text:
        return text
    if path == "app/src/main/assets/i18n/en.json":
        line = english
    elif re.fullmatch(r"app/src/(main|debug|beta)/res/values/strings\.xml", path):
        return ren(text).replace(">AntiTerm<", ">AuraTerm<")
    elif path == "app/src/main/AndroidManifest.xml":
        line = lambda l: l.replace('android:label="AntiGem', 'android:label="' + NAME)
    elif path.startswith((KT, "app/src/test/java/")) and path.endswith(".kt"):
        line = lambda l: kotlin(path, l)
    elif path in GO:
        line = lambda l: l if l.strip().startswith("//") else literals(l)
    elif path == "agy_ide_bridge/pkg/dsh/dsh_test.go":
        line = lambda l: l.replace('fmt.Sprint(out["error"]), "AntiGem")', 'fmt.Sprint(out["error"]), "%s")' % NAME)
    elif path == "scripts/build_all_apks.sh":
        line = lambda l: l.replace("/AntiGem-v", "/%s-v" % NAME)
    else:
        return text
    return "\n".join(line(l) for l in text.split("\n"))


def read(path):
    with open(path, encoding="utf-8", newline="") as f:
        return f.read()


def write(path, text):
    with open(path, "w", encoding="utf-8", newline="") as f:
        f.write(text)


def tree():
    changed = 0
    for path in subprocess.check_output(["git", "ls-files", "-z", "app/src", "agy_ide_bridge/pkg", "scripts"], text=True).split("\0"):
        if not path.endswith((".kt", ".json", ".xml", ".go", ".sh")) or os.path.islink(path) or not os.path.isfile(path):
            continue
        old = read(path)
        new = rebrand(path, old)
        if new != old:
            write(path, new)
            changed += 1
            print("renamed in", path)
    print(changed, "files changed")


def merge(base, ours, theirs, path):
    for f in (base, theirs):
        try:
            write(f, rebrand(path, read(f)))
        except UnicodeDecodeError:
            pass
    return subprocess.run(["git", "merge-file", "-L", NAME, "-L", "base", "-L", "AntiGem", ours, base, theirs]).returncode


def check():
    wrong = []
    for path, text in {
        "app/src/main/res/values/strings.xml": '<string name="app_name">Aura-Code</string>',
        "app/src/debug/res/values/strings.xml": '<string name="app_name">Aura-Code Dev</string>',
        "app/src/beta/res/values/strings.xml": '<string name="app_name">Aura-Code Beta</string>',
        "app/src/main/res/drawable/splash_background.xml": "@drawable/splash_logo",
        "app/src/main/res/values/themes.xml": "@drawable/splash_logo",
        KT + "data/updater/AppUpdateManager.kt": "if (!AuraCodeReleases.isOwn(downloadUrl)) return",
        KT + "ui/settings/SettingsDialog.kt": "L.settings.dialog.basedOnAntigem",
        "scripts/build_all_apks.sh": "/Aura-Code-v",
    }.items():
        if not os.path.isfile(path) or text not in read(path):
            wrong.append("%s: no %s" % (path, text))
    for path in ("app/src/main/res/drawable-xxxhdpi/ic_launcher_foreground.png", "app/src/main/res/drawable-nodpi/splash_logo.webp"):
        if not os.path.isfile(path):
            wrong.append("%s is missing" % path)
    if os.path.exists("app/src/main/res/drawable/ic_launcher_foreground.xml"):
        wrong.append("AntiGem's ic_launcher_foreground.xml is back")
    updater = KT + "data/updater/AppUpdateManager.kt"
    if os.path.isfile(updater) and "antigem/antigem/releases/download" in read(updater):
        wrong.append("the updater downloads AntiGem's APKs")
    if wrong:
        sys.exit("Not Aura-Code any more:\n  " + "\n  ".join(wrong))
    print("The name, icon and update source are Aura-Code's")


if __name__ == "__main__":
    args = sys.argv[1:]
    if args == ["tree"]:
        tree()
    elif args == ["check"]:
        check()
    elif len(args) == 5 and args[0] == "merge":
        sys.exit(merge(*args[1:]))
    else:
        sys.exit(__doc__)
