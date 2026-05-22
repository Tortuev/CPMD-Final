import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../models/study_note.dart';
import '../../viewmodels/study_viewmodel.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/section_header.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final study = context.watch<StudyViewModel>();
    final notes = study.notes.where((note) {
      final text =
          '${note.title} ${note.content} ${note.tags.join(' ')}'.toLowerCase();
      return text.contains(_query.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Notes')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Note'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            decoration: const InputDecoration(
              hintText: 'Search notes, tags, markdown...',
              prefixIcon: Icon(Icons.search_rounded),
            ),
            onChanged: (value) => setState(() => _query = value),
          ),
          const SizedBox(height: 16),
          const SectionHeader(title: 'Cloud Notes'),
          const SizedBox(height: 8),
          if (notes.isEmpty)
            const GlassCard(child: Text('No notes match your search.'))
          else
            ...notes.map(
              (note) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: GlassCard(
                  onTap: () => _openEditor(context, note: note),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              note.title,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w900),
                            ),
                          ),
                          IconButton(
                            tooltip: note.isFavorite
                                ? 'Remove favorite'
                                : 'Favorite note',
                            onPressed: () => study.toggleFavorite(note),
                            icon: Icon(
                              note.isFavorite
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                            ),
                          ),
                        ],
                      ),
                      if (note.imagePath != null) ...[
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(note.imagePath!),
                            height: 120,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Text(
                        note.content.replaceAll('#', '').replaceAll('*', ''),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        children: note.tags
                            .map(
                              (tag) => Chip(
                                label: Text(tag),
                                visualDensity: VisualDensity.compact,
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _openEditor(BuildContext context, {StudyNote? note}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _NoteEditor(note: note),
    );
  }
}

class _NoteEditor extends StatefulWidget {
  const _NoteEditor({this.note});

  final StudyNote? note;

  @override
  State<_NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends State<_NoteEditor> {
  late final TextEditingController _titleController = TextEditingController(
    text: widget.note?.title ?? '',
  );
  late final TextEditingController _contentController = TextEditingController(
    text: widget.note?.content ?? '',
  );
  late final TextEditingController _tagsController = TextEditingController(
    text: widget.note?.tags.join(', ') ?? '',
  );
  String? _imagePath;
  bool _preview = false;

  @override
  void initState() {
    super.initState();
    _imagePath = widget.note?.imagePath;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: widget.note == null ? 'New Note' : 'Edit Note',
              action: IconButton(
                tooltip: _preview ? 'Edit markdown' : 'Preview markdown',
                onPressed: () => setState(() => _preview = !_preview),
                icon: Icon(
                  _preview ? Icons.edit_rounded : Icons.preview_rounded,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                prefixIcon: Icon(Icons.title_rounded),
              ),
            ),
            const SizedBox(height: 12),
            if (_preview)
              GlassCard(
                child: SizedBox(
                  height: 240,
                  child: Markdown(data: _contentController.text),
                ),
              )
            else
              TextField(
                controller: _contentController,
                minLines: 8,
                maxLines: 12,
                decoration: const InputDecoration(
                  labelText: 'Markdown note',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
              ),
            const SizedBox(height: 12),
            TextField(
              controller: _tagsController,
              decoration: const InputDecoration(
                labelText: 'Tags separated by commas',
                prefixIcon: Icon(Icons.tag_rounded),
              ),
            ),
            const SizedBox(height: 12),
            if (_imagePath != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  File(_imagePath!),
                  height: 130,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            Row(
              children: [
                TextButton.icon(
                  onPressed: () async {
                    final file = await ImagePicker().pickImage(
                      source: ImageSource.gallery,
                    );
                    if (file != null) setState(() => _imagePath = file.path);
                  },
                  icon: const Icon(Icons.image_rounded),
                  label: const Text('Attach image'),
                ),
                const Spacer(),
                FilledButton.icon(
                  onPressed: () async {
                    final title = _titleController.text.trim();
                    final content = _contentController.text.trim();
                    if (title.isEmpty || content.isEmpty) return;
                    final tags = _tagsController.text
                        .split(',')
                        .map((tag) => tag.trim())
                        .where((tag) => tag.isNotEmpty)
                        .toList();
                    final study = context.read<StudyViewModel>();
                    final existing = widget.note;
                    if (existing == null) {
                      await study.addNote(
                        title: title,
                        content: content,
                        tags: tags,
                        imagePath: _imagePath,
                      );
                    } else {
                      await study.updateNote(
                        existing.copyWith(
                          title: title,
                          content: content,
                          tags: tags,
                          imagePath: _imagePath,
                        ),
                      );
                    }
                    if (context.mounted) Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.save_rounded),
                  label: const Text('Save'),
                ),
              ],
            ),
            if (widget.note != null)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () async {
                    await context.read<StudyViewModel>().deleteNote(
                          widget.note!.id,
                        );
                    if (context.mounted) Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text('Delete note'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
