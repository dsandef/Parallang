define void @exit(i32 %exitcode) alwaysinline noreturn {
  call void @ExitProcess(i32 %exitcode) ; call winapi to close program
  unreachable
}

define i64 @write(ptr %buf, i64 %count) alwaysinline {
  %chars_written = alloca i32
  %count.i32 = trunc i64 %count to i32
  %handle = call ptr @GetStdHandle(i32 -11)
  call i32 @WriteConsoleA(ptr %handle, ptr %buf, i32 %count.i32, ptr %chars_written, ptr null)
  %nbytes = load i32, ptr %chars_written
  %nbytes.i64 = zext i32 %nbytes to i64
  ret i64 %nbytes.i64
}

define i32 @get_filesize(ptr %name) {
  %handle = call ptr @CreateFileA(ptr %name, i32 -2147483648, i32 0, ptr null, i32 3, i32 128, ptr null) ;get file handle
  %size = alloca i32, i64 1
  call i1 @GetFileSizeEx(ptr %handle, ptr %size)
  call i1 @CloseHandle(ptr %handle)

  %out = load i32, ptr %size

  ret i32 %out
}

define void @read_file(ptr %name, ptr %receiver, i32 %receiver.length) {
  %handle = call ptr @CreateFileA(ptr %name, i32 -2147483648, i32 0, ptr null, i32 3, i32 128, ptr null) ;get file handle

  %bytes_read = alloca i32
  call i32 @ReadFile(ptr %handle, ptr %receiver, i32 %receiver.length, ptr %bytes_read, ptr null)
  call i1 @CloseHandle(ptr %handle)

  ret void
}

