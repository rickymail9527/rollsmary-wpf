using GalaSoft.MvvmLight.Command;
using Microsoft.Win32;
using RollsMary.Base.BaseService;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.IO;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Media.Imaging;

namespace RollsMary.Base.ViewModel.UserControls {
    public class UcSUNERPPhotoViewModel : ViewModelBase {

        public override void Cleanup() {
            if (Photo != null) {
                Photo.Freeze();
                Photo = null;
            }

            BytePhoto = null;


            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcPhotoViewModel>(TypeKey);
        }

        public Service.BaseRepository __repository = new Service.BaseRepository();
        private GetDocumentByCategoryDocTypeResult __docResult = new GetDocumentByCategoryDocTypeResult();
        private List<GetDocumentByCategoryDocTypeResult> __docResultLst = new List<GetDocumentByCategoryDocTypeResult>();
        public UcSUNERPPhotoViewModel(string title, string Category, string RefTable, long? RefID, string FileType, bool isReadOnly = false, bool CanPopup = true) {
            if (!string.IsNullOrEmpty(title))
                this.title = title;
            else {
                this.title = Lang.wPhoto;
            }
            this.Category = Category;
            this.RefTable = RefTable;
            this.RefRID = RefID;
            this.FileType = FileType;
            this._CanPopup = CanPopup;
            ucPhotoHeight = "200";
            ucPhotoWidth = "300";
            borderThickness = 1;
            if (isReadOnly)
                isVisReadOnly = Visibility.Collapsed;
            //GetPhoto();
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCPHOTO;
            ModuleTitle = "Uc Photo";
        }

        private long __RowID;
        public long RowID {
            get { return __RowID; }
            set {
                Set(() => RowID, ref __RowID, value);
            }
        }

        private string __DocDesc;
        public string DocDesc {
            get { return __DocDesc; }
            set {
                Set(() => DocDesc, ref __DocDesc, value);
            }
        }

        private char __RecStatus;
        public char RecStatus {

            get { return __RecStatus; }
            set {
                Set(() => RecStatus, ref __RecStatus, value);
            }
        }

        private string _title;
        private string _Category;
        private string _RefTable;
        private long? _RefRID;
        private string _FileType;
        private BitmapImage _Photo;
        private byte[] _BytePhoto;
        private string _PhotoGuid;
        private string _FileName;
        private string _FileExt;
        private DateTime _UpdDt;
        private Visibility _isVisReadOnly = Visibility.Visible;
        private int _borderThickness;
        private string _ucPhotoWidth = "300";
        private string _ucPhotoHeight = "200";
        private bool _CanPopup = true;
        private bool __isShowDefaultPhoto = false;
        private bool __isAutoSave = false;
        private BitmapImage _DefaultPhoto;
        public bool NewPhoto = false;

        public string title {
            get { return _title; }
            set {
                Set(() => title, ref _title, value);
            }
        }

        public bool IsShowDefaultPhoto {
            get { return __isShowDefaultPhoto; }
            set {
                Set(() => IsShowDefaultPhoto, ref __isShowDefaultPhoto, value);
                if (IsShowDefaultPhoto) {
                    GetDefaultPhoto();
                }
            }
        }

        private bool __showPreview = true;
        public bool ShowPreview {
            get { return __showPreview; }
            set { Set(() => ShowPreview, ref __showPreview, value); }
        }

        public bool IsAutoSave {
            get { return __isAutoSave; }
            set {
                Set(() => IsAutoSave, ref __isAutoSave, value);
            }
        }

        /// <summary>
        /// 用於傳值至UcPhotoEnlargeViewModel,並設置是否顯示UcPhotoEnlargeViewModel的AddCommand
        /// </summary>
        private bool __IsShowAddCommand = true;
        public bool IsShowAddCommand {
            get { return __IsShowAddCommand; }
            set {
                Set(() => IsShowAddCommand, ref __IsShowAddCommand, value);
            }
        }

        /// <summary>
        /// 用於傳值至UcPhotoEnlargeViewModel,並設置是否顯示UcPhotoEnlargeViewModel的DelCommand
        /// </summary>
        private bool __IsShowDelCommand = true;
        public bool IsShowDelCommand {
            get { return __IsShowDelCommand; }
            set {
                Set(() => IsShowDelCommand, ref __IsShowDelCommand, value);
            }
        }


