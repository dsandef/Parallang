; ModuleID = 'wpog.ll'
source_filename = "wpog.ll"

@alertation = private constant [12 x i8] c"Alertation!\00"
@gp_func_name = private constant [7 x i8] c"vecAdd\00"
@error.msg = private constant [21 x i8] c"Expected an integer.\00"

; Function Attrs: alwaysinline noreturn
define void @exit(i32 %exitcode) local_unnamed_addr #0 {
  tail call void @ExitProcess(i32 %exitcode)
  unreachable
}

; Function Attrs: alwaysinline
define range(i64 0, 4294967296) i64 @write(ptr %buf, i64 %count) local_unnamed_addr #1 {
  %chars_written = alloca i32, align 4
  %count.i32 = trunc i64 %count to i32
  %handle = tail call ptr @GetStdHandle(i32 -11)
  %1 = call i32 @WriteConsoleA(ptr %handle, ptr %buf, i32 %count.i32, ptr nonnull %chars_written, ptr null)
  %nbytes = load i32, ptr %chars_written, align 4
  %nbytes.i64 = zext i32 %nbytes to i64
  ret i64 %nbytes.i64
}

define i32 @get_filesize(ptr %name) local_unnamed_addr {
  %handle = tail call ptr @CreateFileA(ptr %name, i32 -2147483648, i32 0, ptr null, i32 3, i32 128, ptr null)
  %size = alloca i32, align 4
  %1 = call i1 @GetFileSizeEx(ptr %handle, ptr nonnull %size)
  %2 = call i1 @CloseHandle(ptr %handle)
  %out = load i32, ptr %size, align 4
  ret i32 %out
}

define void @read_file(ptr %name, ptr %receiver, i32 %receiver.length) local_unnamed_addr {
  %handle = tail call ptr @CreateFileA(ptr %name, i32 -2147483648, i32 0, ptr null, i32 3, i32 128, ptr null)
  %bytes_read = alloca i32, align 4
  %1 = call i32 @ReadFile(ptr %handle, ptr %receiver, i32 %receiver.length, ptr nonnull %bytes_read, ptr null)
  %2 = call i1 @CloseHandle(ptr %handle)
  ret void
}

; Function Attrs: noreturn
define void @_start() local_unnamed_addr #2 {
  %cmdline = tail call ptr @GetCommandLineA()
  %argc = tail call i64 @get_argc(ptr %cmdline)
  %argv_array = alloca ptr, i64 %argc, align 8
  call void @get_argv(ptr %cmdline, i64 %argc, ptr nonnull %argv_array)
  %exitcode = call i64 @main(i64 %argc, ptr nonnull %argv_array)
  %exitcode.i32 = trunc nuw nsw i64 %exitcode to i32
  tail call void @ExitProcess(i32 %exitcode.i32)
  unreachable
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none)
define void @__chkstk() local_unnamed_addr #3 {
  ret void
}

; Function Attrs: nofree norecurse nosync nounwind memory(argmem: read)
define i64 @get_argc(ptr readonly captures(none) %str) local_unnamed_addr #4 {
  br label %loop

loop:                                             ; preds = %loop, %0
  %count = phi i64 [ 0, %0 ], [ %count.next, %loop ]
  %is_block_last = phi i1 [ false, %0 ], [ %is_block, %loop ]
  %i = phi i64 [ 0, %0 ], [ %i.next, %loop ]
  %char.ptr = getelementptr i8, ptr %str, i64 %i
  %char = load i8, ptr %char.ptr, align 1
  %1 = and i8 %char, -33
  %is_block = icmp ne i8 %1, 0
  %isnt_block_last = xor i1 %is_block_last, true
  %is_new_block = and i1 %is_block, %isnt_block_last
  %i.next = add i64 %i, 1
  %is_new_block.i64 = zext i1 %is_new_block to i64
  %count.next = add i64 %count, %is_new_block.i64
  %is_null = icmp eq i8 %char, 0
  br i1 %is_null, label %return, label %loop

return:                                           ; preds = %loop
  ret i64 %count
}

; Function Attrs: nofree norecurse nosync nounwind memory(argmem: readwrite)
define void @get_argv(ptr %str, i64 %argc, ptr writeonly captures(none) %out) local_unnamed_addr #5 {
entry:
  br label %loop

