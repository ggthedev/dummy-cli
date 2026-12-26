#!/usr/bin/env python3
"""Lists what is missing for accessibility in storyboard and xib files. Never changes them.

Usage: accessibility.py [folder ...]      (make accessibility)

It reads every .storyboard and .xib file and writes two files in docs/misc:
  accessibility.json   every element, with its label and name now and as proposed
  ACCESSIBILITY.md     the same as a checklist, to fill in by hand in Xcode
The proposals in the JSON file are kept when it runs again. The proposal "-" means
that the element is only decoration and gets neither. Entries with "source": "code"
are written by an AI tool for screens made in code, and are kept as they are.
"""
import json
import os
import sys
import xml.etree.ElementTree as ET

JSON_FILE, LIST_FILE = "docs/misc/accessibility.json", "docs/misc/ACCESSIBILITY.md"
SKIP = {".git", ".build", "build", "Pods", "Carthage", "DerivedData", "node_modules"}
CONTROLS = set("""button textField secureTextField searchField searchBar tokenField comboBox popUpButton
    textView switch slider segmentedControl stepper datePicker pickerView colorWell pageControl tableView
    outlineView collectionView browser pathControl levelIndicator ruleEditor barButtonItem tabBarItem
    toolbarItem menuItem webView wkWebView mapView""".split())
SHOWN = {"imageView", "progressView", "progressIndicator", "activityIndicatorView"}
FIELDS = {"textField", "secureTextField", "searchField", "searchBar", "tokenField", "comboBox", "textView"}


def words(element, mac):
    """Returns the text and the picture that people see on an element."""
    text = image = ""
    parts = [element] + [c for c in element if c.tag.endswith("Cell") and c.get("key") == "cell"]
    parts += [c for c in element if c.tag in ("state", "buttonConfiguration")]
    for part in parts:
        text = text or part.get("title") or part.get("text") or part.get("label") or ""
        image = image or part.get("image") or part.get("catalog") or ""
        for child in part:
            if child.get("key") in ("title", "text") and child.tag in ("string", "mutableString"):
                text = text or (child.text or "")
    if mac and element.tag == "button" and image and any(p.get("imagePosition") == "only" for p in parts):
        text = ""  # the title is there, but nobody sees it
    return text.strip(), image


def screens(root):
    """Yields (name of the screen, its top element) for a storyboard or a xib."""
    scenes = root.findall("./scenes/scene")
    if not scenes:
        owner = root.find("./objects/*[@userLabel=\"File's Owner\"]")
        yield (owner.get("customClass") if owner is not None else "") or "", root
    for scene in scenes:
        top = scene.find("./objects/*[@sceneMemberID='viewController']")
        top = top if top is not None else scene
        yield top.get("customClass") or top.get("storyboardIdentifier") or top.get("title") or top.tag, scene


def scan(path):
    """Returns one entry for every element in the file that needs a label or a name."""
    root = ET.parse(path).getroot()
    mac = "CocoaTouch" not in root.get("type", "")
    outlets = {o.get("destination"): o.get("property") for o in root.iter("outlet")}
    entries = []
    for screen, top in screens(root):
        for e in top.iter():
            kind, own, outlet = e.tag, e.get("customClass"), outlets.get(e.get("id"))
            text, image = words(e, mac)
            fixed = kind == "label" or (mac and kind == "textField" and
                                        not any(c.get("editable") == "YES" for c in e))
            home_made = own and kind in ("view", "customView", "control")
            if not e.get("id") or not (kind in CONTROLS | SHOWN or fixed or home_made):
                continue
            if (fixed and not outlet) or (kind == "menuItem" and (text or e.get("isSeparatorItem"))):
                continue  # a text that never changes is read as it is; menus are found by their text
            a = next((c for c in e if c.tag == "accessibility"), None)
            a = a if a is not None else {}
            hidden = any(b.get("key") == "isElement" and b.get("value") == "NO" for b in a)
            has_label = a.get("description" if mac else "label") or ""
            entries.append({
                "file": path, "screen": screen or os.path.splitext(os.path.basename(path))[0], "platform": "mac" if mac else "ios", "source": "xcode",
                "object_id": e.get("id"), "kind": own or kind, "shows": text or (image and f"picture {image}"),
                "used_as": ", ".join(filter(None, [outlet] + [x.get("selector") for x in e.findall("./connections/action")])),
                "hidden": hidden, "needs_label": not hidden and not fixed and (kind in FIELDS or not text),
                "label": {"now": has_label, "proposed": ""},
                "name": {"now": a.get("identifier") or "", "proposed": ""}})
    return entries


