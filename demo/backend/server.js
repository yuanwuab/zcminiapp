const express = require('express');
const cors = require('cors');
const fs = require('fs');
const path = require('path');

const app = express();
app.use(cors());
app.use(express.json());

const data = JSON.parse(fs.readFileSync(path.join(__dirname, 'data', 'mock.json'), 'utf8'));

const ok = (res, payload) => res.json({ code: 0, message: 'ok', data: payload });
const err = (res, code, message) => res.json({ code, message, data: null });

const memberStore = { isMember: false };
const followStore = new Set();

app.use((req, _res, next) => {
  console.log(`[${new Date().toISOString()}] ${req.method} ${req.url}`);
  next();
});

app.post('/api/v1/auth/wechat/login', (_req, res) => {
  ok(res, {
    access_token: 'demo-token-12345',
    refresh_token: 'demo-refresh-12345',
    expires_in: 7200,
    user: { id: 1, nickname: 'デモユーザー', avatar_url: '' },
    need_phone_bind: false
  });
});

app.get('/api/v1/users/me', (_req, res) => {
  ok(res, {
    id: 1,
    nickname: 'デモユーザー',
    avatar_url: '',
    phone_bound: true,
    membership: memberStore.isMember
      ? { active: true, plan: 'yearly', end_at: '2027-05-04' }
      : { active: false }
  });
});

app.get('/api/v1/users/me/summary', (_req, res) => {
  ok(res, {
    follow_exam_count: followStore.size,
    favorite_count: 3,
    total_answered: 25,
    correct_rate: 0.72,
    streak_days: 1,
    today_answered: 5
  });
});

app.get('/api/v1/exams/categories', (_req, res) => {
  ok(res, { list: data.categories });
});

app.get('/api/v1/exams', (req, res) => {
  let list = data.exams.slice();
  const { category_id, keyword } = req.query;
  if (category_id) list = list.filter(e => e.category_id === Number(category_id));
  if (keyword) list = list.filter(e => e.title.includes(keyword) || (e.summary || '').includes(keyword));
  list = list.map(e => ({ ...e, is_followed: followStore.has(e.id) }));
  ok(res, { list, total: list.length, page: 1, page_size: 20 });
});

app.get('/api/v1/exams/:id', (req, res) => {
  const exam = data.exams.find(e => e.id === Number(req.params.id));
  if (!exam) return err(res, 4004, '試験が見つかりません');
  const cat = data.categories.find(c => c.id === exam.category_id);
  ok(res, {
    ...exam,
    is_followed: followStore.has(exam.id),
    category: cat || null,
    content: `<h3>試験概要</h3><p>${exam.summary}</p><h3>主な特徴</h3><ul><li>招聘規模が大きい</li><li>応募締切に注意</li></ul>`
  });
});

app.get('/api/v1/exams/:id/schedules', (req, res) => {
  const list = data.schedules[req.params.id] || [];
  ok(res, { list });
});

app.post('/api/v1/exams/:id/follow', (req, res) => {
  followStore.add(Number(req.params.id));
  ok(res, { followed: true });
});

app.delete('/api/v1/exams/:id/follow', (req, res) => {
  followStore.delete(Number(req.params.id));
  ok(res, { followed: false });
});

app.post('/api/v1/practice/sessions', (_req, res) => {
  const questions = data.questions.map(q => ({
    id: q.id,
    type: 'single',
    stem: q.stem,
    options: q.options,
    score: 1
  }));
  ok(res, {
    session_id: Date.now(),
    questions,
    time_limit: 600
  });
});

app.post('/api/v1/practice/sessions/:id/submit', (req, res) => {
  const answers = req.body.answers || [];
  let correct = 0;
  const results = answers.map(a => {
    const q = data.questions.find(qq => qq.id === a.question_id);
    if (!q) return null;
    const isCorrect = JSON.stringify(q.answer.sort()) === JSON.stringify((a.user_answer || []).sort());
    if (isCorrect) correct += 1;
    return {
      question_id: q.id,
      is_correct: isCorrect,
      correct_answer: q.answer,
      user_answer: a.user_answer,
      explanation: q.explanation
    };
  }).filter(Boolean);
  ok(res, {
    session_id: Number(req.params.id),
    total: results.length,
    correct,
    wrong: results.length - correct,
    score: correct,
    duration_sec: 120,
    results
  });
});

app.get('/api/v1/membership/plans', (_req, res) => {
  ok(res, {
    list: [
      { id: 1, code: 'monthly',   name: '月会員',   duration_days: 30,  price_cents: 1900,  original_price_cents: 2900,  benefits: ['全題庫', '模試', '错题本'] },
      { id: 2, code: 'quarterly', name: '季度会員', duration_days: 90,  price_cents: 4900,  original_price_cents: 8700,  benefits: ['全題庫', '模試', '错题本', '専属客服'] },
      { id: 3, code: 'yearly',    name: '年会員',   duration_days: 365, price_cents: 14900, original_price_cents: 22800, benefits: ['全題庫', '模試', '错题本', '専属客服', '年度報告'] }
    ]
  });
});

app.post('/api/v1/orders', (req, res) => {
  ok(res, {
    order_no: 'DEMO' + Date.now(),
    plan_id: req.body.plan_id,
    amount_cents: 14900,
    pay_channel: 'wechat_pay',
    wechat_pay_params: {
      timeStamp: String(Math.floor(Date.now() / 1000)),
      nonceStr: 'demoNonce',
      package: 'prepay_id=demo_prepay_id',
      signType: 'RSA',
      paySign: 'demoSignatureForLocalDemoOnly'
    },
    note: 'デモ環境では実際の決済は行われません。下のボタンで会員付与をシミュレートします。'
  });
});

app.post('/api/v1/demo/mock-payment-success', (_req, res) => {
  memberStore.isMember = true;
  ok(res, { granted: true, plan: 'yearly', end_at: '2027-05-04' });
});

app.post('/api/v1/demo/reset', (_req, res) => {
  memberStore.isMember = false;
  followStore.clear();
  ok(res, { reset: true });
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`\n  Demo backend: http://localhost:${PORT}`);
  console.log(`  Health check: http://localhost:${PORT}/api/v1/exams/categories\n`);
});
