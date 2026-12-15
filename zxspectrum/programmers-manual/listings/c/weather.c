/* weather.c -- the weather, from a JSON
   page, through the N: device's parser */
#include <stdio.h>
#include <fujinet-network.h>

#define URL "N:HTTP://127.0.0.1:8096" \
            "/weather.json"

static char value[64];

/* The value at path, or "?" */
static char *get(char *path)
{
  if (network_json_query(URL, path,
                         value) < 1)
    return "?";
  return value;
}

static void show(char *name, char *path,
                 char *units)
{
  printf("%-12s%s ", name, get(path));
  printf("%s\n", get(units));
}

int main(void)
{
  if (network_open(URL, OPEN_MODE_HTTP_GET,
                   OPEN_TRANS_NONE)
      || network_json_parse(URL)) {
    printf("No weather.\n");
    return 1;
  }
  printf("\fWeather for %s\n", get("/place"));
  printf("at %s\n\n", get("/current/time"));
  show("Temperature",
       "/current/temperature_2m",
       "/current_units/temperature_2m");
  show("Wind", "/current/wind_speed_10m",
       "/current_units/wind_speed_10m");
  show("Humidity",
       "/current/relative_humidity_2m",
       "/current_units/relative_humidity_2m");
  network_close(URL);
  return 0;
}
