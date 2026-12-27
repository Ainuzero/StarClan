#!/usr/bin/env python3
"""gen_phase04_data.py: lengkapi data/interactables.json, data/loc/{id,en}.json
dan data/asset_catalog.json untuk Fase 04 (10 ruangan + aset baru).

Idempoten: baris interactable & aset yang sudah ada tidak diduplikasi.
"""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data"
PROP_DIR = ROOT / "assets" / "art" / "props" / "ship"

# ------------------------------------------------------------------ interactables
# (id, room, action, suffix_prompt, suffix_examine)
INTERACTABLES: list[tuple[str, str, str, str, str]] = [
    # kokpit & ruang_tengah (Phase 03 - dipertahankan)
    ("konsol_navigasi", "kokpit", "navigasi", "navigasi", "navigasi"),
    ("konsol_radar", "kokpit", "radar", "radar", "radar"),
    ("konsol_status", "kokpit", "status_kapal", "status_kapal", "status_kapal"),
    ("kursi_pilot", "kokpit", "duduk_pilot", "duduk_pilot", "duduk_pilot"),
    ("jendela_kokpit", "kokpit", "pandang_luar", "pandang_luar", "pandang_luar"),
    ("sofa", "ruang_tengah", "duduk", "duduk", "duduk"),
    ("papan_misi", "ruang_tengah", "papan_misi", "papan_misi", "papan_misi"),
    ("konsol_hiburan", "ruang_tengah", "hiburan", "hiburan", "hiburan"),
    # ruang_meeting
    ("meja_holo", "ruang_meeting", "rapat_kru", "rapat_kru", "rapat_kru"),
    ("layar_diplomasi", "ruang_meeting", "diplomasi", "diplomasi", "diplomasi"),
    ("layar_armada", "ruang_meeting", "manajemen_armada", "manajemen_armada", "manajemen_armada"),
    ("layar_kebijakan", "ruang_meeting", "kebijakan_planet", "kebijakan_planet", "kebijakan_planet"),
    ("layar_perang", "ruang_meeting", "strategi_perang", "strategi_perang", "strategi_perang"),
    # pentri
    ("kompor", "pentri", "masak", "masak", "masak"),
    ("kulkas", "pentri", "kulkas", "kulkas", "kulkas"),
    ("meja_makan", "pentri", "makan", "makan", "makan"),
    ("rak_bumbu", "pentri", "rak_bumbu", "rak_bumbu", "rak_bumbu"),
    ("tanaman_hidro", "pentri", "tanaman_hidro", "tanaman_hidro", "tanaman_hidro"),
    # kamar_ryu
    ("kasur_ryu", "kamar_ryu", "tidur", "tidur", "tidur"),
    ("kasur_tamu", "kamar_ryu", "tidur", "tidur", "tidur"),
    ("lemari_ryu", "kamar_ryu", "lemari", "lemari", "lemari"),
    ("meja_jurnal", "kamar_ryu", "jurnal", "jurnal", "jurnal"),
    ("jendela_kamar", "kamar_ryu", "pandang_luar", "pandang_kamar", "pandang_kamar"),
    # kamar_mandi_ryu
    ("shower_ryu", "kamar_mandi_ryu", "mandi", "mandi", "mandi"),
    ("wastafel_ryu", "kamar_mandi_ryu", "cuci_wajah", "cuci_wajah", "cuci_wajah"),
    ("cermin_ryu", "kamar_mandi_ryu", "cermin", "cermin", "cermin"),
    # kamar_kru
    ("bed_1", "kamar_kru", "kamar_kru", "kamar_kru", "kamar_kru"),
    ("bed_2", "kamar_kru", "kamar_kru", "kamar_kru", "kamar_kru"),
    ("lemari_kru", "kamar_kru", "lemari", "lemari", "lemari"),
    ("meja_kru", "kamar_kru", "santai", "santai_meja", "santai_meja"),
    ("rak_foto", "kamar_kru", "rak_foto", "rak_foto", "rak_foto"),
    # kamar_mandi_kru
    ("shower_kru", "kamar_mandi_kru", "mandi", "mandi", "mandi"),
    ("wastafel_kru", "kamar_mandi_kru", "mandi", "mandi", "mandi"),
    # storage
    ("konsol_kargo", "storage", "kargo", "kargo", "kargo"),
    ("rak_storage", "storage", "rak", "rak", "rak"),
    # ruang_mesin
    ("inti_daya", "ruang_mesin", "inti_daya", "inti_daya", "inti_daya"),
    ("panel_fuel", "ruang_mesin", "perawatan_fuel", "perawatan_fuel", "perawatan_fuel"),
    ("panel_oxygen", "ruang_mesin", "perawatan_oksigen", "perawatan_oksigen", "perawatan_oksigen"),
    ("panel_hull", "ruang_mesin", "perawatan_lambung", "perawatan_lambang", "perawatan_lambung"),
    ("bangku_kerja", "ruang_mesin", "crafting_teknis", "crafting_teknis", "crafting_teknis"),
    ("bangku_upgrade", "ruang_mesin", "upgrade_kapal", "upgrade_kapal", "upgrade_kapal"),
]

