/*
 * NETCAT.C -- a TCP connection on the FujiNet's N1: through
 * fujinet-lib: what you type goes out, what comes back goes on the
 * screen. BREAK hangs up.
 *
 *   zcc +trs80 -subtype=disk -create-app -lndos netcat.c fujinet.trs80m1.lib
 */
#include <stdio.h>
#include <string.h>
#include <ctype.h>
#include <conio.h>
#include <fujinet-network.h>

#define BREAK 1
#define PASSES 40     /* keyboard looks between network looks */

static char spec[96] = "N1:TCP://";
static char line[64];
static uint8_t buf[256];

int main(void)
{
  uint16_t waiting;
  uint8_t connected, error;
  int16_t got, i;
  int key;
  char out;
  uint8_t passes = 0;

  clrscr();
  printf("NETCAT IN C FOR THE FUJINET MODEL I CARD\n");
  network_init();
  printf("CONNECT TO (HOST:PORT)? ");
  fgets(line, sizeof line, stdin);
  line[strcspn(line, "\r\n")] = 0;
  strcat(spec, line);

  if (network_open(spec, 12, 0) != FN_ERR_OK) {    /* 12: read and write */
    printf("THE FUJINET COULDN'T OPEN IT.\n");
    return 1;
  }
  printf("CONNECTED. BREAK HANGS UP.\n");

  for (;;) {
    key = getk();
    if (key == BREAK) {
      printf("\nHANGING UP.\n");
      break;
    }
    if (key) {
      out = key;
      network_write(spec, &out, 1);
    }
    /* A network call takes the stock Model I tens of milliseconds, and a
       key pressed and let go meanwhile is never seen: look at the
       keyboard far more often than at the network. */
    if (++passes < PASSES)
      continue;
    passes = 0;
    if (network_status(spec, &waiting, &connected, &error) != FN_ERR_OK)
      break;
    if (waiting) {
      got = network_read(spec, buf, waiting > sizeof buf ? sizeof buf : waiting);
      for (i = 0; i < got; i++)
        if (buf[i] != '\n')            /* the Model I's ENTER already moved down */
          putchar(buf[i] == '\r' ? '\n' : toupper(buf[i]));
    } else if (!connected) {
      printf("\nTHE OTHER END HUNG UP.\n");
      break;
    }
  }
  network_close(spec);
  return 0;
}
