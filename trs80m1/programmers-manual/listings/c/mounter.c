/*
 * MOUNTER.C -- put a disk image into a drive the way CONFIG does: pick a
 * host slot, walk its directories by number, choose an image and a
 * drive, mount it. Nothing is typed but numbers, which matters on a
 * Model I that has no lower case and a host whose names do.
 *
 *   READ_HOST_SLOTS, MOUNT_HOST, OPEN_DIRECTORY, READ_DIR_ENTRY,
 *   CLOSE_DIRECTORY, SET_DEVICE_FULLPATH, MOUNT_IMAGE, READ_DEVICE_SLOTS
 */
#include <stdio.h>
#include <string.h>
#include <ctype.h>
#include <conio.h>
#include <fujinet-fuji.h>

#define PAGE 9         /* entries shown, numbered 1-9 */
#define NAMELEN 36

static HostSlot hosts[8];
static DeviceSlot drives[8];
static char names[PAGE][NAMELEN + 1];
static char path[128];
static char answer[8];

/* Prints a name from the FujiNet in upper case: a stock Model I has no
   lower case to show. */
static void show(const char *name)
{
  while (*name)
    putchar(toupper(*name++));
}

/* A number from the keyboard, 0 if it isn't one between 1 and top. */
static uint8_t ask(const char *question, uint8_t top)
{
  uint8_t pick;

  printf("%s", question);
  fgets(answer, sizeof answer, stdin);
  pick = answer[0] - '0';
  return pick >= 1 && pick <= top ? pick : 0;
}

int main(void)
{
  uint8_t i, count, host, pick, drive;

  clrscr();
  printf("MOUNTER\n");
  if (!fuji_get_host_slots(hosts, 8)) {
    printf("THE FUJINET DIDN'T ANSWER.\n");
    return 1;
  }
  for (i = 0; i < 8; i++) {
    printf("%u ", i + 1);
    show((char *) hosts[i]);
    putchar('\n');
  }
  while (!(host = ask("HOST SLOT (1-8)? ", 8)))
    ;
  host--;
  if (!fuji_mount_host_slot(host)) {
    printf("THAT HOST WON'T ANSWER.\n");
    return 1;
  }

  strcpy(path, "/");
  for (;;) {
    if (!fuji_open_directory2(host, path, "")) {
      printf("NO SUCH DIRECTORY.\n");
      return 1;
    }
    for (count = 0; count < PAGE; count++) {
      if (!fuji_read_directory(NAMELEN, 0, names[count]) ||
          names[count][0] == FUJI_DIR_EOF)
        break;
      names[count][NAMELEN] = 0;
    }
    fuji_close_directory();

    printf("\n");
    show(path);
    putchar('\n');
    for (i = 0; i < count; i++) {
      printf("%u ", i + 1);
      show(names[i]);
      putchar('\n');
    }
    if (!count)
      return 1;
    while (!(pick = ask("WHICH? ", count)))
      ;
    strcat(path, names[pick - 1]);
    if (path[strlen(path) - 1] != '/')
      break;                          /* a file, not a directory */
  }

  while (!(drive = ask("INTO WHICH DRIVE SLOT (1-8)? ", 8)))
    ;
  drive--;
  if (!fuji_set_device_filename(1, host, drive, path) ||   /* 1: read only */
      !fuji_mount_disk_image(drive, 1)) {
    printf("IT WOULDN'T MOUNT.\n");
    return 1;
  }

  fuji_get_device_slots(drives, 8);
  printf("\nDRIVE SLOTS NOW\n");
  for (i = 0; i < 4; i++) {
    printf("%u ", i + 1);
    show(drives[i].file[0] ? (char *) drives[i].file : "EMPTY");
    putchar('\n');
  }
  printf("MOUNTER DONE.\n");
  return 0;
}
