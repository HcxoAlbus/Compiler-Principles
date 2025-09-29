; ModuleID = 'main.c'
source_filename = "main.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@THE_ANSWER = dso_local local_unnamed_addr constant i32 42, align 4
@global_var = dso_local local_unnamed_addr global i32 7, align 4
@main.data = internal unnamed_addr global [100 x double] zeroinitializer, align 16
@.str = private unnamed_addr constant [13 x i8] c"Total: %.2f\0A\00", align 1
@.str.1 = private unnamed_addr constant [12 x i8] c"Result: %d\0A\00", align 1

; Function Attrs: nofree nounwind uwtable
define dso_local double @compute_sum(double* nocapture noundef readonly %0, i32 noundef %1) local_unnamed_addr #0 {
  %3 = icmp sgt i32 %1, 0
  br i1 %3, label %4, label %23

4:                                                ; preds = %2
  %5 = zext i32 %1 to i64
  %6 = and i64 %5, 1
  %7 = icmp eq i32 %1, 1
  br i1 %7, label %10, label %8

8:                                                ; preds = %4
  %9 = and i64 %5, 4294967294
  br label %25

10:                                               ; preds = %25, %4
  %11 = phi double [ undef, %4 ], [ %43, %25 ]
  %12 = phi i64 [ 0, %4 ], [ %44, %25 ]
  %13 = phi double [ 0.000000e+00, %4 ], [ %43, %25 ]
  %14 = icmp eq i64 %6, 0
  br i1 %14, label %23, label %15

15:                                               ; preds = %10
  %16 = getelementptr inbounds double, double* %0, i64 %12
  %17 = load double, double* %16, align 8, !tbaa !5
  %18 = tail call double @llvm.fabs.f64(double %17)
  %19 = tail call double @sqrt(double noundef %18) #4
  %20 = load double, double* %16, align 8, !tbaa !5
  %21 = tail call double @llvm.fmuladd.f64(double %20, double %20, double %19)
  %22 = fadd double %13, %21
  br label %23

23:                                               ; preds = %15, %10, %2
  %24 = phi double [ 0.000000e+00, %2 ], [ %11, %10 ], [ %22, %15 ]
  ret double %24

25:                                               ; preds = %25, %8
  %26 = phi i64 [ 0, %8 ], [ %44, %25 ]
  %27 = phi double [ 0.000000e+00, %8 ], [ %43, %25 ]
  %28 = phi i64 [ 0, %8 ], [ %45, %25 ]
  %29 = getelementptr inbounds double, double* %0, i64 %26
  %30 = load double, double* %29, align 8, !tbaa !5
  %31 = tail call double @llvm.fabs.f64(double %30)
  %32 = tail call double @sqrt(double noundef %31) #4
  %33 = load double, double* %29, align 8, !tbaa !5
  %34 = tail call double @llvm.fmuladd.f64(double %33, double %33, double %32)
  %35 = fadd double %27, %34
  %36 = or i64 %26, 1
  %37 = getelementptr inbounds double, double* %0, i64 %36
  %38 = load double, double* %37, align 8, !tbaa !5
  %39 = tail call double @llvm.fabs.f64(double %38)
  %40 = tail call double @sqrt(double noundef %39) #4
  %41 = load double, double* %37, align 8, !tbaa !5
  %42 = tail call double @llvm.fmuladd.f64(double %41, double %41, double %40)
  %43 = fadd double %35, %42
  %44 = add nuw nsw i64 %26, 2
  %45 = add i64 %28, 2
  %46 = icmp eq i64 %45, %9
  br i1 %46, label %10, label %25, !llvm.loop !9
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
  %2 = phi i64 [ 0, %0 ], [ %27, %1 ]
  %3 = phi <2 x i32> [ <i32 0, i32 1>, %0 ], [ %28, %1 ]
  %4 = sitofp <2 x i32> %3 to <2 x double>
  %5 = getelementptr inbounds [100 x double], [100 x double]* @main.data, i64 0, i64 %2
  %6 = bitcast double* %5 to <2 x double>*
  store <2 x double> %4, <2 x double>* %6, align 16, !tbaa !5
  %7 = add nuw nsw i64 %2, 2
  %8 = add <2 x i32> %3, <i32 2, i32 2>
  %9 = sitofp <2 x i32> %8 to <2 x double>
  %10 = getelementptr inbounds [100 x double], [100 x double]* @main.data, i64 0, i64 %7
  %11 = bitcast double* %10 to <2 x double>*
  store <2 x double> %9, <2 x double>* %11, align 16, !tbaa !5
  %12 = add nuw nsw i64 %2, 4
  %13 = add <2 x i32> %3, <i32 4, i32 4>
  %14 = sitofp <2 x i32> %13 to <2 x double>
  %15 = getelementptr inbounds [100 x double], [100 x double]* @main.data, i64 0, i64 %12
  %16 = bitcast double* %15 to <2 x double>*
  store <2 x double> %14, <2 x double>* %16, align 16, !tbaa !5
  %17 = add nuw nsw i64 %2, 6
  %18 = add <2 x i32> %3, <i32 6, i32 6>
  %19 = sitofp <2 x i32> %18 to <2 x double>
  %20 = getelementptr inbounds [100 x double], [100 x double]* @main.data, i64 0, i64 %17
  %21 = bitcast double* %20 to <2 x double>*
  store <2 x double> %19, <2 x double>* %21, align 16, !tbaa !5
  %22 = add nuw nsw i64 %2, 8
  %23 = add <2 x i32> %3, <i32 8, i32 8>
  %24 = sitofp <2 x i32> %23 to <2 x double>
  %25 = getelementptr inbounds [100 x double], [100 x double]* @main.data, i64 0, i64 %22
  %26 = bitcast double* %25 to <2 x double>*
  store <2 x double> %24, <2 x double>* %26, align 16, !tbaa !5
  %27 = add nuw nsw i64 %2, 10
  %28 = add <2 x i32> %3, <i32 10, i32 10>
  %29 = icmp eq i64 %27, 100
  br i1 %29, label %30, label %1, !llvm.loop !11

