import 'package:either_dart/either.dart';
import 'package:todo_app/0_data/data_sources/interfaces/todo_local_data_source.dart';
import 'package:todo_app/0_data/exceptions/exceptions.dart';
import 'package:todo_app/0_data/models/todo_collection_model.dart';
import 'package:todo_app/0_data/models/todo_entry_model.dart';
import 'package:todo_app/1_domain/entities/todo_collection.dart';
import 'package:todo_app/1_domain/entities/todo_color.dart';
import 'package:todo_app/1_domain/entities/todo_entry.dart';
import 'package:todo_app/1_domain/entities/unique_id.dart';
import 'package:todo_app/1_domain/failures/failures.dart';
import 'package:todo_app/1_domain/repositories/todo_repository.dart';

class TodoRepositoryLocal extends ToDoRepository {
  final TodoLocalDataSourceInterface localDataSource;

  TodoRepositoryLocal({required this.localDataSource});

  @override
  Future<Either<Failure, bool>> createToDoCollection(
    ToDoCollection collection,
  ) async {
    try {
      final result = await localDataSource.createToDoCollection(
        collection: toDoCollectionToModel(collection),
      );
      return Right(result);
    } on CacheException catch (e) {
      return Left(CacheFailure(stackTrace: e.toString()));
    } on Exception catch (e) {
      return Left(ServerFailure(stackTrace: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> createToDoEntry({
    required CollectionId collectionId,
    required ToDoEntry entry,
  }) async {
    try {
      final result = await localDataSource.createToDoEntry(
        collectionId: collectionId.value,
        entryModel: toDoEntryToModel(entry),
      );
      return Right(result);
    } on CacheException catch (e) {
      return Left(CacheFailure(stackTrace: e.toString()));
    } on Exception catch (e) {
      return Left(ServerFailure(stackTrace: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<ToDoCollection>>> readToDoCollection() async {
    try {
      final collectionIds = await localDataSource.getToDoCollectionsIds();
      final List<ToDoCollection> collections = [];
      for (var collectionId in collectionIds) {
        final collection = toDoCollectionModelToEntity(
          await localDataSource.getToDoCollection(collectionId: collectionId),
        );
        collections.add(collection);
      }
      return Right(collections);
    } on CacheException catch (e) {
      return Left(CacheFailure(stackTrace: e.toString()));
    } on Exception catch (e) {
      return Left(ServerFailure(stackTrace: e.toString()));
    }
  }

  @override
  Future<Either<Failure, ToDoEntry>> readToDoEntry(
    CollectionId collectionId,
    EntryId entryid,
  ) async {
    try {
      final todoEntry = toDoEntryModelToEntity(
        await localDataSource.getToDoEntry(
          collectionId: collectionId.value,
          entryId: entryid.value,
        ),
      );

      return Right(todoEntry);
    } on CacheException catch (e) {
      return Left(CacheFailure(stackTrace: e.toString()));
    } on Exception catch (e) {
      return Left(ServerFailure(stackTrace: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<EntryId>>> readToDoEntryIds(
    CollectionId collectionId,
  ) async {
    try {
      final listEntryIdModel = await localDataSource.getToDoEntryIds(
        collectionId: collectionId.value,
      );

      final List<EntryId> entryIds = listEntryIdModel
          .map((value) => EntryId.fromUniqueString(value))
          .toList();

      return Right(entryIds);
    } on CacheException catch (e) {
      return Left(CacheFailure(stackTrace: e.toString()));
    } on Exception catch (e) {
      return Left(ServerFailure(stackTrace: e.toString()));
    }
  }

  @override
  Future<Either<Failure, ToDoEntry>> updateToDoEntry({
    required CollectionId collectionId,
    required EntryId entryId,
  }) async {
    try {
      final entryModelUpdate = await localDataSource.updateToDoEntry(
        collectionId: collectionId.value,
        entryId: entryId.value,
      );
      return Right(toDoEntryModelToEntity(entryModelUpdate));
    } on CacheException catch (e) {
      return Left(CacheFailure(stackTrace: e.toString()));
    } on Exception catch (e) {
      return Left(ServerFailure(stackTrace: e.toString()));
    }
  }

  ToDoEntry toDoEntryModelToEntity(TodoEntryModel model) {
    return ToDoEntry(
      description: model.description,
      isDone: model.isDone,
      id: EntryId.fromUniqueString(model.id),
    );
  }

  ToDoCollection toDoCollectionModelToEntity(ToDoCollectionModel model) {
    return ToDoCollection(
      id: CollectionId.fromUniqueString(model.id),
      title: model.title,
      color: ToDoColor(colorIndex: model.colorIndex),
    );
  }

  TodoEntryModel toDoEntryToModel(ToDoEntry entry) {
    return TodoEntryModel(
      id: entry.id.value,
      description: entry.description,
      isDone: entry.isDone,
    );
  }

  ToDoCollectionModel toDoCollectionToModel(ToDoCollection collection) {
    return ToDoCollectionModel(
      id: collection.id.value,
      title: collection.title,
      colorIndex: collection.color.colorIndex,
    );
  }
}
