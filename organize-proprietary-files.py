#!/usr/bin/env python3

from pathlib import Path
from collections import Counter, defaultdict
import sys


# ============================================================
# Configuration
# ============================================================

FILES = [
    "proprietary-files.txt",
    "proprietary-files-ims.txt",
]

OUTPUT_SUFFIX = ".organized"


# ============================================================
# Subsystem buckets
# ============================================================

BUCKETS = [
    "AEE",
    "Audio",
    "Bluetooth",
    "Camera",
    "Connectivity",
    "Display",
    "DRM",
    "eSIM / EUICC",
    "Fingerprint",
    "Firmware",
    "GNSS",
    "Graphics",
    "TEE / Trustonic",
    "IMS / RIL / Telephony",
    "Media",
    "NFC",
    "Neural Networks",
    "Power / Thermal",
    "Sensors",
    "USB",
    "Wi-Fi",
    "Init / Services",
    "Permissions / Framework",
    "Motorola / Framework",
    "Other / Review",
]


# ============================================================
# Classification helpers
# ============================================================

def destination(line):
    """
    Return the destination side of a proprietary-files entry.

    Typical forms:

        source:path:destination
        source:destination
        source:destination;PRESIGNED

    For classification we care primarily about the destination.
    """

    raw = line

    # Extraction exclusions begin with '-'.  Remove the leading
    # exclusion marker only for classification.
    if raw.startswith("-"):
        raw = raw[1:]

    # Strip flags.
    raw = raw.split(";", 1)[0]

    # proprietary-files entries are normally source:destination.
    if ":" in raw:
        return raw.rsplit(":", 1)[1]

    return raw