def state(entry, what):
    """Returns done, differs or missing for the label or the name of an entry."""
    now, proposed = entry[what]["now"], entry[what]["proposed"]
    if proposed == "-":
        if now:
            return "differs"
        return "missing" if what == "label" and entry["platform"] == "ios" and not entry.get("hidden") else "done"
    if what == "label" and not entry["needs_label"] and not proposed:
        return "done"
    if now and (not proposed or now == proposed):
        return "done"
    return "differs" if now else "missing"


def checklist(entries):
    """Returns the Markdown checklist, one table for each screen."""
    out = ["# Accessibility: to fill in by hand", "",
           "Made by `make accessibility`. Run it again after a change; it ticks off what is done. Don't edit this file.", "",
           "In Xcode, open the file and select the element. Then open the Identity inspector (Option-Command-4) and look for "
           "**Accessibility**. The Object ID is there too, under Document.", "",
           "- **iPhone and iPad:** fill in Label and Identifier.",
           "- **Mac:** fill in Description, which is the label, and Identifier.", ""]
    marks = {"done": "✓", "differs": "**differs:** ", "missing": ""}
    last = None
    for e in entries:
        states = {w: state(e, w) for w in ("label", "name")}
        head = f"{e['file']}: {e['screen']}"
        if head != last:
            out += ["", f"## {head}", "", "| Done | Element | Shows | Used as | Object ID | Label | Identifier |",
                    "|---|---|---|---|---|---|---|"]
            last = head
        cells = []
        for w in ("label", "name"):
            now, proposed = e[w]["now"], e[w]["proposed"]
            if proposed == "-":
                todo = "untick Enabled" if states[w] == "missing" else f"remove `{now}`" if now else ""
                cells.append(f"decoration{': ' + todo if todo else ''}")
            elif w == "label" and not e["needs_label"] and not proposed and not now:
                cells.append("not needed")
            elif states[w] == "done":
                cells.append(f"✓ {now}")
            elif states[w] == "differs":
                cells.append(f"**differs:** is `{now}`, proposed `{proposed}`")
            else:
                cells.append(f"`{proposed}`" if proposed else "*no proposal yet*")
        row = ["✓" if set(states.values()) == {"done"} else " ", e["kind"], e["shows"], e["used_as"], e.get("object_id") or e.get("line", "")]
        out.append("| " + " | ".join(str(c).replace("|", "\\|").replace("\n", " ") for c in row + cells) + " |")
    return "\n".join(out) + "\n"


def main():
    """Reads the files, keeps earlier proposals, and writes both lists."""
    old = json.load(open(JSON_FILE, encoding="utf-8")) if os.path.exists(JSON_FILE) else []
    kept = {(e["file"], e.get("object_id")): e for e in old if e["source"] == "xcode"}
    entries = []
    for folder in sys.argv[1:] or ["."]:
        for base, folders, files in os.walk(folder):
            folders[:] = sorted(f for f in folders if f not in SKIP)
            for file in sorted(files):
                if file.endswith((".storyboard", ".xib")):
                    path = os.path.relpath(os.path.join(base, file))
                    try:
                        entries += scan(path)
                    except ET.ParseError as error:
                        sys.exit(f"Stopped: {path} can't be read: {error}")
    for e in entries:
        before = kept.get((e["file"], e["object_id"]))
        for w in ("label", "name") if before else ():
            e[w]["proposed"] = before[w]["proposed"]
    entries += [e for e in old if e["source"] == "code"]
    if not entries:
        print("No storyboard or xib files here, so there is nothing to list.")
        return
    os.makedirs(os.path.dirname(JSON_FILE), exist_ok=True)
    with open(JSON_FILE, "w", encoding="utf-8") as f:
        json.dump(entries, f, indent=2, ensure_ascii=False)
        f.write("\n")
    with open(LIST_FILE, "w", encoding="utf-8") as f:
        f.write(checklist(entries))
    done = sum(state(e, "label") == state(e, "name") == "done" for e in entries)
    differs = sum("differs" in (state(e, "label"), state(e, "name")) for e in entries)
    blank = sum(state(e, w) == "missing" and not e[w]["proposed"] for e in entries for w in ("label", "name"))
    print(f"{len(entries)} elements. Done: {done}. Different from the proposal: {differs}. To do: {len(entries) - done - differs}.")
    if blank:
        print(f"{blank} labels or names have no proposal yet. An AI tool fills them in, following the accessibility skill.")
    names = [(e["file"], e["screen"], e["name"]["proposed"] or e["name"]["now"]) for e in entries]
    for file, screen, name in sorted({n for n in names if n[2] not in ("", "-") and names.count(n) > 1}):
        print(f"Used more than once on {screen} in {file}: {name}")
    print(f"The checklist is in {LIST_FILE}.")


if __name__ == "__main__":
    main()
