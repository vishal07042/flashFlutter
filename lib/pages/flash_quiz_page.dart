import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import '../data/flash_questions.dart';
import '../utils/flash_settings.dart';

class FlashQuizPage extends StatefulWidget {
  const FlashQuizPage({Key? key}) : super(key: key);

  @override
  _FlashQuizPageState createState() => _FlashQuizPageState();
}

class _FlashQuizPageState extends State<FlashQuizPage> {
  late FlashQuestion _currentQuestion;
  int _currentLine = 0;
  Timer? _flashTimer;
  int _flashSpeed = FlashSettings.defaultFlashSpeed;
  bool _showTitle = FlashSettings.defaultShowTitle;
  FlashMode _currentMode = FlashSettings.defaultFlashMode;
  bool _isFinished = false;
  bool _isLoading = true;

  // Fill-in-blanks state
  Map<String, String?> _blanksFilled = {}; // blankId -> filled answer
  List<String> _availableOptions = [];
  List<BlankInfo> _blanks = [];
  
  // Full Recall state
  List<String?> _recallSlots = []; // Slots for lines in correct order
  List<String> _recallOptions = []; // Available lines to drag
  int _visibleSlots = 3; // Progressive reveal: start with 3 slots

  @override
  void initState() {
    super.initState();
    _loadSettingsAndStart();
  }

  Future<void> _loadSettingsAndStart() async {
    final speed = await FlashSettings.getFlashSpeed();
    final showTitle = await FlashSettings.getShowTitle();
    final mode = await FlashSettings.getFlashMode();
    
    setState(() {
      _flashSpeed = speed;
      _showTitle = showTitle;
      _currentMode = mode;
      _isLoading = false;
    });
    
    _startFlashSequence();
  }

  @override
  void dispose() {
    _flashTimer?.cancel();
    super.dispose();
  }

  void _startFlashSequence() async {
    // Reload settings on each restart to get latest values
    final speed = await FlashSettings.getFlashSpeed();
    final showTitle = await FlashSettings.getShowTitle();
    final mode = await FlashSettings.getFlashMode();
    
    _flashTimer?.cancel();
    setState(() {
      _flashSpeed = speed;
      _showTitle = showTitle;
      _currentMode = mode;
      _currentQuestion = flashQuestions[Random().nextInt(flashQuestions.length)];
      _currentLine = 0;
      _isFinished = false;
      _blanksFilled.clear();
      
      // Setup blanks for fill-in-blanks mode
      if (_currentMode == FlashMode.fillInBlanks) {
        _setupFillInBlanks();
      }
      
      // Setup Full Recall mode
      if (_currentMode == FlashMode.fullRecall) {
        _setupFullRecall();
        _visibleSlots = 3; // Start with 3 visible slots
      }
    });

    // Only start timer for Flash mode
    if (_currentMode == FlashMode.flash) {
      _flashTimer = Timer.periodic(Duration(milliseconds: _flashSpeed), (timer) {
        if (_currentLine >= _currentQuestion.lines.length - 1) {
          timer.cancel();
          setState(() {
            _isFinished = true;
          });
          Future.delayed(const Duration(seconds: 2), () {
             if(mounted) _startFlashSequence(); 
          });
        } else {
          setState(() {
            _currentLine++;
          });
        }
      });
    }
  }