loop:                                             ; preds = %loop, %entry
  %count = phi i64 [ 0, %entry ], [ %count.next, %loop ]
  %is_block_last = phi i1 [ false, %entry ], [ %is_block, %loop ]
  %i = phi i64 [ 0, %entry ], [ %i.next, %loop ]
  %char.ptr = getelementptr i8, ptr %str, i64 %i
  %char = load i8, ptr %char.ptr, align 1
  %0 = and i8 %char, -33
  %is_block = icmp ne i8 %0, 0
  %isnt_block_last = xor i1 %is_block_last, true
  %is_new_block = and i1 %is_block, %isnt_block_last
  %store_address = getelementptr ptr, ptr %out, i64 %count
  store ptr %char.ptr, ptr %store_address, align 8
  %is_new_block.i64 = zext i1 %is_new_block to i64
  %count.next = add i64 %count, %is_new_block.i64
  %i.next = add i64 %i, 1
  %is_last_loop = icmp eq i64 %count.next, %argc
  br i1 %is_last_loop, label %return, label %loop

return:                                           ; preds = %loop
  ret void
}

define void @write.i64(i64 %x) local_unnamed_addr {
entry:
  %chars_written.i = alloca i32, align 4
  %buf = alloca [21 x i8], align 1
  %buf.end = getelementptr inbounds nuw i8, ptr %buf, i64 20
  store i8 10, ptr %buf.end, align 1
  br label %loop

loop:                                             ; preds = %loop, %entry
  %x.rem = phi i64 [ %x, %entry ], [ %x.red, %loop ]
  %i = phi i64 [ 19, %entry ], [ %i.red, %loop ]
  %x.rem.frozen = freeze i64 %x.rem
  %x.red = udiv i64 %x.rem.frozen, 10
  %0 = mul i64 %x.red, 10
  %digit.decomposed = sub i64 %x.rem.frozen, %0
  %digit.byte = trunc nuw nsw i64 %digit.decomposed to i8
  %digit.char = or disjoint i8 %digit.byte, 48
  %buf.slot = getelementptr i8, ptr %buf, i64 %i
  store i8 %digit.char, ptr %buf.slot, align 1
  %i.red = add i64 %i, -1
  %done = icmp ult i64 %x.rem, 10
  br i1 %done, label %print, label %loop

print:                                            ; preds = %loop
  %buf.slot.le = getelementptr i8, ptr %buf, i64 %i
  call void @llvm.lifetime.start.p0(ptr nonnull %chars_written.i)
  %1 = trunc i64 %i to i32
  %count.i32.i = sub i32 21, %1
  %handle.i = tail call ptr @GetStdHandle(i32 -11)
  %2 = call i32 @WriteConsoleA(ptr %handle.i, ptr nonnull %buf.slot.le, i32 %count.i32.i, ptr nonnull %chars_written.i, ptr null)
  call void @llvm.lifetime.end.p0(ptr nonnull %chars_written.i)
  ret void
}

; Function Attrs: nofree norecurse nosync nounwind memory(argmem: read)
define i64 @parse.i64(ptr readonly captures(none) %str) local_unnamed_addr #4 {
entry:
  %char1 = load i8, ptr %str, align 1
  %0 = add i8 %char1, -48
  %char_is_digit2 = icmp ult i8 %0, 10
  br i1 %char_is_digit2, label %consume, label %return

consume:                                          ; preds = %entry, %consume
  %1 = phi i8 [ %2, %consume ], [ %0, %entry ]
  %result4 = phi i64 [ %result.next, %consume ], [ 0, %entry ]
  %i3 = phi i64 [ %i.inc, %consume ], [ 0, %entry ]
  %digit.val = zext nneg i8 %1 to i64
  %result.10 = mul i64 %result4, 10
  %result.next = add i64 %result.10, %digit.val
  %i.inc = add i64 %i3, 1
  %char.offset = getelementptr i8, ptr %str, i64 %i.inc
  %char = load i8, ptr %char.offset, align 1
  %2 = add i8 %char, -48
  %char_is_digit = icmp ult i8 %2, 10
  br i1 %char_is_digit, label %consume, label %return

return:                                           ; preds = %consume, %entry
  %result.lcssa = phi i64 [ 0, %entry ], [ %result.next, %consume ]
  ret i64 %result.lcssa
}

