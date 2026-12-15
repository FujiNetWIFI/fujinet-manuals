/*
 * MOUNTER.C -- put a disk image into a drive the way CONFIG does: pick
 * a host slot, walk its directories by number, choose an image, and
 * mount it in drive slot 2 (the C1P's drive B), read only.
 *
 *   READ_HOST_SLOTS, MOUNT_HOST, OPEN_DIRECTORY, READ_DIR_ENTRY,
 *   CLOSE_DIRECTORY, SET_DEVICE_FULLPATH, MOUNT_IMAGE,
 *   READ_DEVICE_SLOTS
 */
#include <string.h>
#include <conio.h>
#include <fujinet-fuji.h>

#define PAGE 9         /* entries shown, numbered 1-9 */
#define NAMELEN 20     /* as much of a name as a line shows */
#define DRIVE_B 1      /* drive slots count from 0 */

static HostSlot hosts[8];
static DeviceSlot drives[8];
static char names[PAGE][NAMELEN + 1];
static char path[MAX_FILENAME_LEN];   /* fujinet-lib sends all 256 */

/* A key from 1 to top, asked until one comes. */
static uint8_t ask(const char *question, uint8_t top)
{
  char key;

  cputs(question);
  do
    key = cgetc() - '0';
  while (key < 1 || key > top);
  cprintf("%u\r\n", key);
  return key;
}

int main(void)
{
  uint8_t i, count, host, pick;

  clrscr();
  cputs("MOUNTER\r\n");
  if (!fuji_get_host_slots(hosts, 8)) {
    cputs("NO ANSWER.\r\n");
    return 1;
  }
  for (i = 0; i < 8; i++)
    cprintf("%u %.20s\r\n", i + 1, hosts[i]);
  host = ask("HOST SLOT? ", 8) - 1;
  if (!fuji_mount_host_slot(host)) {
    cputs("THAT HOST WON'T ANSWER.\r\n");
    return 1;
  }

  strcpy(path, "/");
  for (;;) {
    if (!fuji_open_directory2(host, path, "")) {
      cputs("NO SUCH DIRECTORY.\r\n");
      return 1;
    }
    for (count = 0; count < PAGE; count++) {
      if (!fuji_read_directory(NAMELEN, 0, names[count]) ||
          names[count][0] == FUJI_DIR_EOF)
        break;
      names[count][NAMELEN] = 0;
    }
    fuji_close_directory();

    cprintf("\r\n%s\r\n", path);
    for (i = 0; i < count; i++)
      cprintf("%u %s\r\n", i + 1, names[i]);
    if (!count)
      return 1;
    pick = ask("WHICH? ", count);
    strcat(path, names[pick - 1]);
    if (path[strlen(path) - 1] != '/')
      break;                          /* a file, not a directory */
  }

  if (!fuji_set_device_filename(FUJI_DISK_MODE_READ, host, DRIVE_B,
                                path) ||
      !fuji_mount_disk_image(DRIVE_B, FUJI_DISK_MODE_READ)) {
    cputs("IT WOULDN'T MOUNT.\r\n");
    return 1;
  }

  fuji_get_device_slots(drives, 8);
  cputs("\r\nDRIVE SLOTS NOW\r\n");
  for (i = 0; i < 2; i++)
    cprintf("%u %.20s\r\n", i + 1,
            drives[i].file[0] ? (char *) drives[i].file : "EMPTY");
  cputs("MOUNTER DONE");
  for (;;)
    kbhit();                  /* stop here, still reading the keys */
}
