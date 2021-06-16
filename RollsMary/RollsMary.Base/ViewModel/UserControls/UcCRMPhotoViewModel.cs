using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.View.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Data.Linq;
using System.IO;
using System.Linq;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media.Imaging;

namespace RollsMary.Base.ViewModel.UserControls {
    public class UcCRMPhotoViewModel : ViewModelBase {

        public override void Cleanup() {
            //if (wPhoto != null) {
            //    wPhoto.Freeze();
            //    wPhoto = null;
            //}

            //wBytePhoto = null;


            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMPhotoViewModel>(TypeKey);
        }
        public Service.BaseRepository __repository = new Service.BaseRepository();
        //private GetDocumentByCategoryTypeResult __docResult = new GetDocumentByCategoryTypeResult();
        //private List<GetDocumentByCategoryTypeResult> __docResultLst = new List<GetDocumentByCategoryTypeResult>();
        private GetAgentSummaryPhotoResult __docResult = new GetAgentSummaryPhotoResult();
        private List<GetAgentSummaryPhotoResult> __docResultLst = new List<GetAgentSummaryPhotoResult>();

        public UcCRMPhotoViewModel(string title, string wCategory, string wRefTable, long? wRefID, string wFileType, bool isReadOnly = false, bool CanPopup = true) {
            //if (!string.IsNullOrEmpty(title))
            //    this.title = title;
            //else {
            //    this.title = Lang.wPhoto;
            //}
            //this.wCategory = wCategory;
            //this.wRefTable = wRefTable;
            //this.wRefRID = wRefID;
            //this.wFileType = wFileType;
            //this._CanPopup = CanPopup;
            //ucPhotoHeight = "200";
            //ucPhotoWidth = "300";
            //borderThickness = 1;
            //if (isReadOnly)
            //    isVisReadOnly = Visibility.Collapsed;
            //GetPhoto();
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCPHOTO;
            ModuleTitle = "Uc Photo";
        }

        //private BitmapImage _wPhoto;
        //public BitmapImage wPhoto {
        //    get { return _wPhoto; }
        //    set {
        //        Set(() => wPhoto, ref _wPhoto, value);
        //    }
        //}

        private ICommand _SetActiveBtnCommand;
        public ICommand SetActiveBtnCommand {
            get {
                if (_SetActiveBtnCommand == null) {
                    _SetActiveBtnCommand = new RelayCommand<object>(SetActiveBtn);
                }
                return _SetActiveBtnCommand;
            }
        }
        private ICommand _photoClickCommand;
        public ICommand PhotoClickCommand {
            get {
                if (_photoClickCommand == null) {
                    _photoClickCommand = new RelayCommand(OnPhotoClickCommand);
                }
                return _photoClickCommand;
            }
        }

        private BitmapImage _wDefaultPhoto;
        public BitmapImage wDefaultPhoto {
            get { return _wDefaultPhoto; }
            set { Set(() => wDefaultPhoto, ref _wDefaultPhoto, value); }
        }

        private bool __isShowDefaultPhoto = false;
        public bool IsShowDefaultPhoto {
            get { return __isShowDefaultPhoto; }
            set {
                Set(() => IsShowDefaultPhoto, ref __isShowDefaultPhoto, value);
                if (IsShowDefaultPhoto) {
                    GetDefaultPhoto();
                }
            }
        }

        private int _borderThickness;
        public int borderThickness {
            get { return _borderThickness; }
            set { Set(() => borderThickness, ref _borderThickness, value); }
        }

        public GetAgentSummaryPhotoResult docResult {
            get { return __docResult; }
            set {
                Set(() => __docResult, ref __docResult, value);

            }

        }

        public string __DocImageErrorMsg;
        public string DocImageErrorMsg {
            get { return __DocImageErrorMsg; }
            private set {
                Set(() => DocImageErrorMsg, ref __DocImageErrorMsg, value);
            }
        }

        private string _ucPhotoWidth = "250";
        public string ucPhotoWidth {
            get { return _ucPhotoWidth; }
            set { Set(() => ucPhotoWidth, ref _ucPhotoWidth, value); }
        }

        private string _ucPhotoHeight = "150";
        public string ucPhotoHeight {
            get { return _ucPhotoHeight; }
            set { Set(() => ucPhotoHeight, ref _ucPhotoHeight, value); }
        }

