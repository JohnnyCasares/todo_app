import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:todo_app/0_data/data_sources/interfaces/todo_local_data_source.dart';
import 'package:todo_app/0_data/exceptions/exceptions.dart';
import 'package:todo_app/0_data/models/todo_collection_model.dart';
import 'package:todo_app/0_data/models/todo_entry_model.dart';

class HiveLocalDataSource implements TodoLocalDataSourceInterface {
  final String _collectionBoxName = 'collection';
  final String _entryBoxName = 'entry';
  late BoxCollection todoCollections;
  bool isInitialized = false;

  Future<void> init() async {
    if (!isInitialized) {
      todoCollections = await BoxCollection.open('todo', {
        _collectionBoxName,
        _entryBoxName,
      }, path: './');
      isInitialized = true;
    } else {
      debugPrint('Hive was already initialized');
    }
  }

  Future<CollectionBox<Map>> _openCollectionBox() async {
    return todoCollections.openBox<Map>(_collectionBoxName);
  }

  Future<CollectionBox<Map>> _openEntryBox() async {
    return todoCollections.openBox<Map>(_entryBoxName);
  }

  @override
  Future<bool> createToDoCollection({
    required ToDoCollectionModel collection,
  }) async {
    try {
      final collectionBox = await _openCollectionBox();
      final entryBox = await _openEntryBox();
      await collectionBox.put(collection.id, collection.toJson());
      await entryBox.put(collection.id, {});

      return true;
    } catch (e) {
      //TODO create HiveException
      throw Exception();
    }
  }

  @override
  Future<bool> createToDoEntry({
    required String collectionId,
    required TodoEntryModel entryModel,
  }) async {
    try {
      final entryBox = await _openEntryBox();
      final entryList = await entryBox.get(collectionId);
      if (entryList == null) {
        throw Exception();
      }

      entryList.putIfAbsent(entryModel.id, () => entryModel.toJson());

      await entryBox.put(collectionId, entryList);

      return true;
    } catch (e) {
      throw Exception();
    }
  }

  @override
  Future<ToDoCollectionModel> getToDoCollection({
    required String collectionId,
  }) async {
    final collectionBox = await _openCollectionBox();
    final collection = await collectionBox.get(collectionId);

    if (collection == null) {
      throw CollectionNotFoundException();
    }

    return ToDoCollectionModel.fromJson(Map<String, dynamic>.from(collection));
  }

  @override
  Future<List<String>> getToDoCollectionsIds() async {
    final collectionBox = await _openCollectionBox();

    final collectionIdList = await collectionBox.getAllKeys();
    return collectionIdList;
  }

  @override
  Future<TodoEntryModel> getToDoEntry({
    required String collectionId,
    required String entryId,
  }) async {
    final entryBox = await _openEntryBox();
    final entryList = await entryBox.get(collectionId);

    if (entryList == null) {
      throw CollectionNotFoundException();
    }

    if (!entryList.containsKey(entryId)) {
      throw ToDoEntryNotFoundException();
    }

    final entry = entryList[entryId].cast<String, dynamic>();
    return TodoEntryModel.fromJson(entry);
  }

  @override
  Future<List<String>> getToDoEntryIds({required String collectionId}) async {
    final entryBox = await _openEntryBox();
    final entryList = await entryBox.get(collectionId);
    if (entryList == null) {
      throw CollectionNotFoundException();
    }

    final entryIdList = entryList.cast<String, dynamic>().keys.toList();

    return entryIdList;
  }

  @override
  Future<TodoEntryModel> updateToDoEntry({
    required String collectionId,
    required String entryId,
  }) async {
    final entryBox = await _openEntryBox();
    final entryList = await entryBox.get(collectionId);
    if (entryList == null) {
      throw CollectionNotFoundException();
    }

    final entry = TodoEntryModel.fromJson(
      entryList[entryId].cast<String, dynamic>(),
    );

    final updatedEntry = TodoEntryModel(
      id: entry.id,
      description: entry.description,
      isDone: !entry.isDone,
    );

    entryList[entryId] = updatedEntry.toJson();
    await entryBox.put(collectionId, entryList);

    return updatedEntry;
  }
}
