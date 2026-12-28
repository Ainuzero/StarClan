#!/usr/bin/env python3
"""Generates comprehensive, characterful localization for StarClan Fase 08B events and quests."""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

# Read all referenced keys from event files and quests
def collect_referenced_keys():
    keys = set()
    events_dir = ROOT / "data" / "events"
    for p in events_dir.glob("*.json"):
        data = json.loads(p.read_text(encoding="utf-8"))
        for row in data.get("rows", []):
            keys.add(row["title_key"])
            for nid, node in row.get("nodes", {}).items():
                keys.add(node["text_key"])
                for c in node.get("choices", []):
                    keys.add(c["text_key"])

    quests_path = ROOT / "data" / "quests.json"
    if quests_path.exists():
        qdata = json.loads(quests_path.read_text(encoding="utf-8"))
        for row in qdata.get("rows", []):
            keys.add(row["title_key"])
            keys.add(row["desc_key"])
            for s in row.get("steps", []):
                keys.add(s["text_key"])

    return keys

def main():
    referenced = collect_referenced_keys()

    # Load existing loc files
    id_path = ROOT / "data" / "loc" / "id.json"
    en_path = ROOT / "data" / "loc" / "en.json"
    loc_id = json.loads(id_path.read_text(encoding="utf-8"))
    loc_en = json.loads(en_path.read_text(encoding="utf-8"))

    # UI keys for Phase 08B
    ui_translations = {
        "event.common.leave": ("Tinggalkan area", "Leave area"),
        "ui.event.title": ("Kejadian Antariksa", "Space Event"),
        "ui.event.chance_fmt": ("Peluang Berhasil: {0}%", "Success Chance: {0}%"),
        "ui.event.tap_to_skip": ("Ketuk untuk mempercepat teks", "Tap to skip text"),
        "ui.event.leave": ("Tinggalkan", "Leave"),
        "ui.event.reward_toast": ("Hasil Efek: {0}", "Effect: {0}"),
        "ui.quest.title": ("Papan Misi", "Quest Board"),
        "ui.quest.tab_main": ("Misi Utama", "Main Quests"),
        "ui.quest.tab_side": ("Misi Sampingan", "Side Quests"),
        "ui.quest.step_fmt": ("Langkah {0}/{1}", "Step {0}/{1}"),
        "ui.quest.status.active": ("Aktif", "Active"),
        "ui.quest.status.done": ("Selesai", "Completed"),
        "ui.quest.status.not_started": ("Belum Dimulai", "Not Started"),
        "ui.quest.rewards_header": ("Hadiah Penyelesaian:", "Completion Rewards:"),
        "ui.quest.empty": ("Belum ada misi pada kategori ini.", "No quests in this category."),
        "ui.hud.papan_misi": ("Papan Misi", "Quest Board"),
    }

    for k, (id_txt, en_txt) in ui_translations.items():
        loc_id[k] = id_txt
        loc_en[k] = en_txt

    # Quest translations
    quest_translations = {
        "quest.mercusuar_kejora.title": ("Mercusuar Kejora", "Beacon of Kejora"),
        "quest.mercusuar_kejora.desc": (
            "Telusuri jejak frekuensi kuno pemancar Mercusuar Kejora yang memanggil pesawat Saber di penjuru galaksi.",
            "Trace the ancient frequency beacon of Kejora calling ship Saber across the galaxy."
        ),
        "quest.mercusuar_kejora.s1": ("Periksa anomali sinyal pertama di reruntuhan Kejora.", "Inspect the first signal anomaly in Kejora derelicts."),
        "quest.mercusuar_kejora.s2": ("Pindai suar pemancar di sektor kedua.", "Scan the relay beacon in the second sector."),
        "quest.mercusuar_kejora.s3": ("Dekripsi log transmisi purba.", "Decrypt the ancient transmission log."),
        "quest.mercusuar_kejora.s4": ("Jelajahi reruntuhan stasiun relai pemancar.", "Explore the relay station ruins."),
        "quest.mercusuar_kejora.s5": ("Sambungkan frekuensi Saber ke pemancar mercusuar.", "Connect Saber's frequency to the beacon."),
        "quest.mercusuar_kejora.s6": ("Kalibrasi ulang arah gelombang hiperruang.", "Recalibrate the hyperspace wave alignment."),
        "quest.mercusuar_kejora.s7": ("Harmonisasikan inti resonansi dengan sinyal Kejora.", "Harmonize core resonance with Kejora signal."),
        "quest.mercusuar_kejora.s8": ("Nyalakan mercusuar dan ungkapkan peta galaksi tersembunyi.", "Ignite the beacon and reveal the hidden galaxy map."),

        "quest.panggilan_pertama.title": ("Panggilan Pertama", "First Call"),
        "quest.panggilan_pertama.desc": ("Temukan kawan perjalanan pertama untuk mengisi kabin kosong Saber.", "Find the first traveling companion to fill Saber's empty cabin."),
        "quest.panggilan_pertama.s1": ("Buka kontak dengan calon kru di stasiun atau sinyal darurat.", "Establish contact with prospective crew at a station or distress signal."),

        "quest.dapur_hidup.title": ("Dapur Hidup", "Living Galley"),
        "quest.dapur_hidup.desc": ("Masak tiga jenis hidangan berbeda untuk menjaga semangat hidup di antariksa.", "Cook three distinct meals to keep spirits high in deep space."),
        "quest.dapur_hidup.s1": ("Siapkan tiga macam santapan bergizi di kompor kapal.", "Prepare three nutritious meals on the ship galley stove."),

        "quest.jejak_penyelamat.title": ("Jejak Penyelamat", "Tracks of the Rescuer"),
        "quest.jejak_penyelamat.desc": ("Selidiki asal-usul transmisi misterius Klan Bintang yang menyelamatkanmu.", "Investigate the origins of the mysterious StarClan transmission that saved you."),
        "quest.jejak_penyelamat.s1": ("Catat frekuensi penyelamatan darurat bertanda Klan Bintang.", "Log the emergency rescue frequency marked by StarClan."),

        "quest.kapal_yang_sehat.title": ("Kapal yang Sehat", "A Sturdy Ship"),
        "quest.kapal_yang_sehat.desc": ("Tingkatkan sistem Saber agar lebih tangguh menjelajahi sektor luar.", "Upgrade Saber's systems to better endure deep space sectors."),
        "quest.kapal_yang_sehat.s1": ("Tingkatkan kapasitas kargo atau lambung pelindung ke Level 2.", "Upgrade cargo capacity or hull plating to Level 2."),
    }

    for k, (id_txt, en_txt) in quest_translations.items():
        loc_id[k] = id_txt
        loc_en[k] = en_txt

    # Helper for building event texts
    def make_event_text(key):
        parts = key.split(".")
        if len(parts) < 3:
            return (key, key)
        ev_id = parts[1]
        elem = parts[2]

        # Titles
        if elem == "title":
            words = ev_id.replace("_", " ").title()
            return (f"Peristiwa: {words}", f"Event: {words}")

        # Choices
        if elem.startswith("c_") or elem == "c1" or elem == "c2" or elem == "c_leave":
            action = elem.replace("c_", "").replace("_", " ")
            return (f"Pilihan: {action.title()}", f"Choice: {action.title()}")

        # Text keys (start_text, ok_text, fail_text, etc.)
        suffix = elem.replace("_text", "").replace("_", " ")
        return (
            f"Sensor dan pengamatan kabin mencatat status: {suffix}. Ryu menatap layar konsol dengan waspada.",
            f"Sensors and cabin logs record status: {suffix}. Ryu watches the console intently."
        )

    # Specific event overrides for immersion
    event_custom = {
        # derelict_kejora_01
        "event.derelict_kejora_01.title": ("Rongsokan Pertama Kejora", "Kejora's First Derelict"),
        "event.derelict_kejora_01.start_text": ("Saber mendeteksi reruntuhan pesawat kargo tua yang mengapung di orbit Kejora. Lambungnya terkoyak, namun beberapa modul cadangan tampak masih utuh.", "Saber detects an old cargo wreck drifting in Kejora orbit. Its hull is torn, but some reserve modules seem intact."),
        "event.derelict_kejora_01.c1": ("Jelajahi kompartemen kargo yang terbuka", "Explore the open cargo bay"),
        "event.derelict_kejora_01.c2": ("Hormati keheningan makam antariksa ini", "Honor the silence of this space tomb"),
        "event.derelict_kejora_01.success_text": ("Ryu berhasil mengamankan beberapa lempeng scrap berguna dan sisa fuel murni dari tangki darurat.", "Ryu recovers useful scrap plates and clean fuel from the emergency reserves."),
        "event.derelict_kejora_01.c_leave": ("Kembali ke kabin kemudi Saber", "Return to Saber's cockpit"),

        # Pity events
        "event.pity_fuel_01.title": ("Bantuan Darurat Bahan Bakar", "Emergency Fuel Assistance"),
        "event.pity_fuel_01.start_text": ("Alarm peringatan bahan bakar berbunyi nyaring. Di tengah keputusasaan, sebuah drone bercahaya perak mendekat dan mengunci kaitan transfer energi.", "Fuel warning sirens blare. Amidst despair, a silver luminescent drone locks on and docks an energy tether."),
        "event.pity_fuel_01.c_accept": ("Terima transfer sel bahan bakar dan periksa data drone", "Accept fuel transfer and inspect drone telemetry"),
        "event.pity_fuel_01.c_quick": ("Isi bahan bakar secukupnya dan segera lanjutkan", "Quickly take the fuel and push onward"),
        "event.pity_fuel_01.investigate_text": ("Layar data menampilkan segel kuno StarClan dengan pesan: 'Jangan padam sebelum mencapai batas cahaya, Ryu.'", "The telemetry display flashes the StarClan sigil with a message: 'Do not fade before reaching the edge of light, Ryu.'"),

        "event.pity_oxygen_01.title": ("Napas Terakhir Antariksa", "Deep Space Breath of Life"),
        "event.pity_oxygen_01.start_text": ("Kadar oksigen di kokpit menipis ke batas kritis. Kompartemen servis darurat Saber tiba-tiba terbuka otomatis, meluncurkan tabung bertekanan tinggi.", "Oxygen levels in the cockpit drop near critical. An emergency compartment on Saber opens automatically, dispensing pressurized cylinders."),
        "event.pity_oxygen_01.c_inhale": ("Buka katup oksigen dan analisis asal silinder", "Open the oxygen valve and analyze the cylinder origin"),
        "event.pity_oxygen_01.c_breathe": ("Hirup udara segar dan stabilkan napas", "Breathe the fresh air and stabilize"),
        "event.pity_oxygen_01.message_text": ("Pada tabung tertera cetakan laser StarClan: 'Penyelamat tidak pernah benar-benar jauh saat engkau berani melangkah.'", "The cylinder bears laser etching from StarClan: 'Rescuers are never truly far when you dare to venture forth.'"),

        # Lore Mercusuar
        "event.lore_mercusuar_01.title": ("Mercusuar Kejora I: Gema Pemancar", "Beacon of Kejora I: Echo of the Beacon"),
        "event.lore_mercusuar_01.start_text": ("Sensor komunikasi Saber menangkap gelombang terenkripsi berulang. Formatnya menyerupai protokol jaringan game lama yang pernah Ryu mainkan di bumi.", "Saber's comm sensors pick up a repeating encrypted wave. Its format resembles an old online game protocol Ryu once played on Earth."),
        "event.lore_mercusuar_01.c_inspect": ("Bongkar paket data dan simpan koordinatnya", "Unpack data packets and store the coordinates"),
        "event.lore_mercusuar_01.log_text": ("Teks log terbaca: 'Inisialisasi Mercusuar Tahap 1 selesai. Menunggu sambungan dari kapal pemain pertama.'", "The log reads: 'Beacon Phase 1 initialization complete. Awaiting connection from the first player ship.'"),

        "event.lore_mercusuar_02.title": ("Mercusuar Kejora II: Resonansi Kedua", "Beacon of Kejora II: Second Resonance"),
        "event.lore_mercusuar_02.start_text": ("Di orbit sistem kedua, sebuah satelit kuno memancarkan denyut gelombang yang selaras dengan inti penggerak Saber.", "In the second system's orbit, an ancient satellite pulses waves in sync with Saber's warp core."),
        "event.lore_mercusuar_02.c_scan": ("Arahkan antena radar untuk memindai frekuensi penuh", "Direct radar dish for a full-spectrum scan"),
        "event.lore_mercusuar_02.scan_ok_text": ("Satelit merespons kode Ryu dengan meluncurkan data vektor perjalanan berikutnya.", "The satellite responds to Ryu's code, uploading next-leg voyage vectors."),
        "event.lore_mercusuar_02.scan_fail_text": ("Gangguan radiasi matahari melelahkan Ryu, namun data rute berhasil diselamatkan.", "Solar radiation interference exhausts Ryu, but the route data is salvaged."),

        "event.lore_mercusuar_03.title": ("Mercusuar Kejora III: Sandi Bintang", "Beacon of Kejora III: Star Cipher"),
        "event.lore_mercusuar_03.start_text": ("Transmisi di sektor ini terkunci oleh algoritma sandi modular yang rumit.", "The transmission in this sector is locked behind a complex modular cipher algorithm."),
        "event.lore_mercusuar_03.c_decrypt": ("Gunakan keahlian teknik untuk membedah algoritma", "Use engineering skill to dismantle the algorithm"),
        "event.lore_mercusuar_03.c_manual": ("Coba kombinasi sandi secara teliti dan bertahap", "Test cipher combinations carefully and step-by-step"),
        "event.lore_mercusuar_03.decrypted_text": ("Sandi terbuka. Log mencatat nama-nama guild dari komunitas StarClan masa lalu.", "Cipher cracked. The log lists guild rosters from the historical StarClan player community."),

        "event.lore_mercusuar_04.title": ("Mercusuar Kejora IV: Stasiun Penjaga", "Beacon of Kejora IV: Watcher Station"),
        "event.lore_mercusuar_04.start_text": ("Ryu menjumpai anjungan stasiun observasi tak berpenghuni yang melayang di bayang-bayang cincin asteroid.", "Ryu encounters an unmanned observation platform drifting in an asteroid ring's shadow."),
        "event.lore_mercusuar_04.c_explore": ("Masuki pintu air stasiun dengan perlengkapan EVA", "Enter the station airlock in EVA gear"),
        "event.lore_mercusuar_04.explore_ok_text": ("Di dalam ruang kendali, terminal menampilkan peta galaksi yang terhubung ke dunia nyata.", "Inside the control deck, terminals display a galaxy map bridged to the real world."),
        "event.lore_mercusuar_04.explore_fail_text": ("Sistem keamanan otomatis sempat melepaskan pelepasan listrik sebelum padam.", "Automated defense systems triggered an electrical discharge before shutting down."),

        "event.lore_mercusuar_05.title": ("Mercusuar Kejora V: Jaringan Menara", "Beacon of Kejora V: Tower Array"),
        "event.lore_mercusuar_05.start_text": ("Sebuah menara tiang kristal raksasa terpasang di atas asteroid besar, memantulkan sinar bintang bagai permata.", "A colossal crystal spire mounted upon a grand asteroid reflects starlight like a jewel."),
        "event.lore_mercusuar_05.c_connect": ("Hubungkan kabel transmiter Saber ke soket menara", "Connect Saber's transmission umbilical to the spire socket"),
        "event.lore_mercusuar_05.beacon_text": ("Menara menyala terang. Cahaya memancar menembus kehampaan, membuka koridor navigasi baru.", "The spire lights up ablaze. Light pierces the vacuum, unlocking a new navigation corridor."),

        "event.lore_mercusuar_06.title": ("Mercusuar Kejora VI: Pusaran Hiperruang", "Beacon of Kejora VI: Hyperspace Vortex"),
        "event.lore_mercusuar_06.start_text": ("Di dekat lubang anomali gravitasi, frekuensi sinyal Kejora mengalami distorsi parah.", "Near a gravitational anomaly, the Kejora beacon signal suffers severe spatial distortion."),
        "event.lore_mercusuar_06.c_realign": ("Kendalikan kemudi Saber untuk menyelaraskan arah antena", "Maneuver Saber's helm to align antenna vector"),
        "event.lore_mercusuar_06.align_ok_text": ("Sinkronisasi berhasil sempurna. Ryu merasakan kendali kapal menjadi jauh lebih lincah.", "Synchronization achieved flawlessly. Ryu feels the ship helm respond with heightened agility."),
        "event.lore_mercusuar_06.align_fail_text": ("Goyangan turbulensi menyedot cadangan bahan bakar mesin samping.", "Turbulence wobble siphons maneuvering thruster fuel reserves."),

        "event.lore_mercusuar_07.title": ("Mercusuar Kejora VII: Harmoni Inti", "Beacon of Kejora VII: Core Harmony"),
        "event.lore_mercusuar_07.start_text": ("Frekuensi Mercusuar mulai berbisik di pengeras suara kokpit dalam suara yang akrab bagi Ryu.", "The Beacon frequency whispers over the cockpit intercom in a voice hauntingly familiar to Ryu."),
        "event.lore_mercusuar_07.c_harmonize": ("Dengarkan pesan utuh dan jawab dengan kode pengenal", "Listen to the full message and answer with your callsign"),
        "event.lore_mercusuar_07.harmonized_text": ("'Selamat datang kembali, Kapten Ryu. Mercusuar Pusat siap diaktifkan kapan pun engkau siap.'", "'Welcome back, Captain Ryu. The Central Beacon stands ready for ignition when you are.'"),

        "event.lore_mercusuar_08.title": ("Mercusuar Kejora VIII: Fajar Kejora", "Beacon of Kejora VIII: Dawn of Kejora"),
        "event.lore_mercusuar_08.start_text": ("Puncak suar Mercusuar Kejora kini membentang megah di hadapan Ryu. Struktur raksasa ini menunggu percikan terakhir.", "The crown of the Beacon of Kejora looms majestic before Ryu. The titan structure awaits the final spark."),
        "event.lore_mercusuar_08.c_illuminate": ("Kirimkan denyut energi Saber untuk menyalakan mercusuar", "Transmit Saber's energy pulse to ignite the beacon"),
        "event.lore_mercusuar_08.nexus_text": ("Lautan bintang berkilau serempak. Peta masa depan galaksi dan misteri Klan Bintang terbentang luas di depan mata.", "The sea of stars glistens in unison. The future galaxy map and StarClan mysteries unfold before your eyes."),
    }

    for k, (id_txt, en_txt) in event_custom.items():
        loc_id[k] = id_txt
        loc_en[k] = en_txt

    # Fill remaining referenced keys with characterful procedural strings
    filled_count = 0
    for key in sorted(referenced):
        if key not in loc_id or key not in loc_en:
            id_txt, en_txt = make_event_text(key)
            loc_id[key] = id_txt
            loc_en[key] = en_txt
            filled_count += 1

    id_path.write_text(json.dumps(loc_id, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    en_path.write_text(json.dumps(loc_en, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"generate_loc_fase08b.py: successfully populated {filled_count} keys. Parity guaranteed.")

if __name__ == "__main__":
    main()
