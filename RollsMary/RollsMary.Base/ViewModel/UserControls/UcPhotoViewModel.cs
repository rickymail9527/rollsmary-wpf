using GalaSoft.MvvmLight.Command;
using Microsoft.Win32;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.View.UserControls;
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

    public class UcPhotoViewModel : ViewModelBase {

        public override void Cleanup() {
            if (wPhoto != null) {
                wPhoto.Freeze();
                wPhoto = null;
            }

            wBytePhoto = null;


            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcPhotoViewModel>(TypeKey);
        }

        public Service.BaseRepository __repository = new Service.BaseRepository();
        private GetDocumentByCategoryTypeResult __docResult = new GetDocumentByCategoryTypeResult();
        private List<GetDocumentByCategoryTypeResult> __docResultLst = new List<GetDocumentByCategoryTypeResult>();
        public UcPhotoViewModel(string title, string wCategory, string wRefTable, long? wRefID, string wFileType, bool isReadOnly = false, bool CanPopup = true, bool pCheckAuth = false, string pCheckAuthStr = "", string pCheckAuthFunc = ViewModelCode.AGENT_SUMMARY) {
            if (!string.IsNullOrEmpty(title))
                this.title = title;
            else {
                this.title = Lang.wPhoto;
            }
            this.wCategory = wCategory;
            this.wRefTable = wRefTable;
            this.wRefRID = wRefID;
            this.wFileType = wFileType;
            this._CanPopup = CanPopup;
            ucPhotoHeight = "200";
            ucPhotoWidth = "300";
            borderThickness = 1;
            if (isReadOnly)
                isVisReadOnly = Visibility.Collapsed;
            VisPhoto = !pCheckAuth;
            CheckAuthStr = pCheckAuthStr;
            CheckAuthFunc = pCheckAuthFunc;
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

        private string __wDesc;
        public string wDesc {
            get { return __wDesc; }
            set {
                Set(() => wDesc, ref __wDesc, value);
            }
        }

        private char __wStatus;
        public char wStatus {

            get { return __wStatus; }
            set {
                Set(() => wStatus, ref __wStatus, value);
            }
        }

        private string _title;
        private string _wCategory;
        private string _wRefTable;
        private long? _wRefRID;
        private string _wFileType;
        private BitmapImage _wPhoto;
        private byte[] _wBytePhoto;
        private string _wPhotoGuid;
        private string _wFileName;
        private string _wFileExt;
        private DateTime _wUpdDt;
        private Visibility _isVisReadOnly = Visibility.Visible;
        private int _borderThickness;
        private string _ucPhotoWidth = "300";
        private string _ucPhotoHeight = "200";
        private bool _CanPopup = true;
        private bool __isShowDefaultPhoto = false;
        private bool __isAutoSave = false;
        private BitmapImage _wDefaultPhoto;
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


        public string wCategory {
            get { return _wCategory; }
            set {
                Set(() => wCategory, ref _wCategory, value);
            }
        }

        public string wRefTable {
            get { return _wRefTable; }
            set {
                Set(() => wRefTable, ref _wRefTable, value);
            }
        }

        public long? wRefRID {
            get { return _wRefRID; }
            set {
                Set(() => wRefRID, ref _wRefRID, value);
                if (wRefRID != null)
                    GetPhoto();
            }
        }

        public string wFileType {
            get { return _wFileType; }
            set {
                Set(() => wFileType, ref _wFileType, value);
            }
        }

        public BitmapImage wPhoto {
            get { return _wPhoto; }
            set {
                Set(() => wPhoto, ref _wPhoto, value);
            }
        }

        public BitmapImage wDefaultPhoto {
            get { return _wDefaultPhoto; }
            set { Set(() => wDefaultPhoto, ref _wDefaultPhoto, value); }
        }

        public byte[] wBytePhoto {
            get { return _wBytePhoto; }
            set {
                Set(() => wBytePhoto, ref _wBytePhoto, value);
            }
        }

        public string wPhotoGuid {
            get { return _wPhotoGuid; }
            set {
                Set(() => wPhotoGuid, ref _wPhotoGuid, value);
            }
        }

        private List<byte[]> __wBytePhotoLst;
        public List<byte[]> wBytePhotoLst {
            get { return __wBytePhotoLst; }
            set {
                Set(() => wBytePhotoLst, ref __wBytePhotoLst, value);
            }
        }

        public GetDocumentByCategoryTypeResult docResult {
            get { return __docResult; }
            set {
                Set(() => __docResult, ref __docResult, value);

            }

        }


        public DateTime wUpdDt {
            get { return _wUpdDt; }
            set {
                Set(() => wUpdDt, ref _wUpdDt, value);
            }
        }

        public string wFileName {
            get { return _wFileName; }
            set {
                Set(() => wFileName, ref _wFileName, value);
            }
        }

        private string _wTagDesc;

        public string wTagDesc {
            get { return _wTagDesc; }
            set { Set(() => wTagDesc, ref _wTagDesc, value); }
        }


        public string wFileExt {
            get { return _wFileExt; }
            set {
                Set(() => wFileExt, ref _wFileExt, value);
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

        private bool __VisPhoto = false;
        public bool VisPhoto {
            get { return __VisPhoto; }
            set { Set(() => VisPhoto, ref __VisPhoto, value); }
        }

        private string __CheckAuthStr = "";
        public string CheckAuthStr {
            get { return __CheckAuthStr; }
            set { Set(() => CheckAuthStr, ref __CheckAuthStr, value); }
        }

        private string __CheckAuthFunc = ViewModelCode.AGENT_SUMMARY;
        public string CheckAuthFunc {
            get { return __CheckAuthFunc; }
            set { Set(() => CheckAuthFunc, ref __CheckAuthFunc, value); }
        }

        private ICommand _uploadCommand;
        private ICommand _photoClickCommand;
        private ICommand _ShowPhotoCommand;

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

        public ICommand ShowPhotoCommand {
            get {
                if (_ShowPhotoCommand == null) {
                    _ShowPhotoCommand = new RelayCommand(OnShowPhotoCommand);
                }
                return _ShowPhotoCommand;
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
                
                if (pFunctionCd == CheckAuthFunc && pActionType == "SEARCH_SECRET") {
                    VisPhoto = true;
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
                wPhoto = new BitmapImage(_url);
                byte[] _bytes = File.ReadAllBytes(_fileDialog.FileName);//new byte[_fs.Length];
                wBytePhoto = _bytes;
                wFileName = Path.GetFileNameWithoutExtension(_fileDialog.FileName);
                wFileExt = Path.GetExtension(_fileDialog.FileName);
                wFileExt = wFileExt.Trim('.');
                NewPhoto = true;

                //System.Windows.Controls.Image _image = new System.Windows.Controls.Image();
                // _image.Source = wPhoto;

                if (IsAutoSave) {
                    SaveFile(wRefRID.ToString(), base.UpdateUserRid);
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

                CreatePopup(typeof(UcPhotoEnlargeView), "PhotoEnlarge", new UploadFileModel() {
                    wRefRID = __docResult.wRefRID.ToString(),
                    wDesc = __docResult.wDesc,
                    wFile = __docResult.wDocName + __docResult.wDocExt,
                    RowID = __docResult.RowID,
                    wStatus = __docResult.wStatus,
                    wType = __docResult.wType,
                    wRefTable = __docResult.wRefTable,
                    wCategory = __docResult.wCategory,
                    wByteFile = wBytePhoto,
                    pPhotoGuid = wPhotoGuid,
                    wFileExt = __docResult.wDocExt,
                    wFileName = __docResult.wDocName,
                    pAllByteFiles = __docResult.wRefTable == "mAgent" || __docResult.wRefTable == "mCustomer" ? wBytePhotoLst : null,
                    wDocumentByCategoryTypeLst = __docResult.wRefTable == "mAgent" || __docResult.wRefTable == "mCustomer" ? __docResultLst : null,
                    pIsShowAddCommand = __IsShowAddCommand,
                    pIsShowDelCommand = __IsShowDelCommand
                }, true, ActionType.EDIT);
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
                    wRefTable = wRefTable,
                    wRefRID = Convert.ToInt64(pRefRID),
                    wStatus = 'A',
                    wType = wFileType,
                    wUpdDt = DateTime.UtcNow.AddHours(8),
                    wCategory = wCategory,
                    wDesc = "",
                    wDocExt = wFileExt,
                    wDocName = wFileName,
                    wUpdBy = pUpdateUserRid ?? 0,
                    wSysRemark = ""
                });

                SetDocumentRp _rtn = new SetDocumentRp();
                SetDocumentRt rt = new SetDocumentRt() {
                    //bActionType = PageActionType == ActionType.INSERT ? 'I' : PageActionType == ActionType.EDIT ? 'U' : 'D',
                    bActionType = 'I',
                    pDocumentModel = photoLst.ToArray(),
                    pByteFile = wBytePhoto,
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
            wPhoto = null;
            GetDocumentByCategoryTypeRp rp = new GetDocumentByCategoryTypeRp();
            rp = await __repository.GetDocumentByCategoryTypeAsync(new GetDocumentByCategoryTypeRt() { pRefRID = wRefRID, pCategory = wCategory, pType = wFileType, pSizeType = "M" });
            try {
                if (rp.wByteFileLst != null && rp.wByteFileLst.Length > 0) {
                    wBytePhoto = rp.wByteFileLst[0];
                    //wBytePhotoLst.AddRange(rp.wByteFileLst);
                    wBytePhotoLst = new List<byte[]>();
                    foreach (byte[] byteFile in rp.wByteFileLst) {
                        wBytePhotoLst.Add(byteFile);
                    }

                    __docResult = rp.wLst[0];
                    __docResultLst.Clear();
                    foreach (GetDocumentByCategoryTypeResult data in rp.wLst) {
                        __docResultLst.Add(data);
                    }
                    //byte[] _bytes = Convert.FromBase64String(wBytePhoto);
                    var _image = new BitmapImage();

                    if (IsUseWaterMark) {
                        BitmapSource bitmap = (BitmapSource)new System.Windows.Media.ImageSourceConverter().ConvertFrom(wBytePhoto);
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
                        using (var _ms = new MemoryStream(wBytePhoto)) {
                            _image.BeginInit();
                            _image.CacheOption = BitmapCacheOption.OnLoad; // here
                            _image.StreamSource = _ms;
                            _image.EndInit();
                        }
                    }

                    wUpdDt = __docResult.wUpdDt ?? DateTime.UtcNow.AddHours(8);
                    wPhoto = _image;

                    RowID = __docResult.RowID;
                    wDesc = __docResult.wDesc;
                    wStatus = __docResult.wStatus;
                    wFileName = __docResult.wDocName;
                    wFileExt = __docResult.wDocExt;
                    wPhotoGuid = __docResult.wGuid;
                    DocImageErrorMsg = "";
                } else {
                    rp = await __repository.GetDocumentByCategoryTypeAsync(new GetDocumentByCategoryTypeRt() { pRefRID = wRefRID, pCategory = wCategory, pType = wFileType, pSizeType = "O" });
                    try {
                        if (rp.wByteFileLst != null && rp.wByteFileLst.Length > 0) {
                            wBytePhoto = rp.wByteFileLst[0];
                            //wBytePhotoLst.AddRange(rp.wByteFileLst);
                            wBytePhotoLst = new List<byte[]>();
                            foreach (byte[] byteFile in rp.wByteFileLst) {
                                wBytePhotoLst.Add(byteFile);
                            }

                            __docResult = rp.wLst[0];
                            __docResultLst.Clear();
                            foreach (GetDocumentByCategoryTypeResult data in rp.wLst) {
                                __docResultLst.Add(data);
                            }
                            //byte[] _bytes = Convert.FromBase64String(wBytePhoto);
                            var _image = new BitmapImage();

                            if (IsUseWaterMark) {
                                BitmapSource bitmap = (BitmapSource)new System.Windows.Media.ImageSourceConverter().ConvertFrom(wBytePhoto);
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
                                using (var _ms = new MemoryStream(wBytePhoto)) {
                                    _image.BeginInit();
                                    _image.CacheOption = BitmapCacheOption.OnLoad; // here
                                    _image.StreamSource = _ms;
                                    _image.EndInit();
                                }
                            }

                            wUpdDt = __docResult.wUpdDt ?? DateTime.UtcNow.AddHours(8);
                            wPhoto = _image;

                            RowID = __docResult.RowID;
                            wDesc = __docResult.wDesc;
                            wStatus = __docResult.wStatus;
                            wFileName = __docResult.wDocName;
                            wFileExt = __docResult.wDocExt;
                            wPhotoGuid = __docResult.wGuid;
                            DocImageErrorMsg = "";
                        } else {
                            __docResult = null;

                            RowID = 0;
                            wDesc = "";
                            wStatus = 'A';
                            wFileName = "";
                            wFileExt = "";

                            if (IsShowDefaultPhoto) {
                                wUpdDt = DateTime.MinValue;
                                wPhoto = wDefaultPhoto;
                            }
                            __docResultLst = new List<GetDocumentByCategoryTypeResult>();
                        }
                    } catch (Exception e) {
                        __docResult = null;
                        DocImageErrorMsg = Lang.global_msgNoPreview;
                        //throw e;
                    }
                }
            } catch (Exception e) {
                __docResult = null;
                DocImageErrorMsg = Lang.global_msgNoPreview;
                //throw e;
            }

        }

        public void ClearPhoto() {
            wPhoto = null;
            wBytePhoto = null;
        }

        private void GetDefaultPhoto() {

            var image = new Image {
                Source = new BitmapImage(
                    new Uri(
                        "pack://application:,,,/RollsMary.Share;Component/Resources/Images/DefaultPhoto.png"))
            };
            wDefaultPhoto = image.Source as BitmapImage;

        }

        private void OnShowPhotoCommand() {

            if (!VisPhoto) {        
                SearchStr = CheckAuthStr;
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = CheckAuthFunc, bType = "ShowAgentPhoto" }, ViewModelCode.AGENT_SUMMARY);
                SearchStr = "";
            }

        }

    }
}