def classify(line):
    """
    Classify Cancunn/MediaTek proprietary entries.

    Classification is organizational only. The original entry is
    always preserved byte-for-byte.
    """

    path = destination(line).lower()

        # --------------------------------------------------------
    # Init / service definitions
    # --------------------------------------------------------

    if "/etc/init/" in path or path.endswith(".rc"):
        return "Init / Services"

    # --------------------------------------------------------
    # Android permissions / framework metadata
    # --------------------------------------------------------

    if any(x in path for x in (
        "/etc/permissions/",
        "/etc/sysconfig/",
        "/etc/default-permissions/",
        "/etc/enable-disable-packages/",
    )):
        return "Permissions / Framework"
    
    # --------------------------------------------------------
    # AEE / Android Exception Engine
    # --------------------------------------------------------

    if any(x in path for x in (
        "/aee/",
        "aee",
        "aed",
        "aedv",
        "aee_exp",
        "apanic",
        "ramoops",
        "pstore_",
        "kpgather",
        "kpreadwrite",
    )):
        return "AEE"

    # --------------------------------------------------------
    # Audio
    # --------------------------------------------------------

    if any(x in path for x in (
        "/audio/",
        "/audio_param/",
        "/soundfx/",
        "audio.primary",
        "audio.usb",
        "audio.r_submix",
        "audio.bluetooth",
        "audio_policy",
        "audio_effect",
        "audiohal",
        "audioserver",
        "audiocmd",
        "libaudio",
        "libtinyalsa",
        "tinyalsa",
        "besloudness",
        "dolbymanager",
        "soundtrigger",
        "alsa",
        "mtk_audio",
        "audio_atci",
        "adpcmdec",
        "cvsd_mtk",
        "msbc_mtk",
        "speech_enh",
        "speechparser",
        "MtkSpeechEnh",
        "MtkSpeechEnh_swb",
        "rt_extamp",
        "neuroeara",
        "aal_key",
        "ainr_enh",
        "MtkAinrEnh",
        "blisrc",
        "lib_iir",
        "MtkSpeechEnh",
        "MtkSpeechEnh_swb",
        "mtkspparser",
        "mtkspparser_swb",
        "scltm",
        "BSTSWAD",
    )):
        return "Audio"

    # --------------------------------------------------------
    # Bluetooth
    # --------------------------------------------------------

    if any(x in path for x in (
        "/bluetooth/",
        "bluetooth",
        "bt_stack",
        "bt_vendor",
        "autobt",
        "bt_dump",
        "btlog",
        "libbluetooth",
        "android.hardware.bluetooth",
        "bt-vendor",
        "mtk_bt",
    )):
        return "Bluetooth"

    # --------------------------------------------------------
    # Camera
    # --------------------------------------------------------

    if any(x in path for x in (
        "/camera/",
        "camera",
        "camx",
        "cameraprovider",
        "arcsoft",
        "mot_cancunn_",
        "mipi_raw",
        "fdvt",
        "isp",
        "imgsensor",
        "imgalgo",
        "imgbuf",
        "libcamera",
        "mtkcam",
        "cam_hw",
        "camdrv",
        "seninf",
        "featurepipe",
        "pipe_mgr",
        "ainr",
        "aiawb",
        "portrait_repair",
        "dual_golden_depth",
        "feature.face",
        "stereoinfo",
        "vainr",
        "JpgEncPipe",
        "feature.stereo.provider",
        "featureiodrv_mem",
        "pda_usdriver",
        "aaa_ltm",
        "aaa_ltmx",
        "acdk",
        "effecthal",
        "bsscore",
    )):
        return "Camera"

    # --------------------------------------------------------
    # Connectivity
    # --------------------------------------------------------

    if any(x in path for x in (
        "/net/",
        "/netd/",
        "netd",
        "networkstack",
        "tether",
        "connectivity",
        "conninfra",
        "conninfra_loader",
        "connfem",
        "wmt",
        "wmt_loader",
        "atcid",
        "bip_ap",
        "dhcp",
        "dns",
        "iptables",
        "ip6tables",
        "libnet",
        "netutils",
        "tetheroffload",
        "md_direct_tether",
        "ethernet",
        "ipsec_mon",
        "stp_dump",
        "stp_",
        "mnetlink",
        "cares_naptr",
        "wpfa",
        "ArcNetMtk",
        "ifcutils_mtk",
    )):
        return "Connectivity"

    # --------------------------------------------------------
    # Display
    # --------------------------------------------------------

    if any(x in path for x in (
        "/display/",
        "display",
        "composer",
        "hwcomposer",
        "gralloc",
        "allocator",
        "mapper",
        "surfaceflinger",
        "mtkdisp",
        "dpframework",
        "libdpframework",
        "disp",
        "mdp",
        "pq",
        "picture_quality",
        "mml",
        "cust_color_",
        "DefaultFpsActor",
        "NoFpsActor",
        "FrameRecord",
    )):
        return "Display"

    # --------------------------------------------------------
    # DRM
    # --------------------------------------------------------

    if any(x in path for x in (
        "/drm/",
        "drm",
        "widevine",
        "mediadrm",
        "clearkey",
        "oemcrypto",
        "liboemcrypto",
        "libwv",
        "drmservice",
    )):
        return "DRM"

    # --------------------------------------------------------
    # eSIM / EUICC
    # --------------------------------------------------------

    if any(x in path for x in (
        "euicc",
        "esim",
        "e-sim",
        "eid",
        "euiccpartnerapp",
    )):
        return "eSIM / EUICC"

    # --------------------------------------------------------
    # Fingerprint / biometric
    # --------------------------------------------------------

    if any(x in path for x in (
        "fingerprint",
        "biometric",
        "gatekeeper",
        "fpc",
        "goodix",
        "syna_fp",
        "trustonic",
        "keymaster",
        "keymint",
        "gf_ca",
        "gf_hal",
        "hfmanager",
        "hfmanagerwrapper",
    )):
        return "Fingerprint"

    # --------------------------------------------------------
    # Firmware
    # --------------------------------------------------------

    if any(x in path for x in (
        "/firmware/",
        "/firmware",
        "/etc/firmware/",
        "modem.img",
        "md1img",
        "md1dsp",
        "md1arm7",
        "md3img",
        "dsp.img",
        "scp.img",
        "sspm.img",
        "lk.img",
        "tee.img",
        "logo.bin",
        ".mbn",
        ".mdt",
        ".hex",
        ".patch",
        "default_pd_calibration",
        "SwadCalib",
        "SwadParamList",
        "init.insmod",
    )):
        return "Firmware"

    # --------------------------------------------------------
    # GNSS / GPS / Location
    # --------------------------------------------------------

    if any(x in path for x in (
        "/gnss/",
        "/gps/",
        "gnss",
        "gps",
        "agps",
        "lbs",
        "location",
        "gpsd",
        "glgps",
        "mtk_lbs",
        "libmnl.so",
        "MNL_Config",
    )):
        return "GNSS"

    # --------------------------------------------------------
    # Graphics / GPU
    # --------------------------------------------------------

    if any(x in path for x in (
        "/egl/",
        "/vulkan/",
        "vulkan",
        "egl",
        "opengl",
        "graphics",
        "gpu",
        "mali",
        "pvrsrv",
        "imgegl",
        "libgles",
        "libgbm",
        "renderengine",
        "pixelflinger",
        "PVR",
        "pvrocl",
        "srv_um",
        "usc",
        "ged",
        "OpenCL",
        "VkLayer_mtk",
        "imagebuffer",
        "OpenCL",
        "PVR",
        "pixelflinger",
        "libbwc",
        "libged",
        "VkLayer_mtk",
        "PVRMtkutils",
        "PVRScopeServices",
        "srv_um",
        "libusc",
    )):
        return "Graphics"

    # --------------------------------------------------------
    # IMS / RIL / Telephony / Modem userspace
    # --------------------------------------------------------

    if any(x in path for x in (
        "/ims/",
        "ims",
        "ril",
        "radio",
        "mtkradio",
        "mtkril",
        "fusionril",
        "fusionrild",
        "ccci",
        "mdinit",
        "modem",
        "telephony",
        "videotelephony",
        "volte",
        "rcs",
        "mims",
        "ipsec_ims",
        "clientapi",
        "libfile_op",
        "nvram",
        "virtual-spn",
        "spn-conf",
        "carrierconfig",
        "carriersettings",
        "imsi",
        "simlock",
        "sim",
        "imsservice",
        "imsma",
        "mtk_ims",
        "mipc",
        "mnetlink",
        "smsdbvisitor",
        "vendor-apns-conf",
        "apmonitor",
        "ratrconfig",
        "ratconfig",
        "mipc",
        "smsdbvisitor",
        "vendor-apns-conf",
        "apmonitor",
    )):
        return "IMS / RIL / Telephony"

    # --------------------------------------------------------
    # Media / codec
    # --------------------------------------------------------

    if any(x in path for x in (
        "/media/",
        "codec",
        "vcodec",
        "omx",
        "mediacodec",
        "mediaextractor",
        "stagefright",
        "avc",
        "hevc",
        "mpeg",
        "video",
        "vdec",
        "venc",
        "vpu",
        "apuware",
        "mdp",
        "h264dec",
        "h264enc",
        "mp3dec",
        "mp4enc",
        "vp8dec",
        "vp8enc",
        "vp9dec",
        "jpeg-alpha",
        "JpgEncPipe",
        "adpcmdec",
    )):
        return "Media"

    # --------------------------------------------------------
    # NFC
    # --------------------------------------------------------

    if any(x in path for x in (
        "/nfc/",
        "nfc",
        "android.hardware.nfc",
        "pn553",
        "st21",
        "st54",
        "mtk_nfc",
        "secure_element",
    )):
        return "NFC"

    # --------------------------------------------------------
    # Power / Thermal / Battery
    # --------------------------------------------------------

    if any(x in path for x in (
        "/thermal/",
        "thermal",
        "power",
        "mtkpower",
        "powerhal",
        "power-hal",
        "vibrator",
        "haptics",
        "battery",
        "batt_health",
        "charger",
        "fgauge_gm30",
        "fuelgauge",
        "fuelgauged",
        "powerscntbl",
        "mtk_perf",
        "mtkperf",
    )):
        return "Power / Thermal"

    # --------------------------------------------------------
    # Sensors
    # --------------------------------------------------------

    if any(x in path for x in (
        "/sensors/",
        "sensor",
        "sensord",
        "android.hardware.sensors",
        "light",
        "proximity",
        "accelerometer",
        "gyroscope",
        "magnetometer",
        "memtrack",
    )):
        return "Sensors"

    # --------------------------------------------------------
    # USB
    # --------------------------------------------------------

    if any(x in path for x in (
        "/usb/",
        "usb",
        "configfs",
        "gadget",
        "android.hardware.usb",
        "init.mmi.usb",
        "usb_hal",
    )):
        return "USB"

    # --------------------------------------------------------
    # Wi-Fi
    # --------------------------------------------------------

    if any(x in path for x in (
        "/wifi/",
        "wifi",
        "wlan",
        "supplicant",
        "hostapd",
        "libwifi",
        "sarwifi",
        "ram_wifi",
        "wifi_ram",
        "mtk_wifi",
    )):
        return "Wi-Fi"

    # --------------------------------------------------------
    # Trustonic / TEE
    #
    # mcRegistry is a Trustonic secure-world registry. Keep
    # this separate from Fingerprint because it contains
    # multiple trusted applications, not just biometric ones.
    # --------------------------------------------------------

    if any(x in path for x in (
        "/mcregistry/",
        "mcregistry",
        "trustonic",
        "tee",
        "tz",
        "trustlet",
        "drbin",
        "tlbin",
        "tabin",
        "mcgatekeeper",
        "libmc",
        "libtrm.so",
        "libthha.so",
    )):
        return "TEE / Trustonic"

    # --------------------------------------------------------
    # Motorola / Framework / device-specific infrastructure
    # --------------------------------------------------------

    if any(x in path for x in (
        "motorola",
        "moto",
        "mot_",
        "mmi",
        "mydevice",
        "motoactions",
        "motocore",
        "motowifi",
        "motodisplay",
        "motcamera",
        "checkin",
        "cqatest",
        "chipinfo",
        "factory",
        "atci",
        "proprietary",
        "hardware_revisions",
        "mtk_vext_info",
        "special_pws_channel",
        "/vhw.xml",
         "public.libraries.txt",
        
    )):
        return "Motorola / Framework"

    # --------------------------------------------------------    
    # Neural networks / MTK AI
    # --------------------------------------------------------
    if any(x in path for x in (
        "neuralnetwork", 
        "neuron_", 
        "neuropilot", 
        "mdla", 
        "apu",
        "armnn",
        "nir_neon_driver_ndk",
        "tflite_mtk",
        "npagent",
    )):
        return "Neural Networks"

    # --------------------------------------------------------
    # Media / codecs
    # --------------------------------------------------------
    if any(x in path for x in (
        "media.c2", "codec", "omx", "mediacodec", "mpeg",
    )):
        return "Media"

    # --------------------------------------------------------
    # GNSS
    # --------------------------------------------------------
    if any(x in path for x in (
        "mnld", "mnl_", "/mnl", "gnss", "gps",
    )):
        return "GNSS"

    # --------------------------------------------------------
    # MTK modem / telephony
    # --------------------------------------------------------
    if any(x in path for x in (
        "mms@", "mmagent", "gsm0710", "muxreport",
        "mtkril", "rild", "ril", "radio",
        "ecc_list", "ims",
    )):
        return "IMS / RIL / Telephony"
    
    # --------------------------------------------------------
    # TEE / Trustonic
    # --------------------------------------------------------
    if any(x in path for x in (
        "mcregistry", "mcclient", "mcdriver", "tbase",
        "trustlet", "teecommon", "tee.rc",
    )):
        return "TEE / Trustonic"

    # --------------------------------------------------------
    # Audio
    # --------------------------------------------------------
    if any(x in path for x in (
        "audio", "aurisys", "aualgo", "ap_gain", "apdb",
        "sound", "dolby", "besloudness", "rt5512", "mt6660",
    )):
        return "Audio"

    # --------------------------------------------------------
    # Camera / image processing
    # --------------------------------------------------------
    if any(x in path for x in (
        "3a.", "libcam", "camalgo", "aiawb", "aibc",
        "aidepth", "aiselector", "imageio", "dip_",
        "feature_", "mfll", "msnr", "lpcnr", "pdaf",
        "sonyimx", "undistort", "super_night", "jpegtool",
    )):
        return "Camera"

    # --------------------------------------------------------
    # Other / Review
    # --------------------------------------------------------

    return "Other / Review"