        public string Category {
            get { return _Category; }
            set {
                Set(() => Category, ref _Category, value);
            }
        }

        public string RefTable {
            get { return _RefTable; }
            set {
                Set(() => RefTable, ref _RefTable, value);
            }
        }

        public long? RefRID {
            get { return _RefRID; }
            set {
                Set(() => RefRID, ref _RefRID, value);
                if (RefRID != null)
                    GetPhoto();
            }
        }

        public string FileType {
            get { return _FileType; }
            set {
                Set(() => FileType, ref _FileType, value);
            }
        }

        public BitmapImage Photo {
            get { return _Photo; }
            set {
                Set(() => Photo, ref _Photo, value);
            }
        }

        public BitmapImage DefaultPhoto {
            get { return _DefaultPhoto; }
            set { Set(() => DefaultPhoto, ref _DefaultPhoto, value); }
        }

        public byte[] BytePhoto {
            get { return _BytePhoto; }
            set {
                Set(() => BytePhoto, ref _BytePhoto, value);
            }
        }

        public string PhotoGuid {
            get { return _PhotoGuid; }
            set {
                Set(() => PhotoGuid, ref _PhotoGuid, value);
            }
        }

        private List<byte[]> __BytePhotoLst;
        public List<byte[]> BytePhotoLst {
            get { return __BytePhotoLst; }
            set {
                Set(() => BytePhotoLst, ref __BytePhotoLst, value);
            }
        }

        public GetDocumentByCategoryDocTypeResult docResult {
            get { return __docResult; }
            set {
                Set(() => __docResult, ref __docResult, value);

            }

        }


        public DateTime UpdDt {
            get { return _UpdDt; }
            set {
                Set(() => UpdDt, ref _UpdDt, value);
            }
        }

        public string FileName {
            get { return _FileName; }
            set {
                Set(() => FileName, ref _FileName, value);
            }
        }

        private string _TagDesc;

        public string TagDesc {
            get { return _TagDesc; }
            set { Set(() => TagDesc, ref _TagDesc, value); }
        }


        public string FileExt {
            get { return _FileExt; }
            set {
                Set(() => FileExt, ref _FileExt, value);
            }
        }

        public Visibility isVisReadOnly {
            get { return _isVisReadOnly; }
            set { Set(() => isVisReadOnly, ref _isVisReadOnly, value); }
        }

        public int borderThickness {
            get { return _borderThickness; }
            set { Set(() => borderThickness, ref _borderThickness, value); }
        }

        public string ucPhotoWidth {
            get { return _ucPhotoWidth; }
            set { Set(() => ucPhotoWidth, ref _ucPhotoWidth, value); }
        }

        public string ucPhotoHeight {
            get { return _ucPhotoHeight; }
            set { Set(() => ucPhotoHeight, ref _ucPhotoHeight, value); }
        }

        public string __DocImageErrorMsg;
        public string DocImageErrorMsg {
            get { return __DocImageErrorMsg; }
            private set {
                Set(() => DocImageErrorMsg, ref __DocImageErrorMsg, value);
            }
        }

        private bool __IsUseWaterMark = true;
        public bool IsUseWaterMark {
            get { return __IsUseWaterMark; }
            set {
                Set(() => IsUseWaterMark, ref __IsUseWaterMark, value);
            }
        }



        private ICommand _uploadCommand;
        private ICommand _photoClickCommand;

        public ICommand UploadCommand {
            get {
                if (_uploadCommand == null) {
                    _uploadCommand = new RelayCommand(OnUploadCommand);
                }
                return _uploadCommand;
            }
        }

        public ICommand PhotoClickCommand {
            get {
                if (_photoClickCommand == null) {
                    _photoClickCommand = new RelayCommand(OnPhotoClickCommand);
                }
                return _photoClickCommand;
            }
        }