define void @_start() {

  ; get the string used to execute current process (.\wpog.ll ###)
  %cmdline = call ptr @GetCommandLineA()
  %argc = call i64 @get_argc(ptr %cmdline)

  ;call i64 @write(ptr @debug.argc, i64 7)
  ;call void @write.i64(i64 %argc)
  
  %argv_array = alloca ptr, i64 %argc
  call void @get_argv(ptr %cmdline, i64 %argc, ptr %argv_array)

  
  


  
  %exitcode = call i64 @main(i64 %argc, ptr %argv_array)
  %exitcode.i32 = trunc i64 %exitcode to i32
  call void @exit(i32 %exitcode.i32)
  unreachable
}

define void @__chkstk() {
  ret void
}

define i64 @get_argc(ptr %str) {
  br label %loop
loop:
  %count = phi i64 [ 0, %0 ], [ %count.next, %loop ]
  %is_block_last = phi i1 [ 0, %0], [ %is_block, %loop]
  %i = phi i64 [ 0, %0 ], [ %i.next, %loop ]


  %char.ptr = getelementptr i8, ptr %str, i64 %i
  %char = load i8, ptr %char.ptr

  ; is the thing now block?
  %is_block.notspace = icmp ne i8 %char, 32
  %is_block.notnull = icmp ne i8 %char, 0
  %is_block = and i1 %is_block.notspace, %is_block.notnull

  ; is it a block now and a not a block last time
  %isnt_block_last = icmp eq i1 %is_block_last, 0
  %is_new_block = and i1 %isnt_block_last, %is_block


  %i.next = add i64 %i, 1

  ; add one to counter if we started a new block
  %is_new_block.i64 = zext i1 %is_new_block to i64
  %count.next = add i64 %count, %is_new_block.i64

  %is_null = icmp eq i8 %char, 0

  br i1 %is_null, label %return, label %loop
return:
  ret i64 %count
}

define void @get_argv(ptr %str, i64 %argc, ptr %out) {
entry:
  br label %loop
loop:
  %count = phi i64 [ 0, %entry ], [ %count.next, %loop ]
  %is_block_last = phi i1 [ 0, %entry], [ %is_block, %loop]
  %i = phi i64 [ 0, %entry ], [ %i.next, %loop ]

  %char.ptr = getelementptr i8, ptr %str, i64 %i
  %char = load i8, ptr %char.ptr

  ; is the thing now block?
  %is_block.notspace = icmp ne i8 %char, 32
  %is_block.notnull = icmp ne i8 %char, 0
  %is_block = and i1 %is_block.notspace, %is_block.notnull

  ; is it a block now and a not a block last time
  %isnt_block_last = icmp eq i1 %is_block_last, 0
  %is_new_block = and i1 %isnt_block_last, %is_block

  
  %store_address = getelementptr ptr, ptr %out, i64 %count
  store ptr %char.ptr , ptr %store_address
  

  ; stuff
  %is_new_block.i64 = zext i1 %is_new_block to i64
  %count.next = add i64 %count, %is_new_block.i64
  %i.next = add i64 %i, 1

  %is_last_loop = icmp eq i64 %count.next, %argc

  br i1 %is_last_loop, label %return, label %loop
return:
  ;%out.0.ptr = getelementptr ptr, ptr %out, i64 0
  ;%out.0.ptr.i64 = ptrtoint ptr %out.0.ptr to i64
  ;call void @write.i64(i64 %out.0.ptr.i64)
  ;%out.0 = load ptr, ptr %out.0.ptr
  ;call i64 @write(ptr %out.0, i64 1)

  ;call i64 @write(ptr @debug.ptr1, i64 5)

  ;%out.1.ptr = getelementptr ptr, ptr %out, i64 1
  ;%out.1.ptr.i64 = ptrtoint ptr %out.1.ptr to i64
  ;call void @write.i64(i64 %out.1.ptr.i64) ;print argv ptr to string

  ;call i64 @write(ptr @debug.ptr2, i64 5)

  ;%out.1 = load ptr, ptr %out.1.ptr
  ;%out.1.i64 = ptrtoint ptr %out.1 to i64
  ;call void @write.i64(i64 %out.1.i64) ;print ptr to first char
  ;call i64 @write(ptr %out.1, i64 1) ;print first char in string

  ret void
}

define void @write.i64(i64 %x) {
entry:
  %buf = alloca [21 x i8] ; i64 is of limited size in base 10

  %buf.end = getelementptr i8, ptr %buf, i64 20
  store i8 10, ptr %buf.end
  br label %loop
loop:
  %x.rem = phi i64 [ %x, %entry ], [ %x.red, %loop]
  %i = phi i64 [ 19, %entry ], [ %i.red, %loop ]
  %digit = urem i64 %x.rem, 10
  %digit.byte = trunc i64 %digit to i8
  %digit.char = add i8 %digit.byte, 48

  %buf.slot = getelementptr i8, ptr %buf, i64 %i
  store i8 %digit.char, ptr %buf.slot

  %x.red = udiv i64 %x.rem, 10
  %i.red = sub i64 %i, 1
  %done = icmp eq i64 %x.red, 0
  br i1 %done, label %print, label %loop
print:
  %len = sub i64 21, %i
  call i64 @write(ptr %buf.slot, i64 %len)
  ret void
}

define i64 @parse.i64(ptr %str) {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i.inc, %consume ]
  %result = phi i64 [ 0, %entry ], [ %result.next, %consume ]

  %char.offset = getelementptr i8, ptr %str, i64 %i
  %char = load i8, ptr %char.offset

  %char.i64 = zext i8 %char to i64

  %char_is_digit.lo = icmp uge i8 %char, 48
  %char_is_digit.hi = icmp ule i8 %char, 57
  %char_is_digit = and i1 %char_is_digit.lo, %char_is_digit.hi
  br i1 %char_is_digit, label %consume, label %return
consume:
  %digit = sub i8 %char, 48
  %digit.val = zext i8 %digit to i64
  %result.10 = mul i64 %result, 10
  %result.next = add i64 %result.10, %digit.val

  %i.inc = add i64 %i, 1
  br label %loop
return:

  ret i64 %result
}

define void @write.i32(i32 %x) {
  %x_ = zext i32 %x to i64
  call void @write.i64(i64 %x_)
  ret void
}

