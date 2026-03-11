// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_database.dart';

// **************************************************************************
// FloorGenerator
// **************************************************************************

abstract class $TaskDatabaseBuilderContract {
  /// Adds migrations to the builder.
  $TaskDatabaseBuilderContract addMigrations(List<Migration> migrations);

  /// Adds a database [Callback] to the builder.
  $TaskDatabaseBuilderContract addCallback(Callback callback);

  /// Creates the database and initializes it.
  Future<TaskDatabase> build();
}

// ignore: avoid_classes_with_only_static_members
class $FloorTaskDatabase {
  /// Creates a database builder for a persistent database.
  /// Once a database is built, you should keep a reference to it and re-use it.
  static $TaskDatabaseBuilderContract databaseBuilder(String name) =>
      _$TaskDatabaseBuilder(name);

  /// Creates a database builder for an in memory database.
  /// Information stored in an in memory database disappears when the process is killed.
  /// Once a database is built, you should keep a reference to it and re-use it.
  static $TaskDatabaseBuilderContract inMemoryDatabaseBuilder() =>
      _$TaskDatabaseBuilder(null);
}

class _$TaskDatabaseBuilder implements $TaskDatabaseBuilderContract {
  _$TaskDatabaseBuilder(this.name);

  final String? name;

  final List<Migration> _migrations = [];

  Callback? _callback;

  @override
  $TaskDatabaseBuilderContract addMigrations(List<Migration> migrations) {
    _migrations.addAll(migrations);
    return this;
  }

  @override
  $TaskDatabaseBuilderContract addCallback(Callback callback) {
    _callback = callback;
    return this;
  }

  @override
  Future<TaskDatabase> build() async {
    final path = name != null
        ? await sqfliteDatabaseFactory.getDatabasePath(name!)
        : ':memory:';
    final database = _$TaskDatabase();
    database.database = await database.open(
      path,
      _migrations,
      _callback,
    );
    return database;
  }
}

class _$TaskDatabase extends TaskDatabase {
  _$TaskDatabase([StreamController<String>? listener]) {
    changeListener = listener ?? StreamController<String>.broadcast();
  }

  TaskDao? _taskDaoInstance;

  Future<sqflite.Database> open(
    String path,
    List<Migration> migrations, [
    Callback? callback,
  ]) async {
    final databaseOptions = sqflite.OpenDatabaseOptions(
      version: 1,
      onConfigure: (database) async {
        await database.execute('PRAGMA foreign_keys = ON');
        await callback?.onConfigure?.call(database);
      },
      onOpen: (database) async {
        await callback?.onOpen?.call(database);
      },
      onUpgrade: (database, startVersion, endVersion) async {
        await MigrationAdapter.runMigrations(
            database, startVersion, endVersion, migrations);

        await callback?.onUpgrade?.call(database, startVersion, endVersion);
      },
      onCreate: (database, version) async {
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `TaskEntity` (`id` INTEGER NOT NULL, `topic` TEXT NOT NULL, `taskNumber` INTEGER NOT NULL, `questionText` TEXT NOT NULL, `correctAnswer` TEXT NOT NULL, `explanationUrl` TEXT NOT NULL, `difficulty` INTEGER NOT NULL, PRIMARY KEY (`id`))');

        await callback?.onCreate?.call(database, version);
      },
    );
    return sqfliteDatabaseFactory.openDatabase(path, options: databaseOptions);
  }

  @override
  TaskDao get taskDao {
    return _taskDaoInstance ??= _$TaskDao(database, changeListener);
  }
}

class _$TaskDao extends TaskDao {
  _$TaskDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _taskEntityInsertionAdapter = InsertionAdapter(
            database,
            'TaskEntity',
            (TaskEntity item) => <String, Object?>{
                  'id': item.id,
                  'topic': item.topic,
                  'taskNumber': item.taskNumber,
                  'questionText': item.questionText,
                  'correctAnswer': item.correctAnswer,
                  'explanationUrl': item.explanationUrl,
                  'difficulty': item.difficulty
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<TaskEntity> _taskEntityInsertionAdapter;

  @override
  Future<List<TaskEntity>> getAllTasks() async {
    return _queryAdapter.queryList('SELECT * FROM TaskEntity',
        mapper: (Map<String, Object?> row) => TaskEntity(
            id: row['id'] as int,
            topic: row['topic'] as String,
            taskNumber: row['taskNumber'] as int,
            questionText: row['questionText'] as String,
            correctAnswer: row['correctAnswer'] as String,
            explanationUrl: row['explanationUrl'] as String,
            difficulty: row['difficulty'] as int));
  }

  @override
  Future<List<TaskEntity>> getTasksByTopic(String topic) async {
    return _queryAdapter.queryList(
        'SELECT * FROM TaskEntity WHERE topic = ?1 ORDER BY taskNumber',
        mapper: (Map<String, Object?> row) => TaskEntity(
            id: row['id'] as int,
            topic: row['topic'] as String,
            taskNumber: row['taskNumber'] as int,
            questionText: row['questionText'] as String,
            correctAnswer: row['correctAnswer'] as String,
            explanationUrl: row['explanationUrl'] as String,
            difficulty: row['difficulty'] as int),
        arguments: [topic]);
  }

  @override
  Future<TaskEntity?> getTaskById(int id) async {
    return _queryAdapter.query('SELECT * FROM TaskEntity WHERE id = ?1',
        mapper: (Map<String, Object?> row) => TaskEntity(
            id: row['id'] as int,
            topic: row['topic'] as String,
            taskNumber: row['taskNumber'] as int,
            questionText: row['questionText'] as String,
            correctAnswer: row['correctAnswer'] as String,
            explanationUrl: row['explanationUrl'] as String,
            difficulty: row['difficulty'] as int),
        arguments: [id]);
  }

  @override
  Future<void> insertTasks(List<TaskEntity> tasks) async {
    await _taskEntityInsertionAdapter.insertList(
        tasks, OnConflictStrategy.replace);
  }
}
