#include <stdio.h>

// Declare your assembly functions from fft_vectorized.s
extern void vectorized_reorder(float* data, int N, int log2N);
extern void generate_twiddle_vector(int N, float* indices, float* real, float* imag);

int main() {
    int N = 8;
    int log2N = 3;
    float indices[8] = {0, 1, 2, 3, 4, 5, 6, 7};
    float twiddle_r[8], twiddle_i[8];
    float data[16] = {0,0, 1,0, 2,0, 3,0, 4,0, 5,0, 6,0, 7,0}; // Real, Imag pairs

    printf("=== TESTING VECTOR BIT REVERSAL (N=8) ===\n");
    vectorized_reorder(data, N, log2N);
    printf("Reordered Real Parts: ");
    for(int i=0; i<N; i++) printf("%.0f ", data[i*2]);
    printf("\n(Expected: 0 4 2 6 1 5 3 7)\n\n");

    printf("=== TESTING VECTOR TWIDDLES (N=8) ===\n");
    generate_twiddle_vector(N, indices, twiddle_r, twiddle_i);
    for(int i=0; i<N/2; i++) {
        printf("k=%d: Real=%f, Imag=%f\n", i, twiddle_r[i], twiddle_i[i]);
    }
    
    return 0;
}
