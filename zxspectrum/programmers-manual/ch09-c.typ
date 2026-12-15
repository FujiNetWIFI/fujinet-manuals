#import "lib.typ": *

#opener(9, "C, with the FujiNet library", label: <c>,
  desc: [z88dk and fujinet-lib's zxspectrum target],
  keys: ([*zcc +zx*], [*fuji_get_host_slots*, *fuji_open_directory_filter*],
    [*fuji_mount_disk_image*, *fuji_zx_reset*], [*network_open*, *network_json_query*],
    [*network_status*, *network_read_nb*, *network_write*]))

FujiNet's C library, fujinet-lib, gives every computer FujiNet serves the same calls: the
_fuji_ calls for host and device slots, and the _network_ calls for N: devices. Its
*zxspectrum* target does them through the card's mailbox, exactly as #chref(<mailbox>) did by
hand, and adds a few calls of the card's own. The C compiler is z88dk's.
#ix("fujinet-lib") #ix("z88dk") #ix("C")

#maychange[The library's *zxspectrum* target is still being merged into fujinet-lib, and it
  may change on the way.]

#sect("Building")
With z88dk installed and fujinet-lib built for the Spectrum (*make zxspectrum*), a program
compiles to a tape with one line:

#lst("zcc +zx -create-app -O2 -I$FNLIB/include \\",
     "  -I$FNLIB/bus/zxspectrum prog.c \\",
     "  -L$FNLIB/r2r/zxspectrum \\",
     "  -lfujinet.zxspectrum.lib -lndos -o prog.bin")

*-create-app* makes prog.tap, with a BASIC loader, ready for CONFIG. The library's name needs
its *.lib* on the end, or zcc says it can't find it. z88dk's own console prints in 64 columns,
in half-width characters, as the screens in this chapter show.

#sect("Slots, folders and booting")
This program lists the host slots, then the tapes in a folder of the first host, and puts the
one you choose in slot 1 and loads it, as CONFIG would:

#listing("c/mounter.c")

*fuji_open_directory_filter()* lists only names that match *\*.tap*. Each
*fuji_read_directory()* gives one name, and the list ends with a name whose second byte is
7Fh, *FUJI_DIR_EOF*. Then *fuji_set_device_filename()* and *fuji_mount_disk_image()* on slot 0
(device slot 1) have the FujiNet send the tape to the card, and *fuji_mount_disk_image()*
returns only when the card has all of it. The loop on *fuji_zx_boot_state()* makes sure it
arrived, and *fuji_zx_reset(FUJI_ZX_RESET_BOOT)* resets the Spectrum into it: the program never
gets past that line.

#scr("c-mounter-1", [mounter, waiting for a choice], label: <mounter1>)

Choosing 1 there loaded #chref(<mailbox>)'s *fujiinfo*, whose screen is #figref(<fujiinfo>).

#sect("A page of JSON")
Many services on the internet answer in JSON. The FujiNet can take a JSON answer apart itself,
so that a Spectrum program asks only for the values it wants, by their path:

#listing("c/weather.c")

*network_open()* fetches the page, *network_json_parse()* has the FujiNet read it as JSON,
and each *network_json_query()* returns the value at a path such as
#b("/current/temperature_2m") as text. #figref(<weather>) is the result for the book's test page,
which was a copy of an answer from a weather service.
#ix("JSON")

#scr("c-weather", [weather], label: <weather>)

#sect("netcat again")
The same program as #chref(<network>)'s, in C:

#listing("c/netcat.c")

*network_status()* says how many bytes are waiting and whether the connection is still
there; *network_read_nb()* reads what is waiting without waiting for more. The
*intrinsic_halt()* at the top of the loop is #chref(<network>)'s *HALT*: without it, keys go
missing. z88dk's *getk()* gives 10 for ENTER, so the program turns it into 13 before sending
it. #figref(<netcat-c>) is the screen after one line.

#scr("c-netcat", [netcat, in C], label: <netcat-c>)

#sect("The card's own calls")
#ztable(columns: (44%, 1fr), size: 8pt,
  [Call], [Does],
  [fuji_zx_present()], [true if the card is there and speaks this library's language],
  [fuji_zx_model()], [the model it found: 1 48K, 2 128K, 3 +3],
  [fuji_zx_boot_state()], [fetching an image: 0 idle, 1 under way, 2 ready, 80h failed],
  [fuji_zx_boot_percent()], [how far, 0 to 100],
  [fuji_zx_boot_error()], [why it failed],
  [fuji_zx_reset(t)], [RESET: *FUJI_ZX_RESET_BASIC*, *\_CONFIG* or *\_BOOT*],
  [fuji_zx_settings()], [the settings, as #chref(<cardcmd>)],
  [fuji_zx_forced_off()], [the settings the switches hold off],
  [fuji_zx_set_settings(on, off)], [SETTINGS],
)
#ix("fuji_zx_reset")

#exercises(
  [Change *mounter* to list snapshots (*\*.z80*) instead of tapes.],
  [Add the wind's direction to *weather*: its path is #b("/current/wind_direction_10m"), if the
    service is asked for it.],
  [What does *mounter* print on a Spectrum whose SD card has no folder #b("/zx/run/")?],
)