30:                                               ; preds = %1, %30
  %31 = phi i64 [ %48, %30 ], [ 0, %1 ]
  %32 = phi double [ %47, %30 ], [ 0.000000e+00, %1 ]
  %33 = getelementptr inbounds [100 x double], [100 x double]* @main.data, i64 0, i64 %31
  %34 = load double, double* %33, align 16, !tbaa !5
  %35 = tail call double @llvm.fabs.f64(double %34) #4
  %36 = tail call double @sqrt(double noundef %35) #4
  %37 = load double, double* %33, align 16, !tbaa !5
  %38 = tail call double @llvm.fmuladd.f64(double %37, double %37, double %36) #4
  %39 = fadd double %32, %38
  %40 = or i64 %31, 1
  %41 = getelementptr inbounds [100 x double], [100 x double]* @main.data, i64 0, i64 %40
  %42 = load double, double* %41, align 8, !tbaa !5
  %43 = tail call double @llvm.fabs.f64(double %42) #4
  %44 = tail call double @sqrt(double noundef %43) #4
  %45 = load double, double* %41, align 8, !tbaa !5
  %46 = tail call double @llvm.fmuladd.f64(double %45, double %45, double %44) #4
  %47 = fadd double %39, %46
  %48 = add nuw nsw i64 %31, 2
  %49 = icmp eq i64 %48, 100
  br i1 %49, label %50, label %30, !llvm.loop !9

50:                                               ; preds = %30
  %51 = tail call i32 (i8*, ...) @printf(i8* noundef nonnull dereferenceable(1) getelementptr inbounds ([13 x i8], [13 x i8]* @.str, i64 0, i64 0), double noundef %47)
  %52 = load i32, i32* @global_var, align 4, !tbaa !13
  %53 = fptosi double %47 to i32
  %54 = add i32 %53, 42
  %55 = add i32 %54, %52
  %56 = tail call i32 (i8*, ...) @printf(i8* noundef nonnull dereferenceable(1) getelementptr inbounds ([12 x i8], [12 x i8]* @.str.1, i64 0, i64 0), i32 noundef %55)
  ret i32 0
}

; Function Attrs: nofree nounwind
declare noundef i32 @printf(i8* nocapture noundef readonly, ...) local_unnamed_addr #3

attributes #0 = { nofree nounwind uwtable "frame-pointer"="none" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nofree nounwind willreturn writeonly "frame-pointer"="none" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { mustprogress nofree nosync nounwind readnone speculatable willreturn }
attributes #3 = { nofree nounwind "frame-pointer"="none" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind }

!llvm.module.flags = !{!0, !1, !2, !3}
!llvm.ident = !{!4}

!0 = !{i32 1, !"wchar_size", i32 4}
!1 = !{i32 7, !"PIC Level", i32 2}
!2 = !{i32 7, !"PIE Level", i32 2}
!3 = !{i32 7, !"uwtable", i32 1}
!4 = !{!"Ubuntu clang version 14.0.0-1ubuntu1.1"}
!5 = !{!6, !6, i64 0}
!6 = !{!"double", !7, i64 0}
!7 = !{!"omnipotent char", !8, i64 0}
!8 = !{!"Simple C/C++ TBAA"}
!9 = distinct !{!9, !10}
!10 = !{!"llvm.loop.mustprogress"}
!11 = distinct !{!11, !10, !12}
!12 = !{!"llvm.loop.isvectorized", i32 1}
!13 = !{!14, !14, i64 0}
!14 = !{!"int", !7, i64 0}
