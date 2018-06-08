using RollsMary.Share.IM.Helper;
using RollsMary.Share.IM.Model;
using RollsMary.Share.IM.Service;
using GalaSoft.MvvmLight.Threading;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using System;
using System.Collections.ObjectModel;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Media;

namespace RollsMary.Share.IM.ViewModel {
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

            LoadMessageHistory();
        }

        public async void LoadMessageHistory() {
            var roomid = XMPPHelper.GetRoomJid("roomchat_" + Title.Substring(0, Title.IndexOf("-")).Trim());
            var list = await Task.Factory.StartNew(() =>
                 __xmpp.GetMessageHistoryInChatRoom(roomid.ToString())
            );

            if (list != null) {
                System.DateTime dtDateTime = new DateTime(1970, 1, 1, 0, 0, 0, 0, System.DateTimeKind.Utc);

                foreach (var msg in list) {
                    var dept = "";
                    var userid = "";
                    var name = "";
                    __xmpp.ProccessMessage(msg.toJIDResource, ref dept, ref userid, ref name);

                    Xmpp_NewGroupChatMessage(new User() { UserID = userid, Dept = dept, Name = name }, roomid.User, msg.body, dtDateTime.AddSeconds(msg.sentDate / 1000).ToLocalTime());
                }
            }
        }

        public void SendMessage(string message) {
            __xmpp.SendGroupChatMessage(message);
            //this.Xmpp_NewGroupChatMessage(new User { Dept = LoginInfo.wDept, Name = LoginInfo.wUserId, UserID = LoginInfo.wUserId }, message, DateTime.Now);
            //this.MessageLst.Add(new MessageModel(LoginInfo.wUserId, MessageType.Text) { Message = message, DeptCd = "CS", UserIcon = $"pack://application:,,,/{__assemblyName};component/Resources/cs-people-icon.png", DeptName = "CS", UserName = LoginInfo.wUserId, BgColor = new SolidColorBrush((Color)ColorConverter.ConvertFromString("#bee2f8")) });
            //this.MessageLst.Add(new MessageModel("2", MessageType.Text) { Message = message, DeptCd = "MD", UserIcon = $"pack://application:,,,/{__assemblyName};component/Resources/md-people-icon.png", DeptName = "MD", UserName = "張三", BgColor = new SolidColorBrush((Color)ColorConverter.ConvertFromString("#FFFFFF")) });
        }

        private void Xmpp_NewGroupChatMessage(User user, string roomid, string message, DateTime stamp) {
            //使用agsXMPP类库后需要调用UI线程
            DispatcherHelper.UIDispatcher.BeginInvoke(new Action(() => {
                this.MessageLst.Add(new MessageModel(user.UserID, MessageType.Text) {
                    Message = message,
                    DeptCd = user.Dept,
                    UserIcon = $"pack://application:,,,/{__assemblyName};component/Resources/{DeptLst.SupportDept(user.Dept).ToLower()}-people-icon.png",
                    DeptName = user.Dept,
                    DeptColor = DeptLst.GetDeptColor(user.Dept),
                    UserName = user.Name,
                    BgColor = new SolidColorBrush((Color)ColorConverter.ConvertFromString(user.UserID == LoginInfo.wUserId ? "#FFBEE2F8" : "#FFFFFF")),
                    MessageDateTime = stamp
                });
            }), null);

        }
    }
}
