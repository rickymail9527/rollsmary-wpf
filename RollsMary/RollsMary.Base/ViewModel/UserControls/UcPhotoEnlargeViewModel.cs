using GalaSoft.MvvmLight.Command;
using Microsoft.Win32;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Media.Imaging;

namespace RollsMary.Base.ViewModel.UserControls {

    public class UcPhotoEnlargeViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcPhotoEnlargeViewModel>(TypeKey);
        }

        public Service.BaseRepository __repository = new Service.BaseRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCPHOTOENLARGE;
            ModuleTitle = "Uc Photo Enlarge";
        }

        public override void Preload() {
            //wBytePhoto = (((UploadFileModel)ParamIn).wByteFile);
            IsSUNERPDB = (((UploadFileModel)ParamIn).pIsSUNERPDB);
            wFilePath = (((UploadFileModel)ParamIn).wFile);
            wFileExtension = (((UploadFileModel)ParamIn).wFileExt);
            wDesc = (((UploadFileModel)ParamIn).wDesc);
            wCategory = (((UploadFileModel)ParamIn).wCategory);
            RowID = (((UploadFileModel)ParamIn).RowID);
            AllBytePhotos = ((UploadFileModel)ParamIn).pAllByteFiles;
            wRefTable = ((UploadFileModel)ParamIn).wRefTable;
            wType = ((UploadFileModel)ParamIn).wType;
            wPhotoGuid = ((UploadFileModel)ParamIn).pPhotoGuid;

            if (AllBytePhotos != null && AllBytePhotos.Count > 0) {
                CurrentPosition = ((UploadFileModel)ParamIn).pCurrentPosition;
                if (AllBytePhotos.Count > 1) {
                    PhotoCount = AllBytePhotos.Count;
                    RaisePropertyChanged("wNumOfPhoto");
                    if (wRefTable == "mAgent")
                        VisPhotoType = Visibility.Visible;
                    else
                        VisNextButton = Visibility.Visible;
                }
            }
            if (((UploadFileModel)ParamIn).wDocumentByCategoryTypeLst != null) {
                VisPhotoLst = Visibility.Visible;
                ImageLst = ((UploadFileModel)ParamIn).wDocumentByCategoryTypeLst;

                foreach (var item in ImageLst) {
                    if (item.wFileDataByte.Length > 0) {
                        var _image = new BitmapImage();
                        using (var _ms = new MemoryStream(item.wFileDataByte)) {
                            _image.BeginInit();
                            _image.CacheOption = BitmapCacheOption.OnLoad; // here
                            _image.StreamSource = _ms;
                            _image.EndInit();
                        }
                        item.WateMarkPhoto = Share.Utils.AddWatermark(_image, LoginInfo.wUserId, Color.FromRgb(42, 46, 53));
                    }
                }
            }
            IsManage = (ParamIn.bActionType == ActionType.EDIT) ? true : false;
            //LoadPhoto();
            DisplayOrgSize(wPhotoGuid, RowID);

            foreach (CommandLst command in Enum.GetValues(typeof(CommandLst))) {
                Set_CommandEnable(command, true, false);
            }

            IsShowAddCommand = ((UploadFileModel)ParamIn).pIsShowAddCommand;
            IsShowDelCommand = ((UploadFileModel)ParamIn).pIsShowDelCommand;
            base.Preload();
        }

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
                    wPhoto = Share.Utils.AddWatermark(_image, LoginInfo.wUserId, null);
                }
            }
        }

        //private BitmapSource AddWatermark(BitmapSource image, string watermarkText) {

        //    Brush _textColor = new SolidColorBrush(Color.FromArgb(30, 0, 0, 0));
        //    double _lineLenght = Math.Sqrt(Math.Pow(image.Width, 2) + Math.Pow(image.Height, 2));
        //    double emSize = (_lineLenght / 48) * (96.0 / 72.0);
        //    double _interval = _lineLenght / 8;


        //    var orgText = new FormattedText(
        //        watermarkText,
        //        CultureInfo.InvariantCulture,
        //        FlowDirection.LeftToRight,
        //        new Typeface("微軟正黑體"),
        //        emSize,
        //        _textColor);

        //    var _rtnStr = watermarkText;
        //    var visual = new DrawingVisual();
        //    var RT = new RotateTransform(45.0, image.Width / 2, image.Height / 2);

        //    for (double i = 0; i <= _lineLenght; i = i + orgText.Width) {
        //        _rtnStr += " " + watermarkText;
        //    }

        //    var text = new FormattedText(
        //        _rtnStr,
        //        CultureInfo.InvariantCulture,
        //        FlowDirection.LeftToRight,
        //        new Typeface("微軟正黑體"),
        //        emSize,
        //        _textColor);

        //    var textLocation = new Point(-orgText.Width, -_interval);

        //    using (var drawingContext = visual.RenderOpen()) {
        //        drawingContext.DrawImage(image, new Rect(0, 0, image.Width, image.Height));
        //        drawingContext.PushTransform(RT);

        //        for (double h = 0; h <= _lineLenght; h = h + _interval) {
        //            drawingContext.DrawText(text, textLocation);

        //            textLocation.Y += _interval;
        //        }
        //    }

        //    var bitmap = new RenderTargetBitmap(image.PixelWidth, image.PixelHeight,
        //                                        image.DpiX, image.DpiY, PixelFormats.Default);
        //    bitmap.Render(visual);
        //    return bitmap;
        //}

        private RelayCommand _downloadPhotoCommand;
        private RelayCommand _closeCommand;
        private RelayCommand _prevPhotoCommand;
        private RelayCommand _nextPhotoCommand;
        private RelayCommand _clockwiseCommand;
        private RelayCommand _antiClockwiseCommand;
        private RelayCommand _confirmCommand;
        private Grid _grdImage;
        private byte[] _bytePhoto;
        private string _wPhotoGuid;
        private string _wFilePath;
        private string _wDesc;
        private string _wCategory;
        private long _RowID = 0;
        private BitmapSource _wPhoto;
        private string _wFileExtension;
        private List<byte[]> _allBytePhotos;
        private int _currentPosition = 0;
        private Visibility _visNextButton = Visibility.Collapsed;
        private Visibility _visPhotoType = Visibility.Collapsed;
        private Visibility __visPhotoLst = Visibility.Collapsed;
        private bool __isModified = false;
        private int __photoCount = 0;


        /// <summary>
        /// 用於設置是否顯示UcPhotoEnlargeViewModel的AddCommand
        /// </summary>
        private bool __IsShowAddCommand = true;
        public bool IsShowAddCommand {
            get { return __IsShowAddCommand; }
            set {
                Set(() => IsShowAddCommand, ref __IsShowAddCommand, value);
                if (__IsShowAddCommand) {
                    Set_CommandEnable(CommandLst.AddCommand, true, true);
                } else {
                    Set_CommandEnable(CommandLst.AddCommand, false, true);
                }
            }
        }

        /// <summary>
        /// 用於設置是否顯示UcPhotoEnlargeViewModel的DelCommand
        /// </summary>
        private bool __IsShowDelCommand = true;
        public bool IsShowDelCommand {
            get { return __IsShowDelCommand; }
            set {
                Set(() => IsShowDelCommand, ref __IsShowDelCommand, value);
                if (__IsShowDelCommand) {
                    Set_CommandEnable(CommandLst.DelCommand, true, true);
                } else {
                    Set_CommandEnable(CommandLst.DelCommand, false, true);
                }
            }
        }

        public RelayCommand<Visual> PrintCommand {
            get {
                return new RelayCommand<Visual>(image => {
                    PrintDialog _dialog = new PrintDialog();
                    if (_dialog.ShowDialog() != true) { return; }

                    _dialog.PrintVisual(image, "Print Image");
                });
            }
        }

        public RelayCommand DownloadPhotoCommand {
            get {
                if (_downloadPhotoCommand == null) {
                    _downloadPhotoCommand = new RelayCommand(OnDownloadPhotoCommand);
                }
                return _downloadPhotoCommand;
            }
        }

        public ICommand CloseCommand {
            get {
                if (_closeCommand == null) {
                    _closeCommand = new RelayCommand(OnCloseCommand);
                }
                return _closeCommand;
            }
        }

        public ICommand PrevPhotoCommand {
            get {
                if (_prevPhotoCommand == null) {
                    _prevPhotoCommand = new RelayCommand(OnPrevPhotoCommand);
                }
                return _prevPhotoCommand;
            }
        }

        public ICommand NextPhotoCommand {
            get {
                if (_nextPhotoCommand == null) {
                    _nextPhotoCommand = new RelayCommand(OnNextPhotoCommand);
                }
                return _nextPhotoCommand;
            }
        }

        public ICommand ClockwiseCommand {
            get {
                if (_clockwiseCommand == null) {
                    _clockwiseCommand = new RelayCommand(OnClockwiseCommand);
                }
                return _clockwiseCommand;
            }
        }

        public ICommand AntiClockwiseCommand {
            get {
                if (_antiClockwiseCommand == null) {
                    _antiClockwiseCommand = new RelayCommand(OnAntiClockwiseCommand);
                }
                return _antiClockwiseCommand;
            }
        }

        public ICommand ConfirmCommand {
            get {
                if (_confirmCommand == null) {
                    _confirmCommand = new RelayCommand(OnConfirmCommand);
                }
                return _confirmCommand;
            }
        }

        private RelayCommand __photoTypeCommand;
        public ICommand PhotoTypeCommand {
            get {
                if (__photoTypeCommand == null) {
                    __photoTypeCommand = new RelayCommand(OnPhotoTypeCommand);
                }
                return __photoTypeCommand;
            }
        }
        private RelayCommand __IDTypeCommand;
        public ICommand IDTypeCommand {
            get {
                if (__IDTypeCommand == null) {
                    __IDTypeCommand = new RelayCommand(OnIDTypeCommand);
                }
                return __IDTypeCommand;
            }
        }
        private RelayCommand __passportTypeCommand;
        public ICommand PassportTypeCommand {
            get {
                if (__passportTypeCommand == null) {
                    __passportTypeCommand = new RelayCommand(OnPassportTypeCommand);
                }
                return __passportTypeCommand;
            }
        }
        private RelayCommand __appFormTypeCommand;
        public ICommand AppFormTypeCommand {
            get {
                if (__appFormTypeCommand == null) {
                    __appFormTypeCommand = new RelayCommand(OnAppFormTypeCommand);
                }
                return __appFormTypeCommand;
            }
        }
        private RelayCommand __signatureTypeCommand;
        public ICommand SignatureTypeCommand {
            get {
                if (__signatureTypeCommand == null) {
                    __signatureTypeCommand = new RelayCommand(OnSignatureTypeCommand);
                }
                return __signatureTypeCommand;
            }
        }

        private ICommand __SelectImageCommand;
        public ICommand SelectImageCommand {
            get {
                if (__SelectImageCommand == null) {
                    __SelectImageCommand = new RelayCommand<object>(OnSelectImageCommand);
                }
                return __SelectImageCommand;
            }
        }

        public bool __IsSUNERPDB = false;
        public bool IsSUNERPDB {
            get { return __IsSUNERPDB; }
            set {
                Set(() => IsSUNERPDB, ref __IsSUNERPDB, value);
            }
        }

        public Grid grdImage {
            get { return _grdImage; }
            set {
                Set(() => grdImage, ref _grdImage, value);
            }
        }

        public byte[] wBytePhoto {
            get { return _bytePhoto; }
            set {
                Set(() => wBytePhoto, ref _bytePhoto, value);
            }
        }

        public string wPhotoGuid {
            get { return _wPhotoGuid; }
            set {
                Set(() => wPhotoGuid, ref _wPhotoGuid, value);
            }
        }

        public string __wFileName;
        public string wFileName {
            get { return __wFileName; }
            set {
                Set(() => wFileName, ref __wFileName, value);
            }
        }

        public string wFilePath {
            get { return _wFilePath; }
            set {
                Set(() => wFilePath, ref _wFilePath, value);
            }
        }

        public string wDesc {
            get { return _wDesc; }
            set {
                Set(() => wDesc, ref _wDesc, value);
            }
        }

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

        public long RowID {
            get { return _RowID; }
            set {
                Set(() => RowID, ref _RowID, value);
            }
        }

        public BitmapSource wPhoto {
            get { return _wPhoto; }
            set {
                Set(() => wPhoto, ref _wPhoto, value);
            }
        }

        private BitmapImage __wPhotoImage;
        public BitmapImage wPhotoImage {
            get { return __wPhotoImage; }
            set {
                Set(() => wPhotoImage, ref __wPhotoImage, value);
            }
        }

        public string wFileExtension {
            get { return _wFileExtension; }
            set {
                Set(() => wFileExtension, ref _wFileExtension, value);
            }
        }

        public List<byte[]> AllBytePhotos {
            get { return _allBytePhotos; }
            set {
                Set(() => AllBytePhotos, ref _allBytePhotos, value);
            }
        }

        private bool _isResize = true;
        public bool isResize {
            get { return _isResize; }
            set { Set(() => isResize, ref _isResize, value); }
        }

        private bool __isAutoSave = true;
        public bool IsAutoSave {
            get { return __isAutoSave; }
            set {
                Set(() => IsAutoSave, ref __isAutoSave, value);
            }
        }

        private List<GetDocumentByCategoryTypeResult> __ImageLst;
        public List<GetDocumentByCategoryTypeResult> ImageLst {
            get {
                return __ImageLst;
            }
            set {
                Set(() => ImageLst, ref __ImageLst, value);
            }
        }

        //private List<byte[]> __IDPhotoList;

        //public List<byte[]> IDPhotoList {
        //    get { return __IDPhotoList; }
        //    set { Set(() => IDPhotoList, ref __IDPhotoList, value); }
        //}

        //private List<byte[]> __PassportPhotoList;
        //public List<byte[]> PassportPhotoList {
        //    get { return __PassportPhotoList; }
        //    set { Set(() => PassportPhotoList, ref __PassportPhotoList, value); }
        //}

        //private List<byte[]> __AgentPhotoList;
        //public List<byte[]> AgentPhotoList {
        //    get { return __AgentPhotoList; }
        //    set { Set(() => AgentPhotoList, ref __AgentPhotoList, value); }
        //}

        //private List<byte[]> __ApplicationList;
        //public List<byte[]> ApplicationList {
        //    get { return __ApplicationList; }
        //    set { Set(() => ApplicationList, ref __ApplicationList, value); }
        //}

        //private List<byte[]> __SignatureList;
        //public List<byte[]> SignatureList {
        //    get { return __SignatureList; }
        //    set { Set(() => SignatureList, ref __SignatureList, value); }
        //}
        public bool IsEnabledNextButton {
            get {
                if (AllBytePhotos != null && AllBytePhotos.Count > 0 && CurrentPosition + 1 < AllBytePhotos.Count) {
                    return true;
                }
                return false;
            }
        }

        public int PhotoCount {
            get { return __photoCount; }
            set {
                if (value < 0) {
                    value = 0;
                }
                Set(() => CurrentPosition, ref __photoCount, value);
            }
        }

        public int CurrentPosition {
            get { return _currentPosition; }
            set {
                if (value < 0) {
                    value = 0;
                }
                Set(() => CurrentPosition, ref _currentPosition, value);
                RaisePropertyChanged("IsEnabledNextButton");
            }
        }

        public Visibility VisNextButton {
            get { return _visNextButton; }
            set {
                Set(() => VisNextButton, ref _visNextButton, value);
            }
        }

        public Visibility VisPhotoType {
            get { return _visPhotoType; }
            set { Set(() => VisPhotoType, ref _visPhotoType, value); }
        }

        public Visibility VisPhotoLst {
            get { return __visPhotoLst; }
            set { Set(() => VisPhotoLst, ref __visPhotoLst, value); }
        }

        private bool _IsManage = false;
        public bool IsManage {
            get {
                return _IsManage;
            }
            set {
                Set(() => IsManage, ref _IsManage, value);
            }
        }

        private string __wNumOfPhoto;

        public string wNumOfPhoto {
            get {
                __wNumOfPhoto = (CurrentPosition + 1) + " / " + __photoCount;
                return __wNumOfPhoto;
            }
        }

        //private async void OnPrintCommand() {
        //    //return new RelayCommand<Visual>(image => {
        //    //    PrintDialog _dialog = new PrintDialog();
        //    //    if (_dialog.ShowDialog() != true) { return; }

        //    //    _dialog.PrintVisual(image, "Print Image");
        //    //});
        //    try {
        //        PrintDialog _dialog = new PrintDialog();
        //        if (_dialog.ShowDialog() != true) { return; }

        //        StackPanel _myPanel = new StackPanel();

        //        Image _myImage = new Image();

        //        GetDocumentByGuidRp _PhotoRp = await __repository.GetDocumentByGuidAsync(new GetDocumentByGuidRt {
        //            pSizeType = 'O',
        //            pGuid = this.wPhotoGuid

        //        });
        //        if (_PhotoRp.wRecordCount > 0) {
        //            Binary _ImageBin = _PhotoRp.wLst.FirstOrDefault().wFileData;
        //            byte[] imageData = _ImageBin.ToArray();
        //            BitmapSource bitmap = (BitmapSource)new System.Windows.Media.ImageSourceConverter().ConvertFrom(imageData);

        //            bitmap = Share.Utils.AddWatermark(bitmap, LoginInfo.wUserId, null);



        //            //_myImage.Width = 128;
        //            //_myImage.Stretch = Stretch.Uniform;
        //            _myImage.Source = bitmap;
        //        } else {
        //            _myImage.Source = wPhoto;
        //        }
        //        _myPanel.Children.Add(_myImage);

        //        _myPanel.Measure(new Size(_dialog.PrintableAreaWidth, _dialog.PrintableAreaHeight));
        //        _myPanel.Arrange(new Rect(new Point(0, 0), _myPanel.DesiredSize));

        //        _dialog.PrintVisual(_myPanel, "Print Image");
        //    } catch (Exception ex) {
        //        ShowMessage(DialogType.Error, ex.Message);
        //    }
        //}

        private async void OnPrintCommand() {

            try {
                PrintDialog _dialog = new PrintDialog();
                if (_dialog.ShowDialog() != true) { return; }

                StackPanel _myPanel = new StackPanel();

                Image _myImage = new Image();


                if (this.wBytePhoto != null) {

                    BitmapSource bitmap = (BitmapSource)new System.Windows.Media.ImageSourceConverter().ConvertFrom(wBytePhoto);

                    bitmap = Share.Utils.AddWatermark(bitmap, LoginInfo.wUserId, null);


                    _myImage.Source = bitmap;
                } else {
                    _myImage.Source = wPhoto;
                }
                _myPanel.Children.Add(_myImage);

                _myPanel.Measure(new Size(_dialog.PrintableAreaWidth, _dialog.PrintableAreaHeight));
                _myPanel.Arrange(new Rect(new Point(0, 0), _myPanel.DesiredSize));

                _dialog.PrintVisual(_myPanel, "Print Image");
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        //private async void OnDownloadPhotoCommand() {

        //    var dialog = new SaveFileDialog {
        //        DefaultExt = "." + wFileExtension,
        //        Filter = "JPG Images|*.jpg|Png Image (.png)|*.png ",
        //        FilterIndex = 1
        //    };
        //    if (dialog.ShowDialog() ?? false) {
        //        //WriteableBitmap _wb = new WriteableBitmap((grdImage.Background as ImageBrush).ImageSource as BitmapSource);
        //        //MemoryStream _ms = new MemoryStream((Byte[])wBytePhoto);
        //        //MemoryStream _ms = new MemoryStream();
        //        //JpegBitmapEncoder encoder = new JpegBitmapEncoder();

        //        MemoryStream _ms = new MemoryStream();
        //        JpegBitmapEncoder encoder = new JpegBitmapEncoder();

        //        GetDocumentByGuidRp _PhotoRp = await __repository.GetDocumentByGuidAsync(new GetDocumentByGuidRt {
        //            pSizeType = 'O',
        //            pGuid = this.wPhotoGuid

        //        });
        //        try {
        //            if (_PhotoRp.wRecordCount > 0) {
        //                Binary _ImageBin = _PhotoRp.wLst.FirstOrDefault().wFileData;
        //                byte[] imageData = _ImageBin.ToArray();
        //                ImageSourceConverter c = new ImageSourceConverter();
        //                BitmapSource bitmap = (BitmapSource)c.ConvertFrom(imageData);

        //                bitmap = Share.Utils.AddWatermark(bitmap, LoginInfo.wUserId, null);

        //                encoder.Frames.Add(BitmapFrame.Create(bitmap));
        //            } else {
        //                encoder.Frames.Add(BitmapFrame.Create(wPhoto));
        //            }
        //            encoder.Save(_ms);

        //            using (var stream = dialog.OpenFile()) {
        //                var writer = new BinaryWriter(stream);
        //                writer.Write(_ms.ToArray());
        //            }
        //        } catch (Exception ex) {
        //            ShowMessage(DialogType.Error, ex.Message);
        //        }
        //    }
        //}

        private async void OnDownloadPhotoCommand() {

            var dialog = new SaveFileDialog {
                DefaultExt = "." + wFileExtension,
                Filter = "JPG Images|*.jpg|Png Image (.png)|*.png ",
                FilterIndex = 1
            };
            if (dialog.ShowDialog() ?? false) {

                MemoryStream _ms = new MemoryStream();
                JpegBitmapEncoder encoder = new JpegBitmapEncoder();

                try {
                    if (this.wBytePhoto != null) {

                        ImageSourceConverter c = new ImageSourceConverter();
                        BitmapSource bitmap = (BitmapSource)c.ConvertFrom(wBytePhoto);

                        bitmap = Share.Utils.AddWatermark(bitmap, LoginInfo.wUserId, null);

                        encoder.Frames.Add(BitmapFrame.Create(bitmap));
                    } else {
                        encoder.Frames.Add(BitmapFrame.Create(wPhoto));
                    }
                    encoder.Save(_ms);

                    using (var stream = dialog.OpenFile()) {
                        var writer = new BinaryWriter(stream);
                        writer.Write(_ms.ToArray());
                    }
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, ex.Message);
                }
            }
        }

        private void OnCloseCommand() {

        }

        public override void Run_SaveCommand() {
            SaveFile();
            base.Run_SaveCommand();
        }

        public override void Run_AddCommand() {
            PageActionType = ActionType.INSERT;
            OnUploadCommand();
            //SaveFile();
            base.Run_AddCommand();
        }

        public override void Run_DelCommand() {
            PageActionType = ActionType.DELETE;
            SaveFile();
            base.Run_DelCommand();
        }

        public override void Run_PrintCommand() {
            OnPrintCommand();
        }

        public override void Run_ExportCommand() {
            OnDownloadPhotoCommand();
            base.Run_ExportCommand();
        }

        private void OnPrevPhotoCommand() {
            if (CurrentPosition >= 0 && AllBytePhotos != null && AllBytePhotos.Count > 0) {
                CurrentPosition = CurrentPosition - 1 < 0 ? AllBytePhotos.Count - 1 : CurrentPosition - 1;
                wBytePhoto = AllBytePhotos[CurrentPosition];
                LoadPhoto();
                RaisePropertyChanged("wNumOfPhoto");
            }
        }

        private void OnNextPhotoCommand() {
            if (CurrentPosition >= 0 && AllBytePhotos != null && AllBytePhotos.Count > 0) {
                CurrentPosition = CurrentPosition + 1 >= AllBytePhotos.Count ? 0 : CurrentPosition + 1;
                wBytePhoto = AllBytePhotos[CurrentPosition];
                LoadPhoto();
                RaisePropertyChanged("wNumOfPhoto");
            }
        }

        private void OnPhotoTypeCommand() {
            wType = FileType.PHOTO.ToString();
        }

        private void OnIDTypeCommand() {
            wType = FileType.ID.ToString();
        }

        private void OnPassportTypeCommand() {
            wType = FileType.PASSPORT.ToString();
        }

        private void OnAppFormTypeCommand() {
            wType = FileType.APPLICATION.ToString();
        }

        private void OnSignatureTypeCommand() {
            wType = FileType.SIGNATURE.ToString();
        }

        private void OnClockwiseCommand() {
            TransformedBitmap _tb = GenerateConstrainedBitmap(_wPhoto, _wPhoto.PixelWidth, _wPhoto.PixelHeight, true);
            wPhoto = _tb;
            __isModified = true;
        }

        private void OnAntiClockwiseCommand() {
            TransformedBitmap _tb = GenerateConstrainedBitmap(_wPhoto, _wPhoto.PixelWidth, _wPhoto.PixelHeight, false);
            wPhoto = _tb;
            __isModified = true;
        }

        private void OnConfirmCommand() {
            if (__isModified) {
                byte[] _imgBytes = Share.Utils.BitmapSourceToJpegByteArray(wPhoto);
                //wBytePhoto = _imgBytes;
                (((UploadFileModel)ParamIn).wByteFile) = _imgBytes;
                PopupClose(true);
            } else {
                PopupClose(false);
            }
        }

        private TransformedBitmap GenerateConstrainedBitmap(BitmapSource pSourceImage, int pPixelWidth, int pPixelHeight, bool pIsClockwise) {

            int _pixelWidth = pPixelHeight;
            int _pixelHeight = pPixelWidth;

            // Create a transform
            var _transform = new TransformGroup();

            var _rt = new RotateTransform() {
                Angle = pIsClockwise ? 90 : -90,
                CenterX = (_pixelWidth / 2.0),
                CenterY = (_pixelHeight / 2.0)
            };
            _transform.Children.Add(_rt);

            var _st = new ScaleTransform() {
                ScaleX = (float)pPixelHeight / pPixelWidth,
                ScaleY = (float)pPixelWidth / pPixelHeight,
                CenterX = (_pixelWidth / 2.0),
                CenterY = (_pixelHeight / 2.0)
            };

            // Create the TransformedBitmap to use as the Image source.
            TransformedBitmap _tb = new TransformedBitmap();
            _tb.BeginInit();
            _tb.Source = pSourceImage;
            _tb.Transform = _transform;
            _tb.EndInit();
            return _tb;
        }

        private void OnUploadCommand() {
            try {
                OpenFileDialog _fileDialog = new OpenFileDialog();
                _fileDialog.Filter = "Image Files|*.jpg;*.jpeg;*.png";
                var ret = _fileDialog.ShowDialog();
                if (ret != null && ret.Value) {
                    var bi = new BitmapImage();

                    var _url = new Uri(_fileDialog.FileName, UriKind.Absolute);
                    wPhotoImage = new BitmapImage(_url);
                    byte[] _bytes = File.ReadAllBytes(_fileDialog.FileName);//new byte[_fs.Length];
                    wBytePhoto = _bytes;
                    wFileName = Path.GetFileNameWithoutExtension(_fileDialog.FileName);
                    wFileExtension = Path.GetExtension(_fileDialog.FileName);
                    wFileExtension = wFileExtension.Trim('.');

                    //System.Windows.Controls.Image _image = new System.Windows.Controls.Image();
                    //_image.Source = wPhotoImage;

                    //if (isResize) {
                    //    int _longSide = Math.Max(wPhotoImage.PixelHeight, wPhotoImage.PixelWidth);
                    //    double _ratio = (_longSide >= ConstantString.IMAGERESOLUTION) ? (ConstantString.IMAGERESOLUTION / _longSide) : 1;
                    //    wPhotoImage.DecodePixelHeight = (int)(wPhotoImage.PixelHeight * _ratio);
                    //    wPhotoImage.DecodePixelWidth = (int)(wPhotoImage.PixelWidth * _ratio);
                    //    //wPhoto.EndInit();

                    //    byte[] data;
                    //    JpegBitmapEncoder encoder = new JpegBitmapEncoder();
                    //    encoder.Frames.Add(BitmapFrame.Create(wPhotoImage));
                    //    using (MemoryStream ms = new MemoryStream()) {
                    //        encoder.Save(ms);
                    //        data = ms.ToArray();
                    //        wBytePhoto = data;
                    //    }
                    //}
                    if (IsAutoSave) {
                        SaveFile();
                    }
                }
            } catch (Exception _ex) {

                throw;
            }
        }

        //private async void OnSelectImageCommand(object pData) {
        //    GetDocumentByCategoryTypeResult _current = pData as GetDocumentByCategoryTypeResult;
        //    RowID = _current.RowID;
        //    wBytePhoto = _current.wFileDataByte;
        //    wPhotoGuid = _current.wGuid;
        //    LoadPhoto();
        //}
        private async void OnSelectImageCommand(object pData) {
            GetDocumentByCategoryTypeResult _current = pData as GetDocumentByCategoryTypeResult;
            RowID = _current.RowID;
            wBytePhoto = _current.wFileDataByte;
            wPhotoGuid = _current.wGuid;
            LoadPhoto();

            DisplayOrgSize(_current.wGuid, _current.RowID);


        }

        private async void DisplayOrgSize(string pGuid, long pRowID) {
            GetDocumentByGuidRp _PhotoRp;
            if (IsSUNERPDB) {
                _PhotoRp = await __repository.GetDocumentByGuidSUNERPAsync(new GetDocumentByGuidRt {
                    pSizeType = 'O',
                    pGuid = pGuid

                });
            } else {
                _PhotoRp = await __repository.GetDocumentByGuidAsync(new GetDocumentByGuidRt {
                    pSizeType = 'O',
                    pGuid = pGuid

                });
            }
            if (_PhotoRp.wRecordCount > 0) {

                RowID = pRowID;
                wBytePhoto = _PhotoRp.wLst.FirstOrDefault().wFileData.ToArray();
                wPhotoGuid = _PhotoRp.wLst.FirstOrDefault().wGuid;
                LoadPhoto();

            }
        }

        private async void SaveFile() {
            List<GetDocumentResult> photoLst = new List<GetDocumentResult>();
            photoLst.Add(new GetDocumentResult() {
                RowID = PageActionType == ActionType.INSERT ? 0 : RowID,
                wCageCodeIn = LoginInfo.wCageCodeIn,
                wCompNo = LoginInfo.wCompNo,
                wRefTable = wRefTable,
                wRefRID = Convert.ToInt64(((UploadFileModel)ParamIn).wRefRID),//Convert.ToInt64(UcAgentVM.wAgentCodeIn),
                wStatus = 'A',
                wType = wType,//FileType.DOC.ToString(),
                wUpdDt = DateTime.UtcNow.AddHours(8),
                wCategory = wCategory,
                wDesc = "",
                wDocExt = wFileExtension,
                wDocName = wFileName,
                wUpdBy = base.UpdateUserRid ?? 0,
                wSysRemark = ""
            });

            SetDocumentRp _rtn = new SetDocumentRp();
            SetDocumentRt rt = new SetDocumentRt() {
                bActionType = PageActionType == ActionType.INSERT ? 'I' : PageActionType == ActionType.EDIT ? 'U' : 'D',
                pDocumentModel = photoLst.ToArray(),
                pByteFile = wBytePhoto,
                bMainCompNo = LoginInfo.wCompMainNo
            };
            if (IsSUNERPDB) {
                _rtn = await __repository.SetDocumentSUNERPAsync(rt);
            } else {
                _rtn = await __repository.SetDocumentAsync(rt);
            }
            if (_rtn.ErrCode == 0) {
                ShowMessage(DialogType.Information, rt.bActionType.Equals('D') ? Lang.global_msgDelSuccess : Lang.global_msgSuccess);
                Run_CloseCommand(PopupResultType.Success);
            } else {
                ShowMessage(DialogType.Error, (rt.bActionType.Equals('D') ? Lang.global_msgDelFail : Lang.global_msgFail) + "\n" + _rtn.msg);
            }
        }

        //private async void GetPhoto() {
        //    GetDocumentByCategoryTypeRp rp = new GetDocumentByCategoryTypeRp();
        //    rp = await __repository.GetDocumentByCategoryTypeAsync(new GetDocumentByCategoryTypeRt() { pRefRID = wRefRID, pCategory = wCategory, pType = wFileType });
        //    try {
        //        if (rp.wByteFileLst != null && rp.wByteFileLst.Length > 0) {
        //            wBytePhoto = rp.wByteFileLst[0];
        //            //wBytePhotoLst.AddRange(rp.wByteFileLst);
        //            wBytePhotoLst = new List<byte[]>();
        //            foreach (byte[] byteFile in rp.wByteFileLst) {
        //                wBytePhotoLst.Add(byteFile);
        //            }

        //            __docResult = rp.wLst[0];
        //            //byte[] _bytes = Convert.FromBase64String(wBytePhoto);
        //            var _image = new BitmapImage();
        //            using (var _ms = new MemoryStream(wBytePhoto)) {
        //                _image.BeginInit();
        //                _image.CacheOption = BitmapCacheOption.OnLoad; // here
        //                _image.StreamSource = _ms;
        //                _image.EndInit();
        //            }
        //            wUpdDt = __docResult.wUpdDt ?? DateTime.UtcNow.AddHours(8);
        //            wPhoto = _image;

        //            RowID = __docResult.RowID;
        //            wDesc = __docResult.wDesc;
        //            wStatus = __docResult.wStatus;
        //            wFileName = __docResult.wDocName;
        //            wFileExt = __docResult.wDocExt;
        //            DocImageErrorMsg = "";
        //        } else {
        //            __docResult = null;

        //            RowID = 0;
        //            wDesc = "";
        //            wStatus = 'A';
        //            wFileName = "";
        //            wFileExt = "";

        //            if (IsShowDefaultPhoto) {
        //                wUpdDt = DateTime.MinValue;
        //                wPhoto = wDefaultPhoto;
        //            }
        //        }
        //    } catch (Exception e) {
        //        __docResult = null;
        //        DocImageErrorMsg = Lang.global_msgNoPreview;
        //        //throw e;
        //    }
        //}
    }
}