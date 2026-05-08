const express = require('express');
const db = require('../db');
const { authAdmin, ok, fail } = require('../middleware');

const router = express.Router();
router.use(authAdmin);

// Dashboard
router.get('/stats', (_req, res) => {
  ok(res, {
    user_count: db.prepare('SELECT COUNT(*) c FROM users').get().c,
    exam_count: db.prepare('SELECT COUNT(*) c FROM exams').get().c,
    question_count: db.prepare('SELECT COUNT(*) c FROM questions').get().c,
    session_count: db.prepare('SELECT COUNT(*) c FROM practice_sessions').get().c,
    paid_orders: db.prepare("SELECT COUNT(*) c FROM orders WHERE status='paid'").get().c,
    revenue_cents: (db.prepare("SELECT SUM(amount_cents) s FROM orders WHERE status='paid'").get().s) || 0
  });
});

// Categories
router.get('/categories', (_req, res) => {
  ok(res, { list: db.prepare('SELECT * FROM exam_categories ORDER BY sort_order').all() });
});

router.post('/categories', (req, res) => {
  const r = db.prepare('INSERT INTO exam_categories(name, sort_order) VALUES(?,?)').run(req.body.name, req.body.sort_order || 0);
  ok(res, { id: r.lastInsertRowid });
});

router.put('/categories/:id', (req, res) => {
  db.prepare('UPDATE exam_categories SET name=?, sort_order=? WHERE id=?').run(req.body.name, req.body.sort_order || 0, Number(req.params.id));
  ok(res, {});
});

router.delete('/categories/:id', (req, res) => {
  db.prepare('DELETE FROM exam_categories WHERE id=?').run(Number(req.params.id));
  ok(res, {});
});

// Exams
router.get('/exams', (req, res) => {
  const { keyword, category_id } = req.query;
  let sql = 'SELECT e.*, c.name AS category_name FROM exams e LEFT JOIN exam_categories c ON c.id = e.category_id WHERE 1=1';
  const args = [];
  if (category_id) { sql += ' AND e.category_id = ?'; args.push(Number(category_id)); }
  if (keyword)     { sql += ' AND e.title LIKE ?';     args.push('%'+keyword+'%'); }
  sql += ' ORDER BY e.id DESC';
  ok(res, { list: db.prepare(sql).all(...args) });
});

router.get('/exams/:id', (req, res) => {
  const exam = db.prepare('SELECT * FROM exams WHERE id = ?').get(Number(req.params.id));
  if (!exam) return fail(res, 4040, 'not found');
  const schedules = db.prepare('SELECT * FROM exam_schedules WHERE exam_id = ? ORDER BY sort_order').all(exam.id);
  ok(res, { ...exam, schedules });
});

router.post('/exams', (req, res) => {
  const b = req.body;
  const r = db.prepare(`INSERT INTO exams(category_id,title,year,status,summary,content,is_member_only,published)
                        VALUES(?,?,?,?,?,?,?,?)`)
    .run(b.category_id, b.title, b.year || null, b.status || 1, b.summary || '', b.content || '', b.is_member_only ? 1 : 0, b.published ? 1 : 0);
  ok(res, { id: r.lastInsertRowid });
});

router.put('/exams/:id', (req, res) => {
  const b = req.body;
  db.prepare(`UPDATE exams SET category_id=?, title=?, year=?, status=?, summary=?, content=?, is_member_only=?, published=?, updated_at=CURRENT_TIMESTAMP WHERE id=?`)
    .run(b.category_id, b.title, b.year || null, b.status || 1, b.summary || '', b.content || '', b.is_member_only ? 1 : 0, b.published ? 1 : 0, Number(req.params.id));
  ok(res, {});
});

router.delete('/exams/:id', (req, res) => {
  db.prepare('DELETE FROM exams WHERE id = ?').run(Number(req.params.id));
  ok(res, {});
});

