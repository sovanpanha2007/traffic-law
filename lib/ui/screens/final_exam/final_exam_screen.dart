import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../model/achievement/certificate.dart';
import '../../../model/learning/learning_topic.dart';
import '../../../model/quiz/quiz.dart';
import '../../../model/quiz/quiz_attempt.dart';
import '../../../service/user_achievement_service.dart';
import '../../../service/user_progress_service.dart';
import '../../theme/theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/certificate_card.dart';
import 'exam_question_screen.dart';

// The page behind the last circle of the roadmap: the rules, the name and
// Start exam. Once the exam is passed it only shows the certificate.
class FinalExamScreen extends StatefulWidget {
  const FinalExamScreen({
    super.key,
    required this.topics,
    this.certificate,
    this.onCertificate,
  });

  final List<LearningTopic> topics;
  final Certificate? certificate; // null = not earned yet
  // Keeps and saves the certificate. Throws when the phone cannot save it.
  final Future<void> Function(Certificate certificate)? onCertificate;

  @override
  State<FinalExamScreen> createState() => _FinalExamScreenState();
}

class _FinalExamScreenState extends State<FinalExamScreen> {
  final _name = TextEditingController();
  late Quiz _exam = _newExam();
  late Certificate? _certificate = widget.certificate;
  String? _nameError;
  bool _saveFailed = false;

  @override
  void initState() {
    super.initState();
    // Saved again, in case an earlier save failed and the learner left.
    final certificate = _certificate;
    if (certificate == null) return;
    // After the first frame: saving also updates the roadmap behind this page.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _save(certificate);
    });
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Quiz _newExam() => UserProgressService().buildExam(widget.topics, Random());

  void _start() {
    // A second quick tap must not open a second exam.
    if (ModalRoute.of(context)?.isCurrent != true) return;
    if (!Certificate.isNameAllowed(_name.text)) {
      setState(() => _nameError = 'Type your name first.');
      return;
    }
    FocusScope.of(context).unfocus();
    _exam = _newExam(); // every try gets new questions
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) =>
            ExamQuestionScreen(exam: _exam, onFinished: _onFinished),
      ),
    );
  }

  // Runs before the result is shown, so closing the app there loses nothing.
  void _onFinished(QuizAttempt attempt) {
    if (!_exam.isPassedBy(attempt)) return;
    final certificate = UserAchievementService().issueCertificate(
      exam: _exam,
      attempt: attempt,
      holderName: _name.text,
      issuedAt: attempt.submittedAt!,
    );
    setState(() => _certificate = certificate);
    _save(certificate);
  }

  Future<void> _save(Certificate certificate) async {
    var failed = false;
    try {
      await widget.onCertificate?.call(certificate);
    } catch (error, stackTrace) {
      debugPrint('Could not save the certificate: $error\n$stackTrace');
      failed = true;
    }
    if (mounted) setState(() => _saveFailed = failed);
  }

  @override
  Widget build(BuildContext context) {
    final certificate = _certificate;
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        title: Text(certificate == null ? 'Final exam' : 'Certificate'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
        children: certificate == null
            ? _rulesAndName()
            : _certificateView(certificate),
      ),
      bottomNavigationBar: certificate == null
          ? SafeArea(
              minimum: const EdgeInsets.all(16),
              child: AppButton('Start exam', onTap: _start),
            )
          : null,
    );
  }

  List<Widget> _rulesAndName() {
    return [
      Text(
        '${_exam.questions.length} questions',
        style: const TextStyle(
          fontSize: 40,
          fontWeight: FontWeight.bold,
          color: AppTheme.primary,
        ),
      ),
      Text(
        'You have ${_exam.timeLimit.inMinutes} minutes. '
        'Get ${_exam.passCount} right to pass.',
        style: const TextStyle(fontSize: 16, color: AppTheme.textSub),
      ),
      const SizedBox(height: 16),
      const Text(
        'Finish it in one go. If you leave, your answers are lost. '
        'You see the result at the end.',
        style: TextStyle(fontSize: 16, color: AppTheme.textSub),
      ),
      const SizedBox(height: 24),
      TextField(
        controller: _name,
        maxLength: Certificate.maxNameLength,
        textCapitalization: TextCapitalization.words,
        autocorrect: false,
        // A curly apostrophe is not an allowed character.
        smartQuotesType: SmartQuotesType.disabled,
        inputFormatters: [
          FilteringTextInputFormatter.allow(Certificate.nameCharacters),
        ],
        onChanged: (_) {
          if (_nameError != null) setState(() => _nameError = null);
        },
        decoration: InputDecoration(
          labelText: 'Name on the certificate',
          helperText: "Use English letters. You can't change it later.",
          helperMaxLines: 3,
          errorText: _nameError,
          border: const OutlineInputBorder(),
        ),
      ),
    ];
  }

  List<Widget> _certificateView(Certificate certificate) {
    return [
      CertificateCard(certificate: certificate, quizzesLeft: 0),
      if (_saveFailed) ...[
        const SizedBox(height: 24),
        const Text(
          'Could not save your certificate. '
          'It will be lost when you close the app.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: AppTheme.wrong),
        ),
        const SizedBox(height: 12),
        AppButton('Try again', onTap: () => _save(certificate)),
      ],
    ];
  }
}