  void _setupFillInBlanks() {
    _blanks.clear();
    _availableOptions.clear();
    Set<String> correctAnswers = {};
    int blankCounter = 0;

    for (int i = 0; i < _currentQuestion.lines.length; i++) {
      final line = _currentQuestion.lines[i];
      
      // Extract comparisons
      final comparisonRegex = RegExp(r'(===|!==|<=|>=|<|>|==|!=)\s*([^;{}\)]+)');
      final comparisonMatches = comparisonRegex.allMatches(line);
      for (final match in comparisonMatches) {
        final operator = match.group(1)!;
        final value = match.group(2)!.trim();
        final blankId = 'blank_${blankCounter++}';
        _blanks.add(BlankInfo(
          id: blankId,
          lineIndex: i,
          answer: '$operator $value',
          type: BlankType.comparison,
        ));
        correctAnswers.add('$operator $value');
        _blanksFilled[blankId] = null;
      }
      
      // Extract assignments
      final assignmentRegex = RegExp(r'=\s*([^;=]+)(?=;)');
      final assignmentMatches = assignmentRegex.allMatches(line);
      for (final match in assignmentMatches) {
        if (!line.contains('===') && !line.contains('==')) {
          final value = match.group(1)!.trim();
          final blankId = 'blank_${blankCounter++}';
          _blanks.add(BlankInfo(
            id: blankId,
            lineIndex: i,
            answer: value,
            type: BlankType.assignment,
          ));
          correctAnswers.add(value);
          _blanksFilled[blankId] = null;
        }
      }
    }

    // Create options list (correct answers + distractors)
    _availableOptions = correctAnswers.toList()..shuffle();
    
    // Add some distractors
    List<String> distractors = [
      'null',
      '0',
      '1',
      '-1',
      'true',
      'false',
      '> target',
      '< target',
      '=== null',
      'length',
      'mid + 1',
      'mid - 1',
    ];
    
    // Add 3-5 random distractors that aren't already in correct answers
    final random = Random();
    int distractorsToAdd = 3 + random.nextInt(3);
    for (int i = 0; i < distractorsToAdd && distractors.isNotEmpty; i++) {
      final distractor = distractors[random.nextInt(distractors.length)];
      if (!correctAnswers.contains(distractor)) {
        _availableOptions.add(distractor);
      }
      distractors.remove(distractor);
    }
    
    _availableOptions.shuffle();
  }

  void _setupFullRecall() {
    _recallSlots = List.filled(_currentQuestion.lines.length, null);
    _recallOptions = List.from(_currentQuestion.lines)..shuffle();
  }
  
  bool _checkRecallCorrect() {
    for (int i = 0; i < _recallSlots.length; i++) {
      if (_recallSlots[i] != _currentQuestion.lines[i]) {
        return false;
      }
    }
    return _recallSlots.every((slot) => slot != null);
  }
  
  bool _checkAllBlanksCorrect() {
    for (final blank in _blanks) {
      if (_blanksFilled[blank.id] != blank.answer) {
        return false;
      }
    }
    return true;
  }

  String _processLineForMode(String line, int lineIndex) {
    switch (_currentMode) {
      case FlashMode.flash:
      case FlashMode.peek:
        return line;
      
      case FlashMode.fillInBlanks:
        // This is now handled by _buildFillInBlanksLine
        return line;
      
      case FlashMode.skeleton:
        // Show only structure keywords
        if (line.trim().startsWith('while') || 
            line.trim().startsWith('for') ||
            line.trim().startsWith('if') ||
            line.trim().startsWith('else')) {
          return line.replaceAllMapped(
            RegExp(r'\([^)]+\)'),
            (match) => '(___)'
          );
        }
        if (line.trim() == '{' || line.trim() == '}' || line.trim() == '};') {
          return line;
        }
        return line.replaceAll(RegExp(r'[^\s]'), '_');
      
      case FlashMode.fullRecall:
        // Show only spacing/indentation
        if (line.trim() == '{' || line.trim() == '}' || line.trim() == '};') {
          return line;
        }
        return line.replaceAll(RegExp(r'[^\s]'), '_');
    }
  }

