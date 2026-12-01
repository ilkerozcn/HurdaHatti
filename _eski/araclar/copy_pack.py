from pathlib import Path
from zipfile import ZipFile
from struct import unpack

assets = Path("assets/kenney")
assets.mkdir(parents=True, exist_ok=True)
files = {
    "armored": "Unit/scifiUnit_09.png",
    "gunner": "Unit/scifiUnit_03.png",
    "mechanic": "Unit/scifiUnit_28.png",
    "raider": "Unit/scifiUnit_20.png",
    "siege": "Unit/scifiUnit_21.png",
    "reactor": "Structure/scifiStructure_08.png",
}
with ZipFile(".godot/kenney_open.zip") as archive:
    for name, source in files.items():
        data = archive.read("PNG/Default size/" + source)
        (assets / f"{name}.png").write_bytes(data)
        print(name, unpack(">II", data[16:24]))
    license_name = next(name for name in archive.namelist() if name.lower().endswith("license.txt"))
    (assets / "LICENSE.txt").write_bytes(archive.read(license_name))

