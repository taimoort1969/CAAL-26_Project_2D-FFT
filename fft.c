#include <stdio.h>
#include <math.h>

#define PI 3.14159265358979323846

typedef struct {
    float real;
    float imag;
} Complex;

// ---- Recursive FFT ----
void recursive_fft(Complex* x, int N) {
    if (N <= 1) return;

    // split even and odd
    Complex even[N/2], odd[N/2];
    for (int i = 0; i < N/2; i++) {
        even[i] = x[2*i];
        odd[i]  = x[2*i + 1];
    }

    recursive_fft(even, N/2);
    recursive_fft(odd,  N/2);

    // butterfly combine
    for (int k = 0; k < N/2; k++) {
        float angle = -2.0f * PI * k / N;
        Complex twiddle = { cosf(angle), sinf(angle) };

        Complex t = {
            twiddle.real * odd[k].real - twiddle.imag * odd[k].imag,
            twiddle.real * odd[k].imag + twiddle.imag * odd[k].real
        };

        x[k].real       = even[k].real + t.real;
        x[k].imag       = even[k].imag + t.imag;
        x[k+N/2].real   = even[k].real - t.real;
        x[k+N/2].imag   = even[k].imag - t.imag;
    }
}

// ---- Bit Reversal ----
int bit_reverse(int x, int log2N) {
    int result = 0;
    for (int i = 0; i < log2N; i++) {
        result = (result << 1) | (x & 1);
        x >>= 1;
    }
    return result;
}

// ---- Array Reorder ----
void reorder_array(Complex* x, int N, int log2N) {
    for (int i = 0; i < N; i++) {
        int j = bit_reverse(i, log2N);
        if (j > i) {
            Complex tmp = x[i];
            x[i] = x[j];
            x[j] = tmp;
        }
    }
}

// ---- Iterative FFT ----
void iterative_fft(Complex* x, int N, int log2N) {
    reorder_array(x, N, log2N);

    for (int stage = 1; stage <= log2N; stage++) {
        int group_size = 1 << stage;
        int half = group_size / 2;

        for (int group = 0; group < N; group += group_size) {
            for (int k = 0; k < half; k++) {
                float angle = -2.0f * PI * k / group_size;
                Complex twiddle = { cosf(angle), sinf(angle) };

                Complex t = {
                    twiddle.real * x[group+k+half].real - twiddle.imag * x[group+k+half].imag,
                    twiddle.real * x[group+k+half].imag + twiddle.imag * x[group+k+half].real
                };

                Complex even = x[group + k];

                x[group+k].real     = even.real + t.real;
                x[group+k].imag     = even.imag + t.imag;
                x[group+k+half].real = even.real - t.real;
                x[group+k+half].imag = even.imag - t.imag;
            }
        }
    }
}

// ---- Print FFT Output ----
void print_fft(Complex* x, int N, const char* label) {
    printf("%s\n", label);
    for (int i = 0; i < N; i++) {
        printf("X[%d] = (%8.4f, %8.4f)\n", i, x[i].real, x[i].imag);
    }
    printf("\n");
}

void print_twiddle(int N) {
    printf("Twiddle Factors for N=%d:\n", N);
    for (int k = 0; k < N/2; k++) {
        float angle = -2.0f * PI * k / N;
        printf("k=%d real=%7.4f imag=%7.4f\n", k, cosf(angle), sinf(angle));
    }
    printf("\n");
}