define void @write.i32(i32 %x) local_unnamed_addr {
  %chars_written.i.i = alloca i32, align 4
  %buf.i = alloca [21 x i8], align 1
  %x_ = zext i32 %x to i64
  call void @llvm.lifetime.start.p0(ptr nonnull %buf.i)
  %buf.end.i = getelementptr inbounds nuw i8, ptr %buf.i, i64 20
  store i8 10, ptr %buf.end.i, align 1
  br label %loop.i

loop.i:                                           ; preds = %loop.i, %0
  %x.rem.i = phi i64 [ %x_, %0 ], [ %x.red.i, %loop.i ]
  %i.i = phi i64 [ 19, %0 ], [ %i.red.i, %loop.i ]
  %x.rem.i.frozen = freeze i64 %x.rem.i
  %x.red.i = udiv i64 %x.rem.i.frozen, 10
  %1 = mul i64 %x.red.i, 10
  %digit.i.decomposed = sub i64 %x.rem.i.frozen, %1
  %digit.byte.i = trunc nuw nsw i64 %digit.i.decomposed to i8
  %digit.char.i = or disjoint i8 %digit.byte.i, 48
  %buf.slot.i = getelementptr i8, ptr %buf.i, i64 %i.i
  store i8 %digit.char.i, ptr %buf.slot.i, align 1
  %i.red.i = add i64 %i.i, -1
  %done.i = icmp samesign ult i64 %x.rem.i, 10
  br i1 %done.i, label %write.i64.exit, label %loop.i

write.i64.exit:                                   ; preds = %loop.i
  %buf.slot.i.le = getelementptr i8, ptr %buf.i, i64 %i.i
  call void @llvm.lifetime.start.p0(ptr nonnull %chars_written.i.i)
  %2 = trunc i64 %i.i to i32
  %count.i32.i.i = sub i32 21, %2
  %handle.i.i = tail call ptr @GetStdHandle(i32 -11)
  %3 = call i32 @WriteConsoleA(ptr %handle.i.i, ptr nonnull %buf.slot.i.le, i32 %count.i32.i.i, ptr nonnull %chars_written.i.i, ptr null)
  call void @llvm.lifetime.end.p0(ptr nonnull %chars_written.i.i)
  call void @llvm.lifetime.end.p0(ptr nonnull %buf.i)
  ret void
}

