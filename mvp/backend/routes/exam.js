const express = require('express');
const db = require('../db');
const { authUser, ok, fail } = require('../middleware');

const router = express.Router();

router.get('/categories', (_req, res) => {
  const list = db.prepare('SELECT * FROM exam_categories ORDER BY sort_order').all();
  ok(res, { list });
});

router.get('/', (req, res) => {
  const { category_id, keyword, status } = req.query;
  let sql = 'SELECT * FROM exams WHERE published = 1';
  const args = [];
  if (category_id) { sql += ' AND category_id = ?'; args.push(Number(category_id)); }
  if (status)      { sql += ' AND status = ?';      args.push(Number(status)); }
  if (keyword)     { sql += ' AND (title LIKE ? OR summary LIKE ?)'; args.push('%'+keyword+'%','%'+keyword+'%'); }
  sql += ' ORDER BY id DESC';
  let list = db.prepare(sql).all(...args);

  // is_followed (auth任意)
  const auth = req.headers.authorization || '';
  const { verify } = require('../middleware');
  const payload = verify(auth.replace(/^Bearer\s+/i, ''));
  if (payload && payload.kind === 'user') {
    const followed = db.prepare('SELECT exam_id FROM user_follows WHERE user_id = ?').all(payload.uid).map(r=>r.exam_id);
    list = list.map(e => ({ ...e, is_followed: followed.includes(e.id) }));
  } else {
    list = list.map(e => ({ ...e, is_followed: false }));
  }
  ok(res, { list, total: list.length });
});

router.get('/:id', (req, res) => {
  const exam = db.prepare('SELECT * FROM exams WHERE id = ?').get(Number(req.params.id));
  if (!exam) return fail(res, 4004, 'not found');
  const cat = db.prepare('SELECT * FROM exam_categories WHERE id = ?').get(exam.category_id);

  const auth = req.headers.authorization || '';
  const { verify } = require('../middleware');
  const payload = verify(auth.replace(/^Bearer\s+/i, ''));
  let is_followed = false;
  if (payload && payload.kind === 'user') {
    is_followed = !!db.prepare('SELECT 1 FROM user_follows WHERE user_id=? AND exam_id=?').get(payload.uid, exam.id);
  }
  ok(res, { ...exam, category: cat || null, is_followed });
});

router.get('/:id/schedules', (req, res) => {
  const list = db.prepare('SELECT * FROM exam_schedules WHERE exam_id = ? ORDER BY sort_order').all(Number(req.params.id));
  ok(res, { list });
});

router.post('/:id/follow', authUser, (req, res) => {
  const examId = Number(req.params.id);
  db.prepare('INSERT OR IGNORE INTO user_follows(user_id, exam_id) VALUES(?, ?)').run(req.user.uid, examId);
  db.prepare('UPDATE exams SET follow_count = follow_count + 1 WHERE id = ?').run(examId);
  ok(res, { followed: true });
});

router.delete('/:id/follow', authUser, (req, res) => {
  const examId = Number(req.params.id);
  const r = db.prepare('DELETE FROM user_follows WHERE user_id=? AND exam_id=?').run(req.user.uid, examId);
  if (r.changes > 0) db.prepare('UPDATE exams SET follow_count = MAX(0, follow_count - 1) WHERE id = ?').run(examId);
  ok(res, { followed: false });
});

module.exports = router;
