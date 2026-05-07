const { request } = require('../../utils/request.js');

Page({
  data: {
    categories: [],
    selectedCat: 1,
    summary: { follow_exam_count: 0, total_answered: 0, correct_rate: 0, streak_days: 0 },
    correctRatePercent: 0,
    membership: { active: false }
  },
  onShow() {
    this.loadAll();
  },
  async loadAll() {
    try {
      const cats = await request('/exams/categories');
      this.setData({ categories: cats.list });
    } catch (e) {}
    try {
      const summary = await request('/users/me/summary');
      this.setData({
        summary,
        correctRatePercent: Math.round((summary.correct_rate || 0) * 100)
      });
    } catch (e) {}
    try {
      const me = await request('/users/me');
      this.setData({ membership: me.membership || { active: false } });
    } catch (e) {}
  },
  selectCat(e) {
    this.setData({ selectedCat: e.currentTarget.dataset.id });
  },
  goExamList() {
    wx.switchTab({
      url: '/pages/exam-list/exam-list',
      success: () => {
        const page = getCurrentPages().find(p => p.route && p.route.includes('exam-list'));
        if (page && page.setCategory) page.setCategory(this.data.selectedCat);
      }
    });
    wx.setStorageSync('selectedCat', this.data.selectedCat);
  },
  goPlans() {
    wx.showModal({
      title: '会員プラン (デモ)',
      content: '月会員 ¥19 / 季度 ¥49 / 年 ¥149\n\nデモ環境では実際の決済は行われません。\n「VIP付与」を押すと会員特典をシミュレートします。',
      confirmText: 'VIP付与',
      success: (r) => {
        if (r.confirm) {
          request('/demo/mock-payment-success', { method: 'POST' }).then(() => {
            wx.showToast({ title: 'VIP特典を付与しました' });
            this.loadAll();
          });
        }
      }
    });
  }
});
