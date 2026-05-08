const { request } = require('../../utils/request.js');

Page({
  data: {
    examId: null,
    exam: null,
    schedules: [],
    tab: 'info'
  },
  onLoad(opts) {
    const id = Number(opts.id);
    this.setData({ examId: id });
    this.load();
  },
  async load() {
    try {
      const exam = await request('/exams/' + this.data.examId);
      this.setData({ exam });
    } catch (e) {}
    try {
      const sch = await request('/exams/' + this.data.examId + '/schedules');
      this.setData({ schedules: sch.list });
    } catch (e) {}
  },
  setTab(e) {
    this.setData({ tab: e.currentTarget.dataset.tab });
  },
  async toggleFollow() {
    const { exam } = this.data;
    if (exam.is_followed) {
      await request('/exams/' + exam.id + '/follow', { method: 'DELETE' });
      this.setData({ 'exam.is_followed': false, 'exam.follow_count': exam.follow_count - 1 });
      wx.showToast({ title: 'フォロー解除' });
    } else {
      await request('/exams/' + exam.id + '/follow', { method: 'POST' });
      this.setData({ 'exam.is_followed': true, 'exam.follow_count': exam.follow_count + 1 });
      wx.showToast({ title: 'フォローしました' });
    }
  },
  goPractice() {
    wx.switchTab({ url: '/pages/practice/practice' });
  }
});
