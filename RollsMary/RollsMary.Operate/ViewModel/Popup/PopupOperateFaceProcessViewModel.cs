using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Operate.Model;
using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.Service;
using RollsMary.Operate.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models.Operate;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.IO;
using System.Linq;
using System.Windows;
using System.Windows.Input;
using System.Windows.Media.Imaging;

namespace RollsMary.Operate.ViewModel.Popup {

    public class PopupOperateFaceProcessViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupOperateFaceProcessViewModel>(TypeKey);
        }

        #region private properties
        private OperateDbRepository __repositoryDb;

        private OperateFaceProcessModel __currentSelectSimilarCust = null;

        #endregion

        #region Constructor
        public PopupOperateFaceProcessViewModel() {
            __repositoryDb = new OperateDbRepository();
        }
        #endregion

        #region override
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.OPERATEFACEPROCESS;
            //ModuleTitle = Lang.typeOPERATESETTLE_Core;
            TitleName = Lang.txtFaceDetect;

            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null && ParamIn.bData is GetOperateTranDtlResult) {
                OperateTranDtl = (GetOperateTranDtlResult)ParamIn.bData;
                if (OperateTranDtl.RowID > 0) {
                    VisOperateCustPhotoDtl = Visibility.Visible;
                    VisOpCustPhotoLbx = Visibility.Visible;
                    LoadOpCustPhotoDt();

                }
                VisCustMapping = Visibility.Visible;
                LoadCustomerMappingByCustRID();
            }

            base.Preload();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }
        #endregion

        #region properties
        private bool _isPhotoEdit = false;
        private bool __IsOpBusy;
        public bool IsOpBusy {
            get { return __IsOpBusy; }
            set { Set(() => IsOpBusy, ref __IsOpBusy, value); }
        }

        private bool __IsSaveBusy;
        public bool IsSaveBusy { get { return __IsSaveBusy; } set { Set(() => IsSaveBusy, ref __IsSaveBusy, value); } }

        private bool __IsPhotoBusy;
        public bool IsPhotoBusy {
            get { return __IsPhotoBusy; }
            set { Set(() => IsPhotoBusy, ref __IsPhotoBusy, value); }
        }


        private bool __IsUploadBusy;
        public bool IsUploadBusy {
            get { return __IsUploadBusy; }
            set { Set(() => IsUploadBusy, ref __IsUploadBusy, value); }
        }

        private bool __IsShowOpCustPhotoStatus = true;
        public bool IsShowOpCustPhotoStatus { get { return __IsShowOpCustPhotoStatus; } set { Set(() => IsShowOpCustPhotoStatus, ref __IsShowOpCustPhotoStatus, value); } }

        private bool __IsShowFaceDetectStatus = true;
        public bool IsShowFaceDetectStatus { get { return __IsShowFaceDetectStatus; } set { Set(() => IsShowFaceDetectStatus, ref __IsShowFaceDetectStatus, value); } }

        private bool __IsShowSimilarCustStatus = true;
        public bool IsShowSimilarCustStatus { get { return __IsShowSimilarCustStatus; } set { Set(() => IsShowSimilarCustStatus, ref __IsShowSimilarCustStatus, value); } }

        private bool __IsShowOperateTranLstStatus = true;
        public bool IsShowOperateTranLstStatus { get { return __IsShowOperateTranLstStatus; } set { Set(() => IsShowOperateTranLstStatus, ref __IsShowOperateTranLstStatus, value); } }

        private bool __IsSCBusy;
        public bool IsSCBusy {
            get { return __IsSCBusy; }
            set { Set(() => IsSCBusy, ref __IsSCBusy, value); }
        }

        private bool __IsShowCustMapping = true;
        public bool IsShowCustMapping { get { return __IsShowCustMapping; } set { Set(() => IsShowCustMapping, ref __IsShowCustMapping, value); } }


        public GetOperateTranDtlResult OperateTranDtl { get; set; }
        private ObservableCollection<OperateFaceProcessModel> _UploadPhotoLst = new ObservableCollection<OperateFaceProcessModel>();
        public ObservableCollection<OperateFaceProcessModel> UploadPhotoLst {
            get {
                return _UploadPhotoLst;
            }
            set {
                Set(() => UploadPhotoLst, ref _UploadPhotoLst, value);
            }
        }


        private Visibility __VisOperateCustPhotoDtl = Visibility.Collapsed;
        public Visibility VisOperateCustPhotoDtl {
            get { return __VisOperateCustPhotoDtl; }
            set { Set(() => VisOperateCustPhotoDtl, ref __VisOperateCustPhotoDtl, value); }
        }


        private Visibility __VisOpCustPhotoLbx = Visibility.Collapsed;
        public Visibility VisOpCustPhotoLbx {
            get { return __VisOpCustPhotoLbx; }
            set { Set(() => VisOpCustPhotoLbx, ref __VisOpCustPhotoLbx, value); }
        }

        private Visibility __VisCustMapping = Visibility.Collapsed;
        public Visibility VisCustMapping { get { return __VisCustMapping; } set { Set(() => VisCustMapping, ref __VisCustMapping, value); } }


        private ObservableCollection<OpIdentifyFaceCustModel> _OpIdentifyFaceCustModelLst;
        public ObservableCollection<OpIdentifyFaceCustModel> OpIdentifyFaceCustModelLst {
            get {
                return _OpIdentifyFaceCustModelLst;
            }
            set {
                Set(() => OpIdentifyFaceCustModelLst, ref _OpIdentifyFaceCustModelLst, value);
            }
        }

        private ObservableCollection<OpIdentifyFaceCustModel> _OpIdFaceCustSelectItem;
        public ObservableCollection<OpIdentifyFaceCustModel> OpIdFaceCustSelectItem {
            get {
                return _OpIdFaceCustSelectItem;
            }
            set {
                Set(() => OpIdFaceCustSelectItem, ref _OpIdFaceCustSelectItem, value);
            }
        }
        private ObservableCollection<GetOperateTranDtl_ByCustomerRIDResult> _OperateTranLst;
        public ObservableCollection<GetOperateTranDtl_ByCustomerRIDResult> OperateTranLst {
            get {
                return _OperateTranLst;
            }
            set {
                Set(() => OperateTranLst, ref _OperateTranLst, value);
            }
        }

        private ObservableCollection<OpDocumentModel> _OperateCustPhotoDtlLst;
        /// <summary>
        /// 已上傳客人圖片
        /// </summary>
        public ObservableCollection<OpDocumentModel> OperateCustPhotoDtlLst {
            get {
                return _OperateCustPhotoDtlLst;
            }
            set {
                Set(() => OperateCustPhotoDtlLst, ref _OperateCustPhotoDtlLst, value);
            }
        }


        private ObservableCollection<OpDocumentModel> _SimilarCustPhotoLst;
        //相似客人的圖片記錄
        public ObservableCollection<OpDocumentModel> SimilarCustPhotoLst {
            get {
                return _SimilarCustPhotoLst;
            }
            set {
                Set(() => SimilarCustPhotoLst, ref _SimilarCustPhotoLst, value);
            }
        }



        private DataList<GetCustomerMappingByCustRIDResult> _GetCustomerMappingLst;
        /// <summary>
        /// 已上傳客人圖片
        /// </summary>
        public DataList<GetCustomerMappingByCustRIDResult> GetCustomerMappingLst {
            get {
                return _GetCustomerMappingLst;
            }
            set {
                Set(() => GetCustomerMappingLst, ref _GetCustomerMappingLst, value);
            }
        }


        private OpIdentifyFaceCustModel _SelectIdentifyFaceCust;
        public OpIdentifyFaceCustModel SelectIdentifyFaceCust {
            get { return _SelectIdentifyFaceCust; }
            set {
                Set(() => SelectIdentifyFaceCust, ref _SelectIdentifyFaceCust, value);
                GetSimilarPhoto(_SelectIdentifyFaceCust);
                GetOperateSimilarCustDtl(_SelectIdentifyFaceCust);

            }
        }


        private UcPhotoViewModel _UcSimilarCustPhotoVM;
        public UcPhotoViewModel UcSimilarCustPhotoVM {
            get {
                if (_UcSimilarCustPhotoVM == null) {
                    _UcSimilarCustPhotoVM = new UcPhotoViewModel(null, "OPERATETRAND_FACE", "eOperateTran", 0, FileType.PHOTO.ToString());
                    _UcSimilarCustPhotoVM.borderThickness = 0;
                    _UcSimilarCustPhotoVM.isVisReadOnly = Visibility.Collapsed;
                    _UcSimilarCustPhotoVM.ucPhotoWidth = "100";
                    _UcSimilarCustPhotoVM.ucPhotoHeight = "100";
                    _UcSimilarCustPhotoVM.IsAutoSave = false;
                }
                return _UcSimilarCustPhotoVM;
            }
            set { Set(() => UcSimilarCustPhotoVM, ref _UcSimilarCustPhotoVM, value); }
        }

        private UcPagerViewModel _UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
            set { _UcPagerVM = value; }
        }

        #endregion

        #region Command
        private ICommand __ItemAddCommand;

        public ICommand ItemAddCommand {
            get {
                if (__ItemAddCommand == null)
                    __ItemAddCommand = new RelayCommand<object>((param) => OnItemAddCommand(param));
                return __ItemAddCommand;
            }
        }



        private ICommand __ItemDetectCommand;

        public ICommand ItemDetectCommand {
            get {
                if (__ItemDetectCommand == null)
                    __ItemDetectCommand = new RelayCommand<OperateFaceProcessModel>((param) => OnItemDetectCommand(param));
                return __ItemDetectCommand;
            }
        }

        private ICommand __SelectCustCommand;
        public ICommand SelectCustCommand {
            get {
                if (__SelectCustCommand == null) {
                    __SelectCustCommand = new RelayCommand<OpIdentifyFaceCustModel>((param) => OnSelectCustCommand(param));
                }
                return __SelectCustCommand;
            }
        }

        private ICommand _ItemRemoveCommand;
        public ICommand ItemRemoveCommand {
            get {
                if (_ItemRemoveCommand == null) {
                    _ItemRemoveCommand = new RelayCommand<OperateFaceProcessModel>(OnItemRemoveCommand);
                }
                return _ItemRemoveCommand;
            }
        }

        private ICommand __ShowDtl_Command;

        public ICommand ShowDtl_Command {
            get {
                if (__ShowDtl_Command == null)
                    __ShowDtl_Command = new RelayCommand<object>((param) => Check_Detail(param as string));
                return __ShowDtl_Command;
            }
        }


        private ICommand __ShowFaceDetectDtl_Command;

        public ICommand ShowFaceDetectDtl_Command {
            get {
                if (__ShowFaceDetectDtl_Command == null)
                    __ShowFaceDetectDtl_Command = new RelayCommand<object>((param) => Check_Detail(param as string));
                return __ShowFaceDetectDtl_Command;
            }
        }

        private ICommand __ShowSimilarCustDtl_Command;

        public ICommand ShowSimilarCustDtl_Command {
            get {
                if (__ShowSimilarCustDtl_Command == null)
                    __ShowSimilarCustDtl_Command = new RelayCommand<object>((param) => Check_Detail(param as string));
                return __ShowSimilarCustDtl_Command;
            }
        }

        private ICommand __ShowOperateTranLstDtl_Command;

        public ICommand ShowOperateTranLstDtl_Command {
            get {
                if (__ShowOperateTranLstDtl_Command == null)
                    __ShowOperateTranLstDtl_Command = new RelayCommand<object>((param) => Check_Detail(param as string));
                return __ShowOperateTranLstDtl_Command;
            }
        }

        private ICommand __SelectSimilarCustCommand;

        public ICommand SelectSimilarCustCommand {
            get {
                if (__SelectSimilarCustCommand == null)
                    __SelectSimilarCustCommand = new RelayCommand<object>((param) => OnSelectSimilarCustCommand(param));
                return __SelectSimilarCustCommand;
            }
        }

        private ICommand __DelSimilarCustCommand;

        public ICommand DelSimilarCustCommand {
            get {
                if (__DelSimilarCustCommand == null)
                    __DelSimilarCustCommand = new RelayCommand<object>((param) => OnDelSimilarCustCommand(param));
                return __DelSimilarCustCommand;
            }
        }

        private ICommand __ResetSimilarCustCommand;

        public ICommand ResetSimilarCustCommand {
            get {
                if (__ResetSimilarCustCommand == null)
                    __ResetSimilarCustCommand = new RelayCommand<object>((param) => OnResetSimilarCustCommand(param));
                return __ResetSimilarCustCommand;
            }
        }


        #endregion

        #region function

        private void OnItemAddCommand(object param) {
            GetUploadPhotoLst(param);
        }
        private async void GetUploadPhotoLst(object param) {
            string _selectedFile = "";
            Microsoft.Win32.OpenFileDialog dlg = new Microsoft.Win32.OpenFileDialog();
            dlg.DefaultExt = ".jpg";
            dlg.Filter = "Image files(*.jpg) | *.jpg";
            var result = dlg.ShowDialog();

            if (result.HasValue && result.Value) {
                IsUploadBusy = true;
                IsShowFaceDetectStatus = true;
                // User picked one image
                var imageInfo = Utils.GetImageInfoForRendering(dlg.FileName);
                _selectedFile = dlg.FileName;



                try {
                    System.Drawing.Image _image = System.Drawing.Image.FromFile(dlg.FileName);

                    System.Drawing.Image _newImage = Utils.ScaleImage(_image, (int)ConstantString.IMAGERESOLUTION_FOR_DETECTFACE, (int)ConstantString.IMAGERESOLUTION_FOR_DETECTFACE);

                    byte[] _result = Utils.ImageToByteArray(_newImage);

                    System.Drawing.Size _imageSize = Utils.GetImageSize(_result);
                    GetDetectFaceRt _rt = new GetDetectFaceRt();
                    _rt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rt.pDetectFaceModel = new DetectFaceModel() {
                        image_byte_array = _result,
                        image_width = _imageSize.Width,
                        image_height = _imageSize.Height,
                        max_image_size = 300
                    };
                    GetDetectFaceRp _detectRp = await __repositoryDb.GetDetectFace(_rt);
                    if (_detectRp.msg == "OK") {
                        if (_detectRp != null && _detectRp.wRecordCount > 0) {
                            // UploadPhotoLst = new ObservableCollection<GetDetectFaceModel>();
                            _detectRp.wLst.ToList().ForEach(s => UploadPhotoLst.Insert(0, new OperateFaceProcessModel() { _opFaceModel = s }));

                            foreach (var item in UploadPhotoLst) {
                                item.UcOpPhotoViewModel = new UcOpPhotoViewModel(null, "OPERATETRAND_FACE", "eOperateTran", null, "PHOTO");
                                SetUcPhotoViewModel(item.UcOpPhotoViewModel, item._opFaceModel.ImageArray, dlg.FileName, false);
                            }

                            //識別第一條記錄
                            GetIdentifyFace(UploadPhotoLst.FirstOrDefault());
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _detectRp.msg);
                    }


                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + ex.Message);
                } finally {
                    IsUploadBusy = false;
                }

            }
        }
        private UcOpPhotoViewModel SetUcPhotoViewModel(UcOpPhotoViewModel _uVModel, byte[] _ImageArray, string _fileName, bool _isShowDelCommand) {
            var bi = new BitmapImage();
            if (!string.IsNullOrEmpty(_fileName)) {
                _uVModel.wFileName = Path.GetFileNameWithoutExtension(_fileName);
                _uVModel.wFileExt = Path.GetExtension(_fileName);
                _uVModel.wFileExt = _uVModel.wFileExt.Trim('.');
            }
            //var _url = new Uri(_fileName, UriKind.Absolute);
            _uVModel.IsShowAddCommand = false;
            _uVModel.IsShowDelCommand = _isShowDelCommand;
            _uVModel.isVisReadOnly = System.Windows.Visibility.Collapsed;
            _uVModel.ucPhotoWidth = "100";
            _uVModel.ucPhotoHeight = "100";
            _uVModel.borderThickness = 0;
            _uVModel.NewPhoto = true;
            _uVModel.IsAutoSave = false;
            _uVModel.wBytePhoto = _ImageArray;

            //DetectFace Result取得
            var _image = new BitmapImage();
            using (var _ms = new MemoryStream(_ImageArray)) {
                _image.BeginInit();
                _image.CacheOption = BitmapCacheOption.OnLoad; // here
                _image.StreamSource = _ms;
                _image.EndInit();
            }
            _uVModel.wPhoto = _image;

            return _uVModel;
        }

        private void OnItemDetectCommand(OperateFaceProcessModel param) {
            GetIdentifyFace(param);
        }
        private void OnSelectCustCommand(OpIdentifyFaceCustModel pParam) {
            if (pParam.wAgentCodeIn == OperateTranDtl.wAgentCodeIn) {
                GalaSoft.MvvmLight.Messaging.Messenger.Default.Send(new Base.Model.OpSelectCustMessage() { wCustomerRID = pParam.wCustomerRID });
                ShowMessage(DialogType.Information, Lang.msgInfoOpFaceSelectCustSuccess);
            } else {
                ShowMessage(DialogType.Error, Lang.msgErrorOpFaceAgentCodeNotMatch);
            }
        }
        private async void GetIdentifyFace(OperateFaceProcessModel param) {
            __currentSelectSimilarCust = param;
            string _faceId = param._opFaceModel.FaceId;
            byte[] _imageArray = param.UcOpPhotoViewModel.wBytePhoto;
            int _image_width = param._opFaceModel.Width;
            int _image_height = param._opFaceModel.Height;
            if (OpIdentifyFaceCustModelLst != null) {
                OpIdentifyFaceCustModelLst.Clear();
            }
            if (OperateTranLst != null) {
                OperateTranLst.Clear();
            }
            SetUcBusy("Detect", true);
            IsShowSimilarCustStatus = true;
            IsShowOperateTranLstStatus = true;
            GetIdentifyFaceRt _rt = new GetIdentifyFaceRt() {
                pFaceId = _faceId,
                pImageArray = _imageArray,
                pImage_width = _image_width,
                pImage_height = _image_height
            };
            GetIdentifyFaceRp _rp = await __repositoryDb.GetIdentifyFace(_rt);
            if (_rp.msg == "OK") {
                if (_rp.wRecordCount > 0) {
                    OpIdentifyFaceCustModelLst = new ObservableCollection<OpIdentifyFaceCustModel>(_rp.wLst.ToList());
                    OpIdentifyFaceCustModelLst.ToList().ForEach(r => r.wIsSelected = true);
                    if (GetCustomerMappingLst != null) {
                        foreach (var item in GetCustomerMappingLst) {
                            OpIdentifyFaceCustModelLst.Where(r => r.wCustomerRID == item.wMappingCustRID && item.IsShowBtnDelSimilarCust).ToList().ForEach(s => s.wIsSelected = false);
                        }
                    }


                    //取得相似客人的圖
                    // GetSimilarPhoto(OpIdentifyFaceCustModelLst.FirstOrDefault());
                    //相似客人的交易記錄
                    // GetOperateSimilarCustDtl(OpIdentifyFaceCustModelLst.FirstOrDefault());
                    SelectIdentifyFaceCust = OpIdentifyFaceCustModelLst.FirstOrDefault();

                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);

            }
            SetUcBusy("Detect", false);

        }

        //取得相似客人的 圖
        private async void GetSimilarPhoto(OpIdentifyFaceCustModel pCust) {
            if (SimilarCustPhotoLst != null) {
                SimilarCustPhotoLst.Clear();
            }
            if (pCust == null) {
                return;
            }
            IsPhotoBusy = true;
            GetDocumentByCategoryTypeRp _docCustRp = await __repositoryDb.GetDocumentByCategoryType(
                new GetDocumentByCategoryTypeRt() {
                    pRefRID = pCust.wOperateTranRID,
                    pCategory = "OPERATETRAND_FACE",
                    pType = FileType.PHOTO.ToString(),
                    bPageNum = 1,
                    bPageSize = 9999
                });
            if (_docCustRp.msg == "OK") {
                if (_docCustRp.wRecordCount > 0) {
                    SimilarCustPhotoLst = new ObservableCollection<OpDocumentModel>();
                    _docCustRp.wLst.ToList().ForEach(s => SimilarCustPhotoLst.Add(new OpDocumentModel() {
                        wCageCodeIn = s.wCageCodeIn,
                        wCategory = s.wCategory,
                        wCompNo = s.wCompNo,
                        wDesc = s.wDesc,
                        wDocExt = s.wDocExt,
                        wDocName = s.wDocName,
                        wFileDataByte = s.wFileDataByte,
                        wFileData = s.wFileData,
                        wFileDataStreamID = s.wFileDataStreamID,
                        wRefRID = s.wRefRID,
                        ExtensionData = s.ExtensionData,
                        wRefTable = s.wRefTable,
                        wType = s.wType,
                        wStatus = s.wStatus,
                        RowID = s.RowID
                    }));

                    foreach (var item in SimilarCustPhotoLst) {
                        if (item.wFileDataByte != null) {
                            item.UcPhotoViewModel.RowID = item.RowID;
                            item.UcPhotoViewModel.wRefTable = item.wRefTable;
                            item.UcPhotoViewModel.wCategory = item.wCategory;
                            item.UcPhotoViewModel.docResult = item;
                            SetUcPhotoViewModel(item.UcPhotoViewModel, item.wFileDataByte, null, false);

                        }
                    }
                }
            }
            IsPhotoBusy = false;

        }


        private async void LoadOpCustPhotoDt() {
            if (OperateCustPhotoDtlLst != null) {
                OperateCustPhotoDtlLst.Clear();
            }
            OperateDbService.GetDocumentByCategoryTypeRp _docRp = await __repositoryDb.GetDocumentByCategoryType(
                        new OperateDbService.GetDocumentByCategoryTypeRt() {
                            pRefRID = OperateTranDtl.wOperateTranRID,
                            pCategory = "OPERATETRAND_FACE",
                            pType = FileType.PHOTO.ToString(),
                            bPageNum = 1,
                            bPageSize = 9999
                        });

            if (_docRp != null && _docRp.wLst.Count() > 0) {
                OperateCustPhotoDtlLst = new ObservableCollection<OpDocumentModel>();
                _docRp.wLst.ToList().ForEach(s => OperateCustPhotoDtlLst.Add(new OpDocumentModel() {
                    wCageCodeIn = s.wCageCodeIn,
                    wCategory = s.wCategory,
                    wCompNo = s.wCompNo,
                    wDesc = s.wDesc,
                    wDocExt = s.wDocExt,
                    wDocName = s.wDocName,
                    wFileDataByte = s.wFileDataByte,
                    wFileData = s.wFileData,
                    wFileDataStreamID = s.wFileDataStreamID,
                    wRefRID = s.wRefRID,
                    ExtensionData = s.ExtensionData,
                    wRefTable = s.wRefTable,
                    wType = s.wType,
                    wStatus = s.wStatus,
                    RowID = s.RowID
                }));
                foreach (var item in OperateCustPhotoDtlLst) {
                    if (item.wFileDataByte != null) {
                        item.UcPhotoViewModel.RowID = item.RowID;
                        item.UcPhotoViewModel.wRefTable = item.wRefTable;
                        item.UcPhotoViewModel.wCategory = item.wCategory;
                        item.UcPhotoViewModel.docResult = item;
                        item.UcPhotoViewModel.wFaceGroupGuid = OperateTranDtl.wFaceGroupGuid;
                        item.UcPhotoViewModel.IsFaceProcess = true;
                        item.UcPhotoViewModel.PropertyChanged += UcPhotoViewModel_PropertyChanged;
                        SetUcPhotoViewModel(item.UcPhotoViewModel, item.wFileDataByte, null, true);
                    }
                }
            } else {
                VisOpCustPhotoLbx = Visibility.Collapsed;
            }

        }
        private async void LoadCustomerMappingByCustRID() {
            if (GetCustomerMappingLst != null) {
                GetCustomerMappingLst.Clear();
            }


            GetCustomerMappingByCustRIDRt _rt = new GetCustomerMappingByCustRIDRt() { pCustRID = OperateTranDtl.wCustomerRID };
            try {
                IsSCBusy = true;
                OperateDbService.GetCustomerMappingByCustRIDRp _rp = await __repositoryDb.GetCustomerMappingByCustRID(_rt);
                if (_rp.msg == "OK") {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        _rp.wLst.ToList().ForEach(r => r.IsShowBtnDelSimilarCust = true);
                        _rp.wLst.ToList().ForEach(r => r.IsShowBtnResetSimilarCust = false);
                        GetCustomerMappingLst = new DataList<GetCustomerMappingByCustRIDResult>(_rp.wLst);


                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }

            } finally {
                IsSCBusy = false;
            }

        }


        private async void SaveData() {
            if (UploadPhotoLst == null) {
                PopupClose(false);
                return;
            }
            IsSaveBusy = true;
            try {
                //  _savePhotoDataList.ToList().ForEach(s => s.ImageArray = GetResize(s.ImageArray));
                if (OperateTranDtl.RowID == 0) {
                    OperateFaceProcessModel _getDetectFaceModel = new OperateFaceProcessModel();
                    _getDetectFaceModel.opFaceLst = new List<OpFaceModel>();
                    UploadPhotoLst.ToList().ForEach(r => _getDetectFaceModel.opFaceLst.Add(r._opFaceModel));
                    _getDetectFaceModel.customerMappingLst = new List<GetCustomerMappingByCustRIDResult>();
                    if (GetCustomerMappingLst != null) {
                        if (GetCustomerMappingLst.Count > 0) {
                            _getDetectFaceModel.customerMappingLst = (from o in GetCustomerMappingLst
                                                                      where o.RecordState == "I" || o.RecordState == "D"
                                                                      select new GetCustomerMappingByCustRIDResult() {
                                                                          RowID = o.RowID,
                                                                          wCustomerRID = o.wCustomerRID,
                                                                          wMappingCustRID = o.wMappingCustRID,
                                                                          wUpdBy = o.wUpdBy,
                                                                          wUpdDt = o.wUpdDt,
                                                                          RecordState = o.RecordState
                                                                      }).ToList();

                        }

                    }
                    ParamOut = _getDetectFaceModel;
                    PopupClose(true);
                } else {
                    SetOperateTranFaceRt _rt = new SetOperateTranFaceRt() { pOperateTranDtlRID = OperateTranDtl.RowID, pFaceData = UploadPhotoLst.ToList().Select(s => s._opFaceModel).ToArray() };
                    OnlyMsgRp _rp = await __repositoryDb.SetOperateTranFace(_rt);
                    SaveCustomerMapping();
                    if (SysInfo.IsOK(_rp.msg)) {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        //   ParamOut = new PopuOpIdentifyFaceCustModel() { wCustCName = OpIdentifyFaceCustModelLst.Select(s => s.wCustCName).FirstOrDefault() };

                        PopupClose(true);
                    } else {
                        ShowMessage(DialogType.Error, _rp.msg);
                    }

                }
            } finally {
                IsSaveBusy = false;
            }
        }

        private async void SaveCustomerMapping() {
            if (GetCustomerMappingLst != null && GetCustomerMappingLst.Where(r => r.wCustomerRID != r.wMappingCustRID && (r.RecordState == "I" || r.RecordState == "D")).Count() > 0) {
                GetCustomerMappingByCustRIDResult[] _lst = (from o in GetCustomerMappingLst
                                                            where o.wCustomerRID != o.wMappingCustRID && (o.RecordState == "I" || o.RecordState == "D")
                                                            select new GetCustomerMappingByCustRIDResult {
                                                                RowID = o.RowID,
                                                                wCustomerRID = o.wCustomerRID,
                                                                wMappingCustRID = o.wMappingCustRID,
                                                                wUpdBy = o.wUpdBy,
                                                                wUpdDt = o.wUpdDt,
                                                                RecordState = o.RecordState
                                                            }).ToArray();

                SetCustomerMappingRt _rt = new SetCustomerMappingRt() { pLst = _lst, bMainCompNo = LoginInfo.wCompNo };
                try {
                    IsSCBusy = true;
                    OperateDbService.OnlyMsgRp _rp = await __repositoryDb.SetCustomerMapping(_rt);
                    if (_rp.msg != "OK") {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                    }

                } finally {
                    IsSCBusy = false;
                }
            }

        }

        private byte[] GetUploadResize(byte[] pImageArray, int pWidth, int pHeight, double pMaxSize = ConstantString.IMAGERESOLUTION) {
            try {
                var _image = new BitmapImage();
                using (var _ms = new MemoryStream(pImageArray)) {
                    _image.BeginInit();
                    _image.CacheOption = BitmapCacheOption.OnLoad; // here
                    _image.StreamSource = _ms;
                    _image.EndInit();
                }

                int _longSide = Math.Max(pHeight, pWidth);
                double _ratio = (_longSide >= pMaxSize) ? (pMaxSize / _longSide) : 1;
                _image.DecodePixelHeight = (int)(pHeight * _ratio);
                _image.DecodePixelWidth = (int)(pWidth * _ratio);
                //wPhoto.EndInit();

                byte[] data;
                JpegBitmapEncoder encoder = new JpegBitmapEncoder();
                encoder.Frames.Add(BitmapFrame.Create(_image));
                using (MemoryStream ms = new MemoryStream()) {
                    encoder.Save(ms);
                    data = ms.ToArray();
                }
                return data;
            } catch {
                return pImageArray;
            }
        }

        private byte[] GetResize(byte[] pImageArray, double pMaxSize = ConstantString.IMAGERESOLUTION) {
            try {
                var _image = new BitmapImage();
                using (var _ms = new MemoryStream(pImageArray)) {
                    _image.BeginInit();
                    _image.CacheOption = BitmapCacheOption.OnLoad; // here
                    _image.StreamSource = _ms;
                    _image.EndInit();
                }

                System.Drawing.Size _size = Utils.GetImageSize(pImageArray);

                int _longSide = Math.Max(_size.Height, _size.Width);
                double _ratio = (_longSide >= pMaxSize) ? (pMaxSize / _longSide) : 1;
                _image.DecodePixelHeight = (int)(_size.Height * _ratio);
                _image.DecodePixelWidth = (int)(_size.Width * _ratio);
                //wPhoto.EndInit();

                byte[] data;
                JpegBitmapEncoder encoder = new JpegBitmapEncoder();
                encoder.Frames.Add(BitmapFrame.Create(_image));
                using (MemoryStream ms = new MemoryStream()) {
                    encoder.Save(ms);
                    data = ms.ToArray();
                }
                return data;
            } catch {
                return pImageArray;
            }
        }

        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    //  GetOperateSimilarCustDtl();
                    break;
            }
        }

        private async void GetOperateSimilarCustDtl(OpIdentifyFaceCustModel pCust = null) {
            if (OperateTranLst != null) {
                OperateTranLst.Clear();
            }
            if (pCust == null) {
                return;
            }
            IsOpBusy = true;
            IsShowOperateTranLstStatus = true;
            long _customerRID = pCust.wCustomerRID;
            GetOperateTranDtl_ByCustomerRIDRt _rt = new GetOperateTranDtl_ByCustomerRIDRt() {
                pCustomerRID = _customerRID,
                bPageNum = _UcPagerVM.PageNum,
                bPageSize = _UcPagerVM.PageSize,
                bSort = _UcPagerVM.SortParam

            };
            GetOperateTranDtl_ByCustomerRIDRp _rp = await __repositoryDb.GetOperateTranDtl_ByCustomerRID(_rt);
            if (_rp.msg == "OK") {
                if (_rp.wRecordCount > 0) {
                    OperateTranLst = new ObservableCollection<GetOperateTranDtl_ByCustomerRIDResult>(_rp.wLst);
                } else {
                    UcPagerVM.RecordCount = 0;
                    if (OperateTranLst != null) {
                        OperateTranLst.Clear();
                    }
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
            IsOpBusy = false;
        }

        private void OnItemRemoveCommand(OperateFaceProcessModel pObj) {
            if (pObj != null) {
                if (UploadPhotoLst == null) {
                    return;
                }
                if (UploadPhotoLst.Contains(pObj)) {
                    UploadPhotoLst.Remove(pObj);
                    if (__currentSelectSimilarCust == pObj) {
                        if (OpIdentifyFaceCustModelLst != null) {
                            OpIdentifyFaceCustModelLst.Clear();
                        }
                        if (SimilarCustPhotoLst != null) {
                            SimilarCustPhotoLst.Clear();
                        }
                        if (OperateTranLst != null) {
                            OperateTranLst.Clear();
                        }
                    }

                }

                _isPhotoEdit = true;

            }

        }
        private void UcPhotoViewModel_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "RowID":
                    if (sender is UcPhotoViewModel) {
                        UcPhotoViewModel _UVPhoto = (UcPhotoViewModel)sender;
                        if (_UVPhoto != null && _UVPhoto.RowID == 0) {
                            OpDocumentModel _model = OperateCustPhotoDtlLst.Where(r => r.UcPhotoViewModel.RowID == 0).FirstOrDefault();
                            if (_model != null) {
                                OperateCustPhotoDtlLst.Remove(_model);
                            }

                        }

                    }
                    break;
                default:
                    break;
            }
        }


        private void Check_Detail(string DetailTitle) {
            switch (DetailTitle) {
                case "OPCUSTPHOTO":
                    IsShowOpCustPhotoStatus = !IsShowOpCustPhotoStatus;
                    break;
                case "FACEDETECT":
                    IsShowFaceDetectStatus = !IsShowFaceDetectStatus;
                    break;
                case "SIMILARCUST":
                    IsShowSimilarCustStatus = !IsShowSimilarCustStatus;
                    break;
                case "OPERATETRANLST":
                    IsShowOperateTranLstStatus = !IsShowOperateTranLstStatus;
                    break;
                case "CUSTMAPPING":
                    IsShowCustMapping = !IsShowCustMapping;
                    break;

            }
        }

        private void SetUcBusy(string pAction, bool pIsBusy) {

            switch (pAction) {
                case "Detect":
                    IsOpBusy = pIsBusy;
                    IsPhotoBusy = pIsBusy;
                    IsBusy = pIsBusy;
                    break;
                default:
                    break;
            }

        }

        private void OnSelectSimilarCustCommand(object o) {
            if (o != null && o is OpIdentifyFaceCustModel) {
                OpIdentifyFaceCustModel _model = (OpIdentifyFaceCustModel)o;
                if (GetCustomerMappingLst != null && GetCustomerMappingLst.Where(r => r.wMappingCustRID == _model.wCustomerRID).Count() > 0) {
                    if (GetCustomerMappingLst.Where(r => r.wMappingCustRID == _model.wCustomerRID && r.RecordState != "D").Count() > 0) {
                        ShowMessage(DialogType.Information, Lang.global_msgRecordExist);
                    } else {
                        GetCustomerMappingLst.Where(r => r.wMappingCustRID == _model.wCustomerRID && r.RecordState == "D").ToList().ForEach(r => r.IsShowBtnDelSimilarCust = true);
                        GetCustomerMappingLst.Where(r => r.wMappingCustRID == _model.wCustomerRID && r.RecordState == "D").ToList().ForEach(r => r.RecordState = "U");
                    }

                } else {
                    if (GetCustomerMappingLst == null) {
                        GetCustomerMappingLst = new DataList<GetCustomerMappingByCustRIDResult>();
                    }
                    GetCustomerMappingLst.Add(new GetCustomerMappingByCustRIDResult() {
                        RowID = 0,
                        wCustomerRID = OperateTranDtl.wCustomerRID ?? 0,
                        wMappingCustRID = _model.wCustomerRID,
                        wMappingAgentCode = _model.wAgentCode,
                        wMappingAgentCodeIn = _model.wAgentCodeIn,
                        wMappingAgentCName = _model.wAgentCodeIn,
                        wMappingAgentCode_Display = _model.wAgentCode_Display,
                        wMappingBlackListRemark = _model.wBlackListRemark,
                        wMappingCustCName = _model.wCustCName,
                        wMappingIsBlackList = _model.wIsBlackList,
                        wMappingNickName = _model.wCustNickName,
                        RecordState = "I",
                        wUpdBy = LoginInfo.wUserRid ?? 0
                    });


                }
                if (OpIdentifyFaceCustModelLst != null && OpIdentifyFaceCustModelLst.Count() > 0) {
                    OpIdentifyFaceCustModelLst.Where(r => r.wCustomerRID == _model.wCustomerRID).ToList().ForEach(r => r.wIsSelected = false);
                }



            }
        }

        private void OnDelSimilarCustCommand(object o) {
            if (o != null && o is GetCustomerMappingByCustRIDResult) {
                GetCustomerMappingByCustRIDResult _model = (GetCustomerMappingByCustRIDResult)o;
                if (_model.RowID > 0) {
                    _model.RecordState = "D";
                    _model.IsShowBtnDelSimilarCust = false;
                } else {
                    if (GetCustomerMappingLst != null) {
                        GetCustomerMappingLst.Remove(_model);
                    }

                }
                if (OpIdentifyFaceCustModelLst != null && OpIdentifyFaceCustModelLst.Count() > 0) {
                    OpIdentifyFaceCustModelLst.Where(r => r.wCustomerRID == _model.wMappingCustRID).ToList().ForEach(r => r.wIsSelected = true);
                }



            }
        }

        private void OnResetSimilarCustCommand(object o) {
            if (o != null && o is GetCustomerMappingByCustRIDResult) {
                GetCustomerMappingByCustRIDResult _model = (GetCustomerMappingByCustRIDResult)o;
                _model.RecordState = _model.RowID == 0 ? "I" : "U";
                _model.IsShowBtnDelSimilarCust = true;

                if (OpIdentifyFaceCustModelLst != null && OpIdentifyFaceCustModelLst.Count() > 0) {
                    OpIdentifyFaceCustModelLst.Where(r => r.wCustomerRID == _model.wMappingCustRID).ToList().ForEach(r => r.wIsSelected = false);
                }

            }
        }

        #endregion
    }
}