  Widget _buildFillInBlanksLine(String line, int lineIndex) {
    final blanksInLine = _blanks.where((b) => b.lineIndex == lineIndex).toList();
    
    if (blanksInLine.isEmpty) {
      return Text(
        line,
        style: const TextStyle(
          fontSize: 16,
          color: Colors.white,
          fontFamily: 'monospace',
          height: 1.5,
        ),
      );
    }

    List<InlineSpan> spans = [];
    String remainingLine = line;
    int offset = 0;

    for (final blank in blanksInLine) {
      // Find the answer in the line
      final answerIndex = remainingLine.indexOf(blank.answer);
      if (answerIndex == -1) continue;

      // Add text before the blank
      if (answerIndex > 0) {
        spans.add(TextSpan(
          text: remainingLine.substring(0, answerIndex),
          style: const TextStyle(color: Colors.white),
        ));
      }

      // Add the drop target
      final filled = _blanksFilled[blank.id];
      spans.add(WidgetSpan(
        child: DragTarget<String>(
          builder: (context, candidateData, rejectedData) {
            final isHovering = candidateData.isNotEmpty;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: filled != null
                    ? (filled == blank.answer 
                        ? Colors.green.withOpacity(0.3)
                        : Colors.red.withOpacity(0.3))
                    : (isHovering
                        ? Colors.amber.withOpacity(0.3)
                        : Colors.grey.withOpacity(0.2)),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: filled != null
                      ? (filled == blank.answer ? Colors.green : Colors.red)
                      : (isHovering ? Colors.amber : Colors.grey),
                  width: 2,
                ),
              ),
              child: Text(
                filled ?? '___',
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'monospace',
                  color: filled != null ? Colors.white : Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
              ),
            );
          },
          onWillAccept: (data) => _blanksFilled[blank.id] == null,
          onAccept: (data) {
            setState(() {
              _blanksFilled[blank.id] = data;
              _availableOptions.remove(data);
              
              // Check if all correct
              if (_checkAllBlanksCorrect()) {
                Future.delayed(const Duration(seconds: 1), () {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Perfect! 🎉 All blanks filled correctly!'),
                        backgroundColor: Colors.green,
                        duration: Duration(seconds: 2),
                      ),
                    );
                  }
                });
              }
            });
          },
        ),
      ));

      // Update remaining line
      remainingLine = remainingLine.substring(answerIndex + blank.answer.length);
      offset = answerIndex + blank.answer.length;
    }

    // Add remaining text
    if (remainingLine.isNotEmpty) {
      spans.add(TextSpan(
        text: remainingLine,
        style: const TextStyle(color: Colors.white),
      ));
    }

    return RichText(
      text: TextSpan(
        style: const TextStyle(
          fontSize: 16,
          fontFamily: 'monospace',
          height: 1.5,
        ),
        children: spans,
      ),
    );
  }

  Widget _buildModeContent() {
    switch (_currentMode) {
      case FlashMode.flash:
        return _buildFlashMode();
      
      case FlashMode.peek:
        return _buildPeekMode();
      
      case FlashMode.fillInBlanks:
        return _buildFillInBlanksMode();
      
      case FlashMode.fullRecall:
        return _buildFullRecallMode();
        
      case FlashMode.skeleton:
        return _buildStaticMode();
    }
  }

  Widget _buildFlashMode() {
    String prevLine = _currentLine > 0 ? _currentQuestion.lines[_currentLine - 1] : "";
    String currLine = _currentQuestion.lines[_currentLine];
    String nextLine = _currentLine < _currentQuestion.lines.length - 1 ? _currentQuestion.lines[_currentLine + 1] : "";

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // PREV
        Text(
          prevLine,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            color: Colors.white.withOpacity(0.3),
            fontFamily: 'monospace',
          ),
        ),
        const SizedBox(height: 10),
        
        // CURR
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Colors.cyanAccent.withOpacity(0.2),
                blurRadius: 10,
                spreadRadius: 2,
              )
            ]
          ),
          child: Text(
            currLine,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontFamily: 'monospace',
            ),
          ),
        ),
        const SizedBox(height: 10),
        
        // NEXT
        Text(
          nextLine,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            color: Colors.white.withOpacity(0.3),
            fontFamily: 'monospace',
          ),
        ),
        
        if (_isFinished)
          Padding(
            padding: const EdgeInsets.only(top: 40.0),
            child: ElevatedButton.icon(
              onPressed: _startFlashSequence,
              icon: const Icon(Icons.refresh),
              label: const Text("Flash Again"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.cyanAccent,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          )
      ],
    );
  }

  Widget _buildPeekMode() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          constraints: const BoxConstraints(maxWidth: 600),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: Colors.cyanAccent.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: _currentQuestion.lines.map((line) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Text(
                  line,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontFamily: 'monospace',
                    height: 1.5,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 30),
        ElevatedButton.icon(
          onPressed: _startFlashSequence,
          icon: const Icon(Icons.refresh),
          label: const Text("Next Question"),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.cyanAccent,
            foregroundColor: Colors.black,
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 12,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFillInBlanksMode() {
    final allCorrect = _checkAllBlanksCorrect();
    final hasUnanswered = _blanksFilled.values.any((v) => v == null);

    return Column(
      children: [
        // Code display with drop zones
        Container(
          constraints: const BoxConstraints(maxWidth: 900),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: Colors.amber.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(_currentQuestion.lines.length, (i) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: _buildFillInBlanksLine(_currentQuestion.lines[i], i),
              );
            }),
          ),
        ),
        
        const SizedBox(height: 30),
        
        // Options to drag
        if (_availableOptions.isNotEmpty) ...[
          const Text(
            'Drag options to fill the blanks:',
            style: TextStyle(
              fontSize: 16,
              color: Colors.amber,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 15),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: _availableOptions.map((option) {
              return Draggable<String>(
                data: option,
                feedback: Material(
                  color: Colors.transparent,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.amber,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.amber.withOpacity(0.5),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Text(
                      option,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                ),
                childWhenDragging: Opacity(
                  opacity: 0.3,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.grey,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      option,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.amber,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    option,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
        
        const SizedBox(height: 30),
        
        // Action buttons
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  // Return all filled items back to options
                  for (final entry in _blanksFilled.entries) {
                    if (entry.value != null) {
                      _availableOptions.add(entry.value!);
                    }
                  }
                  _blanksFilled.updateAll((key, value) => null);
                  _availableOptions.shuffle();
                });
              },
              icon: const Icon(Icons.refresh),
              label: const Text("Reset"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(width: 15),
            ElevatedButton.icon(
              onPressed: _startFlashSequence,
              icon: const Icon(Icons.skip_next),
              label: const Text("Next Question"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFullRecallMode() {
    final allCorrect = _checkRecallCorrect();
    final visibleSlotsToShow = _visibleSlots.clamp(0, _recallSlots.length);

    return Column(
      children: [
        // Drop zones for code lines (progressive reveal)
        Container(
          constraints: const BoxConstraints(maxWidth: 900),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: Colors.red.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Progress indicator
              Padding(
                padding: const EdgeInsets.only(bottom: 15.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Lines unlocked: $visibleSlotsToShow / ${_recallSlots.length}',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.red.shade300,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (visibleSlotsToShow < _recallSlots.length)
                      Text(
                        '🔒 ${_recallSlots.length - visibleSlotsToShow} more to unlock',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade400,
                        ),
                      ),
                  ],
                ),
              ),
              
              // Drop zones
              ...List.generate(visibleSlotsToShow, (index) {
                final line = _recallSlots[index];
                final isCorrect = line != null && line == _currentQuestion.lines[index];
                
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6.0),
                  child: DragTarget<String>(
                    builder: (context, candidateData, rejectedData) {
                      final isHovering = candidateData.isNotEmpty;
                      
                      return Container(
                        constraints: const BoxConstraints(minHeight: 50),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: line != null
                              ? (isCorrect
                                  ? Colors.green.withOpacity(0.2)
                                  : Colors.red.withOpacity(0.2))
                              : (isHovering
                                  ? Colors.red.withOpacity(0.15)
                                  : Colors.grey.withOpacity(0.1)),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: line != null
                                ? (isCorrect ? Colors.green : Colors.red)
                                : (isHovering ? Colors.red : Colors.grey.withOpacity(0.3)),
                            width: 2,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: Colors.red.withOpacity(0.3),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: line != null
                                  ? Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            line,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              color: Colors.white,
                                              fontFamily: 'monospace',
                                            ),
                                          ),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.close, size: 20),
                                          color: Colors.white70,
                                          onPressed: () {
                                            setState(() {
                                              _recallOptions.add(line);
                                              _recallSlots[index] = null;
                                            });
                                          },
                                        ),
                                      ],
                                    )
                                  : const Text(
                                      'Drop line here...',
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.grey,
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      );
                    },
                    onWillAccept: (data) => _recallSlots[index] == null,
                    onAccept: (data) {
                      setState(() {
                        _recallSlots[index] = data;
                        _recallOptions.remove(data);
                        
                        // Check if all visible slots are correctly filled
                        bool allVisibleCorrect = true;
                        for (int i = 0; i < visibleSlotsToShow; i++) {
                          if (_recallSlots[i] != _currentQuestion.lines[i]) {
                            allVisibleCorrect = false;
                            break;
                          }
                        }
                        
                        // Reveal more slots if all visible are correct
                        if (allVisibleCorrect && _visibleSlots < _recallSlots.length) {
                          _visibleSlots = (_visibleSlots + 2).clamp(0, _recallSlots.length);
                          
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Great! 🎉 Unlocked ${_visibleSlots > _recallSlots.length ? 'remaining' : '2 more'} lines!'),
                              backgroundColor: Colors.orange,
                              duration: const Duration(seconds: 1),
                            ),
                          );
                        }
                        
                        // Check if all correct
                        if (_checkRecallCorrect()) {
                          Future.delayed(const Duration(milliseconds: 500), () {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Perfect! 🎉 Code reconstructed correctly!'),
                                  backgroundColor: Colors.green,
                                  duration: Duration(seconds: 2),
                                ),
                              );
                            }
                          });
                        }
                      });
                    },
                  ),
                );
              }),
            ],
          ),
        ),
        
        const SizedBox(height: 30),
        
        // Draggable code lines
        if (_recallOptions.isNotEmpty) ...[
          const Text(
            'Drag lines to reconstruct the code:',
            style: TextStyle(
              fontSize: 16,
              color: Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 15),
          Container(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _recallOptions.map((line) {
                return Draggable<String>(
                  data: line,
                  feedback: Material(
                    color: Colors.transparent,
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 300),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.red.withOpacity(0.5),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Text(
                        line,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                  ),
                  childWhenDragging: Opacity(
                    opacity: 0.3,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.grey,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        line,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.red,
                        width: 2,
                      ),
                    ),
                    child: Text(
                      line,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
        
        const SizedBox(height: 30),
        
        // Action buttons
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  // Return all placed lines back to options
                  for (final line in _recallSlots) {
                    if (line != null) {
                      _recallOptions.add(line);
                    }
                  }
                  _recallSlots = List.filled(_currentQuestion.lines.length, null);
                  _recallOptions.shuffle();
                  _visibleSlots = 3; // Reset to 3 visible slots
                });
              },
              icon: const Icon(Icons.refresh),
              label: const Text("Reset"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(width: 15),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  // Show solution
                  for (int i = 0; i < _currentQuestion.lines.length; i++) {
                    if (_recallSlots[i] == null) {
                      _recallSlots[i] = _currentQuestion.lines[i];
                      _recallOptions.remove(_currentQuestion.lines[i]);
                    }
                  }
                });
              },
              icon: const Icon(Icons.lightbulb),
              label: const Text("Show Solution"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(width: 15),
            ElevatedButton.icon(
              onPressed: _startFlashSequence,
              icon: const Icon(Icons.skip_next),
              label: const Text("Next Question"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStaticMode() {
    final Color modeColor = _currentMode == FlashMode.skeleton
        ? Colors.purple
        : Colors.red;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          constraints: const BoxConstraints(maxWidth: 600),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: modeColor.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: _currentQuestion.lines.asMap().entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Text(
                  _processLineForMode(entry.value, entry.key),
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontFamily: 'monospace',
                    height: 1.5,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 30),
        ElevatedButton.icon(
          onPressed: _startFlashSequence,
          icon: const Icon(Icons.refresh),
          label: const Text("Next Question"),
          style: ElevatedButton.styleFrom(
            backgroundColor: modeColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 12,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.cyanAccent),
      );
    }

    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.code, size: 50, color: Colors.cyanAccent),
              const SizedBox(height: 15),
              
              // Question Title (conditional)
              if (_showTitle)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.deepPurpleAccent.withOpacity(0.3),
                        Colors.cyanAccent.withOpacity(0.3),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.cyanAccent.withOpacity(0.5),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    _currentQuestion.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              
              SizedBox(height: _showTitle ? 25 : 20),
              
              // Mode content
              _buildModeContent(),
            ],
          ),
        ),
      ),
    );
  }
}

// Helper classes
class BlankInfo {
  final String id;
  final int lineIndex;
  final String answer;
  final BlankType type;

  BlankInfo({
    required this.id,
    required this.lineIndex,
    required this.answer,
    required this.type,
  });
}

enum BlankType {
  comparison,
  assignment,
  function,
}
