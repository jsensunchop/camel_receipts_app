import 'package:drift/drift.dart';

class Products extends Table{
  TextColumn get id => text()();
  TextColumn get normalizedName => text()();
  TextColumn get category => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Receipts extends Table{
  TextColumn get id => text()();
  TextColumn get storeName => text()();
  DateTimeColumn get date => dateTime()();
  RealColumn get totalAmount => real()();
  TextColumn get imagePath => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class PriceRecords extends Table{
  TextColumn get id => text()();
  //relacion con productos foreign key
  TextColumn get productId => text()();
  //relacion con recibos foreign key (si se borra el producto se borran sus precios)
  TextColumn get receiptId => text()();
  
  RealColumn get price => real()();

  @override
  Set<Column> get primaryKey => {id};
}