/* netcat.c -- keys to a TCP server, its
   answers to the screen; BREAK ends it */
#include <stdio.h>
#include <intrinsic.h>
#include <arch/z80.h>
#include <fujinet-network.h>

#define URL "N:TCP://127.0.0.1:8097"

static uint8_t buf[255];

/* CAPS SHIFT and SPACE held: BREAK */
static int brk(void)
{
  return !(z80_inp(0xFEFE) & 1)
      && !(z80_inp(0x7FFE) & 1);
}

int main(void)
{
  uint16_t bw;
  uint8_t c, err;
  int16_t n, i;
  int key;

  if (network_open(URL, OPEN_MODE_RW,
                   OPEN_TRANS_CRLF)) {
    printf("No connection.\n");
    return 1;
  }
  printf("\fConnected. BREAK ends.\n");
  while (!brk()) {
    intrinsic_halt();      /* the ROM reads */
    key = getk();          /* the keys: 0 */
    if (key == '\n')
      key = 13;            /* ENTER */
    if (key == 13 || key >= 32 && key < 128) {
      c = key;
      network_write(URL, &c, 1);
    }
    if (network_status(URL, &bw, &c, &err)
        || !c)
      break;               /* it closed */
    if (!bw)
      continue;
    n = network_read_nb(URL, buf,
                        bw > 255 ? 255 : bw);
    for (i = 0; i < n; i++)
      putchar(buf[i] == 13 ? '\n' : buf[i]);
  }
  network_close(URL);
  printf("\nClosed.\n");
  while (brk())
    ;                      /* BREAK let go */
  return 0;
}
