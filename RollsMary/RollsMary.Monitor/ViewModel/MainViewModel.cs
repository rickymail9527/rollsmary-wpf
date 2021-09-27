using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Ioc;
using RollsMary.Monitor.Helpers;
using RollsMary.Monitor.Resources;
using System;
using System.Collections.Generic;
using System.IO;
using System.IO.Pipes;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media.Animation;
using System.Windows.Media.Imaging;
using System.Windows.Threading;
using System.Xml;
using System.Xml.Serialization;


namespace RollsMary.Monitor.ViewModel {
    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public class MainViewModel : ViewModelBase {

        #region properties
        private string __filePath = "/RollsMary.Monitor;Component/Resources/Images/750x450";

        private string __monitorServerPipeName = string.Empty;
        private string __rollsMarryClientPipeName = string.Empty;
        private bool __isPhotoFromStream = true;        //distinct the photo from stream or local file
        private List<string> __photoList = new List<string>();
        private NamedPipeClientStream __monitorClient = null;
        private NamedPipeServerStream __pipeServer = null;
        private List<BitmapImage> __imgs = new List<BitmapImage>();
        private ScrollViewer __svLoremCommon;
        private ScrollViewer __svLoremCage;
        private int __photoIndex;
        private const int __wTotalShowTime = 8;
        private DispatcherTimer __timer = new DispatcherTimer() { Interval = new TimeSpan(0, 0, __wTotalShowTime) };
        private DispatcherTimer __timerShowSec = new DispatcherTimer() { Interval = new TimeSpan(0, 0, 1) };
        private DispatcherTimer __timerImage = new DispatcherTimer() { Interval = new TimeSpan(0, 0, 20) };
        //只接受第一次啓動的Rollsmary的Image URL信息
        private string __firstRollsmaryKey = string.Empty;
        private string __pCompNo = string.Empty;

        #endregion

        #region constructor
        /// <summary>
        /// Initializes a new instance of the MainViewModel class.
        /// </summary>
        /// 
        public MainViewModel() {
            __timer.Tick += __timer_Tick;
            __timerShowSec.Tick += __timerShowSec_Tick;
            __timerImage.Tick += __timerImage_Tick;
            TitleName = "Monitor " + MonitorUtil.GetWcfPointAddress();
            PreLoad();
            StartServer();
            StartClientToGetPhotoMsg();
        }

      

        public override void Cleanup() {
            if (__monitorClient != null) {
                __monitorClient.Dispose();
            }
            if (__pipeServer != null) {
                __pipeServer.Dispose();
            }
            if (__timer != null) {
                __timer.Stop();
                __timer.Tick -= __timer_Tick;
            }
            if (__timerShowSec!=null) {
                __timerShowSec.Stop();
                __timerShowSec.Tick -= __timerShowSec_Tick;
            }
            if (__timerImage != null) {
                __timerImage.Stop();
                __timerImage.Tick -= __timerImage_Tick;
            }
            __svLoremCommon = null;
            __svLoremCage = null;
            SimpleIoc.Default.Unregister<MainViewModel>();

            base.Cleanup();
        }
        #endregion

        #region getter and setter

        private string _txtLoremCage = Lang.txtLoremCage;
        public string txtLoremCage { get { return _txtLoremCage; } set { Set(() => txtLoremCage, ref _txtLoremCage, value); } }

        private string _txtLoremCommon = Lang.txtLoremCommon;
        public string txtLoremCommon { get { return _txtLoremCommon; } set { Set(() => txtLoremCommon, ref _txtLoremCommon, value); } }

        private string _txtRolling = Lang.txtRolling;
        public string txtRolling {
            get { return _txtRolling; }
            set {
                Set(() => txtRolling, ref _txtRolling, value);
            }
        }

        private string _txtTranRolling = Lang.txtTranRolling;
        public string txtTranRolling { get { return _txtTranRolling; } set { Set(() => txtTranRolling, ref _txtTranRolling, value); } }

        private BitmapImage _imgUrl;
        public BitmapImage ImgUrl { get { return _imgUrl; } set { Set(() => ImgUrl, ref _imgUrl, value); } }

        private string _CompCName;

        public string CompCName {
            get { return _CompCName; }
            set {
                Set(() => CompCName, ref _CompCName, value);
            }
        }


        private DualMonDataModel _AgentInfo;
        public DualMonDataModel AgentInfo { get { return _AgentInfo; } set { Set(() => AgentInfo, ref _AgentInfo, value); } }


        private string _wAgentCode;

        public string wAgentCode {
            get { return _wAgentCode; }
            set { Set(() => wAgentCode, ref _wAgentCode, value); }
        }

        private string _wAgentCName;

        public string wAgentCName {
            get { return _wAgentCName; }
            set { Set(() => wAgentCName, ref _wAgentCName, value); }
        }

        private DateTime? _wCurDateTime;

        public DateTime? wCurDateTime {
            get { return _wCurDateTime; }
            set { Set(() => wCurDateTime, ref _wCurDateTime, value); }
        }

        private decimal? _wAmount;

        public decimal? wAmount {
            get { return _wAmount; }
            set { Set(() => wAmount, ref _wAmount, value); }
        }

        private decimal? _wTotalAmount;

        public decimal? wTotalAmount {
            get { return _wTotalAmount; }
            set { Set(() => wTotalAmount, ref _wTotalAmount, value); }
        }




        public int wTotalShowTime {
            get { return __wTotalShowTime; }
        }


        private int __wShowTime = -1;

        public int wShowTime {
            get { return __wShowTime; }
            set {
                Set(() => wShowTime, ref __wShowTime, value);
                RaisePropertyChanged("wShowTimeInfo");
            }
        }




        public string wShowTimeInfo {
            get {
                if (wShowTime <= 0) {
                    return string.Empty;
                }
                return string.Format("{0} / {1}",  wShowTime, wTotalShowTime);
            }

        }


        private Visibility _VisTotalAmount = Visibility.Visible;
        public Visibility VisTotalAmount { get { return _VisTotalAmount; } set { Set(() => VisTotalAmount, ref _VisTotalAmount, value); } }

        private Visibility _VisBordTotal = Visibility.Visible;
        public Visibility VisBordTotal { get { return _VisBordTotal; } set { Set(() => VisBordTotal, ref _VisBordTotal, value); } }


        private Visibility _VisRolling = Visibility.Visible;
        public Visibility VisRolling { get { return _VisRolling; } set { Set(() => VisRolling, ref _VisRolling, value); } }

        private string __TitleName;

        public string TitleName {
            get { return __TitleName; }
            set { Set(() => TitleName, ref __TitleName, value); }
        }


        #endregion

        #region ICommand

        private ICommand _CanCommonLoad;
        public ICommand CanCommonLoad {
            get {
                return _CanCommonLoad ?? new RelayCommand<object>(OnCanCommonLoad);
            }
        }

        private ICommand _CanCageLoad;
        public ICommand CanCageLoad {
            get {
                return _CanCageLoad ?? new RelayCommand<object>(OnCanCageLoad);
            }
        }

        #endregion ICommand

        #region private functions


        private void StartServer() {
            Task.Run(() => {
                try {
                    if (__pipeServer == null) {
                        __pipeServer = new NamedPipeServerStream(__monitorServerPipeName);
                    }

                    // StreamWriter writer = new StreamWriter(server);
                    while (true) {
                        __pipeServer.WaitForConnection();
                        StreamReader reader = new StreamReader(__pipeServer);
                        string _strDualMonData = reader.ReadLine();

                        if (!string.IsNullOrEmpty(_strDualMonData)) {
                            try {
                                App.Current.Dispatcher.Invoke(
                                                      new Action(() => {
                                                          AgentInfo = ChangeClass(_strDualMonData);
                                                          LoadAgent();
                                                      }),
                                                      DispatcherPriority.ApplicationIdle);
                            } catch (Exception _ex) {
                                MessageBox.Show(_ex.Message);
                            }
                        }

                        __pipeServer.Disconnect();
                    }
                } catch (Exception _ex) {
                    MessageBox.Show(_ex.Message);
                }
            });

        }

        private void SendMonitorPipeIdToRollsmary() {
            DualMonDataModel _data = new DualMonDataModel() { wMsgType = "SEND_PIPEID" };
            SendClientPipeMsg(_data);
        }

        private void StartClientToGetPhotoMsg() {
            Task.Delay(2000);
            Task.Run(() => {
                try {

                    DualMonDataModel _data = new DualMonDataModel() { wMsgType = "IMG_URL" };
                    SendClientPipeMsg(_data);
                } catch (Exception _ex) {

                }
            });
        }

        public void SendClientPipeMsg(DualMonDataModel data) {
            NamedPipeClientStream _client = null;
            StreamWriter _writer = null;
            try {
                _client = new NamedPipeClientStream(".", __rollsMarryClientPipeName);
                _client.Connect(100);
                _writer = new StreamWriter(_client);
                if (true) {
                    _writer.AutoFlush = true;
                    _writer.WriteLine(SeriaDualMonData(data));

                }
            } catch (Exception _ex) {
                // MessageBox.Show(_ex.Message);
            }
            if (_writer != null) {
                _writer.Close();
            }
            if (_client != null) {
                _client.Close();
            }


        }

        private void PreLoad() {
            __monitorServerPipeName = MonitorUtil.GetMonitorPipeName();
            __rollsMarryClientPipeName = MonitorUtil.GetRollsmaryPipName();
            GetImage();
        }

        private void OnCanCommonLoad(object obj) {
            __svLoremCommon = obj as ScrollViewer;
            var canvas = (Panel)((ContentControl)__svLoremCommon).Content;
            var sbMarquee = canvas.Resources["Marquee2"] as Storyboard;
            var daMarquee = sbMarquee.Children[0] as DoubleAnimation;
            var txtLoremCommon = canvas.Children[0] as TextBlock;
            if (txtLoremCommon.ActualWidth <= canvas.Width) return;

            const double speed = 60;
            daMarquee.To = -txtLoremCommon.ActualWidth * 0.9;
            daMarquee.Duration = new Duration(TimeSpan.FromSeconds(txtLoremCommon.ActualWidth / speed));
            sbMarquee.Begin();
        }

        private void OnCanCageLoad(object obj) {
            __svLoremCage = obj as ScrollViewer;
            var canvas = (Panel)((ContentControl)__svLoremCage).Content;
            var sbMarquee = (Storyboard)canvas.Resources["Marquee"] as Storyboard;
            var daMarquee = sbMarquee.Children[0] as DoubleAnimation;
            var txtLoremCage = canvas.Children[0] as TextBlock;
            if (txtLoremCage.ActualWidth <= canvas.Width) return;

            const double speed = 40;
            daMarquee.To = -txtLoremCage.ActualWidth * 0.9;
            daMarquee.Duration = new Duration(TimeSpan.FromSeconds(txtLoremCage.ActualWidth / speed));
            sbMarquee.Begin();

        }

        private void __timer_Tick(object sender, EventArgs e) {
            ClearData();
        }
        private void __timerShowSec_Tick(object sender, EventArgs e) {
            wShowTime = wShowTime - 1;
        }
        private void ClearData() {
            __timer.Stop();
            __timerShowSec.Stop();
            txtRolling = txtTranRolling = string.Empty;
            VisRolling = VisTotalAmount = VisBordTotal = Visibility.Collapsed;

            wAgentCode = string.Empty;
            wAgentCName = string.Empty;
            wAmount = null;
            wTotalAmount = null;
            wShowTime = -1;
        }

        private void SetData() {
            if (AgentInfo == null) {
                AgentInfo = new DualMonDataModel();
            }
            wAgentCode = AgentInfo.wAgentCode;
            wAgentCName = AgentInfo.wAgentCName;
            wAmount = AgentInfo.wAmount;
            wTotalAmount = AgentInfo.wTotalAmount;
            __timer.Start();
            ShowTime();

        }
        private  void ShowTime() {
            wShowTime = __wTotalShowTime;
            __timerShowSec.Start();

        }

        private void GetImage() {
            try {
                __imgs = new List<BitmapImage>();
                //spVideo.Children.Clear();
                if (AgentInfo != null && Directory.Exists(AgentInfo.wImgURL)) {
                    __photoIndex = 0;
                    __filePath = AgentInfo.wImgURL + @"\";

                    System.IO.DirectoryInfo di = new System.IO.DirectoryInfo(__filePath);
                    FileInfo[] fis = di.GetFiles();
                    if (fis == null) {
                        //MessageBox.Show("没有图片！");
                        //App.Current.Shutdown();
                    } else {
                        List<string> photos = new List<string>();
                        foreach (FileInfo fi in fis) {

                            //这里直接获取图片文件名，包括扩展名，方便在图片控件中直接绑定
                            if (fi.Name.Contains(".jpg")) {
                                string path = __filePath + fi.Name;
                                photos.Add(path);
                            }
                        }

                        if (photos.Count > 0) {
                            for (int i = 0; i < photos.Count; i++) {
                                BitmapImage bitMap = new BitmapImage(new Uri(photos[i], UriKind.Absolute));
                                __imgs.Add(bitMap);
                            }
                        }
                        if (photos.Count > 0) {
                            ImgUrl = __imgs[0];
                            //首次加载第一张图片
                            __photoIndex += 1;
                        }
                    }
                } else {
                    //此时是从数据流中获取图片
                    __photoIndex = 0;
                    if (!string.IsNullOrEmpty(__filePath)) {
                        // for (int i = 1; i <= 12; i++) {
                        // string photoURL = __filePath + i.ToString() + ".jpg";
                        //修改爲僅一個Resources Photo
                        string photoURL = __filePath + ".jpg";
                        BitmapImage bitmap = new BitmapImage();
                        using (Stream s = Application.GetResourceStream(new Uri(photoURL, UriKind.RelativeOrAbsolute)).Stream) {
                            bitmap.BeginInit();
                            bitmap.CacheOption = BitmapCacheOption.OnLoad;
                            bitmap.StreamSource = s;
                            bitmap.EndInit();
                        }
                        __imgs.Add(bitmap);
                        //}
                    }

                    ImgUrl = __imgs[0];
                    __photoIndex += 1;
                }
                __timerImage.Start();
            } catch (Exception _ex) {
                MessageBox.Show(_ex.Message);
            }
        }

        private void __timerImage_Tick(object sender, EventArgs e) {
            __photoIndex += 1;
            if (__photoIndex >= __imgs.Count)
                __photoIndex = 0;
            ImgUrl = __imgs[__photoIndex];
        }


        private DualMonDataModel ChangeClass(string s) {
            try {
                if (!string.IsNullOrEmpty(s)) {
                    XmlDocument xdoc = new XmlDocument();
                    xdoc.LoadXml(s);
                    XmlNodeReader reader = new XmlNodeReader(xdoc.DocumentElement);
                    XmlSerializer ser = new XmlSerializer(typeof(DualMonDataModel));
                    object obj = ser.Deserialize(reader);
                    return (DualMonDataModel)obj;
                } else {
                    return null;
                }
            } catch (Exception ex) {
                MessageBox.Show(ex.Message);
                return null;
            }
        }

        private static string SeriaDualMonData(DualMonDataModel data) {
            XmlSerializer _s = new XmlSerializer(typeof(DualMonDataModel));
            System.IO.StringWriter _w = new System.IO.StringWriter();
            _s.Serialize(_w, data);
            string _rtn = _w.ToString();
            _rtn = _rtn.Replace(System.Environment.NewLine, "");
            return _rtn;
        }

        private void LoadAgent() {
            try {
                ClearData();
                if (AgentInfo.wMsgType == "IMG_URL") {
                    if (string.IsNullOrEmpty(__firstRollsmaryKey)) {
                        __firstRollsmaryKey = AgentInfo.wRollsMaryForMoniterKey;
                    }
                    //只第一次啓動的才更新
                    if (string.IsNullOrEmpty(__firstRollsmaryKey) || __firstRollsmaryKey == AgentInfo.wRollsMaryForMoniterKey) {
                        CompCName = AgentInfo.wMsgInfo ?? string.Empty;
                        __pCompNo = CompCName;
                        GetImage();
                    } else {
                        CompCName = __pCompNo + "(" + (AgentInfo.wMsgInfo ?? string.Empty) + "不是第一次啓動，不更換圖片)";
                    }

                } else if (AgentInfo.wMsgType == "CLOSEMONITOR") {
                    //if (__firstRollsmaryKey == AgentInfo.wRollsMaryForMoniterKey) {
                    //    string endPointAddress = MonitorUtil.GetWcfKey();
                    // if (endPointAddress.StartsWith("http://localhost/RollsMary.Wcf/")) {
                    Application.Current.Shutdown();
                    // }                
                    //}
                } else if (AgentInfo.wMsgType == "LoremCage") {
                    //string _message = e.Message.Replace("[LoremCage]", "").Replace(Environment.NewLine, "   ");
                    if (AgentInfo.wMsgInfo != txtLoremCage) {
                        txtLoremCage = AgentInfo.wMsgInfo;
                        OnCanCageLoad(__svLoremCage);
                    }
                } else if (AgentInfo.wMsgType == "LoremCommon") {
                    //string _message = e.Message.Replace("[LoremCommon]", "").Replace(Environment.NewLine, "   ");
                    if (AgentInfo.wMsgInfo != txtLoremCommon) {
                        txtLoremCommon = AgentInfo.wMsgInfo;
                        OnCanCommonLoad(__svLoremCommon);
                    }
                } else {

                    if (AgentInfo.wType == "IOU") {
                        txtRolling = (AgentInfo.wTranType.EndsWith("O") ? Lang.txtIOUAmount_O : Lang.txtIOUAmount_R);
                        txtTranRolling = Lang.txtIOUTotalAmount;

                    } else if (AgentInfo.wType == "CHIP_B") {
                        txtRolling = (AgentInfo.wTranType == "CS" ? Lang.txtChipAmount_CS : Lang.txtChipAmount_CR);
                        txtTranRolling = Lang.txtChipTotalAmount;
                    } else if (AgentInfo.wType == "ROLLING") {
                        txtRolling = Lang.txtRolling;
                        txtTranRolling = Lang.txtTranRolling;
                    }

                    //Display
                    VisTotalAmount = VisBordTotal = (AgentInfo.wTotalAmount == null ? Visibility.Collapsed : Visibility.Visible);
                    if (AgentInfo.wAmount != null) {
                        AgentInfo.wAmount = (AgentInfo.wAmount ?? 0) / 10000.0000M;
                        VisRolling = Visibility.Visible;
                    }
                    if (AgentInfo.wTotalAmount != null) {
                        AgentInfo.wTotalAmount = (AgentInfo.wTotalAmount ?? 0) / 10000.00000M;
                    }

                    SetData();

                }
            } catch (Exception _ex) {
                MessageBox.Show(_ex.Message);
            } finally {
                // MessageBox.Show(AgentInfo.wMsgType);
            }
        }

        #endregion
    }
}