# ------------------------------------------------------------------ teks Loc
PROMPT_ID: dict[str, str] = {
    "navigasi": "Navigasi",
    "radar": "Radar",
    "status_kapal": "Status Kapal",
    "duduk_pilot": "Duduk di Kursi Pilot",
    "pandang_luar": "Pandang Luar",
    "duduk": "Duduk di Sofa",
    "papan_misi": "Lihat Papan Misi",
    "hiburan": "Konsol Hiburan",
    "rapat_kru": "Rapat Kru",
    "diplomasi": "Layar Diplomasi",
    "manajemen_armada": "Kelola Armada",
    "kebijakan_planet": "Kebijakan Planet",
    "strategi_perang": "Strategi Perang",
    "masak": "Masak",
    "kulkas": "Buka Kulkas",
    "makan": "Makan",
    "rak_bumbu": "Cek Bumbu",
    "tanaman_hidro": "Rawat Tanaman",
    "tidur": "Tidur",
    "lemari": "Pakai Lemari",
    "jurnal": "Buka Jurnal",
    "pandang_kamar": "Pandang Luar Kamar",
    "mandi": "Mandi",
    "cuci_wajah": "Cuci Wajah",
    "cermin": "Lihat Cermin",
    "kamar_kru": "Cari Kasur",
    "santai_meja": "Duduk Santai",
    "rak_foto": "Lihat Foto",
    "kargo": "Kelola Kargo",
    "rak": "Cek Rak",
    "inti_daya": "Cek Inti Daya",
    "perawatan_fuel": "Perawat Fuel",
    "perawatan_oksigen": "Perawat Oksigen",
    "perawatan_lambang": "Perawat Lambung",
    "crafting_teknis": "Rakit Komponen",
    "upgrade_kapal": "Upgrade Kapal",
}

PROMPT_EN: dict[str, str] = {
    "navigasi": "Navigation",
    "radar": "Radar",
    "status_kapal": "Ship Status",
    "duduk_pilot": "Sit in Pilot Seat",
    "pandang_luar": "Look Outside",
    "duduk": "Sit on Sofa",
    "papan_misi": "View Mission Board",
    "hiburan": "Entertainment Console",
    "rapat_kru": "Crew Briefing",
    "diplomasi": "Diplomacy Screen",
    "manajemen_armada": "Manage Fleet",
    "kebijakan_planet": "Planet Policy",
    "strategi_perang": "War Strategy",
    "masak": "Cook",
    "kulkas": "Open Fridge",
    "makan": "Eat",
    "rak_bumbu": "Check Spices",
    "tanaman_hidro": "Tend Plants",
    "tidur": "Sleep",
    "lemari": "Use Locker",
    "jurnal": "Open Journal",
    "pandang_kamar": "Look Out Window",
    "mandi": "Shower",
    "cuci_wajah": "Wash Face",
    "cermin": "Look in Mirror",
    "kamar_kru": "Find Bunk",
    "santai_meja": "Sit and Relax",
    "rak_foto": "View Photos",
    "kargo": "Manage Cargo",
    "rak": "Check Rack",
    "inti_daya": "Check Reactor",
    "perawatan_fuel": "Service Fuel",
    "perawatan_oksigen": "Service Oxygen",
    "perawatan_lambang": "Service Hull",
    "crafting_teknis": "Craft Parts",
    "upgrade_kapal": "Upgrade Ship",
}

