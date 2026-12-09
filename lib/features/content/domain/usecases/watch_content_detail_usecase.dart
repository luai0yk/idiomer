import 'package:idiomer/features/content/domain/entities/content_detail_entity.dart';
import 'package:idiomer/features/content/domain/repositories/content_repository.dart';

class WatchContentDetailUseCase {
  final ContentRepository _repository;

  const WatchContentDetailUseCase(this._repository);

  Stream<ContentDetailEntity?> call(int contentId) =>
      _repository.watchContentDetail(contentId);
}
