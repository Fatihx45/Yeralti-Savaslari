#!/usr/bin/env python3
"""
events.jsonl + raw segment MP4'lerden 1080x1920 @ 60fps nihai pilot videoyu
(kamera takibi, dokunus halkasi, olay-tabanli yazilar ve assets/sounds/*.wav ses miksi) uretir.
"""
import argparse
import json
import math
import subprocess
import sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[2]
SOUNDS_DIR = ROOT / "assets" / "sounds"
OSWALD = ROOT / "assets" / "fonts" / "Oswald.ttf"
RUBIK = ROOT / "assets" / "fonts" / "Rubik.ttf"
LOGO_PATH = ROOT / "assets" / "image" / "logo_emblem.png"

OUT_W, OUT_H = 1080, 1920
FPS = 60


def load_events(path: Path):
    events = []
    with path.open("r", encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if line:
                events.append(json.loads(line))
    return events


def draw_centered_text(draw, text, y, font, fill, shadow=(10, 11, 13)):
    bbox = draw.textbbox((0, 0), text, font=font)
    tw = bbox[2] - bbox[0]
    x = (OUT_W - tw) // 2
    draw.text((x + 2, y + 3), text, font=font, fill=shadow)
    draw.text((x, y), text, font=font, fill=fill)


def make_intro_card_image() -> Image.Image:
    """Kullanicinin istedigi acilis: logo + YERALTI SAVASLARI + Google Play'de yayindadir."""
    img = Image.new("RGB", (OUT_W, OUT_H), (15, 16, 19))
    draw = ImageDraw.Draw(img)

    if LOGO_PATH.exists():
        logo = Image.open(LOGO_PATH).convert("RGBA")
        target = 300
        logo = logo.resize((target, target), Image.Resampling.LANCZOS)
        lx = (OUT_W - target) // 2
        ly = 620
        img.paste(logo, (lx, ly), logo)

    f_title = ImageFont.truetype(str(OSWALD), 78)
    f_sub = ImageFont.truetype(str(RUBIK), 38)
    draw_centered_text(draw, "YERALTI SAVAŞLARI", 970, f_title, (244, 241, 236))
    draw_centered_text(draw, "Google Play'de yayındadır", 1075, f_sub, (242, 178, 51))
    return img


def draw_caption_bar(img: Image.Image, text: str, y: int, font: ImageFont.FreeTypeFont):
    overlay = Image.new("RGBA", img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)
    bbox = d.textbbox((0, 0), text, font=font)
    tw = bbox[2] - bbox[0]
    th = bbox[3] - bbox[1]
    pad_x, pad_y = 32, 18
    x0 = (OUT_W - tw) // 2 - pad_x
    y0 = y - pad_y
    x1 = (OUT_W + tw) // 2 + pad_x
    y1 = y + th + pad_y
    d.rounded_rectangle([x0, y0, x1, y1], radius=12, fill=(15, 16, 19, 195))
    d.text(((OUT_W - tw) // 2, y - bbox[1]), text, font=font, fill=(244, 241, 236, 255))
    return Image.alpha_composite(img.convert("RGBA"), overlay).convert("RGB")


def draw_touch_indicator(img: Image.Image, cx: int, cy: int, progress: float):
    """Sade, yari saydam parmak dokunusu halkasi (parlama/emoji yok)."""
    overlay = Image.new("RGBA", img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)
    r = int(26 + 22 * progress)
    alpha = int(170 * (1.0 - progress))
    fill_alpha = int(55 * (1.0 - progress))
    d.ellipse(
        [cx - r, cy - r, cx + r, cy + r],
        fill=(244, 241, 236, fill_alpha),
        outline=(244, 241, 236, alpha),
        width=4,
    )
    return Image.alpha_composite(img.convert("RGBA"), overlay).convert("RGB")


def build_audio_mix(events, seg_offsets_ms, intro_ms, total_duration_ms, out_wav: Path):
    """events.jsonl icindeki sfx ve bgm olaylarindan assets/sounds/*.wav ile ses miksler."""
    sfx_items = []
    last_time_by_asset = {}
    bgm_segments = []  # (start_ms, scene)

    for ev in events:
        seg = ev.get("seg", 0)
        if seg not in seg_offsets_ms:
            continue
        t_ms = intro_ms + seg_offsets_ms[seg] + int(round(ev["seg_frame"] * 1000.0 / FPS))
        if t_ms < 0 or t_ms >= total_duration_ms:
            continue
        etype = ev.get("type")
        if etype == "sfx":
            asset = ev.get("asset", "")
            wav = SOUNDS_DIR / asset
            if not wav.exists():
                continue
            prev = last_time_by_asset.get(asset, -9999)
            if t_ms - prev < 60:
                continue
            last_time_by_asset[asset] = t_ms
            gain = float(ev.get("gain", 0.6))
            sfx_items.append((t_ms, wav, gain))
        elif etype == "bgm":
            scene = ev.get("scene")
            if scene:
                bgm_segments.append((t_ms, scene))

    # En fazla 70 SFX olayi al (ffmpeg filter_complex limitini ve miks netligini koru)
    sfx_items = sfx_items[:70]

    # Arka plan muzigi: ilk gecen sahne veya menu/mine
    bgm_wav = SOUNDS_DIR / "music_mine.wav"
    if bgm_segments and bgm_segments[0][1] == "menu":
        cand = SOUNDS_DIR / "music_menu.wav"
        if cand.exists():
            bgm_wav = cand

    dur_sec = total_duration_ms / 1000.0
    inputs = ["-f", "lavfi", "-t", f"{dur_sec:.3f}", "-i", "anullsrc=r=48000:cl=stereo"]
    filter_parts = ["[0:a]volume=0.0[base]"]
    mix_labels = ["[base]"]
    idx = 1

    if bgm_wav.exists():
        inputs += ["-stream_loop", "-1", "-t", f"{dur_sec:.3f}", "-i", str(bgm_wav)]
        fade_out_start = max(0.0, dur_sec - 0.8)
        filter_parts.append(
            f"[{idx}:a]aresample=48000,aformat=channel_layouts=stereo,"
            f"volume=0.16,afade=t=in:st=0:d=0.4,afade=t=out:st={fade_out_start:.3f}:d=0.7[bgm]"
        )
        mix_labels.append("[bgm]")
        idx += 1

    for t_ms, wav, gain in sfx_items:
        inputs += ["-i", str(wav)]
        vol = min(1.0, max(0.25, gain * 0.85))
        filter_parts.append(
            f"[{idx}:a]aresample=48000,aformat=channel_layouts=stereo,"
            f"volume={vol:.2f},adelay={t_ms}|{t_ms}[s{idx}]"
        )
        mix_labels.append(f"[s{idx}]")
        idx += 1

    n = len(mix_labels)
    filter_parts.append(
        f"{''.join(mix_labels)}amix=inputs={n}:duration=first:normalize=0,"
        f"alimiter=limit=0.92[aout]"
    )
    fc = ";".join(filter_parts)

    cmd = [
        "ffmpeg", "-y",
        *inputs,
        "-filter_complex", fc,
        "-map", "[aout]",
        "-ar", "48000", "-ac", "2", "-c:a", "pcm_s16le",
        str(out_wav),
    ]
    subprocess.run(cmd, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)


def assemble(pilot: str, work_dir: Path, out_mp4: Path):
    events_path = work_dir / f"{pilot}_events.jsonl"
    events = load_events(events_path)

    # Segmentleri bul
    segments = []
    for ev in events:
        if ev.get("type") == "segment_start":
            segments.append(ev)
    if not segments:
        raise RuntimeError(f"No segments found in {events_path}")

    # Olay dosyasindan gercek istatistikleri cikar (asla elle yazilmaz)
    states = [e for e in events if e.get("type") == "state"]
    start_gold = states[0]["gold"] if states else 0
    end_gold = max((e["gold"] for e in states), default=start_gold)
    gold_gain = max(0, end_gold - start_gold)
    tiles_broken = max((e.get("tiles_broken", 0) for e in states), default=0)

    # Pilot 1 kullanici istegi: basta logo + isim + Google Play'de yayindadir
    use_intro_card = (pilot == "pilot1")
    intro_frames = int(1.8 * FPS) if use_intro_card else 0
    intro_ms = int(round(intro_frames * 1000.0 / FPS))

    # Dokunus olaylarini seg -> seg_frame listesi olarak indeksle
    taps_by_seg = {}
    for ev in events:
        if ev.get("type") in ("tap", "hold_start"):
            taps_by_seg.setdefault(ev["seg"], []).append(ev)

    # Oyuncu konumlarini landscape segmentlerde kamera takibi icin indeksle
    pos_by_seg = {}
    for ev in events:
        if ev.get("type") == "state" and "player_col" in ev:
            pos_by_seg.setdefault(ev["seg"], []).append(ev)

    # Cikis video pipe (sessiz once, sonra sesle mux)
    temp_video = work_dir / f"{pilot}_assembled_silent.mp4"
    temp_audio = work_dir / f"{pilot}_mixed_audio.wav"
    out_mp4.parent.mkdir(parents=True, exist_ok=True)

    enc = subprocess.Popen(
        [
            "ffmpeg", "-y",
            "-f", "rawvideo", "-pix_fmt", "rgb24",
            "-s", f"{OUT_W}x{OUT_H}", "-r", str(FPS),
            "-i", "-",
            "-c:v", "libx264", "-pix_fmt", "yuv420p",
            "-preset", "medium", "-crf", "18",
            str(temp_video),
        ],
        stdin=subprocess.PIPE,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.PIPE,
    )

    f_caption = ImageFont.truetype(str(OSWALD), 46)
    total_out_frames = 0
    seg_offsets_ms = {}

    # 1) Intro karti (yalnizca pilot1)
    if use_intro_card:
        intro_bytes = make_intro_card_image().tobytes()
        for _ in range(intro_frames):
            enc.stdin.write(intro_bytes)
            total_out_frames += 1

    # Toplam segment kare sayisini tahmin et (kapanis yazisi zamanlamasi icin)
    # Once segment baslangic ofsetlerini ve kareleri isle
    seg_frame_counts = {}
    for seg_ev in segments:
        seg_id = seg_ev["seg"]
        seg_file = Path(seg_ev["file"])
        if not seg_file.is_absolute():
            seg_file = ROOT / seg_file
        probe = subprocess.check_output([
            "ffprobe", "-v", "error", "-count_frames",
            "-select_streams", "v:0",
            "-show_entries", "stream=nb_read_frames",
            "-of", "default=nokey=1:noprint_wrappers=1",
            str(seg_file),
        ], text=True).strip()
        seg_frame_counts[seg_id] = int(probe)

    total_seg_frames = sum(seg_frame_counts.values())
    final_total_frames = intro_frames + total_seg_frames

    # Metinler (yalnizca olay dosyasindan)
    open_caption = None
    close_caption = None
    if pilot == "pilot2":
        open_caption = "Gizli mayınlar ve kaya blokları"
        close_caption = f"{tiles_broken} blok kırıldı • +{gold_gain} altın"
    elif pilot == "pilot3":
        open_caption = "Atölyede güçlendir, hemen kaz"
        close_caption = f"Yükseltildi • {tiles_broken} blok kırıldı"

    cum_seg_frames = 0
    for seg_ev in segments:
        seg_id = seg_ev["seg"]
        seg_w = int(seg_ev["width"])
        seg_h = int(seg_ev["height"])
        is_landscape = seg_ev["orientation"] == "landscape"
        seg_file = Path(seg_ev["file"])
        if not seg_file.is_absolute():
            seg_file = ROOT / seg_file

        seg_offsets_ms[seg_id] = int(round(cum_seg_frames * 1000.0 / FPS))
        seg_taps = taps_by_seg.get(seg_id, [])
        seg_positions = pos_by_seg.get(seg_id, [])
        pos_cursor = 0

        # Yumusak kamera merkezi (landscape -> 9:16 crop)
        crop_w = int(round(seg_h * OUT_W / OUT_H))  # 1080 * 9 / 16 = 608
        cam_cx = seg_w * 0.25  # sol ust spawn civari

        dec = subprocess.Popen(
            [
                "ffmpeg", "-i", str(seg_file),
                "-f", "rawvideo", "-pix_fmt", "rgb24", "-",
            ],
            stdout=subprocess.PIPE,
            stderr=subprocess.DEVNULL,
        )
        frame_bytes_len = seg_w * seg_h * 3
        s_frame = 0
        while True:
            raw = dec.stdout.read(frame_bytes_len)
            if len(raw) < frame_bytes_len:
                break
            im = Image.frombytes("RGB", (seg_w, seg_h), raw)

            if is_landscape:
                # Oyuncu konumunu guncelle
                while (
                    pos_cursor + 1 < len(seg_positions)
                    and seg_positions[pos_cursor + 1]["seg_frame"] <= s_frame
                ):
                    pos_cursor += 1
                if seg_positions:
                    st = seg_positions[pos_cursor]
                    cols = max(1, st.get("grid_cols", 23))
                    pcol = st.get("player_col", 2)
                    target_cx = ((pcol + 0.5) / cols) * seg_w
                else:
                    target_cx = seg_w * 0.5
                cam_cx = cam_cx * 0.88 + target_cx * 0.12
                left = int(round(cam_cx - crop_w / 2))
                left = max(0, min(seg_w - crop_w, left))
                cropped = im.crop((left, 0, left + crop_w, seg_h))
                out_im = cropped.resize((OUT_W, OUT_H), Image.Resampling.LANCZOS)
            else:
                out_im = im if (seg_w == OUT_W and seg_h == OUT_H) else im.resize((OUT_W, OUT_H), Image.Resampling.LANCZOS)
                # Dikey ekranlarda gercek dokunus isareti (16 kare = ~265ms)
                for tap in seg_taps:
                    df = s_frame - tap["seg_frame"]
                    if 0 <= df < 16:
                        out_im = draw_touch_indicator(
                            out_im, int(tap["x"]), int(tap["y"]), df / 16.0
                        )

            # Pilot 2 & 3 acilis / kapanis yazilari (platform guvenli bolgesi: Y=240..1450)
            global_f = intro_frames + cum_seg_frames + s_frame
            if open_caption and 6 <= global_f <= 145:
                out_im = draw_caption_bar(out_im, open_caption, 260, f_caption)
            if close_caption and global_f >= final_total_frames - 135:
                out_im = draw_caption_bar(out_im, close_caption, 1400, f_caption)

            enc.stdin.write(out_im.tobytes())
            s_frame += 1
            total_out_frames += 1

        dec.wait()
        cum_seg_frames += s_frame

    enc.stdin.close()
    enc_err = enc.stderr.read().decode("utf-8", errors="ignore")
    if enc.wait() != 0:
        raise RuntimeError(f"ffmpeg encode failed:\n{enc_err}")

    total_ms = int(round(total_out_frames * 1000.0 / FPS))
    build_audio_mix(events, seg_offsets_ms, intro_ms, total_ms, temp_audio)

    # Video + ses birlestirme
    subprocess.run(
        [
            "ffmpeg", "-y",
            "-i", str(temp_video),
            "-i", str(temp_audio),
            "-c:v", "copy",
            "-c:a", "aac", "-b:a", "192k",
            "-movflags", "+faststart",
            "-shortest",
            str(out_mp4),
        ],
        check=True,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.PIPE,
    )
    print(
        f"OK: {out_mp4} ({total_out_frames} frames, {total_ms/1000:.2f}s, "
        f"tiles={tiles_broken}, gold_gain={gold_gain})"
    )


if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("--pilot", required=True)
    p.add_argument("--work-dir", required=True)
    p.add_argument("--out", required=True)
    args = p.parse_args()
    assemble(args.pilot, Path(args.work_dir), Path(args.out))