EXAMINE_ID: dict[str, str] = {
    "navigasi": "Peta bintang danjorol lompat sektor. Semalam semua ini cuma ikon di layar; sekarang satu koordinat berarti satu hari perjalanan.",
    "radar": "Papan radar dengan layar hijau. Semalam radar cuma hiasan; sekarang dia melaporkan benda yang benar-benar mendekat.",
    "status_kapal": "Fuel, Oxygen, Hull. Tiga angka yang dulu cumaODO di game; sekarang kalau nol, kapal ini tidak akan pulang.",
    "duduk_pilot": "Kursi komandan. Semalam Ryu cuma tokoh tanpa wajah yang duduk; sekarang pantulannya menatap balik.",
    "pandang_luar": "Jendela lebar ke arah bintang. Di luar sana Saber melayang, dan dia bukan lagidifoto layar.",
    "duduk": "Sofa ruang tengah. Tempat kru ngobrol sebelum giliran mereka berganti; dulu cuma dekorasi.",
    "papan_misi": "Papan misi dengan kontrak dan tanda. Semalam papan kosong; sekarang ada nama yang menunggumu.",
    "hiburan": "Konsol musik dan film. Dulu kru cuma karakter; sekarang mereka Beth menyanyi salah.",
    "rapat_kru": "Meja holo tempat kru berkumpul. Semalam kursi kosong; sekarang keputusan benar-benar mengubah arah kapal.",
    "diplomasi": "Layar peta serapan dunia tetangga. Semalam semua ini tebakan; sekarang setiap kata punya akibat.",
    "manajemen_armada": "Penghitung kapal yang akan mengikuti. Dulu cuma angka; sekarang satu kapal melambat berarti satu crew tertinggal.",
    "kebijakan_planet": "Aturan bagi setiap koloni. Semalam teks; sekarang ada orang yang harus menjaganya.",
    "strategi_perang": "Peta pertempuran berikutnya. Semalam menghancurkan armada dalam tiga menit; sekarang satu kapal bisa tenggelam.",
    "masak": "Kompor yang masih hangat. Semalam tidak ada rasa; sekarang kru mengomplain kalau tidak ada garam.",
    "kulkas": "Kulkas setengah penuh. Dulu kotak Character; sekarang isinya hilang dan ada yang lapar.",
    "makan": "Meja untuk empat orang. Semalam semuanya duduk di sofa yang sama; sekarang membawa piring sendiri.",
    "rak_bumbu": "Rak botol yang tersusun rapi. Beberapa sudah kosong tanpa jejak, persis seperti game yang biasa ia main.",
    "tanaman_hidro": "Tanaman di bawah cahaya ungu. Di game cuma angka naik; di sini daunnya benar-benar bergerak.",
    "tidur": "Kasur sederhana dengan selimut tebal. Kalau ia tidur di sini, besok ia bangun sebagai kapten, bukan karakter.",
    "lemari": "Lemari tempat kru menggantung seragam. Semalam semuanya bisa dipakai dari menu; di sini harus diambil sendiri.",
    "jurnal": "Catatan harian, dengan entri tentang Saber S-STR01. Tulisan terakhir masih menegaskan ini cuma permainan.",
    "pandang_kamar": "Jendela kecil ke arah bintang. Dari sini Saber terlihat persis seperti di game, kecuali sekarang benar-benar bergerak.",
    "mandi": "Pintu shower dengan tekanan air seadanya. Dulu mandi cuma memotong waktu; sekarang kru keluar dengan bau kapal.",
    "cuci_wajah": "Wastafel dan cermin kecil. Membersihkan wajah terasa seperti memuat ulang permainan.",
    "cermin": "Cermin dengan retak tipis. Di dalamnya Ryu yang belum sadar ia sudah bukan karakter.",
    "kamar_kru": "Ranjang kru dengan selimut tipis. Kamar ini milik orang-orang yang belum pernah ada di game.",
    "santai_meja": "Meja kecil tempat kru menulis surat. Dulu ini cuma latar kamar karakter.",
    "rak_foto": "Rak foto kru: wajah yang Ryu kenal dari game, kini punya rutinitas dan tawa yang nyata.",
    "kargo": "Konsol kargo. Semalam peti-peti ini cuma ikon; sekarang isinya bisa benar-benar hilang.",
    "rak": "Rak-rak berat dengan peti bertumpuk. Di game ini cuma baris inventaris; di sini kru memindahkan barang dengan tangan.",
    "inti_daya": "Inti daya berdenyut di balik kaca. Semalam bunyi mesin cuma statis; sekarang terasa sampai ke lantai.",
    "perawatan_fuel": "Tabung fuel yang terus menyusut. Perawatannya kerja manual, seperti mengisi bensin di jalan raya.",
    "perawatan_oksigen": "Panel oksigen memberi tahu siapa yang sudah terlalu lama di ruang mesin.",
    "perawatan_lambang": "Panel lambung menandai retakan halus pada hull Saber. Di game kerusakan cuma angka.",
    "crafting_teknis": "Bangku kerja penuh perkakas. Di game merakit hanya mengklik; di sini kabelnya harus dicek.",
    "upgrade_kapal": "Bangku upgrade tempat Saber bisa dirakit lebih besar. Setiap modul baru selalu berarti ruang yang hilang.",
}

