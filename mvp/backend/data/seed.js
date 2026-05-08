const db = require('../db');

console.log('Seeding...');

const reset = db.transaction(() => {
  db.prepare('DELETE FROM admin_users').run();
  db.prepare('DELETE FROM membership_plans').run();
  db.prepare('DELETE FROM exam_schedules').run();
  db.prepare('DELETE FROM questions').run();
  db.prepare('DELETE FROM exams').run();
  db.prepare('DELETE FROM exam_categories').run();
  db.prepare('DELETE FROM users').run();

  const insCat = db.prepare('INSERT INTO exam_categories(id,name,sort_order) VALUES(?,?,?)');
  [
    [1, '国考', 1],
    [2, '省考', 2],
    [3, '事業単位', 3],
    [4, '教師', 4],
    [5, '医療', 5]
  ].forEach(r => insCat.run(...r));

  const insExam = db.prepare(`INSERT INTO exams(id,category_id,title,year,status,summary,content,follow_count,is_member_only,published)
                              VALUES(?,?,?,?,?,?,?,?,?,1)`);
  const exams = [
    [1, 1, '2026年度 中央機関公務員試験', 2026, 2, '招聘人数約3.97万人。前年比5%増。',
      '<h3>試験概要</h3><p>国家公務員局による中央国家機関および直属機構公務員の募集試験。</p><h3>試験科目</h3><ul><li>行政職業能力検定</li><li>申論</li></ul>', 12480, 0],
    [2, 2, '2026年度 広東省公務員試験', 2026, 2, '広東省全21地市、合計1.2万人を招聘。',
      '<p>広東省全省統一試験。深圳・広州を含む21地市で実施。</p>', 8520, 1],
    [3, 3, '2026年度 上海市事業単位招聘', 2026, 1, '市直属事業単位180余り、招聘総数3000人。',
      '<p>上海市直属の事業単位による統一招聘。</p>', 3210, 0],
    [4, 4, '2026年度 江蘇省特崗教師招聘', 2026, 1, '小学・中学教師、合計5000名。',
      '<p>農村特崗教師計画。</p>', 2150, 0],
    [5, 5, '2026年度 全国医療衛生招聘', 2026, 1, '三甲病院を含む医療機関の統一招聘。',
      '<p>看護師・医師・技師等の試験。</p>', 1840, 1],
    [6, 1, '2025年度 中央機関公務員試験', 2025, 4, '招聘3.79万人、応募者約260万人。',
      '<p>2025年度（過年度参考用）。</p>', 0, 0]
  ];
  exams.forEach(r => insExam.run(...r));

  const insSch = db.prepare('INSERT INTO exam_schedules(exam_id,event_type,event_title,start_at,sort_order) VALUES(?,?,?,?,?)');
  const schedules = {
    1: [
      ['announcement', '公告発表', '2025-10-14 10:00', 1],
      ['apply_start',  '報名開始', '2025-10-15 08:00', 2],
      ['apply_end',    '報名締切', '2025-10-24 18:00', 3],
      ['exam_date',    '筆記試験', '2025-11-30 09:00', 4],
      ['result_date',  '成績発表', '2026-01-15 10:00', 5]
    ],
    2: [
      ['announcement', '公告発表', '2026-01-20 09:00', 1],
      ['apply_start',  '報名開始', '2026-02-01 09:00', 2],
      ['apply_end',    '報名締切', '2026-02-08 17:00', 3],
      ['exam_date',    '筆記試験', '2026-03-15 09:00', 4]
    ],
    3: [
      ['announcement', '公告発表', '2026-04-01 09:00', 1],
      ['apply_start',  '報名開始', '2026-04-10 09:00', 2],
      ['apply_end',    '報名締切', '2026-04-20 17:00', 3],
      ['exam_date',    '筆記試験', '2026-05-25 09:00', 4]
    ],
    4: [
      ['announcement', '公告発表', '2026-04-15 09:00', 1],
      ['apply_start',  '報名開始', '2026-05-01 09:00', 2],
      ['apply_end',    '報名締切', '2026-05-15 17:00', 3],
      ['exam_date',    '筆記試験', '2026-06-20 09:00', 4]
    ],
    5: [
      ['announcement', '公告発表', '2026-05-10 09:00', 1],
      ['apply_start',  '報名開始', '2026-05-20 09:00', 2],
      ['exam_date',    '筆記試験', '2026-07-05 09:00', 3]
    ]
  };
  Object.entries(schedules).forEach(([eid, list]) => list.forEach(r => insSch.run(eid, ...r)));

  const insQ = db.prepare('INSERT INTO questions(id,exam_id,type,stem,options,answer,explanation,difficulty) VALUES(?,?,?,?,?,?,?,?)');
  const Qs = [
    [1, 1, 'single',
     '下列各句中、加点成语使用恰当的一句是:',
     JSON.stringify([
       { key: 'A', content: '他做事一向粗心、文不加点。' },
       { key: 'B', content: '老师讲课信手拈来、引人入胜。' },
       { key: 'C', content: '这道题对他来说易如反掌。' },
       { key: 'D', content: '他对这件事不以为然、令人惊讶。' }
     ]),
     JSON.stringify(['B']),
     '「信手拈来」は文章を書く際に自由に語句を選ぶ意味で、B項が最適。',
     2],
    [2, 1, 'single',
     '某班共有学生50人、男生比女生多10人。男女各何人?',
     JSON.stringify([
       { key: 'A', content: '男30、女20' },
       { key: 'B', content: '男25、女25' },
       { key: 'C', content: '男35、女15' },
       { key: 'D', content: '男28、女22' }
     ]),
     JSON.stringify(['A']),
     '男+女=50, 男-女=10, 男=30, 女=20',
     1],
    [3, 1, 'single',
     '中華人民共和国の現行憲法が制定された年は?',
     JSON.stringify([
       { key: 'A', content: '1954年' },
       { key: 'B', content: '1975年' },
       { key: 'C', content: '1982年' },
       { key: 'D', content: '1999年' }
     ]),
     JSON.stringify(['C']),
     '現行憲法は1982年12月4日に第五届全国人大第五次会議で採択された。',
     1],
    [4, 1, 'single',
     '2025年某地区GDPは2000億元、同比成長8%。前年GDPは約何億元?',
     JSON.stringify([
       { key: 'A', content: '1840億元' },
       { key: 'B', content: '1852億元' },
       { key: 'C', content: '1860億元' },
       { key: 'D', content: '1880億元' }
     ]),
     JSON.stringify(['B']),
     '2000 ÷ 1.08 ≈ 1851.85億元',
     2],
    [5, 1, 'single',
     '下列のうち行政行為に該当するものは?',
     JSON.stringify([
       { key: 'A', content: '行政許可' },
       { key: 'B', content: '商品売買契約' },
       { key: 'C', content: '結婚登記' },
       { key: 'D', content: '遺言作成' }
     ]),
     JSON.stringify(['A']),
     'B/C/Dは民事行為。Aは典型的な行政行為。',
     1],
    [6, 2, 'single',
     '広東省の省都は次のうちどれか?',
     JSON.stringify([
       { key: 'A', content: '深圳' },
       { key: 'B', content: '広州' },
       { key: 'C', content: '東莞' },
       { key: 'D', content: '仏山' }
     ]),
     JSON.stringify(['B']),
     '広東省の省都は広州市。',
     1],
    [7, 2, 'judge',
     '深圳市は副省級都市である。○か×か。',
     JSON.stringify([
       { key: 'A', content: '○' },
       { key: 'B', content: '×' }
     ]),
     JSON.stringify(['A']),
     '深圳は副省級都市の一つ。',
     1],
    [8, 3, 'multi',
     '上海市の中心市区に該当するのはどれか（複数選択）',
     JSON.stringify([
       { key: 'A', content: '黄浦区' },
       { key: 'B', content: '徐匯区' },
       { key: 'C', content: '崇明区' },
       { key: 'D', content: '静安区' }
     ]),
     JSON.stringify(['A','B','D']),
     '崇明区は郊区。他は中心市区に該当。',
     2]
  ];
  Qs.forEach(r => insQ.run(...r));

  const insPlan = db.prepare('INSERT INTO membership_plans(code,name,duration_days,price_cents,original_price_cents,benefits,active,sort_order) VALUES(?,?,?,?,?,?,1,?)');
  insPlan.run('monthly',   '月会員',   30,  1900,  2900, JSON.stringify(['全題庫','模試','错题本']), 1);
  insPlan.run('quarterly', '季度会員', 90,  4900,  8700, JSON.stringify(['全題庫','模試','错题本','専属客服']), 2);
  insPlan.run('yearly',    '年会員',   365, 14900, 22800, JSON.stringify(['全題庫','模試','错题本','専属客服','年度報告']), 3);

  const insAdmin = db.prepare('INSERT INTO admin_users(username,password,display_name,role) VALUES(?,?,?,?)');
  insAdmin.run('admin',  'admin123',  '管理者',  'admin');
  insAdmin.run('editor', 'editor123', '編集者A', 'editor');

  const insUser = db.prepare('INSERT INTO users(id,openid,nickname,phone) VALUES(?,?,?,?)');
  insUser.run(1, 'demo-openid-001', 'デモユーザー', '13800000000');
});

reset();
console.log('Seeded successfully.');
console.log('Admin login: admin / admin123');
process.exit(0);
