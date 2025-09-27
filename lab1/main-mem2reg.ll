; ModuleID = 'main-nooptnone.bc'
source_filename = "main.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@THE_ANSWER = dso_local constant i32 42, align 4
@global_var = dso_local global i32 7, align 4
@main.data = internal global [100 x double] zeroinitializer, align 16
@.str = private unnamed_addr constant [13 x i8] c"Total: %.2f\0A\00", align 1
@.str.1 = private unnamed_addr constant [12 x i8] c"Result: %d\0A\00", align 1

; Function Attrs: noinline nounwind uwtable
define dso_local double @compute_sum(double* noundef %0, i32 noundef %1) #0 {
  br label %3

3:                                                ; preds = %19, %2
  %.01 = phi double [ 0.000000e+00, %2 ], [ %18, %19 ]
  %.0 = phi i32 [ 0, %2 ], [ %20, %19 ]
  %4 = icmp slt i32 %.0, %1
  br i1 %4, label %5, label %21

5:                                                ; preds = %3
  %6 = sext i32 %.0 to i64
  %7 = getelementptr inbounds double, double* %0, i64 %6
  %8 = load double, double* %7, align 8
  %9 = call double @llvm.fabs.f64(double %8)
  %10 = call double @sqrt(double noundef %9) #4
  %11 = sext i32 %.0 to i64
  %12 = getelementptr inbounds double, double* %0, i64 %11
  %13 = load double, double* %12, align 8
  %14 = sext i32 %.0 to i64
  %15 = getelementptr inbounds double, double* %0, i64 %14
  %16 = load double, double* %15, align 8
  %17 = call double @llvm.fmuladd.f64(double %13, double %16, double %10)
  %18 = fadd double %.01, %17
  br label %19

19:                                               ; preds = %5
  %20 = add nsw i32 %.0, 1
  br label %3, !llvm.loop !6

21:                                               ; preds = %3
  ret double %.01
}

; Function Attrs: nounwind
declare double @sqrt(double noundef) #1

; Function Attrs: nofree nosync nounwind readnone speculatable willreturn
declare double @llvm.fabs.f64(double) #2

; Function Attrs: nofree nosync nounwind readnone speculatable willreturn
declare double @llvm.fmuladd.f64(double, double, double) #2

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 {
  br label %1

1:                                                ; preds = %7, %0
  %.0 = phi i32 [ 0, %0 ], [ %8, %7 ]
  %2 = icmp slt i32 %.0, 100
  br i1 %2, label %3, label %9

3:                                                ; preds = %1
  %4 = sitofp i32 %.0 to double
  %5 = sext i32 %.0 to i64
  %6 = getelementptr inbounds [100 x double], [100 x double]* @main.data, i64 0, i64 %5
  store double %4, double* %6, align 8
  br label %7

7:                                                ; preds = %3
  %8 = add nsw i32 %.0, 1
  br label %1, !llvm.loop !8

9:                                                ; preds = %1
  %10 = call double @compute_sum(double* noundef getelementptr inbounds ([100 x double], [100 x double]* @main.data, i64 0, i64 0), i32 noundef 100)
  %11 = call i32 (i8*, ...) @printf(i8* noundef getelementptr inbounds ([13 x i8], [13 x i8]* @.str, i64 0, i64 0), double noundef %10)
  %12 = load i32, i32* @global_var, align 4
  %13 = fptosi double %10 to i32
  %14 = call i32 @add(i32 noundef %12, i32 noundef %13)
  %15 = add nsw i32 %14, 42
  %16 = call i32 (i8*, ...) @printf(i8* noundef getelementptr inbounds ([12 x i8], [12 x i8]* @.str.1, i64 0, i64 0), i32 noundef %15)
  ret i32 0
}

declare i32 @printf(i8* noundef, ...) #3

declare i32 @add(i32 noundef, i32 noundef) #3

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nofree nosync nounwind readnone speculatable willreturn }
attributes #3 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind }

!llvm.module.flags = !{!0, !1, !2, !3, !4}
!llvm.ident = !{!5}

!0 = !{i32 1, !"wchar_size", i32 4}
!1 = !{i32 7, !"PIC Level", i32 2}
!2 = !{i32 7, !"PIE Level", i32 2}
!3 = !{i32 7, !"uwtable", i32 1}
!4 = !{i32 7, !"frame-pointer", i32 2}
!5 = !{!"Ubuntu clang version 14.0.0-1ubuntu1.1"}
!6 = distinct !{!6, !7}
!7 = !{!"llvm.loop.mustprogress"}
!8 = distinct !{!8, !7}
