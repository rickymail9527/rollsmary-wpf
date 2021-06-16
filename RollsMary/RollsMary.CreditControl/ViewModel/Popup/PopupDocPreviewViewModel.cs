using GalaSoft.MvvmLight.Command;
using Microsoft.Win32;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.CreditControl.CreditControlService;
using RollsMary.CreditControl.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media.Imaging;
using System.Windows.Threading;

namespace RollsMary.CreditControl.ViewModel.Popup {
    public class PopupDocPreviewViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupDocPreviewViewModel>(TypeKey);
        }

        #region properties

        private CreditControlRepository __repository = new CreditControlRepository();
        private bool userIsDraggingSlider = false;

        #endregion

        #region constructor

        public PopupDocPreviewViewModel() {
        }
        #endregion constructor

        #region getter and setter
        private MediaElement _player;
        public MediaElement Player {
            get { return _player; }
            set {
                Set(() => Player, ref _player, value);
            }
        }

        private BitmapSource _wPhoto;
        public BitmapSource wPhoto {
            get { return _wPhoto; }
            set {
                Set(() => wPhoto, ref _wPhoto, value);
            }
        }

        private byte[] _bytePhoto;
        public byte[] wBytePhoto {
            get { return _bytePhoto; }
            set {
                Set(() => wBytePhoto, ref _bytePhoto, value);
            }
        }

        private string _wFilePath;
        public string wFilePath {
            get { return _wFilePath; }
            set {
                Set(() => wFilePath, ref _wFilePath, value);
            }
        }

        public string __wFileName;
        public string wFileName {
            get { return __wFileName; }
            set {
                Set(() => wFileName, ref __wFileName, value);
            }
        }

        private string _wDesc;
        public string wDesc {
            get { return _wDesc; }
            set {
                Set(() => wDesc, ref _wDesc, value);
            }
        }

        private string _wCategory;
        public string wCategory {
            get { return _wCategory; }
            set {
                Set(() => wCategory, ref _wCategory, value);
            }
        }

        private string __wRefTable;
        public string wRefTable {
            get { return __wRefTable; }
            set { Set(() => wRefTable, ref __wRefTable, value); }
        }

        private string __wType;
        public string wType {
            get { return __wType; }
            set {
                Set(() => wType, ref __wType, value);
            }
        }

        private long _RowID = 0;
        public long RowID {
            get { return _RowID; }
            set {
                Set(() => RowID, ref _RowID, value);
            }
        }

        private string _wFileExtension;
        public string wFileExtension {
            get { return _wFileExtension; }
            set {
                Set(() => wFileExtension, ref _wFileExtension, value);
            }
        }

        private List<byte[]> _allBytePhotos;
        public List<byte[]> AllBytePhotos {
            get { return _allBytePhotos; }
            set {
                Set(() => AllBytePhotos, ref _allBytePhotos, value);
            }
        }

        private string _RefRID;
        public string RefRID {
            get { return _RefRID; }
            set {
                Set(() => RefRID, ref _RefRID, value);
            }
        }

        DispatcherTimer timer = new DispatcherTimer();

        private MediaElement _mediaElementObject;
        public MediaElement MediaElementObject {
            get { return _mediaElementObject; }
            set { _mediaElementObject = value; RaisePropertyChanged(); }
        }

        private Slider _sliProgress;
        public Slider SliProgress {
            get {
                if (_sliProgress == null) {
                    _sliProgress = new Slider();
                    _sliProgress.ValueChanged += _sliProgress_ValueChanged;
                    _sliProgress.GotMouseCapture += _sliProgress_GotMouseCapture;
                    _sliProgress.LostMouseCapture += _sliProgress_LostMouseCapture;
                }
                return _sliProgress;
            }
        }

        private void _sliProgress_GotMouseCapture(object sender, MouseEventArgs e) {
            userIsDraggingSlider = true;
            MediaPause();
        }

        private void _sliProgress_LostMouseCapture(object sender, MouseEventArgs e) {
            userIsDraggingSlider = false;
            MediaElementObject.Position = TimeSpan.FromSeconds(SliProgress.Value);
            MediaPlay();
        }

        private void _sliProgress_ValueChanged(object sender, RoutedPropertyChangedEventArgs<double> e) {
            ProgressStatus = TimeSpan.FromSeconds(SliProgress.Value).ToString(@"hh\:mm\:ss") + " / " + TimeSpan.FromSeconds(SliProgress.Maximum).ToString(@"hh\:mm\:ss");
        }

        private string _tmpFilePath;
        public string TmpFilePath {
            get { return _tmpFilePath; }
            set {
                Set(() => TmpFilePath, ref _tmpFilePath, value);
            }
        }

        private Visibility _photoDocVisibility = Visibility.Visible;
        public Visibility PhotoDocVisibility {
            get { return _photoDocVisibility; }
            set {
                Set(() => PhotoDocVisibility, ref _photoDocVisibility, value);
            }
        }

        private Visibility _recordDocVisibility = Visibility.Collapsed;
        public Visibility RecordDocVisibility {
            get { return _recordDocVisibility; }
            set {
                Set(() => RecordDocVisibility, ref _recordDocVisibility, value);
            }
        }

        private Visibility _webDocVisibility = Visibility.Collapsed;
        public Visibility WebDocVisibility {
            get { return _webDocVisibility; }
            set {
                Set(() => WebDocVisibility, ref _webDocVisibility, value);
            }
        }

        private WebBrowser _webDoc;
        public WebBrowser WebDoc {
            get { return _webDoc; }
            set {
                Set(() => WebDoc, ref _webDoc, value);
            }
        }

        private int _minHeight = 200;
        public int MinHeight {
            get { return _minHeight; }
            set {
                Set(() => MinHeight, ref _minHeight, value);
            }
        }

        private int _minWidth = 200;
        public int MinWidth {
            get { return _minWidth; }
            set {
                Set(() => MinWidth, ref _minWidth, value);
            }
        }

        private string _progressStatus = "00:00:00 / 00:00:00";
        public string ProgressStatus {
            get { return _progressStatus; }
            set {
                Set(() => ProgressStatus, ref _progressStatus, value);
            }
        }

        private ICommand _playCommand;
        public ICommand PlayCommand {
            get {
                if (_playCommand == null) {
                    _playCommand = new RelayCommand(() => MediaPlay());
                }
                return _playCommand;
            }
        }

        private ICommand _stopCommand;
        public ICommand StopCommand {
            get {
                if (_stopCommand == null) {
                    _stopCommand = new RelayCommand(() => MediaStop());
                }
                return _stopCommand;
            }
        }

        private ICommand _pauseCommand;
        public ICommand PauseCommand {
            get {
                if (_pauseCommand == null) {
                    _pauseCommand = new RelayCommand(() => MediaPause());
                }
                return _pauseCommand;
            }
        }
        #endregion getter and setter

        #region public functions

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPLIST;
            ModuleTitle = "";
            TitleName = Lang.global_btnPreview;

            base.Set_ViewModel();
        }

        private void timer_Tick(object sender, EventArgs e) {
            if ((MediaElementObject.Source != null) && (MediaElementObject.NaturalDuration.HasTimeSpan) && (!userIsDraggingSlider)) {
                SliProgress.Minimum = 0;
                SliProgress.Maximum = MediaElementObject.NaturalDuration.TimeSpan.TotalSeconds;
                SliProgress.Value = MediaElementObject.Position.TotalSeconds;
            }
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.ExportCommand, false);
            wBytePhoto = (((UploadFileModel)ParamIn).wByteFile);
            wFileName = (((UploadFileModel)ParamIn).wFileName);
            wFilePath = (((UploadFileModel)ParamIn).wFile);
            wFileExtension = (((UploadFileModel)ParamIn).wFileExt);
            wDesc = (((UploadFileModel)ParamIn).wDesc);
            wCategory = (((UploadFileModel)ParamIn).wCategory);
            RowID = (((UploadFileModel)ParamIn).RowID);
            RefRID = (((UploadFileModel)ParamIn).wRefRID);
            AllBytePhotos = ((UploadFileModel)ParamIn).pAllByteFiles;
            wRefTable = ((UploadFileModel)ParamIn).wRefTable;
            wType = ((UploadFileModel)ParamIn).wType;

            string[] formats = new string[] { "jpg", "png", "gif", "jpeg" };

            if (wType != FileType.RECORD.ToString()) {
                RecordDocVisibility = Visibility.Collapsed;
                MinHeight = 500;
                MinWidth = 400;

                if (formats.Contains(wFileExtension)) {
                    PhotoDocVisibility = Visibility.Visible;
                    WebDocVisibility = Visibility.Collapsed;

                    LoadPhoto();
                } else {
                    PhotoDocVisibility = Visibility.Collapsed;
                    WebDocVisibility = Visibility.Visible;

                    LoadWebDoc();
                }
            } else {
                PhotoDocVisibility = Visibility.Collapsed;
                RecordDocVisibility = Visibility.Visible;

                MinHeight = 30;
                MinWidth = 30;

                LoadMedia();
            }

            base.Preload();
        }

        public override void Run_ListViewExportCommand(object pListView) {
            base.Base_ListViewExport<GetAgentCredit_AgentCodeInResult>(pListView);
        }

        #endregion public functions

        #region private functions
        public void LoadPhoto() {
            if (wBytePhoto != null) {
                if (wBytePhoto.Length > 0) {
                    var _image = new BitmapImage();
                    using (var _ms = new MemoryStream(wBytePhoto)) {
                        _image.BeginInit();
                        _image.CacheOption = BitmapCacheOption.OnLoad; // here
                        _image.StreamSource = _ms;
                        _image.EndInit();
                    }
                    wPhoto = _image;
                }
            }
        }

        public void LoadWebDoc() {
            try {
                WebDoc = new WebBrowser();
                byte[] _byteFile = Download(RefRID, RowID);

                if (_byteFile != null) {
                    using (var _ms = new MemoryStream(wBytePhoto)) {
                        string _tmpPath = Path.GetTempPath();

                        SaveFileDialog file = new SaveFileDialog();
                        TmpFilePath = _tmpPath + wFileName + "." + wFileExtension;
                        File.WriteAllBytes(TmpFilePath, _byteFile);

                        WebDoc.BeginInit();
                        WebDoc.Navigate(new Uri(TmpFilePath));
                        WebDoc.EndInit();
                    }

                    _byteFile = new byte[0];
                }
            } catch (Exception e) {
                if (!string.IsNullOrEmpty(TmpFilePath)) {
                    File.Delete(TmpFilePath);
                }
            } finally {
                if (!wFileExtension.ToUpper().Equals("PDF")) {
                    WebDoc.Dispose();
                }
            }
        }

        public void LoadMedia() {
            try {
                timer.Interval = TimeSpan.FromSeconds(1);
                timer.Tick += timer_Tick;
                timer.Start();

                MediaElementObject = new MediaElement();
                byte[] _byteFile = Download(RefRID, RowID);

                if (_byteFile != null) {
                    using (var _ms = new MemoryStream(_byteFile)) {
                        string _tmpPath = Path.GetTempPath();

                        SaveFileDialog file = new SaveFileDialog();
                        TmpFilePath = _tmpPath + wFileName + "." + wFileExtension;
                        File.WriteAllBytes(TmpFilePath, _byteFile);

                        MediaElementObject.BeginInit();
                        MediaElementObject.LoadedBehavior = MediaState.Manual;
                        MediaElementObject.UnloadedBehavior = MediaState.Manual;
                        MediaElementObject.Source = new Uri(TmpFilePath);
                        MediaElementObject.EndInit();
                    }
                }

                _byteFile = new byte[0];
            } catch (Exception e) {
                if (!string.IsNullOrEmpty(TmpFilePath)) {
                    File.Delete(TmpFilePath);
                }
            }

        }

        public void MediaPlay() {
            MediaElementObject.Play();
        }

        public void MediaStop() {
            MediaElementObject.Stop();
        }

        public void MediaPause() {
            MediaElementObject.Pause();
        }
        #endregion


        public override bool Before_CloseCommand() {
            try {
                if (WebDoc != null) {
                    WebDoc.Dispose();
                }

                if (!string.IsNullOrEmpty(TmpFilePath)) {
                    File.Delete(TmpFilePath);
                }
            } finally {
                if (MediaElementObject != null) {
                    if (MediaElementObject.Source != null) {
                        timer.Stop();
                        timer.Tick -= timer_Tick;
                        MediaElementObject.Stop();

                        MediaElementObject.Close();
                        MediaElementObject.Source = null;
                        MediaElementObject = null;
                    }
                }
            }

            return base.Before_CloseCommand();
        }
    }
}