        private void OnUploadCommand() {
            if (IsAutoSave)
                Check_ActionCodeProcess("INSERT", new ModelBase() { bActionType = ActionType.INSERT }, ViewModelCode.UCPHOTOENLARGE, null, false);
            else
                ShowUploadDialog();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            try {
                switch (pFunctionCd) {
                    case ViewModelCode.UCPHOTOENLARGE:
                        if (pActionType == "INSERT") {
                            ShowUploadDialog();
                        }
                        break;
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }
        }

        private void ShowUploadDialog() {
            OpenFileDialog _fileDialog = new OpenFileDialog();
            _fileDialog.Filter = "Image Files|*.jpg;*.jpeg;*.png";
            var ret = _fileDialog.ShowDialog();
            if (ret != null && ret.Value) {
                var bi = new BitmapImage();
                //bi.StreamSource = _fileDialog.OpenFile().ReadByte();
                //wPhoto = _fileDialog.OpenFile();

                //FileStream _fs = File.OpenRead(_fileDialog.FileName);
                //byte[] _bytes = new byte[_fs.Length];
                //wPhoto = _bytes;
                //wPhoto.BeginInit();
                var _url = new Uri(_fileDialog.FileName, UriKind.Absolute);
                Photo = new BitmapImage(_url);
                byte[] _bytes = File.ReadAllBytes(_fileDialog.FileName);//new byte[_fs.Length];
                BytePhoto = _bytes;
                FileName = Path.GetFileNameWithoutExtension(_fileDialog.FileName);
                FileExt = Path.GetExtension(_fileDialog.FileName);
                FileExt = FileExt.Trim('.');
                NewPhoto = true;

                //System.Windows.Controls.Image _image = new System.Windows.Controls.Image();
                // _image.Source = wPhoto;

                if (IsAutoSave) {
                    SaveFile(RefRID.ToString(), base.UpdateUserRid);
                }
            }
        }

        private void OnPhotoClickCommand() {
            if (__docResult != null && _CanPopup) {
                //Messenger.Default.Register<PopupReturnMessage>(this, "PhotoEnlarge", m => {
                //    Messenger.Default.Unregister<PopupReturnMessage>(this, "PhotoEnlarge");
                //    if (m.pResult == PopupResultType.Success) {
                //        GetPhoto();
                //    }
                //});
                //CreatePopup(typeof(FollowStaffView), "FOLLOWSTAFF", new ModelBase() { bData = CustWinLossData }, true);

                //CreatePopup(typeof(UcPhotoEnlargeView), "PhotoEnlarge", new UploadFileModel() {
                //    wRefRID = __docResult.RefRID.ToString(),
                //    wDesc = __docResult.DocDesc,
                //    wFile = __docResult.DocName + __docResult.DocExt,
                //    RowID = __docResult.RowID,
                //    wStatus = __docResult.RecStatus,
                //    wType = __docResult.DocType,
                //    wRefTable = __docResult.RefTable,
                //    wCategory = __docResult.Category,
                //    wByteFile = BytePhoto,
                //    pPhotoGuid = PhotoGuid,
                //    wFileExt = __docResult.DocExt,
                //    wFileName = __docResult.DocName,
                //    pAllByteFiles = __docResult.RefTable == "mAgent" || __docResult.RefTable == "mCustomer" ? BytePhotoLst : null,
                //    wDocumentByCategoryTypeLst = __docResult.RefTable == "mAgent" || __docResult.RefTable == "mCustomer" ? __docResultLst : null,
                //    pIsShowAddCommand = __IsShowAddCommand,
                //    pIsShowDelCommand = __IsShowDelCommand
                //}, true, ActionType.EDIT);
            }
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
            if (pFunctionCd == ViewModelCode.UCPHOTOENLARGE.ToString() && pRtnType == PopupResultType.Success) {
                GetPhoto();
            }
        }

        public bool SaveFile(string pRefRID, long? pUpdateUserRid = null) {
            if (NewPhoto) {
                List<GetDocumentResult> photoLst = new List<GetDocumentResult>();
                photoLst.Add(new GetDocumentResult() {
                    RowID = 0,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wCompNo = LoginInfo.wCompNo,
                    wRefTable = RefTable,
                    wRefRID = Convert.ToInt64(pRefRID),
                    wStatus = 'A',
                    wType = FileType,
                    wUpdDt = DateTime.UtcNow.AddHours(8),
                    wCategory = Category,
                    wDesc = "",
                    wDocExt = FileExt,
                    wDocName = FileName,
                    wUpdBy = pUpdateUserRid ?? 0,
                    wSysRemark = ""
                });

                SetDocumentRp _rtn = new SetDocumentRp();
                SetDocumentRt rt = new SetDocumentRt() {
                    //bActionType = PageActionType == ActionType.INSERT ? 'I' : PageActionType == ActionType.EDIT ? 'U' : 'D',
                    bActionType = 'I',
                    pDocumentModel = photoLst.ToArray(),
                    pByteFile = BytePhoto,
                    bMainCompNo = LoginInfo.wCompMainNo
                };
                _rtn = __repository.SetDocument(rt);
                if (_rtn.ErrCode == 0) {
                    if (IsAutoSave)
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    GetPhoto();
                    return true;
                } else {
                    ShowMessage(DialogType.Error, Lang.wPhoto + Lang.global_msgFail + "\n" + _rtn.msg);
                    return false;
                }
            } else {
                return false;
            }
        }

        private async void GetPhoto() {
            NewPhoto = false;
            Photo = null;
            GetDocumentByCategoryDocTypeRp rp = new GetDocumentByCategoryDocTypeRp();
            rp = await __repository.GetDocumentByCategoryDocTypeAsync(new GetDocumentByCategoryDocTypeRt() { pRefRID = RefRID, pCategory = Category, pDocType = FileType, pSizeType = "M" });
            try {
                if (rp.wByteFileLst != null && rp.wByteFileLst.Length > 0) {
                    BytePhoto = rp.wByteFileLst[0];
                    //wBytePhotoLst.AddRange(rp.wByteFileLst);
                    BytePhotoLst = new List<byte[]>();
                    foreach (byte[] byteFile in rp.wByteFileLst) {
                        BytePhotoLst.Add(byteFile);
                    }

                    __docResult = rp.wLst[0];
                    __docResultLst.Clear();
                    foreach (GetDocumentByCategoryDocTypeResult data in rp.wLst) {
                        __docResultLst.Add(data);
                    }
                    //byte[] _bytes = Convert.FromBase64String(wBytePhoto);
                    var _image = new BitmapImage();

                    if (IsUseWaterMark) {
                        BitmapSource bitmap = (BitmapSource)new System.Windows.Media.ImageSourceConverter().ConvertFrom(BytePhoto);
                        bitmap = Share.Utils.AddWatermark(bitmap, LoginInfo.wUserId, Color.FromRgb(42, 46, 53));


                        JpegBitmapEncoder encoder = new JpegBitmapEncoder();
                        MemoryStream memoryStream = new MemoryStream();

                        encoder.Frames.Add(BitmapFrame.Create(bitmap));
                        encoder.Save(memoryStream);

                        memoryStream.Position = 0;
                        _image.BeginInit();
                        _image.StreamSource = memoryStream;
                        _image.EndInit();
                    } else {
                        using (var _ms = new MemoryStream(BytePhoto)) {
                            _image.BeginInit();
                            _image.CacheOption = BitmapCacheOption.OnLoad; // here
                            _image.StreamSource = _ms;
                            _image.EndInit();
                        }
                    }

                    UpdDt = __docResult.UpdDT ?? DateTime.UtcNow.AddHours(8);
                    Photo = _image;

                    RowID = __docResult.RowID;
                    DocDesc = __docResult.DocDesc;
                    RecStatus = __docResult.RecStatus;
                    FileName = __docResult.DocName;
                    FileExt = __docResult.DocExt;
                    PhotoGuid = __docResult.UUID;
                    DocImageErrorMsg = "";
                } else {
                    __docResult = null;

                    RowID = 0;
                    DocDesc = "";
                    RecStatus = 'A';
                    FileName = "";
                    FileExt = "";

                    if (IsShowDefaultPhoto) {
                        UpdDt = DateTime.MinValue;
                        Photo = DefaultPhoto;
                    }
                    __docResultLst = new List<GetDocumentByCategoryDocTypeResult>();
                }
            } catch (Exception e) {
                __docResult = null;
                DocImageErrorMsg = Lang.global_msgNoPreview;
                //throw e;
            }
        }

        public void ClearPhoto() {
            Photo = null;
            BytePhoto = null;
        }

        private void GetDefaultPhoto() {

            var image = new Image {
                Source = new BitmapImage(
                    new Uri(
                        "pack://application:,,,/RollsMary.Share;Component/Resources/Images/DefaultPhoto.png"))
            };
            DefaultPhoto = image.Source as BitmapImage;

        }

    }
}