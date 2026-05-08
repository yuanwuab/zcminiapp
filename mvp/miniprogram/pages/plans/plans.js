const { request } = require('../../utils/request.js');

Page({
  data: { plans: [], me: { active: false } },
  onShow() { this.load(); },
  async load() {
    try {
      const res = await request('/membership/plans');
      this.setData({
        plans: res.list.map(p => ({
          ...p,
          price_yuan: (p.price_cents / 100).toFixed(2),
          original_price_yuan: p.original_price_cents ? (p.original_price_cents / 100).toFixed(2) : null
        }))
      });
    } catch(e){}
    try {
      const me = await request('/membership/me');
      this.setData({ me });
    } catch(e){}
  },
  async purchase(e) {
    const planId = e.currentTarget.dataset.id;
    try {
      const order = await request('/membership/orders', { method: 'POST', data: { plan_id: planId } });
      // 本来はここで wx.requestPayment を呼ぶ。デモはmock-pay-success
      const res = await request('/membership/orders/' + order.order_no + '/mock-pay-success', { method: 'POST' });
      wx.showToast({ title: 'VIP付与完了!' });
      setTimeout(() => this.load(), 800);
    } catch(e){}
  }
});
