#include <arpa/inet.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static long file_size(const char *path) {
    FILE *file = fopen(path, "rb");
    if (!file) return -1;
    if (fseek(file, 0, SEEK_END) != 0) { fclose(file); return -1; }
    long size = ftell(file);
    fclose(file);
    return size;
}
int main(int argc, char **argv) {
    if (argc < 4 || ((argc - 2) % 2) != 0) {
        fprintf(stderr, "usage: %s output.icns type file [type file ...]\n", argv[0]);
        return 2;
    }

    uint64_t total = 8;
    for (int index = 3; index < argc; index += 2) {
        long size = file_size(argv[index]);
        if (size < 0) { perror(argv[index]); return 1; }
        total += 8 + (uint64_t)size;
    }
    if (total > UINT32_MAX) return 1;

    FILE *output = fopen(argv[1], "wb");
    if (!output) { perror(argv[1]); return 1; }
    uint32_t total_be = htonl((uint32_t)total);
    fwrite("icns", 1, 4, output);
    fwrite(&total_be, 4, 1, output);

    unsigned char buffer[65536];
    for (int index = 2; index < argc; index += 2) {
        const char *type = argv[index];
        const char *path = argv[index + 1];
        long size = file_size(path);
        if (strlen(type) != 4 || size < 0) { fclose(output); return 1; }

        uint32_t chunk_size_be = htonl((uint32_t)size + 8);
        fwrite(type, 1, 4, output);
        fwrite(&chunk_size_be, 4, 1, output);

        FILE *input = fopen(path, "rb");
        if (!input) { perror(path); fclose(output); return 1; }
        size_t count;
        while ((count = fread(buffer, 1, sizeof(buffer), input)) > 0) {
            fwrite(buffer, 1, count, output);
        }
        fclose(input);
    }

    fclose(output);
    return 0;
}
