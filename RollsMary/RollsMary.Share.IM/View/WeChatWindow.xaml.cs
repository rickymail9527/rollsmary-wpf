using RollsMary.Share.IM.Model;
using RollsMary.Share.IM.ViewModel;
using System.Windows;

namespace RollsMary.Share.IM.View {
    /// <summary>
    /// Interaction logic for WeChatWindow.xaml
    /// </summary>
    public partial class WeChatWindow : Window {
        public WeChatWindow() {
            InitializeComponent();
        }
        public WeChatWindow(string userid, string nickname = "") {
            LoginInfo.wUserId = userid;
            LoginInfo.wNickName = nickname;
            this.DataContext = new WeChatWindowViewModel();
            InitializeComponent();
        }
    }
}