define range(i64 0, 2) i64 @main(i64 %argc, ptr readonly captures(none) %argv) local_unnamed_addr {
  %chars_written.i.i = alloca i32, align 4
  %buf.i = alloca [21 x i8], align 1
  %chars_written.i.i.i65 = alloca i32, align 4
  %buf.i.i66 = alloca [21 x i8], align 1
  %chars_written.i.i.i47 = alloca i32, align 4
  %buf.i.i48 = alloca [21 x i8], align 1
  %chars_written.i.i.i29 = alloca i32, align 4
  %buf.i.i30 = alloca [21 x i8], align 1
  %chars_written.i.i.i11 = alloca i32, align 4
  %buf.i.i12 = alloca [21 x i8], align 1
  %chars_written.i.i.i = alloca i32, align 4
  %buf.i.i = alloca [21 x i8], align 1
  %bytes_read.i = alloca i32, align 4
  %size.i = alloca i32, align 4
  %chars_written.i5 = alloca i32, align 4
  %chars_written.i1 = alloca i32, align 4
  %chars_written.i = alloca i32, align 4
  %has_int = icmp eq i64 %argc, 2
  br i1 %has_int, label %compute_square, label %error

common.ret:                                       ; preds = %write.i64.exit, %error
  %common.ret.op = phi i64 [ 1, %error ], [ 0, %write.i64.exit ]
  ret i64 %common.ret.op

error:                                            ; preds = %0
  call void @llvm.lifetime.start.p0(ptr nonnull %chars_written.i5)
  %handle.i6 = tail call ptr @GetStdHandle(i32 -11)
  %1 = call i32 @WriteConsoleA(ptr %handle.i6, ptr nonnull @error.msg, i32 22, ptr nonnull %chars_written.i5, ptr null)
  call void @llvm.lifetime.end.p0(ptr nonnull %chars_written.i5)
  br label %common.ret

compute_square:                                   ; preds = %0
  %x.offset = getelementptr i8, ptr %argv, i64 8
  %x.ptr = load ptr, ptr %x.offset, align 8
  call void @llvm.lifetime.start.p0(ptr nonnull %size.i)
  %handle.i9 = tail call ptr @CreateFileA(ptr %x.ptr, i32 -2147483648, i32 0, ptr null, i32 3, i32 128, ptr null)
  %2 = call i1 @GetFileSizeEx(ptr %handle.i9, ptr nonnull %size.i)
  %3 = call i1 @CloseHandle(ptr %handle.i9)
  %out.i = load i32, ptr %size.i, align 4
  call void @llvm.lifetime.end.p0(ptr nonnull %size.i)
  %str_size = add i32 %out.i, 1
  %4 = zext i32 %str_size to i64
  %txtfile = alloca i8, i64 %4, align 1
  call void @llvm.lifetime.start.p0(ptr nonnull %bytes_read.i)
  %handle.i10 = call ptr @CreateFileA(ptr %x.ptr, i32 -2147483648, i32 0, ptr null, i32 3, i32 128, ptr null)
  %5 = call i32 @ReadFile(ptr %handle.i10, ptr nonnull %txtfile, i32 %out.i, ptr nonnull %bytes_read.i, ptr null)
  %6 = call i1 @CloseHandle(ptr %handle.i10)
  call void @llvm.lifetime.end.p0(ptr nonnull %bytes_read.i)
  call void @llvm.lifetime.start.p0(ptr nonnull %chars_written.i1)
  %handle.i2 = call ptr @GetStdHandle(i32 -11)
  %7 = call i32 @WriteConsoleA(ptr %handle.i2, ptr nonnull %txtfile, i32 %out.i, ptr nonnull %chars_written.i1, ptr null)
  call void @llvm.lifetime.end.p0(ptr nonnull %chars_written.i1)
  %err_cuInit = call i32 @cuInit(i32 0)
  %x_.i = zext i32 %err_cuInit to i64
  call void @llvm.lifetime.start.p0(ptr nonnull %buf.i.i)
  %buf.end.i.i = getelementptr inbounds nuw i8, ptr %buf.i.i, i64 20
  store i8 10, ptr %buf.end.i.i, align 1
  br label %loop.i.i

loop.i.i:                                         ; preds = %loop.i.i, %compute_square
  %x.rem.i.i = phi i64 [ %x_.i, %compute_square ], [ %x.red.i.i, %loop.i.i ]
  %i.i.i = phi i64 [ 19, %compute_square ], [ %i.red.i.i, %loop.i.i ]
  %x.rem.i.i.frozen = freeze i64 %x.rem.i.i
  %x.red.i.i = udiv i64 %x.rem.i.i.frozen, 10
  %8 = mul i64 %x.red.i.i, 10
  %digit.i.i.decomposed = sub i64 %x.rem.i.i.frozen, %8
  %digit.byte.i.i = trunc nuw nsw i64 %digit.i.i.decomposed to i8
  %digit.char.i.i = or disjoint i8 %digit.byte.i.i, 48
  %buf.slot.i.i = getelementptr i8, ptr %buf.i.i, i64 %i.i.i
  store i8 %digit.char.i.i, ptr %buf.slot.i.i, align 1
  %i.red.i.i = add i64 %i.i.i, -1
  %done.i.i = icmp samesign ult i64 %x.rem.i.i, 10
  br i1 %done.i.i, label %write.i32.exit, label %loop.i.i

write.i32.exit:                                   ; preds = %loop.i.i
  %buf.slot.i.i.le = getelementptr i8, ptr %buf.i.i, i64 %i.i.i
  call void @llvm.lifetime.start.p0(ptr nonnull %chars_written.i.i.i)
  %9 = trunc i64 %i.i.i to i32
  %count.i32.i.i.i = sub i32 21, %9
  %handle.i.i.i = call ptr @GetStdHandle(i32 -11)
  %10 = call i32 @WriteConsoleA(ptr %handle.i.i.i, ptr nonnull %buf.slot.i.i.le, i32 %count.i32.i.i.i, ptr nonnull %chars_written.i.i.i, ptr null)
  call void @llvm.lifetime.end.p0(ptr nonnull %chars_written.i.i.i)
  call void @llvm.lifetime.end.p0(ptr nonnull %buf.i.i)
  %dev_handle_p = alloca ptr, align 8
  %err_cuDeviceGet = call i32 @cuDeviceGet(ptr nonnull %dev_handle_p, i32 0)
  %x_.i13 = zext i32 %err_cuDeviceGet to i64
  call void @llvm.lifetime.start.p0(ptr nonnull %buf.i.i12)
  %buf.end.i.i14 = getelementptr inbounds nuw i8, ptr %buf.i.i12, i64 20
  store i8 10, ptr %buf.end.i.i14, align 1
  br label %loop.i.i15

loop.i.i15:                                       ; preds = %loop.i.i15, %write.i32.exit
  %x.rem.i.i16 = phi i64 [ %x_.i13, %write.i32.exit ], [ %x.red.i.i22, %loop.i.i15 ]
  %i.i.i17 = phi i64 [ 19, %write.i32.exit ], [ %i.red.i.i23, %loop.i.i15 ]
  %x.rem.i.i16.frozen = freeze i64 %x.rem.i.i16
  %x.red.i.i22 = udiv i64 %x.rem.i.i16.frozen, 10
  %11 = mul i64 %x.red.i.i22, 10
  %digit.i.i18.decomposed = sub i64 %x.rem.i.i16.frozen, %11
  %digit.byte.i.i19 = trunc nuw nsw i64 %digit.i.i18.decomposed to i8
  %digit.char.i.i20 = or disjoint i8 %digit.byte.i.i19, 48
  %buf.slot.i.i21 = getelementptr i8, ptr %buf.i.i12, i64 %i.i.i17
  store i8 %digit.char.i.i20, ptr %buf.slot.i.i21, align 1
  %i.red.i.i23 = add i64 %i.i.i17, -1
  %done.i.i24 = icmp samesign ult i64 %x.rem.i.i16, 10
  br i1 %done.i.i24, label %write.i32.exit28, label %loop.i.i15

write.i32.exit28:                                 ; preds = %loop.i.i15
  %buf.slot.i.i21.le = getelementptr i8, ptr %buf.i.i12, i64 %i.i.i17
  call void @llvm.lifetime.start.p0(ptr nonnull %chars_written.i.i.i11)
  %12 = trunc i64 %i.i.i17 to i32
  %count.i32.i.i.i26 = sub i32 21, %12
  %handle.i.i.i27 = call ptr @GetStdHandle(i32 -11)
  %13 = call i32 @WriteConsoleA(ptr %handle.i.i.i27, ptr nonnull %buf.slot.i.i21.le, i32 %count.i32.i.i.i26, ptr nonnull %chars_written.i.i.i11, ptr null)
  call void @llvm.lifetime.end.p0(ptr nonnull %chars_written.i.i.i11)
  call void @llvm.lifetime.end.p0(ptr nonnull %buf.i.i12)
  %dev_handle = load ptr, ptr %dev_handle_p, align 8
  %gp_ctx_p = alloca ptr, align 8
  %err_cuCtxCreate = call i32 @cuCtxCreate(ptr nonnull %gp_ctx_p, ptr null, i32 0, ptr %dev_handle)
  %x_.i31 = zext i32 %err_cuCtxCreate to i64
  call void @llvm.lifetime.start.p0(ptr nonnull %buf.i.i30)
  %buf.end.i.i32 = getelementptr inbounds nuw i8, ptr %buf.i.i30, i64 20
  store i8 10, ptr %buf.end.i.i32, align 1
  br label %loop.i.i33

loop.i.i33:                                       ; preds = %loop.i.i33, %write.i32.exit28
  %x.rem.i.i34 = phi i64 [ %x_.i31, %write.i32.exit28 ], [ %x.red.i.i40, %loop.i.i33 ]
  %i.i.i35 = phi i64 [ 19, %write.i32.exit28 ], [ %i.red.i.i41, %loop.i.i33 ]
  %x.rem.i.i34.frozen = freeze i64 %x.rem.i.i34
  %x.red.i.i40 = udiv i64 %x.rem.i.i34.frozen, 10
  %14 = mul i64 %x.red.i.i40, 10
  %digit.i.i36.decomposed = sub i64 %x.rem.i.i34.frozen, %14
  %digit.byte.i.i37 = trunc nuw nsw i64 %digit.i.i36.decomposed to i8
  %digit.char.i.i38 = or disjoint i8 %digit.byte.i.i37, 48
  %buf.slot.i.i39 = getelementptr i8, ptr %buf.i.i30, i64 %i.i.i35
  store i8 %digit.char.i.i38, ptr %buf.slot.i.i39, align 1
  %i.red.i.i41 = add i64 %i.i.i35, -1
  %done.i.i42 = icmp samesign ult i64 %x.rem.i.i34, 10
  br i1 %done.i.i42, label %write.i32.exit46, label %loop.i.i33

write.i32.exit46:                                 ; preds = %loop.i.i33
  %buf.slot.i.i39.le = getelementptr i8, ptr %buf.i.i30, i64 %i.i.i35
  call void @llvm.lifetime.start.p0(ptr nonnull %chars_written.i.i.i29)
  %15 = trunc i64 %i.i.i35 to i32
  %count.i32.i.i.i44 = sub i32 21, %15
  %handle.i.i.i45 = call ptr @GetStdHandle(i32 -11)
  %16 = call i32 @WriteConsoleA(ptr %handle.i.i.i45, ptr nonnull %buf.slot.i.i39.le, i32 %count.i32.i.i.i44, ptr nonnull %chars_written.i.i.i29, ptr null)
  call void @llvm.lifetime.end.p0(ptr nonnull %chars_written.i.i.i29)
  call void @llvm.lifetime.end.p0(ptr nonnull %buf.i.i30)
  %gp_ctx = load ptr, ptr %gp_ctx_p, align 8
  %gp_module_p = alloca ptr, align 8
  %err_cuModuleLoadData = call i32 @cuModuleLoadData(ptr nonnull %gp_module_p, ptr nonnull %txtfile)
  %x_.i49 = zext i32 %err_cuModuleLoadData to i64
  call void @llvm.lifetime.start.p0(ptr nonnull %buf.i.i48)
  %buf.end.i.i50 = getelementptr inbounds nuw i8, ptr %buf.i.i48, i64 20
  store i8 10, ptr %buf.end.i.i50, align 1
  br label %loop.i.i51

loop.i.i51:                                       ; preds = %loop.i.i51, %write.i32.exit46
  %x.rem.i.i52 = phi i64 [ %x_.i49, %write.i32.exit46 ], [ %x.red.i.i58, %loop.i.i51 ]
  %i.i.i53 = phi i64 [ 19, %write.i32.exit46 ], [ %i.red.i.i59, %loop.i.i51 ]
  %x.rem.i.i52.frozen = freeze i64 %x.rem.i.i52
  %x.red.i.i58 = udiv i64 %x.rem.i.i52.frozen, 10
  %17 = mul i64 %x.red.i.i58, 10
  %digit.i.i54.decomposed = sub i64 %x.rem.i.i52.frozen, %17
  %digit.byte.i.i55 = trunc nuw nsw i64 %digit.i.i54.decomposed to i8
  %digit.char.i.i56 = or disjoint i8 %digit.byte.i.i55, 48
  %buf.slot.i.i57 = getelementptr i8, ptr %buf.i.i48, i64 %i.i.i53
  store i8 %digit.char.i.i56, ptr %buf.slot.i.i57, align 1
  %i.red.i.i59 = add i64 %i.i.i53, -1
  %done.i.i60 = icmp samesign ult i64 %x.rem.i.i52, 10
  br i1 %done.i.i60, label %write.i32.exit64, label %loop.i.i51

write.i32.exit64:                                 ; preds = %loop.i.i51
  %buf.slot.i.i57.le = getelementptr i8, ptr %buf.i.i48, i64 %i.i.i53
  call void @llvm.lifetime.start.p0(ptr nonnull %chars_written.i.i.i47)
  %18 = trunc i64 %i.i.i53 to i32
  %count.i32.i.i.i62 = sub i32 21, %18
  %handle.i.i.i63 = call ptr @GetStdHandle(i32 -11)
  %19 = call i32 @WriteConsoleA(ptr %handle.i.i.i63, ptr nonnull %buf.slot.i.i57.le, i32 %count.i32.i.i.i62, ptr nonnull %chars_written.i.i.i47, ptr null)
  call void @llvm.lifetime.end.p0(ptr nonnull %chars_written.i.i.i47)
  call void @llvm.lifetime.end.p0(ptr nonnull %buf.i.i48)
  %gp_module = load ptr, ptr %gp_module_p, align 8
  %gp_function_p = alloca ptr, align 8
  %err_cuModuleGetFunction = call i32 @cuModuleGetFunction(ptr nonnull %gp_function_p, ptr %gp_module, ptr nonnull @gp_func_name)
  %x_.i67 = zext i32 %err_cuModuleGetFunction to i64
  call void @llvm.lifetime.start.p0(ptr nonnull %buf.i.i66)
  %buf.end.i.i68 = getelementptr inbounds nuw i8, ptr %buf.i.i66, i64 20
  store i8 10, ptr %buf.end.i.i68, align 1
  br label %loop.i.i69

loop.i.i69:                                       ; preds = %loop.i.i69, %write.i32.exit64
  %x.rem.i.i70 = phi i64 [ %x_.i67, %write.i32.exit64 ], [ %x.red.i.i76, %loop.i.i69 ]
  %i.i.i71 = phi i64 [ 19, %write.i32.exit64 ], [ %i.red.i.i77, %loop.i.i69 ]
  %x.rem.i.i70.frozen = freeze i64 %x.rem.i.i70
  %x.red.i.i76 = udiv i64 %x.rem.i.i70.frozen, 10
  %20 = mul i64 %x.red.i.i76, 10
  %digit.i.i72.decomposed = sub i64 %x.rem.i.i70.frozen, %20
  %digit.byte.i.i73 = trunc nuw nsw i64 %digit.i.i72.decomposed to i8
  %digit.char.i.i74 = or disjoint i8 %digit.byte.i.i73, 48
  %buf.slot.i.i75 = getelementptr i8, ptr %buf.i.i66, i64 %i.i.i71
  store i8 %digit.char.i.i74, ptr %buf.slot.i.i75, align 1
  %i.red.i.i77 = add i64 %i.i.i71, -1
  %done.i.i78 = icmp samesign ult i64 %x.rem.i.i70, 10
  br i1 %done.i.i78, label %write.i32.exit82, label %loop.i.i69

write.i32.exit82:                                 ; preds = %loop.i.i69
  %buf.slot.i.i75.le = getelementptr i8, ptr %buf.i.i66, i64 %i.i.i71
  call void @llvm.lifetime.start.p0(ptr nonnull %chars_written.i.i.i65)
  %21 = trunc i64 %i.i.i71 to i32
  %count.i32.i.i.i80 = sub i32 21, %21
  %handle.i.i.i81 = call ptr @GetStdHandle(i32 -11)
  %22 = call i32 @WriteConsoleA(ptr %handle.i.i.i81, ptr nonnull %buf.slot.i.i75.le, i32 %count.i32.i.i.i80, ptr nonnull %chars_written.i.i.i65, ptr null)
  call void @llvm.lifetime.end.p0(ptr nonnull %chars_written.i.i.i65)
  call void @llvm.lifetime.end.p0(ptr nonnull %buf.i.i66)
  %gp_function = load ptr, ptr %gp_function_p, align 8
  %gout_p = alloca i64, align 8
  %23 = call i32 @cuMemAlloc(ptr nonnull %gout_p, i64 8)
  %params = alloca ptr, align 8
  store ptr %gout_p, ptr %params, align 8
  call void @llvm.lifetime.start.p0(ptr nonnull %chars_written.i)
  %handle.i = call ptr @GetStdHandle(i32 -11)
  %24 = call i32 @WriteConsoleA(ptr %handle.i, ptr nonnull @alertation, i32 12, ptr nonnull %chars_written.i, ptr null)
  call void @llvm.lifetime.end.p0(ptr nonnull %chars_written.i)
  %25 = call i32 @cuLaunchKernel(ptr %gp_function, i32 1, i32 1, i32 1, i32 1, i32 1, i32 1, i32 0, ptr null, ptr nonnull %params, ptr null)
  %26 = call i32 @cuCtxSynchronize()
  %out = alloca i32, align 8
  %gout = load ptr, ptr %gout_p, align 8
  %27 = call i32 @cuMemcpyDtoH(ptr nonnull %out, ptr %gout, i32 8)
  %o = load i64, ptr %out, align 8
  call void @llvm.lifetime.start.p0(ptr nonnull %buf.i)
  %buf.end.i = getelementptr inbounds nuw i8, ptr %buf.i, i64 20
  store i8 10, ptr %buf.end.i, align 1
  br label %loop.i

loop.i:                                           ; preds = %loop.i, %write.i32.exit82
  %x.rem.i = phi i64 [ %o, %write.i32.exit82 ], [ %x.red.i, %loop.i ]
  %i.i = phi i64 [ 19, %write.i32.exit82 ], [ %i.red.i, %loop.i ]
  %x.rem.i.frozen = freeze i64 %x.rem.i
  %x.red.i = udiv i64 %x.rem.i.frozen, 10
  %28 = mul i64 %x.red.i, 10
  %digit.i.decomposed = sub i64 %x.rem.i.frozen, %28
  %digit.byte.i = trunc nuw nsw i64 %digit.i.decomposed to i8
  %digit.char.i = or disjoint i8 %digit.byte.i, 48
  %buf.slot.i = getelementptr i8, ptr %buf.i, i64 %i.i
  store i8 %digit.char.i, ptr %buf.slot.i, align 1
  %i.red.i = add i64 %i.i, -1
  %done.i = icmp ult i64 %x.rem.i, 10
  br i1 %done.i, label %write.i64.exit, label %loop.i

write.i64.exit:                                   ; preds = %loop.i
  %buf.slot.i.le = getelementptr i8, ptr %buf.i, i64 %i.i
  call void @llvm.lifetime.start.p0(ptr nonnull %chars_written.i.i)
  %29 = trunc i64 %i.i to i32
  %count.i32.i.i = sub i32 21, %29
  %handle.i.i = call ptr @GetStdHandle(i32 -11)
  %30 = call i32 @WriteConsoleA(ptr %handle.i.i, ptr nonnull %buf.slot.i.le, i32 %count.i32.i.i, ptr nonnull %chars_written.i.i, ptr null)
  call void @llvm.lifetime.end.p0(ptr nonnull %chars_written.i.i)
  call void @llvm.lifetime.end.p0(ptr nonnull %buf.i)
  %31 = call i32 @cuMemFree(ptr %gout)
  %32 = call i32 @cuModuleUnload(ptr %gp_module)
  %33 = call i32 @cuCtxDestroy(ptr %gp_ctx)
  br label %common.ret
}

