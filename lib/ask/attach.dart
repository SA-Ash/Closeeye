import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../theme/fonts.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import 'conversation.dart';

enum Source { camera, photos, files }

abstract final class Attach {
  static const Set<String> _images = <String>{
    'jpg',
    'jpeg',
    'png',
    'heic',
    'heif',
    'webp',
    'gif',
  };
  static const Set<String> _docs = <String>{
    'pdf',
    'doc',
    'docx',
    'txt',
    'rtf',
    'md',
    'csv',
  };

  static String _size(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).round()} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  static Attachment describe(String name, int bytes) {
    final String ext = name.contains('.')
        ? name.split('.').last.toLowerCase()
        : '';
    if (_images.contains(ext)) {
      return Attachment(
        name: name,
        kind: Kind.image,
        meta: '${_size(bytes)} · ready',
      );
    }
    if (_docs.contains(ext)) {
      return Attachment(
        name: name,
        kind: Kind.doc,
        meta: '${_size(bytes)} · ready',
      );
    }
    final bool clip = <String>{
      'mp4',
      'mov',
      'avi',
      'mkv',
      'webm',
      'm4a',
      'mp3',
      'wav',
      'aac',
      'ogg',
    }.contains(ext);
    return Attachment(
      name: name,
      kind: Kind.bad,
      meta: clip
          ? '${ext.startsWith('m4') || _audio.contains(ext) ? 'Audio' : 'Video'}'
                " isn't supported yet"
          : ".$ext files aren't supported yet",
      why: clip
          ? "Close Eye can't read video or audio"
          : "Close Eye can't read this file",
    );
  }

  static const Set<String> _audio = <String>{'m4a', 'mp3', 'wav', 'aac', 'ogg'};

  static Future<Attachment?> pick(Source src) async {
    if (src == Source.files) {
      final PlatformFile? f = await FilePicker.pickFile();
      if (f == null) return null;
      int bytes = 0;
      final String? path = f.path;
      if (path != null) {
        try {
          bytes = await File(path).length();
        } catch (_) {
          bytes = 0;
        }
      }
      return describe(f.name, bytes);
    }

    final ImagePicker picker = ImagePicker();
    final XFile? x = await picker.pickImage(
      source: src == Source.camera ? ImageSource.camera : ImageSource.gallery,
    );
    if (x == null) return null;
    int bytes = 0;
    try {
      bytes = await File(x.path).length();
    } catch (_) {
      bytes = 0;
    }
    return describe(x.name, bytes);
  }
}

Future<Source?> openAttachMenu(BuildContext context, Offset near) {
  return showMenu<Source>(
    context: context,
    color: Palette.field,
    elevation: 6,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Sizes.actRadius),
      side: const BorderSide(color: Palette.line),
    ),
    position: RelativeRect.fromLTRB(
      near.dx,
      near.dy - 210,
      near.dx + 200,
      near.dy,
    ),
    items: const <PopupMenuEntry<Source>>[
      PopupMenuItem<Source>(
        value: Source.camera,
        height: 46,
        child: _Item(icon: Icons.photo_camera_outlined, label: 'Camera'),
      ),
      PopupMenuItem<Source>(
        value: Source.photos,
        height: 46,
        child: _Item(icon: Icons.image_outlined, label: 'Photos'),
      ),
      PopupMenuItem<Source>(
        value: Source.files,
        height: 46,
        child: _Item(icon: Icons.attach_file_rounded, label: 'Files'),
      ),
    ],
  );
}

class _Item extends StatelessWidget {
  const _Item({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(icon, size: 19, color: Palette.inkMuted),
        const SizedBox(width: 12),
        Text(label, style: Fonts.option),
      ],
    );
  }
}
