import 'package:idiomer/features/content/domain/entities/content_detail_entity.dart';
import 'package:idiomer/features/content/domain/repositories/content_repository.dart';

class WatchDailyContentUseCase {
  final ContentRepository _repository;

  const WatchDailyContentUseCase(this._repository);

  Stream<ContentDetailEntity?> call({DateTime? date}) =>
      _repository.watchDailyContent(date: date);
}
