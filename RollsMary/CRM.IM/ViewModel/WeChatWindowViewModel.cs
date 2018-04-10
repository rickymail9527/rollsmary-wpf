using CRM.IM.Model;
using CRM.IM.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using System;
using System.Collections.ObjectModel;
using System.Windows;
using System.Windows.Media;

namespace CRM.IM.ViewModel {
    public sealed class WeChatWindowViewModel : MvvmObserver {

        //private RoomRequestModel<RoomResponseViewModel> __roomRequest;
        private string __assemblyName;
        private XMPPChatService __xmpp;
        public WeChatWindowViewModel() {
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Register<string>(this, "WeChat_Title", false, (title) => {
                //__roomRequest = req;
                Title = title;
            });
        }

        private string __title = "";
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

            __assemblyName = this.GetType().Assembly.GetName().Name;

            __xmpp = XMPPChatService.GetSingleton();
            __xmpp.NewGroupChatMessage += Xmpp_NewGroupChatMessage;
        }

        public void SendMessage(string message) {
            __xmpp.SendGroupChatMessage(message);

            //this.MessageLst.Add(new MessageModel(LoginInfo.wUserId, MessageType.Text) { Message = message, DeptCd = "CS", UserIcon = $"pack://application:,,,/{__assemblyName};component/Resources/cs-people-icon.png", DeptName = "CS", UserName = LoginInfo.wUserId, BgColor = new SolidColorBrush((Color)ColorConverter.ConvertFromString("#bee2f8")) });
            //this.MessageLst.Add(new MessageModel("2", MessageType.Text) { Message = message, DeptCd = "MD", UserIcon = $"pack://application:,,,/{__assemblyName};component/Resources/md-people-icon.png", DeptName = "MD", UserName = "張三", BgColor = new SolidColorBrush((Color)ColorConverter.ConvertFromString("#FFFFFF")) });
        }

        private void Xmpp_NewGroupChatMessage(User user, string message, DateTime stamp) {
            //LoginInfo.wDept = "CS";
            this.MessageLst.Add(new MessageModel(user.UserID, MessageType.Text) { Message = message, DeptCd = LoginInfo.wDept, UserIcon = $"pack://application:,,,/{__assemblyName};component/Resources/{(LoginInfo.wDept ?? "").ToLower()}-people-icon.png", DeptName = LoginInfo.wDept, UserName = user.Name, BgColor = new SolidColorBrush((Color)ColorConverter.ConvertFromString("#FFFFFF")), MessageDateTime = stamp });
        }
    }
}
