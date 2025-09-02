import 'dart:developer';

import 'package:bilbank/data/local_storage/local_storage.dart';
import 'package:bilbank/data/local_storage/local_storage_impl.dart';
import 'package:bilbank/data/local_storage/local_storage_keys.dart';
import 'package:bilbank/data/models/models/question_answer_model.dart';
import 'package:bilbank/data/models/models/question_model.dart';
import 'package:bilbank/data/models/models/rank_model.dart';
import 'package:bilbank/data/socketService/quiz_socket_service.dart';
import 'package:flutter/material.dart';

class QuizViewModel extends ChangeNotifier {
  final QuizSocketService _socketService = QuizSocketService();
  final LocalStorage _localStorage = LocalStorageImpl();

  QuestionModel? _questionModel;
  QuestionModel? get questionModel => _questionModel;

  int _intervalTimeLeft = 0;
  int get intervalTimeLeft => _intervalTimeLeft;

  int _timeLeft = 0;
  int get timeLeft => _timeLeft;

  int _score = 0;
  int get score => _intervalTimeLeft <= 1 ? (_pendingScore ?? _score) : _score;

  int? _pendingScore;

  QuestionAnswerModel? _lastAnswerResult;
  QuestionAnswerModel? get lastAnswerResult => _lastAnswerResult;

  Future<String?> getToken() async =>
      await _localStorage.getValue<String>(LocalStorageKeys.accessToken, "");

  String? startedRoomId;
  DateTime? startedAt;

  String? endedRoomId;
  List<String> joinedUsers = [];

  RankModel? _ranks;
  RankModel? get ranks => _ranks;

  bool _shouldShowResultSnack = false;
  bool get shouldShowResultSnack => _shouldShowResultSnack;

  bool _isUseCark = false;
  bool get isUseCark => _isUseCark;
  set isUseCark(bool value) {
    _isUseCark = value;
    notifyListeners();
  }

  int _wheelMultiplier = 1;
  int get wheelMultiplier => _wheelMultiplier;
  set wheelMultiplier(int value) {
    _wheelMultiplier = value;
    notifyListeners();
  }

  void initVM(String token) {
    _socketService.setNotifierCallback(_handleSocketEvent);
    _socketService.initSocket(token: token);
    _socketService.connect();
  }

  void _handleSocketEvent(String event, dynamic data) {
    switch (event) {
      case 'started':
        startedRoomId = data['roomId'];
        startedAt = DateTime.tryParse(data['startedAt'] ?? '');
        break;

      case 'timeLeft':
        listenTimeLeft(data['timeLeft']);
        break;

      case 'intervalTimeLeft':
        listenIntervalTimeLeft(data['timeLeft']);
        break;

      case 'intervalPing':
        listenIntervalPing(data);
        break;

      case 'answerResult':
        listenAnswerResult(data);
        break;

      case 'rankResult':
        listenRank(data);
        break;

      case 'score':
        listenScore(data['score']);
        break;
    }

    notifyListeners(); // hepsinden sonra UI'ya haber ver
    updateScoreIfNeeded();
  }

  //OK => Son 30 saniyeyi sayan sayaç
  void listenTimeLeft(int timeLeftValue) {
    _timeLeft = timeLeftValue;
    log(timeLeftValue.toString(), name: "listenTimeLeft");
  }

  //OK => Gelen soruları dinleyen fonksiyon
  void listenIntervalPing(Map<String, dynamic> question) {
    _questionModel = QuestionModel.fromJson(question);

    // loglar
    log(_questionModel?.question ?? "", name: "listenQuestion-question");
    log(
      _questionModel?.multiplier.toString() ?? "0",
      name: "listenQuestion-multiplier",
    );

    // ✅ Sıralamayı her yeni soruda getir
    if (startedRoomId != null) {
      getRank(startedRoomId!);
    }
  }

  //OK => Gelen sorulardan sonraki 15 saniyeyi dinleyen fonksiyon
  void listenIntervalTimeLeft(int intervalTimeLeftValue) {
    _intervalTimeLeft = intervalTimeLeftValue;
    log(intervalTimeLeftValue.toString(), name: "listenIntervalTimeLeft");
  }

  //OK => Odaya giriş fonksiyonu
  void joinRoom(String roomId) {
    log(roomId, name: "joinRoom-roomId");
    _socketService.joinRoom(roomId);
  }

  bool _hasAnswered = false;
  bool get hasAnswered => _hasAnswered;

  //OK => Soruları cevaplayan fonksiyon
  void answer(
    String roomId,
    String questionId,
    bool answer,
    int wheelMultiplier,
  ) {
    _hasAnswered = true; // cevapladıktan sonra görünmesin
    _socketService.answer(roomId, questionId, answer, wheelMultiplier);
    notifyListeners();
  }

  //=> Soru Cevaplandı bayraığını temizleyen ffonksiyon
  // TODO alican: bu byarağa gerek olmayBİLİR çünkü son soru bayrağı da bu bayrağa göre de
  // yapılabilir mi kontrol et
  void resetAnswerState() {
    _hasAnswered = false;
  }

  //OK => Son cevabın durumunu dinleyen fonksiyon
  void listenAnswerResult(Map<String, dynamic> question) {
    _lastAnswerResult = QuestionAnswerModel.fromJson(question);
  }

  //OK => Son cevabı temizleyen fonksiyon
  void clearLastAnswerResult() {
    _lastAnswerResult = null;
  }

  void listenScore(int score) {
    _pendingScore = score;
    log(score.toString(), name: "listenScore");
  }

  void getRank(String roomId) {
    _socketService.getRank(roomId);
  }

  void listenRank(Map<String, dynamic> question) {
    _ranks = RankModel.fromJson(question);
    log(_ranks?.rankings.toString() ?? "", name: "listenRank");
  }

  void updateScoreIfNeeded() {
    if (_intervalTimeLeft <= 1 && _pendingScore != null) {
      _score = _pendingScore!;
      _pendingScore = null;
      _wheelMultiplier = 1;
      _isUseCark = false;
      // 👇 Sonucu gösterme bayrağı
      if (_lastAnswerResult != null) {
        _shouldShowResultSnack = true;
      }
      // Butonları tekrar göstermek için cevap durumunu sıfırla
      resetAnswerState();
    }
  }

  void clearSnackFlag() {
    _shouldShowResultSnack = false;
    notifyListeners();
  }

  //OK
  void disposeVM() {
    _socketService.disconnect();
  }
}
