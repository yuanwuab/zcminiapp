const express = require('express');
const db = require('../db');
const { authUser, ok } = require('../middleware');

const router = express.Router();

router.get('/me', authUser, (req, res) => {
  const u = db.prepare('SELECT id, nickname, avatar_url, phone, openid FROM users WHERE id = ?').get(req.user.uid);
  const m = db.prepare("SELECT * FROM memberships WHERE user_id=? AND status='active' AND end_at > CURRENT_TIMESTAMP ORDER BY end_at DESC LIMIT 1").get(req.user.uid);
  ok(res, { ...u, phone_bound: !!u.phone, membership: m ? { active: true, plan: m.plan_code, end_at: m.end_at } : { active: false } });
});

router.get('/me/summary', authUser, (req, res) => {
  const followCount = db.prepare('SELECT COUNT(*) c FROM user_follows WHERE user_id = ?').get(req.user.uid).c;
  const favoriteCount = db.prepare('SELECT COUNT(*) c FROM user_favorites WHERE user_id = ?').get(req.user.uid).c;
  const ans = db.prepare('SELECT COUNT(*) total, SUM(is_correct) correct FROM answer_records WHERE user_id = ?').get(req.user.uid);
  const totalAns = ans.total || 0;
  const correct = ans.correct || 0;
  const todayAns = db.prepare("SELECT COUNT(*) c FROM answer_records WHERE user_id=? AND DATE(created_at)=DATE('now')").get(req.user.uid).c;
  const lastSession = db.prepare("SELECT created_at FROM practice_sessions WHERE user_id=? AND status='done' ORDER BY id DESC LIMIT 1").get(req.user.uid);
  ok(res, {
    follow_exam_count: followCount,
    favorite_count: favoriteCount,
    total_answered: totalAns,
    correct_rate: totalAns > 0 ? correct / totalAns : 0,
    today_answered: todayAns,
    streak_days: lastSession ? 1 : 0,
    last_session_at: lastSession ? lastSession.created_at : null
  });
});

router.get('/me/follows', authUser, (req, res) => {
  const list = db.prepare(`SELECT e.* FROM exams e
                           JOIN user_follows f ON f.exam_id = e.id
                           WHERE f.user_id = ? AND e.published = 1
                           ORDER BY f.created_at DESC`).all(req.user.uid);
  ok(res, { list });
});

module.exports = router;
