.version 9.2
.target sm_86
.address_size 64

.visible .entry vecAdd(
    .param .u64 ptr
) 
{
    .reg .u64 %rd1, %rd2;

    ld.param.u64 %rd1, [ptr];
    mov.u64 %rd2, 67;
    
    st.u64 [%rd1], %rd2;

    ret;
}