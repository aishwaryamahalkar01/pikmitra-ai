import shutil
from pathlib import Path

SRC = Path("data/plantvillage")
DST = Path("data/all")
DST.mkdir(parents=True, exist_ok=True)

def clean(name):
    if name.startswith("Pepper__bell___"):
        return "Pepper___" + name[len("Pepper__bell___"):]
    if name.startswith("Potato___"):
        return name
    if name.startswith("Tomato__Tomato_"):
        rest = name[len("Tomato__Tomato_"):]
        return "Tomato___" + rest.replace("YellowLeaf__Curl_Virus", "Yellow_Leaf_Curl_Virus")
    if name.startswith("Tomato__"):
        return "Tomato___" + name[len("Tomato__"):]
    if name.startswith("Tomato_"):
        return "Tomato___" + name[len("Tomato_"):]
    return None

for folder in sorted(SRC.iterdir()):
    if not folder.is_dir():
        continue
    new_name = clean(folder.name)
    if new_name is None:
        print("skipped:", folder.name)
        continue
    target = DST / new_name
    if target.exists():
        print("already exists, skipped:", new_name)
        continue
    shutil.copytree(folder, target)
    count = len(list(target.iterdir()))
    print(f"{new_name}: {count} images")
