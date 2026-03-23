import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:clean_mac/core/error/failures.dart';
import 'package:clean_mac/features/smart_clean/domain/repositories/smart_clean_repository.dart';
import 'package:clean_mac/features/smart_clean/domain/usecases/delete_selected_items.dart';

class MockSmartCleanRepository extends Mock implements SmartCleanRepository {}

void main() {
  late DeleteSelectedItems usecase;
  late MockSmartCleanRepository mockRepository;

  setUp(() {
    mockRepository = MockSmartCleanRepository();
    usecase = DeleteSelectedItems(mockRepository);
  });

  const tPaths = ['/Library/Caches/app1', '/Library/Caches/app2'];

  group('DeleteParams', () {
    test('props should contain paths and moveToTrash', () {
      const params = DeleteParams(paths: tPaths);
      expect(params.props, [tPaths, true]);
    });

    test('default moveToTrash should be true', () {
      const params = DeleteParams(paths: tPaths);
      expect(params.moveToTrash, true);
    });

    test('two DeleteParams with same values should be equal', () {
      const params1 = DeleteParams(paths: tPaths, moveToTrash: true);
      const params2 = DeleteParams(paths: tPaths, moveToTrash: true);
      expect(params1, equals(params2));
    });

    test('two DeleteParams with different moveToTrash should not be equal', () {
      const params1 = DeleteParams(paths: tPaths, moveToTrash: true);
      const params2 = DeleteParams(paths: tPaths, moveToTrash: false);
      expect(params1, isNot(equals(params2)));
    });
  });

  group('DeleteSelectedItems usecase', () {
    test('should return true from repository on success', () async {
      when(() => mockRepository.deleteItems(tPaths, moveToTrash: true))
          .thenAnswer((_) async => const Right(true));

      final result = await usecase(const DeleteParams(paths: tPaths));

      expect(result, const Right(true));
      verify(() => mockRepository.deleteItems(tPaths, moveToTrash: true)).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('should pass moveToTrash false to repository', () async {
      when(() => mockRepository.deleteItems(tPaths, moveToTrash: false))
          .thenAnswer((_) async => const Right(true));

      final result = await usecase(
        const DeleteParams(paths: tPaths, moveToTrash: false),
      );

      expect(result, const Right(true));
      verify(() => mockRepository.deleteItems(tPaths, moveToTrash: false)).called(1);
    });

    test('should return failure when repository fails', () async {
      const tFailure = DeleteFailure('Delete error');
      when(() => mockRepository.deleteItems(tPaths, moveToTrash: true))
          .thenAnswer((_) async => const Left(tFailure));

      final result = await usecase(const DeleteParams(paths: tPaths));

      expect(result, const Left(tFailure));
      verify(() => mockRepository.deleteItems(tPaths, moveToTrash: true)).called(1);
    });
  });
}
