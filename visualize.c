#define STB_IMAGE_IMPLEMENTATION
#include "stb_image.h"
#define STB_IMAGE_WRITE_IMPLEMENTATION
#include "stb_image_write.h"
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <math.h>

int main() {
    // 1. Open the binary file
    FILE *f = fopen("fft_result.bin", "rb");
    if (!f) {
        printf("Error: Could not open fft_result.bin\n");
        return 1;
    }

    // 2. Read dimensions (Header)
    int width, height;
    fread(&width, sizeof(int), 1, f);
    fread(&height, sizeof(int), 1, f);
    
    int num_pixels = width * height;

    // 3. Allocate memory for floats
    float *mag = (float *)malloc(num_pixels * sizeof(float));
    float *edge = (float *)malloc(num_pixels * sizeof(float));

    // 4. Read the float arrays
    fread(mag, sizeof(float), num_pixels, f);
    fread(edge, sizeof(float), num_pixels, f);
    fclose(f);

    // 5. Allocate memory for image pixels (0-255)
    uint8_t *mag_img = (uint8_t *)malloc(num_pixels);
    uint8_t *edge_img = (uint8_t *)malloc(num_pixels);

    // 6. Find maximum values for normalization
    float max_mag = 0, max_edge = 0;
    for (int i = 0; i < num_pixels; i++) {
        if (mag[i] > max_mag) max_mag = mag[i];
        if (edge[i] > max_edge) max_edge = edge[i];
    }

    // 7. Normalize floats to 8-bit grayscale pixels
    for (int i = 0; i < num_pixels; i++) {
        mag_img[i] = (uint8_t)((mag[i] / max_mag) * 255.0f);
        edge_img[i] = (uint8_t)((edge[i] / max_edge) * 255.0f);
    }

    // 8. Write the PNG files
    stbi_write_png("spectrum.png", width, height, 1, mag_img, width);
    stbi_write_png("edges.png", width, height, 1, edge_img, width);

    // 9. Clean up
    free(mag);
    free(edge);
    free(mag_img);
    free(edge_img);

    printf("Success! Generated spectrum.png and edges.png\n");
    return 0;
}