// Schedules
router.put('/exams/:id/schedules', (req, res) => {
  const examId = Number(req.params.id);
  const list = req.body.list || [];
  const tx = db.transaction(() => {
    db.prepare('DELETE FROM exam_schedules WHERE exam_id = ?').run(examId);
    const ins = db.prepare('INSERT INTO exam_schedules(exam_id,event_type,event_title,start_at,sort_order) VALUES(?,?,?,?,?)');
    list.forEach((s, i) => ins.run(examId, s.event_type, s.event_title, s.start_at || null, s.sort_order || i + 1));
  });
  tx();
  ok(res, {});
});

// Questions
router.get('/questions', (req, res) => {
  const { exam_id, keyword } = req.query;
  let sql = 'SELECT * FROM questions WHERE 1=1';
  const args = [];
  if (exam_id) { sql += ' AND exam_id = ?'; args.push(Number(exam_id)); }
  if (keyword) { sql += ' AND stem LIKE ?'; args.push('%'+keyword+'%'); }
  sql += ' ORDER BY id DESC LIMIT 200';
  const list = db.prepare(sql).all(...args).map(q => ({
    ...q,
    options: JSON.parse(q.options),
    answer: JSON.parse(q.answer)
  }));
  ok(res, { list });
});

router.get('/questions/:id', (req, res) => {
  const q = db.prepare('SELECT * FROM questions WHERE id = ?').get(Number(req.params.id));
  if (!q) return fail(res, 4040, 'not found');
  ok(res, { ...q, options: JSON.parse(q.options), answer: JSON.parse(q.answer) });
});

router.post('/questions', (req, res) => {
  const b = req.body;
  const r = db.prepare(`INSERT INTO questions(exam_id,type,stem,options,answer,explanation,difficulty)
                        VALUES(?,?,?,?,?,?,?)`)
    .run(b.exam_id || null, b.type || 'single', b.stem, JSON.stringify(b.options || []), JSON.stringify(b.answer || []), b.explanation || '', b.difficulty || 1);
  ok(res, { id: r.lastInsertRowid });
});

router.put('/questions/:id', (req, res) => {
  const b = req.body;
  db.prepare(`UPDATE questions SET exam_id=?, type=?, stem=?, options=?, answer=?, explanation=?, difficulty=? WHERE id=?`)
    .run(b.exam_id || null, b.type || 'single', b.stem, JSON.stringify(b.options || []), JSON.stringify(b.answer || []), b.explanation || '', b.difficulty || 1, Number(req.params.id));
  ok(res, {});
});

router.delete('/questions/:id', (req, res) => {
  db.prepare('DELETE FROM questions WHERE id = ?').run(Number(req.params.id));
  ok(res, {});
});

// Membership Plans
router.get('/plans', (_req, res) => {
  const list = db.prepare('SELECT * FROM membership_plans ORDER BY sort_order').all()
    .map(p => ({ ...p, benefits: JSON.parse(p.benefits || '[]') }));
  ok(res, { list });
});

router.put('/plans/:id', (req, res) => {
  const b = req.body;
  db.prepare(`UPDATE membership_plans SET name=?, duration_days=?, price_cents=?, original_price_cents=?, benefits=?, active=? WHERE id=?`)
    .run(b.name, b.duration_days, b.price_cents, b.original_price_cents || null, JSON.stringify(b.benefits || []), b.active ? 1 : 0, Number(req.params.id));
  ok(res, {});
});

// Users / Members
router.get('/users', (_req, res) => {
  const list = db.prepare(`SELECT u.id, u.nickname, u.openid, u.phone, u.created_at,
                           (SELECT COUNT(*) FROM practice_sessions s WHERE s.user_id=u.id) as session_count,
                           (SELECT plan_code FROM memberships m WHERE m.user_id=u.id AND m.status='active' AND m.end_at > CURRENT_TIMESTAMP ORDER BY m.end_at DESC LIMIT 1) as active_plan
                           FROM users u ORDER BY u.id DESC LIMIT 200`).all();
  ok(res, { list });
});

router.get('/orders', (_req, res) => {
  const list = db.prepare(`SELECT o.*, u.nickname FROM orders o LEFT JOIN users u ON u.id = o.user_id ORDER BY o.id DESC LIMIT 200`).all();
  ok(res, { list });
});

module.exports = router;