EXAMINE_EN: dict[str, str] = {
    "navigasi": "The star map and sector-jump console. Last night this was only an icon; now one coordinate means a day of travel.",
    "radar": "The radar screen, green and empty. Last night the radar was scenery; now it reports things that really approach.",
    "status_kapal": "Fuel, Oxygen, Hull. Three numbers that used to be text; now if one hits zero, this ship will not come home.",
    "duduk_pilot": "The commander's seat. Last night Ryu was a faceless figure; now the reflection looks back.",
    "pandang_luar": "A wide window toward the stars. Out there Saber drifts, and it is no longer a picture of one.",
    "duduk": "The common-room sofa, where crew talk before their shifts turn. It used to be scenery.",
    "papan_misi": "The mission board with contracts and markers. Last night it was blank; now names are waiting.",
    "hiburan": "Music and film console. The crew used to be characters; now they hum the wrong song.",
    "rapat_kru": "The holo table where crew gather. Last night the chairs were empty; now decisions change the ship's course.",
    "diplomasi": "A screen charting which nearby worlds will be absorbed. Last night all guesswork; now every word has consequences.",
    "manajemen_armada": "A counter of the ships that will follow. It used to be a number; now one ship slowing means one crew left behind.",
    "kebijakan_planet": "Rules for every colony. Last night just text; now someone has to enforce them.",
    "strategi_perang": "A map of the next battle. Last night it wiped out fleets in three minutes; now a single ship can sink.",
    "masak": "The stove, still warm. Last night there was no taste; now crew complain when the salt runs out.",
    "kulkas": "A half-empty fridge. It used to be a character box; now its contents vanish and someone is hungry.",
    "makan": "A table for four. Last night everyone squeezed onto the same sofa; now each of them carries a plate.",
    "rak_bumbu": "Neatly arranged jars. Several are empty with no trace, oddly enough just like the game he used to play.",
    "tanaman_hidro": "Plants under violet light. In the game they were rising numbers; here the leaves actually move.",
    "tidur": "A simple bed under a thick blanket. If he sleeps here, tomorrow he wakes up a captain, not a character.",
    "lemari": "A locker where crew hang uniforms. Last night everything was equippable from a menu; here you take it yourself.",
    "jurnal": "A daily journal with entries about the Saber S-STR01. The last line still insists this is only a game.",
    "pandang_kamar": "A small window toward the stars. From here the Saber looks exactly as it did in the game, except now it moves.",
    "mandi": "A shower door with average water pressure. Bathing used to just cut a timer; now crew come out smelling of ship.",
    "cuci_wajah": "A basin and small mirror. Washing up feels like reloading a save.",
    "cermin": "A mirror with a hairline crack. In it stands Ryu, who has not realised he is no longer a character.",
    "kamar_kru": "A crew bunk with a thin blanket. This room belongs to people who never existed in the game.",
    "santai_meja": "A small desk where crew write letters. Back in the game it was only background scenery.",
    "rak_foto": "The crew photo rack: faces Ryu knows from the game, now with real routines and real laughter.",
    "kargo": "The cargo console. Last night these crates were icons; now their contents can really disappear.",
    "rak": "Heavy racks of stacked crates. In the game this was an inventory row; here crew move cargo by hand.",
    "inti_daya": "The reactor pulsing behind glass. Last night the engine hum was static; now you feel it through the floor.",
    "perawatan_fuel": "Fuel tanks that keep shrinking. Servicing them is manual work, like filling a car on the road.",
    "perawatan_oksigen": "The oxygen panel reports who has been in the engine room too long.",
    "perawatan_lambang": "The hull panel marks hairline cracks in the Saber. In the game, damage was only a number.",
    "crafting_teknis": "A workbench full of tools. In the game, crafting was one click; here the cables must be checked.",
    "upgrade_kapal": "The upgrade bench where Saber can be built larger. Every new module always costs space elsewhere.",
}

# Teks UI umum tambahan (Fase 04)
EXTRA_ID: dict[str, str] = {
    "ui.pause.title": "Game Dijeda",
    "ui.pause.resume": "Lanjut",
    "ui.pause.menu": "Menu Utama",
    "ui.map.title": "Peta Kapal",
    "ui.room.kokpit": "Kokpit",
    "ui.room.ruang_tengah": "Ruang Tengah",
    "ui.room.ruang_meeting": "Ruang Rapat",
    "ui.room.pentri": "Dapur",
    "ui.room.kamar_ryu": "Kamar Ryu",
    "ui.room.kamar_mandi_ryu": "Kamar Mandi Ryu",
    "ui.room.kamar_kru": "Kamar Kru",
    "ui.room.kamar_mandi_kru": "Kamar Mandi Kru",
    "ui.room.storage": "Gudang",
    "ui.room.ruang_mesin": "Ruang Mesin",
}

