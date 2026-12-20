#import "lib.typ": *

#let results = json("/programmers-guide/ref/results.json")

#chapter("The Command Reference", cols: 2, span: 1, label: <reference>)[
This part is every command the FujiNet answers the Channel F: what each one takes, what it
gives back, how it fails, and an example of its use. The list is the FujiNet firmware's own,
read from its source at #hx("0688d54c1"); the guide's #hx("tools/cmdcheck.py") checks that
nothing is missing and nothing extra.
#ix("command reference")

#sect("How to read a card")
#lead[The head] gives the command's name, its code on the green chip, the device it is sent
to, NPARAM, and how many bytes the request and its reply take.

#lead[Parameters, in order] are what follow the command on the TX page. Each one goes as its
size, one byte, and then its value, low byte first: the library's #hx("PARB") sends a one-byte
parameter as 1 and the byte. A parameter's range is what the FujiNet accepts.

#lead[Data after the parameters] is the request's own data, after the last parameter, as it
goes, with no size byte.

#lead[Reply] is what the FujiNet answers, at \$F800 where the cartridge puts it, with the
length at \$FC04-\$FC05. ACK alone means the command was done and has nothing to say.

#lead[Fails] lists what makes the FujiNet answer NAK, or not answer.

#lead[On the Channel F] is anything this cartridge changes: the request may be at most 320
bytes, and the reply 1K.
#ix("limits", sub: "request and reply")

#lead[Example] is a fragment of a program, written with the guide's library. Each one was put
into a small program of its own (#hx("ref/skel.asm")), assembled, and run on the rig against a
FujiNet, in the order of this reference, on a fresh memory card. #lead[In the rig] is what it
got back there.

#sect("The devices")
#ftable(columns: (18%, 1fr),
  [Device], [Is],
  [\$70], [the FujiNet itself: WiFi, hosts, folders, mounting and booting, app keys, and
    Base64, hashing and QR codes],
  [\$71-\$78], [the network devices N1: to N8:, each a connection to a URL],
  [\$45], [the clock],
  [\$31-\$38], [the disk drives, D1: to D8:, each the image in a device slot],
  [\$40], [the printer],
  [\$50], [the modem],
)
]

#chapter("The FujiNet, Device $70", cols: 2, span: 1, label: <ref-fuji>)[
Device \$70 is the FujiNet as a whole: the commands that CONFIG is made of, and the services a
program may want along the way. Its commands come in families, which this section keeps
together.
#ix("device $70")

#ref-section("FUJINET", (
  ("The adapter and WiFi", ("FUJI_DEVICE_READY", "FUJI_STATUS", "FUJI_RESET",
    "FUJI_GET_ADAPTERCONFIG", "FUJI_GET_ADAPTERCONFIG_EXTENDED", "FUJI_GET_WIFI_ENABLED",
    "FUJI_GET_WIFISTATUS", "FUJI_SCAN_NETWORKS", "FUJI_GET_SCAN_RESULT", "FUJI_GET_SSID",
    "FUJI_SET_SSID")),
  ("Hosts", ("FUJI_READ_HOST_SLOTS", "FUJI_WRITE_HOST_SLOTS", "FUJI_MOUNT_HOST",
    "FUJI_UNMOUNT_HOST", "FUJI_GET_HOST_PREFIX", "FUJI_SET_HOST_PREFIX")),
  ("Folders", ("FUJI_OPEN_DIRECTORY", "FUJI_READ_DIR_ENTRY", "FUJI_GET_DIRECTORY_POSITION",
    "FUJI_SET_DIRECTORY_POSITION", "FUJI_CLOSE_DIRECTORY")),
  ("Device slots, mounting and booting", ("FUJI_READ_DEVICE_SLOTS",
    "FUJI_WRITE_DEVICE_SLOTS", "FUJI_SET_DEVICE_FULLPATH", "FUJI_GET_DEVICE_FULLPATH",
    "FUJI_MOUNT_IMAGE", "FUJI_UNMOUNT_IMAGE", "FUJI_MOUNT_ALL", "FUJI_SET_BOOT_MODE",
    "FUJI_CONFIG_BOOT", "FUJI_NEW_DISK", "FUJI_COPY_FILE")),
  ("App keys", ("FUJI_OPEN_APPKEY", "FUJI_WRITE_APPKEY", "FUJI_READ_APPKEY",
    "FUJI_CLOSE_APPKEY")),
  ("Random numbers", ("FUJI_RANDOM_NUMBER", "FUJI_GENERATE_GUID")),
  ("Base64", ("FUJI_BASE64_ENCODE_INPUT", "FUJI_BASE64_ENCODE_COMPUTE",
    "FUJI_BASE64_ENCODE_LENGTH", "FUJI_BASE64_ENCODE_OUTPUT", "FUJI_BASE64_DECODE_INPUT",
    "FUJI_BASE64_DECODE_COMPUTE", "FUJI_BASE64_DECODE_LENGTH", "FUJI_BASE64_DECODE_OUTPUT")),
  ("Hashes", ("FUJI_HASH_INPUT", "FUJI_HASH_COMPUTE", "FUJI_HASH_COMPUTE_NO_CLEAR",
    "FUJI_HASH_LENGTH", "FUJI_HASH_OUTPUT", "FUJI_HASH_CLEAR")),
  ("QR codes", ("FUJI_QRCODE_INPUT", "FUJI_QRCODE_ENCODE", "FUJI_QRCODE_LENGTH",
    "FUJI_QRCODE_OUTPUT")),
), results: results)
]

