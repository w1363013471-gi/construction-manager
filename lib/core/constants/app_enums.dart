/// 项目状态
enum ProjectStatus {
  pending('待开工'),
  inProgress('施工中'),
  inspecting('验收中'),
  completed('已完工'),
  suspended('已停工');

  final String label;
  const ProjectStatus(this.label);
}

/// 工种
enum Trade {
  plumber('水电工'),
  tiler('瓦工'),
  carpenter('木工'),
  painter('油工'),
  installer('安装工'),
  cabinetInstaller('定制柜安装'),
  doorWindowInstaller('门窗安装'),
  other('其他');

  final String label;
  const Trade(this.label);
}

/// 进度节点类型
enum ProgressNodeType {
  electrical('水电', 0),
  carpentry('木工', 1),
  tiling('瓦工', 2),
  painting('油工', 3),
  customCabinet('定制', 4),
  woodenDoor('木门', 5),
  metalDoor('金属门', 6),
  baseboard('踢脚线', 7),
  bathroom('卫浴', 8);

  final String label;
  final int sortOrder;
  const ProgressNodeType(this.label, this.sortOrder);
}

/// 下料分类
enum MaterialCategory {
  woodWorking('木工料', 0),
  sandStone('砂石料', 1),
  primer('背胶', 2),
  strengthener('强固', 3),
  paintMaterial('油工料', 4),
  windowSill('窗台石', 5),
  customCabinet('定制', 6),
  woodenDoor('木门', 7),
  metalDoor('金属门', 8),
  baseboard('踢脚线', 9),
  bathroom('卫浴', 10),
  shapedPanel('造型板', 11),
  lighting('灯具', 12),
  cleaning('保洁', 13);

  final String label;
  final int sortOrder;
  const MaterialCategory(this.label, this.sortOrder);
}

/// 下料状态
enum OrderStatus {
  pendingMeasure('待测量'),
  pendingOrder('待下单'),
  ordered('已下单'),
  arrived('已到货'),
  installed('已安装'),
  accepted('已验收');

  final String label;
  const OrderStatus(this.label);
}

/// 卫浴类型
enum FixtureType {
  toilet('马桶'),
  shower('花洒'),
  vanity('浴室柜'),
  floorDrain('地漏'),
  faucet('龙头'),
  mirrorCabinet('镜柜');

  final String label;
  const FixtureType(this.label);
}

/// 照片分类
enum PhotoCategory {
  groundbreaking('开工照片'),
  demolition('拆除照片'),
  electrical('水电照片'),
  tiling('瓦工照片'),
  carpentry('木工照片'),
  painting('油工照片'),
  installation('安装照片'),
  inspection('验收照片');

  final String label;
  const PhotoCategory(this.label);
}

/// 费用分类
enum ExpenseCategory {
  labor('人工费'),
  material('材料费'),
  custom('定制费'),
  installation('安装费'),
  transport('运输费'),
  other('其他费用');

  final String label;
  const ExpenseCategory(this.label);
}
