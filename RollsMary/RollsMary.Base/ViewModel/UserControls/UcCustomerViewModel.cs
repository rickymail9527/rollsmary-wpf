using System.Collections.Generic;
using System.Linq;
using System.Windows;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.View.Popup;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Base.ViewModel.UserControls {

    public class UcCustomerViewModel : ViewModelBase, IShortItem {

        public override void Cleanup() {
            if (UcPhotoVM_Popup != null) {
                UcPhotoVM_Popup.Cleanup();
            }

            if (UcPhotoVM != null) {
                UcPhotoVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCustomerViewModel>(TypeKey);
        }

        #region private properties
        private string __wCustCName = "";
        private string __wGroup = "";
        private string __wRollTranNo = "";
        private string __wAgentCodeIn = "";
        private long? __wCustomerRID = null;


        private Service.BaseRepository __repository = new Service.BaseRepository();
        #endregion private properties

        #region commands

        private RelayCommand __selectionChangedCommand;
        public RelayCommand SelectionChangedCommand {
            get {
                if (__selectionChangedCommand == null) {
                    __selectionChangedCommand = new RelayCommand(SelectionChanged);
                }
                return __selectionChangedCommand;
            }
        }

        private RelayCommand<object> __keyCommand;
        public RelayCommand<object> KeyCommand {
            get {
                if (__keyCommand == null) { __keyCommand = new RelayCommand<object>((prarm) => KeyPress(prarm as string)); }
                return __keyCommand;
            }
        }

        private RelayCommand __textLostfocusCommand;
        public RelayCommand TextLostFocusCommand {
            get {
                if (__textLostfocusCommand == null) {
                    __textLostfocusCommand = new RelayCommand(OnTextLostFocusCommand);
                }
                return __textLostfocusCommand;
            }
        }

        private RelayCommand __textFocusCommand;
        public RelayCommand TextFocusCommand {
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
                __wCustomerRID = null;
                GetCustomerLst();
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
                TextChanged(value);
            }
        }
      
        public long? wCustomerRID {
            get {
                if (CustomerDataFullLst != null) {
                    //wCustCName = (wCustCName!= null)? wCustCName.Trim(' '):string.Empty;
                    if (CustomerDataFullLst.Where(q => q.wCustCName == wCustCName).Any()) {
                        return CustomerDataFullLst.Where(q => q.wCustCName == wCustCName).FirstOrDefault().RowID;
                    } else {
                        return null;
                    }
                }
                return null;
            }
            set {
                Set(() => wCustomerRID, ref __wCustomerRID, value);

                if (CustomerDataFullLst != null) {
                    if (CustomerDataFullLst.Where(q => q.RowID == value).Any()) {
                        wCustCName = CustomerDataFullLst.Where(q => q.RowID == value).FirstOrDefault().wCustCName;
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

        public string wIDNo {
            get {
                var _crid = wCustomerRID;

                if (CustomerDataFullLst != null && CustomerDataFullLst.Where(q => q.RowID == _crid).Any()) {
                    return CustomerDataFullLst.Where(q => q.RowID == _crid).FirstOrDefault().wIDNo;
                } else {
                    return "";
                }
            }
        }

        public string wIDType {
            get {
                var _crid = wCustomerRID;

                if (CustomerDataFullLst != null && CustomerDataFullLst.Where(q => q.RowID == _crid).Any()) {
                    return CustomerDataFullLst.Where(q => q.RowID == _crid).FirstOrDefault().wIDType;
                } else {
                    return "";
                }
            }
        }

        public char? wIsCertification {
            get {
                var _crid = wCustomerRID;

                if (CustomerDataFullLst != null && CustomerDataFullLst.Where(q => q.RowID == _crid).Any()) {
                    return CustomerDataFullLst.Where(q => q.RowID == _crid).FirstOrDefault().wIsCertification;
                } else {
                    return 'N';
                }
            }
        }

        private List<GetCustomer_UserControlResult> __CustomerDataFullLst;
        public List<GetCustomer_UserControlResult> CustomerDataFullLst {
            get { return __CustomerDataFullLst; }
            set {
                Set(() => CustomerDataFullLst, ref __CustomerDataFullLst, value);

                if (CustomerDataFullLst == null) {
                    CustomerDataLst = null;
                } else {
                    CustomerDataLst = new List<GetCustomer_UserControlResult>(CustomerDataFullLst.ToList());
                }
            }
        }

        private List<GetCustomer_UserControlResult> __CustomerDataLst;
        public List<GetCustomer_UserControlResult> CustomerDataLst { get { return __CustomerDataLst; } set { Set(() => CustomerDataLst, ref __CustomerDataLst, value); } }

        private GetCustomer_UserControlResult __CustomerData;
        public GetCustomer_UserControlResult CustomerData { get { return __CustomerData; } set { Set(() => CustomerData, ref __CustomerData, value); } }


        private bool __isPopImage = false;
        public bool IsPopImage { get { return __isPopImage; } set { Set(() => IsPopImage, ref __isPopImage, value); } }

        private bool __IsDisplayImage_Right = false;
        public bool IsDisplayImageRight { get { return __IsDisplayImage_Right; } set { Set(() => IsDisplayImageRight, ref __IsDisplayImage_Right, value); } }

        private int __customerDataIndex = -1;
        public int CustomerDataIndex { get { return __customerDataIndex; } set { Set(() => CustomerDataIndex, ref __customerDataIndex, value); } }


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
                    __ucPhotoVM = new UcPhotoViewModel("", FileCategory.CUSTOMER.ToString(), "mCustomer", null, FileType.ID.ToString(), false);
                    __ucPhotoVM.borderThickness = 0;
                    __ucPhotoVM.ucPhotoHeight = "100";
                    __ucPhotoVM.ucPhotoWidth = "100";
                }
                return __ucPhotoVM;
            }
        }

        private bool _IsShowCustomerRemark;
        public bool IsShowCustomerRemark {
            get { return _IsShowCustomerRemark; }
            set { Set(() => IsShowCustomerRemark, ref _IsShowCustomerRemark, value); }
        }

        private int _CustomerRemarkCnt;
        public int CustomerRemarkCnt {
            get {
                if (CustomerRemarkList == null)
                    return 0;
                else
                    return CustomerRemarkList.Length;
            }
            set { Set(() => CustomerRemarkCnt, ref _CustomerRemarkCnt, value); }
        }

        private GetCustomerRemarkResult[] _CustomerRemarkList;
        public GetCustomerRemarkResult[] CustomerRemarkList {
            get { return _CustomerRemarkList; }
            set {
                Set(() => CustomerRemarkList, ref _CustomerRemarkList, value);

                //Case when Reset 
                if (CustomerData == null) {
                    _CustomerRemarkList = null;
                }
                RaisePropertyChanged("AgentRemarkCnt");
            }
        }
        #endregion

        #region public functions
        public UcCustomerViewModel() {
            IsShowCustomerRemark = true;
        }
        private string __ParentFunctionCd;
        public UcCustomerViewModel(string pParentFunctionCd) {
            __ParentFunctionCd = pParentFunctionCd;
            //默认每次输入agent都检查Ramark
            _IsShowCustomerRemark = true;
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "UCCUSTOMER";
        }



        public void Reset() {
            wAgentCodeIn = "";
            wCustomerRID = 0;
        }
        #endregion public functions

        #region private functions
        private void TextChanged(string pText) {
            pText = pText ?? "";
            if (CustomerDataFullLst != null) {
                CustomerDataLst = new List<GetCustomer_UserControlResult>(CustomerDataFullLst.Where(q => q.wCustName_Display.ToLower().Contains(pText.ToLower())).ToList());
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
                            wCustCName = CustomerData.wCustCName;
                            ShowCustomerRemark();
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
            GetCustomerUCRt _rt = new GetCustomerUCRt() {
                pAgentCodeIn = __wAgentCodeIn,
                pGroup = __wGroup,
                pRollTranNo = __wRollTranNo
            };
            GetCustomerUCRp _rtn = await __repository.GetCustomerUCAsync(_rt);
            if (_rtn.wCustomerLst != null) {
                CustomerDataFullLst = _rtn.wCustomerLst.ToList();

                if (__wCustomerRID != null) {
                    if (CustomerDataFullLst.Where(q => q.RowID == __wCustomerRID).Any()) {
                        __isLockPopup = true;
                        wCustCName = CustomerDataFullLst.Where(q => q.RowID == __wCustomerRID).FirstOrDefault().wCustCName;
                        __isLockPopup = false;
                    }
                }
            } else {
                CustomerDataFullLst = null;
            }
        }

        private void SearchImage() {
            if (CustomerData != null) {
                if (CustomerData.wHasPhoto == "Y" && (IsFocusText || IsFocusBtn || IsFocusLst)) {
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

        private async void ShowCustomerRemark() {
            long? _CustomerRefId = CustomerData.RowID;

            var rt = new GetCustomerRemarkRt() {
                pCustomerRID = _CustomerRefId
            };
            var rp = await __repository.GetCustomerRemarkAsync(rt);
            if (rp != null && SysInfo.IsOK(rp.msg) && rp.wLst != null) {
                CustomerRemarkList = rp.wLst;

                if (IsShowCustomerRemark && !string.IsNullOrEmpty(CustomerRemarkList.Select(x => x.wRemark).FirstOrDefault() ?? ""))
                    CreatePopup(typeof(PopupCustomerRemarkView), string.Empty, new ModelBase() { bData = rp.wLst });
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