const { request } = require('../../utils/request.js');

Page({
  data: {
    user: { nickname: '', membership: { active: false } },
    summary: { follow_exam_count: 0, total_answered: 0, today_answered: 0, correct_rate: 0 },
    correctRatePercent: 0,
    follows: []
  },
  onShow() { this.load(); },
  async load() {
    try { const u = await request('/users/me'); this.setData({ user: u }); } catch(e){}
    try {
      const s = await request('/users/me/summary');
      this.setData({ summary: s, correctRatePercent: Math.round((s.correct_rate || 0) * 100) });
    } catch(e){}
    try { const f = await request('/users/me/follows'); this.setData({ follows: f.list }); } catch(e){}
  },
  goPlans()   { wx.navigateTo({ url: '/pages/plans/plans' }); },
  goHistory() { wx.navigateTo({ url: '/pages/history/history' }); },
  goFollows() { wx.switchTab({ url: '/pages/exam-list/exam-list' }); },
  goExam(e)   { wx.navigateTo({ url: '/pages/exam-detail/exam-detail?id=' + e.currentTarget.dataset.id }); }
});
