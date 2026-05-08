const express = require('express');
const db = require('../db');
const { authUser, ok, fail } = require('../middleware');

const router = express.Router();

router.post('/sessions', authUser, (req, res) => {
  const { exam_id, count = 5 } = req.body || {};
  let qs;
  if (exam_id) {
    qs = db.prepare('SELECT * FROM questions WHERE exam_id = ? ORDER BY RANDOM() LIMIT ?').all(Number(exam_id), Number(count));
  } else {
    qs = db.prepare('SELECT * FROM questions ORDER BY RANDOM() LIMIT ?').all(Number(count));
  }
  if (qs.length === 0) return fail(res, 4040, '出題できる問題がありません');

  const r = db.prepare('INSERT INTO practice_sessions(user_id, exam_id, total, question_ids) VALUES(?,?,?,?)')
    .run(req.user.uid, exam_id || null, qs.length, JSON.stringify(qs.map(q=>q.id)));

  const questions = qs.map(q => ({
    id: q.id,
    type: q.type,
    stem: q.stem,
    options: JSON.parse(q.options),
    score: 1
  }));
  ok(res, { session_id: r.lastInsertRowid, questions, time_limit: 600 });
});

router.post('/sessions/:id/submit', authUser, (req, res) => {
  const sessionId = Number(req.params.id);
  const session = db.prepare('SELECT * FROM practice_sessions WHERE id = ? AND user_id = ?').get(sessionId, req.user.uid);
  if (!session) return fail(res, 4040, 'セッション不在');
  if (session.status === 'done') return fail(res, 4090, '提出済み');

  const answers = req.body.answers || [];
  const insAns = db.prepare('INSERT INTO answer_records(session_id,user_id,question_id,user_answer,is_correct,time_spent_sec) VALUES(?,?,?,?,?,?)');

  let correct = 0;
  const results = answers.map(a => {
    const q = db.prepare('SELECT * FROM questions WHERE id = ?').get(a.question_id);
    if (!q) return null;
    const expected = JSON.parse(q.answer).slice().sort();
    const actual = (a.user_answer || []).slice().sort();
    const isCorrect = JSON.stringify(expected) === JSON.stringify(actual);
    if (isCorrect) correct += 1;
    insAns.run(sessionId, req.user.uid, q.id, JSON.stringify(a.user_answer || []), isCorrect ? 1 : 0, a.time_spent_sec || 0);
    return {
      question_id: q.id,
      is_correct: isCorrect,
      correct_answer: JSON.parse(q.answer),
      user_answer: a.user_answer,
      explanation: q.explanation,
      stem: q.stem
    };
  }).filter(Boolean);

  db.prepare('UPDATE practice_sessions SET correct=?, status=?, finished_at=CURRENT_TIMESTAMP, duration_sec=? WHERE id=?')
    .run(correct, 'done', req.body.duration_sec || 0, sessionId);

  ok(res, {
    session_id: sessionId,
    total: results.length,
    correct,
    wrong: results.length - correct,
    score: correct,
    results
  });
});

router.get('/sessions', authUser, (req, res) => {
  const list = db.prepare(`SELECT id, exam_id, total, correct, status, created_at, finished_at
                           FROM practice_sessions WHERE user_id = ?
                           ORDER BY id DESC LIMIT 50`).all(req.user.uid);
  ok(res, { list });
});

router.get('/sessions/:id', authUser, (req, res) => {
  const s = db.prepare('SELECT * FROM practice_sessions WHERE id = ? AND user_id = ?').get(Number(req.params.id), req.user.uid);
  if (!s) return fail(res, 4040, 'not found');
  const records = db.prepare('SELECT * FROM answer_records WHERE session_id = ?').all(s.id);
  const results = records.map(r => {
    const q = db.prepare('SELECT * FROM questions WHERE id = ?').get(r.question_id);
    return q ? {
      question_id: r.question_id,
      stem: q.stem,
      options: JSON.parse(q.options),
      user_answer: JSON.parse(r.user_answer || '[]'),
      correct_answer: JSON.parse(q.answer),
      is_correct: !!r.is_correct,
      explanation: q.explanation
    } : null;
  }).filter(Boolean);
  ok(res, { ...s, results });
});

module.exports = router;
