using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;
using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Share.ViewModel;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.Service;
using RollsMary.Base.View.Popup;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace CRM.Booking.ViewModel {

    public class CashTransferDtlViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucOutAgentVM != null) {
                __ucOutAgentVM.PropertyChanged -= __ucOutAgentVM_PropertyChanged;
                __ucOutAgentVM.Cleanup();
            }
            if (__ucInAgentVM != null) {
                __ucInAgentVM.Cleanup();
            }
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }
            if (UcDateVM != null) {
                UcDateVM.Cleanup();
            }
            if (UcCompanyVM != null) {
                UcCompanyVM.Cleanup();
            }
            if (UcCustomerVM != null) {
                UcCustomerVM.Cleanup();
            }
            if (UcAmountVM != null) {
                UcAmountVM.PropertyChanged -= __UcAmountVM_PropertyChanged;
                UcAmountVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CashTransferDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private GetCashTransferResult __oldCashTransferResultData;
        private IBookingRepository __repository;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __CustomerRID = "";
        private string __LoginCurrCd = "";
        private bool AmountLock = false;
        private bool IsStoreCard = false; //Check if Store Card then unlock Checking --如果公司內部卡, 需要顯示相同場館ONLY
        private bool IsStoreNegative = false;
        private bool _isFirstLoad;
        private TransferModel __tcm;
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        private bool __isActive;
        public bool IsActive {
            get { return __isActive; }
            set { Set(() => IsActive, ref __isActive, value); }
        }

        private bool __isAllChosenRefNoSelected;
        public bool IsAllChosenRefNoSelected {
            get { return __isAllChosenRefNoSelected; }
            set {
                Set(() => IsAllChosenRefNoSelected, ref __isAllChosenRefNoSelected, value);
                SelectedBookingRefNoLstData.Foreach(obj => obj.wIsSelected = value ? 'Y' : 'N');
            }
        }

        private bool __isAllSelected;
        public bool IsAllSelected {
            get { return __isAllSelected; }
            set {
                Set(() => IsAllSelected, ref __isAllSelected, value);
                BookingRefNoLstData.Foreach(obj => obj.wIsSelected = value ? 'Y' : 'N');
            }
        }

        private bool __isCashTransferEnabled;
        public bool IsCashTransferEnabled {
            get { return __isCashTransferEnabled; }
            set { Set(() => IsCashTransferEnabled, ref __isCashTransferEnabled, value); }
        }

        private bool __isShowAutoTransferMsg;
        public bool IsShowAutoTransferMsg {
            get { return __isShowAutoTransferMsg; }
            set { Set(() => IsShowAutoTransferMsg, ref __isShowAutoTransferMsg, value); }
        }

        private bool __isShowCashTransfer;
        public bool IsShowCashTransfer {
            get { return __isShowCashTransfer; }
            set {
                Set(() => IsShowCashTransfer, ref __isShowCashTransfer, value);
                IsIVRProcessEnable = !value;

                RaisePropertyChanged("IsShowCashTransferRefund");
            }
        }

        public bool IsShowCashTransferRefund {
            get {
                if (CashTransferResultData is null) {
                    return false;
                } else {
                    return IsShowCashTransfer && CashTransferResultData.wCashTransferStatus == "C";
                }

            }
        }

        private bool __IsWithStore = true;
        public bool IsWithStore {
            get { return __IsWithStore; }
            set {
                Set(() => IsWithStore, ref __IsWithStore, value);
                RaisePropertyChanged("IsAutoAdjust");
                RaisePropertyChanged("wTotalWithDraw");
            }
        }
        private bool __IsAutoAdjust = true;
        public bool IsAutoAdjust {
            get {
                return __IsAutoAdjust;
            }
            set {
                Set(() => IsAutoAdjust, ref __IsAutoAdjust, value);
                if (value) {
                    wHasRight = false;
                    foreach (var item in AgentChipsByCage_Data)
                        item.wWithdrawAmt = 0;
                } else {
                    wHasRight = true;
                }
                RaisePropertyChanged("IsAutoAdjust");
                RaisePropertyChanged("wTotalWithDraw");
                RaisePropertyChanged("wHasRight");
            }
        }
        private bool __NotIncludeSysRemark = true;
        public bool NotIncludeSysRemark { get { return __NotIncludeSysRemark; } set { Set(() => NotIncludeSysRemark, ref __NotIncludeSysRemark, value); } }

        private bool __isBusy1;
        public bool IsBusy1 { get { return __isBusy1; } set { Set(() => IsBusy1, ref __isBusy1, value); } }
        private bool __wHasRight = false;
        public bool wHasRight { get { return __wHasRight; } set { Set(() => wHasRight, ref __wHasRight, value); } }

        private bool __isEnable;
        public bool IsEnable {
            get { return __isEnable; }
            set { Set(() => IsEnable, ref __isEnable, value); }
        }
        private bool __isShowByPassAgent;
        public bool IsShowByPassAgent {
            get { return __isShowByPassAgent; }
            set { Set(() => IsShowByPassAgent, ref __isShowByPassAgent, value); }
        }
        private bool __isByPass;
        public bool IsByPass {
            get { return __isByPass; }
            set {
                Set(() => IsByPass, ref __isByPass, value);
                CashTransferResultData.wIsByPass = value ? 'Y' : 'N';
                IsShowIVRProcess = !value;


                if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                    IsShowCashTransfer = value;

                    if (UcAmountVM_To != null) {
                        if (UcAmountVM_To.wAmount_Win > 0)
                            UcAmountVM_To.wAmount_Win = 0;

                        if (!string.IsNullOrEmpty(__LoginCurrCd) && UcAmountVM_To.CurrCodeResult?.FirstOrDefault(obj => obj.wCurrCode == __LoginCurrCd) != null) {
                            UcAmountVM_To.wCurrCode = __LoginCurrCd;
                        } else {
                            UcAmountVM_To.wCurrCode = "HKD";
                        }

                    }
                    if (UcCustomerVM != null) {
                        UcCustomerVM.wCustCName = string.Empty;
                        UcCustomerVM.wCustomerRID = 0;
                    }
                    if (UcAmountVM != null) {
                        if (UcAmountVM.wAmount_Win > 0)
                            UcAmountVM.wAmount_Win = 0;
                        if (UcAmountVM.wAmount > 0)
                            UcAmountVM.wAmount = 0;

                        if (!string.IsNullOrEmpty(__LoginCurrCd) && UcAmountVM.CurrCodeResult?.FirstOrDefault(obj => obj.wCurrCode == __LoginCurrCd) != null) {
                            UcAmountVM.wCurrCode = __LoginCurrCd;
                        } else {
                            UcAmountVM.wCurrCode = "HKD";
                        }
                    }
                    if (CashTransferResultData != null && !string.IsNullOrEmpty(CashTransferResultData.wRemark)) {
                        CashTransferResultData.wRemark = CashTransferResultData.wRefNo;
                    }
                    wExchangeFxRate = 1;
                }

            }
        }
        private bool __isShowIVRProcess;
        public bool IsShowIVRProcess {
            get { return __isShowIVRProcess; }
            set { Set(() => IsShowIVRProcess, ref __isShowIVRProcess, value); }
        }
        private bool __isIVRProcess;
        public bool IsIVRProcess {
            get { return __isIVRProcess; }
            set {
                Set(() => IsIVRProcess, ref __isIVRProcess, value);
                CashTransferResultData.wIsIVRProcess = value ? 'Y' : 'N';
                IsShowByPassAgent = !value;
            }
        }
        private bool __isIVRProcessEnable;
        public bool IsIVRProcessEnable {
            get { return __isIVRProcessEnable; }
            set { Set(() => IsIVRProcessEnable, ref __isIVRProcessEnable, value); }
        }

        private DataList<GetBookingByCashTransferResult> __bookingRefNoLstData;
        public DataList<GetBookingByCashTransferResult> BookingRefNoLstData {
            get { return __bookingRefNoLstData; }
            set { Set(() => BookingRefNoLstData, ref __bookingRefNoLstData, value); }
        }

        private DataList<GetBookingByCashTransferResult> __selectedBookingRefNoLstData;
        public DataList<GetBookingByCashTransferResult> SelectedBookingRefNoLstData {
            get { return __selectedBookingRefNoLstData; }
            set { Set(() => SelectedBookingRefNoLstData, ref __selectedBookingRefNoLstData, value); }
        }

        private DataList<GetCashTransferDtlLstResult> __cashTransferDtlData;
        public DataList<GetCashTransferDtlLstResult> CashTransferDtlData {
            get { return __cashTransferDtlData; }
            set { Set(() => CashTransferDtlData, ref __cashTransferDtlData, value); }
        }

        private DataList<GetCashTransferRefund_RefNoResult> __GetCashTransferRefund_RefNoData;
        public DataList<GetCashTransferRefund_RefNoResult> GetCashTransferRefund_RefNoData {
            get { return __GetCashTransferRefund_RefNoData; }
            set { Set(() => GetCashTransferRefund_RefNoData, ref __GetCashTransferRefund_RefNoData, value); }
        }

        private GetCashTransferResult __cashTransferResultData;
        public GetCashTransferResult CashTransferResultData {
            get { return __cashTransferResultData; }
            set { Set(() => CashTransferResultData, ref __cashTransferResultData, value); }
        }

        private ICommand __addBookingRefNoCommand;
        public ICommand AddBookingRefNoCommand {
            get {
                if (__addBookingRefNoCommand == null) {
                    __addBookingRefNoCommand = new RelayCommand<object>((param) => AddBookingRefNo());
                }
                return __addBookingRefNoCommand;
            }
        }

        private ICommand __processIVRCommand;
        public ICommand ProcessIVRCommand {
            get {
                if (__processIVRCommand == null) {
                    __processIVRCommand = new RelayCommand<object>((param) => ProcessIVR(param));
                }
                return __processIVRCommand;
            }
        }

        private ICommand __removeSelectedBookingRefNoCommand;
        public ICommand RemoveSelectedBookingRefNoCommand {
            get {
                if (__removeSelectedBookingRefNoCommand == null) {
                    __removeSelectedBookingRefNoCommand = new RelayCommand<object>((param) => RemoveSelectedBookingRefNo());
                }
                return __removeSelectedBookingRefNoCommand;
            }
        }

        private ICommand __resetBookingRefNoCommand;
        public ICommand ResetBookingRefNoCommand {
            get {
                if (__resetBookingRefNoCommand == null) {
                    __resetBookingRefNoCommand = new RelayCommand<object>((param) => ResetBookingRefNo());
                }
                return __resetBookingRefNoCommand;
            }
        }

        private ICommand __resetSelectedBookingRefNoCommand;
        public ICommand ResetSelectedBookingRefNoCommand {
            get {
                if (__resetSelectedBookingRefNoCommand == null) {
                    __resetSelectedBookingRefNoCommand = new RelayCommand<object>((param) => ResetSelectedBookingRefNo());
                }
                return __resetSelectedBookingRefNoCommand;
            }
        }


        private ICommand __addRefundCommand;
        public ICommand AddRefundCommand {
            get {
                if (__addRefundCommand == null) {
                    __addRefundCommand = new RelayCommand<object>((param) => OnAddRefundCOmmand());
                }
                return __addRefundCommand;
            }
        }

        private ICommand __saveRefundCommand;
        public ICommand SaveRefundCommand {
            get {
                if (__saveRefundCommand == null) {
                    __saveRefundCommand = new RelayCommand<object>((param) => OnSaveRefundCOmmand(param));
                }
                return __saveRefundCommand;
            }
        }


        private long? __authBy;
        public long? AuthBy {
            get { return __authBy; }
            set { Set(() => AuthBy, ref __authBy, value); }
        }

        private Option __selectedServiceCounter;
        public Option SelectedServiceCounter {
            get {
                return __selectedServiceCounter;
            }
            set {
                Set(() => SelectedServiceCounter, ref __selectedServiceCounter, value);
            }
        }

        private UcAgentViewModel __ucInAgentVM;
        public UcAgentViewModel UcInAgentVM {
            get {
                if (__ucInAgentVM == null) {
                    __ucInAgentVM = new UcAgentViewModel(FunctionCd) { IncludeTerminate = "I" };
                    __ucInAgentVM.wAgentCodeText = Lang.txtInAgentCodeIn;
                    __ucInAgentVM.wAgentCodeMinWidth = 160;
                    __ucInAgentVM.IsShowAgentRemark = false;
                    __ucInAgentVM.wIsEnabled = false;
                }

                return __ucInAgentVM;
            }
        }

        private UcAgentViewModel __ucOutAgentVM;
        public UcAgentViewModel UcOutAgentVM {
            get {
                if (__ucOutAgentVM == null) {
                    __ucOutAgentVM = new UcAgentViewModel(FunctionCd) { IncludeTerminate = "I" };
                    __ucOutAgentVM.wAgentCodeText = Lang.txtOutAgentCodeIn;
                    __ucOutAgentVM.wAgentCodeMinWidth = 160;
                    __ucOutAgentVM.IsShowAgentRemark = false;
                    __ucOutAgentVM.wIsEnabled = true;
                    __ucOutAgentVM.PropertyChanged += __ucOutAgentVM_PropertyChanged;
                }

                return __ucOutAgentVM;
            }
        }

        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get {
                //Load when using control
                if (__ucUpdatedbyVM == null) {
                    __ucUpdatedbyVM = new UcUpdatedbyViewModel();
                }
                return __ucUpdatedbyVM;
            }
        }

        private UcDateViewModel __UcDateVM;
        public UcDateViewModel UcDateVM {
            get {
                if (__UcDateVM == null) {
                    __UcDateVM = new UcDateViewModel() { IsShowDate = true };
                    __UcDateVM.wDate = System.DateTime.UtcNow.AddHours(8);
                    __UcDateVM.IsShowDateText = false;
                }
                return __UcDateVM;
            }
        }

        private UcCompanyViewModel __UcCompanyVM;
        public UcCompanyViewModel UcCompanyVM {
            get {
                if (__UcCompanyVM == null) {
                    __UcCompanyVM = new UcCompanyViewModel() { IsShowAllCompany = false, IsShowLocation = false, IsShowCurrCode = false, VisCompText = Visibility.Collapsed };
                }
                return __UcCompanyVM;
            }
        }

        private UcCustomerViewModel __ucCustomerVM;
        public UcCustomerViewModel UcCustomerVM {
            get {
                if (__ucCustomerVM == null) {
                    __ucCustomerVM = new UcCustomerViewModel() { ShowUpload = false, IsPopImage = false, IsDisplayImageRight = false };
                    __ucCustomerVM.PropertyChanged += __ucCustomerVM_PropertyChanged;
                }
                return __ucCustomerVM;
            }
        }
        private void __ucCustomerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wRefRID":
                    UcPhotoVM.wRefRID = UcCustomerVM.wRefRID;
                    break;
            }
        }
        private UcPhotoViewModel _ucPhotoVM;
        public UcPhotoViewModel UcPhotoVM {
            get {
                if (_ucPhotoVM == null) {
                    _ucPhotoVM = new UcPhotoViewModel("", FileCategory.CUSTOMER.ToString(), "mCustomer", 0, FileType.ID.ToString(), false);
                    _ucPhotoVM.borderThickness = 0;
                    _ucPhotoVM.ucPhotoHeight = "120";
                    _ucPhotoVM.ucPhotoWidth = "120";
                    _ucPhotoVM.IsShowDefaultPhoto = true;
                    _ucPhotoVM.wRefRID = null;
                }

                return _ucPhotoVM;
            }
        }
        private UcAmountViewModel __UcAmountVM;
        public UcAmountViewModel UcAmountVM {
            get {
                if (__UcAmountVM == null) {
                    __UcAmountVM = new UcAmountViewModel() { IsShowWin = true, IsShowStore = false, IsShowDollar = true, IsShowAllCurrAva = true };
                    __UcAmountVM.wTxtAmount_Win = Lang.txtTransferOut + Lang.global_txtAmount;
                    __UcAmountVM.PropertyChanged += __UcAmountVM_PropertyChanged;
                }
                return __UcAmountVM;
            }
        }
        private void __UcAmountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wCurrCode":
                    if (!string.IsNullOrEmpty(UcOutAgentVM.wAgentCodeIn)) {

                        Load_Data();

                        RaisePropertyChanged("txtAvailableAmt10K");
                        RaisePropertyChanged("txtExchange");
                        Reset_ExchangeRate();

                        if (!AmountLock && wExchangeFxRate != 0) {
                            AmountLock = true;
                            UcAmountVM.wAmount_Win = UcAmountVM_To.wAmount_Win / wExchangeFxRate ?? 1;
                            AmountLock = false;
                        }

                        Gen_Remark();
                    }
                    break;
                case "IsShowWin":
                    UcAmountVM.wAmount_Win = 0;
                    break;
                case "IsShowStore":
                    UcAmountVM.wAmount = 0;
                    break;
                case "wAmount_Win":
                    if (!AmountLock) {
                        AmountLock = true;
                        UcAmountVM_To.wAmount_Win = UcAmountVM.wAmount_Win * wExchangeFxRate ?? 1;
                        UcAmountVM_To.wAmount_Win = Math.Round(UcAmountVM_To.wAmount_Win, 0);
                        AmountLock = false;
                    }
                    Gen_Remark();
                    break;
                case "wAmount":
                    Gen_Remark();
                    break;

            }
        }

        private UcAmountViewModel __UcAmountVM_To;
        public UcAmountViewModel UcAmountVM_To {
            get {
                if (__UcAmountVM_To == null) {
                    __UcAmountVM_To = new UcAmountViewModel() { VisCompNo = false, IsShowStore = false, IsShowWin = true, IsShowDollar = true, VisLocationGrp = false };
                    __UcAmountVM_To.wTxtAmount_Win = Lang.txtTransferIn + Lang.global_txtAmount;
                    __UcAmountVM_To.wLocationGrp = LoginInfo.wCompLocationGrp;
                    __UcAmountVM_To.wCageCodeIn = LoginInfo.wCageCodeIn;
                    __UcAmountVM_To.PropertyChanged += __UcAmountVM_To_PropertyChanged;
                }
                return __UcAmountVM_To;
            }
        }
        private void __UcAmountVM_To_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wCurrCode":
                case "wLocationGrp":
                //case "wCompNo":
                case "wCageCodeIn":

                    if (!string.IsNullOrEmpty(UcOutAgentVM.wAgentCodeIn)) {
                        Load_Data();

                        RaisePropertyChanged("txtExchange");
                        Reset_ExchangeRate();

                        //Reset 
                        if (e.PropertyName != "wCageCodeIn") {
                            UcAmountVM_To.wAmount_Win = 0;
                        }

                        Cal_TotalTransfer();

                        Gen_Remark();

                        if (e.PropertyName == "wCurrCode") {
                            Reset_UcAmountVm_SepcialCurr();
                        }
                    }
                    break;
                case "wAmount_Win":
                    if (!AmountLock && UcAmountVM_To.wAmount_Win > 0 && wExchangeFxRate != 0) {
                        AmountLock = true;
                        UcAmountVM.wAmount_Win = UcAmountVM_To.wAmount_Win / wExchangeFxRate ?? 1;
                        AmountLock = false;
                    } else if (!AmountLock && UcAmountVM_To.wAmount_Win == 0) {
                        AmountLock = true;
                        UcAmountVM.wAmount_Win = 0;
                        AmountLock = false;
                    }
                    Gen_Remark();
                    break;
                case "wAmount":
                    Gen_Remark();
                    break;
            }
        }
        public string txtExchangeRemark {
            get { return Lang.txtTransferRemark; }
        }
        public string txtExchange {
            get {
                return string.Concat(Lang.txtFr, " ", UcAmountVM.wCurrCodeCName, " ", Lang.wExchangeTo, " ", UcAmountVM_To.wCurrCodeCName, " ", Lang.wFromFxRate);
            }
        }
        public string txtAvailableAmt10K {
            get {
                return string.Concat(UcAmountVM.wCurrCodeCName, " ", Lang.wAvailableAmt10K);
            }
        }
        private string __ChipHideColumns = "";
        public string ChipHideColumns { get { return __ChipHideColumns; } set { Set(() => ChipHideColumns, ref __ChipHideColumns, value); } }

        private string __wRemark = "";
        public string wRemark { get { return __wRemark; } set { Set(() => wRemark, ref __wRemark, value); } }
        private string __wSysRemark = "";
        public string wSysRemark { get { return __wSysRemark; } set { Set(() => wSysRemark, ref __wSysRemark, value); } }
        private string __wSysRemark_Org = "";
        public string wSysRemark_Org { get { return __wSysRemark_Org; } set { Set(() => wSysRemark_Org, ref __wSysRemark_Org, value); } }

        private string __inAgentName;
        public string InAgentName {
            get { return __inAgentName; }
            set { Set(() => InAgentName, ref __inAgentName, value); }
        }

        private decimal? __wExchangeFxRate = 1;
        public decimal? wExchangeFxRate {
            get { return __wExchangeFxRate; }
            set { Set(() => wExchangeFxRate, ref __wExchangeFxRate, value); }
        }

        public decimal wTotalWithDraw {
            get {
                if (AgentChipsByCage_Full_Data == null) {
                    return 0;
                } else {
                    if (!IsAutoAdjust && !IsWithStore) {
                        return AgentChipsByCage_Full_Data.Where(q => q.wWithdrawAmt_Win > 0).Sum(q => q.wWithdrawAmt_Win);
                    } else {
                        return AgentChipsByCage_Full_Data.Where(q => q.wWithdrawAmt > 0).Sum(q => q.wWithdrawAmt) ?? 0;
                    }

                }
            }
        }
        public decimal wAvailableAmt {
            get {
                if (AgentChipsByCage_Full_Data == null) {
                    return 0;
                } else {
                    return wTotalStore - wHoldAmt + wStoreNegativeAmt;
                }
            }
        }
        public decimal wTotalStore {
            get {
                if (AgentChipsByCage_Full_Data == null) {
                    return 0;
                } else {
                    return AgentChipsByCage_Full_Data.Sum(q => q.wBAmount);
                }
            }
        }
        private decimal _wHoldAmt;
        public decimal wHoldAmt {
            get {
                return _wHoldAmt;
            }
            set {
                Set(() => wHoldAmt, ref _wHoldAmt, value);
                RaisePropertyChanged("wAvailableAmt");
            }
        }
        public decimal wStoreNegativeAmt {
            get {
                if (UcOutAgentVM.AgentData == null) {
                    return 0;
                } else {
                    decimal _TempFxRate = 1;
                    if (SysInfo.CurrencyList.Where(q => q.wCurrCode == UcAmountVM.wCurrCode).Any()) {
                        _TempFxRate = SysInfo.CurrencyList.Where(q => q.wCurrCode == UcAmountVM.wCurrCode).FirstOrDefault().wFxRate ?? 1;
                    }
                    return (UcOutAgentVM.AgentData.wStoreNegativeAmt * -1) * _TempFxRate;
                }
            }
        }
        private decimal _wLocalHoldAmt;
        public decimal wLocalHoldAmt {
            get {
                return _wLocalHoldAmt;
            }
            set {
                Set(() => wLocalHoldAmt, ref _wLocalHoldAmt, value);
            }
        }
        private decimal _wOtherHoldAmt;
        public decimal wOtherHoldAmt {
            get {
                return _wOtherHoldAmt;
            }
            set {
                Set(() => wOtherHoldAmt, ref _wOtherHoldAmt, value);
            }
        }
        private ObservableCollection<GetAgentChipsByCage_CRMResult> __AgentChipsByCage_Full_Data;
        public ObservableCollection<GetAgentChipsByCage_CRMResult> AgentChipsByCage_Full_Data {
            get { return __AgentChipsByCage_Full_Data; }
            set {
                Set(() => AgentChipsByCage_Full_Data, ref __AgentChipsByCage_Full_Data, value);
                RaisePropertyChanged("wTotalWithDraw");
            }
        }
        private ObservableCollection<GetAgentChipsByCage_CRMResult> __AgentChipsByCage_Data;
        public ObservableCollection<GetAgentChipsByCage_CRMResult> AgentChipsByCage_Data {
            get { return __AgentChipsByCage_Data; }
            set {
                Set(() => AgentChipsByCage_Data, ref __AgentChipsByCage_Data, value);

                RaisePropertyChanged("wStoreNegativeAmt");
                RaisePropertyChanged("wTotalStore");
                RaisePropertyChanged("wTotalAmount_Store");
                RaisePropertyChanged("wTotalAmount_Win");
                RaisePropertyChanged("wAvailableAmt");
            }
        }
        private GetAgentChipsByCage_CRMResult __AgentChipsByCage_Data_Item;
        public GetAgentChipsByCage_CRMResult AgentChipsByCage_Data_Item {
            get { return __AgentChipsByCage_Data_Item; }
            set { Set(() => AgentChipsByCage_Data_Item, ref __AgentChipsByCage_Data_Item, value); }
        }

        private ObservableCollection<Option> __inAgentLst;
        public ObservableCollection<Option> InAgentLst {
            get { return this.__inAgentLst; }
            set { Set(() => InAgentLst, ref __inAgentLst, value); }
        }
        #endregion PROPERTY

        #region CONSTRUCTOR
        public CashTransferDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        public override bool Before_CloseCommand() {
            CashTransferResultData.wOutAgentCodeIn = UcOutAgentVM.wAgentCodeIn;

            if (!IsDirty) {
                IsDirty = CompareCashTransfer();
            }

            return base.Before_CloseCommand();
        }

        public override bool Before_SaveCommand() {

            if (SelectedServiceCounter == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeCASHTRANSFERDTL_Core, " " + Lang.txtInCounterRidByName)));
                return false;
            } else if (string.IsNullOrEmpty(UcOutAgentVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeCASHTRANSFERDTL_Core, " " + Lang.txtOutAgentCodeIn)));
                return false;
            } else if (string.IsNullOrEmpty(InAgentName) || string.IsNullOrEmpty(UcInAgentVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeCASHTRANSFERDTL_Core, " " + Lang.txtInAgentCodeIn)));
                return false;
            } else if (CashTransferResultData.wIsAuthorized == 'N') {
                ShowMessage(DialogType.Caution, Lang.msgIVRError);
                return false;
            }

            if (IsByPass == false && IsIVRProcess == false) {
                //提示選擇一種認證方式
                ShowMessage(DialogType.Caution, Lang.global_msgInfoPlsChoose + Lang.txtCheckUserActionMode);
                return false;
            } else if (IsIVRProcess && IsShowCashTransfer == false) {
                ShowMessage(DialogType.Caution, Lang.msgIVRError);
                return false;
            } else if (string.IsNullOrEmpty(UcAmountVM.wCurrCode)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeCASHTRANSFERDTL_Core, " " + Lang.txtTransferOut + Lang.wCurrCode)));
                return false;
            } else if (UcAmountVM.wAmount_Win <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeCASHTRANSFERDTL_Core, " " + Lang.txtTransferOut + Lang.global_txtAmount)));
                return false;
            }

            //Check 存卡提款額
            if ((ParamIn.bActionType.Equals(ActionType.INSERT)) && wTotalWithDraw > 0 && wTotalWithDraw != Math.Round(UcAmountVM.wAmount) + Math.Round(UcAmountVM.wAmount_Win)) {
                ShowMessage(DialogType.Caution, string.Concat(Lang.global_msgInputAmountError, "-", Lang.ChipTranTypeB));
                return false;
            }
            if (string.IsNullOrEmpty(UcCustomerVM.wCustCName)) {
                UcCustomerVM.wCustCName = UcOutAgentVM.wAgentCName;
            }
            return base.Before_SaveCommand();
        }

        public override bool Before_DelCommand() {
            if (MessageBox.Show(Lang.Msg_txtAskDeleteCashTransferDtl, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.Cancel)) {
                return false;
            } else {
                return true;
            }
        }

        public override void Preload() {
            __oldCashTransferResultData = new GetCashTransferResult();
            BookingRefNoLstData = new DataList<GetBookingByCashTransferResult>();
            CashTransferDtlData = new DataList<GetCashTransferDtlLstResult>();
            CashTransferResultData = new GetCashTransferResult();
            IsActive = true;
            IsCashTransferEnabled = true;
            IsShowCashTransfer = false;
            IsShowAutoTransferMsg = false;
            IsShowByPassAgent = true;
            IsShowIVRProcess = true;
            SelectedBookingRefNoLstData = new DataList<GetBookingByCashTransferResult>();
            Set_CommandEnable(CommandLst.DelCommand, false);
            //LoadInAgentLst();

            if (ParamIn != null)
                PageActionType = ParamIn.bActionType;

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                long _rowID = ParamIn.bRowID;
                LoadCashTransfer(_rowID);
                LoadCashTransferDtl(_rowID);
                IsShowCashTransfer = true;
                IsEnable = false;
            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                _isFirstLoad = true;
                IsEnable = true;
                TransferGuid = GenGuid("CTC");
                __LoginCurrCd = SysInfo.mServiceCounter.Where(obj => obj.RowID == LoginInfo.wServiceCounterRid).Select(obj => obj.wCurrCode).FirstOrDefault();
                CashTransferResultData.wCrtDt = DateTime.Now;
                CashTransferResultData.wRefNo = __repository.GetCashTransferRefNo();
                CashTransferResultData.wRemark = string.IsNullOrEmpty(CashTransferResultData.wRefNo) ? CashTransferResultData.wRemark : string.Concat(CashTransferResultData.wRefNo, "\r\n", CashTransferResultData.wRemark);
                if (ParamIn.bData != null && ParamIn.bData is GetBookingByCashTransferResult) {
                    GetBookingByCashTransferResult _r = ParamIn.bData as GetBookingByCashTransferResult;
                    UcOutAgentVM.wAgentCodeIn = CashTransferResultData.wOutAgentCodeIn = _r.wDebitAgentCodeIn;
                    CashTransferResultData.wInCounterRid = _r.wDebitCounterRid;
                    LoadServiceCounter(CashTransferResultData.wInCounterRid);
                } else {
                    LoadServiceCounter(LoginInfo.wServiceCounterRid);
                    CashTransferResultData.wInCounterRid = LoginInfo.wServiceCounterRid;
                }

                CashTransferResultData.wInAgentCodeIn = UcInAgentVM.wAgentCodeIn = SysInfo.mServiceCounter.Where(obj => obj.RowID == CashTransferResultData.wInCounterRid).Select(obj => obj.wStoreAgentCodeIn).FirstOrDefault();
                CashTransferResultData.wStatus = 'A';
                CashTransferResultData.wInCurrCd = SysInfo.mServiceCounter.Where(obj => obj.RowID == CashTransferResultData.wInCounterRid).Select(obj => obj.wCurrCode).FirstOrDefault();
                CashTransferResultData.wCashTransferStatus = "P";
            }

            __oldCashTransferResultData = CashTransferResultData;

            base.Preload();
        }

        public override void Run_SaveCommand() {
            SetCashTransferResultData();
            if (!ConfirmTransfer()) {
                return;
            }

            SaveResult();
            base.Run_SaveCommand();
        }
        public override void Run_DelCommand() {
            OnDeleteDataAsync();
            base.Run_DelCommand();
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CASHTRANSFERDTL;
            ModuleTitle = "CASHTRANSFERDTL";
            TitleName = Lang.typeCASHTRANSFERDTL_Core;
            base.Set_ViewModel();
        }
        #endregion OVERRIDE FUNCTIONS

        #region EVENTS
        private void __ucOutAgentVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                if (e.PropertyName == "wAgentCode" || e.PropertyName == "wAgentCodeIn") {
                    if (!string.IsNullOrEmpty(UcOutAgentVM?.wAgentCodeIn) && !string.IsNullOrEmpty(UcOutAgentVM?.wAgentCode)) {

                        if (InAgentLst == null || (InAgentLst?.Count(obj => obj.Key == UcOutAgentVM.wAgentCodeIn) <= 0)) {
                            InAgentLst?.Clear();
                            LoadInAgentLst();
                            InAgentLst.Add(new Option { Title = UcOutAgentVM.wAgentCode, Key = UcOutAgentVM.wAgentCodeIn });
                        }
                    }
                }

                if (e.PropertyName != "wAgentCodeIn") {
                    return;
                } else {
                    if (!string.IsNullOrEmpty(UcOutAgentVM.wAgentCodeIn)) {
                        Load_Data();
                        UcCustomerVM.wAgentCodeIn = UcOutAgentVM.wAgentCodeIn;
                    } else {
                        if (AgentChipsByCage_Full_Data != null) {
                            AgentChipsByCage_Full_Data.CollectionChanged -= AgentChipsByCage_Full_Data_CollectionChanged;
                        }

                        AgentChipsByCage_Full_Data = null;
                        AgentChipsByCage_Data = null;
                        UcCustomerVM.wAgentCodeIn = null;
                    }
                }

                if (e.PropertyName == "AgentData") {
                    if (UcOutAgentVM.AgentData != null) {
                        IsStoreCard = UcOutAgentVM.AgentData.wType == "STOREC";
                        IsStoreNegative = UcOutAgentVM.AgentData.wStoreNegative == 'Y' && UcOutAgentVM.AgentData.wStoreNegativeAmt < 0;
                    }
                }

                CashTransferResultData.wOutAgentCodeIn = UcOutAgentVM.wAgentCodeIn;
                if (!string.IsNullOrEmpty(UcOutAgentVM.wAgentCodeIn) && UcOutAgentVM.AgentData != null) {
                    if (UcOutAgentVM.AgentData.wExpAutoTransfer == 'Y') {
                        CashTransferResultData.wIsAuthorized = 'Y';
                        IsShowAutoTransferMsg = true;
                        IsShowCashTransfer = true;
                    }
                }

                IsAllSelected = false;
                IsAllChosenRefNoSelected = false;
                LoadBookingByCashTransfer();

                if (IsByPass) {
                    IsByPass = false;
                } else if (IsIVRProcess) {
                    IsIVRProcess = false;
                    IsByPass = false;
                }
                if (_isFirstLoad && !string.IsNullOrEmpty(UcOutAgentVM?.wAgentCodeIn)) {
                    IsByPass = true;
                    _isFirstLoad = false;
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }
        #endregion EVENTS

        #region ASYNC CALLS
        private async void LoadBookingByCashTransfer() {
            IsBusy = true;
            try {
                if (CashTransferResultData == null)
                    return;

                GetBookingByCashTransferRt _rt = new GetBookingByCashTransferRt() {
                    pCrtDt = CashTransferResultData.wCrtDt,
                    pDebitAgentCodeIn = CashTransferResultData.wOutAgentCodeIn,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bPageNum = 1,
                    bPageSize = Int32.MaxValue,
                    bIp = LoginInfo.wCurrentIp
                };
                var _u = await Task.Factory.StartNew(() => __repository.GetBookingByCashTransfer(_rt));

                if (_u.msg == "OK") {
                    if (_u.wLst?.Length > 0) {
                        BookingRefNoLstData = new DataList<GetBookingByCashTransferResult>(_u.wLst);
                        // Set SelectedBookingRefNoLstData
                        if (CashTransferDtlData != null && CashTransferDtlData.Count() > 0) {
                            var _lst = CashTransferDtlData.Where(obj => obj.wStatus == 'A').Select(obj => obj.wBookingRid).ToList();
                            BookingRefNoLstData.Where(obj => _lst.Contains(obj.RowID)).Foreach(obj => { SelectedBookingRefNoLstData.Add((GetBookingByCashTransferResult)RollsMary.Share.Utils.CloneObject(obj)); });
                            BookingRefNoLstData.Where(obj => _lst.Contains(obj.RowID)).Foreach(obj => obj.wIsSelected = 'Y');
                        }
                    } else {
                        if (CashTransferDtlData != null)
                            CashTransferDtlData.Clear();
                        if (BookingRefNoLstData != null)
                            BookingRefNoLstData.Clear();
                        if (SelectedBookingRefNoLstData != null)
                            SelectedBookingRefNoLstData.Clear();
                    }
                    if (ParamIn.bActionType.Equals(ActionType.INSERT) && ParamIn.bData != null && ParamIn.bData is GetBookingByCashTransferResult) {
                        long _bookingRefNo = (ParamIn.bData as GetBookingByCashTransferResult).RowID;
                        if (BookingRefNoLstData.Any(obj => obj.RowID == _bookingRefNo) && !CashTransferDtlData.Any(obj => obj.wBookingRid == _bookingRefNo)) {
                            IsDirty = true;
                            GetBookingByCashTransferResult _itemCopy = (GetBookingByCashTransferResult)RollsMary.Share.Utils.CloneObject(BookingRefNoLstData.Where(obj => obj.RowID == _bookingRefNo).FirstOrDefault());
                            CashTransferDtlData.Add(new GetCashTransferDtlLstResult() {
                                RowID = 0,
                                wCashTransferRid = CashTransferResultData.RowID,
                                wBookingRid = _itemCopy.RowID,
                                wStatus = 'A',
                                wCrtBy = base.UpdateUserRid ?? 0,
                                RecordState = "I"
                            });
                            BookingRefNoLstData.Where(obj => obj.RowID == _bookingRefNo).Foreach(obj => obj.wIsSelected = 'Y');
                            SelectedBookingRefNoLstData.Add(_itemCopy);
                        }
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadCashTransfer(long pRowID) {
            IsBusy = true;
            try {
                if (pRowID == 0) {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    return;
                }

                GetCashTransferRt _rt = new GetCashTransferRt() {
                    pRowID = pRowID,
                    bIp = LoginInfo.wCurrentIp
                };
                GetCashTransferRp _u = await Task.Factory.StartNew(() => __repository.GetCashTransfer(_rt));

                if (_u.msg == "OK" && _u.wLst?.Length > 0) {
                    CashTransferResultData = _u.wLst.FirstOrDefault();

                    LoadCashTransferRefund(CashTransferResultData.wRefNo);

                    SetUpdateDateVM();
                    LoadServiceCounter(CashTransferResultData.wInCounterRid);
                    UcInAgentVM.wAgentCodeIn = CashTransferResultData.wInAgentCodeIn;
                    UcOutAgentVM.wAgentCodeIn = CashTransferResultData.wOutAgentCodeIn;
                    wExchangeFxRate = CashTransferResultData.wExchangeFxRate;
                    UcAmountVM_To.wCurrCode = CashTransferResultData.wInCurrCd;
                    UcAmountVM_To.wFxRate = CashTransferResultData.wInCurrRate;
                    UcAmountVM_To.wAmount_Win = CashTransferResultData.wInAmount;
                    UcAmountVM.wCurrCode = CashTransferResultData.wOutCurrCd;
                    UcAmountVM.wFxRate = CashTransferResultData.wOutCurrRate;
                    UcAmountVM.wAmount_Win = CashTransferResultData.wOutAmount;
                    IsAutoAdjust = CashTransferResultData.wIsAutoAdjust == 'Y' ? true : false;
                    IsIVRProcess = CashTransferResultData.wIsIVRProcess == 'Y' ? true : false;
                    IsShowByPassAgent = !IsIVRProcess;
                    IsByPass = CashTransferResultData.wIsByPass == 'Y' ? true : false;
                    UcDateVM.wDate = CashTransferResultData.wTranDt;
                    UcCompanyVM.wCompNo = CashTransferResultData.wRollexCompNo;
                    UcCustomerVM.wCustCName = CashTransferResultData.wDepositor;

                    UcOutAgentVM.wIsEnabled = (CashTransferResultData.wCashTransferStatus != "DL" && CashTransferResultData.wCashTransferStatus != "C");
                    IsActive = (CashTransferResultData.wCashTransferStatus != "DL");
                    IsCashTransferEnabled = (CashTransferResultData.wCashTransferStatus != "DL" && CashTransferResultData.wCashTransferStatus != "C");
                    __oldCashTransferResultData = CashTransferResultData;
                    Set_CommandEnable(CommandLst.DelCommand, this.CanDelete && CashTransferResultData.wCashTransferStatus != "DL");

                    if (!IsAutoAdjust) {
                        GetCashTransferCageDtlRt _getcageRt = new GetCashTransferCageDtlRt() {
                            pCashTranRid = CashTransferResultData.RowID,
                            bIp = LoginInfo.wCurrentIp
                        };
                        GetCashTransferCageDtlRp _getcageRp = await Task.Factory.StartNew(() => __repository.GetCashTransferCageDtl(_getcageRt));
                        if (_getcageRp.msg == "OK" && _getcageRp.wLst.Count() > 0) {
                            foreach (var item in _getcageRp.wLst) {
                                if (AgentChipsByCage_Full_Data?.FirstOrDefault(c => c.wCageCodeIn == item.wCageCodeIn) != null)
                                    AgentChipsByCage_Full_Data.FirstOrDefault(c => c.wCageCodeIn == item.wCageCodeIn).wWithdrawAmt = item.wAmount;
                            }
                            AgentChipsByCage_Data = new ObservableCollection<GetAgentChipsByCage_CRMResult>(AgentChipsByCage_Full_Data.Where(q => q.wBAmount != 0 || q.wWithdrawAmt != 0).ToList());
                        }

                    }

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy = false;

                RaisePropertyChanged("IsShowCashTransferRefund");

            }
        }

        private async void LoadCashTransferDtl(long pRowID) {
            IsBusy = true;
            try {
                if (pRowID == 0)
                    return;

                GetCashTransferDtlLstRt _rt = new GetCashTransferDtlLstRt() {
                    pCashTransferRid = pRowID,
                    pBookingRid = 0,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bPageNum = 1,
                    bPageSize = Int32.MaxValue,
                    bIp = LoginInfo.wCurrentIp
                };
                GetCashTransferDtlLstRp _u = await Task.Factory.StartNew(() => __repository.GetCashTransferDtlLst(_rt));

                if (_u.msg == "OK") {
                    if (_u.wLst?.Length > 0) {
                        CashTransferDtlData = new DataList<GetCashTransferDtlLstResult>(_u.wLst);
                    } else {
                        if (CashTransferDtlData != null)
                            CashTransferDtlData.Clear();
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadCashTransferRefund(string pRefNo, List<GetCashTransferRefund_RefNoResult> pUIRecord = null) {
            if (pRefNo == string.Empty)
                return;

            GetCashTransferRefund_RefNoRt _rt = new GetCashTransferRefund_RefNoRt() {
                pRefNo = pRefNo,
                bIp = LoginInfo.wCurrentIp
            };
            GetCashTransferRefund_RefNoRp _u = await Task.Factory.StartNew(() => __repository.GetCashTransferRefund_RefNo(_rt));

            if (_u.msg == "OK") {
                if (_u.wLst?.Length > 0) {
                    GetCashTransferRefund_RefNoData = new DataList<GetCashTransferRefund_RefNoResult>(_u.wLst);

                    for (int i = 0; i < GetCashTransferRefund_RefNoData.Count(); i++) {
                        GetCashTransferRefund_RefNoData[i].UI_RunID = i;
                    }

                    if (pUIRecord != null) {
                        foreach (var item in pUIRecord) {
                            item.UI_RunID = GetCashTransferRefund_RefNoData.Max(c => c.UI_RunID) + 1;
                            GetCashTransferRefund_RefNoData.Add(item);
                        }
                    }

                } else {
                    if (GetCashTransferRefund_RefNoData != null) {
                        GetCashTransferRefund_RefNoData.Clear();
                    } else {
                        GetCashTransferRefund_RefNoData = new DataList<GetCashTransferRefund_RefNoResult>();
                    }
                }

            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            }
        }

        private async void SaveResult() {
            IsBusy = true;
            try {
                if (__tcm != null) {
                    ActionCashTransferRt _rt = new ActionCashTransferRt();
                    _rt.pCashTransferResult = GetUpdatedCashTransferResultData();
                    _rt.pCashTransferDtlLst = GetUpdatedCashTransferDtlResultData();
                    _rt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rt.bMainCageCodeIn = LoginInfo.wCageMainCodeIn;
                    _rt.bMainCounter = LoginInfo.wCounterMain;
                    _rt.pCompNo = LoginInfo.wCompNo;
                    _rt.bCageCodeIn = LoginInfo.wCageCodeIn;
                    _rt.pAuthBy = AuthBy;
                    _rt.pType = string.Empty;
                    _rt.pRemark = string.Empty;
                    _rt.bNonceToken = __nonceGuid;
                    _rt.pTransferModel = __tcm;
                    _rt.bIp = LoginInfo.wCurrentIp;
                    ActionCashTransferRp _rp = await Task.Factory.StartNew(() => __repository.ActionCashTransfer(_rt));

                    if (!_rp.msg.Equals("OK")) {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Cash Transfer Details", ParamIn.bActionType.ToString(), _rp.msg));
                    } else {
                        if (_rp.wCashTransferRid > 0) {
                            if (ParamIn.bActionType == ActionType.INSERT)
                                SendExchangeSMS(_rp.wTransferGUID, "CashTransferDtlViewModel");
                            PageActionType = ParamIn.bActionType = ActionType.UPDATE;

                            long _rowID = (long)_rp.wCashTransferRid;
                            //Reset
                            CashTransferResultData = new GetCashTransferResult();
                            BookingRefNoLstData.Clear();
                            CashTransferDtlData.Clear();
                            SelectedBookingRefNoLstData.Clear();

                            LoadCashTransfer(_rowID);
                            LoadCashTransferDtl(_rowID);
                            await Task.Delay(500);
                            LoadBookingByCashTransfer();

                            IsEnable = false;
                            ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                        }
                    }
                }

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Cash Transfer Details", ParamIn.bActionType.ToString(), _ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private async void OnDeleteDataAsync() {
            IsBusy = true;
            try {
                bool _rtnResult = false;
                GetCashTransferResult _result = CashTransferResultData;
                BaseRepository _repository = new BaseRepository();
                GetTransferAllTranRp _rp = await _repository.GetTransferAllTranAsync(new GetByGUIDRt() { pGuid = _result.wTransferGUID, bIp = LoginInfo.wCurrentIp });

                if (_rp.wLst?.Length > 0) {
                    _rp.wLst.ToList().ForEach(obj => obj.wRollBackRemark = _result?.wRefNo);
                    _rtnResult = CreatePopup(typeof(PopupTransferAllTranView), "Pop_TransferAllTran", new ModelBase() { bData = new DataList<GetTransferAllTranResult>(_rp.wLst), bGuid = _result.wTransferGUID, bType = "CRMTRANSFER", bFunctionCd = FunctionCd }, true);

                    if (_rtnResult) {
                        _result.wCashTransferStatus = "DL";
                        _result.wUpdBy = base.UpdateUserRid ?? 0;
                        _result.wUpdDt = DateTime.Now;
                        string _rollbackRemark = _rp.wLst.Select(obj => obj.wRollBackRemark).FirstOrDefault();

                        SetCashTransferRt _rt = new SetCashTransferRt();
                        _rt.pLst = new SetCashTransferResult[] { GetUpdatedCashTransferResultData() };
                        _rt.pLst.Foreach(obj => obj.RecordState = "D");
                        _rt.bMainCompNo = LoginInfo.wCompMainNo;
                        _rt.bMainCageCodeIn = LoginInfo.wCageMainCodeIn;
                        _rt.bMainCounter = LoginInfo.wCounterMain;
                        _rt.pCompNo = LoginInfo.wCompNo;
                        _rt.bCageCodeIn = LoginInfo.wCageCodeIn;
                        _rt.pAuthBy = UpdateAuthRid ?? 0;
                        _rt.pType = "CRMTRANSFER";
                        _rt.pRemark = _rollbackRemark;
                        _rt.bNonceToken = __nonceGuid;
                        _rt.bIp = LoginInfo.wCurrentIp;

                        SetCashTransferRp _u = await Task.Factory.StartNew(() => __repository.SetCashTransfer(_rt));

                        if (!_u.msg.Equals("OK")) {
                            ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Cash Transfer Delete", _rp.msg));
                        } else {
                            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete && CashTransferResultData.wCashTransferStatus != "DL");
                            ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                        }
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Cash Transfer Delete", _ex.Message));
            } finally {
                IsBusy = false;
            }
        }
        #endregion ASYNC CALLS

        #region PRIVATE FUNCTIONS
        private void AddBookingRefNo() {
            try {
                foreach (GetBookingByCashTransferResult _item in BookingRefNoLstData.Where(obj => obj.wIsSelected == 'Y')) {
                    GetBookingByCashTransferResult _itemCopy = new GetBookingByCashTransferResult();
                    _itemCopy = (GetBookingByCashTransferResult)RollsMary.Share.Utils.CloneObject(_item);
                    _itemCopy.wIsSelected = 'N';
                    GetCashTransferDtlLstResult _dtlRecord = CashTransferDtlData.Where(obj => obj.wBookingRid == _item.RowID).FirstOrDefault();

                    if (_dtlRecord == null) {
                        IsDirty = true;
                        CashTransferDtlData.Add(new GetCashTransferDtlLstResult() {
                            RowID = 0,
                            wCashTransferRid = CashTransferResultData.RowID,
                            wBookingRid = _item.RowID,
                            wStatus = 'A',
                            wCrtBy = base.UpdateUserRid ?? 0,
                            RecordState = "I"
                        });
                        SelectedBookingRefNoLstData.Add(_itemCopy);
                    } else if ((_dtlRecord.RecordState == "N" || _dtlRecord.RecordState == "U") && _dtlRecord.wStatus != 'A') {
                        IsDirty = true;
                        _dtlRecord.wStatus = 'A';
                        _dtlRecord.RecordState = "U";
                        SelectedBookingRefNoLstData.Add(_itemCopy);
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private bool CompareCashTransfer() {
            if (CashTransferResultData.wOutAgentCodeIn != __oldCashTransferResultData.wOutAgentCodeIn)
                return true;
            else if (CashTransferResultData.wIsAuthorized != __oldCashTransferResultData.wIsAuthorized)
                return true;
            else if (CashTransferResultData.wInCurrRate != __oldCashTransferResultData.wInCurrRate)
                return true;
            else if (CashTransferResultData.wInAmount != __oldCashTransferResultData.wInAmount)
                return true;
            else if (CashTransferResultData.wOutCurrRate != __oldCashTransferResultData.wOutCurrRate)
                return true;
            else if (CashTransferResultData.wOutAmount != __oldCashTransferResultData.wOutAmount)
                return true;
            else if (CashTransferResultData.wRemark != __oldCashTransferResultData.wRemark)
                return true;

            return false;
        }

        private bool ConfirmTransfer() {
            Gen_Remark();

            if (CashTransferResultData != null)
                wRemark = CashTransferResultData.wRemark;
            TransferCentreModel pTCM = new TransferCentreModel();
            pTCM.pGUID = CashTransferResultData.wTransferGUID;
            bool _isConfirmTransfer = false;
            string _Final_Remark = NotIncludeSysRemark ? wRemark : string.Concat(wRemark, "\r\n", wSysRemark);
            int _tmpDtlCount = 1;

            TransferModel pTM = new TransferModel();
            pTM.wCustomerRid = UcCustomerVM.wCustomerRID;
            pTM.wDepositor = UcCustomerVM.wCustCName;
            pTM.wIDNo = UcCustomerVM.CustomerData == null ? "" : UcCustomerVM.CustomerData.wIDNo;
            pTM.wFuncCd = FunctionCd;
            pTM.TransferDtl = new List<TransferModelDtl>();
            pTM.wSearchOverSea = 'Y';
            pTM.wRemark = wRemark;
            pTM.wSMSRemark = wSysRemark;
            pTM.wRateBase = 'D';
            pTM.wCanVoid = 'N';
            pTM.wMainCompNo = LoginInfo.wCompMainNo;
            pTM.wMainCageCodeIn = LoginInfo.wCageMainCodeIn;
            pTM.wMainCounter = LoginInfo.wCounterMain;
            pTM.wCompNo = LoginInfo.wCompNo;
            pTM.wCageCodeIn = LoginInfo.wCageCodeIn;
            pTM.wCounter = LoginInfo.wCounter;
            pTM.wUpdBy = CashTransferResultData.wUpdBy;
            pTM.wAuthBy = UpdateAuthRid;
            pTM.wAgentCodeIn = __PageAgentCodeIn;
            pTM.wCheckGuid = 'Y';
            pTM.wWithStore = 'Y';
            pTM.wWinFirst = 'Y';
            pTM.wType = "CRMTRAN";
            pTM.wCRMSkipIVR = IsByPass ? 'Y' : 'N';
            pTM.wBypassInactive = 'Y';

            if (wTotalWithDraw > 0) {
                foreach (GetAgentChipsByCage_CRMResult item in AgentChipsByCage_Full_Data.Where(q => q.wWithdrawAmt > 0)) {
                    pTM.TransferDtl.Add(new TransferModelDtl() {
                        TranID = 1,
                        DtlID = _tmpDtlCount,
                        wTranSeq = _tmpDtlCount,
                        wTransferTranType = TransferTranType.FROM,
                        wTransferType = TransferType.CHIP,
                        RowID = 0,
                        wAgentCodeIn = UcOutAgentVM.wAgentCodeIn,
                        wType = "B",
                        wCompNo = item.wCompNo,
                        wCageCodeIn = item.wCageCodeIn,
                        wCounter = item.wCounter,
                        wAmount = item.wWithdrawAmt ?? 0,
                        wCurrCode = UcAmountVM.wCurrCode,
                        wFxRate = UcAmountVM.wCurrCode == UcAmountVM_To.wCurrCode ? 1 : wExchangeFxRate ?? 1,
                        wFxRateToHKD = UcAmountVM.wFxRate,
                        wRefNo = "",
                        wRemark = _Final_Remark,
                        wSysRemark = wSysRemark_Org,
                        ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = "" }
                    });

                    _tmpDtlCount++;
                }
            } else {
                pTM.TransferDtl.Add(new TransferModelDtl() {
                    TranID = 1,
                    DtlID = _tmpDtlCount,
                    wTranSeq = _tmpDtlCount,
                    wTransferTranType = TransferTranType.FROM,
                    wTransferType = TransferType.CHIP,
                    RowID = 0,
                    wAgentCodeIn = UcOutAgentVM.wAgentCodeIn,
                    wType = "B",
                    wCompNo = 0,
                    wCageCodeIn = "",
                    wCounter = "",
                    wAmount = UcAmountVM.wAmount_Win,
                    wCurrCode = UcAmountVM.wCurrCode,
                    wFxRate = UcAmountVM.wCurrCode == UcAmountVM_To.wCurrCode ? 1 : wExchangeFxRate ?? 1,
                    wFxRateToHKD = UcAmountVM.wFxRate,
                    wRefNo = "",
                    wRemark = _Final_Remark,
                    wSysRemark = wSysRemark_Org,
                    ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = "" }
                });

                _tmpDtlCount++;
            }

            //如果自己轉自己, 需要加入CASH OUT
            int _SpecialTran = 1;

            if (UcOutAgentVM.wAgentCodeIn == CashTransferResultData.wInAgentCodeIn) {

                //要Set 返wSelfTransfer = 'Y'
                pTM.wSelfTransfer = 'Y';
                _SpecialTran = 2;

                pTM.TransferDtl.Add(new TransferModelDtl() {
                    //自己轉自己..用第二條TRAN
                    TranID = 1,
                    DtlID = _tmpDtlCount,
                    wTranSeq = _tmpDtlCount,
                    wTransferTranType = TransferTranType.TO,
                    wTransferType = TransferType.CHIP,
                    RowID = 0,
                    wAgentCodeIn = CashTransferResultData.wInAgentCodeIn,
                    wType = "B",
                    wCompNo = UcAmountVM_To.wCompNo,
                    wCageCodeIn = UcAmountVM_To.wCageCodeIn,
                    wCounter = LoginInfo.wCounter,
                    wAmount = UcAmountVM_To.wAmount_Win,
                    wCurrCode = UcAmountVM_To.wCurrCode,
                    wFxRate = 1,
                    wFxRateToHKD = UcAmountVM_To.wFxRate,
                    wRefNo = "",
                    wRemark = _Final_Remark,
                    wSysRemark = wSysRemark_Org,
                    ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = "STORE_C" } //轉帳後一定係STORE_C
                });

                _tmpDtlCount++;
            }


            pTM.TransferDtl.Add(new TransferModelDtl() {
                TranID = _SpecialTran,
                DtlID = _tmpDtlCount,
                wTranSeq = _tmpDtlCount,
                wTransferTranType = TransferTranType.TO,
                wTransferType = TransferType.CHIP,
                RowID = 0,
                wAgentCodeIn = CashTransferResultData.wInAgentCodeIn,
                wType = "B",
                wCompNo = UcAmountVM_To.wCompNo,
                wCageCodeIn = UcAmountVM_To.wCageCodeIn,
                wCounter = LoginInfo.wCounter,
                wAmount = UcAmountVM_To.wAmount_Win,
                wCurrCode = UcAmountVM_To.wCurrCode,
                wFxRate = 1,
                wFxRateToHKD = UcAmountVM_To.wFxRate,
                wRefNo = "",
                wRemark = _Final_Remark,
                wSysRemark = wSysRemark_Org,
                ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = "STORE_C" } //轉帳後一定係STORE_C
            });

            pTCM.pTM = pTM;
            __tcm = pTM;
            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                _isConfirmTransfer = Set_Transfer(ref pTCM, true);
                AuthBy = pTCM.pTM.wAuthBy;
                if (_isConfirmTransfer) {
                    __CustomerRID = pTCM.TransferCentreResult.FirstOrDefault().wCustomerRID.ToString();
                }
                if (_isConfirmTransfer && UcPhotoVM.NewPhoto) {
                    //Save Image
                    Save_Image();
                }

                return _isConfirmTransfer;
            } else {
                return true;
            }

        }

        private string Convert_10K(decimal? pvalue) {
            return ((decimal)new Amount10kConvertor().Convert(pvalue ?? 0, null, null, null)).ToString(RollsMary.Share.Global.Constants.ConstantString.STR_AMT_FORMAT);
        }

        private SetCashTransferDtlResult[] GetUpdatedCashTransferDtlResultData() {
            List<SetCashTransferDtlResult> _cashTransferDtlData = new List<SetCashTransferDtlResult>();
            CashTransferDtlData.Foreach(obj => _cashTransferDtlData.Add(new SetCashTransferDtlResult() {
                RowID = obj.RowID,
                wCashTransferRid = obj.wCashTransferRid,
                wBookingRid = obj.wBookingRid,
                wStatus = obj.wStatus,
                wUpdBy = base.UpdateUserRid ?? 0,
                wUpdDt = DateTime.Now,
                RecordState = obj.RecordState
            }));
            return _cashTransferDtlData.ToArray();
        }

        private SetCashTransferResult GetUpdatedCashTransferResultData() {
            SetCashTransferResult _cashTransferLstData = new SetCashTransferResult() {
                RowID = CashTransferResultData.RowID,
                wRefNo = CashTransferResultData.wRefNo,
                wInCounterRid = CashTransferResultData.wInCounterRid,
                wInAgentCodeIn = CashTransferResultData.wInAgentCodeIn,
                wOutAgentCodeIn = CashTransferResultData.wOutAgentCodeIn,
                wIsAuthorized = CashTransferResultData.wIsAuthorized,
                wIsByPass = CashTransferResultData.wIsByPass,
                wIsIVRProcess = CashTransferResultData.wIsIVRProcess,
                wInCurrCd = CashTransferResultData.wInCurrCd,
                wInCurrRate = CashTransferResultData.wInCurrRate,
                wInAmount = CashTransferResultData.wInAmount,
                wOutCurrCd = CashTransferResultData.wOutCurrCd,
                wOutCurrRate = CashTransferResultData.wOutCurrRate,
                wOutAmount = CashTransferResultData.wOutAmount,
                wIsAutoAdjust = CashTransferResultData.wIsAutoAdjust,
                wTranDt = CashTransferResultData.wTranDt,
                wRollexCompNo = CashTransferResultData.wRollexCompNo,
                wDepositor = CashTransferResultData.wDepositor,
                wRemark = CashTransferResultData.wRemark,
                wStatus = CashTransferResultData.wStatus,
                wCashTransferStatus = CashTransferResultData.wCashTransferStatus,
                wTransferGUID = CashTransferResultData.wTransferGUID,
                wRelatedBookingRefNo = CashTransferResultData.wRelatedBookingRefNo,
                wUpdBy = CashTransferResultData.wUpdBy,
                wUpdDt = CashTransferResultData.wUpdDt,
                RecordState = Utils.ParseActionType(PageActionType).ToString(),
                wExchangeFxRate = wExchangeFxRate
            };
            return _cashTransferLstData;
        }

        private void LoadServiceCounter(long pCounterKey) {
            if (pCounterKey > 0) {
                if (SysInfo.mServiceCounter != null && SysInfo.mServiceCounter.Count > 0) {
                    mServiceCounterModel _result = SysInfo.mServiceCounter.Where(obj => obj.RowID == pCounterKey).FirstOrDefault();
                    if (_result != null)
                        SelectedServiceCounter = new Option() { Title = _result.wCode + " - " + _result.wName, Key = _result.RowID.ToString() };
                }
            }
        }

        private void ProcessIVR(object param) {
            if (!string.IsNullOrEmpty(UcOutAgentVM.wAgentCodeIn)) {
                bool _rtnResult = false;
                var ActionModel = new ActionByModel() {
                    IVRType = IVRType.CHECKING_PWD,
                    pAgentCodeIn = UcOutAgentVM.wAgentCodeIn,
                    pUpLvlAgentCodeIn = UcOutAgentVM.AgentData.wUpLvlAgentCodeIn,
                    pType = UcOutAgentVM.AgentData.wType
                };
                _rtnResult = CreatePopup(typeof(PopupIVRView), "CheckIVR", ActionModel);

                if (CashTransferResultData.wIsAuthorized != 'Y')
                    CashTransferResultData.wIsAuthorized = _rtnResult ? 'Y' : 'N';

                if (CashTransferResultData.wIsAuthorized == 'Y') {
                    IsShowCashTransfer = true;
                }
            }
        }

        private void RemoveSelectedBookingRefNo() {
            try {
                DataList<GetBookingByCashTransferResult> _selectedBookingRefNoLstDataForLoop = new DataList<GetBookingByCashTransferResult>(SelectedBookingRefNoLstData);

                foreach (GetBookingByCashTransferResult _item in _selectedBookingRefNoLstDataForLoop.Where(obj => obj.wIsSelected == 'Y')) {
                    if (CashTransferDtlData.Any(obj => obj.wBookingRid == _item.RowID)) {
                        IsDirty = true;
                        GetCashTransferDtlLstResult _itemToRemove = CashTransferDtlData.Where(obj => obj.wBookingRid == _item.RowID).FirstOrDefault();

                        if (_itemToRemove != null) {
                            if (_itemToRemove.RecordState == "I") {
                                CashTransferDtlData.Remove(_itemToRemove);
                            } else {
                                //CashTransferDtlData.Where(obj => obj.wBookingRid == _itemToRemove.RowID).Foreach(obj => {
                                //    obj.wStatus = 'T';
                                //    obj.RecordState = "U";
                                //});
                                _itemToRemove.wStatus = 'T';
                                _itemToRemove.RecordState = "U";
                            }
                        }
                        SelectedBookingRefNoLstData.Remove(_item);
                        BookingRefNoLstData.Where(obj => obj.RowID == _item.RowID).Foreach(obj => obj.wIsSelected = 'N');
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void ResetBookingRefNo() {
            try {
                IsDirty = true;
                BookingRefNoLstData.Foreach(obj => obj.wIsSelected = 'N');
                DataList<GetCashTransferDtlLstResult> _remainingBookingRefNoLstData = new DataList<GetCashTransferDtlLstResult>(CashTransferDtlData.Where(obj => obj.RecordState == "N" || obj.RecordState == "U").ToList());
                _remainingBookingRefNoLstData.Foreach(obj => {
                    obj.wStatus = 'T';
                    obj.RecordState = "U";
                });
                CashTransferDtlData.Clear();
                CashTransferDtlData = new DataList<GetCashTransferDtlLstResult>(_remainingBookingRefNoLstData);
                SelectedBookingRefNoLstData.Clear();
                IsAllSelected = false;
                IsAllChosenRefNoSelected = false;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void ResetSelectedBookingRefNo() {
            try {
                SelectedBookingRefNoLstData.Foreach(obj => obj.wIsSelected = 'N');
                IsAllChosenRefNoSelected = false;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void OnAddRefundCOmmand() {

            int MaxUI_RunID = 0;

            if (GetCashTransferRefund_RefNoData.Count() > 0) {
                MaxUI_RunID = GetCashTransferRefund_RefNoData.Max(c => c.UI_RunID) + 1;
            }

            GetCashTransferRefund_RefNoData.Add(new GetCashTransferRefund_RefNoResult() {
                UI_RunID = MaxUI_RunID,
                RowID = 0,
                wInAgentCodeIn = CashTransferResultData.wOutAgentCodeIn,
                wInAgentCode_Display = UcOutAgentVM.wAgentCode_DisPlay,
                wInCName = UcOutAgentVM.wAgentCName,
                wOutAgentCodeIn = CashTransferResultData.wInAgentCodeIn,
                wOutAgentCode_Display = UcInAgentVM.wAgentCode_DisPlay,
                wOutCName = UcInAgentVM.wAgentCName,

                wCurrCode = CashTransferResultData.wInCurrCd,
                wCashTransferRefNo = CashTransferResultData.wRefNo,
                wDebitDt = CashTransferResultData.wTranDt,
                wRefRID = CashTransferResultData.RowID,
                wStatus = 'P',

                wRemark = ""



            });

            RaisePropertyChanged("IsShowCashTransferRefund");
        }

        private void OnSaveRefundCOmmand(object pRecord) {

            GetCashTransferRefund_RefNoData.GetChange();
            GetCashTransferRefund_RefNoResult _record = (GetCashTransferRefund_RefNoResult)pRecord;


            if (_record.wAmount <= 0 || _record.wAmount == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.global_txtAmount));

                return;
            }

            if (string.IsNullOrEmpty(_record.wType)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.global_txtType));

                return;
            }


            Check_ActionCodeProcess("UPDATE", new ModelBase() { bActionType = ActionType.UPDATE, bData = _record }, ViewModelCode.CASHTRANSFERDTL);

        }

        private void SetCashTransferResultData() {
            string _relatedBookingRefNo = string.Empty;

            CashTransferResultData.wCashTransferStatus = "C";
            CashTransferResultData.wRemark = CashTransferResultData.wRemark ?? string.Empty;

            CashTransferResultData.wTransferGUID = ParamIn.bActionType.Equals(ActionType.INSERT) ? TransferGuid : (CashTransferResultData.wTransferGUID ?? string.Empty);
            if (SelectedBookingRefNoLstData != null && SelectedBookingRefNoLstData.Count() > 0) {
                _relatedBookingRefNo = string.Join(", ", SelectedBookingRefNoLstData.Select(obj => obj.wRefNo));
            }
            CashTransferResultData.wRelatedBookingRefNo = _relatedBookingRefNo;
            CashTransferResultData.wInAgentCodeIn = UcInAgentVM.wAgentCodeIn;
            CashTransferResultData.wOutAgentCodeIn = UcOutAgentVM.wAgentCodeIn;

            CashTransferResultData.wInCurrCd = UcAmountVM_To.wCurrCode;
            CashTransferResultData.wInCurrRate = UcAmountVM_To.wFxRate;
            CashTransferResultData.wInAmount = UcAmountVM_To.wAmount_Win;
            CashTransferResultData.wOutCurrCd = UcAmountVM.wCurrCode;
            CashTransferResultData.wOutCurrRate = UcAmountVM.wFxRate;
            CashTransferResultData.wOutAmount = UcAmountVM.wAmount_Win;
            CashTransferResultData.wIsAutoAdjust = IsAutoAdjust ? 'Y' : 'N';
            CashTransferResultData.wTranDt = UcDateVM.wDate;
            CashTransferResultData.wRollexCompNo = UcCompanyVM.wCompNo;
            CashTransferResultData.wDepositor = UcCustomerVM.wCustCName;

            CashTransferResultData.wUpdBy = base.UpdateUserRid ?? 0;
            CashTransferResultData.wUpdDt = DateTime.Now;
        }

        private void SetUpdateDateVM() {
            UcUpdatedbyVM.wUpdByCName = CashTransferResultData.wUpdByCName;
            UcUpdatedbyVM.wUpdDt = CashTransferResultData.wUpdDt;
            UcUpdatedbyVM.wCreatedByCName = CashTransferResultData.wCreatedByCName;
            UcUpdatedbyVM.wCreateDate = CashTransferResultData.wCrtDt;
            UcUpdatedbyVM.IsShow = true;
        }

        private void Save_Image() {
            if (UcPhotoVM.SaveFile(__CustomerRID, base.UpdateUserRid ?? 0)) {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
            }
        }

        private void Load_Data() {
            if (!IsBusy1) {
                Load_AgentChipsByCage(UcOutAgentVM.wAgentCodeIn, UcAmountVM.wCurrCode);
                Load_AgentHoldAmount_ByCurrCode(UcOutAgentVM.wAgentCodeIn, UcAmountVM.wCurrCode);
            }
        }

        private void Reset_ExchangeRate() {
            if (ParamIn.bActionType.Equals(ActionType.INSERT) || wExchangeFxRate <= 0)
                if (SysInfo.CurrencyList_All.Where(q => q.wCurrCode == UcAmountVM.wCurrCode && q.wToCurrCode == UcAmountVM_To.wCurrCode).Any()) {
                    wExchangeFxRate = SysInfo.CurrencyList_All.Where(q => q.wCurrCode == UcAmountVM.wCurrCode && q.wToCurrCode == UcAmountVM_To.wCurrCode).FirstOrDefault().wFxRate;
                    UcAmountVM_To.wFxRate = 0;
                } else if (!string.IsNullOrEmpty(UcAmountVM.wCurrCode)) {
                    ShowMessage(DialogType.Caution, Lang.global_msgMissingFxRate_All);
                    UcAmountVM_To.wFxRate = 0;
                }
        }
        private void Gen_Remark() {

            string _Remark_Fm = "";
            string _Remark_To = "";

            #region 
            _Remark_Fm = string.Concat(Convert_10K(UcAmountVM_To.wAmount_Win), Lang.tenk, " ", UcAmountVM_To.wCurrCodeCName, Lang.global_btnTransfer, Lang.txtTo, "[", UcInAgentVM.wAgentCode_DisPlay, " ", UcInAgentVM.wAgentCName, "]");
            _Remark_To = string.Concat(Lang.txtFrom, "[", UcOutAgentVM.wAgentCode_DisPlay, " ", UcOutAgentVM.wAgentCName, "]", Lang.txtTransferIn);
            #endregion

            wSysRemark = _Remark_Fm;
            wSysRemark_Org = string.Concat(_Remark_Fm, string.IsNullOrEmpty(_Remark_Fm) ? "" : "\r\n", _Remark_To);
        }
        private void Cal_TotalTransfer() {

            decimal _rtn = 0;
            //if (TransferAgent_Data != null) {
            //    _rtn = TransferAgent_Data.Sum(q => q.wAmount);
            //}

            UcAmountVM_To.wAmount_Win = _rtn;
        }
        private void Reset_UcAmountVm_SepcialCurr() {
            UcAmountVM.SpecialCurr = "";
            UcAmountVM.IsShowSpecialCurr = false;
            UcAmountVM.IsShowAllCurrAva = true;
        }

        private void Load_AgentChipsByCage(string pAgentCodeIn, string pCurrCode) {
            try {
                IsBusy1 = true;
                GetAgentChipsByCage_CRMRp _u = __repository.GetAgentChipsByCage_CRM(new GetAgentChipsByCage_CRMRt() {
                    pAgentCodeIn = pAgentCodeIn,
                    pCurrCode = pCurrCode,
                    //pLocationGrp = "",
                    pUserRid = LoginInfo.wUserRid,
                    bIp = LoginInfo.wCurrentIp
                });
                if (_u.msg == "OK") {
                    if (_u.wLst != null && _u.wLst.Count() > 0) {
                        if (AgentChipsByCage_Full_Data != null) {
                            AgentChipsByCage_Full_Data.CollectionChanged -= AgentChipsByCage_Full_Data_CollectionChanged;
                        }

                        AgentChipsByCage_Full_Data = new ObservableCollection<GetAgentChipsByCage_CRMResult>();
                        AgentChipsByCage_Full_Data.CollectionChanged += AgentChipsByCage_Full_Data_CollectionChanged;

                        foreach (GetAgentChipsByCage_CRMResult item in new ObservableCollection<GetAgentChipsByCage_CRMResult>(_u.wLst)) {
                            AgentChipsByCage_Full_Data.Add(item);
                        }

                        //Hide 不要選擇全部
                        AgentChipsByCage_Data = new ObservableCollection<GetAgentChipsByCage_CRMResult>(AgentChipsByCage_Full_Data.Where(q => q.wBAmount != 0 || q.wChip_Discount != 0).ToList());

                    } else {
                        if (AgentChipsByCage_Full_Data != null) {
                            AgentChipsByCage_Full_Data.CollectionChanged -= AgentChipsByCage_Full_Data_CollectionChanged;
                        }

                        AgentChipsByCage_Full_Data = null;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy1 = false;
            }
        }
        private void Load_AgentHoldAmount_ByCurrCode(string pAgentCodeIn, string pCurrCode) {
            try {
                IsBusy1 = true;
                GetAgentHoldAmount_ByCurrCode_CRMRp _u = __repository.GetAgentHoldAmount_ByCurrCode_CRM(new GetAgentHoldAmount_ByCurrCode_CRMRt() {
                    pAgentCodeIn = pAgentCodeIn,
                    pCurrCode = pCurrCode,
                    bIp = LoginInfo.wCurrentIp
                });
                if (_u.msg == "OK") {

                    //自己CurrCode wHoldAmount + 其他CurrCode ExtHoldAmount
                    if (_u.wLst != null && _u.wLst.Count() > 0) {
                        wHoldAmt = 0;
                        wLocalHoldAmt = 0;
                        wOtherHoldAmt = 0;
                        foreach (GetAgentHoldAmount_ByCurrCode_CRMResult item in _u.wLst) {
                            if (item.wCurrCode == pCurrCode) {
                                wHoldAmt = wHoldAmt + item.wHoldAmount ?? 0;
                                wLocalHoldAmt = wLocalHoldAmt + item.wHoldAmount ?? 0;
                            } else {
                                wHoldAmt = wHoldAmt + item.wExtHoldAmount ?? 0;
                                wOtherHoldAmt = wOtherHoldAmt + item.wExtHoldAmount ?? 0;
                            }
                        }
                    } else {
                        wHoldAmt = 0;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy1 = false;
            }
        }
        private void AgentChipsByCage_Full_Data_CollectionChanged(object sender, System.Collections.Specialized.NotifyCollectionChangedEventArgs e) {
            if (e.Action == System.Collections.Specialized.NotifyCollectionChangedAction.Remove) {
                foreach (GetAgentChipsByCage_CRMResult item in e.OldItems) {
                    //Removed items
                    item.PropertyChanged -= AgentChipsByCage_Full_Data_item_PropertyChanged;
                }
            } else if (e.Action == System.Collections.Specialized.NotifyCollectionChangedAction.Add) {
                foreach (GetAgentChipsByCage_CRMResult item in e.NewItems) {
                    //Added items
                    item.PropertyChanged += AgentChipsByCage_Full_Data_item_PropertyChanged;
                }
            }
        }
        private void AgentChipsByCage_Full_Data_item_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            GetAgentChipsByCage_CRMResult _data = (GetAgentChipsByCage_CRMResult)sender;

            if (e.PropertyName == "wWithdrawAmt") {
                RaisePropertyChanged("wTotalWithDraw");

                if (ParamIn.bActionType.Equals(ActionType.INSERT) && !IsStoreCard && !IsStoreNegative) {
                    if (_data.wWithdrawAmt > _data.wBAmount + _data.wChip_Discount) {
                        _data.wWithdrawAmt = _data.wBAmount + _data.wChip_Discount;
                    }
                }
            }
            if ((ParamIn.bActionType.Equals(ActionType.INSERT)) && (e.PropertyName == "wWithdrawAmt_Store" || e.PropertyName == "wWithdrawAmt_Win")) {

                if (!IsStoreCard) {
                    if (_data.wWithdrawAmt_Store > _data.wBAmount_Store) {
                        _data.wWithdrawAmt_Store = _data.wBAmount_Store;
                    }
                    if (_data.wWithdrawAmt_Win > _data.wBAmount_Win) {
                        _data.wWithdrawAmt_Win = _data.wBAmount_Win;
                    }
                }

                _data.wWithdrawAmt = _data.wWithdrawAmt_Store + _data.wWithdrawAmt_Win;
            }
        }
        private void LoadInAgentLst() {
            try {
                ObservableCollection<Option> __lst = new ObservableCollection<Option>();
                __lst.Add(new Option { Title = string.Empty, Key = " " });
                GetCashTransferInAgentLstRp _u = __repository.GetCashTransferInAgentLst();
                if (_u.msg == "OK" && _u.wLst != null && _u.wLst.Count() > 0) {
                    foreach (var result in _u.wLst)
                        __lst.Add(new Option { Title = result.wAgentCode_Old, Key = result.wAgentCodeIn });
                }
                InAgentLst = __lst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }
        #endregion PRIVATE FUNCTIONS


        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pFunctionCd == "CASHTRANSFERDTL" && pActionType == "UPDATE") {



                //List<GetCashTransferRefund_RefNoResult> _lst = new List<GetCashTransferRefund_RefNoResult>();

                ((GetCashTransferRefund_RefNoResult)pParam.bData).wUpdBy = UpdateUserRid;
                if (((GetCashTransferRefund_RefNoResult)pParam.bData).RecordState == "I") {
                    ((GetCashTransferRefund_RefNoResult)pParam.bData).wCrtBy = UpdateUserRid;
                }

                var reqRecord = (GetCashTransferRefund_RefNoResult)pParam.bData;

                List<SetCashTransferRefund> _lst = new List<SetCashTransferRefund>();
                _lst.Add(reqRecord.CastWithPropertyNames<SetCashTransferRefund>());

                SetCashTransferRefundRt _rt = new SetCashTransferRefundRt() {
                    bIp = LoginInfo.wCurrentIp,
                    pLst = _lst.ToArray()
                };
                SetCashTransferRefundRp _u = __repository.SetCashTransferRefund(_rt);

                if (_u.msg == "OK") {
                    //RELOAD DATASET & ADD BACK INSERT RECORD

                    GetCashTransferRefund_RefNoData.Remove((GetCashTransferRefund_RefNoResult)pParam.bData);

                    List<GetCashTransferRefund_RefNoResult> _bu = new List<GetCashTransferRefund_RefNoResult>();

                    foreach (var item in GetCashTransferRefund_RefNoData.Where(s => s.RecordState == "I")) {
                        _bu.Add(item);
                    }

                    LoadCashTransferRefund(CashTransferResultData.wRefNo, _bu);


                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            }
        }
    }
}