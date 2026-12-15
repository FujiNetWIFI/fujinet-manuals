/* mounter.c -- the host slots, the tapes on
   the first host, and the one chosen put in
   slot 1 and booted */
#include <stdio.h>
#include <string.h>
#include <fujinet-fuji.h>
#include <fujinet-zxspectrum.h>

#define DIR "/zx/run/"

static HostSlot hosts[8];
static char names[9][33];
static char path[MAX_FILENAME_LEN];

int main(void)
{
  uint8_t i, n, k, state;

  if (!fuji_zx_present()) {
    printf("No FujiNet card.\n");
    return 1;
  }
  fuji_get_host_slots(hosts, 8);
  printf("\fHost slots\n");
  for (i = 0; i < 8; i++)
    printf(" %u %s\n", i + 1,
           hosts[i][0] ? (char *) hosts[i]
                       : "-");

  printf("\nTapes in %s%s\n", hosts[0], DIR);
  fuji_mount_host_slot(0);
  fuji_open_directory_filter(0, DIR,
                             "*.tap");
  for (n = 0; n < 9; n++) {
    fuji_read_directory(32, 0, names[n]);
    if (names[n][1] == FUJI_DIR_EOF)
      break;               /* the end */
    printf(" %u %s\n", n + 1, names[n]);
  }
  fuji_close_directory();
  if (!n)
    return 1;

  printf("Which one? ");
  do
    k = getk() - '1';
  while (k >= n);
  printf("%s\n", names[k]);

  strcpy(path, DIR);
  strcat(path, names[k]);
  fuji_set_device_filename(
    FUJI_DISK_MODE_READ, 0, 0, path);
  /* slot 1's image goes to the card */
  fuji_mount_disk_image(0,
                        FUJI_DISK_MODE_READ);
  do
    state = fuji_zx_boot_state();
  while (state == FUJI_ZX_BOOT_XFER);
  if (state != FUJI_ZX_BOOT_READY) {
    printf("The card can't boot it.\n");
    return 1;
  }
  printf("Booting it.\n");
  fuji_zx_reset(FUJI_ZX_RESET_BOOT);
  return 1;                /* not reached */
}
