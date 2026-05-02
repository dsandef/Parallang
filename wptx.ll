.version 7.0
.target sm_80
.address_size 64

.visible .entry vecAdd(
    .param .u64 A,
    .param .u64 B,
    .param .u64 C,
    .param .u32 n
) {
    .reg .pred   %p1;
    .reg .f32    %f<3>;
    .reg .s32    %r<5>;
    .reg .s64    %rd<10>;

    // Get thread index: i = blockIdx.x * blockDim.x + threadIdx.x
    mov.u32         %r1, %ctaid.x;
    mov.u32         %r2, %ntid.x;
    mov.u32         %r3, %tid.x;
    mad.lo.s32      %r4, %r1, %r2, %r3;

    // Load n (vector size)
    ld.param.u32    %r0, [n];
    
    // Check if index is out of bounds (i >= n)
    setp.ge.s32     %p1, %r4, %r0;
    @%p1 bra        END;

    // Convert index to 64-bit for memory addressing
    cvt.s64.s32     %rd1, %r4;
    mul.wide.s32    %rd2, %r4, 4; // float is 4 bytes

    // Compute addresses for A, B, and C
    ld.param.u64    %rd3, [A];
    ld.param.u64    %rd4, [B];
    ld.param.u64    %rd5, [C];
    
    add.s64         %rd6, %rd3, %rd2; // address of A[i]
    add.s64         %rd7, %rd4, %rd2; // address of B[i]
    add.s64         %rd8, %rd5, %rd2; // address of C[i]

    // Load, Add, Store
    ld.global.f32   %f1, [%rd6];
    ld.global.f32   %f2, [%rd7];
    add.f32         %f3, %f1, %f2;
    st.global.f32   [%rd8], %f3;

END:
    ret;
}