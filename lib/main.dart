import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:html/parser.dart' show parse;

void main() => runApp(const JobFilterApp());

class JobFilterApp extends StatelessWidget {
  const JobFilterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '三峡大学就业信息筛选',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1565C0)),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

// ==================== 核心数据层 ====================

/// 《专业大类》标准类别定义
final Map<String, Map<String, List<String>>> standardCategories = {
  '机械类': {
    '机动': ['机械', '机械工程', '机械设计制造及其自动化', '智能制造工程', '能源动力'],
  },
  '土木类': {
    '土建': ['土木工程', '土木水利', '城乡规划', '地质工程', '建筑学'],
  },
  '化工类': {
    '材化': ['化学工程与工艺', '制药工程', '化学', '新能源材料与器件', '储能科学与工程'],
  },
  '管理类': {
    '水环': ['工程管理'],
    '经管': [
      '人力资源管理',
      '财务管理',
      '金融学',
      '旅游管理',
      '国际经济与贸易',
      '物流管理',
      '会计',
      '管理科学与工程',
      '工商管理学',
      '工商管理（MBA）',
      '应用经济学'
    ],
    '法管': ['行政管理', '公共管理'],
  },
  '水利类': {
    '水环': ['水利工程', '水文与水资源工程', '港口航道与海岸工程', '环境工程', '水利水电工程', '智慧水利'],
  },
  '计算机类': {
    '计信': ['计算机科学与技术', '通信工程', '数据科学与大数据技术', '信息与通信工程', '计算机技术', '新一代电子信息'],
  },
  '材料与化工类': {
    '材化': ['新能源材料与器件', '化学工程与工艺', '材料科学与工程', '材料与化工', '化学'],
  },
  '法学类': {
    '法管': ['法学', '法律(法学)'],
  },
  '自动化类': {
    '电气': ['自动化', '控制科学与工程', '控制工程'],
  },
  '外语类': {
    '外国语': ['英语语言文学', '外国语言学及应用语言学', '英语笔译', '英语', '英德复语', '法语', '日语'],
  },
  '艺术类': {
    '艺术': ['艺术设计', '音乐', '舞蹈学', '美术学', '环境设计', '视觉传达设计'],
  },
  '语言类': {
    '外国语': ['英语', '法语', '日语', '英国语言文学', '外国语言学及应用语言学', '英语笔译', '学科教学（英语）'],
    '文传': ['汉语言文学', '汉语国际教育'],
  },
  '电子信息类': {
    '计信': ['电子信息工程', '通信工程', '电子信息科学与技术'],
    '数理': ['光电信息工程'],
  },
  '电气类': {
    '电气': [
      '电气工程及其自动化',
      '电气工程及其自动化（输电线路工程方向）',
      '电气工程',
      '智能电网信息工程',
      '自动化',
      '控制科学与工程'
    ],
  },
};

