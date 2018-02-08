using CRM.Booking.BookingReceipt;
using CRM.Booking.BookingService;
using CRM.Booking.Helper;
using CRM.Booking.Model;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Booking.View.UserControls;
using CRM.Booking.ViewModel.UserControls;
using CRM.Share.Global.Constants;
using CRM.Share.Model;
using CRM.Share.ShareService;
using CRM.Share.View;
using CRM.Share.ViewModel.UserControls;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace CRM.Booking.ViewModel {

    internal class TourGuideDtlViewModel : BookingBase {
        #region CLEANUP
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucStrCounterAndAccountVM != null) {
                __ucStrCounterAndAccountVM.PropertyChanged -= __ucStrCounterAndAccountVM_PropertyChanged;
                __ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged -= __ucStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                __ucStrCounterAndAccountVM.Cleanup();
            }
            if (__ucStartDateVM != null) {
                __ucStartDateVM.PropertyChanged -= __ucStartDateVM_PropertyChanged;
                __ucStartDateVM.Cleanup();
            }
            if (__ucEndDateVM != null) {
                __ucEndDateVM.PropertyChanged -= __ucEndDateVM_PropertyChanged;
                __ucEndDateVM.Cleanup();
            }
            if (__ucAdditionalExpensesLstVM != null) {
                __ucAdditionalExpensesLstVM.Cleanup();
            }
            if (__uCDebitDateVM != null) {
                __uCDebitDateVM.PropertyChanged -= __uCDebitDateVM_PropertyChanged;
                __uCDebitDateVM.Cleanup();
            }

            if (__ucTaskSheetLstViewModel != null) {
                __ucTaskSheetLstViewModel.PropertyChanged -= __ucTaskSheetLstViewModel_PropertyChanged;
                __ucTaskSheetLstViewModel.Cleanup();
                __ucTaskSheetLstViewModel = null;
            }
            if (__ucTravelPackageVM != null) {
                __ucTravelPackageVM.Cleanup();
            }
            if (__ucBookingRelatedExpTranLstVM != null) {
                __ucBookingRelatedExpTranLstVM.PropertyChanged -= __ucBookingRelatedExpTranLstVM_PropertyChanged;
                __ucBookingRelatedExpTranLstVM.Cleanup();
                __ucBookingRelatedExpTranLstVM = null;
            }
            if (__ucDocumentLstViewModel != null)
                __ucDocumentLstViewModel.PropertyChanged -= __ucDocumentLstViewModel_PropertyChanged;
            if (__ucCashTransferVM != null) {
                __ucCashTransferVM.PropertyChanged -= __ucCashTransferVM_PropertyChanged;
                __ucCashTransferVM.Cleanup();
                __ucCashTransferVM = null;
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TourGuideDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private GetBookingTourGuideResult __oldBookingTourResult;
        private GetPassengerDetailsByBookingId_BookingResult __editPassInfo = null;
        private IBookingRepository __repository;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __originalBookingStatus = string.Empty;
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        private ActionBookingTourRt __actionTourBookingResultData;
        public ActionBookingTourRt ActionTourBookingResultData {
            get { return __actionTourBookingResultData; }
            set {
                Set(() => ActionTourBookingResultData, ref __actionTourBookingResultData, value);
            }
        }

        private ActionBookingTravelPackageRt __actionBookingTravelPkgResultData;
        public ActionBookingTravelPackageRt ActionBookingTravelPkgResultData {
            get {
                if (__actionBookingTravelPkgResultData == null) {
                    __actionBookingTravelPkgResultData = new ActionBookingTravelPackageRt() { bIp = LoginInfo.wCurrentIp };
                }
                return __actionBookingTravelPkgResultData;
            }
            set {
                Set(() => ActionBookingTravelPkgResultData, ref __actionBookingTravelPkgResultData, value);
            }
        }

        private AdditionalExpensesDetails __additionalExpense;
        public AdditionalExpensesDetails AdditionalExpense {
            get { return this.__additionalExpense; }
            set {
                Set(() => AdditionalExpense, ref __additionalExpense, value);
            }
        }

        private bool __isAdditionalExpCancel = false;
        public bool IsAdditionalExpCancel {
            get { return this.__isAdditionalExpCancel; }
            set {
                Set(() => IsAdditionalExpCancel, ref __isAdditionalExpCancel, value);
            }
        }

        private bool __isBookingCompleted = true;
        public bool IsBookingCompleted {
            get { return this.__isBookingCompleted; }
            set {
                Set(() => IsBookingCompleted, ref __isBookingCompleted, value);
            }
        }

        private bool __isBookingDetailsEnable = true;
        public bool IsBookingDetailsEnable {
            get { return this.__isBookingDetailsEnable; }
            set {
                Set(() => IsBookingDetailsEnable, ref __isBookingDetailsEnable, value);
            }
        }

        private bool __isCashTransferEnable = true;
        public bool IsCashTransferEnable {
            get { return this.__isCashTransferEnable; }
            set {
                Set(() => IsCashTransferEnable, ref __isCashTransferEnable, value);
            }
        }

        private bool __isClientDetailsEnable = true;
        public bool IsClientDetailsEnable {
            get { return this.__isClientDetailsEnable; }
            set {
                Set(() => IsClientDetailsEnable, ref __isClientDetailsEnable, value);
            }
        }

        private bool __isDisplayAddionalExpenseMsg;
        public bool IsDisplayAddionalExpenseMsg {
            get { return __isDisplayAddionalExpenseMsg; }
            set {
                Set(() => IsDisplayAddionalExpenseMsg, ref __isDisplayAddionalExpenseMsg, value);
            }
        }

        private bool __isEnableAdditionalExpGrid = true;
        public bool IsEnableAdditionalExpGrid {
            get { return this.__isEnableAdditionalExpGrid; }
            set {
                Set(() => IsEnableAdditionalExpGrid, ref __isEnableAdditionalExpGrid, value);
            }
        }

        private bool __isEnableBookingDetails = true;
        public bool IsEnableBookingDetails {
            get { return this.__isEnableBookingDetails; }
            set {
                Set(() => IsEnableBookingDetails, ref __isEnableBookingDetails, value);
            }
        }
        private bool __isPaymentMethod_DC = true;
        public bool IsPaymentMethod_DC {
            get { return this.__isPaymentMethod_DC; }
            set {
                Set(() => IsPaymentMethod_DC, ref __isPaymentMethod_DC, value);
            }
        }

        private bool __isEnableCurrency = true;
        public bool IsEnableCurrency {
            get { return this.__isEnableCurrency; }
            set {
                Set(() => IsEnableCurrency, ref __isEnableCurrency, value);
            }
        }

        private bool __isEnableVoucherGrid = true;
        public bool IsEnableVoucherGrid {
            get { return this.__isEnableVoucherGrid; }
            set {
                Set(() => IsEnableVoucherGrid, ref __isEnableVoucherGrid, value);
            }
        }

        private bool __isNotCancelled;
        public bool IsNotCancelled {
            get { return __isNotCancelled; }
            set {
                Set(() => IsNotCancelled, ref __isNotCancelled, value);
            }
        }

        private bool __isPaymentInProgress;
        public bool IsPaymentInProgress {
            get { return __isPaymentInProgress; }
            set {
                Set(() => IsPaymentInProgress, ref __isPaymentInProgress, value);
            }
        }

        private bool __isReceiptShow;
        public bool IsReceiptShow {
            get { return this.__isReceiptShow; }
            set {
                Set(() => IsReceiptShow, ref __isReceiptShow, value);
            }
        }

        private bool __isRelatedDocumentEnable = true;
        public bool IsRelatedDocumentEnable {
            get { return this.__isRelatedDocumentEnable; }
            set {
                Set(() => IsRelatedDocumentEnable, ref __isRelatedDocumentEnable, value);
            }
        }

        private bool __isucControlEnable = true;
        public bool IsucControlEnable {
            get { return this.__isucControlEnable; }
            set {
                Set(() => IsucControlEnable, ref __isucControlEnable, value);
            }
        }

        private bool __isVoucherAndAdditionalEnable = true;
        public bool IsVoucherAndAdditionalEnable {
            get { return this.__isVoucherAndAdditionalEnable; }
            set {
                Set(() => IsVoucherAndAdditionalEnable, ref __isVoucherAndAdditionalEnable, value);
            }
        }

        private decimal? __totalAmount;
        public decimal? TotalAmount {
            get { return __totalAmount; }
            set {
                Set(() => TotalAmount, ref __totalAmount, value);
                CalculateExpAmt();
            }
        }

        private GetBookingResult __BookingResultData;
        public GetBookingResult BookingResultData {
            get { return __BookingResultData; }
            set {
                Set(() => BookingResultData, ref __BookingResultData, value);
            }
        }

        private GetBookingResult __setBookingResultOldData { get; set; }

        private GetBookingTourDetailsByPackageIdResult __getBookingTourDetailsByPackageIdResultData;
        public GetBookingTourDetailsByPackageIdResult GetBookingTourDetailsByPackageIdResultData {
            get {
                if (__getBookingTourDetailsByPackageIdResultData == null) {
                    __getBookingTourDetailsByPackageIdResultData = new GetBookingTourDetailsByPackageIdResult();
                }
                return __getBookingTourDetailsByPackageIdResultData;
            }
            set {
                Set(() => GetBookingTourDetailsByPackageIdResultData, ref __getBookingTourDetailsByPackageIdResultData, value);
            }
        }

        private GetBookingTourGuideResult __bookingTourResultData;
        public GetBookingTourGuideResult BookingTourResultData {
            get { return __bookingTourResultData; }
            set {
                Set(() => BookingTourResultData, ref __bookingTourResultData, value);
            }
        }

        private GetDocumentByRefTable_ShareRt __getDocumentByRefTableRt;
        public GetDocumentByRefTable_ShareRt GetDocumentByRefTableRt {
            get { return __getDocumentByRefTableRt ?? (__getDocumentByRefTableRt = UcDocumentLstViewModel.GetDocumentByRefTableRt); }
        }

        private GetTaskSheetLst_Base_ShareRt __taskSheetLstRt;
        public GetTaskSheetLst_Base_ShareRt TaskSheetLstRt {
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstViewModel.TaskSheetLstRt); }
        }

        private ICommand __addPassengerInfocmd;
        public ICommand AddPassengerInfoCmd {
            get {
                if (__addPassengerInfocmd == null) {
                    __addPassengerInfocmd = new RelayCommand(() => AddPassengerInfo());
                }
                return __addPassengerInfocmd;
            }
        }

        private ICommand __addVoucherCmd;
        public ICommand AddVoucherCmd {
            get {
                if (__addVoucherCmd == null) {
                    __addVoucherCmd = new RelayCommand(() => AddVoucher());
                }
                return __addVoucherCmd;
            }
        }

        private ICommand __deletePassengerInfocmd;
        public ICommand DeletePassengerInfoCmd {
            get {
                if (__deletePassengerInfocmd == null) {
                    __deletePassengerInfocmd = new RelayCommand<object>((param) => DeletePassengerInfo(param));
                }
                return __deletePassengerInfocmd;
            }
        }

        private ICommand __editPassengerInfocmd;
        public ICommand EditPassengerInfoCmd {
            get {
                if (__editPassengerInfocmd == null) {
                    __editPassengerInfocmd = new RelayCommand<object>((param) => EditPassengerInfo(param));
                }
                return __editPassengerInfocmd;
            }
        }

        private ICommand __openRelatedCashTransferCommand;
        public ICommand OpenRelatedCashTransferCommand {
            get {
                if (__openRelatedCashTransferCommand == null) {
                    __openRelatedCashTransferCommand = new RelayCommand(() => OpenRelatedCashTransfer());
                }
                return __openRelatedCashTransferCommand;
            }
        }

        private ICommand __removeVoucher;
        public ICommand removeVoucher {
            get {
                if (__removeVoucher == null)
                    __removeVoucher = new RelayCommand<object>((param) => RemoveVoucher(param));
                return __removeVoucher;
            }
        }

        private ICommand _copyOrder;
        public ICommand CopyOrder {
            get {
                if (_copyOrder == null) {
                    _copyOrder = new RelayCommand<object>((param) => CopyOrderData(param));
                }
                return _copyOrder;
            }
        }

        private List<Option> __statusLst;
        public List<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
            }
        }

        private List<SetPassengerTravelDocResult> __setPassengerTravelDocList { get; set; }

        private ObservableCollection<GetPassengerDetailsByBookingId_BookingResult> __passengerInfoListData;
        public ObservableCollection<GetPassengerDetailsByBookingId_BookingResult> PassengerInfoListData {
            get { return __passengerInfoListData; }
            set {
                Set(() => PassengerInfoListData, ref __passengerInfoListData, value);
            }
        }

        private ObservableCollection<Option> __currencyLst;
        public ObservableCollection<Option> CurrencyLst {
            get { return this.__currencyLst; }
            set {
                Set(() => CurrencyLst, ref __currencyLst, value);
            }
        }

        private ObservableCollection<Option> __giftReasonLst;
        public ObservableCollection<Option> GiftReasonLst {
            get { return this.__giftReasonLst; }
            set {
                Set(() => GiftReasonLst, ref __giftReasonLst, value);
            }
        }

        private ObservableCollection<Option> __languageLst;
        public ObservableCollection<Option> LanguageLst {
            get { return this.__languageLst; }
            set {
                Set(() => LanguageLst, ref __languageLst, value);
            }
        }

        private ObservableCollection<Option> __paymentMethodLst;
        public ObservableCollection<Option> PaymentMethodLst {
            get { return this.__paymentMethodLst; }
            set {
                Set(() => PaymentMethodLst, ref __paymentMethodLst, value);
            }
        }

        private ObservableCollection<Option> __regionLst;
        public ObservableCollection<Option> RegionLst {
            get { return this.__regionLst; }
            set {
                Set(() => RegionLst, ref __regionLst, value);
            }
        }

        private ObservableCollection<Option> __supplierLst;
        public ObservableCollection<Option> SupplierLst {
            get { return this.__supplierLst; }
            set {
                Set(() => SupplierLst, ref __supplierLst, value);
            }
        }

        private ObservableCollection<SeteVoucherResult> __removeVoucherLstData;
        public ObservableCollection<SeteVoucherResult> RemoveVoucherLstData {
            get { return __removeVoucherLstData; }
            set { Set(() => RemoveVoucherLstData, ref __removeVoucherLstData, value); }
        }

        // Voucher List
        private ObservableCollection<SeteVoucherResult> __voucherLstData;
        public ObservableCollection<SeteVoucherResult> VoucherLstData {
            get { return __voucherLstData; }
            set { Set(() => VoucherLstData, ref __voucherLstData, value); }
        }
        private List<SeteVoucherResult> __oldVoucherLstData;

        private Option __selectedRegion;
        public Option SelectedRegion {
            get {
                return __selectedRegion;
            }
            set {
                Set(() => SelectedRegion, ref __selectedRegion, value);
                if (BookingTourResultData != null) {
                    BookingTourResultData.wRegion = value != null ? value.Key : string.Empty;
                }
            }
        }

        private Option __selectedSupplier;
        public Option SelectedSupplier {
            get {
                return __selectedSupplier;
            }
            set {
                Set(() => SelectedSupplier, ref __selectedSupplier, value);
                if (BookingTourResultData != null) {
                    if (value != null) { BookingTourResultData.wTravelAgencyRid = long.Parse(value.Key); }
                }
            }
        }

        private string __addionalExpInProgressMsg;
        public string AddionalExpInProgressMsg {
            get { return __addionalExpInProgressMsg; }
            set {
                Set(() => AddionalExpInProgressMsg, ref __addionalExpInProgressMsg, value);
                IsDisplayAddionalExpenseMsg = string.IsNullOrWhiteSpace(value) ? false : true;
            }
        }

        private string __paymentMethod;
        public string PaymentMethod {
            get { return __paymentMethod; }
            set {
                Set(() => PaymentMethod, ref __paymentMethod, value);
                switch (PaymentMethod) {
                    case "DC": //debit card
                    case "BT": //bank transfer
                    case "CASH":
                    case "AP": //Alipay
                    case "OS": //Oversea
                        BookingTourResultData.wExpenseAmt = 0;
                        break;

                    case "DA": //Debit in account
                    case "ST-CASH": //Sun Travel-Cash
                    case "ST-AP": //Sun Travel-Alipay
                    case "ST-BT": //Sun Travel-Bank Transfer
                    case "ST-CC": //Sun Travel-Credit Card
                        BookingTourResultData.wExpenseAmt = BookingTourResultData.wTotalAmt;
                        break;

                    case "GC": //Gifts from company
                        BookingTourResultData.wExpenseAmt = BookingTourResultData.wTotalAmt;
                        break;

                    default:
                        BookingTourResultData.wExpenseAmt = 0;
                        break;
                }
                if (PaymentMethod == "GC") {
                    IsVisPaymentMethod_GC = Visibility.Visible;
                    IsVisPaymentMethod_DC = Visibility.Collapsed;
                } else if (PaymentMethod == "DC") {
                    IsVisPaymentMethod_DC = Visibility.Visible;
                    IsVisPaymentMethod_GC = Visibility.Collapsed;
                } else {
                    IsVisPaymentMethod_GC = Visibility.Collapsed;
                    IsVisPaymentMethod_DC = Visibility.Collapsed;
                    SelectedGiftReasonCd = "";
                }
            }
        }

        private string __receiptNo;
        public string ReceiptNo {
            get { return __receiptNo; }
            set {
                Set(() => ReceiptNo, ref __receiptNo, value);
            }
        }

        private string __selectedGiftReasonCd = "";
        public string SelectedGiftReasonCd {
            get { return this.__selectedGiftReasonCd; }
            set {
                Set(() => SelectedGiftReasonCd, ref __selectedGiftReasonCd, value);
            }
        }

        private string _statusName;
        public string StatusName {
            get { return this._statusName; }
            set {
                Set(() => StatusName, ref _statusName, value);
                //LockUnLockFields(TourGuideStatus);
            }
        }

        private string _tourGuidestatus;
        public string TourGuideStatus {
            get { return this._tourGuidestatus; }
            set {
                Set(() => TourGuideStatus, ref _tourGuidestatus, value);
            }
        }
        private string _supplierName;
        public string SupplierName {
            get { return this._supplierName; }
            set {
                Set(() => SupplierName, ref _supplierName, value);
            }
        }
        private string _regionName;
        public string RegionName {
            get { return this._regionName; }
            set {
                Set(() => RegionName, ref _regionName, value);
            }
        }

        private UcAdditionalExpensesLstViewModel __ucAdditionalExpensesLstVM;
        public UcAdditionalExpensesLstViewModel ucAdditionalExpensesLstVM {
            get {
                if (__ucAdditionalExpensesLstVM == null) {
                    __ucAdditionalExpensesLstVM = new UcAdditionalExpensesLstViewModel();
                    __ucAdditionalExpensesLstVM.PropertyChanged += __ucAdditionalExpensesLstVM_PropertyChanged;
                    __ucAdditionalExpensesLstVM.wOtherExpText = Lang.wAddExp;
                    if (__ucAdditionalExpensesLstVM.AddAdditonalExpensesCmd == null) {
                        __ucAdditionalExpensesLstVM.AddAdditonalExpensesCmd = new RelayCommand(() => AdditionalDetailsCmd());
                    }

                    if (__ucAdditionalExpensesLstVM.EditAdditionalExpCmd == null) {
                        __ucAdditionalExpensesLstVM.EditAdditionalExpCmd = new RelayCommand<object>((param) => EditAdditonalExpenseDetails(param));
                    }

                    if (__ucAdditionalExpensesLstVM.DeleteAdditionalExpCmd == null) {
                        __ucAdditionalExpensesLstVM.DeleteAdditionalExpCmd = new RelayCommand<object>((param) => DeleteAdditonalExpenseDetails(param));
                    }
                }
                return __ucAdditionalExpensesLstVM;
            }
            set {
                Set(() => ucAdditionalExpensesLstVM, ref __ucAdditionalExpensesLstVM, value);
            }
        }

        private UcBookingRelatedExpTranLstViewModel __ucBookingRelatedExpTranLstVM;
        public UcBookingRelatedExpTranLstViewModel UcBookingRelatedExpTranVM {
            get {
                //Load when using control
                if (__ucBookingRelatedExpTranLstVM == null) {
                    __ucBookingRelatedExpTranLstVM = new UcBookingRelatedExpTranLstViewModel();
                    __ucBookingRelatedExpTranLstVM.PropertyChanged += __ucBookingRelatedExpTranLstVM_PropertyChanged;
                }
                return __ucBookingRelatedExpTranLstVM;
            }
        }

        private UcCashTransferViewModel __ucCashTransferVM;
        public UcCashTransferViewModel UcCashTransferVM {
            get {
                //Load when using control
                if (__ucCashTransferVM == null) {
                    __ucCashTransferVM = new UcCashTransferViewModel();
                    __ucCashTransferVM.PropertyChanged += __ucCashTransferVM_PropertyChanged;

                    if (__ucCashTransferVM.AddCashTransferCmd == null) {
                        __ucCashTransferVM.AddCashTransferCmd = new RelayCommand(() => AddCashTransfer());
                    }

                    if (__ucCashTransferVM.EditCashTransferCmd == null) {
                        __ucCashTransferVM.EditCashTransferCmd = new RelayCommand<object>((param) => EditCashTransfer(param));
                    }
                }

                return __ucCashTransferVM;
            }
        }

        private UcDateViewModel __ucEndDateVM;
        public UcDateViewModel UcEndDateVM {
            get {
                //Load when using control
                if (__ucEndDateVM == null) {
                    __ucEndDateVM = new UcDateViewModel();
                    __ucEndDateVM.CanShowDefaultTime = true;
                    __ucEndDateVM.IsShowDate = true;
                    __ucEndDateVM.IsShowTime = true;
                    __ucEndDateVM.IsShowYear = false;
                    __ucEndDateVM.IsShowYearMth = false;
                    __ucEndDateVM.IsShowDateText = false;
                    __ucEndDateVM.PropertyChanged += __ucEndDateVM_PropertyChanged;
                }
                return __ucEndDateVM;
            }
        }

        private UcDateViewModel __ucStartDateVM;
        public UcDateViewModel UcStartDateVM {
            get {
                //Load when using control
                if (__ucStartDateVM == null) {
                    __ucStartDateVM = new UcDateViewModel();
                    __ucStartDateVM.CanShowDefaultTime = true;
                    __ucStartDateVM.IsShowDate = true;
                    __ucStartDateVM.IsShowTime = true;
                    __ucStartDateVM.IsShowYear = false;
                    __ucStartDateVM.IsShowYearMth = false;
                    __ucStartDateVM.IsShowDateText = false;
                    __ucStartDateVM.PropertyChanged += __ucStartDateVM_PropertyChanged;
                }
                return __ucStartDateVM;
            }
        }

        private UcDocumentLstViewModel __ucDocumentLstViewModel;
        public UcDocumentLstViewModel UcDocumentLstViewModel {
            get {
                if (__ucDocumentLstViewModel == null) {
                    __ucDocumentLstViewModel = new UcDocumentLstViewModel();
                    __ucDocumentLstViewModel.PropertyChanged += __ucDocumentLstViewModel_PropertyChanged;
                }
                return __ucDocumentLstViewModel;
            }
        }

        private UcStrCounterAndAccountViewModel __ucStrCounterAndAccountVM;
        public UcStrCounterAndAccountViewModel UcStrCounterAndAccountVM {
            get {
                //Load when using control
                if (__ucStrCounterAndAccountVM == null) {
                    __ucStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Visible, false, false);
                    __ucStrCounterAndAccountVM.PropertyChanged += __ucStrCounterAndAccountVM_PropertyChanged;
                    __ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged += __ucStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                }
                return __ucStrCounterAndAccountVM;
            }
            set {
                if (__ucStrCounterAndAccountVM != null)
                    __ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged -= __ucStrCounterAndAccountVM_UcAgentVM_PropertyChanged;

                Set(() => UcStrCounterAndAccountVM, ref __ucStrCounterAndAccountVM, value);

                if (__ucStrCounterAndAccountVM != null)
                    __ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged += __ucStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
            }
        }

        //UC TaskSheetLst
        private UcTaskSheetLstViewModel __ucTaskSheetLstViewModel;
        public UcTaskSheetLstViewModel UcTaskSheetLstViewModel {
            get {
                if (__ucTaskSheetLstViewModel == null) {
                    __ucTaskSheetLstViewModel = new UcTaskSheetLstViewModel();
                    __ucTaskSheetLstViewModel.PropertyChanged += __ucTaskSheetLstViewModel_PropertyChanged;
                }

                return __ucTaskSheetLstViewModel;
            }
        }

        private UcTravelPackageViewModel __ucTravelPackageVM;
        public UcTravelPackageViewModel UcTravelPackageVM {
            get {
                if (__ucTravelPackageVM == null) {
                    __ucTravelPackageVM = new UcTravelPackageViewModel();
                    __ucTravelPackageVM.PropertyChanged += __ucTravelPackageVM_PropertyChanged;
                }
                return __ucTravelPackageVM;
            }
            set {
                Set(() => UcTravelPackageVM, ref __ucTravelPackageVM, value);
            }
        }

        private Visibility __IsVisAddMode;
        public Visibility IsVisAddMode {
            get { return __IsVisAddMode; }
            set {
                Set(() => IsVisAddMode, ref __IsVisAddMode, value);
            }
        }

        private Visibility __isVisPaymentMethod_DC = Visibility.Collapsed;
        public Visibility IsVisPaymentMethod_DC {
            get { return __isVisPaymentMethod_DC; }
            set { Set(() => IsVisPaymentMethod_DC, ref __isVisPaymentMethod_DC, value); }
        }

        private Visibility _isShowCopy;
        public Visibility IsShowCopy {
            get { return _isShowCopy; }
            set { Set(() => IsShowCopy, ref _isShowCopy, value); }
        }

        private Visibility _isVisPaymentMethod_GC = Visibility.Hidden;
        public Visibility IsVisPaymentMethod_GC {
            get { return _isVisPaymentMethod_GC; }
            set { Set(() => IsVisPaymentMethod_GC, ref _isVisPaymentMethod_GC, value); }
        }

        public UcDebitDateViewModel __uCDebitDateVM;
        public UcDebitDateViewModel UCDebitDateVM {
            get {
                //Load when using control
                if (__uCDebitDateVM == null) {
                    __uCDebitDateVM = new UcDebitDateViewModel();
                    __uCDebitDateVM.PropertyChanged += __uCDebitDateVM_PropertyChanged;
                }
                return __uCDebitDateVM;
            }
            set {
                Set(() => UCDebitDateVM, ref __uCDebitDateVM, value);
            }
        }
        #endregion PROPERTY

        #region CONSTRUCTOR
        public TourGuideDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
            __oldBookingTourResult = new GetBookingTourGuideResult();
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        protected override long? BookingRefRid => this.BookingTourResultData?.wBookingRid;

        protected override GetBookingReceiptRt GetBookingReceiptRt() {
            return new GetBookingReceiptRt {
                FunctionCd = this.FunctionCd,
                CustomerName = this.UcStrCounterAndAccountVM.wOwnerName,
                CustomerPhone = this.UcStrCounterAndAccountVM.wOwnerAuthTelephone,
                CreateUsrName = this.BookingTourResultData.wCreatedByCName,
                ReceitNo = this.BookingTourResultData.wRefNo, //發票單號為eBooking.wRefNo
                CurrencyType = this.BookingTourResultData.wCurrCode,
                PayMethod = this.PaymentMethodLst.FirstOrDefault(item => item.Key == this.PaymentMethod)?.Title?.Replace($"{this.PaymentMethod} - ", ""),
                Bookings = new BookingRt[] {
                    new BookingRt {
                        BookingRid = this.BookingRefRid,
                        BookingRefNo = this.BookingTourResultData.wRefNo,
                        BookingType = Lang.wBookingTour,
                        UnitPrice = this.TotalAmount,
                        Quantity = 1,
                        DebitDate = this.UCDebitDateVM.wDebitDate,
                        Contents = new BookingTourGuideInfo[] {
                            new BookingTourGuideInfo {
                                Region = this.SelectedRegion?.Title.Replace($"{this.SelectedRegion.Key} - ", "") + Lang.wIsTourGuide,
                                DateTime = this.BookingTourResultData.wStartDt
                            }
                        }
                    }
                }
            };
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                if (__oldBookingTourResult != null) {
                    if (__oldBookingTourResult.wOrderNo != BookingTourResultData.wOrderNo ||
                        __oldBookingTourResult.wLang != BookingTourResultData.wLang ||
                        __oldBookingTourResult.wStartDt != BookingTourResultData.wStartDt ||
                        __oldBookingTourResult.wPeriod != BookingTourResultData.wPeriod ||
                        __oldBookingTourResult.wEndtDt != BookingTourResultData.wEndtDt ||
                        __oldBookingTourResult.wCost != BookingTourResultData.wCost ||
                        __oldBookingTourResult.wRemark != BookingTourResultData.wRemark ||
                        __oldBookingTourResult.wIsUseBlackCard != BookingTourResultData.wIsUseBlackCard) {
                        IsDirty = true;
                    }
                }
            }
            if (!IsDirty) IsDirty = CompareVoucherChanges();
            return base.Before_CloseCommand();
        }

        public override bool Before_SaveCommand() {
            if (!BeforeSaveBookingResult()) {
                return false;
            } else if (!BeforeSaveBookingTourResult()) {
                return false;
            } else if (!BeforeSaveVoucherResult()) {
                return false;
            }

            IsDirty = true;
            ShowAddionalExpInProgressMsg(true);
            return base.Before_SaveCommand();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            IsAdditionalExpCancel = false;
            if (pRtn != null) {
                if (string.Equals(pFunctionCd, "VOUCHERLST") && ((string.IsNullOrEmpty(pRtn.bFunctionCd)) || (!pRtn.bFunctionCd.ToLower().Equals("additionalexpensedtl")))) {
                    AddVoucherLstData(pRtn);
                    IsDirty = true;
                }
                if (pRtnType == PopupResultType.Cancel && string.Equals(pFunctionCd, "ADDITIONALEXPENSEDTL")) {
                    IsAdditionalExpCancel = true;
                }
            }

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        public async override void Preload() {
            //Convert GetBookingTourGuide_MasterResult to GetBookingTourGuideResult, which come from worklog
            if (ParamIn.bActionType == ActionType.UPDATE && ParamIn.bPageActionType?.Equals("WorkLogLst") == true)
                ParamIn.bData = Utils.CopyTo<object, GetBookingTourGuideResult>(ParamIn.bData);

            //工作日誌、不達標【相關訂務】
            if (ParamIn.bActionType == ActionType.UPDATE && new[] { "TaskSheetDtl", "UnqualifiedDtl" }.Contains(ParamIn.bPageActionType?.ToString())) {
                ParamIn.bData = null;
                var result = await Task.Factory.StartNew(() => this.__repository.GetBookingTourGuide(new GetBookingTourGuideRt {
                    pBookingRid = ParamIn.bRowID,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                }));
                if (result.msg == "OK") {
                    if (result.wLst?.Any() == true) {
                        ParamIn.bData = result.wLst.FirstOrDefault();
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, result.msg);
                }

                //No Record, close the detail window
                if (ParamIn.bData == null) {
                    base.PopupClose();
                    return;
                }
            }

            //UcStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Visible, false, false);
            UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
            UcStrCounterAndAccountVM.IsUpdate = false;
            UcStrCounterAndAccountVM.LoadData(false);
            UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

            UcStrCounterAndAccountVM.IsUpdate = false;
            List<Task> _taskList = new List<Task>();
            _taskList.Add(Task.Factory.StartNew(() => LoadData()));
            Set_CommandEnable(CommandLst.AddCommand, false);
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.PrintCommand, false);
            Set_CommandEnable(CommandLst.SMSCommand, false);
            Set_CommandEnable(CommandLst.PreviewCommand, false);
            Set_CommandEnable(CommandLst.SpecialCommand, false);
            Set_CommandEnable(CommandLst.ExportCommand, false);
            Set_CommandEnable(CommandLst.ApproveCommand, false);
            Set_CommandEnable(CommandLst.SavePrintCommand, false);
            Set_CommandEnable(CommandLst.SearchCommand, false);

            BookingResultData = new GetBookingResult();
            BookingTourResultData = new GetBookingTourGuideResult();
            RemoveVoucherLstData = new ObservableCollection<SeteVoucherResult>();
            IsVisAddMode = Visibility.Collapsed;
            IsShowCopy = Visibility.Hidden;
            TotalAmount = 0;
            if (ParamIn.bPageActionType != null && ParamIn.bPageActionType.Equals("TourGuideTravelPackage")) {
                if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                    UcStartDateVM.wDate = RollsMary.Share.Utils.Now;
                    UcStartDateVM.wTime = RollsMary.Share.Utils.Now;
                    UcEndDateVM.wDate = RollsMary.Share.Utils.Now;
                    UcEndDateVM.wTime = RollsMary.Share.Utils.Now;
                    EnableTourGuideFieldsForTravelPkg();
                    if (ParamIn != null && ParamIn.bData != null) {
                        PaymentMethod = "TP";
                        //BookingTourResultData.wCurrCode = SysInfo.mServiceCounter.Where(x => x.RowID == LoginInfo.wServiceCounterRid).Select(y => y.wCurrCode).FirstOrDefault();
                        //if (BookingTourResultData.wCurrCode == null) {
                        BookingTourResultData.wCurrCode = "HKD";
                        //}
                        ActionBookingTravelPkgResultData = (ParamIn.bData as ActionBookingTravelPackageRt);
                        if (ActionBookingTravelPkgResultData != null) {
                            UcTravelPackageVM.wTravePkgRid = ActionBookingTravelPkgResultData.pBookingTravelPackageResult.RowID.ToString();
                            BookingResultData.wTravePkgRid = ActionBookingTravelPkgResultData.pBookingTravelPackageResult.RowID;
                            await LoadBookingDetailsByTravelPackage(ActionBookingTravelPkgResultData);
                        }
                        BookingTourResultData.wBookingStatus = "P";
                        BookingTourResultData.wStartDt = RollsMary.Share.Utils.Now;
                        BookingTourResultData.wEndtDt = RollsMary.Share.Utils.Now.AddDays(1);
                        KeepOldValues();
                    }
                } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    if (LoginInfo.RoleFunctionList.Where(q => q.wFunctionCd == FunctionCd && q.wActionType == "COPY" && q.wActionType != "MENU").Any()) {
                        IsShowCopy = Visibility.Visible;
                    }
                    EnableTourGuideFieldsForTravelPkg();

                    GetBookingTourDetailsByPackageIdResultData = (ParamIn.bData as GetBookingTourDetailsByPackageIdResult);

                    if (GetBookingTourDetailsByPackageIdResultData != null) {
                        BookingResultData.wTravePkgRid = GetBookingTourDetailsByPackageIdResultData.wTravePkgRid;
                        LoadBookingDetailsByTravelPackage(GetBookingTourDetailsByPackageIdResultData);
                        LoadTourGuideBookingDetailsByTravelPkg(GetBookingTourDetailsByPackageIdResultData);

                        _taskList.Add(Task.Factory.StartNew(() => LoadOtherDataByTravelPkg(GetBookingTourDetailsByPackageIdResultData)));
                        if (!string.IsNullOrEmpty(GetBookingTourDetailsByPackageIdResultData.wBookingStatus)) {
                            BookingTourResultData.wBookingStatus = GetBookingTourDetailsByPackageIdResultData.wBookingStatus;
                        }

                        if (BookingTourResultData.wBookingRid > 0) {
                            #region Booking Related Expenses Transaction
                            UcBookingRelatedExpTranVM.BookingRid = BookingTourResultData.wBookingRid;
                            UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                            UcBookingRelatedExpTranVM.Status = 'A';
                            UcBookingRelatedExpTranVM.LoadData();
                            #endregion Booking Related Expenses Transaction

                            UcCashTransferVM.BookingRid = BookingTourResultData.wBookingRid;
                            await UcCashTransferVM.LoadData();
                        }

                        _taskList.Add(Task.Factory.StartNew(() => LoadPassengerInfo()));
                        BookingTourResultData.wStartDt = RollsMary.Share.Utils.Now;
                        BookingTourResultData.wEndtDt = RollsMary.Share.Utils.Now;

                        //如果該條record是昨天createb，按金 = 0 ,訂單 = 處理中，按金日期= 昨天的日期，但今天再開的時候，就要自動update至今天的日期
                        if (BookingResultData?.wDepositAmt == 0 && GetBookingTourDetailsByPackageIdResultData?.wBookingStatus == "P") {
                            BookingResultData.wDepositDebitDt = DateTime.Now.Date;
                            UcStrCounterAndAccountVM.wDepositDebitDate = DateTime.Now.Date;
                        }

                    }
                    KeepOldValues();
                }
            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                UcStartDateVM.wDate = RollsMary.Share.Utils.Now;
                UcStartDateVM.wTime = RollsMary.Share.Utils.Now;
                UcEndDateVM.wDate = RollsMary.Share.Utils.Now;
                UcEndDateVM.wTime = RollsMary.Share.Utils.Now;
                UcStrCounterAndAccountVM.IsEnable = true;
                UCDebitDateVM.IsEnable = true;
                //BookingTourResultData.wCurrCode = SysInfo.mServiceCounter.Where(x => x.RowID == LoginInfo.wServiceCounterRid).Select(y => y.wCurrCode).FirstOrDefault();
                //if (BookingTourResultData.wCurrCode == null) {
                BookingTourResultData.wCurrCode = "HKD";
                //}
                BookingTourResultData.wBookingStatus = "P";
                PaymentMethod = "DA";
                UCDebitDateVM.wExpenseDateTime = RollsMary.Share.Utils.Now;
                KeepOldValues();
                UcStrCounterAndAccountVM.SetOldObject();
                ActionBookingTravelPkgResultData = (ParamIn.bData as ActionBookingTravelPackageRt);
                BookingTourResultData.wStartDt = RollsMary.Share.Utils.Now;
                BookingTourResultData.wEndtDt = RollsMary.Share.Utils.Now;
            } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                //暂时隐藏
                if (LoginInfo.RoleFunctionList.Where(q => q.wFunctionCd == FunctionCd && q.wActionType == "COPY" && q.wActionType != "MENU").Any()) {
                    IsShowCopy = Visibility.Visible;
                }
                GetBookingTourGuideRp _trp = __repository.GetBookingTourGuide(new GetBookingTourGuideRt() { pBookingRid = ParamIn.bRowID, bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                if (_trp.msg.Equals("OK") && _trp.wRecordCount > 0) {
                    ParamIn.bData = _trp.wLst.FirstOrDefault();
                }
                GetBookingTourGuideResult _result = (ParamIn.bData as GetBookingTourGuideResult);
                GetDocumentByRefTableRt.pRefRID = _result.wBookingRid;
                GetDocumentByRefTableRt.pRefTable = "eBooking";
                #region Booking Related Expenses Transaction
                UcBookingRelatedExpTranVM.BookingRid = _result.wBookingRid;
                UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                UcBookingRelatedExpTranVM.Status = 'A';
                UcBookingRelatedExpTranVM.LoadData();
                #endregion Booking Related Expenses Transaction
                UcCashTransferVM.BookingRid = _result.wBookingRid;
                await UcCashTransferVM.LoadData();
                BookingTourResultData.RowID = _result.RowID;
                BookingTourResultData.wBookingRid = _result.wBookingRid;
                BookingTourResultData.wBookingStatus = _result.wBookingStatus;

                IsBusy = true;
                try {
                    GetBookingRp _rp = __repository.GetBooking(new GetBookingRt() { pBookingId = BookingTourResultData.wBookingRid, bIp = LoginInfo.wCurrentIp });
                    if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {
                        BookingResultData = _rp.wLst.FirstOrDefault();

                        //如果該條record是昨天createb，按金 = 0 ,訂單 = 處理中，按金日期= 昨天的日期，但今天再開的時候，就要自動update至今天的日期
                        if (BookingResultData?.wDepositAmt == 0 && BookingTourResultData?.wBookingStatus == "P") {
                            BookingResultData.wDepositDebitDt = DateTime.Now.Date;
                        }

                        await LoadBookingDetailData();
                        LoadBookingTourData();
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } finally {
                    IsBusy = false;
                }

                _taskList.Add(Task.Factory.StartNew(() => LoadPassengerInfo()));
                _taskList.Add(Task.Factory.StartNew(() => LoadVoucher(BookingTourResultData.wBookingRid)));

                // Load Additional Expenses and UC TaskSheetLst
                if (_result != null && _result.wBookingRid > 0) {
                    _taskList.Add(Task.Factory.StartNew(() => LoadAdditionalExpenseDetails(_result.wBookingRid)));
                    IsVisAddMode = Visibility.Visible;
                    TaskSheetLstRt.pRelatedRid = _result.wBookingRid;
                    TaskSheetLstRt.pRelatedType = "eBooking";
                }
            } else if (ParamIn.bActionType.Equals(ActionType.COPY)) {
                ActionBookingTourRt actionBooking = ParamIn.bData as ActionBookingTourRt;
                GetBookingResult tempResult = new GetBookingResult();
                RollsMary.Share.Utils.CopyClassProperties(actionBooking.pBookingResult, ref tempResult);
                BookingResultData = tempResult;
                ParamIn.bData = actionBooking.pBookingTourResult;

                await LoadBookingDetailData();
                LoadBookingTourData();

                UcStrCounterAndAccountVM.IsEnable = true;
                UCDebitDateVM.IsEnable = true;
                UCDebitDateVM.wDebitDate = RollsMary.Share.Utils.Now;
                UCDebitDateVM.wExpenseDateTime = RollsMary.Share.Utils.Now;
                UCDebitDateVM.UcUpdatedbyVM.IsShow = false;
                KeepOldValues();
                UcStrCounterAndAccountVM.SetOldObject();

                ParamIn.bActionType = ActionType.INSERT;
            }
            Set_ViewModel();
            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
               (string.Equals(this.BookingStatus, "P", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(this.BookingStatus, "A", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(this.BookingStatus, "I", StringComparison.OrdinalIgnoreCase)));

            if (ParamIn != null) {
                this.PageActionType = ParamIn.bActionType;

                if (UcStrCounterAndAccountVM != null)
                    UcStrCounterAndAccountVM.PageActionType = this.PageActionType;
            }

            Task.WaitAll(_taskList.ToArray());
            if (PaymentMethod == "DC" && UcCashTransferVM != null && UcCashTransferVM.CashTransferLst_UserControlData != null && UcCashTransferVM.CashTransferLst_UserControlData.Count > 0)
                IsPaymentMethod_DC = false;
            UcStrCounterAndAccountVM.IsInitState = false;
            //IsInitState = false;
            __originalBookingStatus = BookingTourResultData.wBookingStatus;
            base.Preload();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                case "ADDITIONALEXPENSESLST":
                    OnDeleteAdditionalExpenseData(pParam.bData as AdditionalExpensesDetails);
                    break;

                case "BOOKINGCHECKINPASSENGERLST":
                    OnDeletePassengerInfoData(pParam.bData as GetPassengerDetailsByBookingId_BookingResult);
                    break;

                case "VOUCHERLST":
                    OnDeleteVoucherData(pParam.bData as SeteVoucherResult);
                    break;
            }
        }

        public override void Run_CancelCommand() {
            TourGuideStatus = "CL";
            UCDebitDateVM.Status = TourGuideStatus;
            UCDebitDateVM.IsEnable = true;
            UCDebitDateVM.IsDebitDateEnable = false;
            UCDebitDateVM.IsExpenseDateEnable = true;
            UCDebitDateVM.IsCancelVisible = true;
            UCDebitDateVM.wCancelDate = DateTime.Now.Date;
            UCDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
            UCDebitDateVM.IsCancelReasonEnable = true;
            BookingTourResultData.wBookingStatus = TourGuideStatus;
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            StatusName = StatusLst.Find(x => x.Key == TourGuideStatus).Title;

            //if (BookingTourResultData != null)
            //    LockUnLockFields(BookingTourResultData.wBookingStatus);
            UCDebitDateVM.IsCancelDebitVisible = false;
            UCDebitDateVM.IsCancelVisible = true;

            base.Run_CancelCommand();
        }

        public override void Run_ConfirmPaymentCommand() {
            string tempBookingStatus = BookingTourResultData.wBookingStatus;
            BookingTourResultData.wBookingStatus = "C";

            //取消按金金額
            UcStrCounterAndAccountVM.wDepositAmt = 0;

            if (!BeforeSaveBookingResult()) {
                BookingTourResultData.wBookingStatus = tempBookingStatus;
                return;
            } else if (!BeforeSaveBookingTourResult()) {
                BookingTourResultData.wBookingStatus = tempBookingStatus;
                return;
            } else if (!BeforeSaveVoucherResult()) {
                BookingTourResultData.wBookingStatus = tempBookingStatus;
                return;
            }
            TourGuideStatus = "C";
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            BookingTourResultData.wBookingStatus = TourGuideStatus;
            StatusName = StatusLst.Find(x => x.Key == TourGuideStatus).Title;

            //if (BookingTourResultData != null)
            //    LockUnLockFields(BookingTourResultData.wBookingStatus);
            UCDebitDateVM.IsOtherReasonVisible = false;
            UCDebitDateVM.IsCancelVisible = false;

            base.Run_ConfirmPaymentCommand();
        }

        public override async void Run_DelCommand() {
            this.IsBusy = true;
            try {
                GetBookingTourGuideResult result = __oldBookingTourResult;
                ActionBookingTourRt _rt = new ActionBookingTourRt();
                ActionTourBookingResultData = new ActionBookingTourRt();
                ActionTourBookingResultData.pBookingTourResult = new GetBookingTourGuideResult();
                ActionTourBookingResultData.pAdditionalExpenses = new List<AdditionalExpensesResult>().ToArray();
                ActionTourBookingResultData.pVoucherResult = new List<SeteVoucherResult>().ToArray();
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();

                SetBookingTourgDetails(result);
                LoadVoucher(result.wBookingRid);
                if (VoucherLstData != null && VoucherLstData.Count > 0) {
                    ActionTourBookingResultData.pVoucherResult = VoucherLstData.ToArray();
                }

                ActionTourBookingResultData.pBookingResult = new SetBookingResult();
                ActionTourBookingResultData.pBookingResult.RowID = result.wBookingRid;
                //ActionTourBookingResultData.pBookingResult.wUpdBy = LoginInfo.wUserRid.GetValueOrDefault();
                ActionTourBookingResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionTourBookingResultData.pBookingResult.wCancelBy = LoginInfo.wUserRid.GetValueOrDefault();

                _rt = ActionTourBookingResultData;
                _rt.bActionType = 'D';
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;

                ActionBookingTourRp _rp = await Task.Factory.StartNew(() => __repository.ActionBookingTour(_rt, ActionType.DELETE));
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Tour Delete", ex.Message));
            } finally {
                this.IsBusy = false;
            }
            base.Run_DelCommand();
            base.Run_CloseCommand();
        }

        public override void Run_RefundCommand() {
            TourGuideStatus = "RF";
            UCDebitDateVM.Status = TourGuideStatus;
            UCDebitDateVM.IsDebitDateEnable = false;
            UCDebitDateVM.IsExpenseDateEnable = true;
            UCDebitDateVM.IsCancelVisible = true;
            UCDebitDateVM.wCancelDate = DateTime.Now.Date;
            UCDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
            UCDebitDateVM.IsCancelReasonEnable = true;
            UCDebitDateVM.IsCancelDebitVisible = true;

            BookingTourResultData.wBookingStatus = TourGuideStatus;
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            StatusName = StatusLst.Find(x => x.Key == TourGuideStatus).Title;

            //if (BookingTourResultData != null)
            //    LockUnLockFields(BookingTourResultData.wBookingStatus);

            base.Run_RefundCommand();
        }

        public override void Run_ResetCommand() {
            base.Run_ResetCommand();
        }

        public override void Run_SaveCommand() {
            try {
                SaveBookingResults();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Tour Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            Set_ViewModel();
            IsDirty = false;
            base.Run_SaveCommand();
        }

        public override void Run_UnqualifiedCommand() {
            if (this.BookingTourResultData?.wBookingRid > 0) {
                var _result = new GetUnqualifiedResult {
                    wAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount,
                    wBookingRid = this.BookingTourResultData.wBookingRid,
                    wBookingType = "eBooking"
                };
                ModelBase _param = new ModelBase() { bData = _result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.TOURGUIDEDTL };
                CreatePopup(typeof(UnqualifiedDtlView), "", _param, true, ActionType.INSERT, true, false);

                if (_param.bRefNo == "UNQUILIFED" && _param.bRowID > 0) {
                    BookingTourResultData.wUnqualifiedRid = _param.bRowID;
                    Set_CommandEnable(CommandLst.Ext1Command, false);
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                    Set_CommandEnable(CommandLst.Ext3Command, false);
                    TourGuideStatus = "UQ";
                    UCDebitDateVM.Status = TourGuideStatus;
                    UCDebitDateVM.IsDebitDateEnable = false;
                    UCDebitDateVM.IsExpenseDateEnable = true;
                    BookingTourResultData.wBookingStatus = TourGuideStatus;
                    UcStrCounterAndAccountVM.wDepositAmt = 0;
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    StatusName = StatusLst.Find(x => x.Key == TourGuideStatus).Title;

                    //if (BookingTourResultData != null)
                    //    LockUnLockFields(BookingTourResultData.wBookingStatus);
                    UCDebitDateVM.IsOtherReasonVisible = false;
                    UCDebitDateVM.IsCancelVisible = false;
                }
            }
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.TOURGUIDEDTL;
            ModuleTitle = "TOURGUIDEDTL";
            TitleName = Lang.typeTOURGUIDEDETAILS_Core;

            if (BookingTourResultData != null) {
                /*------- Status Management Comman Code Started ----*/
                TypeOfBooking = BookingType.TOURGUIDE;
                BookingStatus = BookingTourResultData.wBookingStatus;
                UpdateActionBarStausButtonHandler();
                /*------- Status Management Comman Code Ended ----*/
            }

            if (BookingTourResultData != null)
                LockUnLockFields(BookingTourResultData.wBookingStatus);
            if (BookingTourResultData != null && BookingTourResultData.wBookingStatus != null
                && BookingTourResultData.wBookingStatus.ToLower().Equals("rf")) {
                UCDebitDateVM.IsEnableCancelDebitDate = false;
            }

            base.Set_ViewModel();
        }
        #endregion OVERRIDE FUNCTIONS

        #region EVENTS
        private void __ucAdditionalExpensesLstVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("ucAdditionalExpensesLstViewModel" + "_" + e.PropertyName);
        }

        private void __ucBookingRelatedExpTranLstVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcBookingRelatedExpTranLstViewModel" + "_" + e.PropertyName);
        }

        private void __ucCashTransferVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcCashTransferViewModel" + "_" + e.PropertyName);
        }

        private void __uCDebitDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDebitDateViewModel" + "_" + e.PropertyName);
        }

        private void __ucDocumentLstViewModel_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDocumentLstViewModel" + "_" + e.PropertyName);
        }

        private void __ucEndDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wDate") {
                if (UcEndDateVM.wDate < UcStartDateVM.wDate) {
                    UcEndDateVM.wDate = UcStartDateVM.wDate;
                    UcEndDateVM.wDateTextChanges = UcStartDateVM.wDate.ToString();
                }
            }
            RaisePropertyChanged("UcDateViewModel" + "_" + e.PropertyName);
        }

        private void __ucStartDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wDate") {
                UcEndDateVM.wDisplayStartDate = UcStartDateVM.wDate;
                if (UcEndDateVM.wDate < UcStartDateVM.wDate) {
                    UcEndDateVM.wDate = UcStartDateVM.wDate;
                }
            }
            RaisePropertyChanged("UcDateViewModel" + "_" + e.PropertyName);
        }

        private void __ucStrCounterAndAccountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcStrCounterAndAccountViewModel" + "_" + e.PropertyName);
        }

        private void __ucStrCounterAndAccountVM_UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    TaskSheetLstRt.pRelateAgentCodeIn = __ucStrCounterAndAccountVM.UcAgentVM.wAgentCodeIn;
                    break;
            }
        }

        private void __ucTaskSheetLstViewModel_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcTaskSheetLstViewModel" + "_" + e.PropertyName);
        }

        private void __ucTravelPackageVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "IsUseTravelPackage":
                    if (BookingTourResultData == null || BookingTourResultData.wBookingStatus == "P") {
                        if (__ucTravelPackageVM.IsUseTravelPackage) {
                            PaymentMethod = "TP";
                            BookingTourResultData.wExpenseAmt = 0;
                        } else {
                            PaymentMethod = "DA";
                        }
                    }
                    break;
            }
            RaisePropertyChanged("UcTravelPackageViewModel" + "_" + e.PropertyName);
        }
        #endregion EVENTS

        #region ASYNC CALLS
        private async Task<AdditionalExpenseServiceCounter> GetAdditionalExpenseServiceCounterDetails(long wBookingRefRid) {
            AdditionalExpenseServiceCounter additionalExpenseServiceCounter = new AdditionalExpenseServiceCounter();

            GetBookingResult AdditionalExpBookingResultData = new GetBookingResult();

            GetBookingRp _rp = __repository.GetBooking(new GetBookingRt() { pBookingId = wBookingRefRid, bIp = LoginInfo.wCurrentIp });
            if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {
                AdditionalExpBookingResultData = _rp.wLst.FirstOrDefault();
            } else {
                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
            }

            if (BookingTourResultData != null) {
                if (!string.IsNullOrEmpty(BookingResultData.wReqAgentCodeIn)) {
                    GetAgentAuthList_ByAgentCodeInForPassengerRp objDetails = await __repository.GetAgentAuthList_ByAgentCodeInForPassengerAsync(new GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = AdditionalExpBookingResultData.wReqAgentCodeIn, pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                    if (objDetails.msg.Equals("OK") && objDetails.wRecordCount > 0 && objDetails.wLst != null && objDetails.wLst.Length > 0) {
                        additionalExpenseServiceCounter.wAgentCode1 = objDetails.wLst[0].wAgentCode;
                        additionalExpenseServiceCounter.wAgentCName1 = objDetails.wLst[0].ChName;
                    }
                }

                if (!string.IsNullOrEmpty(BookingResultData.wDebitAgentCodeIn)) {
                    GetAgentAuthList_ByAgentCodeInForPassengerRp objDetails = await __repository.GetAgentAuthList_ByAgentCodeInForPassengerAsync(new GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = AdditionalExpBookingResultData.wDebitAgentCodeIn, pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                    if (objDetails.msg.Equals("OK") && objDetails.wRecordCount > 0 && objDetails.wLst != null && objDetails.wLst.Length > 0) {
                        additionalExpenseServiceCounter.wAgentCode2 = objDetails.wLst[0].wAgentCode;
                        additionalExpenseServiceCounter.wAgentCName2 = objDetails.wLst[0].ChName;
                        additionalExpenseServiceCounter.wDebitAccountName = objDetails.wLst[0].wCName;
                    }
                }

                if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wClientRequested)) {
                    GetAgentAuthList_ByAgentCodeInForPassengerRp objDetails = await __repository.GetAgentAuthList_ByAgentCodeInForPassengerAsync(new GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = AdditionalExpBookingResultData.wReqCustomerRid.ToString(), pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                    if (objDetails.msg.Equals("OK") && objDetails.wRecordCount > 0 && objDetails.wLst != null && objDetails.wLst.Length > 0) {
                        //UcStrCounterAndAccountVM2.cmbClientText = objDetails.wLst[0].wCName;
                        additionalExpenseServiceCounter.wClientRequestedName = objDetails.wLst[0].wCName;
                    }
                }

                if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitClientAccount)) {
                    GetAgentAuthList_ByAgentCodeInForPassengerRp objDetails = await __repository.GetAgentAuthList_ByAgentCodeInForPassengerAsync(new GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = AdditionalExpBookingResultData.wDebitCustomerRid.ToString(), pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                    if (objDetails.msg.Equals("OK") && objDetails.wRecordCount > 0 && objDetails.wLst != null && objDetails.wLst.Length > 0) {
                        //UcStrCounterAndAccountVM2.cmbDebitClientText = objDetails.wLst[0].wCName;
                        additionalExpenseServiceCounter.wDebitClientAccountName = objDetails.wLst[0].wCName;
                    }
                }

                if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wStaffRequested)) {
                    GetMUsr_ByIdRp objDetails = await __repository.GetMUsr_ByIdAsync(new GetMUsr_ByIdRt() { pRowId = AdditionalExpBookingResultData.wReqUserRid, bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                    if (objDetails.msg.Equals("OK") && objDetails.wRecordCount > 0 && objDetails.wLst != null && objDetails.wLst.Length > 0) {
                        //UcStrCounterAndAccountVM2.cmbStaffReqText = objDetails.wLst[0].wCName;
                        additionalExpenseServiceCounter.wStaffRequestedName = objDetails.wLst[0].wCName;
                    }
                }
                additionalExpenseServiceCounter.wAccountRequested = AdditionalExpBookingResultData.wReqAgentCodeIn;
                additionalExpenseServiceCounter.wDebitStrCounter = AdditionalExpBookingResultData.wDebitCounterRid.ToString();

                additionalExpenseServiceCounter.wAssistantBooker = AdditionalExpBookingResultData.wAsstBooker;
                additionalExpenseServiceCounter.wAssistantBookerPhn = AdditionalExpBookingResultData.wAssBookerTel;

                additionalExpenseServiceCounter.wDebitAccount = AdditionalExpBookingResultData.wDebitAgentCodeIn;
                additionalExpenseServiceCounter.wClientRequested = AdditionalExpBookingResultData.wReqCustomerRid.ToString();
                additionalExpenseServiceCounter.wDebitClientAccount = AdditionalExpBookingResultData.wDebitCustomerRid.ToString();
                additionalExpenseServiceCounter.wDepartmentRequested = AdditionalExpBookingResultData.wReqDepartment;
                additionalExpenseServiceCounter.wReqStrCounter = AdditionalExpBookingResultData.wReqCounterRid.ToString();
                additionalExpenseServiceCounter.wStaffRequested = AdditionalExpBookingResultData.wReqUserRid.ToString();
                additionalExpenseServiceCounter.wDebitDate = RollsMary.Share.Utils.Now;
                additionalExpenseServiceCounter.wEventCodeRid = AdditionalExpBookingResultData.wEventCodeRid;
                additionalExpenseServiceCounter.wTravePkgRid = AdditionalExpBookingResultData.wTravePkgRid;
                additionalExpenseServiceCounter.wDeptFollwedCd = AdditionalExpBookingResultData.wDeptFollwedCd;
                additionalExpenseServiceCounter.wStaffTelephone = AdditionalExpBookingResultData.wStaffTelephone;
                additionalExpenseServiceCounter.wStaffFollwedRid = AdditionalExpBookingResultData.wStaffFollwedRid;
                additionalExpenseServiceCounter.wOwnerAuthTelephone = AdditionalExpBookingResultData.wOwnerAuthTelephone;
                additionalExpenseServiceCounter.wAsstBookerEmail = AdditionalExpBookingResultData.wAsstBookerEmail;
            }
            return additionalExpenseServiceCounter;
        }

        private async void LoadAdditionalExpenseDetails(long wBookingRid) {
            IsBusy = true;
            try {
                if (wBookingRid > 0) {
                    AdditionalExpensesDetails tmpAdditionalExpenseInfo;

                    GetAdditionalExpensesByBookingIdRp _additionalExpenseList = __repository.GetAdditionalExpensesByBookingId(new GetAdditionalExpensesByBookingIdRt() { pwBookingId = wBookingRid, pLangcd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });

                    if (_additionalExpenseList.msg.Equals("OK") && _additionalExpenseList.wRecordCount > 0) {
                        List<AdditionalExpensesDetails> tmpAdditionalExpenseLst = new List<AdditionalExpensesDetails>();
                        if (ucAdditionalExpensesLstVM.AdditionalExpensesList == null) {
                            ucAdditionalExpensesLstVM.AdditionalExpensesList = new List<AdditionalExpensesDetails>();
                        }
                        foreach (GetAdditionalExpensesByBookingIdResult result in _additionalExpenseList.wLst) {
                            tmpAdditionalExpenseInfo = new AdditionalExpensesDetails();

                            tmpAdditionalExpenseInfo.RowID = result.RowID;

                            tmpAdditionalExpenseInfo.wDebitDate = result.wDebitDate; //DateTime.Now;

                            tmpAdditionalExpenseInfo.wDebitServiceCounter = result.wDebitServiceCounter;
                            tmpAdditionalExpenseInfo.wDebitAccount = result.wDebitAccount;
                            tmpAdditionalExpenseInfo.wDebitClient = result.wDebitClient;

                            tmpAdditionalExpenseInfo.PaymentMethodName = result.PaymentMethodName;
                            tmpAdditionalExpenseInfo.wExpenseTypeName = result.wExpenseTypeName;
                            tmpAdditionalExpenseInfo.wExpenseSubtypeName = result.wExpenseSubtypeName;
                            tmpAdditionalExpenseInfo.wStatusName = result.wStatusName;

                            tmpAdditionalExpenseInfo.wTotalAmt = result.wTotalAmt;
                            //tmpAdditionalExpenseInfo.wOrderNo = result.OrderNo;
                            tmpAdditionalExpenseInfo.wOrderNo = result.wOrderNo;
                            tmpAdditionalExpenseInfo.wBookingId = result.wBookingRid;
                            tmpAdditionalExpenseInfo.wIsUseBlackCard = result.wIsUseBlackCard == 'Y' ? 'Y' : 'N';
                            tmpAdditionalExpenseInfo.wCost = result.wCost;
                            tmpAdditionalExpenseInfo.wCrtBy = result.wCrtBy;
                            tmpAdditionalExpenseInfo.wCrtDt = result.wCrtDt;
                            tmpAdditionalExpenseInfo.wCurrcode = result.wCurrcode;
                            tmpAdditionalExpenseInfo.wCurrencyName = result.wCurrencyName;
                            tmpAdditionalExpenseInfo.wExpAmt = result.wExpAmt;
                            tmpAdditionalExpenseInfo.wExpenseSubtype = result.wExpenseSubtype;
                            tmpAdditionalExpenseInfo.wExpenseType = result.wExpenseType;
                            tmpAdditionalExpenseInfo.wPaymentMethod = result.wPaymentMethod;
                            tmpAdditionalExpenseInfo.wReceiptNo = result.wReceiptNo;
                            tmpAdditionalExpenseInfo.wBookingStatus = result.wBookingStatus;
                            tmpAdditionalExpenseInfo.wStatusName = result.wStatusName;
                            tmpAdditionalExpenseInfo.wUpdBy = result.wUpdBy;
                            tmpAdditionalExpenseInfo.wUpdDt = result.wUpdDt;
                            tmpAdditionalExpenseInfo.wRemarks = result.wRemark;
                            tmpAdditionalExpenseInfo.wSeqNo = result.wSeqNo;
                            tmpAdditionalExpenseInfo.wCreatedByCName = result.wCreatedByCName;
                            tmpAdditionalExpenseInfo.wUpdByCName = result.wUpdByCName;
                            tmpAdditionalExpenseInfo.wAgentCode_Display = result.wDebitAccount;
                            tmpAdditionalExpenseInfo.wSpaRid = result.wSpaRid;
                            tmpAdditionalExpenseInfo.wRestaurantRid = result.wRestaurantRid;
                            tmpAdditionalExpenseInfo.wOtherReason = (result.wOtherReason == null ? string.Empty : result.wOtherReason);
                            tmpAdditionalExpenseInfo.wTravelAgencyRid = result.wTravelAgencyRid;
                            if (result.wBookingStatus == "CL" || result.wBookingStatus == "RF") {
                                tmpAdditionalExpenseInfo.wCancelReason = result.wCancelReasonCd;
                                tmpAdditionalExpenseInfo.wCancelDt = result.wCancelDt == null ? DateTime.MinValue : Convert.ToDateTime(result.wCancelDt);
                                tmpAdditionalExpenseInfo.wCancelDebitDt = result.wCancelDebitDt == null ? DateTime.MinValue : Convert.ToDateTime(result.wCancelDebitDt);
                            }

                            tmpAdditionalExpenseInfo.wRefNo = result.wRefNo;
                            tmpAdditionalExpenseInfo.wBookingRefRid = result.wBookingRefRid;
                            if (result.wBookingRefRid > 0) {
                                tmpAdditionalExpenseInfo.pAdditionalExpensesServiceCounter = await GetAdditionalExpenseServiceCounterDetails(result.wBookingRefRid);
                            }

                            tmpAdditionalExpenseInfo.wDebitServiceCounter = UcStrCounterAndAccountVM.SelectedDebitStrCounter.Title;

                            GeteVoucherRp _eVoucherLst = __repository.GeteVoucher(new GeteVoucherRt() { pwBookingRid = tmpAdditionalExpenseInfo.wBookingRefRid, bIp = LoginInfo.wCurrentIp });
                            tmpAdditionalExpenseInfo.pVoucherList = Utils.GetVoucherLst(_eVoucherLst);
                            tmpAdditionalExpenseLst.Add(tmpAdditionalExpenseInfo);
                        }
                        if (tmpAdditionalExpenseLst != null && tmpAdditionalExpenseLst.Count > 0) {
                            ucAdditionalExpensesLstVM.AdditionalExpensesList = tmpAdditionalExpenseLst;
                        }
                    }
                    SetAdditionalFee();
                    ShowAddionalExpInProgressMsg();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Tour Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadBookingDetailsByTravelPackage(GetBookingTourDetailsByPackageIdResult objTravelPackage) {
            IsBusy = true;
            try {
                GetBookingRp _rp = await __repository.GetBookingAsync(new GetBookingRt() { pBookingId = objTravelPackage.wBookingRid, bIp = LoginInfo.wCurrentIp });
                if (!_rp.msg.Equals("OK") || _rp.wRecordCount <= 0) {
                    return;
                }
                BookingResultData = _rp.wLst.FirstOrDefault();
                await LoadBookingDetailData();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Tour Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private async void SaveBookingResults() {
            try {
                ActionBookingTourRt actionBooking = new ActionBookingTourRt() { bIp = LoginInfo.wCurrentIp };
                if (BookingResultData == null)
                    return;
                //获取扣數櫃台的貨幣
                BookingTourResultData.wCurrCode = this.GetDebitCounterCurrrCode(BookingResultData.wDebitCounterRid);
                if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                    BookingTourResultData.wBookingStatus = "P";
                }

                actionBooking.pBookingResult = new CRM.Booking.BookingService.SetBookingResult() {
                    RowID = BookingResultData.RowID,
                    wBookingType = BookingResultData.wBookingType,
                    wRefNo = BookingResultData.wRefNo,
                    wGUID = Guid.NewGuid(),
                    wReqCounterRid = BookingResultData.wReqCounterRid,
                    wDebitCounterRid = BookingResultData.wDebitCounterRid,
                    wReqAgentCodeIn = BookingResultData.wReqAgentCodeIn,
                    wDebitAgentCodeIn = BookingResultData.wDebitAgentCodeIn,
                    wReqCustomerRid = BookingResultData.wReqCustomerRid,
                    wDebitCustomerRid = BookingResultData.wDebitCustomerRid,
                    wReqDepartment = BookingResultData.wReqDepartment,
                    wReqUserRid = BookingResultData.wReqUserRid,
                    wAsstBooker = string.IsNullOrWhiteSpace(BookingResultData.wAsstBooker) ? string.Empty : BookingResultData.wAsstBooker,
                    wAssBookerTel = string.IsNullOrWhiteSpace(BookingResultData.wAssBookerTel) ? string.Empty : BookingResultData.wAssBookerTel,
                    wApprovalAgentCodeIn = BookingResultData.wApprovalAgentCodeIn,
                    wDebitDt = BookingResultData.wDebitDt,
                    wDebitDate = UCDebitDateVM.wDebitDate?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE),
                    wExpDt = BookingResultData.wExpDt,
                    wCancelDt = BookingResultData.wCancelDt,
                    wCancelDate = UCDebitDateVM.wCancelDate?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE),
                    wCancelBy = BookingResultData.wCancelBy,
                    wCancelDebitDt = BookingResultData.wCancelDebitDt,
                    wCancelDebitDate = UCDebitDateVM.wCancelDebitDate?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE),
                    wCancelReasonCd = BookingResultData.wCancelReasonCd,
                    wOtherReason = BookingResultData.wOtherReason == null ? string.Empty : BookingResultData.wOtherReason,
                    //wUpdBy = (long)LoginInfo.wUserRid,
                    wUpdBy = base.UpdateUserRid ?? 0,
                    wUpdDt = RollsMary.Share.Utils.Now,
                    wUseTravelPkg = ((UcTravelPackageVM.IsUseTravelPackage)) ? 'Y' : 'N',
                    wTravePkgRid = (string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) || !UcTravelPackageVM.IsUseTravelPackage) ? 0 : Convert.ToInt64(UcTravelPackageVM.wTravePkgRid),
                    wEventCodeRid = ((UcTravelPackageVM.wEventCodeRid) == 0) ? 0 : UcTravelPackageVM.wEventCodeRid,
                    wDeptFollwedCd = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDeptFollwedCd) ? string.Empty : UcStrCounterAndAccountVM.wDeptFollwedCd,
                    wStaffTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wStaffTelephone) ? string.Empty : UcStrCounterAndAccountVM.wStaffTelephone,
                    wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? UcStrCounterAndAccountVM.wStaffFollwedRid : -1,
                    wAsstBookerEmail = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wAsstBookerEmail) ? string.Empty : UcStrCounterAndAccountVM.wAsstBookerEmail,
                    wOwnerAuthTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wOwnerAuthTelephone) ? string.Empty : UcStrCounterAndAccountVM.wOwnerAuthTelephone,
                    wDepositAmt = BookingResultData.wDepositAmt,
                    wDepositDebitDt = BookingResultData.wDepositDebitDt ?? DateTime.Today,
                    wDepositDebitDate = UcStrCounterAndAccountVM.wDepositDebitDate?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE) ?? DateTime.Today.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE),
                    wGiftReasonCd = SelectedGiftReasonCd,
                    wBookingStatus = BookingTourResultData.wBookingStatus
                };

                actionBooking.pBookingTourResult = LoadBookingTourResult();

                // Set Passengers
                actionBooking.pPassengerDetailsResult = SetPassengerData();
                if (__setPassengerTravelDocList != null && __setPassengerTravelDocList.Count > 0)
                    actionBooking.pSetPassengerTravelDocResult = __setPassengerTravelDocList.ToArray();

                // set Voucher Lst Data
                if (RemoveVoucherLstData != null && RemoveVoucherLstData.Count > 0) {
                    foreach (var _rec in RemoveVoucherLstData) {
                        VoucherLstData.Add(_rec);
                    }
                }
                if (actionBooking.pBookingTourResult.wBookingStatus.Equals("CL") || actionBooking.pBookingTourResult.wBookingStatus.Equals("RF") || actionBooking.pBookingTourResult.wBookingStatus.Equals("UQ")) {
                    if (VoucherLstData != null && VoucherLstData.Count > 0) {
                        VoucherLstData.Select(c => { c.wStatus = "T"; return c; }).ToList();
                    }
                    if (actionBooking.pPassengerDetailsResult != null && actionBooking.pPassengerDetailsResult.Count() > 0) {
                        foreach (SetPassengerDetailsResult _rec in actionBooking.pPassengerDetailsResult) {
                            if (_rec.wStatus == "A") {
                                _rec.wPassengerBookingStatus = "CL";
                            }
                        }
                    }
                }
                if (VoucherLstData != null)
                    actionBooking.pVoucherResult = VoucherLstData.ToArray();

                // set Additional Expenses Lst Data
                if (ucAdditionalExpensesLstVM != null)
                    actionBooking.pAdditionalExpenses = SetAdditionalExpensesList();

                if (string.IsNullOrWhiteSpace(actionBooking.pBookingResult.wOtherReason))
                    actionBooking.pBookingResult.wOtherReason = string.Empty;

                ActionBookingTourRt _rt = new ActionBookingTourRt();
                _rt = actionBooking;
                _rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;
                SetDefualtValue(_rt);
                _rt.pBookingResult.wExpDateTime = _rt.pBookingResult.wExpDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                _rt.pBookingTourResult.wStartDateTime = _rt.pBookingTourResult.wStartDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                _rt.pBookingTourResult.wEndtDateTime = _rt.pBookingTourResult.wEndtDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);

                ActionBookingTourRp _rp = await Task.Factory.StartNew(() => __repository.ActionBookingTour(_rt, ParamIn.bActionType));

                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Details", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    IsInitState = true;
                    if (_rp.wBookingRid > 0) {//For Insert case need to update the bookingid values, while updating it is not required
                        BookingResultData.RowID = _rp.wBookingRid;
                        BookingTourResultData.wBookingRid = _rp.wBookingRid;
                        BookingTourResultData.RowID = _rp.wBookingTourRid;
                        GetDocumentByRefTableRt.pRefRID = _rp.wBookingRid;
                        GetDocumentByRefTableRt.pRefTable = "eBooking";

                        #region Booking Related Expenses Transaction
                        UcBookingRelatedExpTranVM.BookingRid = _rp.wBookingRid;
                        UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                        UcBookingRelatedExpTranVM.Status = 'A';
                        UcBookingRelatedExpTranVM.LoadData();
                        #endregion Booking Related Expenses Transaction
                        UcCashTransferVM.BookingRid = _rp.wBookingRid;
                        await UcCashTransferVM.LoadData();
                        StatusName = StatusLst.Find(x => x.Key == BookingTourResultData.wBookingStatus).Title;
                        IsBusy = true;
                        try {
                            GetBookingRp _bookingDetails = await Task.Factory.StartNew(() => __repository.GetBooking(new GetBookingRt() { pBookingId = BookingTourResultData.wBookingRid, bIp = LoginInfo.wCurrentIp }));
                            if (_bookingDetails.msg.Equals("OK") && _bookingDetails.wRecordCount > 0) {
                                BookingResultData = _bookingDetails.wLst.FirstOrDefault();
                                UCDebitDateVM.Status = BookingTourResultData.wBookingStatus;
                                BookingTourResultData.wRefNo = BookingResultData.wRefNo;
                                await LoadBookingDetailData();
                                PaymentMethod = actionBooking.pBookingTourResult.wPaymentMethod;
                            }
                        } finally {
                            IsBusy = false;
                        }

                        IsVisAddMode = Visibility.Visible;
                        TaskSheetLstRt.pRelatedRid = _rp.wBookingRid;
                        TaskSheetLstRt.pRelatedType = "eBooking";

                        // Send SMS
                        //----------------------------------------------------------
                        if (ParamIn.bActionType != ActionType.INSERT) {
                            if (__originalBookingStatus != actionBooking.pBookingTourResult.wBookingStatus &&
                            (actionBooking.pBookingTourResult.wBookingStatus == "C" || actionBooking.pBookingTourResult.wBookingStatus == "RF")) {
                                string _smsTemplateType = "";
                                if (actionBooking.pBookingTourResult.wBookingStatus == "C")
                                    _smsTemplateType = SMSTemplateType.SMS_CRM_TOURGUIDEBOOKING;
                                else if (actionBooking.pBookingTourResult.wBookingStatus == "RF")
                                    _smsTemplateType = SMSTemplateType.SMS_CRM_TOURGUIDEBOOKING_REFUND;

                                try {
                                    CreatePopup(typeof(Share.View.Popup.PopupCRMSMSPreviewView), "", new ModelBase() {
                                        bPageActionType = _smsTemplateType,
                                        bRowID = actionBooking.pBookingResult.RowID,
                                        bRefNo = "SMS_CRM_TOURGUIDEBOOKING",
                                        bGuid = __nonceGuid
                                    }, true);

                                    __originalBookingStatus = actionBooking.pBookingTourResult.wBookingStatus;
                                } catch (Exception ex) {
                                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), ex.Message));
                                }
                            }
                        }
                        //------------------------------------
                    }
                    LoadAdditionalExpenseDetails(BookingTourResultData.wBookingRid);
                    LoadVoucher(BookingTourResultData.wBookingRid);
                    LoadPassengerInfo();
                    RemoveVoucherLstData.Clear();
                    IsDirty = false;
                    ResetActionBarStatusButton();
                    ParamIn.bActionType = ActionType.UPDATE;
                    KeepOldValues();
                    Set_ViewModel();
                    Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
               (string.Equals(this.BookingStatus, "P", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(this.BookingStatus, "A", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(this.BookingStatus, "I", StringComparison.OrdinalIgnoreCase)));
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                    IsInitState = false;
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Details", ParamIn.bActionType.ToString(), ex.Message));
            }
        }
        #endregion ASYNC CALLS

        #region PRIVATE FUNCTIONS
        private void AddAdditionalExpLstData(object pRtn) {
            List<AdditionalExpensesDetails> tmpGridList = new List<AdditionalExpensesDetails>();
            if (ucAdditionalExpensesLstVM.AdditionalExpensesList != null) {
                tmpGridList = ucAdditionalExpensesLstVM.AdditionalExpensesList;
            }
            ucAdditionalExpensesLstVM.AdditionalExpensesList = null;

            if (AdditionalExpense != null && tmpGridList != null) {
                tmpGridList.Remove(AdditionalExpense);
            }

            AdditionalExpensesModel output = pRtn as AdditionalExpensesModel;
            output.pAdditionalExpensesDetails.pVoucherList = output.pVoucherDetails;
            tmpGridList.Add(output.pAdditionalExpensesDetails);
            ucAdditionalExpensesLstVM.AdditionalExpensesList = tmpGridList;
            SetAdditionalFee();
        }

        private async void AddCashTransfer() {
            if (__oldBookingTourResult.wPaymentMethod == PaymentMethod &&
                UcStrCounterAndAccountVM != null &&
                BookingResultData.RowID > 0 &&
                BookingResultData?.wDebitAgentCodeIn == UcStrCounterAndAccountVM.wDebitAccount &&
                BookingResultData?.wDebitCounterRid == UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>()) {
                GetBookingByCashTransferResult _item = new GetBookingByCashTransferResult() {
                    RowID = BookingResultData.RowID,
                    wDebitAgentCodeIn = BookingResultData.wDebitAgentCodeIn,
                    wDebitCounterRid = UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>()
                };
                ModelBase _param = new ModelBase() { bData = _item, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                CreatePopup(typeof(CashTransferDtlView), "", _param, true, ActionType.UPDATE);
                UcCashTransferVM.BookingRid = BookingResultData.RowID;
                await UcCashTransferVM.LoadData();
                if (UcCashTransferVM != null && UcCashTransferVM.CashTransferLst_UserControlData != null && UcCashTransferVM.CashTransferLst_UserControlData.Count() > 0) {
                    ReceiptNo = string.Join(",", UcCashTransferVM.CashTransferLst_UserControlData.Select(obj => obj.wRefNo));
                    IsPaymentMethod_DC = false;
                }

            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingTourFirst);
            }
        }

        private void AdditionalDetailsCmd() {
            if (BookingTourResultData.RowID <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingTourFirst);
            } else {
                ModelBase _param = new ModelBase() { bData = Utils.SetAdditionalExpensesServiceCounter(UcStrCounterAndAccountVM, UCDebitDateVM, UcTravelPackageVM.wEventCodeRid), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "AdditionalExpenseDetails";
                _param.bRowID = BookingResultData.RowID;
                _param.bMsg = "Tour";
                CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.INSERT, true, false);
                LoadAdditionalExpenseDetails(BookingTourResultData.wBookingRid);
            }
        }

        private void AddPassengerInfo() {
            if (BookingTourResultData.RowID < 1) {
                ShowMessage(DialogType.Information, Lang.Msg_SaveBookingValidationMessage);
                return;
            }
            if (PassengerInfoListData == null)
                PassengerInfoListData = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>();
            __editPassInfo = null;
            UcPassengerInfoModel _passModel = CreatePassengerInfoDetails(null);
            _passModel.wPassengerSeqNo = PassengerInfoListData.Count + 1;
            _passModel.ReqAgentCodeIn = Convert.ToInt64(UcStrCounterAndAccountVM.wAccountRequested);
            ModelBase _param = new ModelBase() { bData = null, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            _param.bPageActionType = ViewModelCode.UCPASSENGERINFO;
            _param.bData = _passModel;
            _param.bMsg = BookingType.TOURGUIDE.ToString();
            _param.bActionType = ActionType.INSERT;
            CreatePopup(typeof(UcPassengerInfoView), string.Empty, _param, true, ActionType.INSERT);
            if (_param.bPageActionType.Equals(ViewModelCode.UCPASSENGERINFO) && _param.bData != null) {
                BindPassengerInfo(_param.bData as UcPassengerInfoModel);
            }
            IsDirty = _param.IsDirty;
        }

        private void AddVoucher() {
            if (BookingResultData.RowID > 0) {
                ModelBase _param = new ModelBase() { bData = Utils.GeTempUsedVoucherNo(VoucherLstData, ucAdditionalExpensesLstVM), bFunctionCd = ViewModelCode.VOUCHERLST };
                CreatePopup(typeof(eVoucherLstView), "", _param, true);
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingTourFirst);
            }
        }

        private void AddVoucherLstData(ModelBase pRtn) {
            //List<GetVoucher_BookingResult> result = pRtn.bData as List<GetVoucher_BookingResult>;
            var result = pRtn.bData as List<GetVoucherResult>;

            if (VoucherLstData == null)
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();
            SeteVoucherResult rt;

            if (result != null && result.Count > 0) {
                foreach (var item in result) {
                    rt = new SeteVoucherResult();
                    rt.wVoucherRid = item.RowID;
                    rt.wVoucherNo = item.wVoucherRefNo.ToString();
                    rt.wVoucherType = item.wVoucherType;
                    rt.wAmount = item.wVoucherValue;
                    rt.wServiceCounterName = item.wCounterCName;
                    rt.wServiceCounterRid = item.wCounterRID;
                    rt.wLineGrp = string.IsNullOrWhiteSpace(item.wCorporateCName) ? string.Empty : item.wCorporateCName;
                    rt.wCurrCode = item.wVoucherCurrCode;
                    rt.wRemark = item.wRemark;
                    rt.wTicketType = item.wVoucherType;
                    rt.wSeqNo = 1;
                    rt.wStatus = "I";
                    rt.wCrtDt = RollsMary.Share.Utils.Now;
                    rt.wCrtBy = base.UpdateUserRid ?? 0;
                    //rt.wUpdBy = (long)LoginInfo.wUserRid;
                    rt.wUpdBy = base.UpdateUserRid ?? 0;
                    rt.wUpdDt = RollsMary.Share.Utils.Now;
                    if (BookingTourResultData != null && BookingTourResultData.wBookingRid > 0) {
                        rt.wBookingRid = BookingTourResultData.wBookingRid;
                    }

                    var q = VoucherLstData.ToList().IndexOf(VoucherLstData.Where(obj => obj.wVoucherRid == item.RowID).FirstOrDefault());
                    if (q > -1) {
                    } else
                        VoucherLstData.Add(rt);
                }
            }
        }

        private bool BeforeSaveBookingResult() {
            if (!ValidateAutoComplete()) return false;
            SetBookingDetailObject();

            if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDebitStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingTour, " " + Lang.wDebitServiceCounter)));
                return false;
            } else if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wReqStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingTour, " " + Lang.wStrCntRequestedForBooking)));
                return false;
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingTour, " " + Lang.wAccountRequest)));
                return false;
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingTour, " " + Lang.wDebitAccount)));
                return false;
            }
            //确认消费时要check確認戶主/授權人
            if (BookingTourResultData?.wBookingStatus == "C" && UcStrCounterAndAccountVM.UcAgentVM.AgentData?.wType == "AGENT" && string.IsNullOrEmpty(UcStrCounterAndAccountVM.cmbOwnerText)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingTour, " " + Lang.wAccOwnerAuthorizer)));
                return false;
            }
            string tempStatus = BookingTourResultData?.wBookingStatus ?? "P";
            if (tempStatus != "P" && tempStatus != "RF" && tempStatus != "CL" && tempStatus != "UQ") {
                if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDepartmentRequested))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingTour, " " + Lang.wDepReqForBooking)));
                    return false;
                }
                if ((!((!string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) ? Convert.ToInt64(UcTravelPackageVM.wTravePkgRid) : 0) > 0) && UcTravelPackageVM.IsUseTravelPackage)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingTour, " " + Lang.wTravelPackage)));
                    return false;
                }
                if (PaymentMethod == "GC" && tempStatus != "" && UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingTour, " " + Lang.wStaffReqForBooking)));
                    return false;
                }
            }
            return true;
        }
        private bool ValidateAutoComplete() {
            //要求同事
            if (UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.StaffReqName) && UcStrCounterAndAccountVM.StaffReqLst != null && UcStrCounterAndAccountVM.StaffReqLst.Count > 0) {
                    if (UcStrCounterAndAccountVM.StaffReqLst.Where(obj => obj.wCName + obj.Ename == UcStrCounterAndAccountVM.StaffReqName).ToList().Count == 0) {
                        UcStrCounterAndAccountVM.StaffReqName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wStaffRequestedNotExists);
                        return false;
                    } else {
                        UcStrCounterAndAccountVM.SelectedStaffReq = UcStrCounterAndAccountVM.StaffReqLst.Select(lst => new Option { Key = lst.wCName, Title = lst.wCName + lst.Ename, KeyID = lst.RowID }).ToList().Where(obj => obj.Title == UcStrCounterAndAccountVM.StaffReqName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.StaffReqName) && (UcStrCounterAndAccountVM.StaffReqLst == null || UcStrCounterAndAccountVM.StaffReqLst.Count == 0)) {
                    UcStrCounterAndAccountVM.StaffReqName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wStaffRequestedNotExists);
                    return false;
                }
            }
            //跟進同事
            if (UcStrCounterAndAccountVM.SelectStaffFoll == null) {
                if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.StaffFollName) && UcStrCounterAndAccountVM.StaffFollLst != null && UcStrCounterAndAccountVM.StaffFollLst.Count > 0) {
                    if (UcStrCounterAndAccountVM.StaffFollLst.Where(obj => obj.wCName + obj.Ename == UcStrCounterAndAccountVM.StaffFollName).ToList().Count == 0) {
                        UcStrCounterAndAccountVM.StaffFollName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wStaffFollwedNotExists);
                        return false;
                    } else {
                        UcStrCounterAndAccountVM.SelectStaffFoll = UcStrCounterAndAccountVM.StaffFollLst.Select(lst => new Option { Key = lst.wCName, Title = lst.wCName + lst.Ename, KeyID = lst.RowID }).ToList().Where(obj => obj.Title == UcStrCounterAndAccountVM.StaffFollName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.StaffFollName) && (UcStrCounterAndAccountVM.StaffFollLst == null || UcStrCounterAndAccountVM.StaffFollLst.Count == 0)) {
                    UcStrCounterAndAccountVM.StaffFollName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wStaffFollwedNotExists);
                    return false;
                }
            }
            //要求部門
            if (UcStrCounterAndAccountVM.SelectedDepartment == null) {
                if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.DepartmentName) && UcStrCounterAndAccountVM.DepartmentLst != null && UcStrCounterAndAccountVM.DepartmentLst.Count > 0) {
                    if (UcStrCounterAndAccountVM.DepartmentLst.Where(obj => obj.Title == UcStrCounterAndAccountVM.DepartmentName).ToList().Count == 0) {
                        UcStrCounterAndAccountVM.DepartmentName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wDepNotExists);
                        return false;
                    } else {
                        UcStrCounterAndAccountVM.SelectedDepartment = UcStrCounterAndAccountVM.DepartmentLst.Where(w => w.Title == UcStrCounterAndAccountVM.DepartmentName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.DepartmentName) && UcStrCounterAndAccountVM.DepartmentLst == null) {
                    UcStrCounterAndAccountVM.DepartmentName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wDepNotExists);
                    return false;
                }
            }
            //跟進部門
            if (UcStrCounterAndAccountVM.FollowUpDeptCd == null) {
                if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.FollowUpDeptName) && UcStrCounterAndAccountVM.DepartmentLst != null && UcStrCounterAndAccountVM.DepartmentLst.Count > 0) {
                    if (UcStrCounterAndAccountVM.DepartmentLst.Where(obj => obj.Title == UcStrCounterAndAccountVM.FollowUpDeptName).ToList().Count == 0) {
                        UcStrCounterAndAccountVM.FollowUpDeptName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wDeptFollowedNotExists);
                        return false;
                    } else {
                        UcStrCounterAndAccountVM.FollowUpDeptCd = UcStrCounterAndAccountVM.DepartmentLst.Where(w => w.Title == UcStrCounterAndAccountVM.FollowUpDeptName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.FollowUpDeptName) && UcStrCounterAndAccountVM.DepartmentLst == null) {
                    UcStrCounterAndAccountVM.FollowUpDeptName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wDeptFollowedNotExists);
                    return false;
                }
            }
            //扣數服務櫃檯
            if (UcStrCounterAndAccountVM.SelectedDebitStrCounter == null) {
                if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.DebitStrCounterName) && UcStrCounterAndAccountVM.ServiceCountLst != null && UcStrCounterAndAccountVM.ServiceCountLst.Count > 0) {
                    if (UcStrCounterAndAccountVM.ServiceCountLst.Where(obj => obj.Title == UcStrCounterAndAccountVM.DebitStrCounterName).ToList().Count == 0) {
                        UcStrCounterAndAccountVM.DebitStrCounterName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wDebitServiceCounterNotExists);
                        return false;
                    } else {
                        UcStrCounterAndAccountVM.SelectedDebitStrCounter = UcStrCounterAndAccountVM.ServiceCountLst.Where(dl => dl.Title == UcStrCounterAndAccountVM.DebitStrCounterName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.DebitStrCounterName) && (UcStrCounterAndAccountVM.ServiceCountLst == null || UcStrCounterAndAccountVM.ServiceCountLst.Count == 0)) {
                    UcStrCounterAndAccountVM.DebitStrCounterName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wDebitServiceCounterNotExists);
                    return false;
                }
            }
            //使用服務櫃檯
            if (UcStrCounterAndAccountVM.SelectedRequestedStrCounter == null) {
                if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.RequestedStrCounterName) && UcStrCounterAndAccountVM.ServiceCountLst != null && UcStrCounterAndAccountVM.ServiceCountLst.Count > 0) {
                    if (UcStrCounterAndAccountVM.ServiceCountLst.Where(obj => obj.Title == UcStrCounterAndAccountVM.RequestedStrCounterName).ToList().Count == 0) {
                        UcStrCounterAndAccountVM.RequestedStrCounterName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wStrCntRequestedForBookingNotExists);
                        return false;
                    } else {
                        UcStrCounterAndAccountVM.SelectedRequestedStrCounter = UcStrCounterAndAccountVM.ServiceCountLst.Where(dl => dl.Title == UcStrCounterAndAccountVM.RequestedStrCounterName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.RequestedStrCounterName) && (UcStrCounterAndAccountVM.ServiceCountLst == null || UcStrCounterAndAccountVM.ServiceCountLst.Count == 0)) {
                    UcStrCounterAndAccountVM.RequestedStrCounterName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wStrCntRequestedForBookingNotExists);
                    return false;
                }
            }
            // 供應商
            if (SelectedSupplier == null) {
                if (!string.IsNullOrWhiteSpace(SupplierName) && SupplierLst != null && SupplierLst.Count > 0) {
                    if (SupplierLst.Where(obj => obj.Title == SupplierName).ToList().Count == 0) {
                        SupplierName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                        return false;
                    } else {
                        SelectedSupplier = SupplierLst.Where(dl => dl.Title == SupplierName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(SupplierName) && (SupplierLst == null || SupplierLst.Count == 0)) {
                    SupplierName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                    return false;
                }
            }
            //地區
            if (SelectedRegion == null) {
                if (!string.IsNullOrWhiteSpace(RegionName) && RegionLst != null && RegionLst.Count > 0) {
                    if (RegionLst.Where(obj => obj.Title == RegionName).ToList().Count == 0) {
                        RegionName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgRegionError);
                        return false;
                    } else {
                        SelectedRegion = RegionLst.Where(dl => dl.Title == RegionName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(RegionName) && (RegionLst == null || RegionLst.Count == 0)) {
                    RegionName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgRegionError);
                    return false;
                }
            }
            return true;
        }

        private bool BeforeSaveBookingTourResult() {
            string tempStatus = BookingTourResultData?.wBookingStatus ?? "P";
            if (tempStatus != "P" && tempStatus != "CL" && tempStatus != "UQ" && tempStatus != "RF") {
                if (string.IsNullOrEmpty(BookingTourResultData.wRegion) || BookingTourResultData.wRegion.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingTour, " " + Lang.wRegion)));
                    return false;
                } else if ((string.IsNullOrEmpty(PaymentMethod) || PaymentMethod.Trim() == "")) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgPaymentMethodError));
                    return false;
                } else if (string.IsNullOrEmpty(BookingTourResultData.wOrderNo)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingTour, " " + Lang.wOrderNo)));
                    return false;
                } else if (BookingTourResultData.wTravelAgencyRid < 1) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingTour, " " + Lang.wSupplier)));
                    return false;
                }
            }
            if (TotalAmount == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingTour, " " + Lang.wTotalAmt)));
                return false;
                //} else if (UcEndDateVM.wDate != null && UcStartDateVM.wDate != null && UcStartDateVM.wDate > UcEndDateVM.wDate) {
                //    ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.wBookingTour, " " + Lang.msgStartDateValidation)));
                //    return false;
            } else if (BookingTourResultData.wStartDt != null && BookingTourResultData.wEndtDt != null && BookingTourResultData.wStartDt > BookingTourResultData.wEndtDt) {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.wBookingTour, " " + Lang.msgStartDateValidation)));
                return false;
            } else if (!UCDebitDateVM.ValidateCancelStatus(BookingTourResultData.wBookingStatus, Lang.wBookingTour)) {
                return false;
            }
            if (string.IsNullOrEmpty(BookingTourResultData.wOrderNo) || BookingTourResultData.wOrderNo.Trim() == "") {
                BookingTourResultData.wOrderNo = string.Empty;
            }
            if (BookingTourResultData.wTravelAgencyRid < 1)
                BookingTourResultData.wTravelAgencyRid = -1;

            if (string.IsNullOrEmpty(BookingTourResultData.wCurrCode) || BookingTourResultData.wCurrCode.Trim() == "") {
                BookingTourResultData.wCurrCode = string.Empty;
            }
            if (string.IsNullOrEmpty(BookingTourResultData.wRemark) || BookingTourResultData.wRemark.Trim() == "") {
                BookingTourResultData.wRemark = string.Empty;
            }
            if (string.IsNullOrEmpty(BookingTourResultData.wLang) || BookingTourResultData.wLang.Trim() == "") {
                BookingTourResultData.wLang = string.Empty;
            }
            if (string.IsNullOrWhiteSpace(ReceiptNo)) {
                BookingTourResultData.wReceiptNo = string.Empty;
            } else {
                BookingTourResultData.wReceiptNo = ReceiptNo;
            }
            if (string.IsNullOrEmpty(BookingTourResultData.wRegion) || BookingTourResultData.wRegion.Trim() == "") {
                BookingTourResultData.wRegion = string.Empty;
            }
            return true;
        }

        private bool BeforeSaveVoucherResult() {
            return true;
        }

        private void BindPassengerInfo(UcPassengerInfoModel pPassengerInfoModelData) {
            if (__setPassengerTravelDocList == null)
                __setPassengerTravelDocList = new List<SetPassengerTravelDocResult>();
            if (__editPassInfo != null && PassengerInfoListData.Count > 0)
                PassengerInfoListData.Remove(__editPassInfo);
            __editPassInfo = null;
            if (pPassengerInfoModelData != null) {
                GetPassengerDetailsByBookingId_BookingResult _passInfo = new GetPassengerDetailsByBookingId_BookingResult();
                _passInfo = pPassengerInfoModelData.GetPassengerDetailsResult;
                if (_passInfo.wCrtDt == DateTime.MinValue) {
                    _passInfo.wCrtDt = RollsMary.Share.Utils.Now;
                    _passInfo.wCrtBy = LoginInfo.wUserRid.GetValueOrDefault();
                }
                _passInfo.wBookingRid = BookingTourResultData.wBookingRid;
                _passInfo.wRefNo = Utils.GetPassengerRefNo(BookingResultData.wRefNo, _passInfo.wPassengerSeqNo);

                PassengerInfoListData.Add(_passInfo);

                if (__setPassengerTravelDocList != null && __setPassengerTravelDocList.Count > 0) {
                    __setPassengerTravelDocList.RemoveAll(x => x.wPassengerDetailsRid == _passInfo.wPassengerSeqNo);
                    __setPassengerTravelDocList.RemoveAll(x => x.wPassengerDetailsRid == _passInfo.RowID);
                } else
                    __setPassengerTravelDocList = new List<BookingService.SetPassengerTravelDocResult>();
                if (pPassengerInfoModelData.SetPassengerTravelDocResult != null && pPassengerInfoModelData.SetPassengerTravelDocResult.Count > 0)
                    __setPassengerTravelDocList.AddRange(pPassengerInfoModelData.SetPassengerTravelDocResult);
                // Quantity = PassengerInfoListData.Count;
            }
        }

        private void CalculateExpAmt() {
            BookingTourResultData.wTotalAmt = TotalAmount == null ? 0 : Convert.ToDecimal(TotalAmount);
            switch (PaymentMethod) {
                case "DC":
                case "CASH":
                case "BT":
                case "AP": //Alipay
                case "OS": //Oversea
                    BookingTourResultData.wExpenseAmt = 0;
                    break;

                case "DA":
                case "ST-CASH": //Sun Travel-Cash
                case "ST-AP": //Sun Travel-Alipay
                case "ST-BT": //Sun Travel-Bank Transfer
                case "ST-CC": //Sun Travel-Credit Card
                    BookingTourResultData.wExpenseAmt = BookingTourResultData.wTotalAmt;
                    break;

                case "GC":
                    BookingTourResultData.wExpenseAmt = BookingTourResultData.wTotalAmt;
                    break;
            }
        }

        private bool CheckBookingDetailChanges() {
            if (__oldBookingTourResult.wRegion != BookingTourResultData.wRegion)
                return true;
            if (__oldBookingTourResult.wTravelAgencyRid != BookingTourResultData.wTravelAgencyRid)
                return true;
            if (__oldBookingTourResult.wOrderNo != BookingTourResultData.wOrderNo)
                return true;
            if (__oldBookingTourResult.wLang != BookingTourResultData.wLang)
                return true;
            if (__oldBookingTourResult.wRemark != BookingTourResultData.wRemark)
                return true;
            //if (__oldBookingTourResult.wStartDt != UcStartDateVM.wDateTime.GetValueOrDefault())
            //    return true;
            if (__oldBookingTourResult.wStartDt != BookingTourResultData.wStartDt)
                return true;
            //if (__oldBookingTourResult.wEndtDt != UcEndDateVM.wDateTime.GetValueOrDefault())
            //    return true;
            if (__oldBookingTourResult.wEndtDt != BookingTourResultData.wEndtDt)
                return true;
            if (__oldBookingTourResult.wPaymentMethod != PaymentMethod)
                return true;
            if (__oldBookingTourResult.wReceiptNo != ReceiptNo)
                return true;
            if (__oldBookingTourResult.wExpenseAmt != BookingTourResultData.wExpenseAmt)
                return true;
            if (__oldBookingTourResult.wTotalAmt != TotalAmount.GetValueOrDefault(0))
                return true;
            if (__oldBookingTourResult.wCurrCode != BookingTourResultData.wCurrCode)
                return true;
            if (__oldBookingTourResult.wBookingStatus != BookingTourResultData.wBookingStatus)
                return true;
            if (__oldBookingTourResult.wPeriod != BookingTourResultData.wPeriod)
                return true;
            if (__oldBookingTourResult.wCost != BookingTourResultData.wCost)
                return true;
            if (__oldBookingTourResult.wAdditionalExp != BookingTourResultData.wAdditionalExp)
                return true;
            return false;
        }

        private bool CompareBookingChanges() {
            long _travelPckRid = (string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) || !UcTravelPackageVM.IsUseTravelPackage) ? -1 : Convert.ToInt64(UcTravelPackageVM.wTravePkgRid);
            if (__setBookingResultOldData != null) {
                if (__setBookingResultOldData.wTravePkgRid != _travelPckRid)
                    return true;
                if (__setBookingResultOldData.wCancelReasonCd != UCDebitDateVM.wCancelReason)
                    return true;
                else if (!string.IsNullOrWhiteSpace(UCDebitDateVM.wOtherReason) && string.IsNullOrWhiteSpace(__setBookingResultOldData.wOtherReason) && __setBookingResultOldData.wOtherReason != UCDebitDateVM.wOtherReason)
                    return true;
            } else {
                if (_travelPckRid > 0)
                    return false;
            }
            return false;
        }
        private bool CompareVoucherChanges() {
            // Voucher check
            if (VoucherLstData != null && __oldVoucherLstData != null && __oldVoucherLstData.Count != VoucherLstData.Count)
                return true;
            else {
                if (RemoveVoucherLstData.Count > 0)
                    return true;
            }
            return false;
        }

        private void CopyOrderData(Object pRecord) {
            if (BookingTourResultData.RowID < 1) {
                ShowMessage(DialogType.Information, Lang.Msg_SaveBookingValidationMessage);
                return;
            }
            Before_CloseCommand();
            base.Run_CloseCommand();

            ActionBookingTourRt actionBooking = new ActionBookingTourRt() { bIp = LoginInfo.wCurrentIp };
            actionBooking.pBookingResult = new CRM.Booking.BookingService.SetBookingResult() {
                wBookingType = BookingResultData.wBookingType,
                wRefNo = "",
                wReqCounterRid = BookingResultData.wReqCounterRid,
                wDebitCounterRid = BookingResultData.wDebitCounterRid,
                wReqAgentCodeIn = BookingResultData.wReqAgentCodeIn,
                wDebitAgentCodeIn = BookingResultData.wDebitAgentCodeIn,
                wReqCustomerRid = BookingResultData.wReqCustomerRid,
                wDebitCustomerRid = BookingResultData.wDebitCustomerRid,
                wReqDepartment = BookingResultData.wReqDepartment,
                wReqUserRid = BookingResultData.wReqUserRid,
                wAsstBooker = string.IsNullOrWhiteSpace(BookingResultData.wAsstBooker) ? string.Empty : BookingResultData.wAsstBooker,
                wAssBookerTel = string.IsNullOrWhiteSpace(BookingResultData.wAssBookerTel) ? string.Empty : BookingResultData.wAssBookerTel,
                wApprovalAgentCodeIn = BookingResultData.wApprovalAgentCodeIn,
                wDebitDt = BookingResultData.wDebitDt,
                wExpDt = BookingResultData.wExpDt,
                wUseTravelPkg = ((UcTravelPackageVM.IsUseTravelPackage)) ? 'Y' : 'N',
                wTravePkgRid = (string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) || !UcTravelPackageVM.IsUseTravelPackage) ? 0 : Convert.ToInt64(UcTravelPackageVM.wTravePkgRid),
                wEventCodeRid = ((UcTravelPackageVM.wEventCodeRid) == 0) ? 0 : UcTravelPackageVM.wEventCodeRid,
                wDeptFollwedCd = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDeptFollwedCd) ? string.Empty : UcStrCounterAndAccountVM.wDeptFollwedCd,
                wStaffTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wStaffTelephone) ? string.Empty : UcStrCounterAndAccountVM.wStaffTelephone,
                wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? UcStrCounterAndAccountVM.wStaffFollwedRid : -1,
                wAsstBookerEmail = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wAsstBookerEmail) ? string.Empty : UcStrCounterAndAccountVM.wAsstBookerEmail,
                wOwnerAuthTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wOwnerAuthTelephone) ? string.Empty : UcStrCounterAndAccountVM.wOwnerAuthTelephone,
                wDepositAmt = BookingResultData.wDepositAmt
            };
            actionBooking.pBookingTourResult = new GetBookingTourGuideResult {
                RowID = -1,
                wBookingRid = -1,
                wRegion = BookingTourResultData.wRegion,
                wTravelAgencyRid = BookingTourResultData.wTravelAgencyRid.Equals(0) ? -1 : BookingTourResultData.wTravelAgencyRid,
                wLang = BookingTourResultData.wLang,
                wOrderNo = BookingTourResultData.wOrderNo,
                wStartDt = BookingTourResultData.wStartDt,
                wEndtDt = BookingTourResultData.wEndtDt,
                wPaymentMethod = BookingTourResultData.wPaymentMethod = PaymentMethod,
                wPeriod = string.IsNullOrEmpty(BookingTourResultData.wPeriod) ? string.Empty : BookingTourResultData.wPeriod,
                wExpenseAmt = BookingTourResultData.wExpenseAmt,
                wTotalAmt = BookingTourResultData.wTotalAmt,
                wCost = BookingTourResultData.wCost,
                wAdditionalExp = 0,
                wCurrCode = BookingTourResultData.wCurrCode,
                wRemark = BookingTourResultData.wRemark,
                wStatus = 'A',
                wBookingStatus = "P",
                wUnqualifiedRid = BookingTourResultData.wUnqualifiedRid,
                wReceiptNo = BookingTourResultData.wReceiptNo = string.IsNullOrWhiteSpace(ReceiptNo) ? string.Empty : ReceiptNo,
                wIsUseBlackCard = BookingTourResultData.wIsUseBlackCard == 'Y' ? 'Y' : 'N'
            };

            ModelBase _param = new ModelBase() { bData = actionBooking, bActionType = ActionType.COPY, bFunctionCd = FunctionCd, bRowID = ParamIn.bRowID };
            CreatePopup(typeof(TourGuideDtlView), string.Empty, _param, true, _param.bActionType);
        }

        private UcPassengerInfoModel CreatePassengerInfoDetails(GetPassengerDetailsByBookingId_BookingResult _result) {
            UcPassengerInfoModel _ucPassengerInfoModel = new UcPassengerInfoModel();
            _ucPassengerInfoModel.ReqAgentCode = UcStrCounterAndAccountVM.wAccountRequested;
            _ucPassengerInfoModel.BookingType = BookingType.TOURGUIDE;
            _ucPassengerInfoModel.wExpDt = UCDebitDateVM.wExpenseDateTime;
            _ucPassengerInfoModel.wDebitDt = UCDebitDateVM.wDebitDate;
            _ucPassengerInfoModel.ReqAgentCodeIn = Convert.ToInt64(UcStrCounterAndAccountVM.wAccountRequested);
            if (_result != null) {
                _ucPassengerInfoModel.BookingClientStatus = _result.wPassengerBookingStatus;
                _ucPassengerInfoModel.BookingRefNo = Utils.GetPassengerRefNo(BookingResultData.wRefNo, _result.wPassengerSeqNo);
                _ucPassengerInfoModel.ReqAgentCodeIn = _result.wRequesterAcc;
                if (BookingResultData != null && _result != null) {
                    //Opend Passenger Info Page from booking page to update data
                    _ucPassengerInfoModel.GetPassengerDetailsResult = (GetPassengerDetailsByBookingId_BookingResult)RollsMary.Share.Utils.CloneObject(_result);
                    _ucPassengerInfoModel.wPassengerSeqNo = _result.wPassengerSeqNo.GetValueOrDefault(0);

                    if (__setPassengerTravelDocList != null && __setPassengerTravelDocList.Count > 0) {
                        List<SetPassengerTravelDocResult> _list = new List<BookingService.SetPassengerTravelDocResult>();
                        _list.AddRange(__setPassengerTravelDocList.FindAll(x => x.wPassengerDetailsRid == _result.wPassengerSeqNo));
                        _list.AddRange(__setPassengerTravelDocList.FindAll(x => x.wPassengerDetailsRid == _result.RowID));
                        _ucPassengerInfoModel.SetPassengerTravelDocResult = _list;
                    }
                }
            }
            _ucPassengerInfoModel.wDebitDt = UCDebitDateVM.wDebitDate;
            _ucPassengerInfoModel.wExpDt = UCDebitDateVM.wExpenseDateTime;
            _ucPassengerInfoModel.BookingRid = BookingTourResultData.wBookingRid;
            _ucPassengerInfoModel.BookingStatus = BookingTourResultData.wBookingStatus;
            // We need to remove all Row Ids before save which are having value < 0 and reest it to 0.
            if (_result == null) {
                _ucPassengerInfoModel.GetPassengerDetailsResult = new GetPassengerDetailsByBookingId_BookingResult();
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCrtDt = RollsMary.Share.Utils.Now;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wStatus = "A";
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCrtBy = base.UpdateUserRid ?? 0;
                _ucPassengerInfoModel.BookingClientStatus = string.Empty;

                if (PassengerInfoListData != null && PassengerInfoListData.Count > 0)
                    _ucPassengerInfoModel.GetPassengerDetailsResult.RowID = -(PassengerInfoListData.Count + 2);
                else
                    _ucPassengerInfoModel.GetPassengerDetailsResult.RowID = 0;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerSeqNo = PassengerInfoListData.Count + 1;
                _ucPassengerInfoModel.BookingRefNo = Utils.GetPassengerRefNo(BookingResultData.wRefNo, _ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerSeqNo);
            }
            return _ucPassengerInfoModel;
        }

        private void DeleteAdditonalExpenseDetails(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "ADDITIONALEXPENSESLST");
            }
        }

        private void DeletePassengerInfo(object pRecord) {
            Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "BOOKINGCHECKINPASSENGERLST");
        }

        private void EditAdditonalExpenseDetails(object pRecord) {
            AdditionalExpensesDetails result = pRecord as AdditionalExpensesDetails;

            ModelBase _param = new ModelBase() { bData = new GetAdditionalExpenseResult(), bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bPageActionType = "AdditionalExpenseDetails";
            _param.bRowID = result.wBookingRefRid;
            _param.bMsg = "Tour";
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.UPDATE, true, false);
            LoadAdditionalExpenseDetails(BookingTourResultData.wBookingRid);
        }

        private async void EditCashTransfer(object pRecord) {
            GetCashTransferLst_UserControlResult _rec = pRecord as GetCashTransferLst_UserControlResult;
            ModelBase _param = new ModelBase() { bRowID = _rec.RowID, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            CreatePopup(typeof(CashTransferDtlView), "", _param, true, ActionType.UPDATE);
            UcCashTransferVM.BookingRid = BookingTourResultData.wBookingRid;
            await UcCashTransferVM.LoadData();
        }

        private void EditPassengerInfo(object pRecord) {
            ModelBase _param = new ModelBase() { bData = null, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            GetPassengerDetailsByBookingId_BookingResult _passengerDetailsByBookingIdResult = pRecord as GetPassengerDetailsByBookingId_BookingResult;
            __editPassInfo = _passengerDetailsByBookingIdResult;
            _param.bData = CreatePassengerInfoDetails(_passengerDetailsByBookingIdResult);
            _param.bActionType = ActionType.UPDATE;
            _param.bRowID = _passengerDetailsByBookingIdResult.wPersonRid;
            _param.bMsg = BookingType.TOURGUIDE.ToString();
            _param.bPageActionType = ViewModelCode.UCPASSENGERINFO;
            CreatePopup(typeof(UcPassengerInfoView), string.Empty, _param, true, ActionType.UPDATE);
            if (_param.bPageActionType.Equals(ViewModelCode.UCPASSENGERINFO) && _param.bData != null) {
                BindPassengerInfo(_param.bData as UcPassengerInfoModel);
            }
            IsDirty = _param.IsDirty;
        }

        private void EnableTourGuideFieldsForTravelPkg() {
            //UcStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Visible, false, false);
            UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
            UcStrCounterAndAccountVM.IsUpdate = false;
            UcStrCounterAndAccountVM.LoadData(false);
            UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

            UcStrCounterAndAccountVM.IsUpdate = false;

            UcStrCounterAndAccountVM.IsEnable = true;
            UCDebitDateVM.IsEnable = true;

            UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
            UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
            UcStrCounterAndAccountVM.IsClientReqEnable = true;
            UcStrCounterAndAccountVM.IsDebitClientEnable = true;

            BookingTourResultData.wCurrCode = "HKD";
            PaymentMethod = "DA";
            UCDebitDateVM.wExpenseDateTime = RollsMary.Share.Utils.Now;
        }

        private void KeepOldBookingObj() {
            UcStrCounterAndAccountVM.SetOldObject();
            __setBookingResultOldData = (GetBookingResult)RollsMary.Share.Utils.CloneObject(BookingResultData);
            if (__setBookingResultOldData != null)
                __setBookingResultOldData.wTravePkgRid = (string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) || !UcTravelPackageVM.IsUseTravelPackage) ? -1 : Convert.ToInt64(UcTravelPackageVM.wTravePkgRid);
        }

        private void KeepOldValues() {
            __oldBookingTourResult = (GetBookingTourGuideResult)RollsMary.Share.Utils.CloneObject(BookingTourResultData);
            __oldBookingTourResult.wPaymentMethod = PaymentMethod;
            __oldBookingTourResult.wCurrCode = BookingTourResultData.wCurrCode;
            //__oldBookingTourResult.wStartDt = UcStartDateVM.wDateTime.GetValueOrDefault();
            __oldBookingTourResult.wStartDt = BookingTourResultData.wStartDt;
            //__oldBookingTourResult.wEndtDt = UcEndDateVM.wDateTime.GetValueOrDefault();
            __oldBookingTourResult.wEndtDt = BookingTourResultData.wEndtDt;
            __oldBookingTourResult.wTotalAmt = TotalAmount.GetValueOrDefault(0);
            __oldBookingTourResult.wReceiptNo = ReceiptNo;
        }

        private async Task LoadBookingDetailData() {
            if (BookingResultData != null) {
                UcStrCounterAndAccountVM.IsEditMode = true;
                UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = "Y";
                UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = "Y";
                await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(BookingResultData.wDebitCounterRid, BookingResultData.wReqCounterRid,
                    BookingResultData.wReqAgentCodeIn, BookingResultData.wDebitAgentCodeIn, BookingResultData.wAsstBooker, BookingResultData.wAssBookerTel,
                    BookingResultData.wReqCustomerRid, BookingResultData.wReqDepartment, BookingResultData.wReqUserRid,
                    BookingResultData.wDebitCustomerRid, BookingResultData.wApprovalAgentCodeIn,
                    BookingResultData.wAsstBookerEmail, BookingResultData.wDeptFollwedCd, BookingResultData.wStaffFollwedRid,
                    BookingResultData.wStaffTelephone, BookingResultData.wOwnerAuthTelephone, BookingResultData.wDepositAmt, BookingResultData.wDepositDebitDt);

                UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = string.Empty;
                UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = string.Empty;
                UCDebitDateVM.wDebitDate = BookingResultData.wDebitDt;
                //UCDebitDateVM.wExpenseDateTime = BookingResultData.wExpDt;
                if (!string.IsNullOrEmpty(BookingResultData.wExpDateTime))
                    UCDebitDateVM.wExpenseDateTime = string.IsNullOrEmpty(BookingResultData.wExpDateTime) ? BookingResultData.wExpDt : Convert.ToDateTime(BookingResultData.wExpDateTime);
                UCDebitDateVM.Status = BookingTourResultData.wBookingStatus;
                UCDebitDateVM.wCancelDate = BookingResultData.wCancelDt;
                UCDebitDateVM.wCancelDebitDate = BookingResultData.wCancelDebitDt;
                UCDebitDateVM.wCancelReason = BookingResultData.wCancelReasonCd;
                UCDebitDateVM.wOtherReason = BookingResultData.wOtherReason;
                SelectedGiftReasonCd = BookingResultData.wGiftReasonCd;

                //Assign Travel Package Id
                UcTravelPackageVM.IsUseTravelPackage = BookingResultData.wUseTravelPkg == 'Y' ? true : false;
                UcTravelPackageVM.wTravePkgRid = BookingResultData.wTravePkgRid.ToString();
                UcTravelPackageVM.wEventCodeRid = BookingResultData.wEventCodeRid;
                if (UcTravelPackageVM.EventCodeLst != null && UcTravelPackageVM.EventCodeLst.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0) {
                    UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.Where(obj => obj.Key == UcTravelPackageVM.wEventCodeRid.ToString()).FirstOrDefault();
                }
                KeepOldBookingObj();
            }
        }

        private async Task LoadBookingDetailsByTravelPackage(ActionBookingTravelPackageRt objTravelPackage) {
            UcStrCounterAndAccountVM.IsEditMode = true;
            await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(objTravelPackage.pBookingResult.wDebitCounterRid,
                objTravelPackage.pBookingResult.wReqCounterRid,
                objTravelPackage.pBookingResult.wReqAgentCodeIn, objTravelPackage.pBookingResult.wDebitAgentCodeIn,
                objTravelPackage.pBookingResult.wAsstBooker, objTravelPackage.pBookingResult.wAssBookerTel,
                objTravelPackage.pBookingResult.wReqCustomerRid, objTravelPackage.pBookingResult.wReqDepartment,
                objTravelPackage.pBookingResult.wReqUserRid,
                objTravelPackage.pBookingResult.wDebitCustomerRid, objTravelPackage.pBookingResult.wApprovalAgentCodeIn,
                objTravelPackage.pBookingResult.wAsstBookerEmail, objTravelPackage.pBookingResult.wDeptFollwedCd, objTravelPackage.pBookingResult.wStaffFollwedRid, objTravelPackage.pBookingResult.wStaffTelephone, objTravelPackage.pBookingResult.wOwnerAuthTelephone);

            UCDebitDateVM.wDebitDate = objTravelPackage.pBookingResult.wDebitDt;
            UCDebitDateVM.wExpenseDateTime = objTravelPackage.pBookingResult.wExpDt;
            KeepOldBookingObj();
        }

        private void LoadBookingTourData() {
            BookingTourResultData = (ParamIn.bData as GetBookingTourGuideResult);
            if (!string.IsNullOrEmpty(BookingTourResultData.wRegion) && RegionLst != null && RegionLst.Count > 0) {
                SelectedRegion = RegionLst.Where(dl => dl.Key == BookingTourResultData.wRegion).FirstOrDefault();
            }
            if (!string.IsNullOrEmpty(BookingTourResultData.wTravelAgencyRid.ToString()) && SupplierLst != null && SupplierLst.Count > 0) {
                SelectedSupplier = SupplierLst.Where(dl => dl.Key == BookingTourResultData.wTravelAgencyRid.ToString()).FirstOrDefault();
            }
            UcStartDateVM.wDate = BookingTourResultData.wStartDt;
            UcStartDateVM.wTime = BookingTourResultData.wStartDt;
            UcEndDateVM.wDate = BookingTourResultData.wEndtDt;
            UcEndDateVM.wTime = BookingTourResultData.wEndtDt;
            PaymentMethod = BookingTourResultData.wPaymentMethod;
            TotalAmount = BookingTourResultData.wTotalAmt;
            if (!(string.IsNullOrWhiteSpace(BookingTourResultData.wReceiptNo))) {
                ReceiptNo = BookingTourResultData.wReceiptNo;
            }
            UCDebitDateVM.UcUpdatedbyVM.wUpdByCName = (ParamIn.bData as GetBookingTourGuideResult).wUpdByCName;
            UCDebitDateVM.UcUpdatedbyVM.wUpdDt = (ParamIn.bData as GetBookingTourGuideResult).wUpdDt;
            UCDebitDateVM.UcUpdatedbyVM.wCreateDate = (ParamIn.bData as GetBookingTourGuideResult).wCrtDt;
            UCDebitDateVM.UcUpdatedbyVM.wCreatedByCName = (ParamIn.bData as GetBookingTourGuideResult).wCreatedByCName;
            UCDebitDateVM.UcUpdatedbyVM.IsShow = true;
            KeepOldValues();
        }

        private GetBookingTourGuideResult LoadBookingTourResult() {
            GetBookingTourGuideResult result = new GetBookingTourGuideResult {
                RowID = BookingTourResultData.RowID,
                wBookingRid = BookingTourResultData.wBookingRid,
                wRegion = BookingTourResultData.wRegion,
                wTravelAgencyRid = BookingTourResultData.wTravelAgencyRid.Equals(0) ? -1 : BookingTourResultData.wTravelAgencyRid,
                wLang = BookingTourResultData.wLang,
                wOrderNo = BookingTourResultData.wOrderNo,
                //wStartDt = BookingTourResultData.wStartDt = UcStartDateVM.wDateTime == null ? DateTime.MinValue : (DateTime)UcStartDateVM.wDateTime,
                //wEndtDt = BookingTourResultData.wEndtDt = UcEndDateVM.wDateTime == null ? DateTime.MinValue : (DateTime)UcEndDateVM.wDateTime,
                wStartDt = BookingTourResultData.wStartDt,
                wEndtDt = BookingTourResultData.wEndtDt,
                wPaymentMethod = BookingTourResultData.wPaymentMethod = PaymentMethod,
                wPeriod = string.IsNullOrEmpty(BookingTourResultData.wPeriod) ? string.Empty : BookingTourResultData.wPeriod,
                wExpenseAmt = BookingTourResultData.wExpenseAmt,
                wTotalAmt = BookingTourResultData.wTotalAmt,
                wCost = BookingTourResultData.wCost,
                wAdditionalExp = BookingTourResultData.wAdditionalExp,
                wCurrCode = BookingTourResultData.wCurrCode,
                wRemark = BookingTourResultData.wRemark,
                wStatus = 'A',
                wBookingStatus = BookingTourResultData.wBookingStatus,
                wUnqualifiedRid = BookingTourResultData.wUnqualifiedRid,
                wReceiptNo = BookingTourResultData.wReceiptNo = string.IsNullOrWhiteSpace(ReceiptNo) ? string.Empty : ReceiptNo,
                wCrtDt = RollsMary.Share.Utils.Now,
                wCrtBy = base.UpdateUserRid ?? 0,
                //wUpdBy = (long)LoginInfo.wUserRid,
                wUpdBy = base.UpdateUserRid ?? 0,
                wUpdDt = RollsMary.Share.Utils.Now,
                wIsUseBlackCard = BookingTourResultData.wIsUseBlackCard == 'Y' ? 'Y' : 'N'
            };
            return result;
        }

        private void LoadData() {
            IsBusy = true;
            try {
                RegionLst = Helper.Utils.GetLookupList("REGION");
                LanguageLst = Helper.Utils.GetLookupList("SPEAK_LANG");
                PaymentMethodLst = Helper.Utils.GetLookupList("PAYMENT_TYPE");
                CurrencyLst = Helper.Utils.GetLookupList("CURRENCY");
                StatusLst = Helper.Utils.GetLookupList("TOUR_GUIDE_STATUS", true, false).ToList();
                GiftReasonLst = Helper.Utils.GetLookupList(CRMConstant.GiftReason);

                LoadSupplier();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadOtherDataByTravelPkg(GetBookingTourDetailsByPackageIdResult objTravelPackage) {
            if (objTravelPackage != null) {
                UCDebitDateVM.UcUpdatedbyVM.wUpdByCName = objTravelPackage.wUpdByCName;
                UCDebitDateVM.UcUpdatedbyVM.wUpdDt = objTravelPackage.wUpdDt;
                UCDebitDateVM.UcUpdatedbyVM.wCreateDate = objTravelPackage.wCrtDt;
                UCDebitDateVM.UcUpdatedbyVM.wCreatedByCName = objTravelPackage.wCreatedByCName;
                UCDebitDateVM.UcUpdatedbyVM.IsShow = true;

                //GeteVoucherRp _eVoucherLst = __repository.GeteVoucher(new GeteVoucherRt() { pwBookingRid = objTravelPackage.wBookingRid });
                //if (_eVoucherLst.wRecordCount > 0) {
                //    LoadVocherLst(_eVoucherLst.wLst.ToList());
                //}

                List<Task> _taskList = new List<Task>();
                _taskList.Add(Task.Factory.StartNew(() => LoadVoucher(objTravelPackage.wBookingRid)));
                _taskList.Add(Task.Factory.StartNew(() => LoadAdditionalExpenseDetails(objTravelPackage.wBookingRid)));
                Task.WaitAll(_taskList.ToArray());
            }
        }

        private void LoadPassengerInfo() {
            GetPassengerDetailsByBookingIdRp _clientRp = __repository.GetPassengerDetailsId(new GetPassengerDetailsByBookingIdRt() {
                pBookingRid = BookingTourResultData.wBookingRid,
                pwType = BookingType.TOURGUIDE.ToString(),
                pwLangCd = LoginInfo.wUsrSysLang,
                bPageNum = 1,
                bPageSize = 9999,
                bIp = LoginInfo.wCurrentIp
            });
            if (_clientRp.msg.Equals("OK") && _clientRp.wRecordCount > 0) {
                foreach (var p in _clientRp.wLst) {
                    p.wPersonRole = SysInfo.mCRMDBLookup.Where(x => x.wType == "PERSON_ROLE" && x.wCode == p.wPersonRole.Trim()).FirstOrDefault()?.wTitle;
                }
                PassengerInfoListData = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>(_clientRp.wLst);
            } else
                PassengerInfoListData = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>();
        }

        private void LoadSupplier() {
            ObservableCollection<Option> travelAgencyList = new ObservableCollection<Option>();
            GetTravelAgencyListRp _u = __repository.GetTravelAgencyList(new GetTravelAgencyListRt() { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
            travelAgencyList.Add(new Option { Title = string.Empty, Key = "0" });
            if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                foreach (GetTravelAgencyList_BookingResult result in _u.wLst.Where(obj => obj.wIsTourGuide == 'Y'))
                    travelAgencyList.Add(new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString() });
            }
            SupplierLst = travelAgencyList;
        }

        private void LoadTourGuideBookingDetailsByTravelPkg(GetBookingTourDetailsByPackageIdResult objTravelPackage) {
            if (objTravelPackage != null) {
                BookingTourResultData.RowID = objTravelPackage.RowID;
                BookingTourResultData.wRegion = objTravelPackage.wRegion;
                if (!string.IsNullOrEmpty(BookingTourResultData.wRegion) && RegionLst != null && RegionLst.Count > 0) {
                    SelectedRegion = RegionLst.Where(dl => dl.Key == BookingTourResultData.wRegion).FirstOrDefault();
                }
                if (!string.IsNullOrEmpty(BookingTourResultData.wTravelAgencyRid.ToString()) && SupplierLst != null && SupplierLst.Count > 0) {
                    SelectedSupplier = SupplierLst.Where(dl => dl.Key == BookingTourResultData.wTravelAgencyRid.ToString()).FirstOrDefault();
                }
                BookingTourResultData.wRemark = objTravelPackage.wRemark;
                BookingTourResultData.wTravelAgencyRid = objTravelPackage.wTravelAgencyRid;
                BookingTourResultData.wOrderNo = objTravelPackage.wOrderNo;
                BookingTourResultData.wBookingRid = objTravelPackage.wBookingRid;
                BookingTourResultData.wAgencyName = objTravelPackage.wAgencyName;
                BookingTourResultData.wBookingStatus = objTravelPackage.wBookingStatus;
                BookingTourResultData.wBookingStatus = objTravelPackage.wBookingTourStatusTitle;
                //BookingTourResultData.wDebitDt = objTravelPackage.wDebitDt;
                BookingTourResultData.wCurrCode = objTravelPackage.wCurrCode;
                BookingTourResultData.wExpenseAmt = objTravelPackage.wExpenseAmt;
                BookingTourResultData.wLang = objTravelPackage.wLang;
                BookingTourResultData.wStatus = objTravelPackage.wStatus;
                //BookingTourResultData.wSeqNo = objTravelPackage.wSeqNo;
                UcStartDateVM.wDate = objTravelPackage.wStartDt;
                UcStartDateVM.wTime = objTravelPackage.wStartDt;
                UcEndDateVM.wDate = objTravelPackage.wEndtDt;
                UcEndDateVM.wTime = objTravelPackage.wEndtDt;
                PaymentMethod = objTravelPackage.wPaymentMethod;
                StatusName = objTravelPackage.wBookingTourStatusTitle;
                TotalAmount = objTravelPackage.wTotalAmt;
                if (!string.IsNullOrWhiteSpace(objTravelPackage.wReceiptNo)) {
                    ReceiptNo = objTravelPackage.wReceiptNo;
                }

                UCDebitDateVM.UcUpdatedbyVM.wUpdByCName = objTravelPackage.wUpdByCName;
                UCDebitDateVM.UcUpdatedbyVM.wUpdDt = objTravelPackage.wUpdDt;
                UCDebitDateVM.UcUpdatedbyVM.wCreateDate = objTravelPackage.wCrtDt;
                UCDebitDateVM.UcUpdatedbyVM.wCreatedByCName = objTravelPackage.wCreatedByCName;
                UCDebitDateVM.UcUpdatedbyVM.IsShow = true;

                BookingTourResultData.wRefNo = objTravelPackage.wRefNo;
                BookingTourResultData.wIsUseBlackCard = objTravelPackage.wIsUseBlackCard;
            }
        }

        private void LoadVocherLst(List<GeteVoucherResult> pResult) {
            VoucherLstData = new ObservableCollection<SeteVoucherResult>();
            SeteVoucherResult rt;
            if (pResult != null && pResult.Count > 0) {
                foreach (GeteVoucherResult item in pResult) {
                    rt = new SeteVoucherResult();
                    rt.RowID = item.RowID;
                    rt.wBookingRid = item.wBookingRid;
                    rt.wVoucherRid = item.wVoucherRid;
                    rt.wVoucherNo = item.wVoucherNo.ToString();
                    rt.wVoucherType = item.wVoucherType;
                    rt.wAmount = item.wAmount;
                    rt.wServiceCounterName = item.wServiceCounterName;
                    rt.wServiceCounterRid = item.wServiceCounterRid;
                    rt.wLineGrp = string.IsNullOrWhiteSpace(item.wLineGrp) ? string.Empty : item.wLineGrp;
                    rt.wCurrCode = item.wCurrCode;
                    rt.wRemark = item.wRemark;
                    rt.wTicketType = item.wVoucherType;
                    rt.wSeqNo = item.wSeqNo;
                    rt.wStatus = item.wStatus;
                    rt.wCrtDt = item.wCrtDt;
                    rt.wCrtBy = item.wCrtBy;
                    rt.wUpdBy = item.wUpdBy;
                    rt.wUpdDt = item.wUpdDt;

                    VoucherLstData.Add(rt);
                }
            }
        }

        private void LoadVoucher(long pBookingRid) {
            IsBusy = true;
            try {
                GeteVoucherRp _eVoucherLst = __repository.GeteVoucher(new GeteVoucherRt() { pwBookingRid = pBookingRid, bIp = LoginInfo.wCurrentIp });
                if (_eVoucherLst.wRecordCount > 0) {
                    LoadVocherLst(_eVoucherLst.wLst.ToList());
                } else {
                    VoucherLstData = new ObservableCollection<SeteVoucherResult>();
                }
                __oldVoucherLstData = VoucherLstData.Select(x => {
                    var item = new SeteVoucherResult();
                    RollsMary.Share.Utils.CopyClassProperties(x, ref item);
                    return item;
                }).ToList();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Tour Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private void LockUnLockFields(string status) {
            /* ----- Grid Visibility Common Code Started ----- */
            UpdateGridVisibilityHandler(status);
            ucAdditionalExpensesLstVM.IsVisibleAddAdditionalExpBtn = AdditionalExpGridStatusHandler.AddVisibility;
            ucAdditionalExpensesLstVM.IsVisibleDeleteAdditionalExpBtn = AdditionalExpGridStatusHandler.DeleteVisibility;
            ucAdditionalExpensesLstVM.IsVisibleEditAdditionalExpBtn = AdditionalExpGridStatusHandler.EditVisibility;
            /* ----- Grid Visibility Common Code Ended ----- */

            IsReceiptShow = false;
            IsNotCancelled = true;

            #region Booking Related Expenses Transaction
            UcBookingRelatedExpTranVM.IsVisible = true;
            #endregion Booking Related Expenses Transaction

            if (string.IsNullOrEmpty(status)) {
                IsPaymentInProgress = true;
                IsReceiptShow = true;
                return;
            } else if (status.ToLower().Equals("p")) { // In progress
                IsReceiptShow = true;
                //Service Counter Fields
                UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = true;
                UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true;
                UcStrCounterAndAccountVM.IsAccReqEnable = true;
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = true;
                UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
                UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
                UcStrCounterAndAccountVM.IsClientReqEnable = true;
                UcStrCounterAndAccountVM.IsDebitClientEnable = true;
                UcStrCounterAndAccountVM.IsDeptReqEnable = true;
                UcStrCounterAndAccountVM.IsStaffReqEnable = true;
                UcStrCounterAndAccountVM.IsOwnerEnable = true;
                UcStrCounterAndAccountVM.IsEnableDepositAmt = true;
                UcTravelPackageVM.IsEnable = true;

                // Booking Date fields
                UCDebitDateVM.IsExpenseDateEnable = true;
                UCDebitDateVM.IsDebitDateEnable = true;
                IsPaymentInProgress = true;

                //Booking Details
                IsEnableBookingDetails = true;
                IsBookingCompleted = true;
                IsEnableCurrency = false;

                //Additioanl Exp Grid
                IsEnableAdditionalExpGrid = true;

                //Voucher Grid
                IsEnableVoucherGrid = true;
            } else if (status.ToLower().Equals("c")) { // Completed
                IsPaymentInProgress = false;

                //Service Counter Fields
                UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false;
                UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true;
                UcStrCounterAndAccountVM.IsAccReqEnable = false;
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false;
                UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
                UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
                UcStrCounterAndAccountVM.IsClientReqEnable = false;
                UcStrCounterAndAccountVM.IsDebitClientEnable = false;
                UcStrCounterAndAccountVM.IsDeptReqEnable = true;
                UcStrCounterAndAccountVM.IsStaffReqEnable = true;
                UcStrCounterAndAccountVM.IsOwnerEnable = true;
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                UcTravelPackageVM.IsEnable = true;

                // Booking Date fields
                UCDebitDateVM.IsExpenseDateEnable = false;
                UCDebitDateVM.IsDebitDateEnable = false;

                //Booking Details
                IsEnableBookingDetails = false;
                IsPaymentMethod_DC = false;
                IsEnableCurrency = false;
                IsBookingCompleted = true;

                //Additioanl Exp Grid
                IsEnableAdditionalExpGrid = true;

                //Voucher Grid
                IsEnableVoucherGrid = false;

                //Debit Date Control
                UCDebitDateVM.IsCancelVisible = false;
            } else if (status.ToLower().Equals("cl") || status.ToLower().Equals("rf")) { // Cancelled
                IsNotCancelled = false;
                IsPaymentInProgress = false;
                //Service Counter Fields
                UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false;
                UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true;
                UcStrCounterAndAccountVM.IsAccReqEnable = false;
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false;
                UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
                UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
                UcStrCounterAndAccountVM.IsClientReqEnable = false;
                UcStrCounterAndAccountVM.IsDebitClientEnable = false;
                UcStrCounterAndAccountVM.IsDeptReqEnable = true;
                UcStrCounterAndAccountVM.IsStaffReqEnable = true;
                UcStrCounterAndAccountVM.IsOwnerEnable = true;
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                UcTravelPackageVM.IsEnable = false;

                // Booking Date fields
                UCDebitDateVM.IsExpenseDateEnable = false;
                UCDebitDateVM.IsDebitDateEnable = false;
                if (status.ToLower().Equals("cl")) {
                    UCDebitDateVM.IsCancelReasonEnable = true;
                }

                //Debit Date Control
                UCDebitDateVM.IsCancelVisible = true;
                if (status.ToLower().Equals("rf")) {
                    UCDebitDateVM.IsCancelDebitVisible = true;
                }

                //Booking Details
                IsEnableBookingDetails = false;
                IsPaymentMethod_DC = false;
                IsEnableCurrency = false;
                IsBookingCompleted = false;

                //Additioanl Exp Grid
                IsEnableAdditionalExpGrid = false;

                //Voucher Grid
                IsEnableVoucherGrid = false;
            } else if (status.ToLower().Equals("uq")) { // unqualified
                IsNotCancelled = false;
                IsPaymentInProgress = false;
                //Service Counter Fields
                UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false;
                UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true;
                UcStrCounterAndAccountVM.IsAccReqEnable = false;
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false;
                UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
                UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
                UcStrCounterAndAccountVM.IsClientReqEnable = false;
                UcStrCounterAndAccountVM.IsDebitClientEnable = false;
                UcStrCounterAndAccountVM.IsDeptReqEnable = true;
                UcStrCounterAndAccountVM.IsStaffReqEnable = true;
                UcStrCounterAndAccountVM.IsOwnerEnable = true;
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                UcTravelPackageVM.IsEnable = false;

                // Booking Date fields
                UCDebitDateVM.IsExpenseDateEnable = false;
                UCDebitDateVM.IsDebitDateEnable = false;

                //Debit Date Control
                UCDebitDateVM.IsCancelVisible = false;

                //Booking Details
                IsEnableBookingDetails = false;
                IsPaymentMethod_DC = false;
                IsEnableCurrency = false;
                IsBookingCompleted = false;

                //Additioanl Exp Grid
                IsEnableAdditionalExpGrid = false;

                //Voucher Grid
                IsEnableVoucherGrid = false;
            } else if (status.ToLower().Equals("dl")) {//delete
                IsucControlEnable = false;
                IsBookingDetailsEnable = false;
                IsCashTransferEnable = false;
                IsClientDetailsEnable = false;
                IsVoucherAndAdditionalEnable = false;
                IsRelatedDocumentEnable = false;

                IsShowCopy = Visibility.Hidden;
            } else {
                //Service Counter Fields
                UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false;
                UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true;
                UcStrCounterAndAccountVM.IsAccReqEnable = false;
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false;
                UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
                UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
                UcStrCounterAndAccountVM.IsClientReqEnable = false;
                UcStrCounterAndAccountVM.IsDebitClientEnable = false;
                UcStrCounterAndAccountVM.IsDeptReqEnable = true;
                UcStrCounterAndAccountVM.IsStaffReqEnable = true;
                UcStrCounterAndAccountVM.IsOwnerEnable = true;
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;

                // Booking Date fields
                UCDebitDateVM.IsExpenseDateEnable = false;
                UCDebitDateVM.IsDebitDateEnable = false;

                //Booking Details
                IsEnableBookingDetails = true;
                IsEnableCurrency = true;
                IsBookingCompleted = true;

                //Additioanl Exp Grid
                IsEnableAdditionalExpGrid = false;

                //Voucher Grid
                IsEnableVoucherGrid = false;
            }
        }

        private void OnDeleteAdditionalExpenseData(AdditionalExpensesDetails pRecord) {
            AdditionalExpensesDetails result = pRecord;
            VoucherLstData = new ObservableCollection<SeteVoucherResult>();
            ActionBookingAdditionalExpensesRt _rt = new ActionBookingAdditionalExpensesRt();
            ActionBookingAdditionalExpensesRt ActionAdditionalExpensesResultData = new ActionBookingAdditionalExpensesRt();
            ActionAdditionalExpensesResultData.pAdditionalExpenses = new GetAdditionalExpenseResult();

            Utils.SetAdditionalExpensesDetailsForDelete(result, ref ActionAdditionalExpensesResultData);
            VoucherLstData = Utils.LoadVoucherForDelete(result.wBookingRefRid, __repository);
            if (VoucherLstData != null && VoucherLstData.Count > 0) {
                ActionAdditionalExpensesResultData.pVoucherResult = VoucherLstData.ToArray();
            }
            _rt = ActionAdditionalExpensesResultData;
            _rt.bActionType = 'D';
            _rt.bMainCompNo = LoginInfo.wCompMainNo;
            _rt.bNonceToken = __nonceGuid;
            _rt.bIp = LoginInfo.wCurrentIp;

            ActionBookingAdditionalExpensesRp _rp = __repository.ActionBookingAdditionalExpenses(_rt, result.wBookingId, ActionType.DELETE);
            if (!_rp.msg.Equals("OK")) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Additional Expenses Booking", ParamIn.bActionType.ToString(), _rp.msg));
            }
            LoadAdditionalExpenseDetails(result.wBookingRefRid);
            SetAdditionalFee();
        }

        private void OnDeletePassengerInfoData(GetPassengerDetailsByBookingId_BookingResult pRecord) {
            //PassengerInfoListData.Remove(pRecord);
            int infoIndex = PassengerInfoListData.IndexOf(pRecord);
            if (infoIndex > -1) {
                PassengerInfoListData[infoIndex].wPassengerBookingStatus = "DL";
                PassengerInfoListData[infoIndex].wStatus = "T";
            }

            if (__setPassengerTravelDocList != null && __setPassengerTravelDocList.Count > 0)
                __setPassengerTravelDocList.Remove(__setPassengerTravelDocList.FirstOrDefault(r => r.wSeqNo == pRecord.wPassengerSeqNo));
            IsDirty = true;
        }

        private void OnDeleteVoucherData(SeteVoucherResult pRecord) {
            if (VoucherLstData != null && pRecord != null) {
                VoucherLstData.Remove(pRecord);
                pRecord.wStatus = "T";
                RemoveVoucherLstData.Add(pRecord);
                IsDirty = true;
            }
        }

        private async void OpenRelatedCashTransfer() {
            if (BookingResultData.RowID > 0) {
                GetCashTransferByBookingResult _item = new GetCashTransferByBookingResult() { wOutAgentCodeIn = BookingResultData.wDebitAgentCodeIn, wCrtDt = BookingResultData.wDebitDt };
                ModelBase _param = new ModelBase() { bData = _item, bFunctionCd = FunctionCd, bRowID = BookingResultData.RowID, bRefNo = "" };
                CreatePopup(typeof(UcRelatedCashTransferView), "", _param, true);
                if (!string.IsNullOrEmpty(_param.bRefNo) && ReceiptNo != _param.bRefNo)
                    ReceiptNo = _param.bRefNo;
                UcCashTransferVM.BookingRid = BookingResultData.RowID;
                await UcCashTransferVM.LoadData();
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveHeliBookingFirst);
            }
        }

        private void RemoveVoucher(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "VOUCHERLST");
            }
        }

        private AdditionalExpensesResult[] SetAdditionalExpensesList() {
            List<AdditionalExpensesResult> additionalExpenseResult = new List<AdditionalExpensesResult>();
            AdditionalExpensesResult objAdditionalExpensesResult;

            if (ucAdditionalExpensesLstVM != null && ucAdditionalExpensesLstVM.AdditionalExpensesList != null && ucAdditionalExpensesLstVM.AdditionalExpensesList.Count > 0) {
                foreach (AdditionalExpensesDetails result in ucAdditionalExpensesLstVM.AdditionalExpensesList) {
                    objAdditionalExpensesResult = new AdditionalExpensesResult();
                    objAdditionalExpensesResult.SetAdditionalExpenses = new SetAdditionalExpensesResult();

                    objAdditionalExpensesResult.SetAdditionalExpenses.RowID = result.RowID;
                    objAdditionalExpensesResult.SetAdditionalExpenses.PaymentMethodName = result.PaymentMethodName;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wBookingRid = result.wBookingId;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wBookingRefRid = result.wBookingRefRid;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wCost = result.wCost;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wCrtBy = result.wCrtBy;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wCrtDt = result.wCrtDt;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wCurrcode = result.wCurrcode;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wExpAmt = result.wExpAmt;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wExpenseSubtype = result.wExpenseSubtype;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wExpenseSubtypeName = result.wExpenseSubtypeName;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wExpenseType = result.wExpenseType;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wExpenseTypeName = result.wExpenseTypeName;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wIsUseBlackCard = result.wIsUseBlackCard == 'Y' ? 'Y' : 'N';
                    objAdditionalExpensesResult.SetAdditionalExpenses.wOrderNo = result.wOrderNo;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wPaymentMethod = result.wPaymentMethod;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wReceiptNo = result.wReceiptNo;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wRemark = result.wRemarks;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wSeqNo = result.wSeqNo;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wBookingStatus = result.wBookingStatus;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wStatusName = result.wStatusName;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wTotalAmt = result.wTotalAmt;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wUpdBy = result.wUpdBy;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wUpdDt = result.wUpdDt;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wSpaRid = result.wSpaRid;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wRestaurantRid = result.wRestaurantRid;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wTravelAgencyRid = result.wTravelAgencyRid;
                    if (result.pAdditionalExpensesServiceCounter != null) {
                        objAdditionalExpensesResult.wSetBookingResult = SetBookingDetailsFromAdditionalExpensesServiceCounter(result.pAdditionalExpensesServiceCounter);

                        if (objAdditionalExpensesResult.wSetBookingResult.RowID == 0) {
                            if (result.wBookingRefRid == 0) {
                                objAdditionalExpensesResult.wSetBookingResult.RowID = result.RowID;
                            } else {
                                objAdditionalExpensesResult.wSetBookingResult.RowID = result.wBookingRefRid;
                            }
                        }
                        // Set cancel reson and date
                        if (result.wBookingStatus == "CL" || result.wBookingStatus == "RF") {
                            objAdditionalExpensesResult.wSetBookingResult.wCancelDt = result.wCancelDt;
                            objAdditionalExpensesResult.wSetBookingResult.wCancelReasonCd = result.wCancelReason;
                            objAdditionalExpensesResult.wSetBookingResult.wOtherReason = (result.wOtherReason == null ? string.Empty : result.wOtherReason);
                        }
                    }

                    List<SeteVoucherResult> setVoucherList = new List<SeteVoucherResult>();
                    if (result.pVoucherList != null) {
                        foreach (VoucherDetails item in result.pVoucherList) {
                            SeteVoucherResult objVoucher = new SeteVoucherResult();
                            objVoucher.RowID = result.RowID;
                            objVoucher.wVoucherRid = item.wVoucherRid;
                            objVoucher.wVoucherNo = item.wVoucherNo;
                            objVoucher.wVoucherType = item.wVoucherType;
                            objVoucher.wAmount = item.wAmount;
                            objVoucher.wServiceCounterName = item.wServiceCounterName;
                            objVoucher.wServiceCounterRid = item.wServiceCounterRid;
                            objVoucher.wLineGrp = item.wLineGrp;//CurrentLineGrp;
                            objVoucher.wCurrCode = item.wCurrCode;
                            objVoucher.wRemark = item.wRemark;
                            objVoucher.wTicketType = item.wVoucherType;
                            objVoucher.wSeqNo = 1;
                            objVoucher.wStatus = item.wStatus;
                            objVoucher.wCrtDt = item.wCrtDt;
                            objVoucher.wCrtBy = item.wCrtBy;
                            objVoucher.wUpdBy = item.wUpdBy;
                            objVoucher.wUpdDt = item.wUpdDt;
                            if (result != null && result.wBookingRefRid > 0) {
                                objVoucher.wBookingRid = result.wBookingRefRid;
                            }
                            setVoucherList.Add(objVoucher);
                        }
                    }
                    objAdditionalExpensesResult.wSeteVoucherList = setVoucherList.ToArray();
                    additionalExpenseResult.Add(objAdditionalExpensesResult);
                }
            }
            return additionalExpenseResult.ToArray();
        }

        private void SetAdditionalFee() {
            if (BookingTourResultData != null) {
                BookingTourResultData.wAdditionalExp = 0;
                if (ucAdditionalExpensesLstVM.AdditionalExpensesList != null && ucAdditionalExpensesLstVM.AdditionalExpensesList.Count > 0) {
                    var _additionalExpensesLst = ucAdditionalExpensesLstVM.AdditionalExpensesList.Where(a => a.wBookingStatus.ToUpper().Equals("C") || a.wBookingStatus.ToUpper().Equals("P"));
                    if (_additionalExpensesLst != null) {
                        BookingTourResultData.wAdditionalExp = _additionalExpensesLst.Sum(a => a.wTotalAmt);
                    }
                }
            }
        }

        private void SetBookingDetailObject() {
            long _rowId = BookingResultData.RowID;
            string _refno = BookingResultData.wRefNo;
            Int64 _travelPackageId = BookingResultData.wTravePkgRid;
            BookingResultData = new GetBookingResult();
            BookingResultData.RowID = _rowId;
            BookingResultData.wRefNo = _refno;
            BookingResultData.wTravePkgRid = _travelPackageId;
            BookingResultData.wGUID = Guid.NewGuid();
            BookingResultData.wBookingType = "TOUR";// booking type is TOUR need to modified with enum or mLookup table

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitStrCounter))
                BookingResultData.wDebitCounterRid = Convert.ToInt64(UcStrCounterAndAccountVM.wDebitStrCounter);

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wReqStrCounter))
                BookingResultData.wReqCounterRid = Convert.ToInt64(UcStrCounterAndAccountVM.wReqStrCounter);

            BookingResultData.wReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested;

            BookingResultData.wDebitAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount;
            BookingResultData.wApprovalAgentCodeIn = UcStrCounterAndAccountVM.wOwnerCode; // need to change Acount Owner/Authorizier - query how to get

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wClientRequested))
                BookingResultData.wReqCustomerRid = Convert.ToInt64(UcStrCounterAndAccountVM.wClientRequested);

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitClientAccount))
                BookingResultData.wDebitCustomerRid = Convert.ToInt64(UcStrCounterAndAccountVM.wDebitClientAccount);

            BookingResultData.wReqDepartment = UcStrCounterAndAccountVM.wDepartmentRequested;

            //if (UcStrCounterAndAccountVM.IsEnable) {
            //    if ((!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wStaffRequested)) && UcStrCounterAndAccountVM.StaffReqLst != null && UcStrCounterAndAccountVM.StaffReqLst.Count > 0) {
            //        string staffSelected = UcStrCounterAndAccountVM.cmbStaffReqText;
            //        var staff = UcStrCounterAndAccountVM.StaffReqLst.FirstOrDefault(obj => obj.wCName == staffSelected);
            //        if (staff != null)
            //            BookingResultData.wReqUserRid = Convert.ToInt64(staff.RowID);
            //    }
            //} else {
            //    BookingResultData.wReqUserRid = Convert.ToInt64(UcStrCounterAndAccountVM.wStaffRequested);
            //}

            BookingResultData.wReqUserRid = UcStrCounterAndAccountVM.wStaffRequested == "" ? 0 : Convert.ToInt64(UcStrCounterAndAccountVM.wStaffRequested);
            BookingResultData.wAsstBooker = UcStrCounterAndAccountVM.ComboText;
            BookingResultData.wAssBookerTel = UcStrCounterAndAccountVM.wAssistantBookerPhn;
            //BookingResultData.wEventCodeRid = UcStrCounterAndAccountVM.wEventCodeRid;

            BookingResultData.wDeptFollwedCd = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDeptFollwedCd) ? string.Empty : UcStrCounterAndAccountVM.wDeptFollwedCd;
            BookingResultData.wStaffTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wStaffTelephone) ? string.Empty : UcStrCounterAndAccountVM.wStaffTelephone;
            BookingResultData.wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? UcStrCounterAndAccountVM.wStaffFollwedRid : -1;
            BookingResultData.wAsstBookerEmail = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wAsstBookerEmail) ? string.Empty : UcStrCounterAndAccountVM.wAsstBookerEmail;
            BookingResultData.wOwnerAuthTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wOwnerAuthTelephone) ? string.Empty : UcStrCounterAndAccountVM.wOwnerAuthTelephone;
            BookingResultData.wOtherReason = string.Empty;
            BookingResultData.wDepositAmt = UcStrCounterAndAccountVM.wDepositAmt;
            BookingResultData.wDepositDebitDt = UcStrCounterAndAccountVM.wDepositDebitDate;

            if (UCDebitDateVM.IsEnable) {
                BookingResultData.wDebitDt = (DateTime)UCDebitDateVM.wDebitDate;
                BookingResultData.wExpDt = (DateTime)UCDebitDateVM.wExpenseDateTime;

                if ((BookingTourResultData.wBookingStatus == "CL" || BookingTourResultData.wBookingStatus == "RF")) {
                    BookingResultData.wCancelDt = (DateTime)UCDebitDateVM.wCancelDate;
                    BookingResultData.wCancelReasonCd = UCDebitDateVM.wCancelReason;
                    BookingResultData.wCancelBy = LoginInfo.wUserRid;
                    BookingResultData.wOtherReason = UCDebitDateVM.wOtherReason == null ? string.Empty : UCDebitDateVM.wOtherReason;

                    if (BookingTourResultData.wBookingStatus == "RF") {
                        BookingResultData.wCancelDebitDt = (DateTime)UCDebitDateVM.wCancelDebitDate;
                    }
                }
            }
        }

        private SetBookingResult SetBookingDetailsFromAdditionalExpensesServiceCounter(AdditionalExpenseServiceCounter pAdditionalExpensesServiceCounter) {
            SetBookingResult wSetBookingResult = new SetBookingResult();
            if (pAdditionalExpensesServiceCounter != null) {
                wSetBookingResult = new SetBookingResult {
                    wAgentCode = pAdditionalExpensesServiceCounter.wAgentCode1,
                    wBookingType = "ADDITIONALEXPENSES",
                    wDebitCounterRid = !string.IsNullOrEmpty(pAdditionalExpensesServiceCounter.wDebitStrCounter) ? Convert.ToInt64(pAdditionalExpensesServiceCounter.wDebitStrCounter) : 0,
                    wReqCounterRid = !string.IsNullOrEmpty(pAdditionalExpensesServiceCounter.wReqStrCounter) ? Convert.ToInt64(pAdditionalExpensesServiceCounter.wReqStrCounter) : 0,
                    wReqAgentCodeIn = pAdditionalExpensesServiceCounter.wAccountRequested,
                    wDebitAgentCodeIn = pAdditionalExpensesServiceCounter.wDebitAccount,
                    wApprovalAgentCodeIn = !string.IsNullOrEmpty(pAdditionalExpensesServiceCounter.wOwnerCode) ? pAdditionalExpensesServiceCounter.wOwnerCode : string.Empty,
                    wReqCustomerRid = !string.IsNullOrEmpty(pAdditionalExpensesServiceCounter.wClientRequested) ? Convert.ToInt64(pAdditionalExpensesServiceCounter.wClientRequested) : 0,
                    wDebitCustomerRid = !string.IsNullOrEmpty(pAdditionalExpensesServiceCounter.wDebitClientAccount) ? Convert.ToInt64(pAdditionalExpensesServiceCounter.wDebitClientAccount) : 0,
                    wReqDepartment = pAdditionalExpensesServiceCounter.wDepartmentRequested,
                    wReqUserRid = !string.IsNullOrEmpty(pAdditionalExpensesServiceCounter.wStaffRequested) ? Convert.ToInt64(pAdditionalExpensesServiceCounter.wStaffRequested) : 0,
                    wAsstBooker = pAdditionalExpensesServiceCounter.wAssistantBooker,
                    wAssBookerTel = pAdditionalExpensesServiceCounter.wAssistantBookerPhn,
                    wDebitDt = pAdditionalExpensesServiceCounter.wDebitDate != null ? Convert.ToDateTime(pAdditionalExpensesServiceCounter.wDebitDate) : RollsMary.Share.Utils.Now,
                    wExpDt = pAdditionalExpensesServiceCounter.wExpDt != null ? Convert.ToDateTime(pAdditionalExpensesServiceCounter.wExpDt) : RollsMary.Share.Utils.Now,
                    wEventCodeRid = pAdditionalExpensesServiceCounter.wEventCodeRid,
                    wTravePkgRid = pAdditionalExpensesServiceCounter.wTravePkgRid,
                    wDeptFollwedCd = pAdditionalExpensesServiceCounter.wDeptFollwedCd,
                    wStaffFollwedRid = pAdditionalExpensesServiceCounter.wStaffFollwedRid,
                    wStaffTelephone = pAdditionalExpensesServiceCounter.wStaffTelephone,
                    wAsstBookerEmail = pAdditionalExpensesServiceCounter.wAsstBookerEmail,
                    wOwnerAuthTelephone = pAdditionalExpensesServiceCounter.wOwnerAuthTelephone
                };
            }
            return wSetBookingResult;
        }

        private void SetBookingTourgDetails(GetBookingTourGuideResult result) {
            if (result != null) {
                ActionTourBookingResultData.pBookingTourResult = new GetBookingTourGuideResult {
                    RowID = result.RowID,
                    wBookingRid = result.wBookingRid,
                    wTravelAgencyRid = result.wTravelAgencyRid,
                    wOrderNo = result.wOrderNo,
                    wBookingStatus = result.wBookingStatus == "C" ? "RF" : "CL",
                    wCurrCode = result.wCurrCode,
                    wTotalAmt = result.wTotalAmt,
                    wLang = result.wLang,
                    wStatus = 'A',
                    wCrtDt = RollsMary.Share.Utils.Now,
                    wCrtBy = base.UpdateUserRid ?? 0,
                    //wUpdBy = (long)LoginInfo.wUserRid,
                    wUpdBy = base.UpdateUserRid ?? 0,
                    wUpdDt = RollsMary.Share.Utils.Now,
                    wIsUseBlackCard = 'N'
                };
            }
        }

        private SetPassengerDetailsResult[] SetPassengerData() {
            List<SetPassengerDetailsResult> _passengerDetailsList = new List<SetPassengerDetailsResult>();
            if (PassengerInfoListData != null && PassengerInfoListData.Count > 0) {
                foreach (GetPassengerDetailsByBookingId_BookingResult result in PassengerInfoListData) {
                    SetPassengerDetailsResult _passengerDetailsResult = new SetPassengerDetailsResult();
                    _passengerDetailsResult.wBookingRid = result.wBookingRid;
                    _passengerDetailsResult.wRoomBookingRid = -1;
                    _passengerDetailsResult.wCasinoCardRid = -1;
                    _passengerDetailsResult.RowID = result.RowID;
                    _passengerDetailsResult.wPersonRid = result.wPersonRid;
                    _passengerDetailsResult.wPersonTravelDocRid = -1;
                    _passengerDetailsResult.wTakeOffDt = result.wTakeOffDt;
                    _passengerDetailsResult.wClientTicketNo = string.Empty;
                    _passengerDetailsResult.wStatus = string.IsNullOrEmpty(result.wStatus) ? "A" : result.wStatus;
                    _passengerDetailsResult.wPassengerBookingStatus = result.wPassengerBookingStatus;
                    _passengerDetailsResult.wAirTicketBookingRid = -1;
                    _passengerDetailsResult.wAirTicketGroupBookingRid = -1;
                    _passengerDetailsResult.wDestination = string.Empty;
                    _passengerDetailsResult.wRemark = (string.IsNullOrEmpty(result.wRemark) ? string.Empty : result.wRemark);
                    _passengerDetailsResult.wCheckInServiceBookingRid = -1;
                    _passengerDetailsResult.wDepartFlightNo = string.Empty;
                    _passengerDetailsResult.wAirlineId = string.Empty;
                    _passengerDetailsResult.wPrivatePlaneBookingId = -1;
                    _passengerDetailsResult.wRequesterAcc = result.wRequesterAcc > 0 ? result.wRequesterAcc : -1;
                    _passengerDetailsResult.wClientBookingId = -1;
                    //_passengerDetailsResult.wUpdBy = LoginInfo.wUserRid.GetValueOrDefault(-1);
                    _passengerDetailsResult.wUpdBy = base.UpdateUserRid ?? 0;
                    _passengerDetailsResult.wUpdDt = RollsMary.Share.Utils.Now;
                    _passengerDetailsResult.wCrtBy = LoginInfo.wUserRid.GetValueOrDefault(-1);
                    _passengerDetailsResult.wCrtDt = RollsMary.Share.Utils.Now;
                    _passengerDetailsResult.wType = PASSENGER_TYPE.TOURGUIDE;
                    _passengerDetailsResult.wAmount = 0;
                    _passengerDetailsResult.wCost = 0;
                    _passengerDetailsResult.wIsValidDateLessThanSixMnth = result.wIsValidDateLessThanSixMnth == '\0' ? 'N' : 'Y';
                    _passengerDetailsResult.wRefRid = result.wRefRid;
                    _passengerDetailsResult.wPassengerSeqNo = result.wPassengerSeqNo;
                    _passengerDetailsResult.wCancelBy = result.wCancelBy;
                    _passengerDetailsResult.wCancelDebitDt = result.wCancelDebitDt;
                    _passengerDetailsResult.wCancelDt = result.wCancelDt;
                    _passengerDetailsResult.wChangeOrderCount = 0;
                    _passengerDetailsResult.wCancelReasonCd = string.IsNullOrWhiteSpace(result.wCancelReasonCd) ? string.Empty : result.wCancelReasonCd;
                    _passengerDetailsResult.wIsWaiting = 'N';
                    _passengerDetailsResult.wRouteRid = -1;
                    _passengerDetailsResult.wOrderNo = string.IsNullOrWhiteSpace(result.wCheckInServiceOrderNo) ? string.Empty : result.wCheckInServiceOrderNo;
                    _passengerDetailsResult.wOtherReason = string.IsNullOrWhiteSpace(result.wOtherReason) ? string.Empty : result.wOtherReason;
                    ///如果大单状态是 完成  小单的状态 也要变为 完成
                    _passengerDetailsResult.wPassengerBookingStatus = BookingTourResultData.wBookingStatus == "C" ? "C" : result.wPassengerBookingStatus;
                    _passengerDetailsList.Add(_passengerDetailsResult);
                }
            }
            return _passengerDetailsList.ToArray();
        }

        private void ShowAddionalExpInProgressMsg(bool pDisplayMsg = false) {
            if (TourGuideStatus == "C" && ucAdditionalExpensesLstVM != null && ucAdditionalExpensesLstVM.AdditionalExpensesList != null && ucAdditionalExpensesLstVM.AdditionalExpensesList.Count > 0) {
                List<AdditionalExpensesDetails> _additionalExpensesList = ucAdditionalExpensesLstVM.AdditionalExpensesList.ToList().FindAll(x => x.wBookingStatus == "P");
                if (_additionalExpensesList != null && _additionalExpensesList.Count > 0) {
                    if (pDisplayMsg)
                        ShowMessage(DialogType.Information, string.Format(Lang.Msg_AdditionalExpensesInInProgress, _additionalExpensesList.Count));
                    else
                        AddionalExpInProgressMsg = string.Format(Lang.Msg_AdditionalExpensesInInProgress, _additionalExpensesList.Count);
                } else
                    AddionalExpInProgressMsg = string.Empty;
            } else
                AddionalExpInProgressMsg = string.Empty;
        }
        #endregion PRIVATE FUNCTIONS

        #region PUBLIC FUNCTIONS
        public void SetDefualtValue(ActionBookingTourRt rt) {
            string tempStatus = rt.pBookingTourResult?.wBookingStatus ?? "P";
            if (tempStatus == "P" || tempStatus == "RF" || tempStatus == "CL" || tempStatus == "UQ") {
                rt.pBookingResult.wReqDepartment = (rt.pBookingResult.wReqDepartment = rt.pBookingResult.wReqDepartment ?? "") == "" ? "0" : rt.pBookingResult.wReqDepartment;
                rt.pBookingTourResult.wPaymentMethod = (rt.pBookingTourResult.wPaymentMethod = rt.pBookingTourResult.wPaymentMethod ?? "DA") == "" ? "DA" : rt.pBookingTourResult.wPaymentMethod;
                rt.pBookingTourResult.wOrderNo = string.IsNullOrEmpty(rt.pBookingTourResult.wOrderNo.Trim()) ? "0" : rt.pBookingTourResult.wOrderNo;
                rt.pBookingTourResult.wTravelAgencyRid = rt.pBookingTourResult.wTravelAgencyRid <= 0 ? 1 : rt.pBookingTourResult.wTravelAgencyRid;
                rt.pBookingTourResult.wRegion = (rt.pBookingTourResult.wRegion = rt.pBookingTourResult.wRegion ?? "MFM") == "" ? "MEM" : rt.pBookingTourResult.wRegion;
                rt.pBookingTourResult.wCurrCode = (rt.pBookingTourResult.wCurrCode = rt.pBookingTourResult.wCurrCode ?? "HKD") == "" ? "HKD" : rt.pBookingTourResult.wCurrCode;
            }
        }
        #endregion PUBLIC FUNCTIONS
    }
}