define i64 @main(i64 %argc, ptr %argv) {
  %has_int = icmp eq i64 %argc, 2 
  br i1 %has_int, label %compute_square, label %error
error:
  call i64 @write(ptr @error.msg, i64 22) ; print an error msg
  ret i64 1 ; return 1 (error occured)
compute_square:
  ;parse the number provided

  %x.offset = getelementptr ptr, ptr %argv, i64 1 
  %x.ptr = load ptr, ptr %x.offset 



  %f_size = call i32 @get_filesize(ptr %x.ptr)
  %str_size = add i32 %f_size, 1
  %txtfile = alloca i8, i32 %str_size

  call void @read_file(ptr %x.ptr, ptr %txtfile, i32 %f_size)

  %f_size.i64 = zext i32 %f_size to i64
  call i64 @write(ptr %txtfile, i64 %f_size.i64)


  ; init cuda
  %err_cuInit = call i32 @cuInit(i32 0)
  call void @write.i32(i32 %err_cuInit)
  
  ; get device handle
  %dev_handle_p = alloca ptr
  %err_cuDeviceGet = call i32 @cuDeviceGet(ptr %dev_handle_p, i32 0)
  call void @write.i32(i32 %err_cuDeviceGet)
  %dev_handle = load ptr, ptr %dev_handle_p

  ; get context
  %gp_ctx_p = alloca ptr
  %err_cuCtxCreate = call i32 @cuCtxCreate(ptr %gp_ctx_p, ptr null, i32 0, ptr %dev_handle)
  call void @write.i32(i32 %err_cuCtxCreate)
  %gp_ctx = load ptr, ptr %gp_ctx_p

  ; create module
  %gp_module_p = alloca ptr
  %err_cuModuleLoadData = call i32 @cuModuleLoadData(ptr %gp_module_p, ptr %txtfile)
  call void @write.i32(i32 %err_cuModuleLoadData)
  %gp_module = load ptr, ptr %gp_module_p

  ; get callable function from module
  %gp_function_p = alloca ptr
  %err_cuModuleGetFunction = call i32 @cuModuleGetFunction(ptr %gp_function_p, ptr %gp_module, ptr @gp_func_name)
  call void @write.i32(i32 %err_cuModuleGetFunction)
  %gp_function = load ptr, ptr %gp_function_p



  %gout_p = alloca i64, align 8
  call i32 @cuMemAlloc(ptr %gout_p, i64 8)

  %params = alloca ptr, align 8
  store ptr %gout_p, ptr %params

  call i64 @write(ptr @alertation, i64 12)

  ; 3. Launch
  call i32 @cuLaunchKernel(ptr %gp_function, i32 1, i32 1, i32 1, i32 1, i32 1, i32 1, i32 0, ptr null, ptr %params, ptr null)

  call i32 @cuCtxSynchronize()

  ; 4. Copy back. gout_p contains the device pointer, so we load it to pass by value.

  %out = alloca i32

  %gout = load ptr, ptr %gout_p
  call i32 @cuMemcpyDtoH(ptr %out, ptr %gout, i32 8)


  %o = load i64, ptr %out
  call void @write.i64(i64 %o)
  
  call i32 @cuMemFree(ptr %gout)
  call i32 @cuModuleUnload(ptr %gp_module)
  call i32 @cuCtxDestroy(ptr %gp_ctx)



  ret i64 0
}


; winapi references
declare void @ExitProcess(i32)
declare ptr @GetStdHandle(i32)
declare i32 @WriteConsoleA(ptr, ptr, i32, ptr, ptr)
declare ptr @GetCommandLineA()

declare ptr @CreateFileA(ptr, i32, i32, ptr, i32, i32, ptr)
declare i32 @ReadFile(ptr, ptr, i32, ptr, ptr)
declare i1 @GetFileSizeEx(ptr, ptr)
declare i1 @CloseHandle(ptr)

declare i32 @cuInit(i32)
declare i32 @cuDeviceGet(ptr, i32)
declare i32 @cuCtxCreate(ptr, ptr, i32, ptr)
declare i32 @cuModuleLoadData(ptr, ptr)
declare i32 @cuModuleGetFunction(ptr, ptr, ptr)
declare i32 @cuMemAlloc(ptr, i32)
declare i32 @cuMemcpyHtoD(ptr, ptr, i32)
declare i32 @cuLaunchKernel(ptr, i32, i32, i32, i32, i32, i32, i32, ptr, ptr, ptr)
declare i32 @cuCtxSynchronize()
declare i32 @cuMemcpyDtoH(ptr, ptr, i32)
declare i32 @cuMemFree(ptr)
declare i32 @cuModuleUnload(ptr)
declare i32 @cuCtxDestroy(ptr)



;declaration of error message 
@alertation = private constant [12 x i8] c"Alertation!\00"
@gp_func_name = private constant [7 x i8] c"vecAdd\00"
@error.msg = private constant [21 x i8] c"Expected an integer.\00"
@error.outofblock = private constant [28 x i8] c"To many or to few arguments\00"