/// 生源信息表白名单：学校实际开设的专业 -> 前缀
final Map<String, String> schoolMajorWhitelist = {
  '水利水电工程': '水环',
  '水文与水资源工程': '水环',
  '工程管理': '水环',
  '环境工程': '水环',
  '港口航道与海岸工程': '水环',
  '水利工程': '水环',
  '土木工程': '土建',
  '地质工程': '土建',
  '建筑学': '土建',
  '城乡规划': '土建',
  '资源与环境': '土建',
  '土木水利': '土建',
  '力学': '土建',
  '机械设计制造及其自动化': '机动',
  '金属材料工程': '机动',
  '能源与动力工程': '机动',
  '智能制造工程': '机动',
  '机械工程': '机动',
  '机械': '机动',
  '能源动力': '机动',
  '新能源材料与器件': '材化',
  '化学工程与工艺': '材化',
  '化学': '材化',
  '材料科学与工程': '材化',
  '材料与化工': '材化',
  '电气工程及其自动化': '电气',
  '电气工程及其自动化（输电线路工程方向）': '电气',
  '智能电网信息工程': '电气',
  '自动化': '电气',
  '电气工程': '电气',
  '控制科学与工程': '电气',
  '控制工程': '电气',
  '计算机科学与技术': '计信',
  '通信工程': '计信',
  '数据科学与大数据技术': '计信',
  '信息与通信工程': '计信',
  '计算机技术': '计信',
  '新一代电子信息': '计信',
  '人力资源管理': '经管',
  '财务管理': '经管',
  '金融学': '经管',
  '旅游管理': '经管',
  '国际经济与贸易': '经管',
  '物流管理': '经管',
  '会计': '经管',
  '管理科学与工程': '经管',
  '工商管理学': '经管',
  '工商管理（MBA）': '经管',
  '应用经济学': '经管',
  '临床医学': '基础医',
  '医学影像学': '基础医',
  '基础医学': '基础医',
  '中医学': '健康医',
  '药学': '健康医',
  '护理学': '健康医',
  '预防医学': '健康医',
  '中国语言文学': '文传',
  '新闻传播学类': '文传',
  '学科教学（语文）': '文传',
  '汉语国际教育': '文传',
  '汉语言文学': '文传',
  '广播电视学': '文传',
  '播音与主持艺术': '文传',
  '学科教学（英语）': '外国语',
  '英语语言文学': '外国语',
  '外国语言学及应用语言学': '外国语',
  '英语笔译': '外国语',
  '英语': '外国语',
  '英德复语': '外国语',
  '法语': '外国语',
  '日语': '外国语',
  '艺术设计': '艺术',
  '音乐': '艺术',
  '舞蹈学': '艺术',
  '美术学': '艺术',
  '环境设计': '艺术',
  '视觉传达设计': '艺术',
  '体育教育': '体育',
  '社会体育指导与管理': '体育',
  '体育': '体育',
  '马克思主义理论': '马克思',
  '学科教学（思政）': '马克思',
  '教育学': '教育',
  '教育管理': '教育',
  '法学': '法管',
  '行政管理': '法管',
  '公共管理': '法管',
  '法律（法学）': '法管',
  '数学与应用数学': '数理',
  '物理学': '数理',
  '数学': '数理',
  '光电信息工程': '数理',
  '生物工程': '生药',
  '生物科学': '生药',
  '制药工程': '生药',
  '生物学': '生药',
  '生态学': '生药',
  '生物与医药': '生药',
  '民族学': '民族',
};

/// 企业类别名 -> 标准类别名（null 表示不完全对应）
final Map<String, String?> enterpriseCategoryMapping = {
  '机械类': '机械类',
  '土木类': '土木类',
  '土建类': '土木类',
  '土木工程技术类': '土木类',
  '化工类': '化工类',
  '化工与制药类': '化工类',
  '材料类': '材料与化工类',
  '管理类': '管理类',
  '水利类': '水利类',
  '计算机类': '计算机类',
  '信息技术类': '计算机类',
  '材料与化工类': '材料与化工类',
  '法学类': '法学类',
  '自动化类': '自动化类',
  '外语类': '外语类',
  '艺术类': '艺术类',
  '语言类': '语言类',
  '电子信息类': '电子信息类',
  '电气类': '电气类',
  '电力类': '电气类',
  '电力设计类': '电气类',
  '电力工程类': '电气类',
  '电力运维类': '电气类',
  '工程造价类': null,
  '安全与工程类': null,
  '经营管理类': null,
  '职能管理类': null,
};

