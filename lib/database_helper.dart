import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'contact_model.dart'; // Ensure this file exists and is correctly defined

class DatabaseHelper {
  // Singleton instance
  static final DatabaseHelper instance = DatabaseHelper._(); // Corrected constructor call
  static Database? _database;

  DatabaseHelper._(); // Private constructor

  // Factory constructor to return the singleton instance
  // This is redundant if 'instance' is public and final, but can be kept for convention.
  factory DatabaseHelper() {
    return instance;
  }

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }
    _database = await _initDb();
    return _database!;
  }

  Future<Database> _initDb() async {
    String databasesPath = await getDatabasesPath();
    String path = join(databasesPath, 'contacts.db');

    return await openDatabase(
      path,
      version: 1, // Start with version 1
      onCreate: (db, version) async {
        // SQL query to create the table
        await db.execute('''
          CREATE TABLE contacts(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            phone TEXT NOT NULL
          )
        ''');
      },
      // Example onUpgrade, uncomment and modify if you change the schema later
      // onUpgrade: (db, oldVersion, newVersion) async {
      //   if (oldVersion < 2) {
      //     // await db.execute("ALTER TABLE contacts ADD COLUMN email TEXT;");
      //   }
      // },
    );
  }

  // Insert a new contact
  Future<int> insertContact(Contact contact) async {
    final db = await database;
    // Using try-catch for better error handling (optional but good practice)
    try {
      return await db.insert('contacts', contact.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace);
    } catch (e) {
      print('Error inserting contact: $e');
      return -1; // Indicate failure
    }
  }

  // Get all contacts
  Future<List<Contact>> getContacts() async {
    final db = await database;
    try {
      final List<Map<String, dynamic>> maps = await db.query('contacts');
      return List.generate(maps.length, (i) {
        return Contact.fromMap(maps[i]);
      });
    } catch (e) {
      print('Error getting contacts: $e');
      return []; // Return empty list on error
    }
  }

  // Update an existing contact
  Future<int> updateContact(Contact contact) async {
    final db = await database;
    try {
      return await db.update(
        'contacts',
        contact.toMap(),
        where: 'id = ?',
        whereArgs: [contact.id],
      );
    } catch (e) {
      print('Error updating contact: $e');
      return 0; // Indicate no rows updated or error
    }
  }

  // Delete a contact
  Future<int> deleteContact(int id) async {
    final db = await database;
    try {
      return await db.delete(
        'contacts',
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      print('Error deleting contact: $e');
      return 0; // Indicate no rows deleted or error
    }
  }

// Optional: Method to close the database
// Future<void> close() async {
//   final db = _database; // Use the internal reference
//   if (db != null && db.isOpen) {
//     await db.close();
//     _database = null;
//   }
// }
}
