using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Threading;
using Microsoft.Win32;
using RollsMary.Share.IM.Helper;
using RollsMary.Share.IM.IMChatService;
using RollsMary.Share.IM.Model;
using RollsMary.Share.IM.Resources;
using RollsMary.Share.IM.Service;
using RollsMary.Share.IM.View;
using System;
using System.Collections.ObjectModel;
using System.IO;
using System.Linq;
using System.Runtime.InteropServices;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Documents;
using System.Windows.Input;
using System.Windows.Interop;
using System.Windows.Media;
using System.Windows.Media.Imaging;

namespace RollsMary.Share.IM.ViewModel {
    public sealed class WeChatWindowViewModel : MvvmObserver {

        //private RoomRequestModel<RoomResponseViewModel> __roomRequest;
        private string __assemblyName;
        private XMPPChatService __xmpp;
        public WeChatWindowViewModel() {
            __xmpp = XMPPChatService.GetSingleton();
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Register<Tuple<string, string>>(this, "WeChat_Title", false, (req) => {
                __requestNo = req.Item1;
                __initTitle = req.Item2;
                if(__xmpp != null && __xmpp.IsOnline) {
                    Title = String.Format("{0} ({1})", __initTitle, Lang.txtOnline);
                    TitleColor = Brushes.White;
                    ReconnectButtonVisibility = Visibility.Hidden;
                } else {
                    Title = String.Format("{0} ({1})", __initTitle, Lang.txtOffline);
                    TitleColor = Brushes.Red;
                    ReconnectButtonVisibility = Visibility.Visible;
                }
                
            });


        }

        private string __initTitle;
        private int reconnectCount = 0;
        private int reconnectMax = 5;

        private string __title = "";
        public string Title {
            get { return __title; }
            set { SetValue(ref __title, value); }
        }

        private string __inputMessage = "";
        public string InputMessage {
            get { return __inputMessage; }
            set { SetValue(ref __inputMessage, value); }
        }

        private BitmapSource __photo;
        public BitmapSource Photo {
            get { return __photo; }
            set { SetValue(ref __photo, value); }
        }

        private Brush __titleColor = System.Windows.Media.Brushes.White;
        public Brush TitleColor {
            get { return __titleColor; }
            set { SetValue(ref __titleColor, value); }
        }

        public string __documentXaml;
        public string DocumentXaml {
            get { return __documentXaml; }
            set {
                SetValue(ref __documentXaml, value);
            }
        }

        public FlowDocument __inputDocument;
        public FlowDocument InputDocument {
            get { return __inputDocument; }
            set {
                SetValue(ref __inputDocument, value);
            }
        }

        public Visibility __reconnectButtonVisibility = Visibility.Collapsed;
        public Visibility ReconnectButtonVisibility {
            get { return __reconnectButtonVisibility; }
            set {
                SetValue(ref __reconnectButtonVisibility, value);
            }
        }

        //private Visibility __isReconnectVisible = Visibility.Collapsed;
        //public Visibility IsReconnectVisible {
        //    get { return __isReconnectVisible; }
        //    set {
        //        SetValue(ref __isReconnectVisible, value);
        //    }
        //}

        private string __requestNo = "";
        private string __fileExt = "jpg";
        private string __fileName = "";
        private ObservableCollection<MessageModel> __messageLst;
        public ObservableCollection<MessageModel> MessageLst {
            get { return __messageLst ?? (__messageLst = new ObservableCollection<MessageModel>()); }
        }

        public void Window_Closed(object sender, EventArgs e) {
            __xmpp.NewGroupChatMessage -= Xmpp_NewGroupChatMessage;
            __xmpp.UserDisconnected -= Xmpp_UserDisconnected;
            __xmpp.UserConnected -= Xmpp_UserConnected;
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister(this);
        }

        public void Window_Loaded(object sender, RoutedEventArgs e) {
            var window = sender as Window;
            window.Left = SystemParameters.WorkArea.Width - window.ActualWidth;
            window.Top = SystemParameters.WorkArea.Height - window.ActualHeight;
            window.Owner = Application.Current.MainWindow;

            __assemblyName = this.GetType().Assembly.GetName().Name;

            

            __xmpp.NewGroupChatMessage += Xmpp_NewGroupChatMessage;
            __xmpp.UserDisconnected += Xmpp_UserDisconnected;
            __xmpp.UserConnected += Xmpp_UserConnected;
            //发现没在房间的话，重新进入一次
            if (!__xmpp.IsInRoom(XMPPHelper.GetRoomJid(XMPPHelper.RoomId_Prefix + __requestNo).ToString())) {
                //IsReconnectVisible = Visibility.Visible;
                ReconnectRoom();
            }
            LoadMessageHistory();
            //InputDocument = new FlowDocument();
        }

