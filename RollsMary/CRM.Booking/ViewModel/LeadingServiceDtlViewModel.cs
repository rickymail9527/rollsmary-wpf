using CRM.Booking.BookingReceipt;
using CRM.Booking.BookingService;
using CRM.Booking.Helper;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Booking.View.UserControls;
using CRM.Booking.ViewModel.UserControls;
using CRM.Share.Global.Constants;
using CRM.Share.Model;
using CRM.Share.ShareService;
using CRM.Share.View;
using CRM.Share.View.Popup;
using CRM.Share.ViewModel.UserControls;
using GalaSoft.MvvmLight.Command;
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

    internal class LeadingServiceDtlViewModel : BookingBase {
        #region CLEANUP
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucStrCounterAndAccountVM != null) {
                __ucStrCounterAndAccountVM.PropertyChanged -= __ucStrCounterAndAccountVM_PropertyChanged;
                __ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged -= __ucStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                __ucStrCounterAndAccountVM.Cleanup();
            }

            if (__ucAdditionalExpensesLstVM != null) {
                __ucAdditionalExpensesLstVM.PropertyChanged -= __ucAdditionalExpensesLstVM_PropertyChanged;
                __ucAdditionalExpensesLstVM.Cleanup();
            }
            if (_uCDebitDateVM != null) {
                _uCDebitDateVM.PropertyChanged -= _uCDebitDateVM_PropertyChanged;
                _uCDebitDateVM.Cleanup();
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

            if (__ucCashTransferVM != null) {
                __ucCashTransferVM.PropertyChanged -= __ucCashTransferVM_PropertyChanged;
                __ucCashTransferVM.Cleanup();
                __ucCashTransferVM = null;
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<LeadingServiceDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private GetBookingLeadingResult __oldLeadingResult;
        private GetBookingResult __oldBookingResult;
        private IBookingRepository __repository;
        private ObservableCollection<SeteVoucherResult> __oldVoucherLstData;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __original_Status = string.Empty;
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        private ActionBookingLeadingRt __actionLeadingBookingResultData;
        public ActionBookingLeadingRt ActionLeadingBookingResultData {
            get { return __actionLeadingBookingResultData; }
            set {
                Set(() => ActionLeadingBookingResultData, ref __actionLeadingBookingResultData, value);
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
                RaisePropertyChanged("ActionBookingTravelPkgResultData");
            }
        }

        private AdditionalExpensesDetails __additionalExpense;
        public AdditionalExpensesDetails AdditionalExpense {
            get { return this.__additionalExpense; }
            set {
                Set(() => AdditionalExpense, ref __additionalExpense, value);
            }
        }

        private bool __isAdditionaEnable = true;
        public bool IsAdditionaEnable {
            get { return this.__isAdditionaEnable; }
            set {
                Set(() => IsAdditionaEnable, ref __isAdditionaEnable, value);
            }
        }

        private bool __isAdditionalExpCancel = false;
        public bool IsAdditionalExpCancel {
            get { return this.__isAdditionalExpCancel; }
            set {
                Set(() => IsAdditionalExpCancel, ref __isAdditionalExpCancel, value);
            }
        }

        private bool __isBookingEnable = true;
        public bool IsBookingEnable {
            get { return this.__isBookingEnable; }
            set {
                Set(() => IsBookingEnable, ref __isBookingEnable, value);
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

        private bool __isucCounterEnable = true;
        public bool IsucCounterEnable {
            get { return this.__isucCounterEnable; }
            set {
                Set(() => IsucCounterEnable, ref __isucCounterEnable, value);
            }
        }

        private bool __isUpdatingText;
        public bool IsUpdatingText {
            get {
                return __isUpdatingText;
            }
            set {
                Set(() => IsUpdatingText, ref __isUpdatingText, value);
            }
        }

        private bool __isVoucherEnable = true;
        public bool IsVoucherEnable {
            get { return this.__isVoucherEnable; }
            set {
                Set(() => IsVoucherEnable, ref __isVoucherEnable, value);
            }
        }

        private bool _isBookingCompleted = true;
        public bool IsBookingCompleted {
            get { return this._isBookingCompleted; }
            set {
                Set(() => IsBookingCompleted, ref _isBookingCompleted, value);
            }
        }

        private decimal? __totalAmount = 0;
        public decimal? TotalAmount {
            get { return __totalAmount; }
            set {
                Set(() => TotalAmount, ref __totalAmount, value);
                CalculateExpAmt();
            }
        }

        private GetBookingLeadingResult __bookingLeadingResultData;
        public GetBookingLeadingResult BookingLeadingResultData {
            get { return __bookingLeadingResultData; }
            set {
                Set(() => BookingLeadingResultData, ref __bookingLeadingResultData, value);
            }
        }

        private GetBookingResult __bookingResultData;
        public GetBookingResult BookingResultData {
            get { return __bookingResultData; }
            set {
                Set(() => BookingResultData, ref __bookingResultData, value);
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

        private ICommand __addVoucherCmd;
        public ICommand AddVoucherCmd {
            get {
                if (__addVoucherCmd == null) {
                    __addVoucherCmd = new RelayCommand(() => AddVoucher());
                }
                return __addVoucherCmd;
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

        private ICommand __openRelatedCashTransferCommand;
        public ICommand OpenRelatedCashTransferCommand {
            get {
                if (__openRelatedCashTransferCommand == null) {
                    __openRelatedCashTransferCommand = new RelayCommand(() => OpenRelatedCashTransfer());
                }
                return __openRelatedCashTransferCommand;
            }
        }

        private List<Option> __statusLst;
        public List<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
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

        private Option __selectedRegion;
        public Option SelectedRegion {
            get {
                return __selectedRegion;
            }
            set {
                Set(() => SelectedRegion, ref __selectedRegion, value);
                if (BookingLeadingResultData != null) {
                    BookingLeadingResultData.wRegion = value != null ? value.Key : string.Empty;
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
                if (BookingLeadingResultData != null) {
                    if (value != null) { BookingLeadingResultData.wTravelAgencyRid = long.Parse(value.Key); }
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

        private string __currencyText;
        public string CurrencyText {
            get {
                return __currencyText;
            }
            set {
                Set(() => CurrencyText, ref __currencyText, value);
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
                        BookingLeadingResultData.wExpenseAmt = 0;
                        break;

                    case "DA": //Debit in account
                    case "ST-CASH": //Sun Travel-Cash
                    case "ST-AP": //Sun Travel-Alipay
                    case "ST-BT": //Sun Travel-Bank Transfer
                    case "ST-CC": //Sun Travel-Credit Card
                        BookingLeadingResultData.wExpenseAmt = BookingLeadingResultData.wTotalAmt;
                        break;

                    case "GC": //Gifts from company
                        BookingLeadingResultData.wExpenseAmt = BookingLeadingResultData.wTotalAmt;
                        break;

                    default:
                        BookingLeadingResultData.wExpenseAmt = 0;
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

        private string __ReceiptNo;
        public string ReceiptNo {
            get { return __ReceiptNo; }
            set {
                Set(() => ReceiptNo, ref __ReceiptNo, value);
            }
        }

        private string __selectedGiftReasonCd = "";
        public string SelectedGiftReasonCd {
            get { return this.__selectedGiftReasonCd; }
            set {
                Set(() => SelectedGiftReasonCd, ref __selectedGiftReasonCd, value);
            }
        }

        private string __supplierText;
        public string SupplierText {
            get {
                return __supplierText;
            }
            set {
                Set(() => SupplierText, ref __supplierText, value);
            }
        }

        private string _leadingServicestatus;
        public string LeadingServiceStatus {
            get { return this._leadingServicestatus; }
            set {
                Set(() => LeadingServiceStatus, ref _leadingServicestatus, value);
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


        private string _statusName;
        public string StatusName {
            get { return this._statusName; }
            set {
                Set(() => StatusName, ref _statusName, value);
                //LockUnLockFields(LeadingServiceStatus);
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
                RaisePropertyChanged("ucAdditionalExpensesLstVM");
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

        private UcDebitDateViewModel _uCDebitDateVM;
        public UcDebitDateViewModel UCDebitDateVM {
            get {
                //Load when using control
                if (_uCDebitDateVM == null) {
                    _uCDebitDateVM = new UcDebitDateViewModel();
                    _uCDebitDateVM.PropertyChanged += _uCDebitDateVM_PropertyChanged;
                }
                return _uCDebitDateVM;
            }
            set {
                Set(() => UCDebitDateVM, ref _uCDebitDateVM, value);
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

                RaisePropertyChanged("UcStrCounterAndAccountVM");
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
        #endregion PROPERTY

        #region CONSTRUCTOR
        public LeadingServiceDtlViewModel(IBookingRepository pbookingRepository) {
            __repository = pbookingRepository;
            __oldLeadingResult = new GetBookingLeadingResult();
            __oldVoucherLstData = new ObservableCollection<SeteVoucherResult>();
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        protected override long? BookingRefRid => this.BookingLeadingResultData?.wBookingRid;

        protected override GetBookingReceiptRt GetBookingReceiptRt() {
            return new GetBookingReceiptRt {
                FunctionCd = this.FunctionCd,
                CustomerName = this.UcStrCounterAndAccountVM.wOwnerName,
                CustomerPhone = this.UcStrCounterAndAccountVM.wOwnerAuthTelephone,
                CreateUsrName = this.BookingLeadingResultData.wCreatedByCName,
                ReceitNo = this.BookingLeadingResultData.wRefNo, //發票單號為eBooking.wRefNo
                CurrencyType = this.BookingLeadingResultData.wCurrCode,
                PayMethod = this.PaymentMethodLst.FirstOrDefault(item => item.Key == this.PaymentMethod)?.Title?.Replace($"{this.PaymentMethod} - ", ""),
                Bookings = new BookingRt[] {
                    new BookingRt {
                        BookingRid = this.BookingRefRid,
                        BookingRefNo = this.BookingLeadingResultData.wRefNo,
                        BookingType = Lang.typeLEADINGSERVICE_Core,
                        UnitPrice = this.TotalAmount,
                        Quantity = 1,
                        DebitDate = this.UCDebitDateVM.wDebitDate,
                        Contents = new BookingLeadingServiceInfo[] {
                            new BookingLeadingServiceInfo {
                                Region = this.SelectedRegion?.Title.Replace($"{this.SelectedRegion.Key} - ", "") + Lang.wBookingLeadingService,
                                NoOfPolice = this.BookingLeadingResultData.wNoofPolice
                            }
                        }
                    }
                }
            };
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                if (__oldLeadingResult != null) {
                    if (__oldLeadingResult.wOrderNo != BookingLeadingResultData.wOrderNo ||
                       __oldLeadingResult.wLang != BookingLeadingResultData.wLang ||
                       __oldLeadingResult.wNoofPolice != BookingLeadingResultData.wNoofPolice ||
                       __oldLeadingResult.wStartDt != BookingLeadingResultData.wStartDt ||
                       __oldLeadingResult.wTotalCost != BookingLeadingResultData.wTotalCost ||
                       __oldLeadingResult.wRemark != BookingLeadingResultData.wRemark ||
                       __oldLeadingResult.wUseBlackCard != BookingLeadingResultData.wUseBlackCard ||
                       __oldLeadingResult.wBookingStatus != BookingLeadingResultData.wBookingStatus)
                        IsDirty = true;
                }
            }
            return base.Before_CloseCommand();
        }

        public override bool Before_SaveCommand() {
            if (!BeforeSaveBookingResult()) {
                return false;
            } else if (!BeforeSaveBookingLeadingResult()) {
                return false;
            } else if (!BeforeSaveVoucherResult()) {
                return false;
            }

            ShowAddionalExpInProgressMsg(true);

            return base.Before_SaveCommand();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            IsAdditionalExpCancel = false;
            if (pRtn != null) {
                if (string.Equals(pFunctionCd, "VOUCHERLST") && ((string.IsNullOrEmpty(pRtn.bFunctionCd)) || (!pRtn.bFunctionCd.ToLower().Equals("additionalexpensedtl")))) {
                    AddVoucherLstData(pRtn);
                }
            }
            if (pRtnType == PopupResultType.Cancel && string.Equals(pFunctionCd, "ADDITIONALEXPENSEDTL")) {
                IsAdditionalExpCancel = true;
            }
        }

        public async override void Preload() {
            //Convert GetBookingLeading_MasterResult to GetBookingLeadingResult, which come from worklog
            if (ParamIn.bActionType == ActionType.UPDATE && ParamIn.bPageActionType?.Equals("WorkLogLst") == true)
                ParamIn.bData = Utils.CopyTo<object, GetBookingLeadingResult>(ParamIn.bData);

            //工作日誌、不達標【相關訂務】
            if (ParamIn.bActionType == ActionType.UPDATE && new[] { "TaskSheetDtl", "UnqualifiedDtl" }.Contains(ParamIn.bPageActionType?.ToString())) {
                ParamIn.bData = null;
                var result = await Task.Factory.StartNew(() => this.__repository.GetBookingLeading(new GetBookingLeadingRt {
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

            ActionLeadingBookingResultData = new ActionBookingLeadingRt() { bIp = LoginInfo.wCurrentIp };
            ActionLeadingBookingResultData.pBookingLeadingResult = new GetBookingLeadingResult();
            __oldBookingResult = new GetBookingResult();

            List<Task> _taskList = new List<Task>();
            _taskList.Add(Task.Factory.StartNew(() => LoadData()));
            Task.WaitAll(_taskList.ToArray());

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
            BookingLeadingResultData = new GetBookingLeadingResult();
            RemoveVoucherLstData = new ObservableCollection<SeteVoucherResult>();
            IsVisAddMode = Visibility.Collapsed;
            IsShowCopy = Visibility.Hidden;
            BookingLeadingResultData.wRegion = "MNL";
            if (!string.IsNullOrEmpty(BookingLeadingResultData.wRegion) && RegionLst != null && RegionLst.Count > 0) {
                if (RegionLst.Where(dl => dl.Key == BookingLeadingResultData.wRegion).FirstOrDefault() != null)
                    IsUpdatingText = true;
                SelectedRegion = RegionLst.Where(dl => dl.Key == BookingLeadingResultData.wRegion).FirstOrDefault();
            }
            if (ParamIn.bPageActionType != null && ParamIn.bPageActionType.Equals("LeadingServiceTravelPackage")) {
                if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                    EnableHeliFieldsForTravelPkg();
                    if (ParamIn != null && ParamIn.bData != null) {
                        PaymentMethod = "DA";
                        //BookingLeadingResultData.wCurrCode = SysInfo.mServiceCounter.Where(x => x.RowID == LoginInfo.wServiceCounterRid).Select(y => y.wCurrCode).FirstOrDefault();
                        //if (BookingLeadingResultData.wCurrCode == null) {
                        BookingLeadingResultData.wCurrCode = "HKD";
                        //}
                        __oldLeadingResult.wCurrCode = BookingLeadingResultData.wCurrCode;
                        __oldLeadingResult.wRegion = "MNL";
                        ActionBookingTravelPkgResultData = (ParamIn.bData as ActionBookingTravelPackageRt);
                        if (ActionBookingTravelPkgResultData != null) {
                            UcTravelPackageVM.wTravePkgRid = ActionBookingTravelPkgResultData.pBookingTravelPackageResult.RowID.ToString();
                            BookingResultData.wTravePkgRid = ActionBookingTravelPkgResultData.pBookingTravelPackageResult.RowID;
                            await LoadBookingDetailsByTravelPackage(ActionBookingTravelPkgResultData);
                            __oldBookingResult = (GetBookingResult)RollsMary.Share.Utils.CloneObject(BookingResultData);
                        }
                        __oldLeadingResult.wPaymentMethod = PaymentMethod;
                    }
                    BookingLeadingResultData.wStartDt = RollsMary.Share.Utils.Now;
                    StatusName = StatusLst.Find(x => x.Key == "P").Title;
                }
            } else {
                if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                    UcStrCounterAndAccountVM.IsEnable = true;
                    UCDebitDateVM.IsEnable = true;

                    //BookingLeadingResultData.wCurrCode = SysInfo.mServiceCounter.Where(x => x.RowID == LoginInfo.wServiceCounterRid).Select(y => y.wCurrCode).FirstOrDefault();
                    //if (BookingLeadingResultData.wCurrCode == null) {
                    BookingLeadingResultData.wCurrCode = "HKD";
                    //}
                    PaymentMethod = "DA";
                    UCDebitDateVM.wExpenseDateTime = RollsMary.Share.Utils.Now;
                    __oldLeadingResult.wPaymentMethod = PaymentMethod;
                    __oldLeadingResult.wRegion = "MNL";
                    __oldLeadingResult.wCurrCode = BookingLeadingResultData.wCurrCode;
                    StatusName = StatusLst.Find(x => x.Key == "P").Title;
                    BookingLeadingResultData.wStartDt = RollsMary.Share.Utils.Now;
                } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    //IsShowCopy = Visibility.Visible;
                    GetBookingLeadingRp _lrp = __repository.GetBookingLeading(new GetBookingLeadingRt() { pBookingRid = ParamIn.bRowID, bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                    if (_lrp.msg.Equals("OK") && _lrp.wRecordCount > 0) {
                        ParamIn.bData = _lrp.wLst.FirstOrDefault();
                    }

                    __oldLeadingResult = (GetBookingLeadingResult)RollsMary.Share.Utils.CloneObject(ParamIn.bData);

                    GetBookingLeadingResult _result = (ParamIn.bData as GetBookingLeadingResult);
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
                    BookingLeadingResultData.RowID = _result.RowID;
                    BookingLeadingResultData.wBookingRid = _result.wBookingRid;
                    BookingLeadingResultData.wBookingStatus = _result.wBookingStatus;
                    IsBusy = true;
                    try {
                        GetBookingRp _rp = __repository.GetBooking(new GetBookingRt() { pBookingId = BookingLeadingResultData.wBookingRid, bIp = LoginInfo.wCurrentIp });
                        if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {
                            BookingResultData = _rp.wLst.FirstOrDefault();
                            __oldBookingResult = (GetBookingResult)RollsMary.Share.Utils.CloneObject(BookingResultData);
                            await LoadBookingDetailData();
                            LoadBookingLeadingData();
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } catch (Exception ex) {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Leading Service Detail", ParamIn.bActionType.ToString(), ex.Message));
                    } finally {
                        IsBusy = false;
                    }

                    // Load Voucher List.
                    _taskList.Add(Task.Factory.StartNew(() => LoadVoucher(BookingLeadingResultData.wBookingRid)));

                    // Load Additional Expenses.
                    if (_result != null && _result.wBookingRid > 0) {
                        _taskList.Add(Task.Factory.StartNew(() => LoadAdditionalExpenseDetails(_result.wBookingRid)));
                    }

                    //UC TaskSheetLst
                    if (BookingResultData.RowID > 0) {
                        IsVisAddMode = Visibility.Visible;
                        TaskSheetLstRt.pRelatedRid = BookingResultData.RowID;
                        TaskSheetLstRt.pRelatedType = "eBooking";
                    }
                } else if (ParamIn.bActionType.Equals(ActionType.COPY)) {
                    UcStrCounterAndAccountVM.IsEnable = true;
                    UCDebitDateVM.IsEnable = true;

                    ActionBookingLeadingRt actionBooking = ParamIn.bData as ActionBookingLeadingRt;
                    GetBookingResult tempResult = new GetBookingResult();
                    RollsMary.Share.Utils.CopyClassProperties(actionBooking.pBookingResult, ref tempResult);
                    BookingResultData = tempResult;
                    ParamIn.bData = actionBooking.pBookingLeadingResult;
                    LoadBookingLeadingData();
                    __oldBookingResult = (GetBookingResult)RollsMary.Share.Utils.CloneObject(BookingResultData);
                    __oldLeadingResult = (GetBookingLeadingResult)RollsMary.Share.Utils.CloneObject(BookingLeadingResultData);

                    await LoadBookingDetailData();
                    StatusName = StatusLst.Find(x => x.Key == "P").Title;
                    UCDebitDateVM.wDebitDate = RollsMary.Share.Utils.Now;
                    UCDebitDateVM.wExpenseDateTime = RollsMary.Share.Utils.Now;
                    UCDebitDateVM.UcUpdatedbyVM.IsShow = false;

                    ParamIn.bActionType = ActionType.INSERT;
                }
            }
            // SMS keep status for checking
            __original_Status = BookingLeadingResultData.wBookingStatus;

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
            base.Preload();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                case "ADDITIONALEXPENSESLST":
                    OnDeleteAdditionalExpenseData(pParam.bData as AdditionalExpensesDetails);
                    break;

                case "VOUCHERLST":
                    OnDeleteVoucherData(pParam.bData as SeteVoucherResult);
                    break;
            }
        }

        public override void Run_CancelCommand() {
            LeadingServiceStatus = "CL";
            UCDebitDateVM.Status = LeadingServiceStatus;
            UCDebitDateVM.IsDebitDateEnable = false;
            UCDebitDateVM.IsExpenseDateEnable = true;
            UCDebitDateVM.wCancelDate = DateTime.Now.Date;
            UCDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
            UCDebitDateVM.IsCancelReasonEnable = true;
            BookingLeadingResultData.wBookingStatus = LeadingServiceStatus;
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            StatusName = StatusLst.Find(x => x.Key == LeadingServiceStatus).Title;

            //if (BookingLeadingResultData != null)
            //    LockUnLockFields(BookingLeadingResultData.wBookingStatus);
            UCDebitDateVM.IsCancelDebitVisible = false;
            UCDebitDateVM.IsCancelVisible = true;

            base.Run_CancelCommand();
        }

        public override void Run_ConfirmPaymentCommand() {
            string tempwBookingStatus = BookingLeadingResultData.wBookingStatus;
            BookingLeadingResultData.wBookingStatus = "C";
            //取消按金金額
            UcStrCounterAndAccountVM.wDepositAmt = 0;

            if (!BeforeSaveBookingResult()) {
                BookingLeadingResultData.wBookingStatus = tempwBookingStatus;
                return;
            } else if (!BeforeSaveBookingLeadingResult()) {
                BookingLeadingResultData.wBookingStatus = tempwBookingStatus;
                return;
            } else if (!BeforeSaveVoucherResult()) {
                BookingLeadingResultData.wBookingStatus = tempwBookingStatus;
                return;
            }
            LeadingServiceStatus = "C";
            BookingLeadingResultData.wBookingStatus = LeadingServiceStatus;
            StatusName = StatusLst.Find(x => x.Key == LeadingServiceStatus).Title;
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            //if (BookingLeadingResultData != null)
            //    LockUnLockFields(BookingLeadingResultData.wBookingStatus);
            UCDebitDateVM.IsOtherReasonVisible = false;
            UCDebitDateVM.IsCancelVisible = false;

            base.Run_ConfirmPaymentCommand();
        }

        public override async void Run_DelCommand() {
            this.IsBusy = true;
            try {
                GetBookingLeadingResult result = ParamIn.bData as GetBookingLeadingResult;
                ActionBookingLeadingRt _rt = new ActionBookingLeadingRt();
                ActionLeadingBookingResultData = new ActionBookingLeadingRt() { bIp = LoginInfo.wCurrentIp };
                ActionLeadingBookingResultData.pBookingLeadingResult = new GetBookingLeadingResult();
                ActionLeadingBookingResultData.pAdditionalExpenses = new List<AdditionalExpensesResult>().ToArray();
                ActionLeadingBookingResultData.pVoucherResult = new List<SeteVoucherResult>().ToArray();
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();

                SetBookingLeadingDetails(result);
                SetBookingLeadingActivityLogForDelete(result);
                LoadVoucher(result.wBookingRid);
                if (VoucherLstData != null && VoucherLstData.Count > 0) {
                    ActionLeadingBookingResultData.pVoucherResult = VoucherLstData.ToArray();
                }

                ActionLeadingBookingResultData.pBookingResult = new SetBookingResult();
                ActionLeadingBookingResultData.pBookingResult.RowID = result.wBookingRid;
                ActionLeadingBookingResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionLeadingBookingResultData.pBookingResult.wCancelBy = LoginInfo.wUserRid.GetValueOrDefault();

                _rt = ActionLeadingBookingResultData;
                _rt.bActionType = 'D';
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;

                ActionBookingLeadingRp _rp = await Task.Factory.StartNew(() => __repository.ActionBookingLeading(_rt, ActionType.DELETE));
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Leading Delete", ex.Message));
            } finally {
                this.IsBusy = false;
            }
            base.Run_DelCommand();
            base.Run_CloseCommand();
        }

        public override void Run_RefundCommand() {
            LeadingServiceStatus = "RF";
            UCDebitDateVM.Status = LeadingServiceStatus;
            UCDebitDateVM.IsDebitDateEnable = false;
            UCDebitDateVM.IsExpenseDateEnable = true;
            UCDebitDateVM.IsCancelVisible = true;
            UCDebitDateVM.wCancelDate = DateTime.Now.Date;
            UCDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
            UCDebitDateVM.IsCancelReasonEnable = true;
            UCDebitDateVM.IsCancelDebitVisible = true;
            BookingLeadingResultData.wBookingStatus = LeadingServiceStatus;
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            StatusName = StatusLst.Find(x => x.Key == LeadingServiceStatus).Title;

            //if (BookingLeadingResultData != null)
            //    LockUnLockFields(BookingLeadingResultData.wBookingStatus);

            base.Run_RefundCommand();
        }

        public override void Run_ResetCommand() {
            base.Run_ResetCommand();
        }

        public override void Run_SaveCommand() {
            IsBusy = true;
            try {
                SaveBookingResults();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Leading Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }

        public override void Run_UnqualifiedCommand() {
            if (this.BookingResultData?.RowID > 0) {
                var result = new GetUnqualifiedResult() {
                    wAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount,
                    wBookingRid = this.BookingResultData.RowID,
                    wBookingType = "eBooking"
                };

                ModelBase _param = new ModelBase() { bData = result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.LEADINGSERVICEDTL };
                CreatePopup(typeof(UnqualifiedDtlView), "", _param, true, ActionType.INSERT, true, false);

                if (_param.bRefNo == "UNQUILIFED" && _param.bRowID > 0) {
                    BookingLeadingResultData.wUnqualifiedRid = _param.bRowID;

                    //ActionCheckInServiceDtlResultData.pSetCheckInServiceAirTicketResult.wUnqualifiedRid = _param.bRowID;
                    Set_CommandEnable(CommandLst.Ext1Command, false);
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                    Set_CommandEnable(CommandLst.Ext3Command, false);

                    LeadingServiceStatus = "UQ";
                    UCDebitDateVM.Status = LeadingServiceStatus;
                    UCDebitDateVM.IsDebitDateEnable = false;
                    UCDebitDateVM.IsExpenseDateEnable = true;
                    BookingLeadingResultData.wBookingStatus = LeadingServiceStatus;
                    UcStrCounterAndAccountVM.wDepositAmt = 0;
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    StatusName = StatusLst.Find(x => x.Key == LeadingServiceStatus).Title;
                    //if (BookingLeadingResultData != null)
                    //    LockUnLockFields(BookingLeadingResultData.wBookingStatus);
                    UCDebitDateVM.IsOtherReasonVisible = false;
                    UCDebitDateVM.IsCancelVisible = false;
                }
            }
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.LEADINGSERVICEDTL;
            ModuleTitle = "LEADINGSERVICEDTL";
            TitleName = Lang.typeLEADINGSERVICEDTL_Core;

            if (BookingLeadingResultData != null) {
                /*------- Status Management Comman Code Started ----*/
                TypeOfBooking = BookingType.LEADINGSERVICE;
                BookingStatus = BookingLeadingResultData.wBookingStatus;
                UpdateActionBarStausButtonHandler();
                /*------- Status Management Comman Code Ended ----*/
            }

            if (BookingLeadingResultData != null)
                LockUnLockFields(BookingLeadingResultData.wBookingStatus);
            if (BookingLeadingResultData != null && BookingLeadingResultData.wBookingStatus != null
                && BookingLeadingResultData.wBookingStatus.ToLower().Equals("rf")) {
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

        private void __ucDocumentLstViewModel_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDocumentLstViewModel" + "_" + e.PropertyName);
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
                    if (BookingLeadingResultData.wBookingStatus == null || BookingLeadingResultData.wBookingStatus == "P") {
                        if (__ucTravelPackageVM.IsUseTravelPackage) {
                            PaymentMethod = "TP";
                            BookingLeadingResultData.wExpenseAmt = 0;
                        } else {
                            PaymentMethod = "DA";
                        }
                    }
                    break;
            }

            RaisePropertyChanged("UcTravelPackageViewModel" + "_" + e.PropertyName);
        }

        private void _uCDebitDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDebitDateViewModel" + "_" + e.PropertyName);
        }
        #endregion EVENTS

        #region ASYNC CALLS
        private void CalculateExpAmt() {
            BookingLeadingResultData.wTotalAmt = TotalAmount == null ? 0 : Convert.ToDecimal(TotalAmount);
            switch (PaymentMethod) {
                case "DC":
                case "CASH":
                case "BT":
                case "AP": //Alipay
                case "OS": //Oversea
                    BookingLeadingResultData.wExpenseAmt = 0;
                    break;

                case "DA":
                case "ST-CASH": //Sun Travel-Cash
                case "ST-AP": //Sun Travel-Alipay
                case "ST-BT": //Sun Travel-Bank Transfer
                case "ST-CC": //Sun Travel-Credit Card
                    BookingLeadingResultData.wExpenseAmt = BookingLeadingResultData.wTotalAmt;
                    break;

                case "GC":
                    BookingLeadingResultData.wExpenseAmt = BookingLeadingResultData.wTotalAmt;
                    break;

                default:
                    break;
            }
        }

        private async void SaveBookingResults() {
            this.IsBusy = true;
            //获取扣數櫃台的
            BookingLeadingResultData.wCurrCode = this.GetDebitCounterCurrrCode(BookingResultData.wDebitCounterRid);
            try {
                if (BookingResultData == null)
                    return;
                if (string.IsNullOrEmpty(BookingLeadingResultData.wBookingStatus)) {
                    BookingLeadingResultData.wBookingStatus = "P";
                    //BookingLeadingResultData.wBookingLeadingStatusTitle = "In Progress";
                    StatusName = StatusLst.Find(x => x.Key == "P").Title;
                }

                if (BookingResultData.wOtherReason == null)
                    BookingResultData.wOtherReason = string.Empty;

                ActionBookingLeadingRt actionBooking = new ActionBookingLeadingRt() { bIp = LoginInfo.wCurrentIp };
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
                    wAsstBooker = BookingResultData.wAsstBooker,
                    wAssBookerTel = BookingResultData.wAssBookerTel,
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
                    wDepositDebitDt = UcStrCounterAndAccountVM.wDepositDebitDate ?? DateTime.Today,
                    wDepositDebitDate = UcStrCounterAndAccountVM.wDepositDebitDate?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE) ?? DateTime.Today.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE),
                    wGiftReasonCd = SelectedGiftReasonCd,
                    wBookingStatus = BookingLeadingResultData.wBookingStatus
                };

                if (ParamIn.bPageActionType != null && ParamIn.bPageActionType.Equals("LeadingTravelPackage")) {
                    actionBooking.pBookingResult.wTravePkgRid = BookingResultData.wTravePkgRid;
                } else {
                    actionBooking.pBookingResult.wTravePkgRid = (string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) || !UcTravelPackageVM.IsUseTravelPackage) ? 0 : Convert.ToInt64(UcTravelPackageVM.wTravePkgRid);
                }

                actionBooking.pBookingLeadingResult = LoadBookingLeadingResult();

                // set Voucher Lst Data
                if (RemoveVoucherLstData != null && RemoveVoucherLstData.Count > 0) {
                    foreach (var _rec in RemoveVoucherLstData) {
                        VoucherLstData.Add(_rec);
                    }
                }
                if (actionBooking.pBookingLeadingResult.wBookingStatus.Equals("CL") || actionBooking.pBookingLeadingResult.wBookingStatus.Equals("RF") || actionBooking.pBookingLeadingResult.wBookingStatus.Equals("UQ")) {
                    if (VoucherLstData != null && VoucherLstData.Count > 0) {
                        VoucherLstData.Select(c => { c.wStatus = "T"; return c; }).ToList();
                    }
                }
                if (VoucherLstData != null)
                    actionBooking.pVoucherResult = VoucherLstData.ToArray();

                // set Additional Expenses Lst Data

                if (ucAdditionalExpensesLstVM != null) {
                    actionBooking.pAdditionalExpenses = SetAdditionalExpensesList();
                }

                ActionBookingLeadingRt _rt = new ActionBookingLeadingRt();
                _rt = actionBooking;
                _rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;
                SetDefualtValue(_rt);
                ActionBookingLeadingRp _rp = await Task.Factory.StartNew(() => __repository.ActionBookingLeading(_rt, ParamIn.bActionType));

                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Details", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    IsInitState = true;
                    if (_rp.wBookingRid > 0) {//For Insert case need to update the bookingid values, while updating it is not required
                        BookingResultData.RowID = _rp.wBookingRid;
                        BookingLeadingResultData.wBookingRid = _rp.wBookingRid;
                        BookingLeadingResultData.RowID = _rp.wBookingLeadingRid;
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
                        StatusName = StatusLst.Find(x => x.Key == BookingLeadingResultData.wBookingStatus).Title;

                        IsBusy = true;
                        try {
                            GetBookingRp _bookingDetails = await Task.Factory.StartNew(() => __repository.GetBooking(new GetBookingRt() { pBookingId = BookingLeadingResultData.wBookingRid, bIp = LoginInfo.wCurrentIp }));
                            if (_bookingDetails.msg.Equals("OK") && _bookingDetails.wRecordCount > 0) {
                                BookingResultData = _bookingDetails.wLst.FirstOrDefault();
                                BookingLeadingResultData.wRefNo = BookingResultData.wRefNo;
                                UCDebitDateVM.Status = BookingLeadingResultData.wBookingStatus;
                                await LoadBookingDetailData();
                                PaymentMethod = actionBooking.pBookingLeadingResult.wPaymentMethod;
                            }
                        } catch (Exception ex) {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Details", ParamIn.bActionType.ToString(), ex.Message));
                        } finally {
                            IsBusy = false;
                        }

                        RemoveVoucherLstData.Clear();
                        __oldLeadingResult = (GetBookingLeadingResult)RollsMary.Share.Utils.CloneObject(BookingLeadingResultData);
                        LoadAdditionalExpenseDetails(BookingLeadingResultData.wBookingRid);
                        LoadVoucher(BookingLeadingResultData.wBookingRid);
                        await LoadBookingDetailData();
                        PaymentMethod = actionBooking.pBookingLeadingResult.wPaymentMethod;
                        ResetActionBarStatusButton();
                        Set_ViewModel();
                        Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
                (string.Equals(this.BookingStatus, "P", StringComparison.OrdinalIgnoreCase) ||
                string.Equals(this.BookingStatus, "A", StringComparison.OrdinalIgnoreCase) ||
                string.Equals(this.BookingStatus, "I", StringComparison.OrdinalIgnoreCase)));
                        ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);

                        TaskSheetLstRt.pRelatedRid = (long)_rp.wBookingRid;
                        TaskSheetLstRt.pRelatedType = "eBooking";

                        if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                            ParamIn.bActionType = ActionType.UPDATE;
                            __original_Status = BookingLeadingResultData.wBookingStatus;
                        }

                        // Send SMS
                        //----------------------------------------------------------------------------------------------------
                        if (ParamIn.bActionType != ActionType.INSERT) {
                            if (BookingLeadingResultData.wBookingStatus != __original_Status && (
                                BookingLeadingResultData.wBookingStatus == "C" || BookingLeadingResultData.wBookingStatus == "RF")) {
                                string _smsType = "";

                                if (BookingLeadingResultData.wBookingStatus == "C")
                                    _smsType = SMSTemplateType.SMS_CRM_LEADINGBOOKING;
                                else if (BookingLeadingResultData.wBookingStatus == "RF")
                                    _smsType = SMSTemplateType.SMS_CRM_LEADINGBOOKING_REFUND;

                                try {
                                    CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                                        bPageActionType = _smsType,
                                        bRowID = _rp.wBookingRid,
                                        bRefNo = "SMS_CRM_LEADINGBOOKING",
                                        bGuid = __nonceGuid
                                    }, true);
                                    __original_Status = BookingLeadingResultData.wBookingStatus;
                                } catch (Exception ex) {
                                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), ex.Message));
                                }
                            }
                        }
                    }
                    IsVisAddMode = Visibility.Visible;
                    IsInitState = false;
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Details", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                this.IsBusy = false;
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

        private void AdditionalDetailsCmd() {
            if (BookingLeadingResultData.RowID <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingLeadingFirst);
            } else {
                ModelBase _param = new ModelBase() { bData = Utils.SetAdditionalExpensesServiceCounter(UcStrCounterAndAccountVM, UCDebitDateVM, UcTravelPackageVM.wEventCodeRid), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "AdditionalExpenseDetails";
                _param.bRowID = BookingResultData.RowID;
                _param.bMsg = "Leading";
                CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.INSERT, true, false);
                LoadAdditionalExpenseDetails(BookingLeadingResultData.wBookingRid);
            }
        }

        private async void AddCashTransfer() {
            if (__oldLeadingResult.wPaymentMethod == PaymentMethod &&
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
                ShowMessage(DialogType.Information, Lang.msg_saveBookingLeadingFirst);
            }
        }

        private void AddVoucher() {
            if (BookingLeadingResultData.RowID > 0) {
                ModelBase _param = new ModelBase() { bData = Utils.GeTempUsedVoucherNo(VoucherLstData, ucAdditionalExpensesLstVM), bFunctionCd = ViewModelCode.VOUCHERLST };
                CreatePopup(typeof(eVoucherLstView), "", _param, true);
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingLeadingFirst);
            }
        }

        private void AddVoucherLstData(ModelBase pRtn) {
            List<GetVoucher_BookingResult> result = pRtn.bData as List<GetVoucher_BookingResult>;

            if (VoucherLstData == null)
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();
            SeteVoucherResult rt;

            if (result != null && result.Count > 0) {
                foreach (GetVoucher_BookingResult item in result) {
                    rt = new SeteVoucherResult();
                    rt.wVoucherRid = item.RowID;
                    rt.wVoucherNo = item.wVoucherRefNo.ToString();
                    rt.wVoucherType = item.wVoucherType;
                    rt.wAmount = item.wVoucherValue;
                    rt.wServiceCounterName = item.wCounterCName;
                    rt.wServiceCounterRid = item.wCounterRID;
                    rt.wLineGrp = string.IsNullOrWhiteSpace(item.wCorporateCName) ? string.Empty : item.wCorporateCName;//CurrentLineGrp;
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
                    if (BookingLeadingResultData != null && BookingLeadingResultData.wBookingRid > 0) {
                        rt.wBookingRid = BookingLeadingResultData.wBookingRid;
                    }

                    var q = VoucherLstData.ToList().IndexOf(VoucherLstData.Where(obj => obj.wVoucherRid == item.RowID).FirstOrDefault());
                    if (q > -1) {
                    } else
                        VoucherLstData.Add(rt);
                }
            }
        }

        private bool BeforeSaveBookingLeadingResult() {
            string tempStatus = BookingLeadingResultData?.wBookingStatus ?? "P";
            if (tempStatus != "P" && tempStatus != "CL" && tempStatus != "UQ" && tempStatus != "RF") {
                if (string.IsNullOrWhiteSpace(PaymentMethod)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgPaymentMethodError));
                    return false;
                } else if (!(BookingLeadingResultData.wTravelAgencyRid > 0)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingLeadingService, " " + Lang.wSupplier)));
                    return false;
                } else if (string.IsNullOrWhiteSpace(BookingLeadingResultData.wOrderNo)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingLeadingService, " " + Lang.wOrderNo)));
                    return false;
                } else if (string.IsNullOrEmpty(BookingLeadingResultData.wRegion) || BookingLeadingResultData.wRegion.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.wBookingLeadingService, " " + Lang.msgRegionError)));
                    return false;
                }
            }
            if (BookingLeadingResultData.wNoofPolice < 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typePICKUPSERVICE_Core, " " + Lang.wNoOfPolice)));
                return false;
            } else if (TotalAmount < 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingLeadingService, " " + Lang.wTotalAmt)));
                return false;
            } else if (!UCDebitDateVM.ValidateCancelStatus(BookingLeadingResultData.wBookingStatus, Lang.wBookingLeadingService)) {
                return false;
            }
            if (string.IsNullOrEmpty(BookingLeadingResultData.wCurrCode) || BookingLeadingResultData.wCurrCode.Trim() == "") {
                if (!string.IsNullOrEmpty(CurrencyText)) {
                    ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.wBookingTour, " " + Lang.msgCurrencyError)));
                    return false;
                }
                BookingLeadingResultData.wCurrCode = string.Empty;
            }
            if (string.IsNullOrEmpty(BookingLeadingResultData.wRemark) || BookingLeadingResultData.wRemark.Trim() == "") {
                BookingLeadingResultData.wRemark = string.Empty;
            }
            if (!string.IsNullOrEmpty(SupplierText)) {
                if (SupplierLst != null && SupplierLst.Count > 0) {
                    if (SupplierLst.Where(obj => obj.Title.ToString() == SupplierText.ToString()).FirstOrDefault() == null) {
                        ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.wBookingTour, " " + Lang.msgSupplierError)));
                        return false;
                    }
                }
            }
            if (string.IsNullOrWhiteSpace(BookingLeadingResultData.wOrderNo)) {
                BookingLeadingResultData.wOrderNo = string.Empty;
            }
            return true;
        }

        private bool BeforeSaveBookingResult() {
            if (!ValidateAutoComplete()) return false;
            SetBookingDetailObject();

            if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDebitStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeLEADINGSERVICE_Core, " " + Lang.wDebitServiceCounter)));
                return false;
            } else if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wReqStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeLEADINGSERVICE_Core, " " + Lang.wStrCntRequestedForBooking)));
                return false;
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeLEADINGSERVICE_Core, " " + Lang.wAccountRequest)));
                return false;
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeLEADINGSERVICE_Core, " " + Lang.wDebitAccount)));
                return false;
            }
            //确认消费时要check確認戶主/授權人
            if (BookingLeadingResultData?.wBookingStatus == "C" && UcStrCounterAndAccountVM.UcAgentVM.AgentData?.wType == "AGENT" && string.IsNullOrEmpty(UcStrCounterAndAccountVM.cmbOwnerText)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeLEADINGSERVICE_Core, " " + Lang.wAccOwnerAuthorizer)));
                return false;
            }
            string tempStatus = BookingLeadingResultData?.wBookingStatus ?? "P";
            if (tempStatus != "P" && tempStatus != "UQ" && tempStatus != "CL" && tempStatus != "RF") {
                if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDepartmentRequested))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeLEADINGSERVICE_Core, " " + Lang.wDepReqForBooking)));
                    return false;
                }
                if ((!((!string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) ? Convert.ToInt64(UcTravelPackageVM.wTravePkgRid) : 0) > 0) && UcTravelPackageVM.IsUseTravelPackage)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeLEADINGSERVICE_Core, " " + Lang.wTravelPackage)));
                    return false;
                }
                if (PaymentMethod == "GC" && tempStatus != "" && UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeLEADINGSERVICE_Core, " " + Lang.wStaffReqForBooking)));
                    return false;
                }
            }

            if (UcTravelPackageVM.SelectedEventCode == null && !string.IsNullOrEmpty(UcTravelPackageVM.EventCodeText)) {
                if (UcTravelPackageVM.EventCodeLst?.Count > 0) {
                    if (UcTravelPackageVM.EventCodeLst.Where(obj => obj.Title.ToString() == UcTravelPackageVM.EventCodeText.ToString()).FirstOrDefault() == null) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.msgEventCodeError));
                        return false;
                    }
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
            //供應商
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
            // 地區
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

        private bool BeforeSaveVoucherResult() {
            return true;
        }

        private bool CheckBookingDetailChanges() {
            if (__oldLeadingResult.wRegion != BookingLeadingResultData.wRegion)
                return true;
            if (__oldLeadingResult.wTravelAgencyRid != BookingLeadingResultData.wTravelAgencyRid)
                return true;
            if (__oldLeadingResult.wLang != BookingLeadingResultData.wLang)
                return true;
            if (__oldLeadingResult.wOrderNo != BookingLeadingResultData.wOrderNo)
                return true;
            if (__oldLeadingResult.wNoofPolice != BookingLeadingResultData.wNoofPolice)
                return true;
            if (__oldLeadingResult.wRemark != BookingLeadingResultData.wRemark)
                return true;
            if (__oldLeadingResult.wPaymentMethod != PaymentMethod)
                return true;
            if (ReceiptNo != null && __oldLeadingResult.wReceiptNo != ReceiptNo)
                return true;
            if (__oldLeadingResult.wExpenseAmt != BookingLeadingResultData.wExpenseAmt)
                return true;
            if (TotalAmount != null && __oldLeadingResult.wTotalAmt != TotalAmount)
                return true;
            if (__oldLeadingResult.wTotalCost != BookingLeadingResultData.wTotalCost)
                return true;
            if (__oldLeadingResult.wCurrCode != BookingLeadingResultData.wCurrCode)
                return true;
            if (__oldLeadingResult.wBookingStatus != BookingLeadingResultData.wBookingStatus)
                return true;

            return false;
        }

        private bool CheckVoucherChanges() {
            // Voucher check
            if (VoucherLstData != null && __oldVoucherLstData.Count != VoucherLstData.Count)
                return true;
            else {
                if (RemoveVoucherLstData.Count > 0)
                    return true;
            }

            return false;
        }

        private bool CompareBookingChanges() {
            long _travelPckRid = (string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) || !UcTravelPackageVM.IsUseTravelPackage) ? 0 : Convert.ToInt64(UcTravelPackageVM.wTravePkgRid);
            if (__oldBookingResult.wTravePkgRid != _travelPckRid)
                return true;
            return false;
        }

        private void CopyOrderData(Object pRecord) {
            if (BookingLeadingResultData.RowID < 1) {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingLeadingFirst);
            }
            Before_CloseCommand();
            base.Run_CloseCommand();
            ActionBookingLeadingRt actionBooking = new ActionBookingLeadingRt() { bIp = LoginInfo.wCurrentIp };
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
                wAsstBooker = BookingResultData.wAsstBooker,
                wAssBookerTel = BookingResultData.wAssBookerTel,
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
            actionBooking.pBookingLeadingResult = new GetBookingLeadingResult {
                RowID = -1,
                wBookingRid = -1,
                wRegion = BookingLeadingResultData.wRegion,
                wTravelAgencyRid = BookingLeadingResultData.wTravelAgencyRid.Equals(0) ? -1 : BookingLeadingResultData.wTravelAgencyRid,
                wLang = string.IsNullOrEmpty(BookingLeadingResultData.wLang) ? string.Empty : BookingLeadingResultData.wLang,
                wOrderNo = BookingLeadingResultData.wOrderNo,
                wNoofPolice = BookingLeadingResultData.wNoofPolice,
                wCurrCode = BookingLeadingResultData.wCurrCode,
                wPaymentMethod = BookingLeadingResultData.wPaymentMethod = PaymentMethod,
                wReceiptNo = string.IsNullOrWhiteSpace(ReceiptNo) ? string.Empty : ReceiptNo,
                wExpenseAmt = BookingLeadingResultData.wExpenseAmt,
                wTotalAmt = BookingLeadingResultData.wTotalAmt,
                wTotalCost = BookingLeadingResultData.wTotalCost,
                wRemark = BookingLeadingResultData.wRemark,
                wAdditionalExp = 0,
                wUseBlackCard = BookingLeadingResultData.wUseBlackCard == 'Y' ? 'Y' : 'N',
                wStartDt = BookingLeadingResultData.wStartDt,
                wStatus = 'A',
                wSeqNo = 1,
                wBookingStatus = "",
                wRefNo = "",
                wUnqualifiedRid = BookingLeadingResultData.wUnqualifiedRid
            };

            ModelBase _param = new ModelBase() { bData = actionBooking, bActionType = ActionType.COPY, bFunctionCd = FunctionCd, bRowID = ParamIn.bRowID };
            CreatePopup(typeof(LeadingServiceDtlView), string.Empty, _param, true, _param.bActionType);
        }

        private void DeleteAdditonalExpenseDetails(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "ADDITIONALEXPENSESLST");
            }
        }

        private void EditAdditonalExpenseDetails(object pRecord) {
            AdditionalExpensesDetails result = pRecord as AdditionalExpensesDetails;

            ModelBase _param = new ModelBase() { bData = new GetAdditionalExpenseResult(), bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bPageActionType = "AdditionalExpenseDetails";
            _param.bRowID = result.wBookingRefRid;
            _param.bMsg = "Leading";
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.UPDATE, true, false);
            LoadAdditionalExpenseDetails(BookingLeadingResultData.wBookingRid);
        }

        private async void EditCashTransfer(object pRecord) {
            GetCashTransferLst_UserControlResult _rec = pRecord as GetCashTransferLst_UserControlResult;
            ModelBase _param = new ModelBase() { bRowID = _rec.RowID, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            CreatePopup(typeof(CashTransferDtlView), "", _param, true, ActionType.UPDATE);
            UcCashTransferVM.BookingRid = BookingLeadingResultData.wBookingRid;
            await UcCashTransferVM.LoadData();
        }

        private void EnableHeliFieldsForTravelPkg() {
            //UcStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Visible, false, false);
            UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
            UcStrCounterAndAccountVM.IsUpdate = false;
            UcStrCounterAndAccountVM.LoadData(false);
            UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

            UcStrCounterAndAccountVM.IsUpdate = false;

            IsEnableBookingDetails = true;
            IsReceiptShow = true;
            UcStrCounterAndAccountVM.IsEnable = true;
            UCDebitDateVM.IsEnable = true;

            UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
            UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
            UcStrCounterAndAccountVM.IsClientReqEnable = true;
            UcStrCounterAndAccountVM.IsDebitClientEnable = true;

            BookingLeadingResultData.wCurrCode = "HKD";
            PaymentMethod = "DA";
            UCDebitDateVM.wExpenseDateTime = RollsMary.Share.Utils.Now;
        }

        private AdditionalExpenseServiceCounter GetAdditionalExpenseServiceCounterDetails(long wBookingRefRid) {
            IsBusy = true;
            AdditionalExpenseServiceCounter additionalExpenseServiceCounter = new AdditionalExpenseServiceCounter();
            try {
                GetBookingResult AdditionalExpBookingResultData = new GetBookingResult();
                GetBookingRp _rp = __repository.GetBooking(new GetBookingRt() { pBookingId = wBookingRefRid, bIp = LoginInfo.wCurrentIp });
                if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {
                    AdditionalExpBookingResultData = _rp.wLst.FirstOrDefault();
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }

                if (BookingLeadingResultData != null) {
                    if (!string.IsNullOrEmpty(BookingResultData.wReqAgentCodeIn)) {
                        var response = __repository.GetAgentAuthList_ByAgentCodeInForPassenger(new GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = AdditionalExpBookingResultData.wReqAgentCodeIn, pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                        if (response.msg.Equals("OK") && response.wLst?.Any() == true) {
                            additionalExpenseServiceCounter.wAgentCode1 = response.wLst[0].wAgentCode;
                            additionalExpenseServiceCounter.wAgentCName1 = response.wLst[0].ChName;
                        }
                    }

                    if (!string.IsNullOrEmpty(BookingResultData.wDebitAgentCodeIn)) {
                        var response = __repository.GetAgentAuthList_ByAgentCodeInForPassenger(new GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = AdditionalExpBookingResultData.wDebitAgentCodeIn, pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                        if (response.msg.Equals("OK") && response.wLst?.Any() == true) {
                            additionalExpenseServiceCounter.wAgentCode2 = response.wLst[0].wAgentCode;
                            additionalExpenseServiceCounter.wAgentCName2 = response.wLst[0].ChName;
                            additionalExpenseServiceCounter.wDebitAccountName = response.wLst[0].wCName;
                        }
                    }

                    if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wClientRequested)) {
                        var response = __repository.GetAgentAuthList_ByAgentCodeInForPassenger(new GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = AdditionalExpBookingResultData.wReqCustomerRid.ToString(), pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                        if (response.msg.Equals("OK") && response.wLst?.Any() == true) {
                            additionalExpenseServiceCounter.wClientRequestedName = response.wLst[0].wCName;
                        }
                    }

                    if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitClientAccount)) {
                        var response = __repository.GetAgentAuthList_ByAgentCodeInForPassenger(new GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = AdditionalExpBookingResultData.wDebitCustomerRid.ToString(), pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                        if (response.msg.Equals("OK") && response.wLst?.Any() == true) {
                            additionalExpenseServiceCounter.wDebitClientAccountName = response.wLst[0].wCName;
                        }
                    }

                    if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wStaffRequested)) {
                        var response = __repository.GetMUsr_ById(new GetMUsr_ByIdRt() { pRowId = AdditionalExpBookingResultData.wReqUserRid, bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                        if (response.msg.Equals("OK") && response.wRecordCount > 0 && response.wLst != null && response.wLst.Length > 0) {
                            additionalExpenseServiceCounter.wStaffRequestedName = response.wLst[0].wCName;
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
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Leading Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            return additionalExpenseServiceCounter;
        }

        private void LoadAdditionalExpenseDetails(long wBookingRid) {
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
                            tmpAdditionalExpenseInfo.wDebitDate = result.wDebitDate;
                            tmpAdditionalExpenseInfo.wDebitServiceCounter = result.wDebitServiceCounter;
                            tmpAdditionalExpenseInfo.wDebitAccount = result.wDebitAccount;
                            tmpAdditionalExpenseInfo.wDebitClient = result.wDebitClient;
                            tmpAdditionalExpenseInfo.PaymentMethodName = result.PaymentMethodName;
                            tmpAdditionalExpenseInfo.wExpenseTypeName = result.wExpenseTypeName;
                            tmpAdditionalExpenseInfo.wExpenseSubtypeName = result.wExpenseSubtypeName;
                            tmpAdditionalExpenseInfo.wStatusName = result.wStatusName;
                            tmpAdditionalExpenseInfo.wTotalAmt = result.wTotalAmt;
                            tmpAdditionalExpenseInfo.wOrderNo = result.wOrderNo;
                            tmpAdditionalExpenseInfo.wBookingId = result.wBookingRid;
                            tmpAdditionalExpenseInfo.wIsUseBlackCard = result.wIsUseBlackCard;
                            tmpAdditionalExpenseInfo.wCost = result.wCost;
                            tmpAdditionalExpenseInfo.wCrtBy = result.wCrtBy;
                            tmpAdditionalExpenseInfo.wCrtDt = result.wCrtDt;
                            tmpAdditionalExpenseInfo.wCurrcode = result.wCurrcode;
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
                                tmpAdditionalExpenseInfo.pAdditionalExpensesServiceCounter = GetAdditionalExpenseServiceCounterDetails(result.wBookingRefRid);
                            }

                            //if (UcStrCounterAndAccountVM.ServiceCountLst.FirstOrDefault(obj => obj.Key == UcStrCounterAndAccountVM.wDebitStrCounter) != null) {
                            //    tmpAdditionalExpenseInfo.wDebitServiceCounter = UcStrCounterAndAccountVM.ServiceCountLst.FirstOrDefault(obj => obj.Key == UcStrCounterAndAccountVM.wDebitStrCounter).Title;
                            //}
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
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Leading Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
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
                UCDebitDateVM.wExpenseDateTime = BookingResultData.wExpDt;
                UCDebitDateVM.Status = BookingLeadingResultData.wBookingStatus;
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
            UCDebitDateVM.wCancelDate = objTravelPackage.pBookingResult.wCancelDt;
            UCDebitDateVM.wCancelDebitDate = objTravelPackage.pBookingResult.wCancelDebitDt;
            UCDebitDateVM.wCancelReason = objTravelPackage.pBookingResult.wCancelReasonCd;
            UCDebitDateVM.wOtherReason = objTravelPackage.pBookingResult.wOtherReason == null ? string.Empty : objTravelPackage.pBookingResult.wOtherReason;
        }

        private void LoadBookingLeadingData() {
            BookingLeadingResultData = (ParamIn.bData as GetBookingLeadingResult);

            PaymentMethod = BookingLeadingResultData.wPaymentMethod;
            StatusName = StatusLst.Find(x => x.Key == BookingLeadingResultData.wBookingStatus).Title; //BookingLeadingResultData.wBookingLeadingStatusTitle;
            TotalAmount = BookingLeadingResultData.wTotalAmt;
            if (!(string.IsNullOrWhiteSpace(BookingLeadingResultData.wReceiptNo)))
                ReceiptNo = BookingLeadingResultData.wReceiptNo;
            if (!string.IsNullOrEmpty(BookingLeadingResultData.wRegion) && RegionLst != null && RegionLst.Count > 0) {
                // Updating the property to display selected text for second time object assignment.
                IsUpdatingText = !IsUpdatingText;
                SelectedRegion = RegionLst.Where(dl => dl.Key == BookingLeadingResultData.wRegion).FirstOrDefault();
            }
            if (!string.IsNullOrEmpty(BookingLeadingResultData.wTravelAgencyRid.ToString()) && SupplierLst != null && SupplierLst.Count > 0) {
                SelectedSupplier = SupplierLst.Where(dl => dl.Key == BookingLeadingResultData.wTravelAgencyRid.ToString()).FirstOrDefault();
            }
            UCDebitDateVM.UcUpdatedbyVM.wUpdByCName = (ParamIn.bData as GetBookingLeadingResult).wUpdByCName;
            UCDebitDateVM.UcUpdatedbyVM.wUpdDt = (ParamIn.bData as GetBookingLeadingResult).wUpdDt;
            UCDebitDateVM.UcUpdatedbyVM.wCreateDate = (ParamIn.bData as GetBookingLeadingResult).wCrtDt;
            UCDebitDateVM.UcUpdatedbyVM.wCreatedByCName = (ParamIn.bData as GetBookingLeadingResult).wCreatedByCName;
            UCDebitDateVM.UcUpdatedbyVM.IsShow = true;
        }

        private GetBookingLeadingResult LoadBookingLeadingResult() {
            GetBookingLeadingResult result = new GetBookingLeadingResult {
                RowID = BookingLeadingResultData.RowID,
                wBookingRid = BookingLeadingResultData.wBookingRid,
                wRegion = BookingLeadingResultData.wRegion,
                wTravelAgencyRid = BookingLeadingResultData.wTravelAgencyRid.Equals(0) ? -1 : BookingLeadingResultData.wTravelAgencyRid,
                wLang = string.IsNullOrEmpty(BookingLeadingResultData.wLang) ? string.Empty : BookingLeadingResultData.wLang,
                wOrderNo = BookingLeadingResultData.wOrderNo,
                wNoofPolice = BookingLeadingResultData.wNoofPolice,
                wCurrCode = BookingLeadingResultData.wCurrCode,
                wPaymentMethod = BookingLeadingResultData.wPaymentMethod = PaymentMethod,
                wReceiptNo = string.IsNullOrWhiteSpace(ReceiptNo) ? string.Empty : ReceiptNo,
                wExpenseAmt = BookingLeadingResultData.wExpenseAmt,
                wTotalAmt = BookingLeadingResultData.wTotalAmt,
                wTotalCost = BookingLeadingResultData.wTotalCost,
                wRemark = BookingLeadingResultData.wRemark,
                wAdditionalExp = BookingLeadingResultData.wAdditionalExp,
                wUseBlackCard = BookingLeadingResultData.wUseBlackCard == 'Y' ? 'Y' : 'N',
                wStartDt = BookingLeadingResultData.wStartDt,
                wStatus = 'A',
                wSeqNo = 1,
                wBookingStatus = BookingLeadingResultData.wBookingStatus,
                wUnqualifiedRid = BookingLeadingResultData.wUnqualifiedRid,
                wCrtDt = RollsMary.Share.Utils.Now,
                wCrtBy = base.UpdateUserRid ?? 0,
                wUpdBy = base.UpdateUserRid ?? 0,
                wUpdDt = RollsMary.Share.Utils.Now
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
                StatusLst = Helper.Utils.GetLookupList("LEADING_SERVICE_STATUS", true, false).ToList();
                GiftReasonLst = Helper.Utils.GetLookupList(CRMConstant.GiftReason);

                LoadSupplier();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadSupplier() {
            ObservableCollection<Option> travelAgencyList = new ObservableCollection<Option>();
            GetTravelAgencyListRp _u = __repository.GetTravelAgencyList(new GetTravelAgencyListRt() { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
            travelAgencyList.Add(new Option { Title = string.Empty, Key = "0" });
            if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                foreach (GetTravelAgencyList_BookingResult result in _u.wLst.Where(obj => obj.wIsLeading == 'Y'))
                    travelAgencyList.Add(new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString() });
            }
            SupplierLst = travelAgencyList;
        }

        private void LoadVocherLst(List<GeteVoucherResult> pResult) {
            VoucherLstData = new ObservableCollection<SeteVoucherResult>();
            SeteVoucherResult _rt;
            if (pResult != null && pResult.Count > 0) {
                foreach (GeteVoucherResult item in pResult) {
                    _rt = new SeteVoucherResult();
                    _rt.RowID = item.RowID;
                    _rt.wBookingRid = item.wBookingRid;
                    _rt.wVoucherRid = item.wVoucherRid;
                    _rt.wVoucherNo = item.wVoucherNo.ToString();
                    _rt.wVoucherType = item.wVoucherType;
                    _rt.wAmount = item.wAmount;
                    _rt.wServiceCounterName = item.wServiceCounterName;
                    _rt.wServiceCounterRid = item.wServiceCounterRid;
                    _rt.wLineGrp = string.IsNullOrWhiteSpace(item.wLineGrp) ? string.Empty : item.wLineGrp;
                    _rt.wCurrCode = item.wCurrCode;
                    _rt.wRemark = item.wRemark;
                    _rt.wTicketType = item.wVoucherType;
                    _rt.wSeqNo = item.wSeqNo;
                    _rt.wStatus = item.wStatus;
                    _rt.wCrtDt = item.wCrtDt;
                    _rt.wCrtBy = item.wCrtBy;
                    _rt.wUpdBy = item.wUpdBy;
                    _rt.wUpdDt = item.wUpdDt;

                    VoucherLstData.Add(_rt);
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

                __oldVoucherLstData = new ObservableCollection<SeteVoucherResult>(VoucherLstData);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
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
            IsNotCancelled = true;
            IsReceiptShow = false;

            #region Booking Related Expenses Transaction
            UcBookingRelatedExpTranVM.IsVisible = true;
            #endregion Booking Related Expenses Transaction

            if (string.IsNullOrEmpty(status)) {
                IsPaymentInProgress = true;
                IsReceiptShow = true;
                return;
            }
            if (status.ToLower().Equals("p")) { // In progress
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
                IsReceiptShow = true;
                IsEnableCurrency = false;
                IsBookingCompleted = true;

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
                IsucCounterEnable = false;
                IsRelatedDocumentEnable = false;
                IsAdditionaEnable = false;
                IsVoucherEnable = false;
                IsBookingEnable = false;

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
                IsReceiptShow = true;
                IsEnableCurrency = true;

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
            ActionBookingAdditionalExpensesRt ActionAdditionalExpensesResultData = new ActionBookingAdditionalExpensesRt() { bIp = LoginInfo.wCurrentIp };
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

        private void OnDeleteVoucherData(SeteVoucherResult pRecord) {
            if (VoucherLstData != null && pRecord != null) {
                VoucherLstData.Remove(pRecord);
                pRecord.wStatus = "T";
                RemoveVoucherLstData.Add(pRecord);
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
                    objAdditionalExpensesResult.SetAdditionalExpenses.wIsUseBlackCard = result.wIsUseBlackCard;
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
            if (BookingLeadingResultData != null) {
                BookingLeadingResultData.wAdditionalExp = 0;
                if (ucAdditionalExpensesLstVM.AdditionalExpensesList != null && ucAdditionalExpensesLstVM.AdditionalExpensesList.Count > 0) {
                    var _additionalExpensesLst = ucAdditionalExpensesLstVM.AdditionalExpensesList.Where(a => a.wBookingStatus.ToUpper().Equals("C") || a.wBookingStatus.ToUpper().Equals("P"));
                    if (_additionalExpensesLst != null) {
                        BookingLeadingResultData.wAdditionalExp = _additionalExpensesLst.Sum(a => a.wTotalAmt);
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
            BookingResultData.wBookingType = "LEADING_SERVICE";// booking type is Ferry need to modified with enum or mLookup table

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitStrCounter))
                BookingResultData.wDebitCounterRid = Convert.ToInt64(UcStrCounterAndAccountVM.wDebitStrCounter);

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wReqStrCounter))
                BookingResultData.wReqCounterRid = Convert.ToInt64(UcStrCounterAndAccountVM.wReqStrCounter);

            BookingResultData.wReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested;
            BookingResultData.wApprovalAgentCodeIn = UcStrCounterAndAccountVM.wOwnerCode;

            BookingResultData.wDebitAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount;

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
            BookingResultData.wAsstBooker = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.ComboText) ? string.Empty : UcStrCounterAndAccountVM.ComboText;//UcStrCounterAndAccountVM.ComboText;
            BookingResultData.wAssBookerTel = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wAssistantBookerPhn) ? string.Empty : UcStrCounterAndAccountVM.wAssistantBookerPhn;//UcStrCounterAndAccountVM.wAssistantBookerPhn;
                                                                                                                                                                                    //BookingResultData.wEventCodeRid = UcStrCounterAndAccountVM.wEventCodeRid;

            BookingResultData.wDeptFollwedCd = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDeptFollwedCd) ? string.Empty : UcStrCounterAndAccountVM.wDeptFollwedCd;
            BookingResultData.wStaffTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wStaffTelephone) ? string.Empty : UcStrCounterAndAccountVM.wStaffTelephone;
            BookingResultData.wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? UcStrCounterAndAccountVM.wStaffFollwedRid : -1;
            BookingResultData.wAsstBookerEmail = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wAsstBookerEmail) ? string.Empty : UcStrCounterAndAccountVM.wAsstBookerEmail;
            BookingResultData.wOwnerAuthTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wOwnerAuthTelephone) ? string.Empty : UcStrCounterAndAccountVM.wOwnerAuthTelephone;
            BookingResultData.wOtherReason = string.Empty;
            BookingResultData.wDepositAmt = UcStrCounterAndAccountVM.wDepositAmt;
            BookingResultData.wDepositDebitDt = UcStrCounterAndAccountVM.wDepositDebitDate ?? DateTime.Today;
            BookingResultData.wGiftReasonCd = SelectedGiftReasonCd;

            if (UCDebitDateVM.IsEnable) {
                BookingResultData.wDebitDt = (DateTime)UCDebitDateVM.wDebitDate;
                BookingResultData.wExpDt = (DateTime)UCDebitDateVM.wExpenseDateTime;

                if ((BookingLeadingResultData.wBookingStatus == "CL" || BookingLeadingResultData.wBookingStatus == "RF")) {
                    BookingResultData.wCancelDt = (DateTime)UCDebitDateVM.wCancelDate;
                    BookingResultData.wCancelReasonCd = UCDebitDateVM.wCancelReason;
                    BookingResultData.wCancelBy = (long)LoginInfo.wUserRid;
                    BookingResultData.wOtherReason = UCDebitDateVM.wOtherReason == null ? string.Empty : UCDebitDateVM.wOtherReason;

                    if (BookingLeadingResultData.wBookingStatus == "RF") {
                        BookingResultData.wCancelDebitDt = UCDebitDateVM.wCancelDebitDate;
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

        private void SetBookingLeadingActivityLogForDelete(GetBookingLeadingResult result) {
            if (result == null) {
                return;
            }
            string wCategory = string.Empty;
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel item in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "BOOKING_CATEGORY").ToList()) {
                    if (item.wTitle.ToUpper().Equals("Leading Service")) {
                        wCategory = item.wCode;
                        break;
                    }
                }
            }
            if (string.IsNullOrEmpty(wCategory)) {
                wCategory = "LeadingService";
            }
        }

        private void SetBookingLeadingDetails(GetBookingLeadingResult result) {
            if (result != null) {
                ActionLeadingBookingResultData.pBookingLeadingResult = new GetBookingLeadingResult {
                    RowID = result.RowID,
                    wBookingRid = result.wBookingRid,
                    wRegion = result.wRegion,
                    wTravelAgencyRid = result.wTravelAgencyRid,
                    wOrderNo = result.wOrderNo,
                    wNoofPolice = result.wNoofPolice,
                    wStartDt = result.wStartDt,
                    wCurrCode = result.wCurrCode,
                    wPaymentMethod = result.wPaymentMethod,//BookingLeadingResultData.wPaymentMethod,
                    wReceiptNo = result.wReceiptNo,
                    wExpenseAmt = result.wExpenseAmt,
                    wTotalAmt = result.wTotalAmt,
                    wTotalCost = result.wTotalCost,
                    wRemark = result.wRemark,
                    wStatus = 'A',
                    wUseBlackCard = 'N',
                    wBookingStatus = result.wBookingStatus == "C" ? "RF" : "CL",
                    wCrtDt = RollsMary.Share.Utils.Now,
                    wCrtBy = base.UpdateUserRid ?? 0,
                    wUpdBy = base.UpdateUserRid ?? 0,
                    wUpdDt = RollsMary.Share.Utils.Now
                };
            }
        }

        private void ShowAddionalExpInProgressMsg(bool pDisplayMsg = false) {
            if (BookingLeadingResultData.wBookingStatus == "C" && ucAdditionalExpensesLstVM != null && ucAdditionalExpensesLstVM.AdditionalExpensesList != null && ucAdditionalExpensesLstVM.AdditionalExpensesList.Count > 0) {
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
        public void SetDefualtValue(ActionBookingLeadingRt rt) {
            string tempStatus = BookingLeadingResultData?.wBookingStatus ?? "P";
            if (tempStatus == "P" || tempStatus == "CL" || tempStatus == "UQ" || tempStatus == "RF") {
                rt.pBookingResult.wReqDepartment = (rt.pBookingResult.wReqDepartment = rt.pBookingResult.wReqDepartment ?? "") == "" ? "0" : rt.pBookingResult.wReqDepartment;
                rt.pBookingLeadingResult.wPaymentMethod = (rt.pBookingLeadingResult.wPaymentMethod = rt.pBookingLeadingResult.wPaymentMethod ?? "DA") == "" ? "DA" : rt.pBookingLeadingResult.wPaymentMethod;
                rt.pBookingLeadingResult.wOrderNo = string.IsNullOrEmpty(rt.pBookingLeadingResult.wOrderNo) ? "0" : rt.pBookingLeadingResult.wOrderNo;
                rt.pBookingLeadingResult.wTravelAgencyRid = rt.pBookingLeadingResult.wTravelAgencyRid <= 0 ? 1 : rt.pBookingLeadingResult.wTravelAgencyRid;
                //rt.pBookingLeadingResult.wRegion=(rt.pBookingLeadingResult.wRegion= rt.pBookingLeadingResult.wRegion??"MFM")
            }
        }
        #endregion PUBLIC FUNCTIONS
    }
}