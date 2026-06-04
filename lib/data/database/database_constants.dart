class DatabaseConstants {
  DatabaseConstants._();

  static const String dbName = 'construction_manager.db';
  static const int dbVersion = 1;

  // Table names
  static const String tableProjects = 'projects';
  static const String tableWorkers = 'workers';
  static const String tableWorkReports = 'work_reports';
  static const String tableProgressNodes = 'progress_nodes';
  static const String tableToiletDistances = 'toilet_distances';
  static const String tableMaterialOrders = 'material_orders';
  static const String tableBathroomFixtures = 'bathroom_fixtures';
  static const String tablePhotos = 'photos';
  static const String tableExpenses = 'expenses';
  static const String tableTodos = 'todos';

  // Common columns
  static const String colId = 'id';
  static const String colCreatedAt = 'created_at';
  static const String colUpdatedAt = 'updated_at';
  static const String colNotes = 'notes';
  static const String colPhotos = 'photos';

  // Projects
  static const String colCommunityName = 'community_name';
  static const String colBuildingNumber = 'building_number';
  static const String colUnitNumber = 'unit_number';
  static const String colRoomNumber = 'room_number';
  static const String colOwnerName = 'owner_name';
  static const String colOwnerPhone = 'owner_phone';
  static const String colBuildingArea = 'building_area';
  static const String colInteriorArea = 'interior_area';
  static const String colStartDate = 'start_date';
  static const String colExpectedEndDate = 'expected_end_date';
  static const String colActualEndDate = 'actual_end_date';
  static const String colStatus = 'status';

  // Workers
  static const String colName = 'name';
  static const String colPhone = 'phone';
  static const String colBankAccount = 'bank_account';
  static const String colTrade = 'trade';

  // Work reports
  static const String colProjectId = 'project_id';
  static const String colWorkerId = 'worker_id';
  static const String colReportDate = 'report_date';
  static const String colDescription = 'description';
  static const String colAmount = 'amount';

  // Progress nodes
  static const String colNodeType = 'node_type';
  static const String colSortOrder = 'sort_order';
  static const String colStartedAt = 'started_at';
  static const String colCompletedAt = 'completed_at';

  // Toilet distances
  static const String colBathroomName = 'bathroom_name';
  static const String colDistance = 'distance';

  // Material orders
  static const String colCategory = 'category';
  static const String colMaterialName = 'material_name';
  static const String colSpecification = 'specification';
  static const String colDimensions = 'dimensions';
  static const String colQuantity = 'quantity';
  static const String colSupplier = 'supplier';
  static const String colSupplierPhone = 'supplier_phone';
  static const String colOrderDate = 'order_date';
  static const String colArrivalDate = 'arrival_date';
  static const String colInstallDate = 'install_date';
  static const String colAttachments = 'attachments';

  // Bathroom fixtures
  static const String colFixtureType = 'fixture_type';
  static const String colBrand = 'brand';
  static const String colModel = 'model';
  static const String colInstallStatus = 'install_status';

  // Photos
  static const String colLocalPath = 'local_path';
  static const String colThumbnailPath = 'thumbnail_path';
  static const String colTakenAt = 'taken_at';

  // Expenses
  static const String colExpenseDate = 'expense_date';

  // Todos
  static const String colTitle = 'title';
  static const String colContent = 'content';
  static const String colDueDate = 'due_date';
  static const String colPriority = 'priority';
  static const String colIsCompleted = 'is_completed';
}
