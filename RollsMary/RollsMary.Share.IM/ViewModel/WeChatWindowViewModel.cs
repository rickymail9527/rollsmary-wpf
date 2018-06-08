using GalaSoft.MvvmLight.Threading;
using Microsoft.Win32;
using RollsMary.Share.IM.Helper;
using RollsMary.Share.IM.Model;
using RollsMary.Share.IM.Service;
using System;
using System.Collections.ObjectModel;
using System.IO;
using System.Linq;
using System.Runtime.InteropServices;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Documents;
using System.Windows.Markup;
using System.Windows.Media;
using System.Windows.Media.Imaging;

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

        public string __documentXaml;
        public string DocumentXaml {
            get { return __documentXaml; }
            set {
                SetValue(ref __documentXaml, value);
            }
        }

        //public string __loginInfo_UserId;
        //public string LoginInfo_UserId {
        //    get { return __loginInfo_UserId; }
        //    set {
        //        SetValue(ref __loginInfo_UserId, value);
        //    }
        //}

        public FlowDocument __inputDocument;
        public FlowDocument InputDocument {
            get { return __inputDocument; }
            set {
                SetValue(ref __inputDocument, value);
            }
        }

        private string __requestNo = "";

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

            //InputDocument = new FlowDocument();
        }

        public void Window_Drop(object sender, DragEventArgs e) {
            //if (e.Data.GetDataPresent(DataFormats.Bitmap, true)) {
            //    var bm = e.Data.GetData(DataFormats.Bitmap, true);

            //    var interopBitmap = bm as InteropBitmap;
            //    if (interopBitmap != null) {
            //        Photo = interopBitmap;

            //    } else {
            //        var bitmap = bm as System.Drawing.Bitmap;
            //        if (bitmap != null) {
            //            IntPtr hBitmap = bitmap.GetHbitmap();
            //            Photo = Imaging.CreateBitmapSourceFromHBitmap(hBitmap, IntPtr.Zero,
            //              Int32Rect.Empty, BitmapSizeOptions.FromEmptyOptions());
            //            DeleteObject(hBitmap);
            //        }
            //    }
            //} else if (e.Data.GetDataPresent(DataFormats.FileDrop)) {
            //    var fileNames = (string[])e.Data.GetData(DataFormats.FileDrop, true);
            //    var bmp = new BitmapImage(new Uri("file:///" + fileNames[0].Replace("\\", "/")));
            //    Photo = bmp;
            //}

            ////if (Photo != null) {
            ////    BlockUIContainer bc = new BlockUIContainer();
            ////    var image = new System.Windows.Controls.Image();
            ////    image.Source = Photo;
            ////    bc.Child = image;
            ////    InputDocument.Blocks.Add(bc);
            ////}
        }

        public void Window_DragEnter(object sender, DragEventArgs e) {
            //e.Effects = DragDropEffects.All;
            //e.Handled = true;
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
                    Photo = new BitmapImage(new Uri("file:///" + fileNames[0].Replace("\\", "/")));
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

        public void SendMessage(string message) {
            if (Photo != null) {
                byte[] data;
                //string img64Str;
                JpegBitmapEncoder encoder = new JpegBitmapEncoder();
                encoder.Frames.Add(BitmapFrame.Create(Photo));
                using (MemoryStream ms = new MemoryStream()) {
                    encoder.Save(ms);
                    data = ms.ToArray();
                    //img64Str = Convert.ToBase64String(data);
                }

                __xmpp.SendGroupChatMessageWithFile(message, data, XMPPHelper.RoomId_Prefix + __requestNo);
                Photo = null;
            } else {
                __xmpp.SendGroupChatMessage(message, XMPPHelper.RoomId_Prefix + __requestNo);
            }
        }

        public void SendRichMessage(FlowDocument doc) {
            //var str = XamlWriter.Save(doc);
            //str = str.Replace("<Image.Source><BitmapImage BaseUri=\"{x:Null}\" CreateOptions=\"None\" CacheOption=\"OnLoad\" /></Image.Source>", "");
            //var flowDocument = (FlowDocument)XamlReader.Parse(str);
            foreach (Block block in doc.Blocks) {
                if (block is Paragraph) {
                    Paragraph paragraph = (Paragraph)block;
                    foreach (Inline inline in paragraph.Inlines) {
                        if (inline is InlineUIContainer) {
                            InlineUIContainer uiContainer = (InlineUIContainer)inline;
                            if (uiContainer.Child is System.Windows.Controls.Image) {
                                var image = (System.Windows.Controls.Image)uiContainer.Child;
                                image.Name = "image_" + Guid.NewGuid().ToString("N");
                                var bs = image.Source as BitmapSource;
                                byte[] data;
                                //string img64Str;
                                JpegBitmapEncoder encoder = new JpegBitmapEncoder();
                                encoder.Frames.Add(BitmapFrame.Create(bs));
                                using (MemoryStream ms = new MemoryStream()) {
                                    encoder.Save(ms);
                                    data = ms.ToArray();
                                    //img64Str = Convert.ToBase64String(data);
                                }
                            }
                        }
                    }
                } else if (block is BlockUIContainer) {
                    BlockUIContainer uiContainer = (BlockUIContainer)block;
                    if (uiContainer.Child is System.Windows.Controls.Image) {
                        var image = (System.Windows.Controls.Image)uiContainer.Child;
                        image.Name = "image_" + Guid.NewGuid().ToString("N");
                        var bs = image.Source as BitmapSource;
                        byte[] data;
                        //string img64Str;
                        JpegBitmapEncoder encoder = new JpegBitmapEncoder();
                        encoder.Frames.Add(BitmapFrame.Create(bs));
                        using (MemoryStream ms = new MemoryStream()) {
                            encoder.Save(ms);
                            data = ms.ToArray();
                            //img64Str = Convert.ToBase64String(data);
                        }

                        image.Source = null;
                    }
                }
            }

            var str = XamlWriter.Save(doc);
            var flowDocument = (FlowDocument)XamlReader.Parse(str);
            var msg = new MessageModel("demo1", Model.MessageType.Text) {
                Message = str,//"<FlowDocument PagePadding=\"5,0,5,0\" AllowDrop=\"True\" xmlns=\"http://schemas.microsoft.com/winfx/2006/xaml/presentation\"><Paragraph><Run xml:lang=\"zh-cn\">所的发生地方</Run></Paragraph><Paragraph><Run xml:lang=\"zh-cn\">发送到</Run></Paragraph><Paragraph><Run xml:lang=\"zh-cn\">2412</Run></Paragraph></FlowDocument>",
                MessageDoc = flowDocument,
                DeptCd = "IT",
                UserIcon = $"pack://application:,,,/{__assemblyName};component/Resources/md-people-icon.png",
                DeptName = "IT",
                DeptColor = "#FFB5A77E",
                UserName = "demotest",
                BgColor = new SolidColorBrush((Color)ColorConverter.ConvertFromString("#FFBEE2F8")),
                MessageDateTime = DateTime.Now
            };
            this.MessageLst.Add(msg);
            InputDocument = new FlowDocument();

            //Task.Factory.StartNew(() => {
            //    System.Threading.Thread.Sleep(5000);
            //    var files = __xmpp.GetChatFiles(new string[] { "1FD2C9B7160F4B21A855ED959B804759" });
            //    if (files != null && files.Count() > 0) {
            //        byte[] binaryData = files.FirstOrDefault().wFileData.ToArray();

            //        using (var mem = new MemoryStream(binaryData)) {
            //            BitmapImage bi = new BitmapImage();
            //            bi.BeginInit();
            //            bi.CreateOptions = BitmapCreateOptions.None;
            //            bi.CacheOption = BitmapCacheOption.OnLoad;
            //            bi.StreamSource = mem;
            //            bi.EndInit();
            //            //BitmapImage is DependencyObject so it does matter on which thread it has been created 
            //            //because you cannot access DependencyProperty of an object 
            //            //created on another thread unless it's a Freezable object and you can Freeze it.
            //            bi.Freeze();

            //            DispatcherHelper.UIDispatcher.BeginInvoke(new Action(() => {
            //                var image = flowDocument.FindName("image_1FD2C9B7160F4B21A855ED959B804759") as System.Windows.Controls.Image;
            //                image.Source = bi;
            //            }), null);
            //        }
            //    }
            //});
        }

        public void UploadImage() {
            OpenFileDialog _fileDialog = new OpenFileDialog();
            _fileDialog.Filter = "Image Files|*.jpg;*.jpeg;*.png";
            var ret = _fileDialog.ShowDialog();
            if (ret != null && ret.Value) {
                var _url = new Uri(_fileDialog.FileName, UriKind.Absolute);
                Photo = new BitmapImage(_url);

            }
        }

        public void NewLine() {
            //InputMessage += @"\&#x0a;";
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

        private void Xmpp_NewGroupChatMessage(User user, string roomid, string message, string[] fileIDs, DateTime stamp) {
            //使用agsXMPP类库后需要调用UI线程

            DispatcherHelper.UIDispatcher.BeginInvoke(new Action(() => {
                //var key = Guid.NewGuid();
                var msg = new MessageModel(user.UserID, Model.MessageType.Text) {
                    //Key = key,
                    Message = message,
                    DeptCd = user.Dept,
                    UserIcon = $"pack://application:,,,/{__assemblyName};component/Resources/{DeptLst.SupportDept(user.Dept).ToLower()}-people-icon.png",
                    DeptName = user.Dept,
                    DeptColor = DeptLst.GetDeptColor(user.Dept),
                    UserName = user.Name,
                    BgColor = new SolidColorBrush((Color)ColorConverter.ConvertFromString(user.UserID == LoginInfo.wUserId ? "#FFBEE2F8" : "#FFFFFF")),
                    MessageDateTime = stamp
                };
                this.MessageLst.Add(msg);
                if (fileIDs != null) {
                    Task.Factory.StartNew(() => {
                        var files = __xmpp.GetChatFiles(fileIDs);
                        if (files != null && files.Count() > 0) {
                            byte[] binaryData = files.FirstOrDefault().wFileData.ToArray();

                            using (var mem = new MemoryStream(binaryData)) {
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

        //private async Task<IEnumerable<eFile>> GetChatFiles(Guid[] fileIDs) {
        //    return await __xmpp.GetChatFiles(fileIDs);
        //}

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