EXTRA_EN: dict[str, str] = {
    "ui.pause.title": "Game Paused",
    "ui.pause.resume": "Resume",
    "ui.pause.menu": "Main Menu",
    "ui.map.title": "Ship Map",
    "ui.room.kokpit": "Cockpit",
    "ui.room.ruang_tengah": "Common Room",
    "ui.room.ruang_meeting": "Briefing Room",
    "ui.room.pentri": "Galley",
    "ui.room.kamar_ryu": "Ryu's Room",
    "ui.room.kamar_mandi_ryu": "Ryu's Bathroom",
    "ui.room.kamar_kru": "Crew Quarters",
    "ui.room.kamar_mandi_kru": "Crew Bathroom",
    "ui.room.storage": "Storage",
    "ui.room.ruang_mesin": "Engine Room",
}

# Prop yang wajib ada di katalog (nilai nama file -> tags)
REQUIRED_PROPS: list[str] = [
    "bed_a", "bunk_a", "locker_a", "wardrobe", "chair_a", "table_a", "desk_small",
    "nightstand", "rug_a", "photo_rack", "window_small", "window_cockpit", "mirror",
    "console_a", "console_nav", "console_radar", "console_status", "wall_screen",
    "board_mission", "game_console", "cargo_console", "holo_table", "dining_table",
    "table_low", "sofa_a", "podium", "pilot_chair", "stove", "fridge", "spice_rack",
    "reactor", "panel_fuel", "panel_oxygen", "panel_hull", "workbench",
    "upgrade_bench", "pipes_a", "hazard_lamp", "plant_a", "lamp_floor", "crate_a",
    "shelf_a", "shower", "sink",
]


def load_json(path: Path) -> dict:
    if not path.exists():
        return {}
    return json.loads(path.read_text(encoding="utf-8"))


def write_json(path: Path, data: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")


def main() -> int:
    # --- interactables ---
    path = DATA / "interactables.json"
    data = load_json(path)
    rows: list[dict] = data.get("rows", [])
    existing: set[str] = {str(r.get("id", "")) for r in rows}
    added = 0
    for iid, room, action, prompt_key, examine_key in INTERACTABLES:
        if iid in existing:
            continue
        rows.append({
            "id": iid,
            "room": room,
            "action": action,
            "prompt_key": f"ui.interact.{prompt_key}",
            "examine_key": f"ui.examine.{examine_key}",
        })
        existing.add(iid)
        added += 1
    write_json(path, {"rows": rows})
    print(f"OK: data/interactables.json ({len(rows)} baris, +{added} baru)")

    # --- loc ---
    for lang, prompts, examines, extra in (
        ("id", PROMPT_ID, EXAMINE_ID, EXTRA_ID),
        ("en", PROMPT_EN, EXAMINE_EN, EXTRA_EN),
    ):
        loc_path = DATA / "loc" / f"{lang}.json"
        loc = load_json(loc_path)
        for key, value in prompts.items():
            loc[f"ui.interact.{key}"] = value
        for key, value in examines.items():
            loc[f"ui.examine.{key}"] = value
        for key, value in extra.items():
            loc.setdefault(key, value)
        write_json(loc_path, loc)
        print(f"OK: data/loc/{lang}.json ({len(loc)} kunci)")

    # --- asset catalog ---
    cat_path = DATA / "asset_catalog.json"
    cat = load_json(cat_path)
    cat_rows: list[dict] = cat.get("rows", [])
    have: set[str] = {str(r.get("id", "")) for r in cat_rows}
    for name in REQUIRED_PROPS:
        pid = f"prop.ship.{name}"
        if pid in have:
            continue
        src = f"res://assets/art/props/ship/{name}.png"
        if not (ROOT / src.replace("res://", "")).exists():
            print(f"  PERINGATAN: {src} tidak ada, dilewati")
            continue
        cat_rows.append({
            "id": pid,
            "kind": "prop",
            "src": src,
            "pack": "placeholder",
            "preset": "prop",
            "normal": "",
            "emissive": "",
            "tags": ["ship"],
        })
        have.add(pid)
    write_json(cat_path, {"rows": cat_rows})
    print(f"OK: data/asset_catalog.json ({len(cat_rows)} baris)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