        private string _wCategory;
        public string wCategory {
            get { return _wCategory; }
            set {
                Set(() => wCategory, ref _wCategory, value);
            }
        }

        private long? _wRefRID;
        public long? wRefRID {
            get { return _wRefRID; }
            set {
                Set(() => wRefRID, ref _wRefRID, value);
                if (wRefRID != null)
                    GetPhoto();
            }
        }

        private string _wFileType;
        public string wFileType {
            get { return _wFileType; }
            set {
                Set(() => wFileType, ref _wFileType, value);
            }
        }
        private PhotoItem _curPhotoItem;
        public PhotoItem curPhotoItem {
            get { return _curPhotoItem; }
            set {
                Set(() => curPhotoItem, ref _curPhotoItem, value);
            }
        }

        private List<PhotoItem> _PhotoItemList;

        public List<PhotoItem> PhotoItemList {
            get { return _PhotoItemList; }
            set {
                Set(() => PhotoItemList, ref _PhotoItemList, value);
            }
        }
        private bool _ActiveBtnID = true;

        public bool ActiveBtnID {
            get { return _ActiveBtnID; }
            set {
                Set(() => ActiveBtnID, ref _ActiveBtnID, value);
            }
        }

        private bool _ActiveBtnPASSPORT = false;
        public bool ActiveBtnPASSPORT {
            get { return _ActiveBtnPASSPORT; }
            set {
                Set(() => ActiveBtnPASSPORT, ref _ActiveBtnPASSPORT, value);
            }
        }

        private bool _ActiveBtnPHOTO = false;
        public bool ActiveBtnPHOTO {
            get { return _ActiveBtnPHOTO; }
            set {
                Set(() => ActiveBtnPHOTO, ref _ActiveBtnPHOTO, value);
            }
        }

        private bool _ActiveBtnAPPLICATION = false;
        public bool ActiveBtnAPPLICATION {
            get { return _ActiveBtnAPPLICATION; }
            set {
                Set(() => ActiveBtnAPPLICATION, ref _ActiveBtnAPPLICATION, value);
            }
        }

        private bool _ActiveBtnSIGNATURE = false;
        public bool ActiveBtnSIGNATURE {
            get { return _ActiveBtnSIGNATURE; }
            set {
                Set(() => ActiveBtnSIGNATURE, ref _ActiveBtnSIGNATURE, value);
            }
        }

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

        private async void GetPhoto() {
            //wPhoto = null;
            curPhotoItem = null;
            PhotoItemList = null;
            try {
                GetAgentSummaryPhotoRp rp = new GetAgentSummaryPhotoRp();
                rp = await __repository.GetAgentSummaryPhoto(new GetAgentSummaryPhotoRt() { RowID = wRefRID ?? 0, pSizeType = "M" });

                List<PhotoItem> _PhotoItemList = new List<PhotoItem>();
                //Add ID
                _PhotoItemList.Add(SetPhotoItem(rp.wLst.ToList(), "ID"));
                //Add PASSPORT
                _PhotoItemList.Add(SetPhotoItem(rp.wLst.ToList(), "PASSPORT"));
                //Add PHOTO
                _PhotoItemList.Add(SetPhotoItem(rp.wLst.ToList(), "PHOTO"));
                //Add APPLICATION
                _PhotoItemList.Add(SetPhotoItem(rp.wLst.ToList(), "APPLICATION"));
                //Add SIGNATURE
                _PhotoItemList.Add(SetPhotoItem(rp.wLst.ToList(), "SIGNATURE"));

                PhotoItemList = _PhotoItemList;
                __docResultLst = rp.wLst.ToList();

                //Default Show ID
                PhotoItem _PhotoItem = new PhotoItem();
                _PhotoItem = _PhotoItemList.Where(x => x.wType.Equals("ID")).FirstOrDefault();
                curPhotoItem = _PhotoItem;

                SetActiveBtn("ID");



            } catch (Exception ex) {
                __docResult = null;
                DocImageErrorMsg = Lang.global_msgNoPreview;
                //throw e;
            }
        }

