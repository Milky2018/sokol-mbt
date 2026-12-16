#include <moonbit.h>
#include <stdio.h>
#include <stdlib.h>

// Keep the native save independent of the launch directory.
static FILE *open_slot(const char *mode) {
#ifdef _WIN32
    const char *home = getenv("USERPROFILE");
#else
    const char *home = getenv("HOME");
#endif
    char path[4096];
    if (!home || snprintf(path, sizeof path, "%s/.tankle-astra.json", home) >= (int)sizeof path) return NULL;
    return fopen(path, mode);
}

MOONBIT_FFI_EXPORT moonbit_bytes_t tankle_load(void) {
    FILE *f = open_slot("rb");
    if (!f) return moonbit_make_bytes(0, 0);
    fseek(f, 0, SEEK_END);
    long size = ftell(f);
    rewind(f);
    if (size < 0 || size > 1000000) size = 0;
    moonbit_bytes_t data = moonbit_make_bytes((int)size, 0);
    if (fread(data, 1, size, f) != (size_t)size) perror("Tankle load");
    fclose(f);
    return data;
}

MOONBIT_FFI_EXPORT int32_t tankle_save(moonbit_bytes_t data) {
    FILE *f = open_slot("wb");
    if (!f) return 0;
    size_t n = Moonbit_array_length(data);
    int written = fwrite(data, 1, n, f) == n;
    return fclose(f) == 0 && written;
}
