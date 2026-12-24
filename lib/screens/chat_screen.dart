
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../core/app_routes.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

/// WhatsApp Style Voice Translation Chat
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController =
      TextEditingController();

  final ScrollController _scrollController =
      ScrollController();

  final ImagePicker _imagePicker = ImagePicker();

  final AudioRecorder _audioRecorder = AudioRecorder();

  bool _isRecording = false;
  bool _isBusy = false;

  final List<Map<String, dynamic>> _messages = [
    {
      'type': 'text',
      'message': 'Assalamualaikum!',
      'isMe': false,
      'time': '10:30 AM',
    },
    {
      'type': 'text',
      'message': 'Wa Alaikum Assalam!',
      'isMe': true,
      'time': '10:31 AM',
    },
    {
      'type': 'text',
      'message': 'Are you available for work?',
      'isMe': false,
      'time': '10:32 AM',
    },
    {
      'type': 'text',
      'message': 'Yes, I am available.',
      'isMe': true,
      'time': '10:33 AM',
    },
  ];

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();

    if (parts.isEmpty) return 'U';

    return parts
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
  }

  String _currentTime() {
    return TimeOfDay.now().format(context);
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;

      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  void _addMessage(Map<String, dynamic> message) {
    if (!mounted) return;

    setState(() {
      _messages.add(message);
    });

    _scrollToBottom();
  }

  // Send text message
  void _sendMessage() {
    final text = _messageController.text.trim();

    if (text.isEmpty) return;

    _addMessage({
      'type': 'text',
      'message': text,
      'isMe': true,
      'time': _currentTime(),
    });

    _messageController.clear();
  }

  // Select image or video from gallery
  Future<void> _pickAttachment() async {
    try {
      final XFile? file = await _imagePicker.pickMedia();

      if (file == null || !mounted) return;

      final extension = file.path.split('.').last.toLowerCase();

      final isVideo = [
        'mp4',
        'mov',
        'avi',
        'mkv',
        'webm',
      ].contains(extension);

      _addMessage({
        'type': isVideo ? 'video' : 'image',
        'message': file.name,
        'path': file.path,
        'isMe': true,
        'time': _currentTime(),
      });
    } catch (e) {
      if (!mounted) return;

      showToast(context, 'Could not select attachment: $e');
    }
  }

  // Start voice recording
  Future<void> _startRecording() async {
    try {
      final hasPermission = await _audioRecorder.hasPermission();

      if (!hasPermission) {
        if (mounted) {
          showToast(context, 'Microphone permission is required.');
        }
        return;
      }

      final directory = await getTemporaryDirectory();

      final filePath =
          '${directory.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';

      await _audioRecorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 128000,
          sampleRate: 44100,
        ),
        path: filePath,
      );

      if (!mounted) {
        await _audioRecorder.stop();
        return;
      }

      setState(() {
        _isRecording = true;
      });
    } catch (e) {
      if (!mounted) return;

      showToast(context, 'Could not start recording: $e');
    }
  }

  // Stop voice recording and add it to chat
  Future<void> _stopRecording() async {
    try {
      final String? path = await _audioRecorder.stop();

      if (!mounted) return;

      setState(() {
        _isRecording = false;
      });

      if (path == null || !File(path).existsSync()) {
        showToast(context, 'Voice recording was not saved.');
        return;
      }

      _addMessage({
        'type': 'voice',
        'message': 'Voice message',
        'path': path,
        'isMe': true,
        'time': _currentTime(),
      });

      showToast(context, 'Voice recording added to chat.');
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isRecording = false;
      });

      showToast(context, 'Could not save recording: $e');
    }
  }

  Future<void> _toggleRecording() async {
    if (_isBusy) return;

    setState(() {
      _isBusy = true;
    });

    try {
      if (_isRecording) {
        await _stopRecording();
      } else {
        await _startRecording();
      }
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _audioRecorder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);

    final registeredName =
        s.nameController.text.trim().isNotEmpty
            ? s.nameController.text.trim()
            : 'User';

    final homeRoute = s.isHousehold
        ? Routes.householdHome
        : Routes.workerHome;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F5),
      body: SafeArea(
        child: Column(
          children: [
            _header(registeredName, homeRoute),

            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  return _messageBubble(_messages[index]);
                },
              ),
            ),

            _messageInput(),
          ],
        ),
      ),
    );
  }

  // Chat header
  Widget _header(String registeredName, String homeRoute) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 10,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () {
              Nav.back(context, homeRoute);
            },
            icon: const Icon(Icons.arrow_back),
          ),

          CircleAvatar(
            radius: 23,
            backgroundColor: const Color(0xFFE0F2E9),
            child: Text(
              _initials(registeredName),
              style: const TextStyle(
                color: Color(0xFF16834A),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  registeredName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF17231B),
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'Online',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF16834A),
                  ),
                ),
              ],
            ),
          ),

          IconButton(
            onPressed: () {
              showToast(context, 'Voice call coming soon.');
            },
            icon: const Icon(
              Icons.call_outlined,
              color: Color(0xFF16834A),
            ),
          ),

          IconButton(
            onPressed: () {
              showToast(context, 'More options coming soon.');
            },
            icon: const Icon(Icons.more_vert),
          ),
        ],
      ),
    );
  }

  // Message bubble
  Widget _messageBubble(Map<String, dynamic> item) {
    final String type = item['type'] as String? ?? 'text';
    final String message = item['message'] as String? ?? '';
    final bool isMe = item['isMe'] as bool? ?? false;
    final String time = item['time'] as String? ?? '';

    Widget content;

    if (type == 'image') {
      final String path = item['path'] as String;

      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.file(
              File(path),
              width: 210,
              height: 160,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) {
                return const Icon(Icons.broken_image, size: 50);
              },
            ),
          ),
          const SizedBox(height: 5),
          Text(message),
        ],
      );
    } else if (type == 'video') {
      content = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.play_circle_fill, size: 35),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              message,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );
    } else if (type == 'voice') {
      content = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.play_circle_fill, size: 34),
          const SizedBox(width: 9),
          const Icon(Icons.graphic_eq, size: 25),
          const SizedBox(width: 8),
          const Text('Voice message'),
        ],
      );
    } else {
      content = Text(
        message,
        style: TextStyle(
          color: isMe ? Colors.white : const Color(0xFF17231B),
          fontSize: 14,
          height: 1.4,
        ),
      );
    }

    return Align(
      alignment:
          isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: isMe
              ? const Color(0xFF16834A)
              : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isMe ? 16 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 16),
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x08000000),
              blurRadius: 5,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            DefaultTextStyle(
              style: TextStyle(
                color: isMe ? Colors.white : const Color(0xFF17231B),
                fontSize: 14,
              ),
              child: IconTheme(
                data: IconThemeData(
                  color: isMe ? Colors.white : const Color(0xFF16834A),
                ),
                child: content,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              time,
              style: TextStyle(
                color: isMe
                    ? Colors.white70
                    : Colors.grey.shade500,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Message input area
  Widget _messageInput() {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 12),
      color: Colors.white,
      child: Row(
        children: [
          IconButton(
            onPressed: _isBusy ? null : _pickAttachment,
            tooltip: 'Attach image or video',
            icon: const Icon(
              Icons.attach_file,
              color: Color(0xFF16834A),
            ),
          ),

          Expanded(
            child: TextField(
              controller: _messageController,
              textCapitalization: TextCapitalization.sentences,
              minLines: 1,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Type a message...',
                filled: true,
                fillColor: const Color(0xFFF3F5F3),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide.none,
                ),
              ),
              onSubmitted: (_) => _sendMessage(),
            ),
          ),

          const SizedBox(width: 6),

          CircleAvatar(
            backgroundColor: _isRecording
                ? Colors.red
                : const Color(0xFF16834A),
            child: IconButton(
              onPressed: _toggleRecording,
              tooltip: _isRecording
                  ? 'Stop recording'
                  : 'Record voice message',
              icon: Icon(
                _isRecording ? Icons.stop : Icons.mic,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),

          const SizedBox(width: 6),

          CircleAvatar(
            backgroundColor: const Color(0xFF16834A),
            child: IconButton(
              onPressed: _sendMessage,
              tooltip: 'Send message',
              icon: const Icon(
                Icons.send,
                color: Colors.white,
                size: 19,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
