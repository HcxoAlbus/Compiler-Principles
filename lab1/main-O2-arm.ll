; ModuleID = 'main.c'
source_filename = "main.c"
target datalayout = "e-m:e-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128"
target triple = "aarch64-unknown-linux-gnu"

@THE_ANSWER = dso_local local_unnamed_addr constant i32 42, align 4
@global_var = dso_local local_unnamed_addr global i32 7, align 4
@main.data = internal unnamed_addr global [100 x double] zeroinitializer, align 8
@.str = private unnamed_addr constant [13 x i8] c"Total: %.2f\0A\00", align 1
@.str.1 = private unnamed_addr constant [12 x i8] c"Result: %d\0A\00", align 1

; Function Attrs: nofree nounwind uwtable
define dso_local double @compute_sum(double* nocapture noundef readonly %0, i32 noundef %1) local_unnamed_addr #0 {
  %3 = icmp sgt i32 %1, 0
  br i1 %3, label %4, label %6

4:                                                ; preds = %2
  %5 = zext i32 %1 to i64
  br label %8

6:                                                ; preds = %8, %2
  %7 = phi double [ 0.000000e+00, %2 ], [ %17, %8 ]
  ret double %7

8:                                                ; preds = %4, %8
  %9 = phi i64 [ 0, %4 ], [ %18, %8 ]
  %10 = phi double [ 0.000000e+00, %4 ], [ %17, %8 ]
  %11 = getelementptr inbounds double, double* %0, i64 %9
  %12 = load double, double* %11, align 8, !tbaa !10
  %13 = tail call double @llvm.fabs.f64(double %12)
  %14 = tail call double @sqrt(double noundef %13) #4
  %15 = load double, double* %11, align 8, !tbaa !10
  %16 = tail call double @llvm.fmuladd.f64(double %15, double %15, double %14)
  %17 = fadd double %10, %16
  %18 = add nuw nsw i64 %9, 1
  %19 = icmp eq i64 %18, %5
  br i1 %19, label %6, label %8, !llvm.loop !14
}

; Function Attrs: mustprogress nofree nounwind willreturn writeonly
declare double @sqrt(double noundef) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind readnone speculatable willreturn
declare double @llvm.fabs.f64(double) #2

; Function Attrs: mustprogress nofree nosync nounwind readnone speculatable willreturn
declare double @llvm.fmuladd.f64(double, double, double) #2

; Function Attrs: nofree nounwind uwtable
define dso_local i32 @main() local_unnamed_addr #0 {
  br label %1

1:                                                ; preds = %1, %0
  %2 = phi i64 [ 0, %0 ], [ %7, %1 ]
  %3 = phi <2 x i32> [ <i32 0, i32 1>, %0 ], [ %8, %1 ]
  %4 = sitofp <2 x i32> %3 to <2 x double>
  %5 = getelementptr inbounds [100 x double], [100 x double]* @main.data, i64 0, i64 %2
  %6 = bitcast double* %5 to <2 x double>*
  store <2 x double> %4, <2 x double>* %6, align 8, !tbaa !10
  %7 = add nuw i64 %2, 2
  %8 = add <2 x i32> %3, <i32 2, i32 2>
  %9 = icmp eq i64 %7, 100
  br i1 %9, label %10, label %1, !llvm.loop !16

10:                                               ; preds = %1, %10
  %11 = phi i64 [ %20, %10 ], [ 0, %1 ]
  %12 = phi double [ %19, %10 ], [ 0.000000e+00, %1 ]
  %13 = getelementptr inbounds [100 x double], [100 x double]* @main.data, i64 0, i64 %11
  %14 = load double, double* %13, align 8, !tbaa !10
  %15 = tail call double @llvm.fabs.f64(double %14) #4
  %16 = tail call double @sqrt(double noundef %15) #4
  %17 = load double, double* %13, align 8, !tbaa !10
  %18 = tail call double @llvm.fmuladd.f64(double %17, double %17, double %16) #4
  %19 = fadd double %12, %18
  %20 = add nuw nsw i64 %11, 1
  %21 = icmp eq i64 %20, 100
  br i1 %21, label %22, label %10, !llvm.loop !14

22:                                               ; preds = %10
  %23 = tail call i32 (i8*, ...) @printf(i8* noundef nonnull dereferenceable(1) getelementptr inbounds ([13 x i8], [13 x i8]* @.str, i64 0, i64 0), double noundef %19)
  %24 = load i32, i32* @global_var, align 4, !tbaa !18
  %25 = fptosi double %19 to i32
  %26 = add i32 %25, 42
  %27 = add i32 %26, %24
  %28 = tail call i32 (i8*, ...) @printf(i8* noundef nonnull dereferenceable(1) getelementptr inbounds ([12 x i8], [12 x i8]* @.str.1, i64 0, i64 0), i32 noundef %27)
  ret i32 0
}

; Function Attrs: nofree nounwind
declare noundef i32 @printf(i8* nocapture noundef readonly, ...) local_unnamed_addr #3

attributes #0 = { nofree nounwind uwtable "frame-pointer"="non-leaf" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+neon,+outline-atomics,+v8a" }
attributes #1 = { mustprogress nofree nounwind willreturn writeonly "frame-pointer"="non-leaf" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+neon,+outline-atomics,+v8a" }
attributes #2 = { mustprogress nofree nosync nounwind readnone speculatable willreturn }
attributes #3 = { nofree nounwind "frame-pointer"="non-leaf" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+neon,+outline-atomics,+v8a" }
attributes #4 = { nounwind }

!llvm.module.flags = !{!0, !1, !2, !3, !4, !5, !6, !7, !8}
!llvm.ident = !{!9}

!0 = !{i32 1, !"wchar_size", i32 4}
!1 = !{i32 1, !"branch-target-enforcement", i32 0}
!2 = !{i32 1, !"sign-return-address", i32 0}
!3 = !{i32 1, !"sign-return-address-all", i32 0}
!4 = !{i32 1, !"sign-return-address-with-bkey", i32 0}
!5 = !{i32 7, !"PIC Level", i32 2}
!6 = !{i32 7, !"PIE Level", i32 2}
!7 = !{i32 7, !"uwtable", i32 1}
!8 = !{i32 7, !"frame-pointer", i32 1}
!9 = !{!"Ubuntu clang version 14.0.0-1ubuntu1.1"}
!10 = !{!11, !11, i64 0}
!11 = !{!"double", !12, i64 0}
!12 = !{!"omnipotent char", !13, i64 0}
!13 = !{!"Simple C/C++ TBAA"}
!14 = distinct !{!14, !15}
!15 = !{!"llvm.loop.mustprogress"}
!16 = distinct !{!16, !15, !17}
!17 = !{!"llvm.loop.isvectorized", i32 1}
!18 = !{!19, !19, i64 0}
!19 = !{!"int", !12, i64 0}
