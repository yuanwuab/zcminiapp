const { request } = require('../../utils/request.js');

Page({
  data: {
    stage: 'idle',
    sessionId: null,
    questions: [],
    currentIdx: 0,
    currentQuestion: null,
    userAnswers: {},
    result: null
  },
  async startSession() {
    try {
      const res = await request('/practice/sessions', { method: 'POST', data: {} });
      this.setData({
        stage: 'doing',
        sessionId: res.session_id,
        questions: res.questions,
        currentIdx: 0,
        currentQuestion: res.questions[0],
        userAnswers: {},
        result: null
      });
    } catch (e) {}
  },
  selectOption(e) {
    const key = e.currentTarget.dataset.key;
    const qid = this.data.currentQuestion.id;
    const userAnswers = { ...this.data.userAnswers };
    userAnswers[qid] = [key];
    this.setData({ userAnswers });
  },
  prevQ() {
    const idx = Math.max(0, this.data.currentIdx - 1);
    this.setData({ currentIdx: idx, currentQuestion: this.data.questions[idx] });
  },
  nextQ() {
    const idx = Math.min(this.data.questions.length - 1, this.data.currentIdx + 1);
    this.setData({ currentIdx: idx, currentQuestion: this.data.questions[idx] });
  },
  async submitAll() {
    const answers = Object.keys(this.data.userAnswers).map(qid => ({
      question_id: Number(qid),
      user_answer: this.data.userAnswers[qid],
      time_spent_sec: 30
    }));
    if (answers.length === 0) {
      wx.showToast({ title: '解答してください', icon: 'none' });
      return;
    }
    try {
      const res = await request(
        '/practice/sessions/' + this.data.sessionId + '/submit',
        { method: 'POST', data: { answers } }
      );
      this.setData({ stage: 'result', result: res });
    } catch (e) {}
  },
  reset() {
    this.setData({ stage: 'idle', result: null, userAnswers: {} });
  }
});
