const express = require('express');
const db = require('../db');
const { sign, ok, fail } = require('../middleware');

const router = express.Router();

// 微信ログイン (デモ: 任意のcodeで固定openidを返す)
router.post('/wechat/login', (req, res) => {
  const code = req.body.code || 'demo-code';
  const openid = 'demo-openid-' + (code.slice(0, 8) || '001');

  let user = db.prepare('SELECT * FROM users WHERE openid = ?').get(openid);
  if (!user) {
    const r = db.prepare('INSERT INTO users(openid, nickname) VALUES(?, ?)').run(openid, 'ユーザー' + Date.now());
    user = db.prepare('SELECT * FROM users WHERE id = ?').get(r.lastInsertRowid);
  }

  const access_token = sign({ kind: 'user', uid: user.id, openid });
  ok(res, {
    access_token,
    expires_in: 7 * 86400,
    user: { id: user.id, nickname: user.nickname, avatar_url: user.avatar_url || '' },
    need_phone_bind: !user.phone
  });
});

// 携帯番号バインド
router.post('/bind-phone', (req, res) => {
  const phone = req.body.phone;
  const auth = req.headers.authorization || '';
  const { verify } = require('../middleware');
  const payload = verify(auth.replace(/^Bearer\s+/i, ''));
  if (!payload) return fail(res, 4001, 'unauthorized');
  if (!phone || !/^1\d{10}$/.test(phone)) return fail(res, 4002, '携帯番号の形式が不正');
  db.prepare('UPDATE users SET phone = ? WHERE id = ?').run(phone, payload.uid);
  ok(res, { phone });
});

// Admin login
router.post('/admin/login', (req, res) => {
  const { username, password } = req.body || {};
  const u = db.prepare('SELECT * FROM admin_users WHERE username = ? AND password = ?').get(username, password);
  if (!u) return fail(res, 4003, 'ユーザー名またはパスワードが違います');
  const token = sign({ kind: 'admin', aid: u.id, role: u.role, username: u.username });
  ok(res, {
    access_token: token,
    expires_in: 7 * 86400,
    admin: { id: u.id, username: u.username, display_name: u.display_name, role: u.role }
  });
});

module.exports = router;