#chapter("The Network, Devices $71 to $78", cols: 2, span: 1, label: <ref-net>)[
Each of the eight network devices, N1: to N8: at \$71 to \$78, is one connection, opened to a
URL: a TCP or UDP socket, a web page, a file on a TNFS, FTP or SMB server. A program opens
one, reads and writes it, asks its status, and closes it. The examples use N1:, \$71.
#ix("network devices")

#ref-section("NETWORK", (
  ("Opening, reading, writing", ("NET_OPEN", "NET_STATUS", "NET_READ", "NET_WRITE",
    "NET_CLOSE")),
  ("JSON and XML", ("NET_SET_PARSER", "NET_PARSE", "NET_QUERY")),
  ("Settings", ("NET_SET_PARAMETER", "NET_TRANSLATION", "NET_SET_EOL", "NET_SET_INT_RATE",
    "NET_SET_HTTP_MODE", "NET_USERNAME", "NET_PASSWORD", "NET_SET_DESTINATION")),
  ("Files and folders", ("NET_SEEK", "NET_TELL", "NET_GETCWD", "NET_CHDIR", "NET_RENAME",
    "NET_DELETE", "NET_LOCK", "NET_UNLOCK", "NET_MKDIR", "NET_RMDIR")),
  ("Being a server", ("NET_ACCEPT", "NET_GET_REMOTE", "NET_CLOSE_CLIENT")),
), results: results)
]

#chapter("The Clock, Device $45", cols: 2, span: 1, label: <ref-clock>)[
The FujiNet keeps the time from the network, and gives it in the forms the computers it
serves want. On the Channel F, which has no clock of its own, any of them will do; the
general form (\$47) and the ISO strings are the easiest to use.
#ix("clock")

#ref-section("CLOCK", (), results: results)
]

#chapter("The Disks, Devices $31 to $38", cols: 2, span: 1, label: <ref-disk>)[
Each disk drive is the image mounted in one of the FujiNet's device slots, read and written
by the sector. The Channel F has no disk system, but a program can keep its own data on an
image this way.
#ix("disks")

#ref-section("DISK", (), results: results)
]

#chapter("The Printer, Device $40", cols: 2, span: 1, label: <ref-printer>)[
The FujiNet's printer turns what it is sent into a printout, a file the FujiNet keeps rather
than paper. The printer emulated, and so the file's form, is chosen in the FujiNet's
settings.
#ix("printer")

#ref-section("PRINTER", (), results: results)
]

#chapter("The Modem, Device $50", cols: 2, span: 1, label: <ref-modem>)[
The FujiNet's modem is a Hayes modem on the network: AT commands dial a host and port, and
from then on the connection is a stream of bytes.
#ix("modem")

#ref-section("MODEM", (), results: results)
]