declare void @ExitProcess(i32) local_unnamed_addr

declare ptr @GetStdHandle(i32) local_unnamed_addr

declare i32 @WriteConsoleA(ptr, ptr, i32, ptr, ptr) local_unnamed_addr

declare ptr @GetCommandLineA() local_unnamed_addr

declare ptr @CreateFileA(ptr, i32, i32, ptr, i32, i32, ptr) local_unnamed_addr

declare i32 @ReadFile(ptr, ptr, i32, ptr, ptr) local_unnamed_addr

declare i1 @GetFileSizeEx(ptr, ptr) local_unnamed_addr

declare i1 @CloseHandle(ptr) local_unnamed_addr

declare i32 @cuInit(i32) local_unnamed_addr

declare i32 @cuDeviceGet(ptr, i32) local_unnamed_addr

declare i32 @cuCtxCreate(ptr, ptr, i32, ptr) local_unnamed_addr

declare i32 @cuModuleLoadData(ptr, ptr) local_unnamed_addr

declare i32 @cuModuleGetFunction(ptr, ptr, ptr) local_unnamed_addr

declare i32 @cuMemAlloc(ptr, i32) local_unnamed_addr

declare i32 @cuLaunchKernel(ptr, i32, i32, i32, i32, i32, i32, i32, ptr, ptr, ptr) local_unnamed_addr

declare i32 @cuCtxSynchronize() local_unnamed_addr

declare i32 @cuMemcpyDtoH(ptr, ptr, i32) local_unnamed_addr

declare i32 @cuMemFree(ptr) local_unnamed_addr

declare i32 @cuModuleUnload(ptr) local_unnamed_addr

declare i32 @cuCtxDestroy(ptr) local_unnamed_addr

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #6

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #6

attributes #0 = { alwaysinline noreturn }
attributes #1 = { alwaysinline }
attributes #2 = { noreturn }
attributes #3 = { mustprogress nofree norecurse nosync nounwind willreturn memory(none) }
attributes #4 = { nofree norecurse nosync nounwind memory(argmem: read) }
attributes #5 = { nofree norecurse nosync nounwind memory(argmem: readwrite) }
attributes #6 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
