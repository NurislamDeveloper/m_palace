import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../../../core/localization/localization_service.dart';
import '../../domain/entities/word_card.dart';
import '../bloc/word_card_bloc.dart';

class AddWordCardDialog extends StatefulWidget {
  final String userId;
  final WordCard? wordCard;

  const AddWordCardDialog({
    super.key,
    required this.userId,
    this.wordCard,
  });

  @override
  State<AddWordCardDialog> createState() => _AddWordCardDialogState();
}

class _AddWordCardDialogState extends State<AddWordCardDialog> {
  final _formKey = GlobalKey<FormState>();
  final _wordController = TextEditingController();
  final _definitionController = TextEditingController();
  final _palaceLocationController = TextEditingController();
  final _exampleSentencesController = TextEditingController();
  
  String? _imagePath;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    if (widget.wordCard != null) {
      _wordController.text = widget.wordCard!.word;
      _definitionController.text = widget.wordCard!.definition;
      _palaceLocationController.text = widget.wordCard!.palaceLocation ?? '';
      _exampleSentencesController.text = widget.wordCard!.exampleSentences ?? '';
      _imagePath = widget.wordCard!.imagePath;
    }
  }

  @override
  void dispose() {
    _wordController.dispose();
    _definitionController.dispose();
    _palaceLocationController.dispose();
    _exampleSentencesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: const BoxConstraints(maxHeight: 600),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                widget.wordCard == null 
                    ? LocalizationService().translate('add_word_card')
                    : LocalizationService().translate('edit_word_card'),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Image section
                      if (_imagePath != null)
                        Container(
                          height: 120,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              File(_imagePath!),
                              fit: BoxFit.cover,
                            ),
                          ),
                        )
                      else
                        Container(
                          height: 120,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey),
                          ),
                          child: InkWell(
                            onTap: _pickImage,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_photo_alternate,
                                  size: 40,
                                  color: Colors.grey[600],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  LocalizationService().translate('add_image'),
                                  style: TextStyle(color: Colors.grey[600]),
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),
                      
                      // Word field
                      TextFormField(
                        controller: _wordController,
                        decoration: InputDecoration(
                          labelText: LocalizationService().translate('word'),
                          border: const OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return LocalizationService().translate('word_required');
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // Definition field
                      TextFormField(
                        controller: _definitionController,
                        decoration: InputDecoration(
                          labelText: LocalizationService().translate('definition'),
                          border: const OutlineInputBorder(),
                        ),
                        maxLines: 3,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return LocalizationService().translate('definition_required');
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // Palace location field
                      TextFormField(
                        controller: _palaceLocationController,
                        decoration: InputDecoration(
                          labelText: LocalizationService().translate('palace_location'),
                          border: const OutlineInputBorder(),
                          hintText: LocalizationService().translate('palace_location_hint'),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Example sentences field
                      TextFormField(
                        controller: _exampleSentencesController,
                        decoration: InputDecoration(
                          labelText: LocalizationService().translate('example_sentences'),
                          border: const OutlineInputBorder(),
                          hintText: LocalizationService().translate('example_sentences_hint'),
                        ),
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(LocalizationService().translate('cancel')),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _saveWordCard,
                    child: Text(
                      widget.wordCard == null 
                          ? LocalizationService().translate('add')
                          : LocalizationService().translate('save'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 600,
        imageQuality: 80,
      );
      
      if (image != null) {
        setState(() {
          _imagePath = image.path;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error picking image: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _saveWordCard() {
    if (_formKey.currentState!.validate()) {
      final wordCard = WordCard(
        id: widget.wordCard?.id,
        userId: int.parse(widget.userId),
        word: _wordController.text.trim(),
        definition: _definitionController.text.trim(),
        imagePath: _imagePath,
        palaceLocation: _palaceLocationController.text.trim().isEmpty 
            ? null 
            : _palaceLocationController.text.trim(),
        exampleSentences: _exampleSentencesController.text.trim().isEmpty 
            ? null 
            : _exampleSentencesController.text.trim(),
        createdAt: widget.wordCard?.createdAt ?? DateTime.now(),
        lastReviewed: widget.wordCard?.lastReviewed,
        learningDate: widget.wordCard?.learningDate ?? DateTime.now(),
        isLearned: widget.wordCard?.isLearned ?? false,
        reviewCount: widget.wordCard?.reviewCount ?? 0,
      );

      if (widget.wordCard == null) {
        context.read<WordCardBloc>().add(WordCardCreateRequested(wordCard));
      } else {
        context.read<WordCardBloc>().add(WordCardUpdateRequested(wordCard));
      }
      
      Navigator.of(context).pop();
    }
  }
}