/// 【大幅扩充】别名映射：企业写法 -> 学校标准名（空字符串=学校无此专业，丢弃）
final Map<String, String> aliasMapping = {
  // 经管类
  '会计学': '会计',
  '财务': '财务管理',
  '金融': '金融学',
  '国贸': '国际经济与贸易',
  '旅游': '旅游管理',
  '物流': '物流管理',
  '人力': '人力资源管理',
  '人力资源': '人力资源管理',
  '工商管理': '工商管理学',
  '工商': '工商管理学',
  '管理科学': '管理科学与工程',
  '经济学': '应用经济学',
  '审计': '',
  '心理学': '',
  '社会学': '',

  // 法学类
  '法学类': '法学',
  '法律': '法学',

  // 土木类
  '土木': '土木工程',
  '建筑': '建筑学',
  '规划': '城乡规划',
  '地质': '地质工程',

  // 水利类
  '水利水电': '水利水电工程',
  '水文': '水文与水资源工程',
  '港口': '港口航道与海岸工程',
  '环境': '环境工程',

  // 机械类
  '机械': '机械工程',
  '机械设计': '机械设计制造及其自动化',
  '智能制造': '智能制造工程',
  '能源动力': '能源与动力工程',

  // 电气类
  '电气': '电气工程及其自动化',
  '电气自动化': '电气工程及其自动化',
  '电力': '电气工程及其自动化',
  '智能电网': '智能电网信息工程',
  '输电线路': '电气工程及其自动化（输电线路工程方向）',
  '控制': '控制科学与工程',
  '自动化': '自动化',

  // 计算机类
  '计算机': '计算机科学与技术',
  '大数据': '数据科学与大数据技术',
  '通信': '通信工程',
  '电子信息': '新一代电子信息',
  '信息': '信息与通信工程',

  // 材料化工类
  '化工': '化学工程与工艺',
  '化学': '化学',
  '材料': '材料科学与工程',
  '新能源材料': '新能源材料与器件',
  '制药': '制药工程',

  // 外语类
  '外国语言文学': '英语语言文学',
  '外语': '英语',
  '英语': '英语',
  '日语': '日语',
  '法语': '法语',

  // 文传类
  '汉语言': '汉语言文学',
  '汉语国际教育': '汉语国际教育',
  '新闻': '新闻传播学类',
  '新闻学': '新闻传播学类',
  '广播电视': '广播电视学',
  '播音': '播音与主持艺术',
  '语文': '学科教学（语文）',

  // 马克思类
  '马列主义': '马克思主义理论',
  '马列': '马克思主义理论',
  '马克思主义': '马克思主义理论',
  '思政': '学科教学（思政）',
  '思想政治': '学科教学（思政）',

  // 艺术类
  '设计': '艺术设计',
  '环境设计': '环境设计',
  '视觉传达': '视觉传达设计',
  '美术': '美术学',
  '音乐': '音乐',
  '舞蹈': '舞蹈学',

  // 体育类
  '体育': '体育教育',

  // 数理类
  '数学': '数学与应用数学',
  '物理': '物理学',
  '光电': '光电信息工程',

  // 生药类
  '生物': '生物科学',
  '生物工程': '生物工程',
  '生态': '生态学',

  // 医学类
  '临床': '临床医学',
  '医学影像': '医学影像学',
  '护理': '护理学',
  '中医': '中医学',
  '药学': '药学',
  '预防医学': '预防医学',

  // 教育类
  '教育': '教育学',

  // 其他（学校无）
  '哲学': '',
  '工程造价': '',
  '建筑工程造价': '',
  '安全管理': '',
  '安全工程': '',
  '安全技术与管理': '',
  '结构工程': '',
  '电力系统及其自动化': '',
  '发电厂及电力系统': '',
  '供用电技术': '',
  '继电保护': '',
  '高压输配电': '',
  '智能电网运行与控制': '',
  '新能源': '',
  '输电线路工程': '',
  '物联网': '',
};

class ExtractedMajor {
  String name;
  String college;
  bool included;
  ExtractedMajor(
      {required this.name, required this.college, this.included = true});
}

// ==================== 解析服务 ====================
// ==================== 解析服务 ====================
class WebParser {
  /// 从 HTML 或文本提取公司名
  static String? extractCompany(String htmlOrText) {
    if (htmlOrText.contains('<title')) {
      final titleReg =
          RegExp(r'<title[^>]*>(.*?)</title>', caseSensitive: false);
      final match = titleReg.firstMatch(htmlOrText);
      if (match != null) {
        final title = match.group(1)?.trim() ?? '';
        final parts = title.split(RegExp(r'[-_|—\s]+'));
        for (final part in parts) {
          final p = part.trim();
          if (p.isNotEmpty &&
              !p.contains('三峡大学') &&
              !p.contains('就业信息') &&
              !p.contains('91wllm') &&
              !p.contains('校园招聘') &&
              p.length > 2 &&
              p.length < 40) {
            return p;
          }
        }
      }
    }

    String text = htmlOrText;
    if (htmlOrText.contains('<')) {
      try {
        final doc = parse(htmlOrText);
        text = doc.body?.text ?? htmlOrText;
      } catch (_) {}
    }

    final lines = text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty && l.length < 80)
        .toList();

