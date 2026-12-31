import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/app_constant.dart';

/// Fetches and renders a chat attachment via the authenticated endpoint
/// `GET /enquiries/{enquiryId}/messages/{messageId}/attachment`.
/// Direct `/uploads/chat_attachments/...` URLs are blocked by the backend.
class SecureChatAttachment extends StatefulWidget {
  const SecureChatAttachment({
    super.key,
    required this.enquiryId,
    required this.messageId,
    this.attachmentUrl,
    this.attachmentType,
    this.localPath,
    required this.isMe,
  });

  final String enquiryId;
  final String messageId;
  final String? attachmentUrl;
  final String? attachmentType;
  final String? localPath;
  final bool isMe;

  @override
  State<SecureChatAttachment> createState() => _SecureChatAttachmentState();
}

class _SecureChatAttachmentState extends State<SecureChatAttachment> {
  Uint8List? _bytes;
  bool _loading = false;
  bool _failed = false;

  bool get _isImage {
    final type = (widget.attachmentType ?? '').toLowerCase();
    if (type == 'image') return true;
    final path = (widget.localPath ?? widget.attachmentUrl ?? '').toLowerCase();
    return path.endsWith('.jpg') ||
        path.endsWith('.jpeg') ||
        path.endsWith('.png') ||
        path.endsWith('.webp') ||
        path.endsWith('.gif');
  }

  String get _fileName {
    final raw = (widget.localPath ?? widget.attachmentUrl ?? 'attachment').trim();
    if (raw.isEmpty) return 'document';
    return raw.split('/').last.split('\\').last;
  }

  @override
  void initState() {
    super.initState();
    _loadIfNeeded();
  }

  Future<void> _loadIfNeeded() async {
    final local = widget.localPath ?? '';
    if (local.isNotEmpty && File(local).existsSync()) {
      return;
    }
    if (widget.enquiryId.isEmpty ||
        widget.messageId.isEmpty ||
        int.tryParse(widget.messageId) == null ||
        int.parse(widget.messageId) > 1000000000000) {
      return;
    }

    if (!_isImage) {
      // Documents are downloaded on demand when tapped.
      return;
    }

    await _fetchBytes();
  }

  Future<Uint8List?> _fetchBytes() async {
    if (_bytes != null) return _bytes;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      final url =
          '${AppConstant.baseUrl}enquiries/${widget.enquiryId}/messages/${widget.messageId}/attachment';
      final response = await http.get(
        Uri.parse(url),
        headers: {
          if (token.isNotEmpty) 'Authorization': 'Bearer $token',
        },
      );
      if (response.statusCode == 200) {
        if (mounted) {
          setState(() {
            _bytes = response.bodyBytes;
            _loading = false;
          });
        }
        return response.bodyBytes;
      }
    } catch (_) {}
    if (mounted) {
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
    return null;
  }

  Future<void> _openOrShareDocument() async {
    final local = widget.localPath ?? '';
    if (local.isNotEmpty && File(local).existsSync()) {
      await SharePlus.instance.share(
        ShareParams(files: [XFile(local)], text: _fileName),
      );
      return;
    }
    final data = await _fetchBytes();
    if (data == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not download document')),
        );
      }
      return;
    }
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$_fileName');
    await file.writeAsBytes(data, flush: true);
    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path)], text: _fileName),
    );
  }

  @override
  Widget build(BuildContext context) {
    final local = widget.localPath ?? '';
    final hasLocalFile = local.isNotEmpty && File(local).existsSync();

    if (_isImage) {
      if (hasLocalFile) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.file(
            File(local),
            width: 190,
            height: 190,
            fit: BoxFit.cover,
          ),
        );
      }
      if (_loading) {
        return Container(
          width: 190,
          height: 190,
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColor.primaryColor,
            ),
          ),
        );
      }
      if (_bytes != null) {
        return GestureDetector(
          onTap: () {
            showDialog(
              context: context,
              builder: (_) => Dialog(
                backgroundColor: Colors.black,
                child: InteractiveViewer(
                  child: Image.memory(_bytes!, fit: BoxFit.contain),
                ),
              ),
            );
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.memory(
              _bytes!,
              width: 190,
              height: 190,
              fit: BoxFit.cover,
            ),
          ),
        );
      }
      return Container(
        width: 190,
        height: 140,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: _failed
              ? IconButton(
                  icon: const Icon(Icons.image_not_supported),
                  onPressed: _fetchBytes,
                )
              : InkWell(
              onTap: _fetchBytes,
              child: const Icon(Icons.refresh, color: Colors.grey)),
        ),
      );
    }

    // Document attachment card (PDF / DOC / DOCX / etc.)
    return InkWell(
      onTap: _openOrShareDocument,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: widget.isMe
              ? Colors.white.withValues(alpha: 0.16)
              : const Color(0xffF3F4F6),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.insert_drive_file_outlined,
              size: 20,
              color: widget.isMe ? AppColor.textColor : AppColor.primaryColor,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                _fileName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: widget.isMe ? AppColor.textColor : AppColor.textColor,
                ),
              ),
            ),
            const SizedBox(width: 8),
            _loading
                ? SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: widget.isMe ? AppColor.textColor : AppColor.primaryColor,
                    ),
                  )
                : Icon(
                    Icons.download_outlined,
                    size: 18,
                    color: widget.isMe ? AppColor.textColor : AppColor.primaryColor,
                  ),
          ],
        ),
      ),
    );
  }
}
