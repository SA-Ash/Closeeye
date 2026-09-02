import 'package:flutter/material.dart';

import '../../theme/sizes.dart';
import '../attach.dart';
import '../conversation.dart';
import 'attach_chip.dart';
import 'composer.dart';

class AskDock extends StatefulWidget {
  const AskDock({
    super.key,
    required this.hint,
    required this.busy,
    required this.onSubmit,
  });

  final String hint;
  final bool busy;
  final void Function(String text, Attachment? file) onSubmit;

  @override
  State<AskDock> createState() => _AskDockState();
}

class _AskDockState extends State<AskDock> {
  final TextEditingController _ctrl = TextEditingController();
  Attachment? _file;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  bool get _blocked => _file != null && !_file!.ok;

  Future<void> _attach() async {
    FocusScope.of(context).unfocus();
    final RenderBox box = context.findRenderObject()! as RenderBox;
    final Offset at = box.localToGlobal(Offset.zero);
    final Source? src = await openAttachMenu(context, at);
    if (src == null) return;
    final Attachment? f = await Attach.pick(src);
    if (f == null || !mounted) return;
    setState(() => _file = f);
  }

  void _send() {
    final String text = _ctrl.text.trim();
    if (text.isEmpty || _blocked || widget.busy) return;
    final Attachment? keep = _file != null && _file!.ok ? _file : null;
    _ctrl.clear();
    FocusScope.of(context).unfocus();
    setState(() => _file = null);
    widget.onSubmit(text, keep);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (_file != null) ...<Widget>[
          AttachChip(
            file: _file!,
            onDrop: () => setState(() => _file = null),
            onSwap: () {
              setState(() => _file = null);
              _attach();
            },
          ),
          const SizedBox(height: Sizes.stackGap - 2),
        ],
        Composer(
          ctrl: _ctrl,
          hint: _blocked ? 'Remove the clip to continue' : widget.hint,
          blocked: _blocked,
          busy: widget.busy,
          onSend: _send,
          onAttach: _attach,
          onClip: (String path, Duration len) {
            setState(() {
              _file = Attachment(
                name: 'Voice note',
                kind: Kind.clip,
                meta: '${len.inSeconds}s · ready to send',
                path: path,
              );
            });
          },
        ),
      ],
    );
  }
}
