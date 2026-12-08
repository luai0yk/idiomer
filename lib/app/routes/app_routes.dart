import 'package:idiomer/features/idioms/domain/entities/idiom_region.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_type.dart';

class AppRoutes {
  AppRoutes._();

  static const String dbSetup = '/setup';
  static const String home = '/home';
  static const String idioms = '/idioms';
  static const String favorites = '/favorites';
  static const String flashcards = '/flashcards';
  static const String flashcardStudy = '/flashcards/study';
  static const String quizOverview = '/quiz';
  static const String quizSession = '/quiz/session';
  static const String quizReview = '/quiz/review';
  static const String settings = '/settings';
  static const String reminder = '/reminder';
  static const String idiomDetail = '/idiom';

  static String idiomDetailPath(int id) => '$idiomDetail/$id';

  static String idiomsCategoryPath(int categoryId) =>
      idiomsFilterPath(categoryId: categoryId);

  static String idiomsFilterPath({
    int? categoryId,
    IdiomType? type,
    IdiomRegion? region,
  }) {
    final params = <String, String>{
      if (categoryId != null) 'categoryId': '$categoryId',
      if (type != null) 'type': type.dbValue,
      if (region != null) 'region': region.dbValue,
    };
    if (params.isEmpty) return idioms;
    return Uri(path: idioms, queryParameters: params).toString();
  }

  static String flashcardStudyPath(int id) => '$flashcardStudy/$id';
  static String groupQuizSessionPath(int groupId, {String? groupName}) => Uri(
    path: quizSession,
    queryParameters: {
      'groupId': '$groupId',
      if (groupName != null && groupName.isNotEmpty) 'groupName': groupName,
    },
  ).toString();
  static String quizReviewPath(int id, {String? title}) {
    final basePath = '$quizReview/$id';
    if (title == null || title.isEmpty) return basePath;
    return Uri(path: basePath, queryParameters: {'title': title}).toString();
  }
}
