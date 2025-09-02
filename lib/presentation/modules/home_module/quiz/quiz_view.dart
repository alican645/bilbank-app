import 'package:bilbank/data/models/models/question_model.dart';
import 'package:bilbank/data/models/models/rank_model.dart';
import 'package:bilbank/presentation/components/main/custom_gradient_scaffold.dart';
import 'package:bilbank/presentation/modules/home_module/quiz/quiz_components/animated_ticket.dart';
import 'package:bilbank/presentation/modules/home_module/quiz/quiz_components/question_card.dart';
import 'package:bilbank/presentation/modules/home_module/quiz/quiz_components/rank_score_bar.dart';
import 'package:bilbank/presentation/modules/home_module/quiz/quiz_components/spin_wheel_dialog.dart';
import 'package:bilbank/presentation/modules/home_module/quiz/quiz_components/waiting_card.dart';
import 'package:bilbank/presentation/modules/home_module/quiz/quiz_components/question_timer.dart';
import 'package:bilbank/presentation/modules/home_module/quiz/quiz_view_mixin.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:bilbank/presentation/modules/home_module/quiz/quiz_view_model.dart';

class QuizView extends StatefulWidget {
  final String? roomId;
  const QuizView({super.key, this.roomId});

  @override
  State<QuizView> createState() => _QuizViewState();
}

class _QuizViewState extends State<QuizView> with QuizViewMixin {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return CustomGradientScaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Center(
          child: GestureDetector(
            onTap: () async {
              if (vm.isUseCark == false) {
                vm.wheelMultiplier = await showSpinWheelDialog(context) ?? 1;
                if (!mounted) return;
                vm.isUseCark = true;
              } else {
                showSnack("Her soruda bir çark kullanabilirsiniz!");
              }
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset("assets/svg/ic_wheel_lucky.svg"),
                Text(
                  'Çark',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(.7),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '1',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),

        actions: [
          IconButton(
            icon: Icon(FontAwesomeIcons.chartSimple),
            onPressed: () {
              vm.getRank(widget.roomId ?? "");
              showRankingsBottomSheet(context, vm.ranks ?? RankModel());
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Consumer<QuizViewModel>(
          builder: (context, vm, _) {
            if (vm.shouldShowResultSnack && vm.lastAnswerResult != null) {
              Future.microtask(() {
                showSnack(
                  vm.lastAnswerResult!.ok == true
                      ? (vm.lastAnswerResult!.isCorrect == true
                            ? "✅ Doğru cevap!"
                            : "❌ Yanlış cevap!")
                      : (vm.lastAnswerResult!.error ??
                            "❌ Cevap gönderilemedi."),
                );
                vm.clearSnackFlag(); // 🧼 Bayrağı sıfırla
                vm.clearLastAnswerResult(); // Cevabı temizle
              });
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),
                Expanded(
                  child: Center(
                    child: vm.questionModel == null
                        ? WaitingCard(
                            secondsLeft: vm.timeLeft == 0
                                ? vm.intervalTimeLeft
                                : vm.timeLeft,
                          )
                        : AnswerQuestionCard(
                            wheelMultiplier: vm.wheelMultiplier,
                            intervalTimeLeft: vm.intervalTimeLeft,
                            questionModel: vm.questionModel,
                            myRank: vm.ranks?.myRank,
                            hasAnswered: vm.hasAnswered,
                            score: vm.score,
                            onYesTap: () => vm.answer(
                              widget.roomId ?? "",
                              vm.questionModel?.id ?? "",
                              true,
                              vm.wheelMultiplier,
                            ),
                            onNoTap: () => vm.answer(
                              widget.roomId ?? "",
                              vm.questionModel?.id ?? "",
                              false,
                              vm.wheelMultiplier,
                            ),
                          ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  @override
  void showSnack(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Future<int?> showSpinWheelDialog(BuildContext context) {
    return showDialog<int>(
      context: context,
      useRootNavigator: true,
      barrierDismissible: false,
      builder: (_) => const SpinWheelDialog(),
    );
  }

  @override
  void showRankingsBottomSheet(BuildContext context, RankModel rankModel) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Sıralama",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              if (rankModel.rankings?.isEmpty ?? true)
                const Text("Henüz kimse sıralamada değil.")
              else
                ListView.builder(
                  shrinkWrap: true,
                  itemCount: rankModel.rankings!.length,
                  itemBuilder: (context, index) {
                    final r = rankModel.rankings![index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: r.isMe == true
                            ? Colors.green.shade400
                            : Colors.grey.shade300,
                        child: Text(r.rank.toString()),
                      ),
                      title: Text(
                        r.userId ?? "Bilinmeyen",
                        style: TextStyle(
                          fontWeight: r.isMe == true ? FontWeight.bold : null,
                        ),
                      ),
                      trailing: Text(
                        "${r.score} puan",
                        style: TextStyle(
                          fontWeight: r.isMe == true ? FontWeight.bold : null,
                        ),
                      ),
                    );
                  },
                ),
              const Divider(height: 32),
              if (rankModel.myRank != null)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Senin sıran: ",
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    Text(
                      "#${rankModel.myRank!.rank ?? '-'}",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      "${rankModel.myRank!.score ?? 0} puan",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

class AnswerQuestionCard extends StatelessWidget {
  const AnswerQuestionCard({
    required this.wheelMultiplier,
    required this.intervalTimeLeft,
    required this.questionModel,
    required this.myRank,
    required this.hasAnswered,
    required this.onYesTap,
    required this.onNoTap,
    required this.score,
    super.key,
  });

  final int wheelMultiplier;
  final int intervalTimeLeft;
  final int score;
  final QuestionModel? questionModel;
  final MyRank? myRank;
  final bool hasAnswered;
  final VoidCallback onYesTap;
  final VoidCallback onNoTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (wheelMultiplier > 1)
              AnimatedTicketWidget(
                text: "X$wheelMultiplier",
                multiplier: wheelMultiplier,
              )
            else
              const SizedBox(),
            const Spacer(),

            QuestionTimer(remaining: intervalTimeLeft, total: 15),
          ],
        ),
        const SizedBox(height: 16),
        QuestionCard(questionModel: questionModel!),
        const Spacer(),
        if (!hasAnswered && intervalTimeLeft > 1)
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: onYesTap,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('Evet'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: onNoTap,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('Hayır'),
                ),
              ),
            ],
          )
        else
          const SizedBox(height: 48),
        const Spacer(),
        RankScoreBar(rank: 12, score: score, myRank: myRank ?? MyRank()),
      ],
    );
  }
}
