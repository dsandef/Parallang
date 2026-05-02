; ModuleID = 'wpog.ll'
source_filename = "wpog.ll"

@txt.file.path = private constant [9 x i8] c"test.txt\00"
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

define range(i64 0, 2) i64 @main(i64 %argc, ptr readonly captures(none) %argv) local_unnamed_addr {
  %bytes_read.i = alloca i32, align 4
  %size.i = alloca i32, align 4
  %chars_written.i.i = alloca i32, align 4
  %buf.i = alloca [21 x i8], align 1
  %chars_written.i1 = alloca i32, align 4
  %chars_written.i = alloca i32, align 4
  %has_int = icmp eq i64 %argc, 2
  br i1 %has_int, label %compute_square, label %error

common.ret:                                       ; preds = %write.i64.exit, %error
  %common.ret.op = phi i64 [ 1, %error ], [ 0, %write.i64.exit ]
  ret i64 %common.ret.op

error:                                            ; preds = %0
  call void @llvm.lifetime.start.p0(ptr nonnull %chars_written.i1)
  %handle.i2 = tail call ptr @GetStdHandle(i32 -11)
  %1 = call i32 @WriteConsoleA(ptr %handle.i2, ptr nonnull @error.msg, i32 22, ptr nonnull %chars_written.i1, ptr null)
  call void @llvm.lifetime.end.p0(ptr nonnull %chars_written.i1)
  br label %common.ret

compute_square:                                   ; preds = %0
  %x.offset = getelementptr i8, ptr %argv, i64 8
  %x.ptr = load ptr, ptr %x.offset, align 8
  %char1.i = load i8, ptr %x.ptr, align 1
  %2 = add i8 %char1.i, -48
  %char_is_digit2.i = icmp ult i8 %2, 10
  br i1 %char_is_digit2.i, label %consume.i, label %parse.i64.exit

consume.i:                                        ; preds = %compute_square, %consume.i
  %3 = phi i8 [ %4, %consume.i ], [ %2, %compute_square ]
  %result4.i = phi i64 [ %result.next.i, %consume.i ], [ 0, %compute_square ]
  %i3.i = phi i64 [ %i.inc.i, %consume.i ], [ 0, %compute_square ]
  %digit.val.i = zext nneg i8 %3 to i64
  %result.10.i = mul i64 %result4.i, 10
  %result.next.i = add i64 %result.10.i, %digit.val.i
  %i.inc.i = add i64 %i3.i, 1
  %char.offset.i = getelementptr i8, ptr %x.ptr, i64 %i.inc.i
  %char.i = load i8, ptr %char.offset.i, align 1
  %4 = add i8 %char.i, -48
  %char_is_digit.i = icmp ult i8 %4, 10
  br i1 %char_is_digit.i, label %consume.i, label %parse.i64.exit.loopexit

parse.i64.exit.loopexit:                          ; preds = %consume.i
  %5 = mul i64 %result.next.i, %result.next.i
  br label %parse.i64.exit

parse.i64.exit:                                   ; preds = %parse.i64.exit.loopexit, %compute_square
  %result.lcssa.i = phi i64 [ 0, %compute_square ], [ %5, %parse.i64.exit.loopexit ]
  call void @llvm.lifetime.start.p0(ptr nonnull %buf.i)
  %buf.end.i = getelementptr inbounds nuw i8, ptr %buf.i, i64 20
  store i8 10, ptr %buf.end.i, align 1
  br label %loop.i

loop.i:                                           ; preds = %loop.i, %parse.i64.exit
  %x.rem.i = phi i64 [ %result.lcssa.i, %parse.i64.exit ], [ %x.red.i, %loop.i ]
  %i.i = phi i64 [ 19, %parse.i64.exit ], [ %i.red.i, %loop.i ]
  %x.rem.i.frozen = freeze i64 %x.rem.i
  %x.red.i = udiv i64 %x.rem.i.frozen, 10
  %6 = mul i64 %x.red.i, 10
  %digit.i.decomposed = sub i64 %x.rem.i.frozen, %6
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
  %7 = trunc i64 %i.i to i32
  %count.i32.i.i = sub i32 21, %7
  %handle.i.i = tail call ptr @GetStdHandle(i32 -11)
  %8 = call i32 @WriteConsoleA(ptr %handle.i.i, ptr nonnull %buf.slot.i.le, i32 %count.i32.i.i, ptr nonnull %chars_written.i.i, ptr null)
  call void @llvm.lifetime.end.p0(ptr nonnull %chars_written.i.i)
  call void @llvm.lifetime.end.p0(ptr nonnull %buf.i)
  call void @llvm.lifetime.start.p0(ptr nonnull %size.i)
  %handle.i5 = call ptr @CreateFileA(ptr nonnull @txt.file.path, i32 -2147483648, i32 0, ptr null, i32 3, i32 128, ptr null)
  %9 = call i1 @GetFileSizeEx(ptr %handle.i5, ptr nonnull %size.i)
  %10 = call i1 @CloseHandle(ptr %handle.i5)
  %out.i = load i32, ptr %size.i, align 4
  call void @llvm.lifetime.end.p0(ptr nonnull %size.i)
  %str_size = add i32 %out.i, 1
  %11 = zext i32 %str_size to i64
  %txtfile = alloca i8, i64 %11, align 1
  call void @llvm.lifetime.start.p0(ptr nonnull %bytes_read.i)
  %handle.i6 = call ptr @CreateFileA(ptr nonnull @txt.file.path, i32 -2147483648, i32 0, ptr null, i32 3, i32 128, ptr null)
  %12 = call i32 @ReadFile(ptr %handle.i6, ptr nonnull %txtfile, i32 %out.i, ptr nonnull %bytes_read.i, ptr null)
  %13 = call i1 @CloseHandle(ptr %handle.i6)
  call void @llvm.lifetime.end.p0(ptr nonnull %bytes_read.i)
  call void @llvm.lifetime.start.p0(ptr nonnull %chars_written.i)
  %handle.i = call ptr @GetStdHandle(i32 -11)
  %14 = call i32 @WriteConsoleA(ptr %handle.i, ptr nonnull %txtfile, i32 %out.i, ptr nonnull %chars_written.i, ptr null)
  call void @llvm.lifetime.end.p0(ptr nonnull %chars_written.i)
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
