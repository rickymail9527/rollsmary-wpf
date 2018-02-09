using CRM.Booking.BookingReceipt;
using CRM.Booking.BookingService;
using CRM.Booking.Helper;
using CRM.Booking.Model;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Booking.View.UserControls;
using CRM.Booking.ViewModel.UserControls;
using CRM.Share.Global;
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
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace CRM.Booking.ViewModel {

    internal class BookingFerryDtlViewModel : BookingBase {
        #region CLEANUP
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_ucStrCounterAndAccountVM != null) {
                _ucStrCounterAndAccountVM.PropertyChanged -= _ucStrCounterAndAccountVM_PropertyChanged;
                _ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged -= _ucStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                _ucStrCounterAndAccountVM.Cleanup();
            }

            if (_ucDebitDateVM != null) {
                _ucDebitDateVM.PropertyChanged -= _ucDebitDateVM_PropertyChanged;
                _ucDebitDateVM.Cleanup();
            }
            if (__ucAdditionalExpensesLstVM != null) {
                __ucAdditionalExpensesLstVM.PropertyChanged -= __ucAdditionalExpensesLstVM_PropertyChanged;
                __ucAdditionalExpensesLstVM.Cleanup();
            }
            if (__ucTaskSheetLstViewModel != null) {
                __ucTaskSheetLstViewModel.PropertyChanged -= __ucTaskSheetLstViewModel_PropertyChanged;
                __ucTaskSheetLstViewModel.Cleanup();
                __ucTaskSheetLstViewModel = null;
            }
            if (__ucTravelPackageVM != null) {
                __ucTravelPackageVM.Cleanup();
                __ucTravelPackageVM = null;
            }

            if (__ucDocumentLstViewModel != null) {
                __ucDocumentLstViewModel.Cleanup();
                __ucDocumentLstViewModel = null;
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BookingFerryDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private bool __isInitState = true;
        private const string __errorMessageFormat = "Booking Ferry Detail {0} - {1}";
        private GetBookingFerryResult _oldBookingFerryResultData;
        private GetBookingResult __oldBookingResult;
        private IBookingRepository __repository;
        private List<GetPassengerDetailsByBookingId_BookingResult> __oldPassengerInfoListData;
        private List<SeteVoucherResult> __oldVoucherLstData;
        private ObservableCollection<SetAllotmentTicketResult> __oldTicketAllotmentLstData;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __oldTicketType = string.Empty;
        private string __originalBookingStatus = string.Empty;
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        private ActionBookingFerryRt __actionBookingFerryResultData;
        public ActionBookingFerryRt ActionBookingFerryResultData {
            get { return __actionBookingFerryResultData; }
            set {
                Set(() => ActionBookingFerryResultData, ref __actionBookingFerryResultData, value);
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

        private bool __isAdditionalEnable = false;
        public bool IsAdditionalEnable {
            get { return this.__isAdditionalEnable; }
            set {
                Set(() => IsAdditionalEnable, ref __isAdditionalEnable, value);
            }
        }

        private bool __isAdditionalExpCancel = false;
        public bool IsAdditionalExpCancel {
            get { return this.__isAdditionalExpCancel; }
            set {
                Set(() => IsAdditionalExpCancel, ref __isAdditionalExpCancel, value);
            }
        }

        private bool __isBookingCompleted;
        public bool IsBookingCompleted {
            get { return __isBookingCompleted; }
            set {
                Set(() => IsBookingCompleted, ref __isBookingCompleted, value);
            }
        }

        private bool __isBookingEnable = true;
        public bool IsBookingEnable {
            get { return this.__isBookingEnable; }
            set {
                Set(() => IsBookingEnable, ref __isBookingEnable, value);
            }
        }

        private bool __isBookingRelatedEnable = true;
        public bool IsBookingRelatedEnable {
            get { return this.__isBookingRelatedEnable; }
            set {
                Set(() => IsBookingRelatedEnable, ref __isBookingRelatedEnable, value);
            }
        }

        private bool __isClientEnable = true;
        public bool IsClientEnable {
            get { return this.__isClientEnable; }
            set {
                Set(() => IsClientEnable, ref __isClientEnable, value);
            }
        }

        private bool __isCurrency;
        public bool IsCurrency {
            get { return __isCurrency; }
            set {
                Set(() => IsCurrency, ref __isCurrency, value);
            }
        }

        private bool __isDisplayAddionalExpenseMsg;
        public bool IsDisplayAddionalExpenseMsg {
            get { return __isDisplayAddionalExpenseMsg; }
            set {
                Set(() => IsDisplayAddionalExpenseMsg, ref __isDisplayAddionalExpenseMsg, value);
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

        private bool __isTicketAllotmenEnable = true;
        public bool IsTicketAllotmenEnable {
            get { return this.__isTicketAllotmenEnable; }
            set {
                Set(() => IsTicketAllotmenEnable, ref __isTicketAllotmenEnable, value);
            }
        }

        private bool __isTicketCollectionEnable;
        public bool IsTicketCollectionEnable {
            get { return __isTicketCollectionEnable; }
            set {
                Set(() => IsTicketCollectionEnable, ref __isTicketCollectionEnable, value);
            }
        }

        private bool __isTicketEnable = true;
        public bool IsTicketEnable {
            get { return this.__isTicketEnable; }
            set {
                Set(() => IsTicketEnable, ref __isTicketEnable, value);
            }
        }

        private bool __isucCounterEnable = true;
        public bool IsucCounterEnable {
            get { return this.__isucCounterEnable; }
            set {
                Set(() => IsucCounterEnable, ref __isucCounterEnable, value);
            }
        }

        private bool __isVoucherEnable = true;
        public bool IsVoucherEnable {
            get { return this.__isVoucherEnable; }
            set {
                Set(() => IsVoucherEnable, ref __isVoucherEnable, value);
            }
        }
        private bool __isPaymentMethod_DC = true;
        public bool IsPaymentMethod_DC {
            get { return this.__isPaymentMethod_DC; }
            set {
                Set(() => IsPaymentMethod_DC, ref __isPaymentMethod_DC, value);
            }
        }
        private bool __update { get; set; }

        private decimal __additionalFee;
        public decimal AdditionalFee {
            get { return this.__additionalFee; }
            set {
                Set(() => AdditionalFee, ref __additionalFee, value);
            }
        }

        private decimal __cost;
        public decimal Cost {
            get { return __cost; }
            set {
                Set(() => Cost, ref __cost, value);
            }
        }

        private decimal? __totalAmount;
        public decimal? TotalAmount {
            get { return __totalAmount; }
            set {
                Set(() => TotalAmount, ref __totalAmount, value);

                if (!__isInitState) {
                    switch (PaymentMethod) {
                        case "DA": //Debit in account
                        case "GC": //Gifts from company
                        case "ST-CASH": //Sun Travel-Cash
                        case "ST-AP": //Sun Travel-Alipay
                        case "ST-BT": //Sun Travel-Bank Transfer
                        case "ST-CC": //Sun Travel-Credit Card
                            BookingFerryResultData.wExpAmt = TotalAmount != null ? (decimal)TotalAmount : 0;
                            break;
                        default:
                            BookingFerryResultData.wExpAmt = 0;
                            break;
                    }
                    if (TicketType != null && TicketType != "CO" && TicketType != "T" && TicketType != "CT" && this.Cost == 0) {
                        UpdateCost();
                    }
                    if (TicketType == "T" && this.Cost == 0)
                        this.Cost = this.TotalAmount.GetValueOrDefault();
                }
            }
        }

        private decimal? __unitPrice;
        public decimal? UnitPrice {
            get { return this.__unitPrice; }
            set {
                Set(() => UnitPrice, ref __unitPrice, value);
                if (TicketType == "CO") {
                    UpdateCostforTickettype5();
                }
                CalculateTotalAmt();
                //粤通船票成本计算： (單售 - 回贈價) *數量 = 總成本
                if (TicketType == "CT" || TicketType == "ST")
                    UpdateCost();
            }
        }

        private GetBookingFerryResult __bookingFerryResultData;
        public GetBookingFerryResult BookingFerryResultData {
            get { return __bookingFerryResultData; }
            set {
                if (__bookingFerryResultData != null)
                    __bookingFerryResultData.PropertyChanged -= __bookingFerryResultData_PropertyChanged;

                Set(() => BookingFerryResultData, ref __bookingFerryResultData, value);
                __bookingFerryResultData.PropertyChanged += __bookingFerryResultData_PropertyChanged;
            }
        }

        private GetBookingResult __bookingResultData;
        public GetBookingResult BookingResultData {
            get { return __bookingResultData; }
            set {
                Set(() => BookingResultData, ref __bookingResultData, value);
            }
        }

        private GetBookingResult __objBookingResultData;
        public GetBookingResult ObjBookingResultData {
            get { return __objBookingResultData; }
            set {
                Set(() => ObjBookingResultData, ref __objBookingResultData, value);
            }
        }

        private GetDocumentByRefTable_ShareRt __getDocumentByRefTableRt;
        public GetDocumentByRefTable_ShareRt GetDocumentByRefTableRt {
            get { return __getDocumentByRefTableRt ?? (__getDocumentByRefTableRt = UcDocumentLstViewModel.GetDocumentByRefTableRt); }
        }

        private GetFerryDetailsByPackageIdResult __getFerryDetailsByPackageIdResultData;
        public GetFerryDetailsByPackageIdResult GetFerryDetailsByPackageIdResultData {
            get {
                if (__getFerryDetailsByPackageIdResultData == null) {
                    __getFerryDetailsByPackageIdResultData = new GetFerryDetailsByPackageIdResult();
                }
                return __getFerryDetailsByPackageIdResultData;
            }
            set {
                Set(() => GetFerryDetailsByPackageIdResultData, ref __getFerryDetailsByPackageIdResultData, value);
            }
        }

        private GetTaskSheetLst_Base_ShareRt __taskSheetLstRt;
        public GetTaskSheetLst_Base_ShareRt TaskSheetLstRt {
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstViewModel.TaskSheetLstRt); }
        }

        private GetTicketCollectionResult __ticketCollectionResultData;
        public GetTicketCollectionResult TicketCollectionResultData {
            get { return __ticketCollectionResultData; }
            set {
                Set(() => TicketCollectionResultData, ref __ticketCollectionResultData, value);
            }
        }

        private GetTicketCollectionResult __ticketCollectionResultOldData { get; set; }

        private ICommand __addAllotmentCmd;
        public ICommand AddAllotmentCmd {
            get {
                if (__addAllotmentCmd == null) {
                    __addAllotmentCmd = new RelayCommand(() => AddTicketAllotment());
                }
                return __addAllotmentCmd;
            }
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

        private ICommand __getTicketTypeSelectedCommand;
        public ICommand GetTicketTypeSelectedCommand {
            get {
                if (__getTicketTypeSelectedCommand == null) {
                    __getTicketTypeSelectedCommand = new RelayCommand<object>((param) => SelectValue((param as string)));
                }
                return __getTicketTypeSelectedCommand;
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

        private ICommand __removeTicketAllotment;
        public ICommand removeTicketAllotment {
            get {
                if (__removeTicketAllotment == null)
                    __removeTicketAllotment = new RelayCommand<object>((param) => RemoveTicketAllotment(param));
                return __removeTicketAllotment;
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

        private int? __quantity;
        public int? Quantity {
            get { return this.__quantity; }
            set {
                decimal oldQuantity = __quantity.HasValue && __quantity.Value > 0 ? __quantity.Value : 1;
                Set(() => Quantity, ref __quantity, value);
                CalculateTotalAmt();
                if (!__isInitState) {
                    this.Cost = this.Cost / oldQuantity * (__quantity.HasValue ? __quantity.Value : 1);
                }
            }
        }

        private long __routeRID;
        public long RouteRID {
            get { return __routeRID; }
            set {
                Set(() => RouteRID, ref __routeRID, value);
                if (!__isInitState) {
                    if (TicketType != "CO" && TicketType != "T") {
                        UpdateUnitPrice();
                        UpdateCost();
                    } else {
                        this.UnitPrice = 0;
                        this.Cost = 0;
                    }
                }
            }
        }

        private ObservableCollection<GetPassengerDetailsByBookingId_BookingResult> __getPassengerDetailsByBookingIdResult;
        public ObservableCollection<GetPassengerDetailsByBookingId_BookingResult> GetPassengerDetailsByBookingIdResult {
            get { return this.__getPassengerDetailsByBookingIdResult; }
            set {
                Set(() => GetPassengerDetailsByBookingIdResult, ref __getPassengerDetailsByBookingIdResult, value);
            }
        }

        private ObservableCollection<Option> __giftReasonLst;
        public ObservableCollection<Option> GiftReasonLst {
            get { return this.__giftReasonLst; }
            set {
                Set(() => GiftReasonLst, ref __giftReasonLst, value);
            }
        }

        private ObservableCollection<Option> __travelAgencyLst;
        public ObservableCollection<Option> TravelAgencyLst {
            get { return this.__travelAgencyLst; }
            set {
                Set(() => TravelAgencyLst, ref __travelAgencyLst, value);
                RaisePropertyChanged("TravelAgencyLst");
            }
        }

        private ObservableCollection<Option> _currencyLst;
        public ObservableCollection<Option> CurrencyLst {
            get { return this._currencyLst; }
            set {
                Set(() => CurrencyLst, ref _currencyLst, value);
            }
        }

        private ObservableCollection<Option> _paymentMethodLst;
        public ObservableCollection<Option> PaymentMethodLst {
            get { return this._paymentMethodLst; }
            set {
                Set(() => PaymentMethodLst, ref _paymentMethodLst, value);
            }
        }

        private ObservableCollection<Option> _routeLst;
        public ObservableCollection<Option> RouteLst {
            get { return this._routeLst; }
            set {
                Set(() => RouteLst, ref _routeLst, value);
            }
        }

        private ObservableCollection<Option> _ticketCollectionPointLst;
        public ObservableCollection<Option> TicketCollectionPointLst {
            get { return this._ticketCollectionPointLst; }
            set {
                Set(() => TicketCollectionPointLst, ref _ticketCollectionPointLst, value);
            }
        }

        private ObservableCollection<Option> _ticketTypeLst;
        public ObservableCollection<Option> TicketTypeLst {
            get { return this._ticketTypeLst; }
            set {
                Set(() => TicketTypeLst, ref _ticketTypeLst, value);
            }
        }

        private ObservableCollection<Option> _travelClassLst;
        public ObservableCollection<Option> TravelClassLst {
            get { return this._travelClassLst; }
            set {
                Set(() => TravelClassLst, ref _travelClassLst, value);
            }
        }

        private ObservableCollection<SetAllotmentTicketResult> __TicketAllotmentLstData;
        public ObservableCollection<SetAllotmentTicketResult> TicketAllotmentLstData {
            get { return __TicketAllotmentLstData; }
            set { Set(() => TicketAllotmentLstData, ref __TicketAllotmentLstData, value); }
        }

        private ObservableCollection<SeteVoucherResult> __removeVoucherLstData;
        public ObservableCollection<SeteVoucherResult> RemoveVoucherLstData {
            get { return __removeVoucherLstData; }
            set { Set(() => RemoveVoucherLstData, ref __removeVoucherLstData, value); }
        }

        private ObservableCollection<SeteVoucherResult> __voucherLstData;
        public ObservableCollection<SeteVoucherResult> VoucherLstData {
            get { return __voucherLstData; }
            set { Set(() => VoucherLstData, ref __voucherLstData, value); }
        }

        private Option __selectedRoute;
        public Option SelectedRoute {
            get { return this.__selectedRoute; }
            set {
                Set(() => SelectedRoute, ref __selectedRoute, value);
                RouteRID = value != null && value.Key != " " ? Convert.ToInt64(value.Key) : 0;
            }
        }

        private Option __selectedSupplier;
        public Option SelectedSupplier {
            get { return this.__selectedSupplier; }
            set {
                Set(() => SelectedSupplier, ref __selectedSupplier, value);
                if (BookingFerryResultData != null) { BookingFerryResultData.wTravelAgencyRid = value != null ? Convert.ToInt64(value.Key) : 0; }
            }
        }

        private Option __selectedTicCollPoint;
        public Option SelectedTicCollPoint {
            get {
                return __selectedTicCollPoint;
            }
            set {
                Set(() => SelectedTicCollPoint, ref __selectedTicCollPoint, value);
                if (TicketCollectionResultData != null) {
                    TicketCollectionResultData.wTicCollPoint = value != null ? value.Key : string.Empty;
                    SelectedCollPointAddress = value != null ? value.wDescr : string.Empty;
                }
            }
        }

        private string __selectedCollPointAddress;
        public string SelectedCollPointAddress {
            get { return __selectedCollPointAddress; }
            set {
                Set(() => SelectedCollPointAddress, ref __selectedCollPointAddress, value);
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

        private string __ferryClassCd;
        public string FerryClassCd {
            get { return __ferryClassCd; }
            set {
                Set(() => FerryClassCd, ref __ferryClassCd, value);

                if (!__isInitState) {
                    if (TicketType != null && TicketType != "CO" && TicketType != "T") {
                        UpdateUnitPrice();
                        UpdateCost();
                    } else {
                        this.Cost = 0;
                        this.UnitPrice = 0;
                    }
                }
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
                        BookingFerryResultData.wExpAmt = 0;
                        break;

                    case "DA": //Debit in account
                    case "ST-CASH": //Sun Travel-Cash
                    case "ST-AP": //Sun Travel-Alipay
                    case "ST-BT": //Sun Travel-Bank Transfer
                    case "ST-CC": //Sun Travel-Credit Card
                        BookingFerryResultData.wExpAmt = TotalAmount != null ? (decimal)TotalAmount : 0;
                        break;

                    case "GC": //Gifts from company
                        BookingFerryResultData.wExpAmt = TotalAmount != null ? (decimal)TotalAmount : 0;
                        break;

                    default:
                        BookingFerryResultData.wExpAmt = 0;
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
                    BookingResultData.wGiftReasonCd = "";
                }
            }
        }

        private string __refNo;
        public string RefNo {
            get { return __refNo; }
            set {
                Set(() => RefNo, ref __refNo, value);
            }
        }

        private string __ticketType;
        public string TicketType {
            get { return __ticketType; }
            set {
                if (__ticketType != null)
                    __oldTicketType = __ticketType;
                Set(() => TicketType, ref __ticketType, value);

                if (!__isInitState) {
                    if (TicketType != null && TicketType != "CO" && TicketType != "T") {
                        UpdateUnitPrice();
                        UpdateCost();
                    } else if (TicketType == "CO") {
                        UpdateCostforTickettype5();
                    } else {
                        this.UnitPrice = 0;
                        this.Cost = 0;
                    }
                    if (TicketType == "T")
                        this.Cost = this.TotalAmount.GetValueOrDefault();
                }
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

        private UcDebitDateViewModel _ucDebitDateVM;
        public UcDebitDateViewModel UCDebitDateVM {
            get {
                //Load when using control
                if (_ucDebitDateVM == null) {
                    _ucDebitDateVM = new UcDebitDateViewModel();
                    _ucDebitDateVM.PropertyChanged += _ucDebitDateVM_PropertyChanged;
                }
                return _ucDebitDateVM;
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

        private UcPassengerInfoModel _passengerInfoModelData;
        public UcPassengerInfoModel PassengerInfoModelData {
            get { return _passengerInfoModelData; }
            set {
                Set(() => PassengerInfoModelData, ref _passengerInfoModelData, value);
            }
        }

        private string _passengerStatus;
        public string PassengerStatus {
            get { return _passengerStatus; }
            set {
                Set(() => PassengerStatus, ref _passengerStatus, value);
            }
        }
        private string _routeName;
        public string RouteName {
            get { return _routeName; }
            set {
                Set(() => RouteName, ref _routeName, value);
            }
        }
        private string _supplierName;
        public string SupplierName {
            get { return _supplierName; }
            set {
                Set(() => SupplierName, ref _supplierName, value);
            }
        }
        private string _ticCollPointName;
        public string TicCollPointName {
            get { return _ticCollPointName; }
            set {
                Set(() => TicCollPointName, ref _ticCollPointName, value);
            }
        }
        private UcStrCounterAndAccountViewModel _ucStrCounterAndAccountVM;
        public UcStrCounterAndAccountViewModel UcStrCounterAndAccountVM {
            get {
                ///////Load when using control
                if (_ucStrCounterAndAccountVM == null) {
                    _ucStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Visible, false, false);
                    _ucStrCounterAndAccountVM.PropertyChanged += _ucStrCounterAndAccountVM_PropertyChanged;
                    _ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged += _ucStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                }
                return _ucStrCounterAndAccountVM;
            }
            set {
                if (_ucStrCounterAndAccountVM != null)
                    _ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged -= _ucStrCounterAndAccountVM_UcAgentVM_PropertyChanged;

                Set(() => UcStrCounterAndAccountVM, ref _ucStrCounterAndAccountVM, value);

                if (_ucStrCounterAndAccountVM != null)
                    _ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged += _ucStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
            }
        }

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

        private Visibility __isVisAddMode;
        public Visibility IsVisAddMode {
            get { return __isVisAddMode; }
            set {
                Set(() => IsVisAddMode, ref __isVisAddMode, value);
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
        public BookingFerryDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        protected override long? BookingRefRid => this.BookingFerryResultData?.wBookingRid;

        protected override GetBookingReceiptRt GetBookingReceiptRt() {
            return new GetBookingReceiptRt {
                FunctionCd = this.FunctionCd,
                CustomerName = this.UcStrCounterAndAccountVM.wOwnerName,
                CustomerPhone = this.UcStrCounterAndAccountVM.wOwnerAuthTelephone,
                CreateUsrName = this.BookingFerryResultData.wCreatedByCName, //經手人為建立者
                ReceitNo = this.BookingFerryResultData.wRefNo,  //發票單號為eBooking.wRefNo
                CurrencyType = this.BookingFerryResultData.wCurrCode,
                PayMethod = this.PaymentMethodLst.FirstOrDefault(item => item.Key == this.PaymentMethod)?.Title?.Replace($"{this.PaymentMethod} - ", ""),
                Bookings = new BookingRt[] {
                    new BookingRt {
                        BookingRid = this.BookingRefRid,
                        BookingRefNo = this.BookingFerryResultData.wRefNo,
                        BookingType = Lang.wFerryTicket,
                        UnitPrice = this.UnitPrice,
                        Quantity = this.Quantity,
                        DebitDate = this.UCDebitDateVM.wDebitDate,
                        Contents = new BookingFerryInfo[] {
                            new BookingFerryInfo {
                                TicketType = this.TicketTypeLst.FirstOrDefault(item => item.Key == this.TicketType)?.Title?.Replace($"{this.TicketType} - ", ""),
                                Route =  this.SelectedRoute?.Title?.Split(',').Last().Trim(),
                                TravalClass = this.TravelClassLst.FirstOrDefault(item => item.Key == this.FerryClassCd)?.Title?.Replace($"{this.FerryClassCd} - ", ""),
                                DepartureDateTime = BookingFerryResultData.wDepartDt
                            }
                        }
                    }
                }
            };
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                if ((_oldBookingFerryResultData != null) && (_oldBookingFerryResultData.wReceiptNo != BookingFerryResultData.wReceiptNo ||
                    _oldBookingFerryResultData.wOrderNo != BookingFerryResultData.wOrderNo ||
                    _oldBookingFerryResultData.wDepartDt != BookingFerryResultData.wDepartDt ||
                    _oldBookingFerryResultData.wExpAmt != BookingFerryResultData.wExpAmt ||
                    _oldBookingFerryResultData.wUseBlackCard != BookingFerryResultData.wUseBlackCard ||
                    _oldBookingFerryResultData.wWaived != BookingFerryResultData.wWaived ||
                    _oldBookingFerryResultData.wRemark != BookingFerryResultData.wRemark))
                    IsDirty = true;
            }
            if (!IsDirty) IsDirty = IsTicketCollectionChanged();
            if (!IsDirty) IsDirty = CompareVoucherChanges();
            if (!IsDirty) IsDirty = IsAllotmentChanged();

            return base.Before_CloseCommand();
        }

        public override bool Before_SaveCommand() {
            if (!BeforeSaveBookingResult()) {
                return false;
            } else if (!BeforeSaveBookingFerryResult()) {
                return false;
            }
            if (!UCDebitDateVM.ValidateCancelStatus(BookingFerryResultData.wBookingStatus, Lang.wBookingFerry)) {
                return false;
            }

            ShowAddionalExpInProgressMsg(true);

            return base.Before_SaveCommand();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            IsAdditionalExpCancel = false;
            if (pRtn != null) {
                if (string.Equals(pFunctionCd, "BOOKINGFERRYTICKETALLOTMENT")) {
                    AddTicketAllotmentLstData(pRtn);
                } else if (string.Equals(pFunctionCd, "VOUCHERLST") && ((string.IsNullOrEmpty(pRtn.bFunctionCd)) || (!pRtn.bFunctionCd.ToLower().Equals("additionalexpensedtl")))) {
                    AddVoucherLstData(pRtn);
                }
            }
            if (pRtnType == PopupResultType.Cancel && string.Equals(pFunctionCd, "ADDITIONALEXPENSEDTL")) {
                IsAdditionalExpCancel = true;
            }
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        public async override void Preload() {
            //Convert GetBookingFerry_MasterResult to GetBookingFerryResult, which come from worklog
            if (ParamIn.bActionType == ActionType.UPDATE && ParamIn.bPageActionType?.Equals("WorkLogLst") == true)
                ParamIn.bData = Utils.CopyTo<object, GetBookingFerryResult>(ParamIn.bData);

            //工作日誌、不達標【相關訂務】
            if (ParamIn.bActionType == ActionType.UPDATE && new[] { "TaskSheetDtl", "UnqualifiedDtl" }.Contains(ParamIn.bPageActionType?.ToString())) {
                ParamIn.bData = null;
                var result = await Task.Factory.StartNew(() => this.__repository.GetBookingFerry(new GetBookingFerryRt() {
                    pBookingRefRid = ParamIn.bRowID,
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
            // If this is null then featch value.
            if (UcStrCounterAndAccountVM == null)
                UcStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Visible, false, false);

            UcStrCounterAndAccountVM.IsInitState = true;
            UcStrCounterAndAccountVM.IsUpdate = false;
            __ucTravelPackageVM.IsInitState = true;
            _oldBookingFerryResultData = new GetBookingFerryResult();
            VoucherLstData = new ObservableCollection<SeteVoucherResult>();
            __ticketCollectionResultOldData = new GetTicketCollectionResult();
            TicketAllotmentLstData = new ObservableCollection<SetAllotmentTicketResult>();
            __oldTicketAllotmentLstData = new ObservableCollection<SetAllotmentTicketResult>();

            List<Task> _taskList = new List<Task>();
            LoadData(_taskList);
            Task.WaitAll(_taskList.ToArray());

            //2017-8-8 Fix新加的Role 當不點選權限時，會出現頁面可點，但Click后沒反應的現象，所以去掉true的command設定
            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            // Set_CommandEnable(CommandLst.SaveCommand, true);
            ActionBookingFerryResultData = new ActionBookingFerryRt() { bIp = LoginInfo.wCurrentIp };
            BookingResultData = new GetBookingResult();
            __oldBookingResult = new GetBookingResult();
            BookingFerryResultData = new GetBookingFerryResult();
            TicketCollectionResultData = new GetTicketCollectionResult();
            RemoveVoucherLstData = new ObservableCollection<SeteVoucherResult>();
            IsVisAddMode = Visibility.Collapsed;
            IsShowCopy = Visibility.Hidden;
            if (ParamIn.bPageActionType != null && ParamIn.bPageActionType.Equals("FerryTravelPackage")) {
                if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                    EnableFerryFieldsForTravelPkg();
                    if (ParamIn != null && ParamIn.bData != null) {
                        ActionBookingTravelPkgResultData = (ParamIn.bData as ActionBookingTravelPackageRt);
                        UcStrCounterAndAccountVM.IsEnable = true;
                        UCDebitDateVM.IsEnable = true;
                        //BookingFerryResultData.wCurrCode = SysInfo.mServiceCounter.Where(x => x.RowID == LoginInfo.wServiceCounterRid).Select(y => y.wCurrCode).FirstOrDefault();
                        //if (BookingFerryResultData.wCurrCode == null) {
                        //    _oldBookingFerryResultData.wCurrCode = BookingFerryResultData.wCurrCode;
                        //}
                        UCDebitDateVM.wExpenseDateTime = RollsMary.Share.Utils.Now;
                        if (ActionBookingTravelPkgResultData != null) {
                            UcTravelPackageVM.wTravePkgRid = ActionBookingTravelPkgResultData.pBookingTravelPackageResult.RowID.ToString();
                            BookingResultData.wTravePkgRid = ActionBookingTravelPkgResultData.pBookingTravelPackageResult.RowID;
                            await LoadBookingDetailsByTravelPackage(ActionBookingTravelPkgResultData);
                        }
                        PaymentMethod = "TP";
                        Quantity = 1;
                        FerryClassCd = "";
                        TicketType = "";
                        RefNo = "";
                        Cost = 0;
                        UCDebitDateVM.wExpenseDateTime = RollsMary.Share.Utils.Now;
                        BookingFerryResultData = new GetBookingFerryResult() {
                            wQuantity = 1,
                            wCost = 0,
                            wPaymentMethod = "TP",
                            wClassCd = string.Empty,
                            wRemark = string.Empty,
                            wStatus = 'A',
                            wTicketType = "",
                            wOrderNo = "",
                            wRefNo = "",
                            wReceiptNo = "",
                            wBookingStatus = "P",
                            wCurrCode = LoginInfo.wCurrCode,
                            wDepartDt = RollsMary.Share.Utils.Now
                        };
                        KeepOldValues();
                    }
                } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    EnableFerryFieldsForTravelPkg();
                    GetFerryDetailsByPackageIdResultData = (ParamIn.bData as GetFerryDetailsByPackageIdResult);
                    if (GetFerryDetailsByPackageIdResultData != null) {
                        UCDebitDateVM.Status = GetFerryDetailsByPackageIdResultData.wBookingStatus;
                        BookingResultData.wTravePkgRid = GetFerryDetailsByPackageIdResultData.wTravePkgRid;
                        await LoadBookingDetailsByTravelPackage(GetFerryDetailsByPackageIdResultData);

                        //test
                        GetBookingFerryRp _rp = __repository.GetBookingFerry(new GetBookingFerryRt() { pBookingRefRid = GetFerryDetailsByPackageIdResultData.wBookingRid, bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                        if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {
                            BookingFerryResultData = _rp.wLst.FirstOrDefault();
                        }

                        _taskList = new List<Task>();
                        _taskList.Add(Task.Factory.StartNew(() => LoadFerryBookingDetailsByTravelPkg(GetFerryDetailsByPackageIdResultData)));
                        _taskList.Add(Task.Factory.StartNew(() => LoadOtherDataByTravelPkg(GetFerryDetailsByPackageIdResultData)));
                        _taskList.Add(Task.Factory.StartNew(() => LoadPersonDetails(GetFerryDetailsByPackageIdResultData.wBookingRid)));
                        _taskList.Add(Task.Factory.StartNew(() => LoadAdditionalExpenseDetails(GetFerryDetailsByPackageIdResultData.wBookingRid)));
                        Task.WaitAll(_taskList.ToArray());

                        //Related Booking & Booking Related Expenses Transaction
                        if (GetFerryDetailsByPackageIdResultData.wBookingRid > 0) {
                            GetDocumentByRefTableRt.pRefRID = GetFerryDetailsByPackageIdResultData.wBookingRid;
                            GetDocumentByRefTableRt.pRefTable = "eBooking";

                            #region Booking Related Expenses Transaction
                            UcBookingRelatedExpTranVM.BookingRid = GetFerryDetailsByPackageIdResultData.wBookingRid;
                            UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                            UcBookingRelatedExpTranVM.Status = 'A';
                            UcBookingRelatedExpTranVM.LoadData();
                            #endregion Booking Related Expenses Transaction

                            UcCashTransferVM.BookingRid = GetFerryDetailsByPackageIdResultData.wBookingRid;
                            await UcCashTransferVM.LoadData();
                        }

                        if (!string.IsNullOrEmpty(GetFerryDetailsByPackageIdResultData.wRefNo)) {
                            RefNo = Lang.wBookingRefNo + " " + GetFerryDetailsByPackageIdResultData.wRefNo;
                        }
                        KeepOldValues();
                    }
                }
            } else {
                if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                    UcStrCounterAndAccountVM.IsEnable = true;
                    UCDebitDateVM.IsEnable = true;
                    BookingFerryResultData.wCurrCode = SysInfo.mServiceCounter.Where(x => x.RowID == LoginInfo.wServiceCounterRid).Select(y => y.wCurrCode).FirstOrDefault(); ;
                    //if (BookingFerryResultData.wCurrCode == null) {
                    BookingFerryResultData.wCurrCode = "HKD";
                    //}
                    PaymentMethod = "DA";
                    Quantity = 1;
                    FerryClassCd = "";
                    TicketType = "";
                    RefNo = "";
                    Cost = 0;
                    UCDebitDateVM.wExpenseDateTime = RollsMary.Share.Utils.Now;
                    BookingFerryResultData = new GetBookingFerryResult() {
                        wQuantity = 1,
                        wCost = 0,
                        wPaymentMethod = "DA",
                        wClassCd = string.Empty,
                        wRemark = string.Empty,
                        wStatus = 'A',
                        wTicketType = "",
                        wOrderNo = "",
                        wRefNo = "",
                        wReceiptNo = "",
                        wBookingStatus = "P",
                        wCurrCode = LoginInfo.wCurrCode,
                        wDepartDt = RollsMary.Share.Utils.Now
                    };

                    KeepOldValues();
                    KeepOldBookingObj();
                } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    //暂时隐藏
                    //IsShowCopy = Visibility.Visible;
                    // Get Booking Visa Object when comes from voucher
                    //Rewrite: The Loading Part is totally rubbish & no hope
                    long _bookingRid = (ParamIn.bData is GetBookingFerryResult) ? (ParamIn.bData as GetBookingFerryResult).wBookingRid : ParamIn.bRowID;
                    GetBookingFerryRp _rp = __repository.GetBookingFerry(new GetBookingFerryRt() { pBookingRefRid = _bookingRid, bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                    if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {
                        ParamIn.bData = BookingFerryResultData = _rp.wLst.FirstOrDefault();
                    }

                    //BookingFerryResultData = ParamIn.bData as GetBookingFerryResult;
                    RefNo = Lang.wBookingRefNo + " " + BookingFerryResultData.wRefNo;
                    UCDebitDateVM.Status = BookingFerryResultData.wBookingStatus;
                    UCDebitDateVM.UcUpdatedbyVM.wUpdByCName = BookingFerryResultData.wUpdByCName;
                    UCDebitDateVM.UcUpdatedbyVM.wUpdDt = BookingFerryResultData.wUpdDt;
                    UCDebitDateVM.UcUpdatedbyVM.wCreateDate = BookingFerryResultData.wCrtDt;
                    UCDebitDateVM.UcUpdatedbyVM.wCreatedByCName = BookingFerryResultData.wCreatedByCName;
                    UCDebitDateVM.UcUpdatedbyVM.IsShow = true;
                    LoadPersonDetails(BookingFerryResultData.wBookingRid);
                    await GetBooking();
                    _taskList = new List<Task>();
                    _taskList.Add(Task.Factory.StartNew(() => GetAllotmentTicket()));
                    _taskList.Add(Task.Factory.StartNew(() => LoadVoucher(BookingFerryResultData.wBookingRid)));
                    _taskList.Add(Task.Factory.StartNew(() => GetTicketCollection()));
                    _taskList.Add(Task.Factory.StartNew(() => LoadAdditionalExpenseDetails(BookingFerryResultData.wBookingRid)));
                    Task.WaitAll(_taskList.ToArray());

                    //Related Booking & UC TaskSheetLst & Booking Releated Expenses Transaction
                    if (BookingFerryResultData.wBookingRid > 0) {
                        GetDocumentByRefTableRt.pRefRID = BookingFerryResultData.wBookingRid;
                        GetDocumentByRefTableRt.pRefTable = "eBooking";
                    }
                    //UC TaskSheetLst
                    if (BookingFerryResultData.wBookingRid > 0) {
                        IsVisAddMode = Visibility.Visible;
                        TaskSheetLstRt.pRelatedRid = BookingFerryResultData.wBookingRid;
                        TaskSheetLstRt.pRelatedType = "eBooking";

                        #region Booking Related Expenses Transaction
                        UcBookingRelatedExpTranVM.BookingRid = BookingFerryResultData.wBookingRid;
                        UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                        UcBookingRelatedExpTranVM.Status = 'A';
                        UcBookingRelatedExpTranVM.LoadData();
                        #endregion Booking Related Expenses Transaction

                        UcCashTransferVM.BookingRid = BookingFerryResultData.wBookingRid;
                        await UcCashTransferVM.LoadData();
                    }

                    RouteRID = BookingFerryResultData.wRouteRid;
                    if (RouteRID > 0 && RouteLst != null && RouteLst.Count > 0) {
                        SelectedRoute = RouteLst.Where(dl => dl.Key == RouteRID.ToString()).FirstOrDefault();
                    }

                    /**********请不要随便修改以下代码的顺序***********/
                    FerryClassCd = BookingFerryResultData.wClassCd;
                    TotalAmount = BookingFerryResultData.wTotalAmt;
                    Cost = BookingFerryResultData.wCost;
                    PaymentMethod = BookingFerryResultData.wPaymentMethod;
                    UnitPrice = BookingFerryResultData.wUnitAmt;
                    Quantity = BookingFerryResultData.wQuantity;
                    TicketType = BookingFerryResultData.wTicketType;
                    /**********************************************/

                    KeepOldValues();
                } else if (ParamIn.bActionType.Equals(ActionType.COPY)) {
                    ActionBookingFerryRt actionBooking = ParamIn.bData as ActionBookingFerryRt;
                    GetBookingResult tempResult = new GetBookingResult();
                    RollsMary.Share.Utils.CopyClassProperties(actionBooking.pBookingResult, ref tempResult);
                    BookingResultData = tempResult;
                    ParamIn.bData = BookingFerryResultData = actionBooking.pBookingFerryResult;
                    //取票地点
                    GetTicketCollectionCopy(actionBooking);
                    //场馆及户口
                    await LoadBookingDetailDataCopy();
                    //旅游套票
                    UcTravelPackageVM.wTravePkgRid = BookingResultData.wTravePkgRid.ToString();
                    UcTravelPackageVM.wEventCodeRid = BookingResultData.wEventCodeRid;
                    if (UcTravelPackageVM.EventCodeLst != null && UcTravelPackageVM.EventCodeLst.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0) {
                        UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.Where(obj => obj.Key == UcTravelPackageVM.wEventCodeRid.ToString()).FirstOrDefault();
                    }
                    UcStrCounterAndAccountVM.IsEnable = true;
                    UCDebitDateVM.IsEnable = true;
                    UCDebitDateVM.wExpenseDateTime = RollsMary.Share.Utils.Now;

                    RouteRID = BookingFerryResultData.wRouteRid;
                    if (RouteRID > 0 && RouteLst != null && RouteLst.Count > 0) {
                        SelectedRoute = RouteLst.Where(dl => dl.Key == RouteRID.ToString()).FirstOrDefault();
                    }
                    FerryClassCd = BookingFerryResultData.wClassCd;
                    TotalAmount = BookingFerryResultData.wTotalAmt;
                    Cost = BookingFerryResultData.wCost;
                    PaymentMethod = BookingFerryResultData.wPaymentMethod;
                    UnitPrice = BookingFerryResultData.wUnitAmt;
                    Quantity = BookingFerryResultData.wQuantity;
                    TicketType = BookingFerryResultData.wTicketType;
                    BookingFerryResultData.wBookingStatus = "P";
                    KeepOldValues();
                    KeepOldBookingObj();
                    ParamIn.bActionType = ActionType.INSERT;
                }
            }
            // SMS
            __originalBookingStatus = BookingFerryResultData.wBookingStatus;
            this.Set_ViewModel();
            __update = true;
            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
               (string.Equals(this.BookingStatus, "P", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(this.BookingStatus, "A", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(this.BookingStatus, "I", StringComparison.OrdinalIgnoreCase)));
            //if (BookingFerryResultData != null)
            //    LockUnLockFields(BookingFerryResultData.wBookingStatus);

            //设置InitState=true时，必须先update view，否则可能会影响到数据（例如：户主电话）
            System.Windows.Forms.Application.DoEvents();

            UcStrCounterAndAccountVM.IsInitState = __ucTravelPackageVM.IsInitState = __isInitState = false;

            if (ParamIn != null) {
                this.PageActionType = ParamIn.bActionType;

                if (UcStrCounterAndAccountVM != null)
                    UcStrCounterAndAccountVM.PageActionType = this.PageActionType;
            }
            if (TravelAgencyLst != null && TravelAgencyLst.Count > 0 && BookingFerryResultData.wTravelAgencyRid > 0) {
                SelectedSupplier = TravelAgencyLst.Where(obj => obj.Key == BookingFerryResultData.wTravelAgencyRid.ToString()).FirstOrDefault();
            }
            if (PaymentMethod == "DC" && UcCashTransferVM != null && UcCashTransferVM.CashTransferLst_UserControlData != null && UcCashTransferVM.CashTransferLst_UserControlData.Count > 0)
                IsPaymentMethod_DC = false;
            UcStrCounterAndAccountVM.IsInitState = false;
            base.Preload();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                case "ALLOTMENTOFFERRYRECORDLST":
                    OnDeleteTicketAllotmentData(pParam.bData as SetAllotmentTicketResult);
                    break;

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
            BookingFerryResultData.wBookingStatus = "CL";
            //BookingFerryResultData.wStatusName = "Cancelled";
            UCDebitDateVM.Status = BookingFerryResultData.wBookingStatus;
            BookingResultData.wCancelDt = RollsMary.Share.Utils.Now;
            BookingResultData.wCancelBy = (long)LoginInfo.wUserRid;
            UCDebitDateVM.wCancelDate = BookingResultData.wCancelDt;
            BookingResultData.wCancelReasonCd = UCDebitDateVM.wCancelReason;
            BookingResultData.wOtherReason = UCDebitDateVM.wOtherReason;
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            //if (BookingFerryResultData != null)
            //    LockUnLockFields(BookingFerryResultData.wBookingStatus);

            UCDebitDateVM.IsCancelDebitVisible = false;
            UCDebitDateVM.IsCancelVisible = true;

            base.Run_CancelCommand();
        }

        public override void Run_ConfirmPaymentCommand() {
            string tempStatus = BookingFerryResultData.wBookingStatus;
            BookingFerryResultData.wBookingStatus = "C";
            if (BeforeSaveBookingResult() && BeforeSaveBookingFerryResult() && UCDebitDateVM.ValidateCancelStatus(BookingFerryResultData.wBookingStatus, Lang.wBookingFerry)) {
                //取消按金金額
                UcStrCounterAndAccountVM.wDepositAmt = 0;
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;

                //if (BookingFerryResultData != null)
                //    LockUnLockFields(BookingFerryResultData.wBookingStatus);

                UCDebitDateVM.IsOtherReasonVisible = false;
                UCDebitDateVM.IsCancelVisible = false;

                base.Run_ConfirmPaymentCommand();
            } else {
                BookingFerryResultData.wBookingStatus = tempStatus;
            }
        }

        public override void Run_DelCommand() {
            try {
                GetBookingFerryResult result = _oldBookingFerryResultData;
                ActionBookingFerryRt _rt = new ActionBookingFerryRt();
                ActionBookingFerryResultData = new ActionBookingFerryRt() { bIp = LoginInfo.wCurrentIp };
                ActionBookingFerryResultData.pBookingFerryResult = new GetBookingFerryResult();
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();
                SetFerryBookingDetails(result);
                SetBookingFerryActivityLogForDelete(result);
                loadAllotment(result);
                LoadVoucher(result.wBookingRid);
                if (VoucherLstData != null && VoucherLstData.Count > 0) {
                    ActionBookingFerryResultData.pEVoucherResult = VoucherLstData.ToArray();
                }
                if (TicketAllotmentLstData != null) {
                    ActionBookingFerryResultData.pAllotmentTicketResult = TicketAllotmentLstData.ToArray();
                }
                _rt = ActionBookingFerryResultData;
                _rt.bActionType = 'D';
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;

                ActionBookingFerryRp _rp = __repository.ActionBookingFerry(_rt, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Ferry Delete", ex.Message));
            }

            base.Run_DelCommand();
            base.Run_CloseCommand();
        }

        public override void Run_RefundCommand() {
            BookingFerryResultData.wBookingStatus = "RF";
            UCDebitDateVM.Status = BookingFerryResultData.wBookingStatus;
            // BookingFerryResultData.wStatusName = "Refunded";
            BookingResultData.wCancelDebitDt = DateTime.Now.Date;
            BookingResultData.wCancelDt = DateTime.Now.Date;
            UCDebitDateVM.wCancelDate = BookingResultData.wCancelDt;
            UCDebitDateVM.wCancelDebitDate = BookingResultData.wCancelDebitDt;
            BookingResultData.wCancelBy = (long)LoginInfo.wUserRid;
            BookingResultData.wCancelReasonCd = UCDebitDateVM.wCancelReason;
            BookingResultData.wOtherReason = UCDebitDateVM.wOtherReason;
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            //if (BookingFerryResultData != null)
            //    LockUnLockFields(BookingFerryResultData.wBookingStatus);

            UCDebitDateVM.IsCancelVisible = true;
            UCDebitDateVM.IsCancelDebitVisible = true;
            base.Run_RefundCommand();
        }

        public override void Run_ResetCommand() {
            base.Run_ResetCommand();
        }

        public override void Run_SaveCommand() {
            SaveBookingResults();

            base.Run_SaveCommand();
        }

        public override void Run_TicketCollectionCommand() {
            if (string.IsNullOrWhiteSpace(TicketCollectionResultData.wTicCollPoint)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketCollection, " " + Lang.wTicketCollectionPoint)));
                return;
            }
            TicketCollectionResultData.wIsCollected = "true";
            TicketCollectionResultData.wCollDate = RollsMary.Share.Utils.Now;
            TicketCollectionResultData.wUpdDt = RollsMary.Share.Utils.Now;

            //if (BookingFerryResultData != null)
            //    LockUnLockFields(BookingFerryResultData.wBookingStatus);
            UCDebitDateVM.IsOtherReasonVisible = false;
            UCDebitDateVM.IsCancelDebitVisible = false;
            UCDebitDateVM.IsCancelVisible = false;
        }

        public override void Run_UnqualifiedCommand() {
            if (this.BookingFerryResultData?.wBookingRid > 0) {
                var _result = new GetUnqualifiedResult {
                    wAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount,
                    wBookingRid = this.BookingFerryResultData.wBookingRid,
                    wBookingType = "eBooking"
                };

                ModelBase _param = new ModelBase() { bData = _result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.BOOKINGFERRYDTL };
                CreatePopup(typeof(UnqualifiedDtlView), "", _param, true, ActionType.INSERT, true, false);

                if (_param.bRefNo == "UNQUILIFED" && _param.bRowID > 0) {
                    //BookingFerryResultData.wUnqualifiedRid = _param.bRowID;
                    Set_CommandEnable(CommandLst.Ext1Command, false);
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                    Set_CommandEnable(CommandLst.Ext3Command, false);

                    BookingFerryResultData.wBookingStatus = "UQ";
                    // BookingFerryResultData.wStatusName = "Unqualified";
                    UCDebitDateVM.Status = BookingFerryResultData.wBookingStatus;
                    UcStrCounterAndAccountVM.wDepositAmt = 0;
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    UCDebitDateVM.IsOtherReasonVisible = false;
                    UCDebitDateVM.IsCancelVisible = false;
                }
            }
            //if (BookingFerryResultData != null)
            //    LockUnLockFields(BookingFerryResultData.wBookingStatus);
            base.Run_UnqualifiedCommand();
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.BOOKINGFERRYDTL;
            ModuleTitle = "BOOKINGFERRYDTL";
            TitleName = Lang.typeBOOKINGFERRYDTL_Core;

            if (BookingFerryResultData != null && !string.IsNullOrEmpty(BookingFerryResultData.wRefNo)) {
                if (TicketCollectionResultData != null && TicketCollectionResultData.wIsCollected == null)
                    IsCollected = false;
                else
                    IsCollected = true;

                /*------- Status Management Comman Code Started ----*/
                TypeOfBooking = BookingType.FERRY;
                BookingStatus = BookingFerryResultData.wBookingStatus;
                UpdateActionBarStausButtonHandler();
                /*------- Status Management Comman Code Ended ----*/
            }

            if (BookingFerryResultData != null)
                LockUnLockFields(BookingFerryResultData.wBookingStatus);
            if (BookingFerryResultData != null && BookingFerryResultData.wBookingStatus != null
                && BookingFerryResultData.wBookingStatus.ToLower().Equals("rf")) {
                UCDebitDateVM.IsEnableCancelDebitDate = false;
            }

            base.Set_ViewModel();
        }
        #endregion OVERRIDE FUNCTIONS

        #region EVENTS
        private void __bookingFerryResultData_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wDepartDt":
                    if (TicketType != null && TicketType != "CO" && TicketType != "T") {
                        UpdateUnitPrice();
                        UpdateCost();
                    } else if (TicketType == "CO") {
                        UpdateCostforTickettype5();
                    }
                    break;
            }
        }

        private void __ucAdditionalExpensesLstVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("ucAdditionalExpensesLstViewModel" + "_" + e.PropertyName);
        }

        private void __ucBookingRelatedExpTranLstVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcBookingRelatedExpTranLstViewModel" + "_" + e.PropertyName);
        }

        private void __ucCashTransferVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcCashTransferViewModel" + "_" + e.PropertyName);
        }

        private void __ucDocumentLstViewModel_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDocumentLstViewModel" + "_" + e.PropertyName);
        }

        private void __ucTaskSheetLstViewModel_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcTaskSheetLstViewModel" + "_" + e.PropertyName);
        }

        private void __ucTravelPackageVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "IsUseTravelPackage":
                    if (BookingFerryResultData.wBookingStatus == null || BookingFerryResultData.wBookingStatus == "P") {
                        if (__ucTravelPackageVM.IsUseTravelPackage && !__ucTravelPackageVM.IsInitState) {
                            PaymentMethod = "TP";
                            BookingFerryResultData.wExpAmt = 0;
                        } else {
                            PaymentMethod = "DA";
                        }
                    }
                    break;
            }
            if (UcTravelPackageVM.EventCodeLst != null && UcTravelPackageVM.EventCodeLst.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0) {
                UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.Where(obj => obj.Key == UcTravelPackageVM.wEventCodeRid.ToString()).FirstOrDefault();
            }

            RaisePropertyChanged("UcTravelPackageViewModel" + "_" + e.PropertyName);
        }

        private void _ucDebitDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcTravelPackageViewModel" + "_" + e.PropertyName);
        }

        private void _ucStrCounterAndAccountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcStrCounterAndAccountViewModel" + "_" + e.PropertyName);
        }

        private void _ucStrCounterAndAccountVM_UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    TaskSheetLstRt.pRelateAgentCodeIn = _ucStrCounterAndAccountVM.UcAgentVM.wAgentCodeIn;
                    break;
            }
        }
        #endregion EVENTS

        #region ASYNC CALLS
        private async void RemoveTicketAllotment(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "ALLOTMENTOFFERRYRECORDLST");
                try {
                    ActionBookingFerryRt actionBooking = new ActionBookingFerryRt() { bIp = LoginInfo.wCurrentIp };
                    actionBooking.pBookingFerryResult = GetUpdatedBookingFerryResultData();
                    if (TicketAllotmentLstData != null)
                        if (actionBooking.pBookingFerryResult.wBookingStatus.ToLower().Equals("rf") || actionBooking.pBookingFerryResult.wBookingStatus.ToLower().Equals("cl") || actionBooking.pBookingFerryResult.wBookingStatus.ToLower().Equals("uq")) {
                            TicketAllotmentLstData.Select(c => { c.wTicketStatus = "N"; return c; }).ToList();
                            actionBooking.pAllotmentTicketResult = TicketAllotmentLstData.ToArray();
                        } else {
                            actionBooking.pAllotmentTicketResult = TicketAllotmentLstData.ToArray();
                        }
                    ActionBookingFerryRt _rt = new ActionBookingFerryRt();
                    _rt = actionBooking;
                    _rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                    _rt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rt.bNonceToken = __nonceGuid;
                    _rt.bIp = LoginInfo.wCurrentIp;

                    ActionBookingFerryRp _rp = __repository.ActionBookingFerry(_rt, ParamIn.bActionType);
                    if (_rp.msg.Equals("OK")) {
                        GetAllotmentTicketRp _allotmentTicketLst = await __repository.GetAllotmentTicketAsync(new GetAllotmentTicketRt() { pwBookingRid = BookingFerryResultData.wBookingRid, pwLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                        if (_allotmentTicketLst.wRecordCount > 0) {
                            LoadAllotmentTicketLst(_allotmentTicketLst.wLst.ToList());
                            __oldTicketAllotmentLstData = TicketAllotmentLstData;
                        } else {
                            TicketAllotmentLstData = new ObservableCollection<SetAllotmentTicketResult>();
                            __oldTicketAllotmentLstData = new ObservableCollection<SetAllotmentTicketResult>();
                        }
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Details", ParamIn.bActionType.ToString(), _rp.msg));
                    }
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
                }
            }
        }

        private async void GetAllotmentTicket() {
            IsBusy = true;
            try {
                GetAllotmentTicketRp _allotmentTicketLst = await __repository.GetAllotmentTicketAsync(new GetAllotmentTicketRt() { pwBookingRid = BookingFerryResultData.wBookingRid, pwLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                if (_allotmentTicketLst.wRecordCount > 0) {
                    LoadAllotmentTicketLst(_allotmentTicketLst.wLst.ToList());
                    __oldTicketAllotmentLstData = new ObservableCollection<SetAllotmentTicketResult>(TicketAllotmentLstData);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format(__errorMessageFormat, ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadAdditionalExpenseDetails(long pBookingRId) {
            if (pBookingRId > 0) {
                IsBusy = true;
                try {
                    AdditionalExpensesDetails tmpAdditionalExpenseInfo;
                    GetAdditionalExpensesByBookingIdRp _additionalExpenseList = await __repository.GetAdditionalExpensesByBookingIdAsync(new GetAdditionalExpensesByBookingIdRt() { pwBookingId = pBookingRId, bLangCd = LoginInfo.wUsrSysLang, bPageNum = 1, bPageSize = 999, pLangcd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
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
                            //tmpAdditionalExpenseInfo.wStatusName = result.wStatusName;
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
                            tmpAdditionalExpenseInfo.wAgentCode_Display = result.wDebitAccount;
                            tmpAdditionalExpenseInfo.wCreatedByCName = result.wCreatedByCName;
                            tmpAdditionalExpenseInfo.wUpdByCName = result.wUpdByCName;
                            tmpAdditionalExpenseInfo.wSpaRid = Convert.ToInt64(result.wSpaRid <= 0 ? -1 : result.wSpaRid);
                            tmpAdditionalExpenseInfo.wRestaurantRid = Convert.ToInt64(result.wRestaurantRid <= 0 ? -1 : result.wRestaurantRid);
                            tmpAdditionalExpenseInfo.wOtherReason = (result.wOtherReason == null ? string.Empty : result.wOtherReason);
                            tmpAdditionalExpenseInfo.wTravelAgencyRid = Convert.ToInt64(result.wTravelAgencyRid <= 0 ? -1 : result.wTravelAgencyRid);
                            if (result.wBookingStatus == "CL" || result.wBookingStatus == "RF") {
                                tmpAdditionalExpenseInfo.wCancelReason = result.wCancelReasonCd;
                                tmpAdditionalExpenseInfo.wCancelDt = result.wCancelDt == null ? DateTime.MinValue : Convert.ToDateTime(result.wCancelDt);
                                tmpAdditionalExpenseInfo.wCancelDebitDt = result.wCancelDebitDt == null ? DateTime.MinValue : Convert.ToDateTime(result.wCancelDebitDt);
                            }
                            tmpAdditionalExpenseInfo.wRefNo = result.wRefNo;
                            tmpAdditionalExpenseInfo.wBookingRefRid = result.wBookingRefRid;
                            if (result.wBookingRefRid > 0) {
                                AdditionalExpenseServiceCounter additionalExpenseServiceCounter = new AdditionalExpenseServiceCounter();
                                GetBookingResult AdditionalExpBookingResultData = new GetBookingResult();
                                GetBookingRp _rp = __repository.GetBooking(new GetBookingRt() { pBookingId = result.wBookingRefRid, bIp = LoginInfo.wCurrentIp });
                                if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {
                                    AdditionalExpBookingResultData = _rp.wLst.FirstOrDefault();
                                } else {
                                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                                }

                                if (BookingFerryResultData != null) {
                                    if (!string.IsNullOrEmpty(BookingResultData.wReqAgentCodeIn)) {
                                        var objDetails = await __repository.GetAgentAuthList_ByAgentCodeInForPassengerAsync(new BookingService.GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = AdditionalExpBookingResultData.wReqAgentCodeIn, pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                                        if (objDetails.msg.Equals("OK") && objDetails.wRecordCount > 0 && objDetails.wLst != null && objDetails.wLst.Length > 0) {
                                            additionalExpenseServiceCounter.wAgentCode1 = objDetails.wLst[0].wAgentCode;
                                            additionalExpenseServiceCounter.wAgentCName1 = objDetails.wLst[0].ChName;
                                        }
                                    }

                                    if (!string.IsNullOrEmpty(BookingResultData.wDebitAgentCodeIn)) {
                                        var objDetails = await __repository.GetAgentAuthList_ByAgentCodeInForPassengerAsync(new BookingService.GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = AdditionalExpBookingResultData.wDebitAgentCodeIn, pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                                        if (objDetails.msg.Equals("OK") && objDetails.wRecordCount > 0 && objDetails.wLst != null && objDetails.wLst.Length > 0) {
                                            additionalExpenseServiceCounter.wAgentCode2 = objDetails.wLst[0].wAgentCode;
                                            additionalExpenseServiceCounter.wAgentCName2 = objDetails.wLst[0].ChName;
                                            additionalExpenseServiceCounter.wDebitAccountName = objDetails.wLst[0].wCName;
                                        }
                                    }

                                    if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wClientRequested)) {
                                        var objDetails = await __repository.GetAgentAuthList_ByAgentCodeInForPassengerAsync(new BookingService.GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = AdditionalExpBookingResultData.wReqCustomerRid.ToString(), pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                                        if (objDetails.msg.Equals("OK") && objDetails.wRecordCount > 0 && objDetails.wLst != null && objDetails.wLst.Length > 0) {
                                            additionalExpenseServiceCounter.wClientRequestedName = objDetails.wLst[0].wCName;
                                        }
                                    }

                                    if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitClientAccount)) {
                                        var objDetails = await __repository.GetAgentAuthList_ByAgentCodeInForPassengerAsync(new BookingService.GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = AdditionalExpBookingResultData.wDebitCustomerRid.ToString(), pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                                        if (objDetails.msg.Equals("OK") && objDetails.wRecordCount > 0 && objDetails.wLst != null && objDetails.wLst.Length > 0) {
                                            additionalExpenseServiceCounter.wDebitClientAccountName = objDetails.wLst[0].wCName;
                                        }
                                    }

                                    if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wStaffRequested)) {
                                        var objDetails = await __repository.GetMUsr_ByIdAsync(new BookingService.GetMUsr_ByIdRt() { pRowId = AdditionalExpBookingResultData.wReqUserRid, bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                                        if (objDetails.msg.Equals("OK") && objDetails.wRecordCount > 0 && objDetails.wLst != null && objDetails.wLst.Length > 0) {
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
                                tmpAdditionalExpenseInfo.pAdditionalExpensesServiceCounter = additionalExpenseServiceCounter;
                            }

                            tmpAdditionalExpenseInfo.wDebitServiceCounter = UcStrCounterAndAccountVM.SelectedDebitStrCounter.Title;

                            GeteVoucherRp _eVoucherLst = __repository.GeteVoucher(new GeteVoucherRt() { pwBookingRid = tmpAdditionalExpenseInfo.wBookingRefRid });
                            tmpAdditionalExpenseInfo.pVoucherList = Utils.GetVoucherLst(_eVoucherLst);
                            tmpAdditionalExpenseLst.Add(tmpAdditionalExpenseInfo);
                        }
                        if (tmpAdditionalExpenseLst != null && tmpAdditionalExpenseLst.Count > 0) {
                            ucAdditionalExpensesLstVM.AdditionalExpensesList = tmpAdditionalExpenseLst;
                        }
                    }
                    IsInitState = true;
                    SetAdditionalFee();
                    ShowAddionalExpInProgressMsg();
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, string.Format(__errorMessageFormat, ParamIn.bActionType.ToString(), ex.Message));
                } finally {
                    IsBusy = false;
                    IsInitState = false;
                }
            }
        }

        private async void LoadAgentData(string pAgentCodeIn, UcPassengerInfoModel pToReturn) {
            IsBusy = true;
            try {
                var objDetails = await __repository.GetAgentAuthList_ByAgentCodeInForPassengerAsync(new BookingService.GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = pAgentCodeIn, pwType = "", pwStatus = 'A', bIp = LoginInfo.wCurrentIp });
                if (objDetails.msg.Equals("OK") && objDetails.wRecordCount > 0 && objDetails.wLst != null && objDetails.wLst.Length > 0) {
                    pToReturn.ReqAgentCodeIn = Convert.ToInt64(objDetails.wLst[0].wAgentCodeIn);
                    pToReturn.ReqAgentCode = objDetails.wLst[0].wAgentCode;
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadPersonDetails(long pBookingRId) {
            if (pBookingRId > 0) {
                IsBusy = true;
                try {
                    var _clientList = await __repository.GetPassengerDetailsIdAsync(new BookingService.GetPassengerDetailsByBookingIdRt() { pBookingRid = pBookingRId, pwType = "FERRY", pwLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                    List<SetPassengerDetailsResult> _setPassengerDetailsLst = new List<SetPassengerDetailsResult>();
                    IsInitState = true;
                    if (_clientList.msg.Equals("OK") && _clientList.wRecordCount > 0) {
                        if (_clientList.wLst.Count() > 0) {
                            GetPassengerDetailsByBookingIdResult = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>(_clientList.wLst);
                            foreach (GetPassengerDetailsByBookingId_BookingResult result in GetPassengerDetailsByBookingIdResult) {
                                result.wPersonRole = SysInfo.mCRMDBLookup.Where(x => x.wType == "PERSON_ROLE" && x.wCode == result.wPersonRole.Trim()).FirstOrDefault()?.wTitle;
                                SetPassengerDetailsResult _setPassengerDetailsResult = new SetPassengerDetailsResult();
                                _setPassengerDetailsResult.RowID = result.RowID;
                                _setPassengerDetailsResult.wBookingRid = result.wBookingRid;
                                _setPassengerDetailsResult.wCheckInServiceBookingRid = result.wCheckInServiceBookingRid;
                                _setPassengerDetailsResult.wAirTicketGroupBookingRid = result.wAirTicketGroupBookingRid;
                                _setPassengerDetailsResult.wAirTicketBookingRid = result.wAirTicketBookingRid;
                                _setPassengerDetailsResult.wClientTicketNo = result.wClientTicketNo;
                                _setPassengerDetailsResult.wAirlineId = result.wAirlineId;
                                _setPassengerDetailsResult.wDepartFlightNo = result.wDepartFlightNo;
                                _setPassengerDetailsResult.wTakeOffDt = result.wTakeOffDt;
                                _setPassengerDetailsResult.wDestination = result.wDestination;
                                _setPassengerDetailsResult.wPrivatePlaneBookingId = result.wPrivatePlaneBookingId;
                                _setPassengerDetailsResult.wClientBookingId = result.wClientBookingId;
                                _setPassengerDetailsResult.wRequesterAcc = result.wRequesterAcc;
                                _setPassengerDetailsResult.wPersonRid = result.wPersonRid;
                                _setPassengerDetailsResult.wPersonTravelDocRid = result.wPersonTravelDocRid;
                                _setPassengerDetailsResult.wRemark = result.wRemark;
                                _setPassengerDetailsResult.wStatus = result.wStatus;
                                _setPassengerDetailsResult.wCrtBy = result.wCrtBy;
                                _setPassengerDetailsResult.wCrtDt = result.wCrtDt;
                                _setPassengerDetailsResult.wUpdDt = result.wUpdDt;
                                _setPassengerDetailsResult.wUpdBy = result.wUpdBy;
                                _setPassengerDetailsResult.wType = result.wType;
                                _setPassengerDetailsResult.wIsValidDateLessThanSixMnth = result.wIsValidDateLessThanSixMnth;
                                _setPassengerDetailsResult.wIsWaiting = 'N';
                                _setPassengerDetailsResult.wOtherReason = result.wOtherReason == null ? string.Empty : result.wOtherReason;
                                _setPassengerDetailsResult.wRefRid = result.wRefRid;
                                _setPassengerDetailsResult.wPassengerSeqNo = result.wPassengerSeqNo;
                                _setPassengerDetailsResult.wPassengerBookingStatus = result.wPassengerBookingStatus;
                                _setPassengerDetailsResult.wRouteRid = -1;
                                _setPassengerDetailsResult.wOrderNo = string.Empty;
                                _setPassengerDetailsLst.Add(_setPassengerDetailsResult);
                            }
                            ActionBookingFerryResultData.pPassengerDetailsResult = _setPassengerDetailsLst.ToArray();
                            __oldPassengerInfoListData = GetPassengerDetailsByBookingIdResult.Select(x => {
                                var item = new GetPassengerDetailsByBookingId_BookingResult();
                                RollsMary.Share.Utils.CopyClassProperties(x, ref item);
                                return item;
                            }).ToList();
                        }
                    }
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
                } finally {
                    IsBusy = false;
                    IsInitState = false;
                }
            }
        }

        private void LoadTicketCollectionPoint() {
            ObservableCollection<Option> ticketCollectionPointList = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = " ", wDescr = string.Empty } };
            var wLst = Common.GetTicketCollectionPointLst();
            if (wLst.Count > 0) {
                foreach (var result in wLst.Where(result => result.wHasFerryTic == 'Y'))
                    ticketCollectionPointList.Add(new Option { Title = result.wCode + " - " + result.wName, Key = result.wCode.ToString(), wDescr = result.wAddress });

                TicketCollectionPointLst = ticketCollectionPointList;
                if (TicketCollectionResultData != null && !string.IsNullOrEmpty(TicketCollectionResultData.wTicCollPoint)) {
                    SelectedTicCollPoint = TicketCollectionPointLst.Where(dl => dl.Key == TicketCollectionResultData.wTicCollPoint).FirstOrDefault();
                }
            }
        }

        private async void SaveBookingResults() {
            IsBusy = true;
            try {
                if (BookingResultData == null)
                    return;
                if (BookingFerryResultData.wBookingStatus == null) {
                    BookingFerryResultData.wBookingStatus = "P";
                }
                //获取扣數櫃台的貨幣
                BookingFerryResultData.wCurrCode = this.GetDebitCounterCurrrCode(BookingResultData.wDebitCounterRid);
                ActionBookingFerryRt actionBooking = new ActionBookingFerryRt() { bIp = LoginInfo.wCurrentIp };
                actionBooking.pBookingResult = new BookingService.SetBookingResult() {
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
                    wOtherReason = string.Empty,
                    wDebitDt = (DateTime)UCDebitDateVM.wDebitDate,
                    wExpDt = (DateTime)UCDebitDateVM.wExpenseDateTime,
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
                    wGiftReasonCd = BookingResultData.wGiftReasonCd ?? "",
                    wBookingStatus = BookingFerryResultData.wBookingStatus
                };
                if (BookingFerryResultData.wBookingStatus == "RF" || BookingFerryResultData.wBookingStatus == "UQ" || BookingFerryResultData.wBookingStatus == "CL") {
                    actionBooking.pBookingResult.wCancelBy = LoginInfo.wUserRid.GetValueOrDefault(0);
                    actionBooking.pBookingResult.wOtherReason = UCDebitDateVM.wOtherReason == null ? string.Empty : UCDebitDateVM.wOtherReason;
                    if (BookingFerryResultData.wBookingStatus == "RF" || BookingFerryResultData.wBookingStatus == "CL") {
                        actionBooking.pBookingResult.wCancelReasonCd = UCDebitDateVM.wCancelReason;
                    }
                    actionBooking.pBookingResult.wCancelDebitDt = UCDebitDateVM.wCancelDebitDate;
                    actionBooking.pBookingResult.wCancelDt = UCDebitDateVM.wCancelDate;
                }

                actionBooking.pBookingFerryResult = GetUpdatedBookingFerryResultData();
                actionBooking.pTicketCollectionResult = GetUpdatedTicketCollectionResultData(BookingResultData.RowID);

                if (TicketAllotmentLstData?.Any() == true) {
                    if (new string[] { "rf", "cl", "uq" }.Contains(actionBooking.pBookingFerryResult.wBookingStatus?.ToLower())) {
                        foreach (var item in TicketAllotmentLstData)
                            item.wTicketStatus = "N";
                    }
                    //此处要更新经手人，否则会出现没有经手人的问题
                    actionBooking.pAllotmentTicketResult = TicketAllotmentLstData.Select(item => {
                        item.wUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
                        item.wUpdDt = RollsMary.Share.Utils.Now;
                        return item;
                    }).ToArray();
                }

                if (ActionBookingFerryResultData != null) {
                    if (ActionBookingFerryResultData.pPassengerDetailsResult != null && ActionBookingFerryResultData.pPassengerDetailsResult.Count() > 0) {
                        foreach (SetPassengerDetailsResult _rec in ActionBookingFerryResultData.pPassengerDetailsResult) {
                            if (_rec.wStatus == "A") {
                                if (actionBooking.pBookingFerryResult.wBookingStatus == "UQ" || actionBooking.pBookingFerryResult.wBookingStatus == "RF" || actionBooking.pBookingFerryResult.wBookingStatus == "CL") {
                                    _rec.wPassengerBookingStatus = "CL";
                                } else {
                                    _rec.wPassengerBookingStatus = actionBooking.pBookingFerryResult.wBookingStatus;
                                }
                            }
                        }
                        actionBooking.pPassengerDetailsResult = ActionBookingFerryResultData.pPassengerDetailsResult;
                    }
                    if (ActionBookingFerryResultData.pSetPassengerTravelDocResult != null && ActionBookingFerryResultData.pSetPassengerTravelDocResult.Count() > 0)
                        actionBooking.pSetPassengerTravelDocResult = ActionBookingFerryResultData.pSetPassengerTravelDocResult;
                }

                if (RemoveVoucherLstData != null && RemoveVoucherLstData.Count > 0) {
                    foreach (var _rec in RemoveVoucherLstData) {
                        VoucherLstData.Add(_rec);
                    }
                }
                if (actionBooking.pBookingFerryResult.wBookingStatus.Equals("CL") || actionBooking.pBookingFerryResult.wBookingStatus.Equals("RF") || actionBooking.pBookingFerryResult.wBookingStatus.Equals("UQ")) {
                    if (VoucherLstData != null && VoucherLstData.Count > 0) {
                        VoucherLstData.Select(c => { c.wStatus = "T"; return c; }).ToList();
                    }
                }
                if (VoucherLstData != null)
                    actionBooking.pEVoucherResult = VoucherLstData.ToArray();

                //datime 转string 转到WCF 解决时区
                actionBooking.pBookingResult.wCancelDate = actionBooking.pBookingResult.wCancelDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME) ?? null;
                actionBooking.pBookingResult.wDepositDebitDate = actionBooking.pBookingResult.wDepositDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE) ?? null;
                actionBooking.pBookingResult.wCancelDebitDate = actionBooking.pBookingResult.wCancelDebitDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE) ?? null;
                actionBooking.pBookingResult.wDebitDate = actionBooking.pBookingResult.wDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE) ?? null;

                //Additional Expenses
                actionBooking.pAdditionalExpenses = GetUpdatedAdditionalExpensesList();
                ActionBookingFerryRt _rt = new ActionBookingFerryRt();
                _rt = actionBooking;
                _rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;

                SetDefualtValue(_rt);
                ActionBookingFerryRp _rp = await Task.Factory.StartNew(() => __repository.ActionBookingFerry(_rt, ParamIn.bActionType));

                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Details", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    if (_rp.wBookingId > 0) {//For Insert case need to update the bookingid values, while updating it is not required
                        IsInitState = true;
                        BookingStatus = actionBooking.pBookingFerryResult.wBookingStatus;

                        BookingResultData.RowID = _rp.wBookingId;
                        BookingFerryResultData.wBookingRid = _rp.wBookingId;
                        TicketCollectionResultData.wBookingRid = _rp.wBookingId;
                        GetBookingRp _rp1 = await Task.Factory.StartNew(() => __repository.GetBooking(new GetBookingRt() { pBookingId = BookingFerryResultData.wBookingRid, bIp = LoginInfo.wCurrentIp }));
                        if (_rp1.msg.Equals("OK") && _rp1.wRecordCount > 0) {
                            BookingResultData = _rp1.wLst.FirstOrDefault();
                            RefNo = Lang.wBookingRefNo + " " + BookingResultData.wRefNo;
                            // Tempoary to Show
                            if (ParamIn.bActionType == ActionType.INSERT) {
                                BookingFerryResultData.wRefNo = BookingResultData.wRefNo;
                            }
                            await LoadBookingDetailData();
                            PaymentMethod = actionBooking.pBookingFerryResult.wPaymentMethod;
                        }

                        if (RemoveVoucherLstData != null && RemoveVoucherLstData.Count > 0)
                            RemoveVoucherLstData.Clear();
                        LoadVoucher(BookingFerryResultData.wBookingRid);
                        LoadAdditionalExpenseDetails(BookingFerryResultData.wBookingRid);
                        LoadPersonDetails(BookingFerryResultData.wBookingRid);

                        GetAllotmentTicketRp _allotmentTicketLst = await Task.Factory.StartNew(() => __repository.GetAllotmentTicket(new GetAllotmentTicketRt() { pwBookingRid = BookingFerryResultData.wBookingRid, pwLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp }));
                        IsInitState = true;
                        if (_allotmentTicketLst.wRecordCount > 0) {
                            LoadAllotmentTicketLst(_allotmentTicketLst.wLst.ToList());
                            __oldTicketAllotmentLstData = TicketAllotmentLstData;
                        } else {
                            TicketAllotmentLstData = new ObservableCollection<SetAllotmentTicketResult>();
                            __oldTicketAllotmentLstData = new ObservableCollection<SetAllotmentTicketResult>();
                        }

                        GetTicketCollectionRp _ticketCollection = await Task.Factory.StartNew(() => __repository.GetTicketCollection(new GetTicketCollectionRt() { pwBookingRid = BookingFerryResultData.wBookingRid, bIp = LoginInfo.wCurrentIp }));
                        IsInitState = true;
                        if (_ticketCollection.wRecordCount > 0) {
                            TicketCollectionResultData = _ticketCollection.wLst.FirstOrDefault();
                            __ticketCollectionResultOldData = (GetTicketCollectionResult)RollsMary.Share.Utils.CloneObject(TicketCollectionResultData);
                        }

                        IsVisAddMode = Visibility.Visible;
                        TaskSheetLstRt.pRelatedRid = _rp.wBookingId;
                        TaskSheetLstRt.pRelatedType = "eBooking";
                        //Related Booking
                        GetDocumentByRefTableRt.pRefRID = _rp.wBookingId;
                        GetDocumentByRefTableRt.pRefTable = "eBooking";

                        #region Booking Related Expenses Transaction
                        UcBookingRelatedExpTranVM.BookingRid = _rp.wBookingId;
                        UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                        UcBookingRelatedExpTranVM.Status = 'A';
                        UcBookingRelatedExpTranVM.LoadData();
                        #endregion Booking Related Expenses Transaction

                        UcCashTransferVM.BookingRid = _rp.wBookingId;
                        await UcCashTransferVM.LoadData();

                        KeepOldValues();
                        Set_ViewModel();
                        ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);

                        if (ParamIn.bActionType == ActionType.INSERT) {
                            ParamIn.bActionType = ActionType.UPDATE;
                        }

                        // Send SMS
                        //----------------------------------------------------------
                        if (__originalBookingStatus != BookingFerryResultData.wBookingStatus &&
                             TicketCollectionResultData.wIsCollected != "true" &&
                             (BookingFerryResultData.wBookingStatus == "C" || BookingFerryResultData.wBookingStatus == "RF")) {
                            string _smsTemplateType = "";
                            if (BookingFerryResultData.wBookingStatus == "C") {
                                _smsTemplateType = SMSTemplateType.SMS_CRM_FERRYBOOKING;
                            } else if (BookingFerryResultData.wBookingStatus == "RF") {
                                _smsTemplateType = SMSTemplateType.SMS_CRM_FERRYBOOKING_CANCEL;
                            }

                            try {
                                CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                                    bPageActionType = _smsTemplateType,
                                    bRowID = _rp.wBookingId,
                                    bRefNo = "SMS_CRM_FERRYBOOKING",
                                    bGuid = __nonceGuid
                                }, true);

                                __originalBookingStatus = BookingFerryResultData.wBookingStatus;
                            } catch (Exception ex) {
                                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), ex.Message));
                            }
                            //------------------------------------
                        }
                        IsInitState = false;
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Details", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private async void UpdateCost() {
            if (__update && (this.RouteRID == 0 || this.TicketType == null || string.IsNullOrEmpty(this.TicketType) || string.IsNullOrEmpty(this.FerryClassCd)) && (string.IsNullOrEmpty(this.TicketType) || TicketType != "CT")) return;
            IsBusy = true;
            try {
                GetUpdateFerryHelicopterTicketsCostRt _rt = new GetUpdateFerryHelicopterTicketsCostRt() {
                    pTicketType = this.TicketType,
                    pClassCd = TicketType == "CT" ? "" : this.FerryClassCd,//由于粤通船票 的舱等可填可不填 需要所以需要全部查出来 再在下面过滤
                    bPageNum = 1,
                    bPageSize = 999,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
                GetUpdateFerryHelicopterTicketsCostRp _u = await __repository.GetUpdateFerryHelicopterTicketsCostAsync(_rt);
                GetUpdateFerryHelicopterTicketsCostResult result = null;
                //Filter by route id;
                if (BookingFerryResultData.wDepartDt != null && _u.wLst != null && _u.wLst.Count() > 0) {
                    List<GetUpdateFerryHelicopterTicketsCostResult> tmpResult = null; //_u.wLst.ToList().FindAll(obj => ((DateTime)BookingFerryResultData.wDepartDt).Date >= obj.wStartDate && ((DateTime)BookingFerryResultData.wDepartDt).Date <= obj.wEndDate.AddDays(1) && (obj.wRouteID == this.RouteRID || this.TicketType == "SC" || this.TicketType == "L") && obj.wStatus != 'T');
                    if (TicketType != "CT") {
                        tmpResult = _u.wLst.ToList().FindAll(obj => ((DateTime)BookingFerryResultData.wDepartDt).Date >= obj.wStartDate && ((DateTime)BookingFerryResultData.wDepartDt).Date <= obj.wEndDate.AddDays(1) && (obj.wRouteID == this.RouteRID || this.TicketType == "SC" || this.TicketType == "L") && obj.wStatus != 'T');
                    } else {
                        if (this.RouteRID > 0 && !string.IsNullOrEmpty(this.FerryClassCd)) {
                            tmpResult = _u.wLst.ToList().FindAll(obj => ((DateTime)BookingFerryResultData.wDepartDt).Date >= obj.wStartDate && ((DateTime)BookingFerryResultData.wDepartDt).Date <= obj.wEndDate.AddDays(1) && obj.wRouteID == this.RouteRID && obj.wFerryClass == this.FerryClassCd && obj.wStatus != 'T');
                            if (tmpResult == null || tmpResult.Count <= 0)
                                tmpResult = _u.wLst.ToList().FindAll(obj => ((DateTime)BookingFerryResultData.wDepartDt).Date >= obj.wStartDate && ((DateTime)BookingFerryResultData.wDepartDt).Date <= obj.wEndDate.AddDays(1) && obj.wRouteID == this.RouteRID && obj.wFerryClass == "" && obj.wStatus != 'T');
                            if (tmpResult == null || tmpResult.Count <= 0)
                                tmpResult = _u.wLst.ToList().FindAll(obj => ((DateTime)BookingFerryResultData.wDepartDt).Date >= obj.wStartDate && ((DateTime)BookingFerryResultData.wDepartDt).Date <= obj.wEndDate.AddDays(1) && obj.wFerryClass == this.FerryClassCd && obj.wRouteID == 0 && obj.wStatus != 'T');
                            if (tmpResult == null || tmpResult.Count <= 0)
                                tmpResult = _u.wLst.ToList().FindAll(obj => ((DateTime)BookingFerryResultData.wDepartDt).Date >= obj.wStartDate && ((DateTime)BookingFerryResultData.wDepartDt).Date <= obj.wEndDate.AddDays(1) && obj.wRouteID == 0 && obj.wFerryClass == "" && obj.wStatus != 'T');
                        } else if (this.RouteRID <= 0 && !string.IsNullOrEmpty(this.FerryClassCd)) {
                            tmpResult = _u.wLst.ToList().FindAll(obj => ((DateTime)BookingFerryResultData.wDepartDt).Date >= obj.wStartDate && ((DateTime)BookingFerryResultData.wDepartDt).Date <= obj.wEndDate.AddDays(1) && obj.wRouteID <= 0 && obj.wFerryClass == this.FerryClassCd && obj.wStatus != 'T');
                            if (tmpResult == null || tmpResult.Count <= 0)
                                tmpResult = _u.wLst.ToList().FindAll(obj => ((DateTime)BookingFerryResultData.wDepartDt).Date >= obj.wStartDate && ((DateTime)BookingFerryResultData.wDepartDt).Date <= obj.wEndDate.AddDays(1) && obj.wFerryClass == this.FerryClassCd && obj.wStatus != 'T');
                            if (tmpResult == null || tmpResult.Count <= 0)
                                tmpResult = _u.wLst.ToList().FindAll(obj => ((DateTime)BookingFerryResultData.wDepartDt).Date >= obj.wStartDate && ((DateTime)BookingFerryResultData.wDepartDt).Date <= obj.wEndDate.AddDays(1) && obj.wRouteID == 0 && obj.wFerryClass == "" && obj.wStatus != 'T');
                        } else if (this.RouteRID > 0 && string.IsNullOrEmpty(this.FerryClassCd)) {
                            tmpResult = _u.wLst.ToList().FindAll(obj => ((DateTime)BookingFerryResultData.wDepartDt).Date >= obj.wStartDate && ((DateTime)BookingFerryResultData.wDepartDt).Date <= obj.wEndDate.AddDays(1) && obj.wRouteID == this.RouteRID && obj.wFerryClass == "" && obj.wStatus != 'T');
                            if (tmpResult == null || tmpResult.Count <= 0)
                                tmpResult = _u.wLst.ToList().FindAll(obj => ((DateTime)BookingFerryResultData.wDepartDt).Date >= obj.wStartDate && ((DateTime)BookingFerryResultData.wDepartDt).Date <= obj.wEndDate.AddDays(1) && obj.wRouteID == this.RouteRID && obj.wStatus != 'T');
                            if (tmpResult == null || tmpResult.Count <= 0)
                                tmpResult = _u.wLst.ToList().FindAll(obj => ((DateTime)BookingFerryResultData.wDepartDt).Date >= obj.wStartDate && ((DateTime)BookingFerryResultData.wDepartDt).Date <= obj.wEndDate.AddDays(1) && obj.wRouteID <= 0 && obj.wFerryClass == "" && obj.wStatus != 'T');
                        } else {
                            tmpResult = _u.wLst.ToList().FindAll(obj => ((DateTime)BookingFerryResultData.wDepartDt).Date >= obj.wStartDate && ((DateTime)BookingFerryResultData.wDepartDt).Date <= obj.wEndDate.AddDays(1) && obj.wRouteID <= 0 && obj.wFerryClass == "" && obj.wStatus != 'T');
                        }
                    }
                    if (tmpResult != null && tmpResult.Count > 0) {
                        result = tmpResult.OrderByDescending(obj => obj.wUpdDt).FirstOrDefault();
                    }
                }

                ////When Date is empty
                //if (UcDateVM.wDate == null && _u.wLst != null && _u.wLst.Count() > 0) {
                //    List<GetUpdateFerryHelicopterTicketsCostResult> tmpResult = _u.wLst.ToList().FindAll(obj => (obj.wRouteId == this.RouteRID || this.TicketType == "SC" || this.TicketType == "L") && obj.wStatus != 'T');
                //    result = tmpResult.OrderByDescending(obj => obj.wUpdDt).FirstOrDefault();
                //}

                bool _notSetCost = false;
                if (BookingFerryResultData != null && (BookingFerryResultData.wBookingStatus == "P" || BookingFerryResultData.wBookingStatus == null))
                    _notSetCost = true;

                if (result != null) {
                    switch (this.TicketType) {
                        case "ST":
                            if (_notSetCost) {
                                // 單價
                                decimal tmpUnitPrice = UnitPrice.GetValueOrDefault(0);
                                //單票成本：[cost] = ([sellPrice] - [tax])*[rate] + [tax]
                                decimal tmpUnitCost = (tmpUnitPrice - result.wTax) * result.wRate / 100 + result.wTax;
                                //如果單價為0，成本也為0
                                this.Cost = tmpUnitPrice == 0 ? 0 : (tmpUnitCost * Quantity.GetValueOrDefault(0));
                            }
                            break;

                        case "SC":
                        case "L":
                            if (_notSetCost) {
                                this.Cost = result.wSellingAmt * this.Quantity.GetValueOrDefault(0);
                            }
                            break;
                        case "CT":
                            if (_notSetCost) {
                                // 單價
                                decimal tmpUnitPrice = UnitPrice.GetValueOrDefault(0);
                                // 單票成本： [cost] = [sellPrice] - [rebatePrice]
                                decimal tmpUnitCost = tmpUnitPrice - result.wRebatePrice;
                                //如果單價為0，成本也為0
                                this.Cost = tmpUnitPrice == 0 ? 0 : (tmpUnitCost * this.Quantity.GetValueOrDefault(0));
                            }
                            break;
                    }
                } else {
                    this.Cost = 0;
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format(__errorMessageFormat, ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private async void UpdateCostforTickettype5() {
            if (__update && (this.UnitPrice == null || string.IsNullOrEmpty(this.TicketType))) return;
            IsBusy = true;
            try {
                GetUpdateFerryHelicopterTicketsCostRt _rt = new GetUpdateFerryHelicopterTicketsCostRt() {
                    pTicketType = this.TicketType,
                    pClassCd = "",
                    bPageNum = 1,
                    bPageSize = 999,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
                GetUpdateFerryHelicopterTicketsCostRp _u = await __repository.GetUpdateFerryHelicopterTicketsCostAsync(_rt);
                GetUpdateFerryHelicopterTicketsCostResult result = null;
                //Filter by route id;
                if (BookingFerryResultData.wDepartDt != null && _u.wLst != null && _u.wLst.Count() > 0) {
                    List<GetUpdateFerryHelicopterTicketsCostResult> tmpResult = _u.wLst.ToList().FindAll(obj => BookingFerryResultData.wDepartDt.Value >= obj.wStartDate && BookingFerryResultData.wDepartDt.Value <= obj.wEndDate.AddDays(1) && obj.wTicType == "CO" && obj.wTicType == this.TicketType && obj.wPrice == this.UnitPrice && obj.wStatus != 'T');
                    if (tmpResult != null && tmpResult.Count > 0) {
                        result = tmpResult.OrderByDescending(obj => obj.wUpdDt).FirstOrDefault();
                    }
                }

                if (result != null) {
                    this.Cost = Quantity.HasValue && Quantity.Value > 0 ? (result.wSellingAmt * Quantity.Value) : 0;
                } else {
                    this.Cost = 0;
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format(__errorMessageFormat, ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private async void UpdateUnitPrice() {
            //粤通船票 没有票单价设定 所以不需要update
            if (this.RouteRID == 0 || this.TicketType == null || string.IsNullOrEmpty(this.TicketType) || string.IsNullOrEmpty(this.FerryClassCd) || this.TicketType == "CT") return;
            IsBusy = true;
            try {
                if (__update && (BookingFerryResultData != null && (BookingFerryResultData.wBookingStatus == "P" || BookingFerryResultData.wBookingStatus == null))) {
                    GetTicketPricingRt _rt = new GetTicketPricingRt() {
                        pStatus = 'A',
                        pVehicleType = "FERRY",
                        pTicketType = this.TicketType,
                        pRouteId = this.RouteRID,
                        pClassCd = this.FerryClassCd,
                        bPageNum = 1,
                        bPageSize = 999,
                        pLangCd = LoginInfo.wUsrSysLang,
                        bIp = LoginInfo.wCurrentIp
                    };
                    GetTicketPricingRp _u = await __repository.GetTicketPricingAsync(_rt);
                    GetTicketPricingResult result = null;
                    if (BookingFerryResultData.wDepartDt != null) {
                        //Check any special period record is exist for in provided date time range
                        result = _u.wLst.FirstOrDefault(obj => ((DateTime)BookingFerryResultData.wDepartDt.Value).Date >= obj.wStartDt && ((DateTime)BookingFerryResultData.wDepartDt).Date <= obj.wEndDt && obj.wIsSpecialPeriod == 'Y');
                        if (result == null) { //No Special Period record is exist for this particuler date, then get whichever last updated normal period record exist
                            result = _u.wLst.OrderByDescending(obj => obj.wUpdDt).FirstOrDefault(obj => ((DateTime)BookingFerryResultData.wDepartDt).Date >= obj.wStartDt && obj.wIsSpecialPeriod != 'Y');
                        }
                    }
                    if (result != null) {
                        this.UnitPrice = result.wAmount;
                    } else
                        UnitPrice = 0;
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format(__errorMessageFormat, ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
        }
        #endregion ASYNC CALLS

        #region PRIVATE FUNCTIONS
        private async void AddCashTransfer() {
            if (_oldBookingFerryResultData.wPaymentMethod == PaymentMethod &&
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
                    BookingFerryResultData.wReceiptNo = string.Join(",", UcCashTransferVM.CashTransferLst_UserControlData.Select(obj => obj.wRefNo));
                    IsPaymentMethod_DC = false;
                }

            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveHeliBookingFirst);
            }
        }

        private void AdditionalDetailsCmd() {
            if (BookingResultData.RowID <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveFerryBookingFirst);
                return;
            } else {
                ModelBase _param = new ModelBase() { bData = Utils.SetAdditionalExpensesServiceCounter(UcStrCounterAndAccountVM, UCDebitDateVM, UcTravelPackageVM.wEventCodeRid), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "AdditionalExpenseDetails";
                _param.bRowID = BookingResultData.RowID;
                _param.bMsg = "Ferry";
                CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.INSERT, true, false);

                LoadAdditionalExpenseDetails(BookingFerryResultData.wBookingRid);
            }
        }

        private void AddPassengerInfo() {
            if (BookingResultData.RowID > 0 && BookingFerryResultData.wBookingRid > 0) {
                UcPassengerInfoModel _passModel = DoSetupPassengerInfoDetails(new UcPassengerInfoModel(), null, true);
                if (GetPassengerDetailsByBookingIdResult != null) {
                    _passModel.GetPassengerDetailsResult.wPassengerSeqNo = (GetPassengerDetailsByBookingIdResult.Max(x => x.wPassengerSeqNo) + 1) > 0 ? (GetPassengerDetailsByBookingIdResult.Max(x => x.wPassengerSeqNo) + 1) : 1;
                } else {
                    _passModel.GetPassengerDetailsResult.wPassengerSeqNo = 1;
                }
                ModelBase _param = new ModelBase() { bData = null, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "AddPassengerInfoPageGridDetails";
                LoadAgentData(UcStrCounterAndAccountVM.wAccountRequested, _passModel);
                _param.bData = _passModel;
                CreatePopup(typeof(UcPassengerInfoView), "", _param, true, ActionType.INSERT);
                if (_param.bPageActionType.Equals("AddPassengerInfoPageGridDetails") && _param.bData != null) {
                    BindPersonDetails(_param);
                }
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveHeliBookingFirst);
                return;
            }
        }

        private void AddTicketAllotment() {
            if (BookingResultData.RowID > 0) {
                ModelBase _param = new ModelBase();
                _param.bPageActionType = "BookingPageGridList";
                GetAllotmentsofFerryRecordResult _result = new GetAllotmentsofFerryRecordResult();
                _result.wTicketTypeCode = TicketType;
                _param.bData = _result;
                CreatePopup(typeof(BookingFerryTicketsAllotmentView), "", _param, true);
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveFerryBookingFirst);
            }
        }

        private void AddTicketAllotmentLstData(ModelBase pRtn) {
            if (TicketAllotmentLstData == null) {
                TicketAllotmentLstData = new ObservableCollection<SetAllotmentTicketResult>();
                __oldTicketAllotmentLstData = new ObservableCollection<SetAllotmentTicketResult>();
            }

            var result = pRtn.bData as List<GetBookingFerryTicketsAllotmentLstResult>;
            SetAllotmentTicketResult rt;
            if (result?.Any() == true) {
                foreach (var item in result.Where(item => !TicketAllotmentLstData.Any(obj => obj.RowID == item.RowID))) {
                    rt = new SetAllotmentTicketResult();
                    rt.RowID = item.RowID;
                    rt.wTicketNo = item.wTicketNo;
                    rt.wCounterRid = 0;
                    rt.wSvCtrName = item.wCounterCName;
                    rt.wExpiryDate = item.wValidDate;
                    rt.wTicketType = item.wTicketTypeCode;
                    rt.wRouteRid = (long)item.wRouteRid;
                    rt.wRoute = item.wRoute;
                    rt.wBookingClassCd = item.wFerryClassCode;
                    rt.wAmount = (decimal)item.wAmount;
                    rt.wTicketStatus = "I";  //SysInfo.mCRMDBLookup.Where(obj => obj.wType == "FERRY_TICKET_STATUS" && obj.wTitle == item.wStatus).First().wCode;//"U";
                    rt.wCrtDt = item.wCrtDt; //船票配额创建时间不能修改
                    rt.wCrtBy = item.wCrtBy; //船票票额创建者不能修改
                    rt.wUpdBy = base.UpdateUserRid ?? 0;
                    rt.wUpdDt = RollsMary.Share.Utils.Now;
                    if (BookingFerryResultData != null && BookingFerryResultData.wBookingRid > 0) {
                        rt.wBookingRid = BookingFerryResultData.wBookingRid;
                    }
                    TicketAllotmentLstData.Add(rt);
                }
            }
        }

        private void AddVoucher() {
            if (BookingResultData.RowID > 0) {
                ModelBase _param = new ModelBase() { bData = Utils.GeTempUsedVoucherNo(VoucherLstData, ucAdditionalExpensesLstVM), bFunctionCd = ViewModelCode.EVOUCHERLST };
                CreatePopup(typeof(eVoucherLstView), "", _param, true);
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveFerryBookingFirst);
            }
        }

        private void AddVoucherLstData(ModelBase pRtn) {
            List<GetVoucherResult> result = pRtn.bData as List<GetVoucherResult>;

            if (VoucherLstData == null)
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();
            SeteVoucherResult rt;

            if (result != null && result.Count > 0) {
                foreach (GetVoucherResult item in result) {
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
                    if (BookingFerryResultData != null && BookingFerryResultData.wBookingRid > 0) {
                        rt.wBookingRid = BookingFerryResultData.wBookingRid;
                    }

                    var q = VoucherLstData.ToList().IndexOf(VoucherLstData.Where(obj => obj.wVoucherRid == item.RowID).FirstOrDefault());
                    if (q > -1) {
                    } else
                        VoucherLstData.Add(rt);
                }
            }
        }

        private bool BeforeSaveBookingFerryResult() {
            string tempStatus = BookingFerryResultData?.wBookingStatus ?? "P";
            if (tempStatus != "P" && tempStatus != "CL" && tempStatus != "UQ" && tempStatus != "RF") {
                if (string.IsNullOrEmpty(BookingFerryResultData.wOrderNo)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingFerry, " " + Lang.wOrderNoOrConfirmationNo)));
                    return false;
                } else if (string.IsNullOrEmpty(TicketType) || TicketType.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgTicketTypeError));
                    return false;
                } else if ((string.IsNullOrEmpty(FerryClassCd) || FerryClassCd.Trim() == "")) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgTravalClassError));
                    return false;
                } else if (RouteRID <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.wRoute));
                    return false;
                } else if (string.IsNullOrEmpty(BookingFerryResultData.wOrderNo)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingFerry, " " + Lang.wOrderNoOrConfirmationNo)));
                    return false;
                } else if (string.IsNullOrEmpty(TicketType) || TicketType.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgTicketTypeError));
                    return false;
                } else if ((string.IsNullOrEmpty(FerryClassCd) || FerryClassCd.Trim() == "")) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgTravalClassError));
                    return false;
                } else if (string.IsNullOrEmpty(PaymentMethod) || PaymentMethod.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgPaymentMethodError));
                    return false;
                } else if (BookingFerryResultData.wDepartDt == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingFerry, " " + Lang.wFerryDateAndFerryTime)));
                    return false;
                } else if (string.IsNullOrEmpty(BookingFerryResultData.wCurrCode) || BookingFerryResultData.wCurrCode.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingFerry, " " + Lang.wCurrency)));
                    return false;
                } else if (RouteRID.Equals(0)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingFerry, " " + Lang.wRoute)));
                    return false;
                } else if (BookingFerryResultData.wExpAmt < 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingFerry, " " + Lang.wExpAmount)));
                    return false;
                } else if (TotalAmount == null || TotalAmount < 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingFerry, " " + Lang.wTotalAmount)));
                    return false;
                }
            }
            if (!string.IsNullOrEmpty(TicketType) && TicketType.Trim() == "CT" && Cost < 0 && tempStatus != "CL" && tempStatus != "UQ" && tempStatus != "RF") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingFerry, " " + Lang.wUnitPrice + Lang.wCannotLessThan + Lang.wRebatePrice)));
                return false;
            }
            // Check for availability of of existing Account Clients
            return true;
        }

        private bool BeforeSaveBookingResult() {
            if (!ValidateAutoComplete()) return false;
            SetBookingDetailObject();

            if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDebitStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingFerry, " " + Lang.wDebitServiceCounter)));
                return false;
            } else if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wReqStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingFerry, " " + Lang.wStrCntRequestedForBooking)));
                return false;
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingFerry, " " + Lang.wActReqForBooking)));
                return false;
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingFerry, " " + Lang.wDebitAccount)));
                return false;
            }
            //确认消费时要check確認戶主/授權人
            if (BookingFerryResultData?.wBookingStatus == "C" && UcStrCounterAndAccountVM.UcAgentVM.AgentData?.wType == "AGENT" && string.IsNullOrEmpty(UcStrCounterAndAccountVM.cmbOwnerText)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingFerry, " " + Lang.wAccOwnerAuthorizer)));
                return false;
            }
            string tempStatus = BookingFerryResultData?.wBookingStatus ?? "P";
            if (tempStatus != "P" && tempStatus != "RF" && tempStatus != "UQ" && tempStatus != "CL") {
                if (string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDepartmentRequested) || UcStrCounterAndAccountVM.wDepartmentRequested.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingFerry, " " + Lang.wDepReqForBooking)));
                    return false;
                } else if (_ucDebitDateVM.wExpenseDateTime == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingFerry, " " + Lang.txtExpenseDateTime)));
                    return false;
                } else if (_ucDebitDateVM.wDebitDate == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingFerry, " " + Lang.txtDebitDate)));
                    return false;
                } else if (TicketCollectionResultData.wIsCollected == "true") {
                    if (string.IsNullOrWhiteSpace(TicketCollectionResultData.wTicCollPoint)) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketCollection, " " + Lang.wTicketCollectionPoint)));
                        return false;
                    }
                    if (string.IsNullOrWhiteSpace(TicketCollectionResultData.wCollRemark)) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketCollection, " " + Lang.wRemarks)));
                        return false;
                    }
                } else if ((!((!string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) ? Convert.ToInt64(UcTravelPackageVM.wTravePkgRid) : 0) > 0) && UcTravelPackageVM.IsUseTravelPackage)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingFerry, " " + Lang.wTravelPackage)));
                    return false;
                }
                if (PaymentMethod == "GC" && tempStatus == "C" && UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingFerry, " " + Lang.wStaffReqForBooking)));
                    return false;
                }

                if (UcTravelPackageVM.SelectedEventCode == null && !string.IsNullOrEmpty(UcTravelPackageVM.EventCodeText)) {
                    if (UcTravelPackageVM.EventCodeLst?.Count > 0) {
                        if (UcTravelPackageVM.EventCodeLst.Where(obj => obj.Title.ToString() == UcTravelPackageVM.EventCodeText.ToString()).FirstOrDefault() == null) {
                            ShowMessage(DialogType.Caution, string.Format(Lang.msgEventCodeError));
                            return false;
                        }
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
            //航線
            if (SelectedRoute == null) {
                if (!string.IsNullOrWhiteSpace(RouteName) && RouteLst != null && RouteLst.Count > 0) {
                    if (RouteLst.Where(obj => obj.Title == RouteName).ToList().Count == 0) {
                        RouteName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgRouteError);
                        return false;
                    } else {
                        SelectedRoute = RouteLst.Where(dl => dl.Title == RouteName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(RouteName) && (RouteLst == null || RouteLst.Count == 0)) {
                    RouteName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgRouteError);
                    return false;
                }
            }
            //供應商
            if (SelectedSupplier == null) {
                if (!string.IsNullOrWhiteSpace(SupplierName) && TravelAgencyLst != null && TravelAgencyLst.Count > 0) {
                    if (TravelAgencyLst.Where(obj => obj.Title == SupplierName).ToList().Count == 0) {
                        SupplierName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                        return false;
                    } else {
                        SelectedSupplier = TravelAgencyLst.Where(dl => dl.Title == SupplierName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(SupplierName) && (TravelAgencyLst == null || TravelAgencyLst.Count == 0)) {
                    SupplierName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                    return false;
                }
            }
            //取票地點
            if (SelectedTicCollPoint == null) {
                if (!string.IsNullOrWhiteSpace(TicCollPointName) && TicketCollectionPointLst != null && TicketCollectionPointLst.Count > 0) {
                    if (TicketCollectionPointLst.Where(obj => obj.Title == TicCollPointName).ToList().Count == 0) {
                        TicCollPointName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgCollectionPointError);
                        return false;
                    } else {
                        SelectedTicCollPoint = TicketCollectionPointLst.Where(dl => dl.Title == TicCollPointName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(TicCollPointName) && (TicketCollectionPointLst == null || TicketCollectionPointLst.Count == 0)) {
                    TicCollPointName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgCollectionPointError);
                    return false;
                }
            }
            return true;
        }

        private void BindPersonDetails(ModelBase pRtn) {
            List<SetPassengerDetailsResult> result = new List<SetPassengerDetailsResult>();
            if (ActionBookingFerryResultData != null)
                if (ActionBookingFerryResultData.pPassengerDetailsResult != null)
                    if (ActionBookingFerryResultData.pPassengerDetailsResult.Count() > 0)
                        result = ActionBookingFerryResultData.pPassengerDetailsResult.ToList();

            PassengerInfoModelData = pRtn.bData as UcPassengerInfoModel;
            if (PassengerInfoModelData != null) {
                SetPassengerDetailsResult _setPassengerDetailsResult = new SetPassengerDetailsResult();
                _setPassengerDetailsResult.RowID = PassengerInfoModelData.GetPassengerDetailsResult.RowID == -1 ? 0 : PassengerInfoModelData.GetPassengerDetailsResult.RowID;
                if (GetPassengerDetailsByBookingIdResult == null) {
                    GetPassengerDetailsByBookingIdResult = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>();
                }
                if (PassengerInfoModelData.GetPassengerDetailsResult.RowID > 0) {
                    result.Remove(result.FirstOrDefault(r => r.RowID == PassengerInfoModelData.GetPassengerDetailsResult.RowID));
                    GetPassengerDetailsByBookingIdResult.Remove(GetPassengerDetailsByBookingIdResult.FirstOrDefault(r => r.RowID == PassengerInfoModelData.GetPassengerDetailsResult.RowID));
                } else if (GetPassengerDetailsByBookingIdResult.Count > 0) {
                    GetPassengerDetailsByBookingId_BookingResult _item = GetPassengerDetailsByBookingIdResult.FirstOrDefault(r => r.wPassengerSeqNo == PassengerInfoModelData.GetPassengerDetailsResult.wPassengerSeqNo);
                    if (_item != null) {
                        GetPassengerDetailsByBookingIdResult.Remove(_item);
                        result.Remove(result.FirstOrDefault(r => r.wPassengerSeqNo == PassengerInfoModelData.GetPassengerDetailsResult.wPassengerSeqNo));
                    }
                }

                _setPassengerDetailsResult.RowID = PassengerInfoModelData.GetPassengerDetailsResult.RowID == -1 ? 0 : PassengerInfoModelData.GetPassengerDetailsResult.RowID;
                _setPassengerDetailsResult.wBookingRid = PassengerInfoModelData.GetPassengerDetailsResult.wBookingRid;
                _setPassengerDetailsResult.wCheckInServiceBookingRid = 0;
                _setPassengerDetailsResult.wAirTicketGroupBookingRid = 0;
                _setPassengerDetailsResult.wAirTicketBookingRid = 0;
                _setPassengerDetailsResult.wClientTicketNo = "";
                _setPassengerDetailsResult.wAirlineId = "";
                _setPassengerDetailsResult.wDepartFlightNo = "";
                _setPassengerDetailsResult.wTakeOffDt = RollsMary.Share.Utils.Now;
                _setPassengerDetailsResult.wDestination = "";
                _setPassengerDetailsResult.wPrivatePlaneBookingId = 0;
                _setPassengerDetailsResult.wClientBookingId = 0;
                _setPassengerDetailsResult.wRequesterAcc = PassengerInfoModelData.GetPassengerDetailsResult.wRequesterAcc;
                _setPassengerDetailsResult.wPersonRid = PassengerInfoModelData.GetPassengerDetailsResult.wPersonRid;
                _setPassengerDetailsResult.wPersonTravelDocRid = PassengerInfoModelData.GetPassengerDetailsResult.wPersonTravelDocRid;
                _setPassengerDetailsResult.wRemark = PassengerInfoModelData.GetPassengerDetailsResult.wRemark;
                _setPassengerDetailsResult.wStatus = PassengerInfoModelData.GetPassengerDetailsResult.wStatus;
                _setPassengerDetailsResult.wCrtBy = PassengerInfoModelData.GetPassengerDetailsResult.wCrtBy;
                _setPassengerDetailsResult.wCrtDt = PassengerInfoModelData.GetPassengerDetailsResult.wCrtDt;
                _setPassengerDetailsResult.wUpdDt = PassengerInfoModelData.GetPassengerDetailsResult.wUpdDt;
                _setPassengerDetailsResult.wUpdBy = PassengerInfoModelData.GetPassengerDetailsResult.wUpdBy;
                _setPassengerDetailsResult.wType = PassengerInfoModelData.GetPassengerDetailsResult.wType;
                _setPassengerDetailsResult.wIsValidDateLessThanSixMnth = 'N';
                _setPassengerDetailsResult.wOtherReason = PassengerInfoModelData.GetPassengerDetailsResult.wOtherReason == null ? string.Empty : PassengerInfoModelData.GetPassengerDetailsResult.wOtherReason;
                _setPassengerDetailsResult.wIsWaiting = 'N';
                _setPassengerDetailsResult.wRouteRid = -1;
                _setPassengerDetailsResult.wOrderNo = string.Empty;
                _setPassengerDetailsResult.wRefRid = PassengerInfoModelData.GetPassengerDetailsResult.wRefRid;
                _setPassengerDetailsResult.wPassengerSeqNo = PassengerInfoModelData.GetPassengerDetailsResult.wPassengerSeqNo;
                _setPassengerDetailsResult.wPassengerBookingStatus = PassengerInfoModelData.GetPassengerDetailsResult.wPassengerBookingStatus;
                PassengerInfoModelData.GetPassengerDetailsResult.wRefNo = Utils.GetPassengerRefNo(BookingFerryResultData.wRefNo, PassengerInfoModelData.GetPassengerDetailsResult.wPassengerSeqNo);
                GetPassengerDetailsByBookingIdResult.Add(PassengerInfoModelData.GetPassengerDetailsResult);
                result.Add(_setPassengerDetailsResult);
                if (PassengerInfoModelData.SetPassengerTravelDocResult != null && PassengerInfoModelData.SetPassengerTravelDocResult.Count > 0) {
                    List<SetPassengerTravelDocResult> _passengerTravelDocLst = new List<SetPassengerTravelDocResult>();
                    if (ActionBookingFerryResultData.pSetPassengerTravelDocResult != null && ActionBookingFerryResultData.pSetPassengerTravelDocResult.Length > 0) {
                        _passengerTravelDocLst = ActionBookingFerryResultData.pSetPassengerTravelDocResult.ToList();
                        SetPassengerTravelDocResult _item = _passengerTravelDocLst.FirstOrDefault(p => p.wSeqNo == PassengerInfoModelData.SetPassengerTravelDocResult[0].wSeqNo);
                        if (_item != null) {
                            _passengerTravelDocLst.Remove(_item);
                        }
                    }
                    _passengerTravelDocLst.Add(PassengerInfoModelData.SetPassengerTravelDocResult[0]);

                    ActionBookingFerryResultData.pSetPassengerTravelDocResult = _passengerTravelDocLst.ToArray();
                }
            }
            ActionBookingFerryResultData.pPassengerDetailsResult = result.ToArray();
            UpdateBookingByPassengerActions();
        }

        private void CalculateTotalAmt() {
            TotalAmount = UnitPrice > 0 ? (Quantity > 0 ? (UnitPrice * Quantity) : 0) : 0;
        }

        private bool ComparePassengerInfoDataChanges() {
            if (GetPassengerDetailsByBookingIdResult != null && GetPassengerDetailsByBookingIdResult.Count() > 0 && __oldPassengerInfoListData == null)
                return true;
            if (__oldPassengerInfoListData != null && __oldPassengerInfoListData.Count() > 0) {
                if (GetPassengerDetailsByBookingIdResult.Count() != __oldPassengerInfoListData.Count())
                    return true;
                else {
                    for (int i = 0; i < GetPassengerDetailsByBookingIdResult.Count(); i++) {
                        if (__oldPassengerInfoListData[i].wCasinoCardRid != GetPassengerDetailsByBookingIdResult[i].wCasinoCardRid ||
                            __oldPassengerInfoListData[i].wPersonRid != GetPassengerDetailsByBookingIdResult[i].wPersonRid ||
                            __oldPassengerInfoListData[i].wRemark != GetPassengerDetailsByBookingIdResult[i].wRemark ||
                            __oldPassengerInfoListData[i].wRequesterAcc != GetPassengerDetailsByBookingIdResult[i].wRequesterAcc ||
                            __oldPassengerInfoListData[i].wApplicationType != GetPassengerDetailsByBookingIdResult[i].wApplicationType ||
                            __oldPassengerInfoListData[i].wApplicationStatus != GetPassengerDetailsByBookingIdResult[i].wApplicationStatus ||
                            __oldPassengerInfoListData[i].wAmount != GetPassengerDetailsByBookingIdResult[i].wAmount ||
                            __oldPassengerInfoListData[i].wCost != GetPassengerDetailsByBookingIdResult[i].wCost ||
                            __oldPassengerInfoListData[i].wIsValidDateLessThanSixMnth != GetPassengerDetailsByBookingIdResult[i].wIsValidDateLessThanSixMnth ||
                            __oldPassengerInfoListData[i].wRefRid != GetPassengerDetailsByBookingIdResult[i].wRefRid ||
                            __oldPassengerInfoListData[i].wCancelDebitDt != GetPassengerDetailsByBookingIdResult[i].wCancelDebitDt ||
                            __oldPassengerInfoListData[i].wCancelDt != GetPassengerDetailsByBookingIdResult[i].wCancelDt ||
                            __oldPassengerInfoListData[i].wCancelReasonCd != GetPassengerDetailsByBookingIdResult[i].wCancelReasonCd ||
                            __oldPassengerInfoListData[i].wOtherReason != GetPassengerDetailsByBookingIdResult[i].wOtherReason ||
                            __oldPassengerInfoListData[i].wStatus != GetPassengerDetailsByBookingIdResult[i].wStatus ||
                            __oldPassengerInfoListData[i].wPassengerBookingStatus != GetPassengerDetailsByBookingIdResult[i].wPassengerBookingStatus)
                            return true;
                    }
                }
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
            if (BookingFerryResultData == null || BookingFerryResultData.RowID <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveFerryBookingFirst);
                return;
            }

            ActionBookingFerryRt actionBooking = new ActionBookingFerryRt() { bIp = LoginInfo.wCurrentIp };
            actionBooking.pBookingResult = new BookingService.SetBookingResult() {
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
                wDebitDt = RollsMary.Share.Utils.Now,
                wExpDt = RollsMary.Share.Utils.Now,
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

            actionBooking.pBookingFerryResult = new GetBookingFerryResult {
                wBookingRid = -1,
                wClassCd = FerryClassCd,
                wTicketType = TicketType,
                wPaymentMethod = PaymentMethod,
                wRouteRid = RouteRID,
                wDepartDt = RollsMary.Share.Utils.Now,
                wCurrCode = BookingFerryResultData.wCurrCode,
                wExpAmt = BookingFerryResultData.wExpAmt,
                wQuantity = Quantity.HasValue ? Quantity.Value : 0,
                wTotalAmt = TotalAmount.HasValue ? TotalAmount.Value : 0,
                wCost = Cost,
                wRemark = string.IsNullOrEmpty(BookingFerryResultData.wRemark) ? string.Empty : BookingFerryResultData.wRemark,
                wOrderNo = BookingFerryResultData.wOrderNo,
                wReceiptNo = BookingFerryResultData.wReceiptNo == null ? string.Empty : BookingFerryResultData.wReceiptNo,
                wUnitAmt = UnitPrice.HasValue ? UnitPrice.Value : 0,
                wStatus = 'A',
                wSeqNo = BookingFerryResultData.wSeqNo,
                wBookingStatus = "",
                wUnqualifiedRid = BookingFerryResultData.wUnqualifiedRid,
                wUseBlackCard = BookingFerryResultData.wUseBlackCard == '\0' ? 'N' : 'Y',
                wWaived = BookingFerryResultData.wWaived != 'Y' ? 'N' : 'Y',
                wTravelAgencyRid = BookingFerryResultData.wTravelAgencyRid
            };
            actionBooking.pTicketCollectionResult = new SetTicketCollectionResult {
                wCollRemark = TicketCollectionResultData.wCollRemark,
                wTicCollPoint = TicketCollectionResultData.wTicCollPoint
            };

            Before_CloseCommand();
            base.Run_CloseCommand();
            ModelBase _param = new ModelBase() { bData = actionBooking, bActionType = ActionType.COPY, bFunctionCd = ViewModelCode.BOOKINGFERRYLST, bRowID = ParamIn.bRowID };
            CreatePopup(typeof(BookingFerryDtlView), string.Empty, _param, true, _param.bActionType);
        }

        private void DeleteAdditonalExpenseDetails(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "ADDITIONALEXPENSESLST");
            }
        }

        private void DeletePassengerInfo(object pRecord) {
            Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "BOOKINGCHECKINPASSENGERLST");
            PassengerStatus = "T";
        }

        private UcPassengerInfoModel DoSetupPassengerInfoDetails(UcPassengerInfoModel pUcPassengerInfoModel,
            GetPassengerDetailsByBookingId_BookingResult pResult, bool pIsNew) {
            UcPassengerInfoModel _ucPassengerInfoModel = new UcPassengerInfoModel();

            _ucPassengerInfoModel.ReqAgentCode = UcStrCounterAndAccountVM.wAccountRequested;

            if (!pIsNew && pUcPassengerInfoModel != null) {
                if (ActionBookingFerryResultData != null && pResult != null) {
                    //Open Passenger Info Page from booking page to update data
                    _ucPassengerInfoModel.GetPassengerDetailsResult = new GetPassengerDetailsByBookingId_BookingResult();
                    _ucPassengerInfoModel.GetPassengerDetailsResult = pResult;
                    _ucPassengerInfoModel.BookingClientStatus = pResult.wPassengerBookingStatus;
                    _ucPassengerInfoModel.ReqAgentCodeIn = pResult.wRequesterAcc;
                    if (BookingResultData != null && !string.IsNullOrEmpty(BookingResultData.wRefNo)) {
                        _ucPassengerInfoModel.BookingRefNo = string.Format("{0}-{1}", BookingResultData.wRefNo, _ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerSeqNo.ToString().PadLeft(3, '0'));
                    } else if (ObjBookingResultData != null && !string.IsNullOrEmpty(ObjBookingResultData.wRefNo)) {
                        _ucPassengerInfoModel.BookingRefNo = string.Format("{0}-{1}", ObjBookingResultData.wRefNo, _ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerSeqNo.ToString().PadLeft(3, '0'));
                    }
                    List<SetPassengerTravelDocResult> _setPassengerTravelDocLst = new List<SetPassengerTravelDocResult>();
                    if (ActionBookingFerryResultData.pSetPassengerTravelDocResult != null) {
                        List<SetPassengerTravelDocResult> _passengerTravelDocLst = ActionBookingFerryResultData.pSetPassengerTravelDocResult.ToList();
                        foreach (var item in _passengerTravelDocLst) {
                            if (item.wSeqNo == pResult.wPassengerSeqNo) {
                                _setPassengerTravelDocLst.Add(item);
                            }
                            _ucPassengerInfoModel.SetPassengerTravelDocResult = _setPassengerTravelDocLst;
                        }
                    }
                }
            } else {
                _ucPassengerInfoModel.GetPassengerDetailsResult = new GetPassengerDetailsByBookingId_BookingResult();
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCrtDt = RollsMary.Share.Utils.Now;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCrtBy = base.UpdateUserRid ?? 0;
                _ucPassengerInfoModel.GetPassengerDetailsResult.RowID = 0;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wStatus = "A";
                _ucPassengerInfoModel.ReqAgentCodeIn = Convert.ToInt64(UcStrCounterAndAccountVM.wAccountRequested);
            }

            _ucPassengerInfoModel.wDebitDt = UCDebitDateVM.wDebitDate;
            _ucPassengerInfoModel.wExpDt = UCDebitDateVM.wExpenseDateTime;
            _ucPassengerInfoModel.BookingType = BookingType.FERRY;

            if (ActionBookingFerryResultData != null && BookingFerryResultData != null && BookingResultData != null) {
                _ucPassengerInfoModel.BookingRid = BookingFerryResultData.wBookingRid;
                _ucPassengerInfoModel.BookingStatus = BookingFerryResultData.wBookingStatus.ToString();
                _ucPassengerInfoModel.BookingClientStatus = BookingFerryResultData.wBookingStatus.ToString();
            }
            return _ucPassengerInfoModel;
        }

        private void EditAdditonalExpenseDetails(object pRecord) {
            AdditionalExpensesDetails result = pRecord as AdditionalExpensesDetails;

            ModelBase _param = new ModelBase() { bData = new GetAdditionalExpenseResult(), bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bPageActionType = "AdditionalExpenseDetails";
            _param.bRowID = result.wBookingRefRid;
            _param.bMsg = "Ferry";
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.UPDATE, true, false);
            LoadAdditionalExpenseDetails(BookingFerryResultData.wBookingRid);
        }

        private async void EditCashTransfer(object pRecord) {
            GetCashTransferLst_UserControlResult _rec = pRecord as GetCashTransferLst_UserControlResult;
            ModelBase _param = new ModelBase() { bRowID = _rec.RowID, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            CreatePopup(typeof(CashTransferDtlView), "", _param, true, ActionType.UPDATE);
            UcCashTransferVM.BookingRid = BookingFerryResultData.wBookingRid;
            await UcCashTransferVM.LoadData();
        }

        private void EditPassengerInfo(object pRecord) {
            GetPassengerDetailsByBookingId_BookingResult result = pRecord as GetPassengerDetailsByBookingId_BookingResult;
            ModelBase _param = new ModelBase() { bData = new UcPassengerInfoModel(), bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bRowID = result.wPersonRid;
            _param.bPageActionType = "UpdatePassengerInfoPageGridDetails";
            _param.bData = DoSetupPassengerInfoDetails(new UcPassengerInfoModel(), result, false);
            CreatePopup(typeof(UcPassengerInfoView), "", _param, true, ActionType.UPDATE);
            if (_param.bPageActionType.Equals("UpdatePassengerInfoPageGridDetails") && _param.bData != null) {
                BindPersonDetails(_param);
            }
        }

        private void EnableFerryFieldsForTravelPkg() {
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

            BookingFerryResultData.wCurrCode = "HKD";
            PaymentMethod = "DA";
            UCDebitDateVM.wExpenseDateTime = RollsMary.Share.Utils.Now;
        }

        private async Task GetBooking() {
            IsBusy = true;
            try {
                GetBookingRp _rp = __repository.GetBooking(new GetBookingRt() { pBookingId = BookingFerryResultData.wBookingRid, bIp = LoginInfo.wCurrentIp }); ;
                if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {
                    BookingResultData = _rp.wLst.FirstOrDefault();

                    PaymentMethod = BookingFerryResultData.wPaymentMethod;
                    await LoadBookingDetailData();
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format(__errorMessageFormat, ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private void GetTicketCollection() {
            IsBusy = true;
            try {
                GetTicketCollectionRp _ticketCollection = __repository.GetTicketCollection(new GetTicketCollectionRt() { pwBookingRid = BookingFerryResultData.wBookingRid, bIp = LoginInfo.wCurrentIp });
                if (_ticketCollection.wRecordCount > 0) {
                    TicketCollectionResultData = _ticketCollection.wLst.FirstOrDefault();
                    if (!string.IsNullOrEmpty(TicketCollectionResultData.wTicCollPoint) && TicketCollectionPointLst != null && TicketCollectionPointLst.Count > 0) {
                        SelectedTicCollPoint = TicketCollectionPointLst.Where(dl => dl.Key == TicketCollectionResultData.wTicCollPoint).FirstOrDefault();
                    }
                    __ticketCollectionResultOldData = (GetTicketCollectionResult)RollsMary.Share.Utils.CloneObject(TicketCollectionResultData);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format(__errorMessageFormat, ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private void GetTicketCollectionCopy(ActionBookingFerryRt actionBooking) {
            TicketCollectionResultData.wCollRemark = actionBooking.pTicketCollectionResult.wCollRemark;
            TicketCollectionResultData.wTicCollPoint = actionBooking.pTicketCollectionResult.wTicCollPoint;
            if (!string.IsNullOrEmpty(TicketCollectionResultData.wTicCollPoint) && TicketCollectionPointLst != null && TicketCollectionPointLst.Count > 0) {
                SelectedTicCollPoint = TicketCollectionPointLst.Where(dl => dl.Key == TicketCollectionResultData.wTicCollPoint).FirstOrDefault();
            }
        }

        private AdditionalExpensesResult[] GetUpdatedAdditionalExpensesList() {
            List<AdditionalExpensesResult> additionalExpenseResult = new List<AdditionalExpensesResult>();
            AdditionalExpensesResult objAdditionalExpensesResult;

            if (ucAdditionalExpensesLstVM != null && ucAdditionalExpensesLstVM.AdditionalExpensesList != null && ucAdditionalExpensesLstVM.AdditionalExpensesList.Count > 0) {
                foreach (AdditionalExpensesDetails result in ucAdditionalExpensesLstVM.AdditionalExpensesList) {
                    objAdditionalExpensesResult = new AdditionalExpensesResult();
                    objAdditionalExpensesResult.SetAdditionalExpenses = new SetAdditionalExpensesResult();
                    objAdditionalExpensesResult.SetAdditionalExpenses.RowID = result.RowID;
                    objAdditionalExpensesResult.SetAdditionalExpenses.PaymentMethodName = result.PaymentMethodName;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wBookingRid = BookingFerryResultData.wBookingRid;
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
                        objAdditionalExpensesResult.wSetBookingResult.wOtherReason = (result.wOtherReason == null ? string.Empty : result.wOtherReason);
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

        private GetBookingFerryResult GetUpdatedBookingFerryResultData() {
            GetBookingFerryResult result = new GetBookingFerryResult {
                RowID = BookingFerryResultData.RowID,
                wBookingRid = BookingFerryResultData.wBookingRid,
                wClassCd = FerryClassCd,
                wTicketType = TicketType,
                wPaymentMethod = PaymentMethod,
                wRouteRid = RouteRID,
                wDepartDt = BookingFerryResultData.wDepartDt.Value,
                wCurrCode = BookingFerryResultData.wCurrCode,
                wExpAmt = BookingFerryResultData.wExpAmt,
                wQuantity = Quantity.HasValue ? Quantity.Value : 0,
                wTotalAmt = TotalAmount.HasValue ? TotalAmount.Value : 0,
                wCost = Cost,
                wRemark = string.IsNullOrEmpty(BookingFerryResultData.wRemark) ? string.Empty : BookingFerryResultData.wRemark,
                wCrtBy = base.UpdateUserRid ?? 0,
                wCrtDt = RollsMary.Share.Utils.Now,
                wUpdBy = base.UpdateUserRid ?? 0,
                wUpdDt = RollsMary.Share.Utils.Now,
                wOrderNo = BookingFerryResultData.wOrderNo,
                wReceiptNo = BookingFerryResultData.wReceiptNo == null ? string.Empty : BookingFerryResultData.wReceiptNo,
                wUnitAmt = UnitPrice.HasValue ? UnitPrice.Value : 0,
                wStatus = 'A',
                wSeqNo = BookingFerryResultData.wSeqNo,
                wBookingStatus = string.IsNullOrWhiteSpace(BookingFerryResultData.wBookingStatus) ? "P" : BookingFerryResultData.wBookingStatus,
                wUnqualifiedRid = BookingFerryResultData.wUnqualifiedRid,
                wUseBlackCard = BookingFerryResultData.wUseBlackCard == '\0' ? 'N' : 'Y',
                wWaived = BookingFerryResultData.wWaived != 'Y' ? 'N' : 'Y',
                wTravelAgencyRid = BookingFerryResultData.wTravelAgencyRid
            };

            return result;
        }

        private SetTicketCollectionResult GetUpdatedTicketCollectionResultData(Int64 pBookingRid) {
            //无论是否取票，都可以保存取票信息
            //if (TicketCollectionResultData.wIsCollected != null && TicketCollectionResultData.wIsCollected == "true")
            if (TicketCollectionResultData != null) {
                SetTicketCollectionResult result = new SetTicketCollectionResult {
                    RowID = TicketCollectionResultData.RowID,
                    wBookingRid = pBookingRid,
                    wTicCollPoint = TicketCollectionResultData.wTicCollPoint,
                    wIsCollected = TicketCollectionResultData.wIsCollected,
                    wCollDate = TicketCollectionResultData.wCollDate,
                    wCollRemark = TicketCollectionResultData.wCollRemark,
                    wSeqNo = TicketCollectionResultData.wSeqNo,
                    wCrtBy = TicketCollectionResultData.wIsCollected == "true" ? base.UpdateUserRid ?? 0 : 0,
                    wUpdBy = TicketCollectionResultData.wIsCollected == "true" ? base.UpdateUserRid ?? 0 : 0,
                    wUpdDt = RollsMary.Share.Utils.Now,
                };

                return result;
            }
            return null;
        }

        private bool IsAllotmentChanged() {
            if (__oldTicketAllotmentLstData.Count != TicketAllotmentLstData.Count)
                return true;
            else if (TicketAllotmentLstData != null && TicketAllotmentLstData.Count > 0 && TicketAllotmentLstData.ToList().Find(obj => obj.wTicketStatus == "N") != null) {
                return true;
            }
            return false;
        }

        private bool IsBookingChanged() {
            long _travelPckRid = (string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) || !UcTravelPackageVM.IsUseTravelPackage) ? -1 : Convert.ToInt64(UcTravelPackageVM.wTravePkgRid);
            if (__oldBookingResult.wTravePkgRid != _travelPckRid)
                return true;
            else if (!string.IsNullOrWhiteSpace(__oldBookingResult.wCancelReasonCd) && !string.IsNullOrWhiteSpace(UCDebitDateVM.wCancelReason) && __oldBookingResult.wCancelReasonCd != UCDebitDateVM.wCancelReason)
                return true;
            else if (!string.IsNullOrWhiteSpace(UCDebitDateVM.wOtherReason) && string.IsNullOrWhiteSpace(__oldBookingResult.wOtherReason) && __oldBookingResult.wOtherReason != UCDebitDateVM.wOtherReason)
                return true;

            return false;
        }

        private bool IsBookingFerryChanged() {
            // Check Booking Data
            if (_oldBookingFerryResultData.wClassCd != FerryClassCd) {
                return true;
            } else if (_oldBookingFerryResultData.wCurrCode != BookingFerryResultData.wCurrCode) {
                return true;
            } else if (_oldBookingFerryResultData.wDepartDt != BookingFerryResultData.wDepartDt) {
                return true;
            } else if (_oldBookingFerryResultData.wExpAmt != BookingFerryResultData.wExpAmt) {
                return true;
            } else if (_oldBookingFerryResultData.wOrderNo != BookingFerryResultData.wOrderNo) {
                return true;
            } else if (_oldBookingFerryResultData.wPaymentMethod != PaymentMethod) {
                return true;
            } else if (_oldBookingFerryResultData.wQuantity != Quantity.GetValueOrDefault(0)) {
                return true;
            } else if (_oldBookingFerryResultData.wReceiptNo != BookingFerryResultData.wReceiptNo) {
                return true;
            } else if (_oldBookingFerryResultData.wRemark != BookingFerryResultData.wRemark) {
                return true;
            } else if (_oldBookingFerryResultData.wRouteRid != RouteRID) {
                return true;
            } else if (_oldBookingFerryResultData.wSeqNo != BookingFerryResultData.wSeqNo) {
                return true;
            } else if (_oldBookingFerryResultData.wBookingStatus != BookingFerryResultData.wBookingStatus) {
                return true;
            } else if (_oldBookingFerryResultData.wTicketType != TicketType) {
                return true;
            } else if (_oldBookingFerryResultData.wTotalAmt != TotalAmount.GetValueOrDefault(0)) {
                return true;
            } else if (_oldBookingFerryResultData.wUnitAmt != UnitPrice.GetValueOrDefault(0)) {
                return true;
            } else if (_oldBookingFerryResultData.wCost != Cost) {
                return true;
            } else if (_oldBookingFerryResultData.wUseBlackCard != BookingFerryResultData.wUseBlackCard) {
                return true;
            } else if (_oldBookingFerryResultData.wWaived != BookingFerryResultData.wWaived) {
                return true;
            }
            return false;
        }

        private bool IsTicketCollectionChanged() {
            if ((__ticketCollectionResultOldData == null || __ticketCollectionResultOldData == default(GetTicketCollectionResult)) && TicketCollectionResultData == null)
                return false;
            else if ((__ticketCollectionResultOldData != null && __ticketCollectionResultOldData.wCollRemark != TicketCollectionResultData.wCollRemark) || (__ticketCollectionResultOldData == null && !string.IsNullOrWhiteSpace(TicketCollectionResultData.wCollRemark)))
                return true;
            else if ((__ticketCollectionResultOldData != null && __ticketCollectionResultOldData.wIsCollected != TicketCollectionResultData.wIsCollected) || (__ticketCollectionResultOldData == null && !string.IsNullOrWhiteSpace(TicketCollectionResultData.wIsCollected)))
                return true;
            else if ((__ticketCollectionResultOldData != null && __ticketCollectionResultOldData.wTicCollPoint != TicketCollectionResultData.wTicCollPoint) || (__ticketCollectionResultOldData == null && !string.IsNullOrWhiteSpace(TicketCollectionResultData.wTicCollPoint)))
                return true;
            return false;
        }

        private void KeepOldBookingObj() {
            UcStrCounterAndAccountVM.SetOldObject();
            __oldBookingResult = (GetBookingResult)RollsMary.Share.Utils.CloneObject(BookingResultData);
            __oldBookingResult.wTravePkgRid = (string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) || !UcTravelPackageVM.IsUseTravelPackage) ? -1 : Convert.ToInt64(UcTravelPackageVM.wTravePkgRid);
        }

        private void KeepOldValues() {
            _oldBookingFerryResultData = (GetBookingFerryResult)RollsMary.Share.Utils.CloneObject(BookingFerryResultData);
            _oldBookingFerryResultData.wClassCd = FerryClassCd;
            _oldBookingFerryResultData.wCurrCode = BookingFerryResultData.wCurrCode;
            _oldBookingFerryResultData.wExpAmt = BookingFerryResultData.wExpAmt;
            _oldBookingFerryResultData.wOrderNo = BookingFerryResultData.wOrderNo;
            _oldBookingFerryResultData.wPaymentMethod = PaymentMethod;
            _oldBookingFerryResultData.wQuantity = Quantity.GetValueOrDefault(0);
            _oldBookingFerryResultData.wReceiptNo = BookingFerryResultData.wReceiptNo;
            _oldBookingFerryResultData.wRemark = BookingFerryResultData.wRemark;
            _oldBookingFerryResultData.wRouteRid = RouteRID;
            _oldBookingFerryResultData.wSeqNo = BookingFerryResultData.wSeqNo;
            _oldBookingFerryResultData.wBookingStatus = BookingFerryResultData.wBookingStatus;
            _oldBookingFerryResultData.wTicketType = TicketType;
            _oldBookingFerryResultData.wTotalAmt = TotalAmount.GetValueOrDefault(0);
            _oldBookingFerryResultData.wUnitAmt = UnitPrice.GetValueOrDefault(0);
            _oldBookingFerryResultData.wCost = Cost;
            _oldBookingFerryResultData.wUseBlackCard = BookingFerryResultData.wUseBlackCard;
            _oldBookingFerryResultData.wWaived = BookingFerryResultData.wWaived;
        }

        private void loadAllotment(GetBookingFerryResult pResult) {
            GetAllotmentTicketRp _allotmentTicketLst = __repository.GetAllotmentTicket(new GetAllotmentTicketRt() { pwBookingRid = pResult.wBookingRid, pwLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
            if (_allotmentTicketLst.wRecordCount > 0) {
                TicketAllotmentLstData = new ObservableCollection<SetAllotmentTicketResult>();
                SetAllotmentTicketResult _rt;
                if (_allotmentTicketLst.wLst.ToList() != null && _allotmentTicketLst.wLst.ToList().Count > 0) {
                    foreach (GetAllotmentTicketResult item in _allotmentTicketLst.wLst.ToList()) {
                        _rt = new SetAllotmentTicketResult();
                        _rt.RowID = item.RowID;
                        _rt.wBookingRid = item.wBookingRid;
                        _rt.wTicketStatus = "N";
                        _rt.wUpdDt = item.wUpdDt;
                        //_rt.wUpdBy = (long)LoginInfo.wUserRid;
                        _rt.wUpdBy = base.UpdateUserRid ?? 0;
                        TicketAllotmentLstData.Add(_rt);
                    }
                }
            }
        }

        private void LoadAllotmentTicketLst(List<GetAllotmentTicketResult> pResult) {
            TicketAllotmentLstData = new ObservableCollection<SetAllotmentTicketResult>();
            SetAllotmentTicketResult rt;
            if (pResult != null && pResult.Count > 0) {
                foreach (GetAllotmentTicketResult item in pResult) {
                    rt = new SetAllotmentTicketResult();
                    rt.RowID = item.RowID;
                    rt.wBookingRid = item.wBookingRid;
                    rt.wTicketNo = item.wTicketNo;
                    rt.wCounterRid = item.wCounterRid;
                    rt.wSvCtrName = item.wSvCtrCode;
                    rt.wExpiryDate = item.wExpiryDate;
                    rt.wTicketType = item.TicketTypeCode;
                    rt.wRouteRid = item.wRouteRid;
                    rt.wTicketTypeName = item.wTicketType;
                    rt.wRoute = item.wRoute;
                    rt.wBookingClassCdName = item.wFerryClass;
                    rt.wBookingClassCd = item.wBookingClassCd;
                    rt.wAmount = item.wAmount;
                    rt.wTicketStatus = item.wTicketStatus;
                    rt.wCrtDt = item.wCrtDt;
                    rt.wCrtBy = item.wCrtBy;
                    rt.wUpdBy = item.wUpdBy;
                    rt.wUpdDt = item.wUpdDt;

                    TicketAllotmentLstData.Add(rt);
                }
            }
        }

        private async Task LoadBookingDetailData() {
            if (BookingFerryResultData != null) {
                UcStrCounterAndAccountVM.IsEditMode = true;
                UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = "Y";
                UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = "Y";
                await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(BookingResultData.wDebitCounterRid, BookingResultData.wReqCounterRid,
                    BookingResultData.wReqAgentCodeIn, BookingResultData.wDebitAgentCodeIn, BookingResultData.wAsstBooker, BookingResultData.wAssBookerTel,
                    BookingResultData.wReqCustomerRid, BookingResultData.wReqDepartment, BookingResultData.wReqUserRid,
                    BookingResultData.wDebitCustomerRid, BookingResultData.wApprovalAgentCodeIn,
                    BookingResultData.wAsstBookerEmail, BookingResultData.wDeptFollwedCd, BookingResultData.wStaffFollwedRid, BookingResultData.wStaffTelephone, BookingResultData.wOwnerAuthTelephone,
                    BookingResultData.wDepositAmt, BookingResultData.wDepositDebitDt
                    );

                UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = string.Empty;
                UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = string.Empty;
                UCDebitDateVM.wDebitDate = BookingResultData.wDebitDt;
                UCDebitDateVM.wExpenseDateTime = BookingResultData.wExpDt;
                UCDebitDateVM.wCancelDate = BookingResultData.wCancelDt;
                UCDebitDateVM.wCancelDebitDate = BookingResultData.wCancelDebitDt;
                UCDebitDateVM.wCancelReason = BookingResultData.wCancelReasonCd;
                UCDebitDateVM.wOtherReason = BookingResultData.wOtherReason;
                UcTravelPackageVM.wEventCodeRid = BookingResultData.wEventCodeRid;
                if (UcTravelPackageVM.EventCodeLst != null && UcTravelPackageVM.EventCodeLst.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0) {
                    UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.Where(obj => obj.Key == UcTravelPackageVM.wEventCodeRid.ToString()).FirstOrDefault();
                }
                UcTravelPackageVM.wTravePkgRid = BookingResultData.wTravePkgRid.ToString();
                UcTravelPackageVM.IsUseTravelPackage = BookingResultData.wUseTravelPkg == 'Y' ? true : false;
                KeepOldBookingObj();
            }
        }

        private async Task LoadBookingDetailDataCopy() {
            UcStrCounterAndAccountVM.IsEditMode = true;
            await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(BookingResultData.wDebitCounterRid, BookingResultData.wReqCounterRid,
                BookingResultData.wReqAgentCodeIn, BookingResultData.wDebitAgentCodeIn, BookingResultData.wAsstBooker, BookingResultData.wAssBookerTel,
                BookingResultData.wReqCustomerRid, BookingResultData.wReqDepartment, BookingResultData.wReqUserRid,
                BookingResultData.wDebitCustomerRid, BookingResultData.wApprovalAgentCodeIn,
                BookingResultData.wAsstBookerEmail, BookingResultData.wDeptFollwedCd, BookingResultData.wStaffFollwedRid, BookingResultData.wStaffTelephone, BookingResultData.wOwnerAuthTelephone,
                BookingResultData.wDepositAmt
                );
        }

        private async Task LoadBookingDetailsByTravelPackage(ActionBookingTravelPackageRt pTravelPackage) {
            if (pTravelPackage != null) {
                UcStrCounterAndAccountVM.IsEditMode = true;
                await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(pTravelPackage.pBookingResult.wDebitCounterRid,
                    pTravelPackage.pBookingResult.wReqCounterRid, pTravelPackage.pBookingResult.wReqAgentCodeIn,
                    pTravelPackage.pBookingResult.wDebitAgentCodeIn, pTravelPackage.pBookingResult.wAsstBooker,
                    pTravelPackage.pBookingResult.wAssBookerTel, pTravelPackage.pBookingResult.wReqCustomerRid,
                    pTravelPackage.pBookingResult.wReqDepartment, pTravelPackage.pBookingResult.wReqUserRid,
                    pTravelPackage.pBookingResult.wDebitCustomerRid, pTravelPackage.pBookingResult.wApprovalAgentCodeIn,
                    pTravelPackage.pBookingResult.wAsstBookerEmail, pTravelPackage.pBookingResult.wDeptFollwedCd, pTravelPackage.pBookingResult.wStaffFollwedRid, pTravelPackage.pBookingResult.wStaffTelephone, pTravelPackage.pBookingResult.wOwnerAuthTelephone);

                UCDebitDateVM.wDebitDate = pTravelPackage.pBookingResult.wDebitDt;
                UCDebitDateVM.wExpenseDateTime = pTravelPackage.pBookingResult.wExpDt;
                UCDebitDateVM.wCancelDate = pTravelPackage.pBookingResult.wCancelDt;
                UCDebitDateVM.wCancelDebitDate = pTravelPackage.pBookingResult.wCancelDebitDt;
                UCDebitDateVM.wCancelReason = pTravelPackage.pBookingResult.wCancelReasonCd;
                UCDebitDateVM.wOtherReason = pTravelPackage.pBookingResult.wOtherReason;
                KeepOldBookingObj();
            }
        }

        private async Task LoadBookingDetailsByTravelPackage(GetFerryDetailsByPackageIdResult pTravelPackage) {
            IsBusy = true;
            try {
                GetBookingRp _rp = __repository.GetBooking(new GetBookingRt() { pBookingId = pTravelPackage.wBookingRid, bIp = LoginInfo.wCurrentIp });
                if (!_rp.msg.Equals("OK") || _rp.wRecordCount <= 0) {
                    return;
                }
                BookingResultData = _rp.wLst.FirstOrDefault();
                await LoadBookingDetailData();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format(__errorMessageFormat, ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private void LoadData(List<Task> pTaskList) {
            IsBusy = true;
            try {
                CurrencyLst = Helper.Utils.GetLookupList(CRMConstant.Currency);
                TicketTypeLst = Helper.Utils.GetLookupList(CRMConstant.FerryTicketType);
                TravelClassLst = Helper.Utils.GetLookupList(CRMConstant.FerryClass);
                PaymentMethodLst = Helper.Utils.GetLookupList(CRMConstant.PaymentType);
                GiftReasonLst = Helper.Utils.GetLookupList(CRMConstant.GiftReason);

                pTaskList.Add(Task.Factory.StartNew(() => LoadRouteData()));
                pTaskList.Add(Task.Factory.StartNew(() => LoadTicketCollectionPoint()));
                pTaskList.Add(Task.Factory.StartNew(() => LoadTravelAgency()));
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadFerryBookingDetailsByTravelPkg(GetFerryDetailsByPackageIdResult pTravelPackage) {
            if (pTravelPackage != null) {
                BookingFerryResultData.wDepartDt = pTravelPackage.wDepartDt;

                Cost = pTravelPackage.wCost;

                BookingFerryResultData.RowID = pTravelPackage.RowID;
                BookingFerryResultData.wBookingRid = pTravelPackage.wBookingRid;
                BookingFerryResultData.wClassCd = pTravelPackage.wClassCd;
                BookingFerryResultData.wTicketType = pTravelPackage.wTicketType;
                BookingFerryResultData.wUseBlackCard = pTravelPackage.wUseBlackCard;
                PaymentMethod = pTravelPackage.wPaymentMethod;
                BookingFerryResultData.wRouteRid = RouteRID = pTravelPackage.wRouteRid;
                if (RouteRID > 0 && RouteLst != null && RouteLst.Count > 0) {
                    SelectedRoute = RouteLst.Where(dl => dl.Key == RouteRID.ToString()).FirstOrDefault();
                }
                TicketType = pTravelPackage.wTicketType;
                FerryClassCd = pTravelPackage.wClassCd;
                BookingFerryResultData.wRoute = pTravelPackage.wRoute;
                BookingFerryResultData.wRouteRid = pTravelPackage.wRouteRid;
                BookingFerryResultData.wDebitDt = pTravelPackage.wDebitDt;
                BookingFerryResultData.wCurrCode = pTravelPackage.wCurrCode;
                //BookingFerryResultData.wCurrency = pTravelPackage.wCurrency;
                BookingFerryResultData.wExpAmt = pTravelPackage.wExpAmt;
                Quantity = pTravelPackage.wQuantity;

                BookingFerryResultData.wRemark = pTravelPackage.wRemark;
                BookingFerryResultData.wOrderNo = pTravelPackage.wOrderNo;
                BookingFerryResultData.wReceiptNo = pTravelPackage.wReceiptNo;
                // BookingFerryResultData.wStatusName = pTravelPackage.wStatusName;
                BookingFerryResultData.wBookingStatus = pTravelPackage.wBookingStatus;
                UnitPrice = pTravelPackage.wUnitAmt;
                TotalAmount = pTravelPackage.wTotalAmt;
                BookingFerryResultData.wSeqNo = pTravelPackage.wSeqNo;
            }
        }

        private void LoadOtherDataByTravelPkg(GetFerryDetailsByPackageIdResult pTravelPackage) {
            IsBusy = true;
            try {
                if (pTravelPackage != null) {
                    UCDebitDateVM.UcUpdatedbyVM.wUpdByCName = pTravelPackage.wUpdByCName;
                    UCDebitDateVM.UcUpdatedbyVM.wUpdDt = pTravelPackage.wUpdDt;
                    UCDebitDateVM.UcUpdatedbyVM.wCreateDate = pTravelPackage.wCrtDt;
                    UCDebitDateVM.UcUpdatedbyVM.wCreatedByCName = pTravelPackage.wCreatedByCName;

                    UCDebitDateVM.UcUpdatedbyVM.IsShow = true;

                    GetAllotmentTicketRp _allotmentTicketLst = __repository.GetAllotmentTicket(new GetAllotmentTicketRt() { pwBookingRid = pTravelPackage.wBookingRid, pwLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                    if (_allotmentTicketLst.wRecordCount > 0) {
                        LoadAllotmentTicketLst(_allotmentTicketLst.wLst.ToList());
                    }

                    LoadVoucher(pTravelPackage.wBookingRid);

                    GetTicketCollectionRp _ticketCollection = __repository.GetTicketCollection(new GetTicketCollectionRt() { pwBookingRid = pTravelPackage.wBookingRid, bIp = LoginInfo.wCurrentIp });
                    if (_ticketCollection.wRecordCount > 0) {
                        TicketCollectionResultData = _ticketCollection.wLst.FirstOrDefault();
                        __ticketCollectionResultOldData = (GetTicketCollectionResult)RollsMary.Share.Utils.CloneObject(TicketCollectionResultData);
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format(__errorMessageFormat, ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private void LoadRouteData() {
            ObservableCollection<Option> routeList = new ObservableCollection<Option>();
            //var _u = __repository.GetRoute(new BookingService.GetRouteRt { bPageSize = int.MaxValue, pwLangCd = LoginInfo.wUsrSysLang, pwStatus = "A", pwVehicle = "FERRY" });
            var _u = Common.GetRouteLst();
            routeList.Add(new Option { Title = string.Empty, Key = " " });
            //if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
            if (_u != null) {
                //foreach (var result in _u.wLst)
                foreach (var result in _u.Where(x => x.wVehicle == "FERRY" && x.wStatus == 'A').ToList()) {
                    if (result.wIsTwoWay == 'Y')
                        routeList.Add(new Option { Title = result.wRouteFromCode + "<->" + result.wRouteToCode + ", " + result.wRouteFrom + "<->" + result.wRouteTo, Key = result.RowID.ToString() });
                    else
                        routeList.Add(new Option { Title = result.wRouteFromCode + "->" + result.wRouteToCode + ", " + result.wRouteFrom + "->" + result.wRouteTo, Key = result.RowID.ToString() });
                }
                RouteLst = routeList;
                if (RouteRID > 0 && RouteLst != null && RouteLst.Count > 0) {
                    SelectedRoute = RouteLst.Where(dl => dl.Key == RouteRID.ToString()).FirstOrDefault();
                }
            }
        }

        private void LoadTravelAgency() {
            ObservableCollection<Option> travelAgencyList = new ObservableCollection<Option>();
            GetTravelAgencyListRp _u = __repository.GetTravelAgencyList(new GetTravelAgencyListRt() { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
            travelAgencyList.Add(new Option { Title = string.Empty, Key = " " });
            if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                foreach (GetTravelAgencyList_BookingResult result in _u.wLst.Where(obj => obj.wIsShip == 'Y'))
                    travelAgencyList.Add(new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString() });
            }
            TravelAgencyLst = travelAgencyList;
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
                    rt.wLineGrp = string.IsNullOrWhiteSpace(item.wLineGrp) ? string.Empty : item.wLineGrp;//item.wLineGrp;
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
                ShowMessage(DialogType.Error, string.Format(__errorMessageFormat, ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private void LockUnLockFields(string pStatus) {
            /* ----- Grid Visibility Common Code Started ----- */
            UpdateGridVisibilityHandler(pStatus);
            //ucAdditionalExpensesLstVM.IsVisibleAddAdditionalExpBtn = AdditionalExpGridStatusHandler.AddVisibility;
            //ucAdditionalExpensesLstVM.IsVisibleDeleteAdditionalExpBtn = AdditionalExpGridStatusHandler.DeleteVisibility;
            //ucAdditionalExpensesLstVM.IsVisibleEditAdditionalExpBtn = AdditionalExpGridStatusHandler.EditVisibility;

            IsReceiptShow = false;
            IsNotCancelled = true;

            #region Booking Related Expenses Transaction
            UcBookingRelatedExpTranVM.IsVisible = true;
            #endregion Booking Related Expenses Transaction

            if (string.IsNullOrEmpty(pStatus)) {
                IsPaymentInProgress = true;
                IsBookingCompleted = true;
                IsCurrency = true;
                IsReceiptShow = true;
                RefNo = Lang.wBookingRefNo;

                return;
            }
            if (pStatus.ToLower().Equals("p")) { // In progress
                IsCurrency = false;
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
                IsReceiptShow = true;
                IsBookingCompleted = true;
                IsAdditionalEnable = true;
            } else if (pStatus.ToLower().Equals("c")) { // Completed
                IsCurrency = false;
                IsPaymentInProgress = false;
                IsPaymentMethod_DC = false;
                IsBookingCompleted = true;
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

                //Debit Date Control
                UCDebitDateVM.IsCancelVisible = false;
                IsAdditionalEnable = true;
            } else if (pStatus.ToLower().Equals("cl") || pStatus.ToLower().Equals("rf")) {
                IsCurrency = false;
                IsNotCancelled = false;
                IsPaymentInProgress = false;
                IsPaymentMethod_DC = false;
                IsBookingCompleted = false;
                IsTicketCollectionEnable = false;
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
                UCDebitDateVM.IsDebitDateEnable = false;
                UCDebitDateVM.IsExpenseDateEnable = false;
                UCDebitDateVM.IsCancelDebitVisible = false;
                UCDebitDateVM.IsCancelVisible = true;
                if (pStatus.ToLower().Equals("rf")) {
                    UCDebitDateVM.IsCancelDebitVisible = true;
                }
                IsAdditionalEnable = true;
            } else if (pStatus.ToLower().Equals("uq")) {
                IsCurrency = false;
                IsNotCancelled = false;
                IsPaymentInProgress = false;
                IsPaymentMethod_DC = false;
                IsBookingCompleted = false;
                IsTicketCollectionEnable = false;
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
                UCDebitDateVM.IsExpenseDateEnable = false;
                UCDebitDateVM.IsDebitDateEnable = false;
                UCDebitDateVM.IsCancelVisible = false;
                IsAdditionalEnable = true;
            } else if (pStatus.ToLower().Equals("dl")) {
                IsucCounterEnable = false;
                IsBookingEnable = false;
                IsTicketEnable = false;
                IsClientEnable = false;

                IsVoucherEnable = false;
                IsAdditionalEnable = false;
                IsTicketAllotmenEnable = false;
                IsRelatedDocumentEnable = false;
                IsBookingRelatedEnable = false;
                IsShowCopy = Visibility.Hidden;
            } else {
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
                UCDebitDateVM.IsExpenseDateEnable = false;
                UCDebitDateVM.IsDebitDateEnable = false;
                IsAdditionalEnable = true;
                IsPaymentInProgress = false;
                IsPaymentMethod_DC = false;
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

            LoadAdditionalExpenseDetails(BookingResultData.RowID);
            SetAdditionalFee();
        }

        private void OnDeletePassengerInfoData(GetPassengerDetailsByBookingId_BookingResult pRecord) {
            List<SetPassengerDetailsResult> _passengerList = new List<SetPassengerDetailsResult>();
            if (ActionBookingFerryResultData.pPassengerDetailsResult != null)
                _passengerList = ActionBookingFerryResultData.pPassengerDetailsResult.ToList();
            if (ActionBookingFerryResultData.pSetPassengerTravelDocResult == null)
                ActionBookingFerryResultData.pSetPassengerTravelDocResult = new List<SetPassengerTravelDocResult>().ToArray();
            var _passengerTravelDocList = ActionBookingFerryResultData.pSetPassengerTravelDocResult.ToList();
            //_passengerList.Remove(_passengerList.FirstOrDefault(r => r.wPassengerSeqNo == pRecord.wPassengerSeqNo));
            _passengerList.FindAll(r => r.wPassengerSeqNo == pRecord.wPassengerSeqNo).ForEach(x => x.wStatus = "T");
            _passengerList.FindAll(r => r.wPassengerSeqNo == pRecord.wPassengerSeqNo).ForEach(x => x.wPassengerBookingStatus = "DL");
            //GetPassengerDetailsByBookingIdResult.Remove(pRecord);
            int infoIndex = GetPassengerDetailsByBookingIdResult.IndexOf(pRecord);
            if (infoIndex > -1) {
                GetPassengerDetailsByBookingIdResult[infoIndex].wPassengerBookingStatus = "DL";
                GetPassengerDetailsByBookingIdResult[infoIndex].wStatus = "T";
            }
            if (_passengerTravelDocList != null && _passengerTravelDocList.Count > 0) {
                _passengerTravelDocList.Remove(_passengerTravelDocList.FirstOrDefault(r => r.wSeqNo == pRecord.wPassengerSeqNo));
            }
            ActionBookingFerryResultData.pPassengerDetailsResult = _passengerList.ToArray();
            ActionBookingFerryResultData.pSetPassengerTravelDocResult = _passengerTravelDocList.ToArray();
        }

        private void OnDeleteTicketAllotmentData(SetAllotmentTicketResult pRecord) {
            SetAllotmentTicketResult _temp = pRecord;
            if (TicketAllotmentLstData != null && _temp != null) {
                var q = TicketAllotmentLstData.ToList().IndexOf(TicketAllotmentLstData.Where(obj => obj.RowID == _temp.RowID).FirstOrDefault());
                if (q > -1) {
                    if (_temp.RowID == 0)
                        TicketAllotmentLstData.RemoveAt(q);
                    else
                        TicketAllotmentLstData[q].wTicketStatus = "N";
                }
            }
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
                if (BookingFerryResultData != null && !string.IsNullOrEmpty(_param.bRefNo) && BookingFerryResultData.wReceiptNo != _param.bRefNo)
                    BookingFerryResultData.wReceiptNo = _param.bRefNo;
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

        private void SelectValue(string pTT) {
            if (TicketAllotmentLstData != null && TicketAllotmentLstData.Count > 0) {
                string _oldTicket = string.Empty;
                if (TicketTypeLst != null) {
                    _oldTicket = TicketTypeLst.Where(t => t.Key == __oldTicketType).Select(t => t.Title).FirstOrDefault();
                }
                if (TicketAllotmentLstData.ToList().Find(x => x.wTicketTypeName == _oldTicket && x.wTicketStatus == "I") != null) {
                    ShowMessage(DialogType.Warning, Lang.msg_RemoveAllotment);
                    TicketType = __oldTicketType;
                }
            }
        }

        private void SetAdditionalFee() {
            AdditionalFee = 0;
            if (ucAdditionalExpensesLstVM.AdditionalExpensesList != null && ucAdditionalExpensesLstVM.AdditionalExpensesList.Count > 0) {
                var _additionalExpensesLst = ucAdditionalExpensesLstVM.AdditionalExpensesList.Where(a => a.wBookingStatus.ToUpper().Equals("C") || a.wBookingStatus.ToUpper().Equals("P"));
                if (_additionalExpensesLst != null) {
                    AdditionalFee = _additionalExpensesLst.Sum(a => a.wTotalAmt);
                }
            }
        }

        private void SetBookingDetailObject() {
            if (BookingResultData == null) {
                BookingResultData = new GetBookingResult();
            }

            BookingResultData.wGUID = Guid.NewGuid();
            BookingResultData.wBookingType = "FERRY";// booking type is Ferry need to modified with enum or mLookup table

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitStrCounter))
                BookingResultData.wDebitCounterRid = Convert.ToInt64(UcStrCounterAndAccountVM.wDebitStrCounter);

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wReqStrCounter))
                BookingResultData.wReqCounterRid = Convert.ToInt64(UcStrCounterAndAccountVM.wReqStrCounter);
            else
                BookingResultData.wReqCounterRid = 0;

            BookingResultData.wReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested;

            BookingResultData.wDebitAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount;
            BookingResultData.wApprovalAgentCodeIn = UcStrCounterAndAccountVM.wOwnerCode; // need to change Acount Owner/Authorizier - query how to get

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wClientRequested))
                BookingResultData.wReqCustomerRid = Convert.ToInt64(UcStrCounterAndAccountVM.wClientRequested);
            else
                BookingResultData.wReqCustomerRid = 0;

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitClientAccount))
                BookingResultData.wDebitCustomerRid = Convert.ToInt64(UcStrCounterAndAccountVM.wDebitClientAccount);
            else
                BookingResultData.wDebitCustomerRid = 0;

            BookingResultData.wReqDepartment = UcStrCounterAndAccountVM.wDepartmentRequested;
            BookingResultData.wReqUserRid = 0;

            //if (UcStrCounterAndAccountVM.IsEnable) {
            //    if ((!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wStaffRequested)) && UcStrCounterAndAccountVM.StaffReqLst != null && UcStrCounterAndAccountVM.StaffReqLst.Count > 0) {
            //        string staffSelected = UcStrCounterAndAccountVM.cmbStaffReqText;
            //        GetUsers_ByDeptResult staff = UcStrCounterAndAccountVM.StaffReqLst.FirstOrDefault(obj => obj.wCName == staffSelected);
            //        if (staff != null)
            //            BookingResultData.wReqUserRid = Convert.ToInt64(staff.RowID);
            //    }
            //} else {
            //    BookingResultData.wReqUserRid = UcStrCounterAndAccountVM.wStaffRequested == "" ? 0 : Convert.ToInt64(UcStrCounterAndAccountVM.wStaffRequested);
            //}

            BookingResultData.wReqUserRid = UcStrCounterAndAccountVM.wStaffRequested == "" ? 0 : Convert.ToInt64(UcStrCounterAndAccountVM.wStaffRequested);
            BookingResultData.wAsstBooker = UcStrCounterAndAccountVM.ComboText == null ? "" : UcStrCounterAndAccountVM.ComboText;
            BookingResultData.wAssBookerTel = UcStrCounterAndAccountVM.wAssistantBookerPhn == null ? "" : UcStrCounterAndAccountVM.wAssistantBookerPhn;

            BookingResultData.wDeptFollwedCd = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDeptFollwedCd) ? string.Empty : UcStrCounterAndAccountVM.wDeptFollwedCd;
            BookingResultData.wStaffTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wStaffTelephone) ? string.Empty : UcStrCounterAndAccountVM.wStaffTelephone;
            BookingResultData.wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? UcStrCounterAndAccountVM.wStaffFollwedRid : -1;
            BookingResultData.wAsstBookerEmail = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wAsstBookerEmail) ? string.Empty : UcStrCounterAndAccountVM.wAsstBookerEmail;
            BookingResultData.wOwnerAuthTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wOwnerAuthTelephone) ? string.Empty : UcStrCounterAndAccountVM.wOwnerAuthTelephone;
            BookingResultData.wDepositAmt = UcStrCounterAndAccountVM.wDepositAmt;
            BookingResultData.wDepositDebitDt = UcStrCounterAndAccountVM.wDepositDebitDate;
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
                    wApprovalAgentCodeIn = pAdditionalExpensesServiceCounter.wDebitAccount,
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

        private void SetBookingFerryActivityLogForDelete(GetBookingFerryResult pResult) {
            if (pResult == null) {
                return;
            }
            string wCategory = string.Empty;
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel item in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "BOOKING_CATEGORY").ToList()) {
                    if (item.wTitle.ToUpper().Equals("FERRY BOOKING")) {
                        wCategory = item.wCode;
                        break;
                    }
                }
            }
            if (string.IsNullOrEmpty(wCategory)) {
                wCategory = "FERRY BOOKING";
            }
        }

        private void SetFerryBookingDetails(GetBookingFerryResult pResult) {
            if (pResult != null) {
                ActionBookingFerryResultData.pBookingFerryResult.RowID = pResult.RowID;
                if (!string.IsNullOrEmpty(pResult.wBookingStatus) && pResult.wBookingStatus.ToLower().Equals("c")) {
                    ActionBookingFerryResultData.pBookingFerryResult.wBookingStatus = "RF";
                } else {
                    ActionBookingFerryResultData.pBookingFerryResult.wBookingStatus = "CL";
                }
                ActionBookingFerryResultData.pBookingFerryResult.wStatus = 'T';
                ActionBookingFerryResultData.pBookingFerryResult.wWaived = 'N';
                ActionBookingFerryResultData.pBookingFerryResult.wUseBlackCard = 'N';
                ActionBookingFerryResultData.pBookingFerryResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionBookingFerryResultData.pBookingFerryResult.wBookingRid = pResult.wBookingRid;

                ActionBookingFerryResultData.pBookingResult = new SetBookingResult();
                ActionBookingFerryResultData.pBookingResult.RowID = pResult.wBookingRid;
                ActionBookingFerryResultData.pBookingResult.wCancelBy = LoginInfo.wUserRid.GetValueOrDefault();
                ActionBookingFerryResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
            }
        }

        private void ShowAddionalExpInProgressMsg(bool pDisplayMsg = false) {
            if (BookingFerryResultData.wBookingStatus == "C" && ucAdditionalExpensesLstVM != null && ucAdditionalExpensesLstVM.AdditionalExpensesList != null && ucAdditionalExpensesLstVM.AdditionalExpensesList.Count > 0) {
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

        private void UpdateBookingByPassengerActions() {
            if (GetPassengerDetailsByBookingIdResult != null && GetPassengerDetailsByBookingIdResult.Count > 0) {
                if (GetPassengerDetailsByBookingIdResult.Where(y => y.wStatus == "A") != null && GetPassengerDetailsByBookingIdResult.ToList().FindAll(x => x.wPassengerBookingStatus == "RF" && x.wStatus == "A") != null && GetPassengerDetailsByBookingIdResult.Where(y => y.wStatus == "A").Count() == GetPassengerDetailsByBookingIdResult.Where(x => x.wPassengerBookingStatus == "RF" && x.wStatus == "A").Count()) {
                    Run_RefundCommand();
                }
            }
        }
        #endregion PRIVATE FUNCTIONS

        #region PUBLIC FUNCTIONS
        public void SetDefualtValue(ActionBookingFerryRt rt) {
            string tempStatus = BookingFerryResultData?.wBookingStatus ?? "P";
            if (tempStatus == "P" || tempStatus == "RF" || tempStatus == "CL" || tempStatus == "UQ") {
                rt.pBookingResult.wReqDepartment = (rt.pBookingResult.wReqDepartment ?? "") == "" ? "0" : rt.pBookingResult.wReqDepartment;
                //rt.pBookingHotelResult.wQuantity = Quantity == 0 || Quantity == null ? 0 : (int)Quantity;
                rt.pBookingFerryResult.wPaymentMethod = rt.pBookingFerryResult.wPaymentMethod ?? "DA";
            }
        }
        #endregion PUBLIC FUNCTIONS
    }
}