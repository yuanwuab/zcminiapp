const { request } = require('../../utils/request.js');

Page({
  data: { list: [] },
  onShow() { this.load(); },
  async load() {
    try {
      const res = await request('/practice/sessions');
      const list = res.list.map(r => ({
        ...r,
        correctRate: r.total > 0 ? Math.round((r.correct || 0) * 100 / r.total) : 0
      }));
      this.setData({ list });
    } catch(e){}
  }
});
