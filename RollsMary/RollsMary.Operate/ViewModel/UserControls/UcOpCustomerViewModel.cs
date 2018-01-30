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

    public class UcOpCustomerViewModel : RollsMary.Base.ViewModel.ViewModelBase, IShortItem {

        public override void Cleanup() {
            if (UcPhotoVM_Popup != null) {
                UcPhotoVM_Popup.Cleanup();
            }

            if (UcPhotoVM != null) {
                UcPhotoVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcOpCustomerViewModel>(TypeKey);
        }

        #region private properties
        private string __wCustCName = "";
        private string __wCustNickName = "";
        private string __wGroup = "";
        private string __wRollTranNo = "";
        private string __wAgentCodeIn = "";
        private long? __wCustomerRID = null;
        OperateDbRepository __repository;
        public UcOpCustomerViewModel() {
            __repository = new Service.OperateDbRepository();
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
                TextChanged(wCustCName);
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

        public string wAgentCodeIn {
            get { return __wAgentCodeIn; }
            set {
                if (__wAgentCodeIn == value)
                    return;
                Set(() => wAgentCodeIn, ref __wAgentCodeIn, value);
                wCustCName = "";
                wCustNickName = "";
                __wCustomerRID = null;
                if (!string.IsNullOrEmpty(__wAgentCodeIn)) {
                    GetCustomerLst();
                }

            }
        }

        public string wGroup {
            get { return __wGroup; }
            set {
                Set(() => wGroup, ref __wGroup, value);
            }
        }

        public string wRollTranNo {
            get { return __wRollTranNo; }
            set {
                Set(() => wRollTranNo, ref __wRollTranNo, value);
            }
        }

        public string wCustCName {
            get { return __wCustCName; }
            set {
                Set(() => wCustCName, ref __wCustCName, value);
                if ((wCustomerRID ?? 0) == 0 && wIsEnabled)
                    wIsEnabledNickName = true;
                else
                    wIsEnabledNickName = false;

                wCustNickName = string.Empty;
                if (CustomerDataFullLst != null) {
                    //wCustCName = (wCustCName!= null)? wCustCName.Trim(' '):string.Empty;
                    if (CustomerDataFullLst.Where(q => q.wCustCName == value).Any()) {
                        wCustNickName = CustomerDataFullLst.Where(q => q.wCustCName == value).FirstOrDefault().wNickName;
                        if (IsShowBlackCustMessage && CustomerDataFullLst.Where(q => q.RowID == wCustomerRID).Select(s => s.wIsBlackList).FirstOrDefault() != 'Y') {
                            GetCustomerMappingLst(wCustomerRID ?? 0);
                        }

                    }
                }
                TextChanged(value);
            }
        }

        public string wCustNickName {
            get { return __wCustNickName; }
            set {
                Set(() => wCustNickName, ref __wCustNickName, value);
            }
        }


        public long? wCustomerRID {
            get {
                if (CustomerDataFullLst != null) {
                    if (CustomerDataFullLst.Where(q => q.wCustCName == wCustCName).Count() == 1) {
                        return CustomerDataFullLst.Where(q => q.wCustCName == wCustCName).FirstOrDefault().RowID;
                    } else if (CustomerDataFullLst.Where(q => q.wCustCName == wCustCName).Count() > 1) {   //fix相同名字的客人不能正確獲取wCustomerRID的問題 20171229
                        return __wCustomerRID;
                    }
                }
                return null;
            }
            set {
                Set(() => wCustomerRID, ref __wCustomerRID, value);

                if (CustomerDataFullLst != null) {
                    if (CustomerDataFullLst.Where(q => q.RowID == value).Any()) {
                        wCustCName = CustomerDataFullLst.Where(q => q.RowID == value).FirstOrDefault().wCustCName;
                        wCustNickName = CustomerDataFullLst.Where(q => q.RowID == value).FirstOrDefault().wNickName;
                    }
                }
                RaisePropertyChanged("wCustomerRID");
            }
        }

        private bool _isEnabled = true;
        public bool wIsEnabled {
            get { return _isEnabled; }
            set {
                Set(() => wIsEnabled, ref _isEnabled, value);
                if ((wCustomerRID ?? 0) == 0 && wIsEnabled)
                    wIsEnabledNickName = true;
                else
                    wIsEnabledNickName = false;
            }
        }

        private bool _wIsEnabledNickName = true;
        public bool wIsEnabledNickName {
            get { return _wIsEnabledNickName; }
            set { Set(() => wIsEnabledNickName, ref _wIsEnabledNickName, value); }
        }

        private bool __showUpload = true;
        public bool ShowUpload {
            get { return __showUpload; }
            set {
                Set(() => ShowUpload, ref __showUpload, value);
                UcPhotoVM.isVisReadOnly = value ? Visibility.Visible : Visibility.Collapsed;
            }
        }

        private bool __IsShowCustomerNickName = false;
        public bool IsShowCustomerNickName {
            get { return __IsShowCustomerNickName; }
            set { Set(() => IsShowCustomerNickName, ref __IsShowCustomerNickName, value); }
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

        public string wIDNo {
            get {
                if (CustomerDataFullLst.Where(q => q.RowID == wCustomerRID).Any()) {
                    return CustomerDataFullLst.Where(q => q.RowID == wCustomerRID).FirstOrDefault().wIDNo;
                } else {
                    return "";
                }
            }
        }

        private List<GetCustomerResult> __CustomerDataFullLst;
        public List<GetCustomerResult> CustomerDataFullLst {
            get { return __CustomerDataFullLst; }
            set {
                Set(() => CustomerDataFullLst, ref __CustomerDataFullLst, value);

                if (CustomerDataFullLst == null) {
                    CustomerDataLst = null;
                } else {
                    CustomerDataLst = new List<GetCustomerResult>(CustomerDataFullLst.ToList());
                }
            }
        }

        private List<GetCustomerResult> __CustomerDataLst;
        public List<GetCustomerResult> CustomerDataLst { get { return __CustomerDataLst; } set { Set(() => CustomerDataLst, ref __CustomerDataLst, value); } }

        private GetCustomerMappingLstResult __BlackCustomerMappingData;
        public GetCustomerMappingLstResult BlackCustomerMappingData { get { return __BlackCustomerMappingData; } set { Set(() => BlackCustomerMappingData, ref __BlackCustomerMappingData, value); } }

        private GetCustomerResult __CustomerData;
        public GetCustomerResult CustomerData {
            get {
                return __CustomerData;

            }
            set {
                Set(() => CustomerData, ref __CustomerData, value);

            }
        }


        private bool __isPopImage = false;
        public bool IsPopImage { get { return __isPopImage; } set { Set(() => IsPopImage, ref __isPopImage, value); } }

        private bool __IsDisplayImage_Right = false;
        public bool IsDisplayImageRight { get { return __IsDisplayImage_Right; } set { Set(() => IsDisplayImageRight, ref __IsDisplayImage_Right, value); } }

        private int __customerDataIndex = 0;
        public int CustomerDataIndex { get { return __customerDataIndex; } set { Set(() => CustomerDataIndex, ref __customerDataIndex, value); } }

        private bool __IsShowBlackCustMessage = false;
        public bool IsShowBlackCustMessage { get { return __IsShowBlackCustMessage; } set { Set(() => IsShowBlackCustMessage, ref __IsShowBlackCustMessage, value); } }

        private UcPhotoViewModel __ucPhotoVM_Popup;
        public UcPhotoViewModel UcPhotoVM_Popup {
            get {
                if (__ucPhotoVM_Popup == null) {
                    __ucPhotoVM_Popup = new UcPhotoViewModel("", FileCategory.CUSTOMER.ToString(), "mCustomer", null, FileType.ID.ToString(), true, false);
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
                    __ucPhotoVM = new UcPhotoViewModel("", FileCategory.CUSTOMER.ToString(), "mCustomer", null, FileType.PHOTO.ToString(), false);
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
            FunctionCd = "UCOPCUSTOMER";
        }

        #endregion public functions

        #region private functions
        private void TextChanged(string pText) {
            pText = pText ?? "";
            if (CustomerDataFullLst != null) {
                CustomerDataLst = new List<GetCustomerResult>(CustomerDataFullLst.Where(q => q.wCustName_Display.ToLower().Contains(pText.ToLower())).ToList());
                if (CustomerDataLst.Count > 0 && !__isLockPopup) {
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

        }

        private void OnTextFocusCommand() {
            IsFocusText = true;
        }

        private void OnTextLostFocusCommand() {
            IsFocusText = false;
        }

        private void KeyPress(string pKey) {
            if (CustomerDataFullLst != null) {
                switch (pKey) {
                    case "Down":
                        if (!IsPopupList) {
                            wCustCName = "";
                            wCustNickName = "";
                            TextChanged("");
                            CustomerDataIndex = -1;
                        }
                        if (CustomerDataIndex >= CustomerDataLst.Count) {
                            CustomerDataIndex = CustomerDataLst.Count;
                        } else {
                            CustomerDataIndex = CustomerDataIndex + 1;
                        }
                        break;
                    case "Up":
                        if (CustomerDataIndex > 0) {
                            CustomerDataIndex = CustomerDataIndex - 1;
                        }
                        break;
                    case "Enter":
                        if (CustomerData != null) {
                            wCustomerRID = CustomerData.RowID;
                            wCustCName = CustomerData.wCustCName;
                            wCustNickName = CustomerData.wNickName;
                        }
                        LoadImage(wCustCName);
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
                            wCustCName = "";
                            wCustNickName = "";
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

        private async void GetCustomerLst() {
            GetCustomerRt _rt = new GetCustomerRt() {
                pAgentCodeIn = __wAgentCodeIn,
                pGroup = __wGroup
            };
            GetCustomerRp _rtn = await __repository.GetCustomerAsync(_rt);
            if (_rtn.wLst != null) {
                CustomerDataFullLst = _rtn.wLst.ToList();

                if (__wCustomerRID != null) {
                    if (CustomerDataFullLst.Where(q => q.RowID == __wCustomerRID).Any()) {
                        __isLockPopup = true;
                        wCustCName = CustomerDataFullLst.Where(q => q.RowID == __wCustomerRID).FirstOrDefault().wCustCName;
                        wCustNickName = CustomerDataFullLst.Where(q => q.RowID == __wCustomerRID).FirstOrDefault().wNickName;
                        __isLockPopup = false;
                    }
                }
            } else {
                CustomerDataFullLst = null;
            }
        }

        private async void GetCustomerMappingLst(long custRID) {

            BlackCustomerMappingData = new GetCustomerMappingLstResult();

            GetCustomerMappingLstRt _rt = new GetCustomerMappingLstRt() {
                pCustRID = custRID//CustomerData.RowID
            };
            GetCustomerMappingLstRp _rtn = await __repository.GetCustomerMappingLst(_rt);
            if (_rtn.wLst != null && _rtn.wLst.Count() > 0) {
                BlackCustomerMappingData = _rtn.wLst.Where(r => (r.wMappingCustRID != wCustomerRID && (r.wIsBlackList == 'Y' || r.wMappingIsBlackList == 'Y'))).FirstOrDefault();
                string _orgCust = _rtn.wLst.Where(r => r.wLevel == 0).Select(s => s.wCustCName).FirstOrDefault();
                if (IsShowBlackCustMessage && wCustomerRID > 0 && _orgCust == wCustCName && BlackCustomerMappingData != null && BlackCustomerMappingData.RowID > 0) {
                    string _agentInfo = string.Empty;
                    string _custInfo = string.Empty;
                    if (BlackCustomerMappingData.wIsBlackList == 'Y') {
                        _agentInfo = BlackCustomerMappingData.wAgentCode_Display + " " + BlackCustomerMappingData.wAgentCName;
                        _custInfo = BlackCustomerMappingData.wCustCName;
                    } else if (BlackCustomerMappingData.wMappingIsBlackList == 'Y') {
                        _agentInfo = BlackCustomerMappingData.wMappingAgentCode_Display + " " + BlackCustomerMappingData.wMappingAgentCName;
                        _custInfo = BlackCustomerMappingData.wMappingCustCName;
                    }
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoSimilarCustBlackList, _orgCust, _agentInfo, _custInfo));
                }

            }
        }

        private void SearchImage() {
            if (CustomerData != null) {
                if (CustomerData.wHasPhoto == 'Y' && (IsFocusText || IsFocusBtn || IsFocusLst)) {
                    UcPhotoVM_Popup.wRefRID = CustomerData.RowID;
                    IsPopImage = true;
                } else {
                    UcPhotoVM_Popup.wPhoto = null;
                    IsPopImage = false;
                }
            }
        }

        private void LoadImage(string pText) {
            pText = pText ?? "";
            if (CustomerDataFullLst.Where(q => q.wCustCName.ToLower() == pText.ToLower()).Any()) {
                wRefRID = CustomerDataFullLst.Where(q => q.wCustCName.ToLower() == pText.ToLower()).FirstOrDefault().RowID;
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
            return new ShortSearchPanelItemModel() { ItemTitle = "", ItemValue = wCustCName };
        }
    }


}