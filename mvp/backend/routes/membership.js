const express = require('express');
const db = require('../db');
const { authUser, ok, fail } = require('../middleware');

const router = express.Router();

router.get('/plans', (_req, res) => {
  const list = db.prepare('SELECT * FROM membership_plans WHERE active = 1 ORDER BY sort_order').all()
    .map(p => ({ ...p, benefits: JSON.parse(p.benefits || '[]') }));
  ok(res, { list });
});

router.get('/me', authUser, (req, res) => {
  const m = db.prepare("SELECT * FROM memberships WHERE user_id=? AND status='active' AND end_at > CURRENT_TIMESTAMP ORDER BY end_at DESC LIMIT 1").get(req.user.uid);
  ok(res, { active: !!m, membership: m || null });
});

// 注文作成 (デモ: 直接paid扱いにする mock-success エンドポイント別途)
router.post('/orders', authUser, (req, res) => {
  const plan = db.prepare('SELECT * FROM membership_plans WHERE id = ?').get(Number(req.body.plan_id));
  if (!plan) return fail(res, 4040, 'plan not found');
  const orderNo = 'O' + Date.now() + Math.floor(Math.random() * 1000);
  db.prepare('INSERT INTO orders(order_no, user_id, plan_id, amount_cents, status) VALUES(?,?,?,?,?)')
    .run(orderNo, req.user.uid, plan.id, plan.price_cents, 'pending');
  ok(res, {
    order_no: orderNo,
    plan_id: plan.id,
    amount_cents: plan.price_cents,
    pay_channel: 'wechat_pay',
    wechat_pay_params: {
      timeStamp: String(Math.floor(Date.now() / 1000)),
      nonceStr: 'demoNonce',
      package: 'prepay_id=demo_' + orderNo,
      signType: 'RSA',
      paySign: 'demoSig'
    },
    note: 'MVPデモ環境では実決済は行いません。/api/v1/orders/:order_no/mock-pay-success を呼んでください。'
  });
});

router.post('/orders/:order_no/mock-pay-success', authUser, (req, res) => {
  const order = db.prepare('SELECT * FROM orders WHERE order_no = ? AND user_id = ?').get(req.params.order_no, req.user.uid);
  if (!order) return fail(res, 4040, 'order not found');
  if (order.status === 'paid') return fail(res, 4090, '既に支払い済み');
  const plan = db.prepare('SELECT * FROM membership_plans WHERE id = ?').get(order.plan_id);
  if (!plan) return fail(res, 5000, 'plan missing');

  const startAt = new Date();
  const endAt = new Date(startAt.getTime() + plan.duration_days * 86400 * 1000);
  const fmt = d => d.toISOString().slice(0,19).replace('T',' ');

  db.prepare('UPDATE orders SET status=?, paid_at=CURRENT_TIMESTAMP WHERE id=?').run('paid', order.id);
  db.prepare("INSERT INTO memberships(user_id, plan_code, start_at, end_at, status) VALUES(?,?,?,?,'active')")
    .run(req.user.uid, plan.code, fmt(startAt), fmt(endAt));
  ok(res, { granted: true, plan: plan.code, end_at: fmt(endAt) });
});

module.exports = router;
