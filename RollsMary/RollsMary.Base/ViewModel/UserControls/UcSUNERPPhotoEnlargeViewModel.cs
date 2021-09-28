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
    public class UcSUNERPPhotoEnlargeViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcSUNERPPhotoEnlargeViewModel>(TypeKey);
        }

        public Service.BaseRepository __repository = new Service.BaseRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCSUNERPPHOTOENLARGE;
            ModuleTitle = "Uc Photo Enlarge";
        }

        public override void Preload() {
            //wBytePhoto = (((UploadFileModel)ParamIn).wByteFile);
            FilePath = (((UploadSUNERPFileModel)ParamIn).File);
            FileExtension = (((UploadSUNERPFileModel)ParamIn).FileExt);
            DocDesc = (((UploadSUNERPFileModel)ParamIn).DocDesc);
            Category = (((UploadSUNERPFileModel)ParamIn).Category);
            RowID = (((UploadSUNERPFileModel)ParamIn).RowID);
            AllBytePhotos = ((UploadSUNERPFileModel)ParamIn).pAllByteFiles;
            RefTable = ((UploadSUNERPFileModel)ParamIn).RefTable;
            DocType = ((UploadSUNERPFileModel)ParamIn).DocType;
            PhotoGuid = ((UploadSUNERPFileModel)ParamIn).pPhotoGuid;

            if (AllBytePhotos != null && AllBytePhotos.Count > 0) {
                CurrentPosition = ((UploadSUNERPFileModel)ParamIn).pCurrentPosition;
                if (AllBytePhotos.Count > 1) {
                    PhotoCount = AllBytePhotos.Count;
                    RaisePropertyChanged("wNumOfPhoto");
                    if (RefTable == "mAgent")
                        VisPhotoType = Visibility.Visible;
                    else
                        VisNextButton = Visibility.Visible;
                }
            }
            if (((UploadSUNERPFileModel)ParamIn).DocumentByCategoryTypeLst != null) {
                VisPhotoLst = Visibility.Visible;
                ImageLst = ((UploadSUNERPFileModel)ParamIn).DocumentByCategoryTypeLst;

                foreach (var item in ImageLst) {
                    if (item.FileDataByte.Length > 0) {
                        var _image = new BitmapImage();
                        using (var _ms = new MemoryStream(item.FileDataByte)) {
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
            DisplayOrgSize(PhotoGuid, RowID);

            foreach (CommandLst command in Enum.GetValues(typeof(CommandLst))) {
                Set_CommandEnable(command, true, false);
            }

            IsShowAddCommand = ((UploadSUNERPFileModel)ParamIn).pIsShowAddCommand;
            IsShowDelCommand = ((UploadSUNERPFileModel)ParamIn).pIsShowDelCommand;
            base.Preload();
        }

        public void LoadPhoto() {
            if (BytePhoto != null) {
                if (BytePhoto.Length > 0) {
                    var _image = new BitmapImage();
                    using (var _ms = new MemoryStream(BytePhoto)) {
                        _image.BeginInit();
                        _image.CacheOption = BitmapCacheOption.OnLoad; // here
                        _image.StreamSource = _ms;
                        _image.EndInit();
                    }
                    Photo = Share.Utils.AddWatermark(_image, LoginInfo.wUserId, null);
                }
            }
        }



        private RelayCommand _downloadPhotoCommand;
        private RelayCommand _closeCommand;
        private RelayCommand _prevPhotoCommand;
        private RelayCommand _nextPhotoCommand;
        private RelayCommand _clockwiseCommand;
        private RelayCommand _antiClockwiseCommand;
        private RelayCommand _confirmCommand;
        private Grid _grdImage;
        private byte[] _bytePhoto;
        private string _PhotoGuid;
        private string _FilePath;
        private string _DocDesc;
        private string _Category;
        private long _RowID = 0;
        private BitmapSource _wPhoto;
        private string _FileExtension;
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

        public Grid grdImage {
            get { return _grdImage; }
            set {
                Set(() => grdImage, ref _grdImage, value);
            }
        }

        public byte[] BytePhoto {
            get { return _bytePhoto; }
            set {
                Set(() => BytePhoto, ref _bytePhoto, value);
            }
        }

        public string PhotoGuid {
            get { return _PhotoGuid; }
            set {
                Set(() => PhotoGuid, ref _PhotoGuid, value);
            }
        }

        public string __FileName;
        public string FileName {
            get { return __FileName; }
            set {
                Set(() => FileName, ref __FileName, value);
            }
        }

        public string FilePath {
            get { return _FilePath; }
            set {
                Set(() => FilePath, ref _FilePath, value);
            }
        }

        public string DocDesc {
            get { return _DocDesc; }
            set {
                Set(() => DocDesc, ref _DocDesc, value);
            }
        }

        public string Category {
            get { return _Category; }
            set {
                Set(() => Category, ref _Category, value);
            }
        }

        private string __RefTable;
        public string RefTable {
            get { return __RefTable; }
            set { Set(() => RefTable, ref __RefTable, value); }
        }

        private string __DocType;
        public string DocType {
            get { return __DocType; }
            set {
                Set(() => DocType, ref __DocType, value);
            }
        }

        public long RowID {
            get { return _RowID; }
            set {
                Set(() => RowID, ref _RowID, value);
            }
        }

        public BitmapSource Photo {
            get { return _wPhoto; }
            set {
                Set(() => Photo, ref _wPhoto, value);
            }
        }

        private BitmapImage __PhotoImage;
        public BitmapImage PhotoImage {
            get { return __PhotoImage; }
            set {
                Set(() => PhotoImage, ref __PhotoImage, value);
            }
        }

        public string FileExtension {
            get { return _FileExtension; }
            set {
                Set(() => FileExtension, ref _FileExtension, value);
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

        private List<GetDocumentByCategoryDocTypeResult> __ImageLst;
        public List<GetDocumentByCategoryDocTypeResult> ImageLst {
            get {
                return __ImageLst;
            }
            set {
                Set(() => ImageLst, ref __ImageLst, value);
            }
        }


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


        private async void OnPrintCommand() {

            try {
                PrintDialog _dialog = new PrintDialog();
                if (_dialog.ShowDialog() != true) { return; }

                StackPanel _myPanel = new StackPanel();

                Image _myImage = new Image();


                if (this.BytePhoto != null) {

                    BitmapSource bitmap = (BitmapSource)new System.Windows.Media.ImageSourceConverter().ConvertFrom(BytePhoto);

                    bitmap = Share.Utils.AddWatermark(bitmap, LoginInfo.wUserId, null);


                    _myImage.Source = bitmap;
                } else {
                    _myImage.Source = Photo;
                }
                _myPanel.Children.Add(_myImage);

                _myPanel.Measure(new Size(_dialog.PrintableAreaWidth, _dialog.PrintableAreaHeight));
                _myPanel.Arrange(new Rect(new Point(0, 0), _myPanel.DesiredSize));

                _dialog.PrintVisual(_myPanel, "Print Image");
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        private async void OnDownloadPhotoCommand() {

            var dialog = new SaveFileDialog {
                DefaultExt = "." + FileExtension,
                Filter = "JPG Images|*.jpg|Png Image (.png)|*.png ",
                FilterIndex = 1
            };
            if (dialog.ShowDialog() ?? false) {

                MemoryStream _ms = new MemoryStream();
                JpegBitmapEncoder encoder = new JpegBitmapEncoder();

                try {
                    if (this.BytePhoto != null) {

                        ImageSourceConverter c = new ImageSourceConverter();
                        BitmapSource bitmap = (BitmapSource)c.ConvertFrom(BytePhoto);

                        bitmap = Share.Utils.AddWatermark(bitmap, LoginInfo.wUserId, null);

                        encoder.Frames.Add(BitmapFrame.Create(bitmap));
                    } else {
                        encoder.Frames.Add(BitmapFrame.Create(Photo));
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
                BytePhoto = AllBytePhotos[CurrentPosition];
                LoadPhoto();
                RaisePropertyChanged("wNumOfPhoto");
            }
        }

        private void OnNextPhotoCommand() {
            if (CurrentPosition >= 0 && AllBytePhotos != null && AllBytePhotos.Count > 0) {
                CurrentPosition = CurrentPosition + 1 >= AllBytePhotos.Count ? 0 : CurrentPosition + 1;
                BytePhoto = AllBytePhotos[CurrentPosition];
                LoadPhoto();
                RaisePropertyChanged("wNumOfPhoto");
            }
        }

        private void OnPhotoTypeCommand() {
            DocType = FileType.PHOTO.ToString();
        }

        private void OnIDTypeCommand() {
            DocType = FileType.ID.ToString();
        }

        private void OnPassportTypeCommand() {
            DocType = FileType.PASSPORT.ToString();
        }

        private void OnAppFormTypeCommand() {
            DocType = FileType.APPLICATION.ToString();
        }

        private void OnSignatureTypeCommand() {
            DocType = FileType.SIGNATURE.ToString();
        }

        private void OnClockwiseCommand() {
            TransformedBitmap _tb = GenerateConstrainedBitmap(_wPhoto, _wPhoto.PixelWidth, _wPhoto.PixelHeight, true);
            Photo = _tb;
            __isModified = true;
        }

        private void OnAntiClockwiseCommand() {
            TransformedBitmap _tb = GenerateConstrainedBitmap(_wPhoto, _wPhoto.PixelWidth, _wPhoto.PixelHeight, false);
            Photo = _tb;
            __isModified = true;
        }

        private void OnConfirmCommand() {
            if (__isModified) {
                byte[] _imgBytes = Share.Utils.BitmapSourceToJpegByteArray(Photo);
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
                    PhotoImage = new BitmapImage(_url);
                    byte[] _bytes = File.ReadAllBytes(_fileDialog.FileName);//new byte[_fs.Length];
                    BytePhoto = _bytes;
                    FileName = Path.GetFileNameWithoutExtension(_fileDialog.FileName);
                    FileExtension = Path.GetExtension(_fileDialog.FileName);
                    FileExtension = FileExtension.Trim('.');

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


        private async void OnSelectImageCommand(object pData) {
            GetDocumentByCategoryDocTypeResult _current = pData as GetDocumentByCategoryDocTypeResult;
            RowID = _current.RowID;
            BytePhoto = _current.FileDataByte;
            PhotoGuid = _current.UUID;
            LoadPhoto();

            DisplayOrgSize(_current.UUID, _current.RowID);


        }

        private async void DisplayOrgSize(string pGuid, long pRowID) {
            GetDocumentByGuidRp _PhotoRp = await __repository.GetDocumentByGuidAsync(new GetDocumentByGuidRt {
                pSizeType = 'O',
                pGuid = pGuid

            });
            if (_PhotoRp.wRecordCount > 0) {

                RowID = pRowID;
                BytePhoto = _PhotoRp.wLst.FirstOrDefault().wFileData.ToArray();
                PhotoGuid = _PhotoRp.wLst.FirstOrDefault().wGuid;
                LoadPhoto();

            }
        }

        private async void SaveFile() {
            List<GetDocumentResult> photoLst = new List<GetDocumentResult>();
            photoLst.Add(new GetDocumentResult() {
                RowID = PageActionType == ActionType.INSERT ? 0 : RowID,
                wCageCodeIn = LoginInfo.wCageCodeIn,
                wCompNo = LoginInfo.wCompNo,
                wRefTable = RefTable,
                wRefRID = Convert.ToInt64(((UploadFileModel)ParamIn).wRefRID),//Convert.ToInt64(UcAgentVM.wAgentCodeIn),
                wStatus = 'A',
                wType = DocType,//FileType.DOC.ToString(),
                wUpdDt = DateTime.UtcNow.AddHours(8),
                wCategory = Category,
                wDesc = "",
                wDocExt = FileExtension,
                wDocName = FileName,
                wUpdBy = base.UpdateUserRid ?? 0,
                wSysRemark = ""
            });

            SetDocumentRp _rtn = new SetDocumentRp();
            SetDocumentRt rt = new SetDocumentRt() {
                bActionType = PageActionType == ActionType.INSERT ? 'I' : PageActionType == ActionType.EDIT ? 'U' : 'D',
                pDocumentModel = photoLst.ToArray(),
                pByteFile = BytePhoto,
                bMainCompNo = LoginInfo.wCompMainNo
            };
            _rtn = await __repository.SetDocumentAsync(rt);
            if (_rtn.ErrCode == 0) {
                ShowMessage(DialogType.Information, rt.bActionType.Equals('D') ? Lang.global_msgDelSuccess : Lang.global_msgSuccess);
                Run_CloseCommand(PopupResultType.Success);
            } else {
                ShowMessage(DialogType.Error, (rt.bActionType.Equals('D') ? Lang.global_msgDelFail : Lang.global_msgFail) + "\n" + _rtn.msg);
            }
        }

    }
}