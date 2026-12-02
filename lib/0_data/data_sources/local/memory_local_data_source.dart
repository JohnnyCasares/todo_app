import 'package:todo_app/0_data/data_sources/interfaces/todo_local_data_source.dart';
import 'package:todo_app/0_data/exceptions/exceptions.dart';
import 'package:todo_app/0_data/models/todo_collection_model.dart';
import 'package:todo_app/0_data/models/todo_entry_model.dart';

class MemoryLocalDataSource implements TodoLocalDataSourceInterface {
  final List<ToDoCollectionModel> todoCollections = [];
  final Map<String, List<TodoEntryModel>> todoEntries = {};

  @override
  Future<bool> createToDoCollection({required ToDoCollectionModel collection}) {
    try {
      todoCollections.add(collection);
      todoEntries.putIfAbsent(collection.id, () => []);
      return Future.value(true);
    } on Exception catch (_) {
      throw CacheException();
    }
  }

  @override
  Future<bool> createToDoEntry({
    required String collectionId,
    required TodoEntryModel entryModel,
  }) {
    try {
      final doesCollectionExist = todoEntries.containsKey(collectionId);

      if (doesCollectionExist) {
        todoEntries[collectionId]!.add(entryModel);
        return Future.value(true);
      } else {
        throw CollectionNotFoundException();
      }
    } on Exception catch (_) {
      throw CacheException();
    }
  }

  @override
  Future<ToDoCollectionModel> getToDoCollection({
    required String collectionId,
  }) {
    try {
      final collectionModel = todoCollections.firstWhere(
        (element) => element.id == collectionId,
        orElse: () => throw CollectionNotFoundException(),
      );

      return Future.value(collectionModel);
    } on Exception catch (_) {
      throw CacheException();
    }
  }

  @override
  Future<List<String>> getToDoCollectionsIds() {
    try {
      return Future.value(
        todoCollections.map((collection) => collection.id).toList(),
      );
    } on Exception catch (_) {
      throw CacheException();
    }
  }

  @override
  Future<TodoEntryModel> getToDoEntry({
    required String collectionId,
    required String entryId,
  }) {
    try {
      if (todoEntries.containsKey(collectionId)) {
        return Future.value(
          todoEntries[collectionId]!.firstWhere(
            (entry) => entry.id == entryId,
            orElse: () => throw ToDoEntryNotFoundException(),
          ),
        );
      } else {
        throw CollectionNotFoundException();
      }
    } on Exception catch (_) {
      throw CacheException();
    }
  }

  @override
  Future<List<String>> getToDoEntryIds({required String collectionId}) {
    try {
      if (todoEntries.containsKey(collectionId)) {
        return Future.value(
          todoEntries[collectionId]!.map((todoEntry) => todoEntry.id).toList(),
        );
      } else {
        throw CollectionNotFoundException();
      }
    } on Exception catch (_) {
      throw CacheException();
    }
  }

  @override
  Future<TodoEntryModel> updateToDoEntry({
    required String collectionId,
    required String entryId,
  }) {
    try {
      if (todoEntries.containsKey(collectionId)) {
        final indexOfElement = todoEntries[collectionId]!.indexWhere(
          (element) => element.id == entryId,
        );
        if (indexOfElement == -1) {
          throw ToDoEntryNotFoundException();
        }
        final entry = todoEntries[collectionId]![indexOfElement];
        final updatedEntry = TodoEntryModel(
          id: entry.id,
          description: entry.description,
          isDone: !entry.isDone,
        );

        todoEntries[collectionId]![indexOfElement] = updatedEntry;

        return Future.value(updatedEntry);
      } else {
        throw CollectionNotFoundException();
      }
    } on Exception catch (_) {
      throw CacheException();
    }
  }
}
