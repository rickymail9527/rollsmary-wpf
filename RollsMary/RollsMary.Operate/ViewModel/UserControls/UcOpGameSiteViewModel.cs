using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Operate.View.UserControls {

    public class UcOpGameSiteViewModel : RollsMary.Base.ViewModel.ViewModelBase, IShortItem {
        public override void Cleanup() {
            if (UcPhotoVM_Popup != null) {
                UcPhotoVM_Popup.Cleanup();
            }

            if (UcPhotoVM != null) {
                UcPhotoVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcOpGameSiteViewModel>(TypeKey);
        }

        #region private properties

        OperateDbRepository __repository;
        public UcOpGameSiteViewModel() {

        }

        #endregion private properties

        #region commands

        private ICommand __selectionChangedCommand;
        public ICommand SelectionChangedCommand {
            get {
                if (__selectionChangedCommand == null) {
                    __selectionChangedCommand = new RelayCommand(SelectionChanged);
                }
                return __selectionChangedCommand;
            }
        }

        private ICommand __keyCommand;
        public ICommand KeyCommand {
            get {
                if (__keyCommand == null) { __keyCommand = new RelayCommand<object>((prarm) => KeyPress(prarm as string)); }
                return __keyCommand;
            }
        }

        private ICommand __textLostfocusCommand;
        public ICommand TextLostFocusCommand {
            get {
                if (__textLostfocusCommand == null) {
                    __textLostfocusCommand = new RelayCommand(OnTextLostFocusCommand);
                }
                return __textLostfocusCommand;
            }
        }

        private ICommand __textFocusCommand;
        public ICommand TextFocusCommand {
            get {
                if (__textFocusCommand == null) {
                    __textFocusCommand = new RelayCommand(OnTextFocusCommand);
                }
                return __textFocusCommand;
            }
        }

        #endregion commands

        #region getters and setters
        public bool IsPopupList { get { return (IsFocusText || IsFocusBtn || IsFocusLst) && !__isLockPopup; } }

        private bool __isFocusText = false;
        public bool IsFocusText {
            get { return __isFocusText; }
            set {
                Set(() => IsFocusText, ref __isFocusText, value);
                TextChanged(wTitleField);
                //RaisePropertyChanged("IsPopupList");
            }
        }

        private bool __isFocusBtn = false;
        public bool IsFocusBtn {
            get { return __isFocusBtn; }
            set {
                Set(() => IsFocusBtn, ref __isFocusBtn, value);
                RaisePropertyChanged("IsPopupList");
            }
        }

        private bool __isFocusLst = false;
        public bool IsFocusLst {
            get { return __isFocusLst; }
            set {
                Set(() => IsFocusLst, ref __isFocusLst, value);
                RaisePropertyChanged("IsPopupList");
            }
        }

        private bool __isLockPopup = false;
        public bool IsLockPopup {
            get { return __isLockPopup; }
            set { Set(() => IsLockPopup, ref __isLockPopup, value); }
        }
        private string __wTitleField = "";
        public string wTitleField {
            get { return __wTitleField; }
            set {
                Set(() => wTitleField, ref __wTitleField, value);
                TextChanged(value);
            }
        }

        private string __wCode = null;
        public string wCode {
            get {
                if (GameSiteDataFullLst != null) {
                    //wTitleField = (wTitleField!= null)? wTitleField.Trim(' '):string.Empty;
                    if (GameSiteDataFullLst.Where(q => q.wTitleField == wTitleField).Any()) {
                        return GameSiteDataFullLst.Where(q => q.wTitleField == wTitleField).Select(s => s.wCodeField).FirstOrDefault();
                    } else {
                        return null;
                    }
                }
                return null;
            }
            set {
                Set(() => wCode, ref __wCode, value);

                if (GameSiteDataFullLst != null) {
                    if (GameSiteDataFullLst.Where(q => q.wCodeField == value).Any()) {
                        wTitleField = GameSiteDataFullLst.Where(q => q.wCodeField == value).Select(s => s.wTitleField).FirstOrDefault();
                    }
                }
            }
        }

        private bool _isEnabled = true;
        public bool wIsEnabled {
            get { return _isEnabled; }
            set { Set(() => wIsEnabled, ref _isEnabled, value); }
        }

        private bool __showUpload = true;
        public bool ShowUpload {
            get { return __showUpload; }
            set {
                Set(() => ShowUpload, ref __showUpload, value);
                UcPhotoVM.isVisReadOnly = value ? Visibility.Visible : Visibility.Collapsed;
            }
        }

        private bool __allowUpload = true;
        public bool AllowUpload {
            get { return __allowUpload; }
            set { Set(() => AllowUpload, ref __allowUpload, value); }
        }

        private long? __wRefRID = null;

        public long? wRefRID {
            get { return __wRefRID; }
            set { Set(() => wRefRID, ref __wRefRID, value); }
        }


        private short __wHaveStaff;
        public short wHaveStaff {
            get { return __wHaveStaff; }
            set {
                Set(() => wHaveStaff, ref __wHaveStaff, value);
                //TextChanged(value);
            }
        }

        private List<OP_GetOperateGameSiteLstResult> __GameSiteDataFullLst;
        public List<OP_GetOperateGameSiteLstResult> GameSiteDataFullLst {
            get { return __GameSiteDataFullLst; }
            set {
                Set(() => GameSiteDataFullLst, ref __GameSiteDataFullLst, value);

                if (GameSiteDataFullLst == null) {
                    GameSiteDataLst = new List<OP_GetOperateGameSiteLstResult>();
                } else {
                    GameSiteDataLst = new List<OP_GetOperateGameSiteLstResult>(GameSiteDataFullLst.ToList());
                }
            }
        }

        private List<OP_GetOperateGameSiteLstResult> __GameSiteDataLst;
        public List<OP_GetOperateGameSiteLstResult> GameSiteDataLst {
            get { return __GameSiteDataLst; }
            set {
                Set(() => GameSiteDataLst, ref __GameSiteDataLst, value);
                if (__GameSiteDataLst == null) {
                    __GameSiteDataLst = new List<OP_GetOperateGameSiteLstResult>();
                }
            }
        }

        private OP_GetOperateGameSiteLstResult __GameSiteData;
        public OP_GetOperateGameSiteLstResult GameSiteData {
            get {
                if (__GameSiteData == null) {
                    __GameSiteData = new OP_GetOperateGameSiteLstResult();
                }
                return __GameSiteData;
            }
            set {
                Set(() => GameSiteData, ref __GameSiteData, value);
                if (string.IsNullOrEmpty(__wCode)) {
                    wCode = GameSiteData.wCodeField;
                }
            }
        }


        private bool __isPopImage = false;
        public bool IsPopImage { get { return __isPopImage; } set { Set(() => IsPopImage, ref __isPopImage, value); } }

        private bool __IsDisplayImage_Right = false;
        public bool IsDisplayImageRight {
            get {
                return __IsDisplayImage_Right;
            }
            set {
                Set(() => IsDisplayImageRight, ref __IsDisplayImage_Right, value);

            }
        }

        private int __GameSiteDataIndex = 0;
        public int GameSiteDataIndex {
            get {
                return __GameSiteDataIndex;
            }
            set {
                Set(() => GameSiteDataIndex, ref __GameSiteDataIndex, value);
            }
        }


        private UcPhotoViewModel __ucPhotoVM_Popup;
        public UcPhotoViewModel UcPhotoVM_Popup {
            get {
                if (__ucPhotoVM_Popup == null) {
                    __ucPhotoVM_Popup = new UcPhotoViewModel("", FileCategory.OPERATE.ToString(), "mGameSite", null, FileType.ID.ToString(), true, false);
                    __ucPhotoVM_Popup.title = Lang.txtUploadPassport;
                    __ucPhotoVM_Popup.borderThickness = 0;
                }
                return __ucPhotoVM_Popup;
            }
        }

        private UcPhotoViewModel __ucPhotoVM;
        public UcPhotoViewModel UcPhotoVM {
            get {
                if (__ucPhotoVM == null) {
                    __ucPhotoVM = new UcPhotoViewModel("", FileCategory.OPERATE.ToString(), "mGameSite", null, FileType.ID.ToString(), false);
                    __ucPhotoVM.borderThickness = 0;
                    __ucPhotoVM.ucPhotoHeight = "100";
                    __ucPhotoVM.ucPhotoWidth = "100";
                }
                return __ucPhotoVM;
            }
        }
        #endregion

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "UCOPGAMESITE";
            if (__repository == null) {
                __repository = new Service.OperateDbRepository();
            }
            GetGameSiteLst();
        }




        #endregion public functions

        #region private functions
        private void TextChanged(string pText) {
            pText = pText ?? "";
            if (GameSiteDataFullLst != null) {
                GameSiteDataLst = new List<OP_GetOperateGameSiteLstResult>(GameSiteDataFullLst.Where(q => q.wTitleField.ToLower().Contains(pText.ToLower())).ToList());
                if (GameSiteDataLst.Count > 0 && !__isLockPopup) {
                    RaisePropertyChanged("IsPopupList");
                } else {
                    RaisePropertyChanged("IsPopupList");
                    IsPopImage = false;
                }
                LoadImage(pText);
            }
        }

        private void SelectionChanged() {
            SearchImage();
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Send(GameSiteData);
        }

        private void OnTextFocusCommand() {
            IsFocusText = true;
        }

        private void OnTextLostFocusCommand() {
            IsFocusText = false;
        }

        private void KeyPress(string pKey) {
            if (GameSiteDataFullLst != null) {
                switch (pKey) {
                    case "Down":
                        if (!IsPopupList) {
                            wTitleField = "";
                            TextChanged("");
                            GameSiteDataIndex = -1;
                        }
                        if (GameSiteDataIndex >= GameSiteDataLst.Count) {
                            GameSiteDataIndex = GameSiteDataLst.Count;
                        } else {
                            GameSiteDataIndex = GameSiteDataIndex + 1;
                        }
                        break;
                    case "Up":
                        if (GameSiteDataIndex > 0) {
                            GameSiteDataIndex = GameSiteDataIndex - 1;
                        }
                        break;
                    case "Enter":
                        if (GameSiteData != null) {
                            wTitleField = GameSiteData.wTitleField;
                        }
                        LoadImage(wTitleField);
                        IsPopImage = false;
                        IsFocusText = false;
                        IsFocusBtn = false;
                        IsFocusLst = false;
                        //RaisePropertyChanged("IsPopupList");
                        break;
                    case "ShowList":
                        if (IsPopupList) {
                            //RaisePropertyChanged("IsPopupList");
                            TextChanged("");
                            IsPopImage = false;
                        } else {
                            wTitleField = "";
                            TextChanged("");
                            SearchImage();
                        }
                        break;
                    case "Btn_GotFocus":
                        IsFocusBtn = true;
                        break;
                    case "Btn_LostFocus":
                        IsFocusBtn = false;
                        break;
                    case "Lst_GotFocus":
                        IsFocusLst = true;
                        break;
                    case "Lst_LostFocus":
                        IsFocusLst = false;
                        break;

                    default:
                        break;
                }
            }
        }

        private void GetGameSiteLst() {

            GetOperateGameSiteLstRp _rtn = __repository.OP_GetOperateGameSiteLst();
            if (_rtn.wLst != null) {
                GameSiteDataFullLst = _rtn.wLst.ToList();
                GameSiteDataFullLst.Insert(0, new OP_GetOperateGameSiteLstResult() { wCodeField = string.Empty, wHaveStaffField = 0, wTitleField = Lang.txtAddNewSite });
                //GameSiteData = _rtn.wLst.OrderBy(g => g.wSeqNoField).FirstOrDefault();
                //wCode = GameSiteData.wCodeField;

                //if (GameSiteDataFullLst.Where(q => q.wCodeField == __wCode).Any()) {
                //    __isLockPopup = true;
                //    wTitleField = GameSiteDataFullLst.Where(q => q.wCodeField == __wCode).Select(s => wTitleField).FirstOrDefault();
                //    __isLockPopup = false;
                //}

            } else {
                if (GameSiteDataFullLst != null) {
                    GameSiteDataFullLst.Clear();
                }

            }
        }

        private void SearchImage() {
            if (GameSiteData != null) {
                //if (GameSiteData.wHasPhoto == 'Y' && (IsFocusText || IsFocusBtn || IsFocusLst)) {
                //    UcPhotoVM_Popup.wRefRID = GameSiteData.wCodeField;
                //    IsPopImage = true;
                //} else {
                UcPhotoVM_Popup.wPhoto = null;
                IsPopImage = false;
                //}
            }
        }

        private void LoadImage(string pText) {
            pText = pText ?? "";
            if (GameSiteDataFullLst.Where(q => q.wTitleField.ToLower() == pText.ToLower()).Any()) {
                wRefRID = GameSiteDataFullLst.Where(q => q.wTitleField.ToLower() == pText.ToLower()).Select(s => s.rowIDField).FirstOrDefault();
                UcPhotoVM.wRefRID = wRefRID;
            } else {
                UcPhotoVM.wPhoto = null;
                wRefRID = null;
            }
        }
        #endregion private functions

        public string ToString() {
            string _str = string.Empty;
            return _str;
        }

        public ShortSearchPanelItemModel ToShortItem() {
            return new ShortSearchPanelItemModel() { ItemTitle = "", ItemValue = wTitleField };
        }
    }


}