        private void Xmpp_UserConnected() {
            Title = String.Format("{0} ({1})", __initTitle, Lang.txtOnline);
            ReconnectButtonVisibility = Visibility.Collapsed;
            TitleColor = Brushes.White;
        }

        private async void Xmpp_UserDisconnected() {
            //Title = String.Format("{0} ({1})", __initTitle, "重連中");
            //TitleColor = Brushes.Yellow;

            //重連功能

            bool result = false;
            reconnectCount = 0;
            do {
                DispatcherHelper.UIDispatcher.Invoke(new Action(() => {
                    Title = String.Format(Lang.reconnectTimes, __initTitle, reconnectCount + 1);
                    TitleColor = Brushes.Yellow;
                }));
                System.Threading.Thread.Sleep((3+ reconnectCount) * 1000);
                result = await XMPPChatService.GetSingleton().Login(LoginInfo.wUserId, XMPPHelper.LoginKey);
                reconnectCount++;
                
            }
            while (!result && reconnectCount < reconnectMax);

            if (result) {
                ReconnectRoom();
                DispatcherHelper.UIDispatcher.Invoke(new Action(() => {
                    //重新load 對話記錄
                    this.MessageLst.Clear();
                    LoadMessageHistory();
                }));
            } else {
                DispatcherHelper.UIDispatcher.Invoke(new Action(() => {
                    Title = String.Format("{0} ({1})", __initTitle, Lang.txtOffline);
                    ReconnectButtonVisibility = Visibility.Visible;
                    TitleColor = Brushes.Red;
                }));
            }
        }

        public void Window_Drop(object sender, DragEventArgs e) {
            if (e.Data.GetDataPresent(DataFormats.Bitmap, true)) {
                var bm = e.Data.GetData(DataFormats.Bitmap, true);

                var interopBitmap = bm as InteropBitmap;
                if (interopBitmap != null) {
                    Photo = interopBitmap;

                } else {
                    var bitmap = bm as System.Drawing.Bitmap;
                    if (bitmap != null) {
                        IntPtr hBitmap = bitmap.GetHbitmap();
                        Photo = Imaging.CreateBitmapSourceFromHBitmap(hBitmap, IntPtr.Zero,
                          Int32Rect.Empty, BitmapSizeOptions.FromEmptyOptions());
                        DeleteObject(hBitmap);
                    }
                }
            } else if (e.Data.GetDataPresent(DataFormats.FileDrop)) {
                var fileNames = (string[])e.Data.GetData(DataFormats.FileDrop, true);
                if (fileNames != null && fileNames.Length > 0) {
                    GetFileInfo(fileNames[0]);
                    Photo = new BitmapImage(new Uri("file:///" + fileNames[0].Replace("\\", "/")));
                }

            }
        }

        public void Window_DragEnter(object sender, DragEventArgs e) {
            e.Effects = DragDropEffects.All;
            e.Handled = true;
        }

        [DllImport("gdi32.dll")]
        private static extern bool DeleteObject(IntPtr hObject);

        public void PasteFromClipboard(System.Windows.Controls.TextBox tb) {

            if (Clipboard.ContainsImage()) {
                Photo = Clipboard.GetImage();
            } else if (Clipboard.ContainsText()) {
                var text = Clipboard.GetText();
                var start = tb.SelectionStart;

                if (!String.IsNullOrEmpty(tb.SelectedText)) {
                    tb.Text = tb.Text.Replace(tb.SelectedText, text);

                } else {
                    tb.Text = tb.Text.Insert(tb.CaretIndex, text);

                }

                tb.CaretIndex = start + text.Length;
            } else {
                var fileNames = (string[])Clipboard.GetData(DataFormats.FileDrop);
                if (fileNames != null && fileNames.Length > 0) {
                    GetFileInfo(fileNames[0]);

                    //if (fileNames.Contains(".png")) {
                    //    __fileExt = "png";
                    //}

                    Photo = new BitmapImage(new Uri("file:///" + fileNames[0].Replace("\\", "/")));
                    //new System.Drawing.Image()
                }
            }

            //Clipboard.Clear();

        }

        public bool CanPasteFromClipboard { get { return true; } }

