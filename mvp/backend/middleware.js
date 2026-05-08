const jwt = require('jsonwebtoken');
const SECRET = process.env.JWT_SECRET || 'mvp-demo-secret-do-not-use-in-prod';

function sign(payload, expiresIn = '7d') {
  return jwt.sign(payload, SECRET, { expiresIn });
}

function verify(token) {
  try { return jwt.verify(token, SECRET); } catch { return null; }
}

function authUser(req, res, next) {
  const auth = req.headers.authorization || '';
  const token = auth.replace(/^Bearer\s+/i, '');
  const payload = verify(token);
  if (!payload || payload.kind !== 'user') {
    return res.json({ code: 4001, message: 'unauthorized', data: null });
  }
  req.user = payload;
  next();
}

function authAdmin(req, res, next) {
  const auth = req.headers.authorization || '';
  const token = auth.replace(/^Bearer\s+/i, '');
  const payload = verify(token);
  if (!payload || payload.kind !== 'admin') {
    return res.json({ code: 4001, message: 'admin auth required', data: null });
  }
  req.admin = payload;
  next();
}

const ok = (res, data) => res.json({ code: 0, message: 'ok', data });
const fail = (res, code, message) => res.json({ code, message, data: null });

module.exports = { sign, verify, authUser, authAdmin, ok, fail };
