import '../category_classifier.dart';
import 'tflite_category_classifier.dart';

/// Version mobile / desktop : classification locale avec MobileNet.
CategoryClassifier createCategoryClassifier() => TfliteCategoryClassifier();