    for (final t in lines) {
      if (t.length < 4 || t.length > 30) continue;
      if (RegExp(r'^\d').hasMatch(t)) continue;
      if (RegExp(r'^[a-zA-Z]+$').hasMatch(t) && t.length < 10) continue;
      if (t.contains('http') || t.contains('.com') || t.contains('.cn'))
        continue;
      if (RegExp(r'[<>|/\[\]{}]').hasMatch(t)) continue;
      if (RegExp(
              r'^(招聘|公告|校园|需求|专业|公司|总部|区域|一、|二、|三、|【|简历|任职要求|岗位内容|三峡大学|就业信息|首页|宣讲|时间|地点|通知|新闻|关于|联系|登录|注册)')
          .hasMatch(t)) continue;
      if (t.contains('有限公司') ||
          t.contains('集团') ||
          t.contains('公司') ||
          t.contains('企业') ||
          t.contains('厂')) {
        return t;
      }
    }

    for (final t in lines) {
      if (t.length >= 4 &&
          t.length <= 30 &&
          RegExp(r'[\u4e00-\u9fa5]').hasMatch(t)) {
        if (!RegExp(r'^(招聘|公告|校园|需求|专业|一、|二、|三、)').hasMatch(t)) {
          return t;
        }
      }
    }
    return null;
  }

  /// 提取宣讲日期，自动计算星期几
  /// 提取宣讲日期，只返回纯日期格式，不加星期
  static String? extractDate(String text) {
    final reg = RegExp(r'(\d{4}-\d{2}-\d{2})');
    final m = reg.firstMatch(text);
    return m?.group(1);
  }

  /// 提取时间段
  static String? extractTimeRange(String text) {
    // 找带星期的完整格式
    final fullReg = RegExp(
        r'(\d{2}:\d{2}(?:-\d{2}:\d{2})?)\s*[（(]\s*([周一二三四五六日]{2})\s*[)）]');
    final fullMatch = fullReg.firstMatch(text);
    if (fullMatch != null) {
      return '${fullMatch.group(1)}（${fullMatch.group(2)}）';
    }

    final reg = RegExp(r'(\d{2}:\d{2}-\d{2}:\d{2})');
    final m = reg.firstMatch(text);
    if (m != null) return m.group(1);

    final reg2 = RegExp(r'(\d{2}:\d{2})');
    final m2 = reg2.firstMatch(text);
    return m2?.group(1);
  }

  /// 提取地点
  static String? extractLocation(String text) {
    final reg = RegExp(r'(?:宣讲地点|地点)[：:]\s*(.+?)(?=\n|$)');
    final m = reg.firstMatch(text);
    if (m != null) return m.group(1)?.trim();
    final locReg = RegExp(r'([A-Z]-\d+[A-Za-z\d]*)');
    final lm = locReg.firstMatch(text);
    return lm?.group(1);
  }

  static List<String> extractRawMajors(String text) {
    final results = <String>{};

    final tableRows = text
        .split('\n')
        .where((l) => l.trim().startsWith('|') && l.trim().endsWith('|'));
    for (final row in tableRows) {
      final cells = row
          .split('|')
          .map((c) => c.trim())
          .where((c) => c.isNotEmpty)
          .toList();
      for (final cell in cells) {
        if (cell.contains('、') || cell.contains(',') || cell.contains('，')) {
          results.addAll(_splitMajors(cell));
        } else if (cell.length > 2 &&
            cell.length < 20 &&
            !RegExp(r'^(序号|招聘专业|招聘岗位|要求|本科|大专|岗位内容|任职要求)').hasMatch(cell)) {
          final cleaned = cell.replaceAll(RegExp(r'[等;；。\.]+$'), '');
          if (cleaned.length > 1) results.add(cleaned);
        }
      }
    }

    final classPattern =
        RegExp(r'([\u4e00-\u9fa5、,，]+)类(?:专业|相关)', caseSensitive: false);
    for (final m in classPattern.allMatches(text)) {
      final content = m.group(1) ?? '';
      results.addAll(_splitMajors(content));
    }

    final patterns = [
      RegExp(r'(?:招聘专业|需求专业|专业要求|专业：)[：:]\s*(.+?)(?=\n|【|$|；|;|。|（|\()',
          caseSensitive: false),
      RegExp(
          r'(?:土木工程技术类|职能管理类|经营管理类|信息技术类|土建类|电力类|化工与制药类|机械类|材料类|电子信息类|自动化类)[：:]\s*(.+?)(?=\n|【|$)',
          caseSensitive: false),
    ];
    for (final reg in patterns) {
      for (final m in reg.allMatches(text)) {
        final content = m.group(1)?.trim() ?? '';
        if (content.isNotEmpty && !content.contains('招聘专业')) {
          results.addAll(_splitMajors(content));
        }
      }
    }

    for (final line in text.split('\n')) {
      final trimmed = line.trim();
      if (trimmed.contains('、') &&
          !trimmed.startsWith('|') &&
          !trimmed.contains('http') &&
          trimmed.length < 200) {
        results.addAll(_splitMajors(trimmed));
      }
    }

    return results.where((s) => s.length > 1).toSet().toList();
  }

  static List<String> _splitMajors(String text) {
    return text
        .split(RegExp(r'[、,，;；\s]+'))
        .map((s) => s.trim().replaceAll(RegExp(r'[等;；。\.类]+$'), ''))
        .where((s) =>
            s.length > 1 && !RegExp(r'^(本科|大专|及以上|等|要求|岗位|专业)').hasMatch(s))
        .toList();
  }

  static List<String> detectCategories(String text) {
    final results = <String>{};
    final reg = RegExp(r'([\u4e00-\u9fa5]+类)[：:\s]', caseSensitive: false);
    for (final m in reg.allMatches(text)) {
      results.add(m.group(1)!);
    }
    final classReg = RegExp(r'([\u4e00-\u9fa5]+)类专业', caseSensitive: false);
    for (final m in classReg.allMatches(text)) {
      results.add('${m.group(1)}类');
    }
    return results.toList();
  }

  /// 根据日期字符串计算星期几
  static String _getWeekday(String dateStr) {
    try {
      final parts = dateStr.split('-');
      if (parts.length != 3) return '';
      final year = int.parse(parts[0]);
      final month = int.parse(parts[1]);
      final day = int.parse(parts[2]);

      final date = DateTime(year, month, day);
      final weekdays = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
      return weekdays[date.weekday - 1];
    } catch (_) {
      return '';
    }
  }
}

