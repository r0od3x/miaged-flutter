import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../models/clothe.dart';
import '../../services/ai/classifier_factory.dart';
import '../../services/category_classifier.dart';
import '../../services/clothes_service.dart';
import '../../services/image_store.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/brutal/brutal_box.dart';
import '../../widgets/brutal/brutal_button.dart';

/// US#6 : Ajouter un nouveau vetement (partie IA du bareme).
///
/// Criteres d'acceptation couverts :
///  - #1 : accessible depuis le profil (bouton porte par `ProfileScreen`)
///  - #2 : formulaire avec image, titre, categorie (non editable, deduite
///         automatiquement de l'image uploadee), taille, marque et prix
///         (clavier numerique, chiffres uniquement)
///  - #3 : un bouton "Valider" sauvegarde les donnees en base
class AddClotheScreen extends StatefulWidget {
  const AddClotheScreen({
    super.key,
    this.clothesService,
    this.imageStore,
    this.classifier,
    this.pickImageFn,
  });

  static const String route = '/clothe/add';

  /// Injectables pour les tests.
  final ClothesService? clothesService;
  final ImageStore? imageStore;
  final CategoryClassifier? classifier;

  /// Selecteur d'image, injectable pour les tests.
  final Future<XFile?> Function()? pickImageFn;

  @override
  State<AddClotheScreen> createState() => _AddClotheScreenState();
}

class _AddClotheScreenState extends State<AddClotheScreen> {
  late final ClothesService _clothesService =
      widget.clothesService ?? ClothesService();

  /// Firebase Storage n'etant pas active sur le projet, les images sont
  /// encodees dans le document Firestore (voir [Base64ImageStore]).
  late final ImageStore _imageStore =
      widget.imageStore ?? const Base64ImageStore();
  late final CategoryClassifier _classifier =
      widget.classifier ?? createCategoryClassifier();
  late final Future<XFile?> Function() _pickImageFn =
      widget.pickImageFn ?? _defaultPickImage;

