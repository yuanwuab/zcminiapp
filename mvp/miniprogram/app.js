App({
  globalData: {
    apiBase: 'http://localhost:3000/api/v1',
    token: '',
    user: null
  },
  onLaunch() {
    const t = wx.getStorageSync('token');
    if (t) this.globalData.token = t;
    this.login();
  },
  login(cb) {
    const { apiBase } = this.globalData;
    wx.request({
      url: apiBase + '/auth/wechat/login',
      method: 'POST',
      data: { code: 'demo-code-default' },
      success: (res) => {
        if (res.data && res.data.code === 0) {
          this.globalData.token = res.data.data.access_token;
          this.globalData.user = res.data.data.user;
          wx.setStorageSync('token', this.globalData.token);
          if (cb) cb();
        }
      }
    });
  }
});
