import 'package:bilbank/core/enums/answer_error_code.dart';
import 'package:bilbank/data/models/models/rank_model.dart';
import 'package:bilbank/presentation/modules/home_module/quiz/quiz_view.dart';
import 'package:bilbank/presentation/modules/home_module/quiz/quiz_view_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

mixin QuizViewMixin on State<QuizView> {
  late final QuizViewModel vm; // tek instance
  

  @override
  void initState() {
    super.initState();
    vm = context.read<QuizViewModel>(); // 1) oluştur
    // 2) init ve join (async)
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final token = await vm.getToken() ?? "";
      vm.initVM(token);
      vm.joinRoom(widget.roomId ?? "");

      final result = vm.lastAnswerResult;
      if (result != null) {
        if (result.ok == false) {
          switch (result.code) {
            case AnswerErrorCode.duplicateAnswer:
              showSnack("Bu soruya zaten cevap verdiniz.");
              break;
            case AnswerErrorCode.invalidParams:
              showSnack("Eksik bilgi gönderildi.");
              break;
            case AnswerErrorCode.authError:
              showSnack("Kimlik doğrulama başarısız.");
              break;
            case AnswerErrorCode.questionNotFound:
              showSnack("Soru bulunamadı.");
              break;
            default:
              showSnack(result.error ?? "Bilinmeyen bir hata oluştu.");
              break;
          }
        } else {
          showSnack(
            result.isCorrect == true ? "✅ Doğru cevap!" : "❌ Yanlış cevap.",
          );
        }
      }
    });
  }

  @override
  void dispose() {
    vm.disposeVM();
    super.dispose();
  }

  void showSnack(String message);
  Future<int?> showSpinWheelDialog(BuildContext context);
  void showRankingsBottomSheet(BuildContext context, RankModel rankModel);
}