        private PhotoItem SetPhotoItem(List<GetAgentSummaryPhotoResult> pLst, string pType) {
            PhotoItem PhotoItem = new PhotoItem();
            GetAgentSummaryPhotoResult GetAgentSummaryPhotoResult = new GetAgentSummaryPhotoResult();
            GetAgentSummaryPhotoResult = pLst.Where(x => x.wType.Equals(pType)).OrderByDescending(x => x.wUpdDt).FirstOrDefault();

            PhotoItem.isActive = false;
            PhotoItem.wPhoto = wDefaultPhoto;
            PhotoItem.RowID = 0;
            PhotoItem.wType = pType;
            switch (pType) {
                case "ID":

                    PhotoItem.isActive = true;
                    PhotoItem.wPhotoTitle = Lang.txtUploadID;
                    break;
                case "PASSPORT":

                    PhotoItem.wPhotoTitle = Lang.txtUploadPassport;
                    break;
                case "PHOTO":

                    PhotoItem.wPhotoTitle = Lang.wPhoto;
                    break;
                case "APPLICATION":

                    PhotoItem.wPhotoTitle = Lang.txtUploadAppForm;
                    break;
                case "SIGNATURE":

                    PhotoItem.wPhotoTitle = Lang.txtUploadSignature;
                    break;
            }


            if (GetAgentSummaryPhotoResult != null) {
                PhotoItem.RowID = GetAgentSummaryPhotoResult.RowID;

                if (GetAgentSummaryPhotoResult.wFileData != null) {

                    Binary bin = GetAgentSummaryPhotoResult.wFileData;
                    byte[] BytePhoto = bin.ToArray();

                    var _image = new BitmapImage();
                    using (var _ms = new MemoryStream(BytePhoto)) {
                        _image.BeginInit();
                        _image.CacheOption = BitmapCacheOption.OnLoad; // here
                        _image.StreamSource = _ms;
                        _image.EndInit();
                    }

                    PhotoItem.wPhoto = _image;
                }
            }

            return PhotoItem;

        }

        private void OnPhotoClickCommand() {
            if (__docResultLst != null) {

                GetAgentSummaryPhotoResult _rt = new GetAgentSummaryPhotoResult();
                _rt = __docResultLst.Where(x => x.RowID.Equals(curPhotoItem.RowID)).FirstOrDefault();


                CreatePopup(typeof(UcPhotoEnlargeView), "PhotoEnlarge", new UploadFileModel() {
                    wRefRID = _rt.wRefRID.ToString(),
                    wDesc = _rt.wDesc,
                    wFile = _rt.wDocName + __docResult.wDocExt,
                    RowID = _rt.RowID,
                    wStatus = _rt.wStatus,
                    wType = _rt.wType,
                    wRefTable = _rt.wRefTable,
                    wCategory = _rt.wCategory,
                    wByteFile = _rt.wFileData.ToArray(),
                    wFileExt = _rt.wDocExt,
                    wFileName = _rt.wDocName,
                    pPhotoGuid = _rt.wGuid,
                    pAllByteFiles = null,
                    wDocumentByCategoryTypeLst = null,
                    pIsShowAddCommand = false,
                    pIsShowDelCommand = false
                }, true, ActionType.EDIT);
            }
        }

        public void ClearPhoto() {
            //wPhoto = null;
            //wBytePhoto = null;
        }

        private void SetActiveBtn(object pType) {

            ActiveBtnID = false;
            ActiveBtnPASSPORT = false;
            ActiveBtnPHOTO = false;
            ActiveBtnSIGNATURE = false;
            ActiveBtnAPPLICATION = false;

            if (PhotoItemList != null) {
                curPhotoItem = PhotoItemList.Where(x => x.wType.Equals(pType)).FirstOrDefault();
            }

            switch (pType.ToString()) {
                case "ID":
                    ActiveBtnID = true;
                    break;
                case "PASSPORT":
                    ActiveBtnPASSPORT = true;
                    break;
                case "PHOTO":
                    ActiveBtnPHOTO = true;
                    break;
                case "SIGNATURE":
                    ActiveBtnSIGNATURE = true;
                    break;
                case "APPLICATION":
                    ActiveBtnAPPLICATION = true;
                    break;
            }


        }
        private void GetDefaultPhoto() {

            var image = new Image {
                Source = new BitmapImage(
                    new Uri(
                        "pack://application:,,,/RollsMary.Share;Component/Resources/Images/DefaultPhoto.png"))
            };
            wDefaultPhoto = image.Source as BitmapImage;

        }
    }

    public class PhotoItem {
        public BitmapImage wPhoto { get; set; }
        public string wPhotoTitle { get; set; }
        public string wType { get; set; }
        public long? RowID { get; set; }
        public bool isActive { get; set; }


    }


}
