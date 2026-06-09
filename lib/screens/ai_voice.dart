import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:http/http.dart' as http;
import 'package:flutter_tts/flutter_tts.dart';
import 'dart:ui';
import '../services/api_keys.dart';

// ✅ Phase 3 — Real Gemini AI + flutter_tts voice response
// pubspec.yaml mein add karo:
//   flutter_tts: ^4.0.2
// (http aur speech_to_text pehle se hain)

class AIVoiceScreen extends StatefulWidget {
  const AIVoiceScreen({super.key});

  @override
  State<AIVoiceScreen> createState() => _AIVoiceScreenState();
}

class _AIVoiceScreenState extends State<AIVoiceScreen>
    with TickerProviderStateMixin {
  // =========================================================================
  // STATE & CONTROLLERS
  // =========================================================================
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // Real Speech-to-Text Instance
  final stt.SpeechToText _speech = stt.SpeechToText();

  // ✅ Real Text-to-Speech Instance
  final FlutterTts _tts = FlutterTts();

  // Animations for the Central Voice Orb
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  bool _isListening = false;
  bool _isTyping = false;
  bool _isSpeaking = false;

  // ✅ Gemini REST URL — same as database_service
  static const String _geminiUrl =
      'https://generativelanguage.googleapis.com/v1/models/gemini-1.5-flash:generateContent';

  // Chat conversation history — Gemini ko context dene ke liye
  final List<Map<String, dynamic>> _conversationHistory = [];

  // Chat UI messages
  final List<Map<String, dynamic>> _messages = [
    {
      'sender': 'ai',
      'text':
          'AURA System Online. Real-time voice matrix initialized. Waiting for audio input...',
      'timestamp': DateTime.now(),
    }
  ];

  @override
  void initState() {
    super.initState();

    // Glowing Pulse Animation Setup
    _pulseController = AnimationController(
        vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
        CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut));

    // ✅ TTS setup
    _initTTS();
  }

  // =========================================================================
  // ✅ TTS INIT
  // =========================================================================
  Future<void> _initTTS() async {
    await _tts.setLanguage("en-US");
    await _tts.setSpeechRate(0.45);
    await _tts.setVolume(1.0);
    await _tts.setPitch(0.9);

    _tts.setStartHandler(() {
      if (mounted) setState(() => _isSpeaking = true);
    });
    _tts.setCompletionHandler(() {
      if (mounted) setState(() => _isSpeaking = false);
    });
    _tts.setErrorHandler((msg) {
      if (mounted) setState(() => _isSpeaking = false);
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _pulseController.dispose();
    _tts.stop();
    super.dispose();
  }

  // =========================================================================
  // ✅ GEMINI AI CALL
  // =========================================================================
  Future<String?> _callGemini(String userMessage) async {
    try {
      // Conversation history mein user message add karo
      _conversationHistory.add({
        "role": "user",
        "parts": [{"text": userMessage}]
      });

      // System context + full conversation history
      final List<Map<String, dynamic>> contents = [
        {
          "role": "user",
          "parts": [
            {
              "text":
                  "You are AURA, an elite AI life coach and personal assistant. "
                      "You are futuristic, direct, confident, and motivating. "
                      "Keep responses short — max 3 sentences. "
                      "No greetings, no fluff. Just sharp, powerful insights."
            }
          ]
        },
        {
          "role": "model",
          "parts": [
            {"text": "AURA online. Ready to assist. What do you need?"}
          ]
        },
        ..._conversationHistory,
      ];

      final response = await http.post(
        Uri.parse('$_geminiUrl?key=${ApiKeys.geminiKey}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "contents": contents,
          "generationConfig": {
            "maxOutputTokens": 150,
            "temperature": 0.8,
          }
        }),
      ).timeout(const Duration(seconds: 15));

      debugPrint('AI Voice — Gemini status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        final text = jsonBody['candidates']?[0]?['content']?['parts']?[0]
            ?['text'] as String?;
        debugPrint('AI Voice — Gemini reply: $text');

        if (text != null) {
          _conversationHistory.add({
            "role": "model",
            "parts": [{"text": text}]
          });
        }
        return text;
      } else {
        debugPrint('AI Voice — Gemini error: ${response.body}');
        return null;
      }
    } catch (e) {
      debugPrint('AI Voice — Exception: $e');
      return null;
    }
  }

  // =========================================================================
  // 🎙️ CORE LOGIC: REAL VOICE CAPTURE
  // =========================================================================
  void _listen() async {
    // Agar TTS bol raha hai toh pehle band karo
    if (_isSpeaking) {
      await _tts.stop();
      setState(() => _isSpeaking = false);
      return;
    }

    if (!_isListening) {
      bool available = await _speech.initialize(
        onStatus: (val) {
          if (val == 'done' || val == 'notListening') {
            if (mounted) {
              setState(() {
                _isListening = false;
                _pulseController.duration = const Duration(seconds: 2);
                _pulseController.repeat(reverse: true);
              });
            }
          }
        },
        onError: (val) {
          if (mounted) setState(() => _isListening = false);
        },
      );

      if (available) {
        setState(() {
          _isListening = true;
          _pulseController.duration = const Duration(milliseconds: 500);
          _pulseController.repeat(reverse: true);
        });

        _speech.listen(
          onResult: (val) {
            setState(() {
              _messageController.text = val.recognizedWords;
            });
          },
        );
      }
    } else {
      setState(() {
        _isListening = false;
        _pulseController.duration = const Duration(seconds: 2);
        _pulseController.repeat(reverse: true);
      });
      _speech.stop();

      if (_messageController.text.isNotEmpty) {
        _sendMessage();
      }
    }
  }

  // =========================================================================
  // 🧠 CORE LOGIC: SEND MESSAGE → GEMINI → TTS
  // =========================================================================
  void _sendMessage() async {
    String text = _messageController.text.trim();
    if (text.isEmpty) return;

    // 1. User message UI mein add karo
    setState(() {
      _messages.insert(0, {
        'sender': 'user',
        'text': text,
        'timestamp': DateTime.now(),
      });
      _isTyping = true;
    });

    _messageController.clear();

    // 2. ✅ Real Gemini API call
    final String? aiReply = await _callGemini(text);

    if (!mounted) return;

    final String finalReply = aiReply?.trim() ??
        "Neural link unstable. Please try again, Founder.";

    setState(() {
      _isTyping = false;
      _messages.insert(0, {
        'sender': 'ai',
        'text': finalReply,
        'timestamp': DateTime.now(),
      });
    });

    // 3. ✅ TTS — AI response bolega
    await _tts.speak(finalReply);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D15),
      body: Stack(
        children: [
          // ==========================================
          // 🌌 1. NEON BACKGROUND EFFECTS
          // ==========================================
          Positioned(
              top: 100,
              left: -100,
              child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color:
                          const Color(0xFF00D4FF).withValues(alpha: 0.1)))),
          Positioned(
              bottom: -50,
              right: -100,
              child: Container(
                  width: 350,
                  height: 350,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color:
                          const Color(0xFF6C63FF).withValues(alpha: 0.15)))),
          BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
              child: Container(color: Colors.transparent)),

          // ==========================================
          // 📱 2. MAIN CHAT INTERFACE
          // ==========================================
          SafeArea(
            child: Column(
              children: [
                // --- TOP HEADER ---
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 15),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.05),
                            shape: BoxShape.circle,
                            border: Border.all(
                                color:
                                    Colors.white.withValues(alpha: 0.1))),
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back_rounded,
                              color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                      Column(
                        children: [
                          const Text("AURA NEURAL LINK",
                              style: TextStyle(
                                  color: Color(0xFF00D4FF),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 4)),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                    color: Colors.greenAccent,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                          color: Colors.greenAccent,
                                          blurRadius: 5)
                                    ]),
                              ),
                              const SizedBox(width: 8),
                              // ✅ Status — listening/speaking/idle
                              Text(
                                _isListening
                                    ? "Listening..."
                                    : _isSpeaking
                                        ? "AURA Speaking..."
                                        : "Voice Engine Active",
                                style: const TextStyle(
                                    color: Colors.white54,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold),
                              )
                            ],
                          )
                        ],
                      ),
                      // ✅ Stop TTS button
                      _isSpeaking
                          ? GestureDetector(
                              onTap: () async {
                                await _tts.stop();
                                setState(() => _isSpeaking = false);
                              },
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.redAccent
                                      .withValues(alpha: 0.15),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: Colors.redAccent
                                          .withValues(alpha: 0.4)),
                                ),
                                child: const Icon(Icons.stop_rounded,
                                    color: Colors.redAccent, size: 20),
                              ),
                            )
                          : const SizedBox(width: 48),
                    ],
                  ),
                ),

                // --- CHAT LISTVIEW ---
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    reverse: true,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 20),
                    itemCount:
                        _messages.length + (_isTyping ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (_isTyping && index == 0) {
                        return _buildTypingIndicator();
                      }
                      int msgIndex = _isTyping ? index - 1 : index;
                      final message = _messages[msgIndex];
                      bool isMe = message['sender'] == 'user';
                      return _buildMessageBubble(
                          message['text'], isMe);
                    },
                  ),
                ),

                // ==========================================
                // 🎛️ 3. VOICE & TEXT INPUT CONSOLE
                // ==========================================
                Container(
                  padding: const EdgeInsets.only(
                      left: 20, right: 20, top: 15, bottom: 25),
                  decoration: BoxDecoration(
                    color:
                        const Color(0xFF15151E).withValues(alpha: 0.9),
                    border: Border(
                        top: BorderSide(
                            color:
                                Colors.white.withValues(alpha: 0.05))),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withValues(alpha: 0.5),
                          blurRadius: 20,
                          offset: const Offset(0, -10))
                    ],
                  ),
                  child: Column(
                    children: [
                      // CENTRAL GLOWING ORB
                      AnimatedBuilder(
                        animation: _pulseAnimation,
                        builder: (context, child) {
                          return GestureDetector(
                            onTap: _listen,
                            child: Container(
                              width: 70,
                              height: 70,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _isListening
                                    ? const Color(0xFF00D4FF)
                                        .withValues(alpha: 0.2)
                                    : _isSpeaking
                                        ? Colors.greenAccent
                                            .withValues(alpha: 0.15)
                                        : const Color(0xFF6C63FF)
                                            .withValues(alpha: 0.1),
                                border: Border.all(
                                  color: _isListening
                                      ? const Color(0xFF00D4FF)
                                      : _isSpeaking
                                          ? Colors.greenAccent
                                          : const Color(0xFF6C63FF)
                                              .withValues(alpha: 0.5),
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: _isListening
                                        ? const Color(0xFF00D4FF)
                                            .withValues(alpha: 0.5 *
                                                _pulseAnimation.value)
                                        : _isSpeaking
                                            ? Colors.greenAccent
                                                .withValues(
                                                    alpha: 0.4 *
                                                        _pulseAnimation
                                                            .value)
                                            : const Color(0xFF6C63FF)
                                                .withValues(
                                                    alpha: 0.3 *
                                                        _pulseAnimation
                                                            .value),
                                    blurRadius:
                                        30 * _pulseAnimation.value,
                                    spreadRadius:
                                        5 * _pulseAnimation.value,
                                  )
                                ],
                              ),
                              child: Center(
                                child: Icon(
                                  _isListening
                                      ? Icons.graphic_eq_rounded
                                      : _isSpeaking
                                          ? Icons.volume_up_rounded
                                          : Icons.mic_none_rounded,
                                  color: _isListening
                                      ? Colors.white
                                      : _isSpeaking
                                          ? Colors.greenAccent
                                          : const Color(0xFF6C63FF),
                                  size: 30,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _isListening
                            ? "RECORDING..."
                            : _isSpeaking
                                ? "TAP TO STOP"
                                : "TAP TO SPEAK",
                        style: TextStyle(
                          color: _isListening
                              ? const Color(0xFF00D4FF)
                              : _isSpeaking
                                  ? Colors.greenAccent
                                  : Colors.white38,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // TEXT INPUT FIELD
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.03),
                                borderRadius: BorderRadius.circular(25),
                                border: Border.all(
                                    color: Colors.white
                                        .withValues(alpha: 0.1)),
                              ),
                              child: TextField(
                                controller: _messageController,
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 14),
                                decoration: InputDecoration(
                                  hintText: "Or type your command...",
                                  hintStyle: TextStyle(
                                      color: Colors.white
                                          .withValues(alpha: 0.3),
                                      fontSize: 14),
                                  border: InputBorder.none,
                                ),
                                onSubmitted: (value) => _sendMessage(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 15),
                          GestureDetector(
                            onTap: _sendMessage,
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFF6C63FF),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF6C63FF)
                                        .withValues(alpha: 0.4),
                                    blurRadius: 10,
                                  )
                                ],
                              ),
                              child: const Icon(Icons.send_rounded,
                                  color: Colors.white, size: 20),
                            ),
                          )
                        ],
                      )
                    ],
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  // =========================================================================
  // 📂 HELPER WIDGETS
  // =========================================================================
  Widget _buildMessageBubble(String text, bool isMe) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isMe
              ? const Color(0xFF6C63FF).withValues(alpha: 0.2)
              : const Color(0xFF00D4FF).withValues(alpha: 0.1),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: isMe
                ? const Radius.circular(20)
                : const Radius.circular(0),
            bottomRight: isMe
                ? const Radius.circular(0)
                : const Radius.circular(20),
          ),
          border: Border.all(
            color: isMe
                ? const Color(0xFF6C63FF).withValues(alpha: 0.5)
                : const Color(0xFF00D4FF).withValues(alpha: 0.3),
          ),
          boxShadow: [
            BoxShadow(
              color: isMe
                  ? const Color(0xFF6C63FF).withValues(alpha: 0.1)
                  : const Color(0xFF00D4FF).withValues(alpha: 0.05),
              blurRadius: 10,
            )
          ],
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isMe ? Colors.white : const Color(0xFFE0E0FF),
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        decoration: BoxDecoration(
          color: const Color(0xFF00D4FF).withValues(alpha: 0.1),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
          border: Border.all(
              color: const Color(0xFF00D4FF).withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.blur_on_rounded,
                color: Color(0xFF00D4FF), size: 16),
            const SizedBox(width: 10),
            Text(
              "AURA is processing...",
              style: TextStyle(
                color: const Color(0xFF00D4FF).withValues(alpha: 0.8),
                fontSize: 12,
                fontWeight: FontWeight.bold,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}