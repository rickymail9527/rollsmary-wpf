using CRM.Booking.Model;
using Microstar.Navigator.MvvmSharp;
using RollsMary.Share.Global;
using System.Collections.ObjectModel;
using System.Windows;
using System.Windows.Media;

namespace CRM.Booking.ViewModel.DeptRequestRoom {
    public sealed class WeChatWindowViewModel : MvvmObserver {
        private string __title = "0000007 - 訂房對話";
        public string Title {
            get { return __title; }
            set { SetValue(ref __title, value); }
        }

        private ObservableCollection<MessageModel> __messageLst;
        public ObservableCollection<MessageModel> MessageLst {
            get { return __messageLst ?? (__messageLst = new ObservableCollection<MessageModel>()); }
        }

        public void Window_Loaded(object sender, RoutedEventArgs e) {
            var window = sender as Window;
            window.Left = SystemParameters.WorkArea.Width - window.ActualWidth;
            window.Top = SystemParameters.WorkArea.Height - window.ActualHeight;
            window.Owner = Application.Current.MainWindow;
        }

        public void SendMessage(string message) {
            var assemblyName = this.GetType().Assembly.GetName().Name;

            this.MessageLst.Add(new MessageModel(LoginInfo.wUserId, MessageType.Text) { Message = message, DeptCd = "CS", UserIcon = $"pack://application:,,,/{assemblyName};component/Resources/cs-people-icon.png", DeptName = "CS", UserName = LoginInfo.wUserId, BgColor = new SolidColorBrush((Color)ColorConverter.ConvertFromString("#bee2f8")) });
            this.MessageLst.Add(new MessageModel("2", MessageType.Text) { Message = message, DeptCd = "MD", UserIcon = $"pack://application:,,,/{assemblyName};component/Resources/md-people-icon.png", DeptName = "MD", UserName = "張三", BgColor = new SolidColorBrush((Color)ColorConverter.ConvertFromString("#FFFFFF")) });
        }
    }
}
