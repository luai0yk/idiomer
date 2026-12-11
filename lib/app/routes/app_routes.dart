import 'package:idiomer/features/content/domain/entities/content_region.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';

class AppRoutes {
  AppRoutes._();

  static const String dbSetup = '/setup';
  static const String home = '/home';
  static const String explore = '/explore';
  static const String favorites = '/favorites';
  static const String flashcards = '/flashcards';
  static const String flashcardStudy = '/flashcards/study';
  static const String quizOverview = '/quiz';
  static const String quizSession = '/quiz/session';
  static const String quizReview = '/quiz/review';
  static const String settings = '/settings';
  static const String about = '/about';
  static const String licenses = '/licenses';
  static const String reminder = '/reminder';
  static const String contentDetail = '/content';

  static String contentDetailPath(int id) => '$contentDetail/$id';

  static String exploreCategoryPath(int categoryId) =>
      exploreFilterPath(categoryId: categoryId);

  static String exploreFilterPath({
    int? categoryId,
    ContentType? type,
    ContentRegion? region,
  }) {
    final params = <String, String>{
      if (categoryId != null) 'categoryId': '$categoryId',
      if (type != null) 'type': type.dbValue,
      if (region != null) 'region': region.dbValue,
    };
    if (params.isEmpty) return explore;
    return Uri(path: explore, queryParameters: params).toString();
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