# ============================================================
# Entry handling
# ============================================================

def is_entry(line):
    """
    Anything that is not blank and not a comment is treated as
    a proprietary-files entry.

    This deliberately does NOT attempt to understand whether the
    entry itself is valid. We preserve it exactly.
    """

    stripped = line.strip()

    if not stripped:
        return False

    if stripped.startswith("#"):
        return False

    return True


def read_entries(path):
    """
    Read actual proprietary entries while discarding comments
    and blank lines for the organized output.

    Original entry text is preserved exactly except for the
    newline separator.
    """

    entries = []

    with path.open("r", encoding="utf-8", newline="") as f:
        for raw in f:
            line = raw.rstrip("\r\n")

            if is_entry(line):
                entries.append(line)

    return entries


# ============================================================
# Verification
# ============================================================

def verify_entries(original, organized):
    """
    Exact multiset comparison.

    This catches:
      - missing entries
      - added entries
      - changed entries
      - changed flags
      - changed exclusions
      - duplicate-count changes
    """

    original_counts = Counter(original)
    organized_counts = Counter(organized)

    if original_counts == organized_counts:
        return True

    print("\nMISSING FROM ORGANIZED:")
    for entry, count in (original_counts - organized_counts).items():
        print(f"  {count}x {entry}")

    print("\nEXTRA IN ORGANIZED:")
    for entry, count in (organized_counts - original_counts).items():
        print(f"  {count}x {entry}")

    return False


