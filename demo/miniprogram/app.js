App({
  globalData: {
    apiBase: 'http://localhost:3000/api/v1',
    token: 'demo-token-12345',
    user: null
  },
  onLaunch() {
    const { apiBase } = this.globalData;
    wx.request({
      url: apiBase + '/auth/wechat/login',
      method: 'POST',
      data: { code: 'demo-code' },
      success: (res) => {
        if (res.data && res.data.code === 0) {
          this.globalData.token = res.data.data.access_token;
          this.globalData.user = res.data.data.user;
        }
      }
    });
  }
});