// ==================== 模糊匹配引擎 ====================
class FilterEngine {
  /// 模糊查找学校实际开设的专业名
  static String? _fuzzyFindMajor(String input) {
    if (input.isEmpty) return null;

    // 1. 精确匹配白名单
    if (schoolMajorWhitelist.containsKey(input)) return input;

    // 2. 别名精确匹配
    if (aliasMapping.containsKey(input)) {
      final mapped = aliasMapping[input]!;
      if (mapped.isEmpty) return null;
      if (schoolMajorWhitelist.containsKey(mapped)) return mapped;
    }

    // 3. 清洗后匹配（去掉常见后缀）
    final cleaned =
        input.replaceAll(RegExp(r'(专业|类|相关|方向|技术|工程|管理|科学|教育)$'), '').trim();
    if (cleaned != input && cleaned.isNotEmpty) {
      if (schoolMajorWhitelist.containsKey(cleaned)) return cleaned;
      if (aliasMapping.containsKey(cleaned)) {
        final mapped = aliasMapping[cleaned]!;
        if (mapped.isNotEmpty && schoolMajorWhitelist.containsKey(mapped))
          return mapped;
      }
    }

    // 4. 双向包含匹配（原始）
    for (final entry in schoolMajorWhitelist.entries) {
      if (entry.key.contains(input) || input.contains(entry.key)) {
        return entry.key;
      }
    }

    // 5. 双向包含匹配（别名）
    for (final entry in aliasMapping.entries) {
      if (entry.value.isEmpty) continue;
      if (entry.key.contains(input) || input.contains(entry.key)) {
        if (schoolMajorWhitelist.containsKey(entry.value)) return entry.value;
      }
    }

    // 6. 清洗后模糊包含
    for (final entry in schoolMajorWhitelist.entries) {
      if (entry.key.contains(cleaned) || cleaned.contains(entry.key)) {
        return entry.key;
      }
    }

    return null;
  }

