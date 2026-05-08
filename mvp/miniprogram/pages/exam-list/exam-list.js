const { request } = require('../../utils/request.js');

Page({
  data: {
    categories: [],
    exams: [],
    selectedCat: 0,
    keyword: ''
  },
  onLoad() {
    const fromHome = wx.getStorageSync('selectedCat');
    if (fromHome) {
      this.setData({ selectedCat: fromHome });
      wx.removeStorageSync('selectedCat');
    }
    this.loadCategories();
    this.loadExams();
  },
  onShow() {
    this.loadExams();
  },
  setCategory(id) {
    this.setData({ selectedCat: id }, () => this.loadExams());
  },
  async loadCategories() {
    try {
      const res = await request('/exams/categories');
      this.setData({ categories: res.list });
    } catch (e) {}
  },
  async loadExams() {
    let url = '/exams';
    const params = [];
    if (this.data.selectedCat) params.push('category_id=' + this.data.selectedCat);
    if (this.data.keyword) params.push('keyword=' + encodeURIComponent(this.data.keyword));
    if (params.length) url += '?' + params.join('&');
    try {
      const res = await request(url);
      this.setData({ exams: res.list });
    } catch (e) {}
  },
  selectCat(e) {
    this.setData({ selectedCat: e.currentTarget.dataset.id }, () => this.loadExams());
  },
  onSearchInput(e) {
    this.setData({ keyword: e.detail.value });
  },
  goDetail(e) {
    wx.navigateTo({ url: '/pages/exam-detail/exam-detail?id=' + e.currentTarget.dataset.id });
  }
});