void print_reorder(int N) {
    printf("Array Reordering for N=%d:\n", N);
    Complex x[N];
    for (int i = 0; i < N; i++) {
        x[i].real = i;
        x[i].imag = 0;
    }
    int log2N = 0;
    int tmp = N;
    while (tmp > 1) { log2N++; tmp >>= 1; }
    reorder_array(x, N, log2N);
    printf("Reordered indices: [");
    for (int i = 0; i < N; i++) {
        if (i < N-1) printf("%.0f,", x[i].real);
        else printf("%.0f", x[i].real);
    }
    printf("]\n\n");
}
int main() {
    unsigned long start, end;

    printf("========== TWIDDLE FACTORS ==========\n");
    print_twiddle(8);

    printf("========== ARRAY REORDERING ==========\n");
    print_reorder(8);

    // ========== N=8 ==========
    printf("========== FFT N=8 ==========\n");

    Complex r8[8] = {{1,0},{2,0},{3,0},{4,0},{5,0},{6,0},{7,0},{8,0}};
    Complex i8[8] = {{1,0},{2,0},{3,0},{4,0},{5,0},{6,0},{7,0},{8,0}};

    __asm__ volatile ("csrr %0, cycle" : "=r"(start));
    recursive_fft(r8, 8);
    __asm__ volatile ("csrr %0, cycle" : "=r"(end));
    printf("Recursive FFT N=8 cycles: %lu\n", end - start);
    print_fft(r8, 8, "Recursive FFT N=8 input=[1..8]:");

    __asm__ volatile ("csrr %0, cycle" : "=r"(start));
    iterative_fft(i8, 8, 3);
    __asm__ volatile ("csrr %0, cycle" : "=r"(end));
    printf("Iterative FFT N=8 cycles: %lu\n", end - start);
    print_fft(i8, 8, "Iterative FFT N=8 input=[1..8]:");

    // ========== N=16 ==========
    printf("========== FFT N=16 ==========\n");

    Complex r16[16], i16[16];
    for (int i = 0; i < 16; i++) {
        r16[i].real = i16[i].real = i + 1;
        r16[i].imag = i16[i].imag = 0;
    }

    __asm__ volatile ("csrr %0, cycle" : "=r"(start));
    recursive_fft(r16, 16);
    __asm__ volatile ("csrr %0, cycle" : "=r"(end));
    printf("Recursive FFT N=16 cycles: %lu\n", end - start);
    print_fft(r16, 16, "Recursive FFT N=16 input=[1..16]:");

    __asm__ volatile ("csrr %0, cycle" : "=r"(start));
    iterative_fft(i16, 16, 4);
    __asm__ volatile ("csrr %0, cycle" : "=r"(end));
    printf("Iterative FFT N=16 cycles: %lu\n", end - start);
    print_fft(i16, 16, "Iterative FFT N=16 input=[1..16]:");

    // ========== N=32 ==========
    printf("========== FFT N=32 ==========\n");

    Complex r32[32], i32[32];
    for (int i = 0; i < 32; i++) {
        r32[i].real = i32[i].real = i + 1;
        r32[i].imag = i32[i].imag = 0;
    }

    __asm__ volatile ("csrr %0, cycle" : "=r"(start));
    recursive_fft(r32, 32);
    __asm__ volatile ("csrr %0, cycle" : "=r"(end));
    printf("Recursive FFT N=32 cycles: %lu\n", end - start);
    print_fft(r32, 32, "Recursive FFT N=32 input=[1..32]:");

    __asm__ volatile ("csrr %0, cycle" : "=r"(start));
    iterative_fft(i32, 32, 5);
    __asm__ volatile ("csrr %0, cycle" : "=r"(end));
    printf("Iterative FFT N=32 cycles: %lu\n", end - start);
    print_fft(i32, 32, "Iterative FFT N=32 input=[1..32]:");

    // ========== MEMORY USAGE ==========
    printf("========== MEMORY USAGE ==========\n");
    printf("Recursive FFT N=8  stack: %lu bytes\n", 8UL  * sizeof(Complex) * 3);
    printf("Recursive FFT N=16 stack: %lu bytes\n", 16UL * sizeof(Complex) * 3);
    printf("Recursive FFT N=32 stack: %lu bytes\n", 32UL * sizeof(Complex) * 3);
    printf("Iterative FFT N=8  stack: %lu bytes (fixed)\n", sizeof(Complex) * 8UL  + 48UL);
    printf("Iterative FFT N=16 stack: %lu bytes (fixed)\n", sizeof(Complex) * 16UL + 48UL);
    printf("Iterative FFT N=32 stack: %lu bytes (fixed)\n", sizeof(Complex) * 32UL + 48UL);

    return 0;
}
