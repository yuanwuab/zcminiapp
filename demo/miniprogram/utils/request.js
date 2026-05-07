const app = getApp();

function request(url, options = {}) {
  const { apiBase, token } = app.globalData;
  return new Promise((resolve, reject) => {
    wx.request({
      url: apiBase + url,
      method: options.method || 'GET',
      data: options.data,
      header: {
        'Content-Type': 'application/json',
        Authorization: 'Bearer ' + token
      },
      success: (res) => {
        if (res.data && res.data.code === 0) {
          resolve(res.data.data);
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