        public async void LoadMessageHistory() {
            var roomid = XMPPHelper.GetRoomJid(XMPPHelper.RoomId_Prefix + __requestNo);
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
                    if (String.IsNullOrWhiteSpace(userid)) {
                        continue;
                    }
                    string[] fileIDs = null;
                    if (msg.stanza != null && msg.stanza.Contains("jabber:x:data")) {
                        agsXMPP.Xml.Dom.Document d = new agsXMPP.Xml.Dom.Document();
                        d.LoadXml(msg.stanza);
                        var xmpp_msg = d.RootElement;

                        if (xmpp_msg.HasTag(typeof(agsXMPP.protocol.x.data.Data))) {
                            var e = xmpp_msg.SelectSingleElement(typeof(agsXMPP.protocol.x.data.Data));
                            var xdata = e as agsXMPP.protocol.x.data.Data;
                            fileIDs = xdata.Value?.Split(',');
                        }
                    }

                    Xmpp_NewGroupChatMessage(new User() { UserID = userid, Dept = dept, Name = name }, roomid.User, msg.body, fileIDs, dtDateTime.AddSeconds(msg.sentDate / 1000).ToLocalTime());
                }
            }
        }

        public void ReconnectRoom() {
            __xmpp.EnterRoom(LoginInfo.wNickName, XMPPHelper.RoomId_Prefix + __requestNo);

            //IsReconnectVisible = Visibility.Collapsed;
        }

        public async void SendMessage(string message) {
            if (__xmpp.IsSessionConflict) {
                MessageBoxResult messageBoxResult = MessageBox.Show(Lang.msgSessionConflict, "", System.Windows.MessageBoxButton.YesNo);
                if (messageBoxResult == MessageBoxResult.Yes) {
                    __xmpp.ExitRoom(XMPPHelper.RoomId_Prefix + __requestNo);
                    var result = await XMPPChatService.GetSingleton().Login(LoginInfo.wUserId, XMPPHelper.LoginKey);
                    if (result) {
                        ReconnectRoom();
                        __xmpp.ResetSessionConflict();
                    } else {
                        MessageBox.Show(Lang.msgReconnectFailure);
                    }
                }
                return;
            }
            if (Photo != null) {
                byte[] data;
                BitmapEncoder encoder = null;
                if (__fileExt == "jpg") {
                    encoder = new JpegBitmapEncoder();
                } else {
                    encoder = new PngBitmapEncoder();
                }

                encoder.Frames.Add(BitmapFrame.Create(Photo));

                using (MemoryStream ms = new MemoryStream()) {
                    encoder.Save(ms);
                    data = ms.ToArray();
                }
                if (data.Length > 1024 * 1024) {
                    MessageBox.Show(Lang.msgImageTooLarge);
                    return;
                }
                var files = new[] { new eFile() {
                    wFileDataStreamID = Guid.NewGuid(),
                    wFileData = data,
                    wStatus = 'A',
                    wType = "PHOTO",
                    wDocExt = __fileExt,
                    wDocName = __fileName
                } };
                __xmpp.SendGroupChatMessageWithFile(message, files, XMPPHelper.RoomId_Prefix + __requestNo);
                Photo = null;
            } else {
                __xmpp.SendGroupChatMessage(message, XMPPHelper.RoomId_Prefix + __requestNo);
            }
        }

        //public IEnumerable<System.Windows.Controls.Image> GetImages(FlowDocument doc) {
        //    foreach (Block block in doc.Blocks) {
        //        if (block is Paragraph) {
        //            Paragraph paragraph = (Paragraph)block;
        //            foreach (Inline inline in paragraph.Inlines) {
        //                if (inline is InlineUIContainer) {
        //                    InlineUIContainer uiContainer = (InlineUIContainer)inline;
        //                    if (uiContainer.Child is System.Windows.Controls.Image) {
        //                        var image = (System.Windows.Controls.Image)uiContainer.Child;
        //                        yield return image;
        //                    }
        //                }
        //            }
        //        } else if (block is BlockUIContainer) {
        //            BlockUIContainer uiContainer = (BlockUIContainer)block;
        //            if (uiContainer.Child is System.Windows.Controls.Image) {
        //                var image = (System.Windows.Controls.Image)uiContainer.Child;
        //                yield return image;
        //            }
        //        }
        //    }
        //}

        //public void SendRichMessage(FlowDocument doc) {
        //    //var str = XamlWriter.Save(doc);
        //    //str = str.Replace("<Image.Source><BitmapImage BaseUri=\"{x:Null}\" CreateOptions=\"None\" CacheOption=\"OnLoad\" /></Image.Source>", "");
        //    //var flowDocument = (FlowDocument)XamlReader.Parse(str);
        //    Dictionary<Guid, byte[]> dict = new Dictionary<Guid, byte[]>();
        //    foreach (var image in GetImages(doc)) {
        //        var key = Guid.NewGuid();
        //        image.Name = "image_" + key.ToString("N");
        //        var bs = image.Source as BitmapSource;
        //        byte[] data;
        //        //string img64Str;
        //        JpegBitmapEncoder encoder = new JpegBitmapEncoder();
        //        encoder.Frames.Add(BitmapFrame.Create(bs));
        //        using (MemoryStream ms = new MemoryStream()) {
        //            encoder.Save(ms);
        //            data = ms.ToArray();
        //        }
        //        image.Source = null;

        //        dict.Add(key, data);
        //    }

        //    var str = XamlWriter.Save(doc);
        //    //__xmpp.SendGroupChatMessageWithFile(str, dict, XMPPHelper.RoomId_Prefix + __requestNo);
        //    InputDocument = new FlowDocument();
        //    var flowDocument = (FlowDocument)XamlReader.Parse(str);
        //    var test = __xmpp.ProccessRichMessage(flowDocument);
        //    var msg = new MessageModel("demo1", Model.MessageType.Text) {
        //        Message = str,//"<FlowDocument PagePadding=\"5,0,5,0\" AllowDrop=\"True\" xmlns=\"http://schemas.microsoft.com/winfx/2006/xaml/presentation\"><Paragraph><Run xml:lang=\"zh-cn\">所的发生地方</Run></Paragraph><Paragraph><Run xml:lang=\"zh-cn\">发送到</Run></Paragraph><Paragraph><Run xml:lang=\"zh-cn\">2412</Run></Paragraph></FlowDocument>",
        //        MessageDoc = flowDocument,
        //        DeptCd = "IT",
        //        UserIcon = $"pack://application:,,,/{__assemblyName};component/Resources/md-people-icon.png",
        //        DeptName = "IT",
        //        DeptColor = "#FFB5A77E",
        //        UserName = "demotest",
        //        BgColor = new SolidColorBrush((Color)ColorConverter.ConvertFromString("#FFBEE2F8")),
        //        MessageDateTime = DateTime.Now
        //    };
        //    this.MessageLst.Add(msg);

        //}

        public void UploadImage() {
            OpenFileDialog _fileDialog = new OpenFileDialog();
            _fileDialog.Filter = "Image Files|*.jpg;*.jpeg;*.png";
            var ret = _fileDialog.ShowDialog();
            if (ret != null && ret.Value) {
                GetFileInfo(_fileDialog.FileName);
                var _url = new Uri(_fileDialog.FileName, UriKind.Absolute);
                Photo = new BitmapImage(_url);

            }
        }

        public async void ReconnectClient() {
            var result = await XMPPChatService.GetSingleton().Login(LoginInfo.wUserId, XMPPHelper.LoginKey);
            if (result) {
                ReconnectRoom();
                DispatcherHelper.UIDispatcher.Invoke(new Action(() => {
                    //重新load 對話記錄
                    this.MessageLst.Clear();
                    LoadMessageHistory();
                }));
            }
        }

        private ICommand __referenceMessageCommand;
        public ICommand ReferenceMessageCommand {
            get { return __referenceMessageCommand ?? (__referenceMessageCommand = new RelayCommand<MessageModel>(ReferenceMessage)); }
        }

        private ICommand __downloadPhotoCommand;
        public ICommand DownloadPhotoCommand {
            get { return __downloadPhotoCommand ?? (__downloadPhotoCommand = new RelayCommand<MessageModel>(DownloadPhoto)); }
        }

        private ICommand __enlargePhotoCommand;
        public ICommand EnlargePhotoCommand {
            get { return __enlargePhotoCommand ?? (__enlargePhotoCommand = new RelayCommand<MessageModel>(EnlargePhoto)); }
        }

        private ICommand __deletePhotoCommand;
        public ICommand DeletePhotoCommand {
            get { return __deletePhotoCommand ?? (__deletePhotoCommand = new RelayCommand(DeletePhoto)); }
        }

        public void ReferenceMessage(MessageModel msg) {
            string format = "66\n       {0}\n       [{1}]{2}, {3:yyyy/MM/dd HH:mm}\n—————————————————————\n";
            if (!String.IsNullOrWhiteSpace(InputMessage)) {
                format = "\n" + format;
            }
            InputMessage += String.Format(format, msg.Message, msg.DeptCd, msg.UserName, msg.MessageDateTime);
        }

        public void DownloadPhoto(MessageModel msg) {
            //目前只有一图对应一讯息
            var file = msg.Files.FirstOrDefault();
            string fileExt = String.IsNullOrEmpty(file.wDocExt) ? "jpg" : file.wDocExt;
            string filename = String.IsNullOrWhiteSpace(file.wDocName) ? String.Format("IMG_{0:yyyyMMdd_HHmmss}.{1}", DateTime.Now, fileExt) : file.wDocName;
            var dialog = new SaveFileDialog {
                FileName = filename,
                DefaultExt = "." + fileExt,
                Filter = "JPG Images|*.jpg|Png Image (.png)|*.png ",
                FilterIndex = fileExt == "jpg" ? 1 : 2
            };
            if (dialog.ShowDialog() ?? false) {
                using (var stream = dialog.OpenFile()) {
                    var writer = new BinaryWriter(stream);
                    writer.Write(file.wFileData);
                }
            }

            //BitmapEncoder encoder = null;
            ////string fileExt = "jpg";
            //if (file.wDocExt == "jpg") {
            //    encoder = new JpegBitmapEncoder();
            //} else {
            //    encoder = new PngBitmapEncoder();
            //}
            //encoder.Frames.Add(BitmapFrame.Create(msg.Image));

            //using (var fileStream = new FileStream(String.Format("{0}/{1}", System.AppDomain.CurrentDomain.BaseDirectory, filename), FileMode.Create)) {
            //    encoder.Save(fileStream);
            //}
        }

        public bool CanDownloadPhoto(MessageModel msg) {
            return msg != null && msg.PhotoIDs != null;
        }

        public void DeletePhoto() {
            Photo = null;
        }

        private Window enlargeWin;
        public void EnlargePhoto(MessageModel msg) {
            enlargeWin?.Close();
            enlargeWin = new PhotoEnlargeWindow();

            GalaSoft.MvvmLight.Messaging.Messenger.Default.Send<BitmapSource>(msg.Image, "EnlargePhoto");

            enlargeWin.Show();
            //System.Diagnostics.Process.Start("fileName");
        }

        public bool CanEnlargePhoto(MessageModel msg) {
            return msg != null && msg.PhotoIDs != null;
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
        //private int index = 0;
        private void Xmpp_NewGroupChatMessage(User user, string roomid, string message, string[] fileIDs, DateTime stamp) {
            //判断是不是同一房间
            if((XMPPHelper.RoomId_Prefix + __requestNo).ToLower() == roomid)
            {
                //使用agsXMPP类库后需要调用UI线程
                DispatcherHelper.UIDispatcher.BeginInvoke(new Action(() => {

                    var msg = new MessageModel(user.UserID, Model.MessageType.Text)
                    {
                        Message = message,
                        PhotoIDs = fileIDs,
                        DeptCd = user.Dept,
                        UserIcon = $"pack://application:,,,/{__assemblyName};component/Resources/{DeptLst.SupportDept(user.Dept).ToLower()}-people-icon.png",
                        DeptName = user.Dept,
                        DeptColor = DeptLst.GetDeptColor(user.Dept),
                        UserName = user.Name,
                        BgColor = new SolidColorBrush((Color)ColorConverter.ConvertFromString(user.UserID == LoginInfo.wUserId ? "#FFBEE2F8" : "#FFFFFF")),
                        MessageDateTime = stamp
                    };
                    this.MessageLst.Add(msg);

                    if (fileIDs != null)
                    {
                        Task.Factory.StartNew(() => {
                            var files = __xmpp.GetChatFiles(fileIDs);
                            if (files != null && files.Count() > 0)
                            {
                                byte[] binaryData = files.FirstOrDefault().wFileData;
                                msg.Files = files;
                                using (var mem = new MemoryStream(binaryData))
                                {
                                    BitmapImage bi = new BitmapImage();
                                    bi.BeginInit();
                                    bi.CreateOptions = BitmapCreateOptions.None;
                                    bi.CacheOption = BitmapCacheOption.OnLoad;
                                    bi.StreamSource = mem;
                                    bi.EndInit();
                                    //BitmapImage is DependencyObject so it does matter on which thread it has been created 
                                    //because you cannot access DependencyProperty of an object 
                                    //created on another thread unless it's a Freezable object and you can Freeze it.
                                    bi.Freeze();

                                    DispatcherHelper.UIDispatcher.BeginInvoke(new Action(() => {
                                        msg.Image = bi;

                                    }), null);
                                }
                            }
                        });
                    }
                }), null);
            }
            


        }

        private void GetFileInfo(string path) {
            FileInfo fi = new FileInfo(path);
            if (fi.Exists) {
                __fileExt = fi.Extension.Replace(".", "").ToLower();
                if (__fileExt == "jpeg") {
                    __fileExt = "jpg";
                }
                __fileName = fi.Name;
            }
        }

    }
}