  static Future<XFile?> _defaultPickImage() {
    return ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
    );
  }

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _title = TextEditingController();
  final TextEditingController _brand = TextEditingController();
  final TextEditingController _price = TextEditingController();

  Uint8List? _imageBytes;
  String _imageName = '';
  String? _size;

  /// Critere #2 : la categorie n'est pas saisie par l'utilisateur, elle est
  /// deduite de l'image par le classifieur.
  String? _category;
  bool _classifying = false;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _brand.dispose();
    _price.dispose();
    super.dispose();
  }

  /// Selection de l'image puis detection automatique de la categorie.
  Future<void> _pickImage() async {
    try {
      final XFile? file = await _pickImageFn();

      if (file == null) {
        return;
      }

      final Uint8List bytes = await file.readAsBytes();

      if (!mounted) {
        return;
      }

      setState(() {
        _imageBytes = bytes;
        _imageName = file.name;
        _category = null;
        _classifying = true;
      });

      final String? detected = await _classifier.classify(bytes);

      if (mounted) {
        setState(() {
          _category = detected;
          _classifying = false;
        });
      }
    } catch (e) {
      debugPrint('[VETEMENT] Erreur de selection d image : $e');
      if (mounted) {
        setState(() => _classifying = false);
        _snack('Impossible de charger cette image', AppTheme.danger);
      }
    }
  }

  /// Critere #3 : upload de l'image puis enregistrement en base.
  Future<void> _save() async {
    final Uint8List? bytes = _imageBytes;

    if (bytes == null) {
      _snack('Choisissez une image', AppTheme.danger);
      return;
    }

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _saving = true);

    try {
      final String imageUrl = await _imageStore.save(
        bytes: bytes,
        fileName: _imageName.isEmpty ? 'clothe.jpg' : _imageName,
      );

      await _clothesService.add(
        Clothe(
          id: '',
          title: _title.text.trim(),
          category: _category ?? '',
          size: _size ?? '',
          brand: _brand.text.trim(),
          price: double.tryParse(_price.text.trim()) ?? 0,
          imageUrl: imageUrl,
        ),
      );

      if (!mounted) {
        return;
      }

      Navigator.of(context).pop();
      _snack('Vetement ajoute', AppTheme.ink);
    } catch (e) {
      debugPrint('[VETEMENT] Erreur de sauvegarde : $e');
      if (mounted) {
        setState(() => _saving = false);
        _snack('Impossible d enregistrer le vetement', AppTheme.danger);
      }
    }
  }

  void _snack(String message, Color background) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), backgroundColor: background),
      );
  }

  String? _required(String? value, String message) {
    return (value == null || value.trim().isEmpty) ? message : null;
  }

  /// Valeur affichee dans le champ "Categorie", non editable.
  String get _categoryText {
    if (_imageBytes == null) {
      return 'Ajoutez une image';
    }
    if (_classifying) {
      return 'Analyse en cours...';
    }
    return _category ?? 'Categorie non detectee';
  }

  @override
  Widget build(BuildContext context) {
    final bool busy = _saving;
    final bool detected = _category != null && !_classifying;

    return Scaffold(
      appBar: AppBar(title: const Text('Nouveau vetement')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(0, 20, 0, 28),
            children: <Widget>[
              // Critere #2 : l'image.
              Center(
                child: _ImagePickerBox(
                  bytes: _imageBytes,
                  onTap: busy ? null : _pickImage,
                ),
              ),
              const SizedBox(height: 24),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: BrutalBox(
                  padding: const EdgeInsets.fromLTRB(0, 18, 0, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      // Critere #2 : le titre.
                      AppTextField(
                        label: 'Titre',
                        controller: _title,
                        enabled: !busy,
                        validator: (String? v) => _required(v, 'Titre requis'),
                      ),

                      // Critere #2 : la categorie, non editable, deduite de
                      // l'image par le modele embarque.
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 9,
                        ),
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: 'Categorie (detectee automatiquement)',
                            fillColor: detected
                                ? AppTheme.yellow
                                : const Color(0xFFEDE7E1),
                            suffixIcon: _classifying
                                ? const Padding(
                                    padding: EdgeInsets.all(14),
                                    child: SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: AppTheme.ink,
                                      ),
                                    ),
                                  )
                                : const Icon(
                                    Icons.auto_awesome,
                                    size: 20,
                                    color: AppTheme.ink,
                                  ),
                          ),
                          child: Text(
                            _categoryText,
                            style: detected
                                ? AppTheme.h2
                                : AppTheme.bodyStrong
                                    .copyWith(color: AppTheme.muted),
                          ),
                        ),
                      ),

                      // Critere #2 : la taille.
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 9,
                        ),
                        child: DropdownButtonFormField<String>(
                          initialValue: _size,
                          isExpanded: true,
                          decoration:
                              const InputDecoration(labelText: 'Taille'),
                          style: AppTheme.bodyStrong,
                          dropdownColor: AppTheme.surface,
                          icon: const Icon(Icons.expand_more,
                              color: AppTheme.ink),
                          items: AppConstants.sizes
                              .map(
                                (String s) => DropdownMenuItem<String>(
                                  value: s,
                                  child: Text(s),
                                ),
                              )
                              .toList(),
                          onChanged: busy
                              ? null
                              : (String? v) => setState(() => _size = v),
                          validator: (String? v) =>
                              _required(v, 'Taille requise'),
                        ),
                      ),

                      // Critere #2 : la marque.
                      AppTextField(
                        label: 'Marque',
                        controller: _brand,
                        enabled: !busy,
                        validator: (String? v) =>
                            _required(v, 'Marque requise'),
                      ),

                      // Critere #2 : le prix, clavier numerique, chiffres
                      // uniquement.
                      AppTextField(
                        label: 'Prix',
                        controller: _price,
                        digitsOnly: true,
                        enabled: !busy,
                        validator: (String? v) => _required(v, 'Prix requis'),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 26),

              // Critere #3 : bouton "Valider".
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: BrutalButton(
                  label: 'Valider',
                  color: AppTheme.pink,
                  busy: busy,
                  onPressed: _save,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Zone cliquable de selection d'image.
class _ImagePickerBox extends StatelessWidget {
  const _ImagePickerBox({required this.bytes, required this.onTap});

  final Uint8List? bytes;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Uint8List? data = bytes;

    return BrutalBox(
      onTap: onTap,
      offset: 5,
      padding: EdgeInsets.all(data == null ? 0 : 8),
      color: data == null ? AppTheme.surface : AppTheme.canvas,
      child: SizedBox(
        width: 210,
        height: 210,
        child: data == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: AppTheme.yellow,
                      border: AppTheme.border,
                      borderRadius: BorderRadius.circular(AppTheme.pill),
                    ),
                    child: const Icon(
                      Icons.add_a_photo_outlined,
                      size: 26,
                      color: AppTheme.ink,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text('Ajouter une image', style: AppTheme.label),
                ],
              )
            : ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                child: Image.memory(data, fit: BoxFit.cover),
              ),
      ),
    );
  }
}
