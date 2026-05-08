function request(url, options = {}) {
  const app = getApp();
  const { apiBase, token } = app.globalData;
  return new Promise((resolve, reject) => {
    wx.request({
      url: apiBase + url,
      method: options.method || 'GET',
      data: options.data,
      header: {
        'Content-Type': 'application/json',
        Authorization: token ? 'Bearer ' + token : ''
      },
      success: (res) => {
        if (res.data && res.data.code === 0) {
          resolve(res.data.data);
        } else if (res.data && res.data.code === 4001) {
          // トークン切れ → 再ログインしてリトライ
          app.login(() => {
            wx.request({
              url: apiBase + url,
              method: options.method || 'GET',
              data: options.data,
              header: {
                'Content-Type': 'application/json',
                Authorization: 'Bearer ' + app.globalData.token
              },
              success: (r2) => {
                if (r2.data && r2.data.code === 0) resolve(r2.data.data);
                else { wx.showToast({ title: r2.data.message, icon: 'none' }); reject(r2.data); }
              },
              fail: reject
            });
          });
        } else {
          wx.showToast({ title: (res.data && res.data.message) || 'エラー', icon: 'none' });
          reject(res.data);
        }
      },
      fail: (e) => {
        wx.showToast({ title: 'ネットワークエラー', icon: 'none' });
        reject(e);
      }
    });
  });
}

module.exports = { request };
