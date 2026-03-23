import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:clean_mac/core/error/failures.dart';
import 'package:clean_mac/core/usecase/usecase.dart';
import 'package:clean_mac/features/smart_clean/domain/repositories/smart_clean_repository.dart';

class DeleteSelectedItems extends UseCase<bool, DeleteParams> {
  final SmartCleanRepository repository;

  DeleteSelectedItems(this.repository);

  @override
  Future<Either<Failure, bool>> call(DeleteParams params) {
    return repository.deleteItems(params.paths, moveToTrash: params.moveToTrash);
  }
}

class DeleteParams extends Equatable {
  final List<String> paths;
  final bool moveToTrash;

  const DeleteParams({required this.paths, this.moveToTrash = true});

  @override
  List<Object> get props => [paths, moveToTrash];
}