  static Map<String, List<String>> process(
    List<String> rawMajors,
    List<String> detectedCategories,
  ) {
    final result = <String, Set<String>>{};
    final processed = <String>{};

    // 步骤1：处理"xx类"批量复制
    for (final cat in detectedCategories) {
      final standardCat = enterpriseCategoryMapping[cat];
      if (standardCat != null && standardCategories.containsKey(standardCat)) {
        final subMap = standardCategories[standardCat]!;
        for (final entry in subMap.entries) {
          final prefix = entry.key;
          for (final major in entry.value) {
            if (schoolMajorWhitelist.containsKey(major)) {
              result.putIfAbsent(prefix, () => <String>{});
              result[prefix]!.add(major);
            }
          }
        }
        for (final raw in rawMajors) {
          if (raw.contains(cat.replaceAll('类', '')) || cat.contains(raw)) {
            processed.add(raw);
          }
        }
      }
    }

    // 步骤2：逐个处理剩余专业
    for (final raw in rawMajors) {
      if (processed.contains(raw)) continue;

      final matchedMajor = _fuzzyFindMajor(raw);
      if (matchedMajor != null) {
        final prefix = schoolMajorWhitelist[matchedMajor]!;
        result.putIfAbsent(prefix, () => <String>{});
        result[prefix]!.add(matchedMajor);
      }
    }

    final sortedResult = <String, List<String>>{};
    for (final key in result.keys.toList()..sort()) {
      final list = result[key]!.toList()..sort();
      sortedResult[key] = list;
    }
    return sortedResult;
  }
}

// ==================== 模板生成器 ====================
class TemplateGenerator {
  static String generate({
    required String company,
    required String url,
    required String date,
    required String time,
    required String location,
    required Map<String, List<String>> majorMap,
  }) {
    final sb = StringBuffer();
    sb.writeln('叮咚~有一份就业信息来啦🕊️');
    sb.writeln();
    sb.writeln(company);
    sb.writeln(url);
    sb.writeln();
    sb.writeln('1、宣讲时间：$date');
    sb.writeln(time);
    sb.writeln('2、宣讲地点：$location');
    sb.writeln('3、需求专业：');

    for (final key in majorMap.keys.toList()..sort()) {
      final list = majorMap[key]!;
      if (list.isNotEmpty) {
        sb.writeln('$key：${list.join('、')}');
      }
    }

    sb.writeln();
    sb.writeln('📝小提示：');
    sb.writeln('记好时间与地点，带上简历与自信。');
    sb.writeln('积极自荐，从容面试。');
    sb.writeln('让我们一起加油，开启属于你的人生新篇章！');

    return sb.toString();
  }
}

