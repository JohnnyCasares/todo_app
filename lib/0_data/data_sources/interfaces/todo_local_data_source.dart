import 'package:todo_app/0_data/models/todo_entry_model.dart';
import 'package:todo_app/0_data/models/todo_collection_model.dart';

abstract class TodoLocalDataSourceInterface {
  Future<TodoEntryModel> getToDoEntry({
    required String collectionId,
    required String entryId,
  });

  Future<List<String>> getToDoEntryIds({required String collectionId});

  Future<ToDoCollectionModel> getToDoCollection({required String collectionId});

  Future<List<String>> getToDoCollectionsIds();

  Future<bool> createToDoEntry({
    required String collectionId,
    required TodoEntryModel entryModel,
  });

  Future<bool> createToDoCollection({required ToDoCollectionModel collection});

  Future<TodoEntryModel> updateToDoEntry({
    required String collectionId,
    required String entryId,
  });
}