# ============================================================
# Main processing
# ============================================================

def process_file(root, filename):
    source = root / filename
    output = root / (filename + OUTPUT_SUFFIX)

    if not source.exists():
        print(f"ERROR: missing file: {source}")
        return False

    print()
    print("=" * 72)
    print(f"Processing: {filename}")
    print("=" * 72)

    original = read_entries(source)

    print(f"Original entries: {len(original)}")

    buckets = defaultdict(list)

    for entry in original:
        bucket = classify(entry)
        buckets[bucket].append(entry)

    # --------------------------------------------------------
    # Build organized content
    # --------------------------------------------------------

    organized = []

    for bucket in BUCKETS:
        entries = buckets.get(bucket, [])

        if not entries:
            continue

        organized.append(f"# {bucket}")
        organized.append("")

        # Sort actual entries only.
        for entry in sorted(entries, key=str.lower):
            organized.append(entry)

        organized.append("")

    # Remove final blank line from logical comparison.
    organized_text = "\n".join(organized).rstrip() + "\n"

    # --------------------------------------------------------
    # Re-read the entries from what we are about to write.
    # This verifies the generated representation itself.
    # --------------------------------------------------------

    generated_entries = [
        line
        for line in organized_text.splitlines()
        if is_entry(line)
    ]

    if not verify_entries(original, generated_entries):
        print()
        print("ERROR: VERIFICATION FAILED")
        print("The organized file does NOT contain exactly the same")
        print("proprietary entries as the original.")
        print()
        print("NO OUTPUT FILE WAS WRITTEN.")
        return False

    # --------------------------------------------------------
    # Write only after verification succeeds.
    # --------------------------------------------------------

    output.write_text(
        organized_text,
        encoding="utf-8",
        newline="\n",
    )

    # --------------------------------------------------------
    # Summary
    # --------------------------------------------------------

    print(f"Organized entries: {len(generated_entries)}")
    print("Verification: PASS")
    print(f"Output: {output}")

    print()
    print("Subsystem counts:")

    for bucket in BUCKETS:
        count = len(buckets.get(bucket, []))

        if count:
            print(f"  {bucket:<25} {count}")

    # --------------------------------------------------------
    # Review bucket
    # --------------------------------------------------------

    review = buckets.get("Other / Review", [])

    if review:
        print()
        print("-" * 72)
        print(f"OTHER / REVIEW ({len(review)} entries)")
        print("-" * 72)

        for entry in sorted(review, key=str.lower):
            print(entry)

    return True


# ============================================================
# Entry point
# ============================================================

def main():
    root = Path(__file__).resolve().parent

    print()
    print("Cancunn proprietary-files organizer")
    print(f"Directory: {root}")
    print()
    print("This script:")
    print("  - does NOT modify the original files")
    print("  - removes comments/history from organized copies")
    print("  - preserves proprietary entries byte-for-byte")
    print("  - sorts entries by subsystem")
    print("  - verifies the complete entry multiset")
    print()

    success = True

    for filename in FILES:
        if not process_file(root, filename):
            success = False

    print()

    if success:
        print("=" * 72)
        print("ALL FILES PASSED VERIFICATION")
        print("=" * 72)
        print()
        print("Nothing original was changed.")
        print()
        print("Generated:")
        for filename in FILES:
            print(f"  {filename}{OUTPUT_SUFFIX}")
        print()
        print("proprietary-files-motcamera.txt was NOT touched.")
        print()
    else:
        print("=" * 72)
        print("ONE OR MORE FILES FAILED")
        print("=" * 72)
        print()
        print("No original proprietary-files files were modified.")
        sys.exit(1)


if __name__ == "__main__":
    main()