// ==================== UI ====================
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _urlCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  final _companyCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  final _timeCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _outputCtrl = TextEditingController();

  List<ExtractedMajor> _editableMajors = [];

  void _parseContent() {
    final text = _contentCtrl.text;
    if (text.isEmpty) return;

    String plain = text;
    if (text.contains('<html') ||
        text.contains('<div') ||
        text.contains('<table') ||
        text.contains('<')) {
      try {
        final doc = parse(text);
        plain = doc.body?.text ?? text;
      } catch (_) {}
    }

    final company = WebParser.extractCompany(text) ?? '';
    final date = WebParser.extractDate(plain) ?? '';
    final time = WebParser.extractTimeRange(plain) ?? '';
    final location = WebParser.extractLocation(plain) ?? '';
    final rawMajors = WebParser.extractRawMajors(plain);
    final categories = WebParser.detectCategories(plain);

    final processed = FilterEngine.process(rawMajors, categories);

    setState(() {
      _companyCtrl.text = company;
      _dateCtrl.text = date;
      _timeCtrl.text = time;
      _locationCtrl.text = location;

      _editableMajors.clear();
      for (final entry in processed.entries) {
        for (final major in entry.value) {
          _editableMajors.add(ExtractedMajor(name: major, college: entry.key));
        }
      }
    });
  }

  void _generate() {
    if (_editableMajors.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('专业列表为空，请先粘贴内容解析')),
      );
      return;
    }

    final map = <String, List<String>>{};
    for (final m in _editableMajors) {
      if (!m.included) continue;
      map.putIfAbsent(m.college, () => []);
      if (!map[m.college]!.contains(m.name)) {
        map[m.college]!.add(m.name);
      }
    }

    final text = TemplateGenerator.generate(
      company: _companyCtrl.text.trim(),
      url: _urlCtrl.text.trim(),
      date: _dateCtrl.text.trim(),
      time: _timeCtrl.text.trim(),
      location: _locationCtrl.text.trim(),
      majorMap: map,
    );
    setState(() => _outputCtrl.text = text);
  }

  void _copyOutput() {
    if (_outputCtrl.text.isEmpty) return;
    Clipboard.setData(ClipboardData(text: _outputCtrl.text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('已复制到剪贴板')),
    );
  }

  void _addMajor() {
    final nameCtrl = TextEditingController();
    final collegeCtrl = TextEditingController(text: '电气');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('手动添加专业'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(hintText: '专业名称'),
                autofocus: true),
            const SizedBox(height: 8),
            TextField(
                controller: collegeCtrl,
                decoration: const InputDecoration(hintText: '学院前缀（如电气、土建）')),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
          TextButton(
            onPressed: () {
              final name = nameCtrl.text.trim();
              final college = collegeCtrl.text.trim();
              if (name.isNotEmpty && college.isNotEmpty) {
                setState(() => _editableMajors
                    .add(ExtractedMajor(name: name, college: college)));
              }
              Navigator.pop(ctx);
            },
            child: const Text('添加'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('三峡大学就业信息筛选'),
        centerTitle: true,
        actions: [
          IconButton(
              icon: const Icon(Icons.copy),
              tooltip: '复制结果',
              onPressed: _copyOutput),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _urlCtrl,
                      decoration: const InputDecoration(
                        labelText: '就业网链接（用于生成模板）',
                        hintText: 'https://ctgu.91wllm.cn/teachin/view/id/xxxx',
                        prefixIcon: Icon(Icons.link),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _contentCtrl,
                      maxLines: 6,
                      decoration: const InputDecoration(
                        labelText: '粘贴网页内容（Ctrl+A 全选后复制）',
                        hintText: '支持 HTML 或纯文本',
                        alignLabelWithHint: true,
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _parseContent,
                        icon: const Icon(Icons.auto_awesome),
                        label: const Text('解析文本'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('基本信息',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    TextField(
                        controller: _companyCtrl,
                        decoration: const InputDecoration(labelText: '公司名')),
                    TextField(
                        controller: _dateCtrl,
                        decoration: const InputDecoration(labelText: '宣讲日期')),
                    TextField(
                        controller: _timeCtrl,
                        decoration: const InputDecoration(labelText: '具体时间')),
                    TextField(
                        controller: _locationCtrl,
                        decoration: const InputDecoration(labelText: '宣讲地点')),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('专业列表',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    if (_editableMajors.isEmpty)
                      const Center(
                          child: Padding(
                              padding: EdgeInsets.all(16),
                              child: Text('暂无专业，请粘贴网页内容后点击解析'))),
                    ..._editableMajors.asMap().entries.map((e) {
                      final idx = e.key;
                      final m = e.value;
                      return ListTile(
                        dense: true,
                        leading: Chip(
                          label: Text(m.college,
                              style: const TextStyle(fontSize: 11)),
                          backgroundColor: Colors.blue.shade50,
                          padding: EdgeInsets.zero,
                        ),
                        title: Text(
                          m.name,
                          style: TextStyle(
                            fontSize: 13,
                            decoration:
                                m.included ? null : TextDecoration.lineThrough,
                            color: m.included ? null : Colors.grey,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(
                                  m.included
                                      ? Icons.check_box
                                      : Icons.check_box_outline_blank,
                                  size: 20),
                              onPressed: () =>
                                  setState(() => m.included = !m.included),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline,
                                  color: Colors.red, size: 20),
                              onPressed: () =>
                                  setState(() => _editableMajors.removeAt(idx)),
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: _addMajor,
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('手动添加'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _generate,
              icon: const Icon(Icons.article_outlined),
              label: const Text('生成模板'),
              style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14)),
            ),
            const SizedBox(height: 12),
            // 输出结果（你已有的代码）
            Card(
              color: Colors.grey.shade50,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('生成结果',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        TextButton.icon(
                          onPressed: _copyOutput,
                          icon: const Icon(Icons.copy, size: 18),
                          label: const Text('复制'),
                        ),
                      ],
                    ),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: SelectableText(
                        _outputCtrl.text.isEmpty
                            ? '（点击"生成模板"后显示）'
                            : _outputCtrl.text,
                        style: const TextStyle(
                            fontFamily: 'monospace', fontSize: 13, height: 1.5),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ← 在这里插入版权信息（Column 最后一个子元素之前）
            const SizedBox(height: 20),
            Center(
              child: Text(
                '© 2026 ChangleLiu. All rights reserved.',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                ),
              ),
            ),
          ], // ← 这是 Column 的 children 结束
        ),
      ),
    );
  }
}
