using GalaSoft.MvvmLight.Threading;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.IM.Helper;
using RollsMary.Share.IM.Model;
using RollsMary.Share.IM.Service;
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
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Register<string>(this, "WeChat_Title", false, (req) => {
                __requestNo = req;
                Title = string.Format("{0} - 訂房對話", __requestNo);
            });
        }

        private string __title = "";
        public string Title {
            get { return __title; }
            set { SetValue(ref __title, value); }
        }

        private string __requestNo = "";
        //public string RequestNo {
        //    get { return __requestNo; }
        //    set { SetValue(ref __requestNo, value); }
        //}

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
            //__xmpp.NewGroupChatImage += __xmpp_NewGroupChatImage;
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
            __xmpp.SendGroupChatMessage(message, XMPPHelper.RoomId_Prefix + __requestNo);
        }

        //public async void EditMessage(string oldMessage, string newMessage) {
        //    var isSuccess = await Task.Factory.StartNew(() => {
        //        return __xmpp.EditMessage(LoginInfo.wUserId, oldMessage, newMessage);
        //    });
        //    if (isSuccess) {

        //    }
        //}

        //public async void DeleteMessage(string oldMessage) {
        //    var isSuccess = await Task.Factory.StartNew(() => {
        //        return __xmpp.EditMessage(LoginInfo.wUserId, oldMessage, "此消息已被删除");
        //    });
        //    if (isSuccess) {

        //    }
        //}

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

        //private void __xmpp_NewGroupChatImage(User user, string roomid, string base64Str, DateTime stamp) {
        //    byte[] binaryData = Convert.FromBase64String(base64Str);

        //    BitmapImage bi = new BitmapImage();
        //    bi.BeginInit();
        //    bi.StreamSource = new MemoryStream(binaryData);
        //    bi.EndInit();

        //    Image img = new Image();
        //    img.Source = bi;

        //    DispatcherHelper.UIDispatcher.BeginInvoke(new Action(() => {
        //        this.MessageLst.Add(new MessageModel(user.UserID, MessageType.Image) {
        //            Image = img,
        //            Message = "",
        //            DeptCd = user.Dept,
        //            UserIcon = $"pack://application:,,,/{__assemblyName};component/Resources/{DeptLst.SupportDept(user.Dept).ToLower()}-people-icon.png",
        //            DeptName = user.Dept,
        //            DeptColor = DeptLst.GetDeptColor(user.Dept),
        //            UserName = user.Name,
        //            BgColor = new SolidColorBrush((Color)ColorConverter.ConvertFromString(user.UserID == LoginInfo.wUserId ? "#FFBEE2F8" : "#FFFFFF")),
        //            MessageDateTime = stamp
        //        });
        //    }), null);
        //}
    }
}
