using CRM.Booking.BookingReceipt;
using CRM.Booking.BookingService;
using CRM.Booking.Helper;
using CRM.Booking.Model;
using CRM.Booking.Provider;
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
            if (__ucStrCounterAndAccountVM != null) {
                __ucStrCounterAndAccountVM.PropertyChanged -= UcStrCounterAndAccountVM_PropertyChanged;
                __ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged -= UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                __ucStrCounterAndAccountVM.Cleanup();
            }

            if (__ucDebitDateVM != null) {
                __ucDebitDateVM.PropertyChanged -= UcDebitDateVM_PropertyChanged;
                __ucDebitDateVM.Cleanup();
            }

            if (__ucAdditionalExpensesLstVM != null) {
                __ucAdditionalExpensesLstVM.PropertyChanged -= UcAdditionalExpensesLstVM_PropertyChanged;
                __ucAdditionalExpensesLstVM.Cleanup();
            }

            if (__ucTaskSheetLstVM != null) {
                __ucTaskSheetLstVM.PropertyChanged -= UcTaskSheetLstVM_PropertyChanged;
                __ucTaskSheetLstVM.Cleanup();
                __ucTaskSheetLstVM = null;
            }

            if (__ucTravelPackageVM != null) {
                __ucTravelPackageVM.Cleanup();
                __ucTravelPackageVM = null;
            }

            if (__ucDocumentLstVM != null) {
                __ucDocumentLstVM.Cleanup();
                __ucDocumentLstVM = null;
            }

            if (__ucBookingRelatedExpTranLstVM != null) {
                __ucBookingRelatedExpTranLstVM.PropertyChanged -= UcBookingRelatedExpTranLstVM_PropertyChanged;
                __ucBookingRelatedExpTranLstVM.Cleanup();
                __ucBookingRelatedExpTranLstVM = null;
            }

            if (__ucCashTransferVM != null) {
                __ucCashTransferVM.PropertyChanged -= UcCashTransferVM_PropertyChanged;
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
        private string __oldBookingStatus = "P"; // 订单Get到数据后，Save后的状态，Save时此值需要回传，除了LoadBookingFerryDataCallback，其他地方禁止设置此值 

        private bool __update;
        private bool __isInitState = true;
        private const string __errorMessageFormat = "Booking Ferry Detail {0} - {1}";
        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __oldTicketType = string.Empty;
        private string __originalBookingStatus = string.Empty;

        private IBookingRepository __repository;

        private GetBookingResult __oldBookingResult;
        private GetBookingFerryByBookingRidResult __oldBookingFerryResult;
        private GetTicketCollectionResult __oldTicketCollectionResult;
        private ObservableCollection<SeteVoucherResult> __oldVoucherLst;
        private ObservableCollection<SetAllotmentTicketResult> __oldTicketAllotmentLst;
        private List<GetPassengerDetailsByBookingId_BookingResult> __oldPassengerLst;

        private List<SetPassengerDetailsResult> __setPassengerLst;
        private List<SetPassengerTravelDocResult> __setPassengerTravelDocLst;
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        private UcStrCounterAndAccountViewModel __ucStrCounterAndAccountVM;
        public UcStrCounterAndAccountViewModel UcStrCounterAndAccountVM {
            get {
                if (__ucStrCounterAndAccountVM == null) {
                    __ucStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Visible, false, false);
                    __ucStrCounterAndAccountVM.PropertyChanged += UcStrCounterAndAccountVM_PropertyChanged;
                    __ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged += UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                }

                return __ucStrCounterAndAccountVM;
            }
        }

        private UcTaskSheetLstViewModel __ucTaskSheetLstVM;
        public UcTaskSheetLstViewModel UcTaskSheetLstVM {
            get {
                if (__ucTaskSheetLstVM == null) {
                    __ucTaskSheetLstVM = new UcTaskSheetLstViewModel();
                    __ucTaskSheetLstVM.PropertyChanged += UcTaskSheetLstVM_PropertyChanged;
                }

                return __ucTaskSheetLstVM;
            }
        }

        private UcTravelPackageViewModel __ucTravelPackageVM;
        public UcTravelPackageViewModel UcTravelPackageVM {
            get {
                if (__ucTravelPackageVM == null) {
                    __ucTravelPackageVM = new UcTravelPackageViewModel();
                    __ucTravelPackageVM.PropertyChanged += UcTravelPackageVM_PropertyChanged;
                }

                return __ucTravelPackageVM;
            }
        }

        private UcAdditionalExpensesLstViewModel __ucAdditionalExpensesLstVM;
        public UcAdditionalExpensesLstViewModel UcAdditionalExpensesLstVM {
            get {
                if (__ucAdditionalExpensesLstVM == null) {
                    __ucAdditionalExpensesLstVM = new UcAdditionalExpensesLstViewModel();
                    __ucAdditionalExpensesLstVM.PropertyChanged += UcAdditionalExpensesLstVM_PropertyChanged;
                    __ucAdditionalExpensesLstVM.wOtherExpText = Lang.wAddExp;
                    __ucAdditionalExpensesLstVM.AddAdditonalExpensesCmd = new RelayCommand(() => AddAdditonalExpense());
                    __ucAdditionalExpensesLstVM.EditAdditionalExpCmd = new RelayCommand<object>((param) => EditAdditonalExpense(param));
                    __ucAdditionalExpensesLstVM.DeleteAdditionalExpCmd = new RelayCommand<object>((param) => DeleteAdditonalExpense(param));
                }
                return __ucAdditionalExpensesLstVM;
            }
        }

        private UcBookingRelatedExpTranLstViewModel __ucBookingRelatedExpTranLstVM;
        public UcBookingRelatedExpTranLstViewModel UcBookingRelatedExpTranVM {
            get {
                //Load when using control
                if (__ucBookingRelatedExpTranLstVM == null) {
                    __ucBookingRelatedExpTranLstVM = new UcBookingRelatedExpTranLstViewModel();
                    __ucBookingRelatedExpTranLstVM.PropertyChanged += UcBookingRelatedExpTranLstVM_PropertyChanged;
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
                    __ucCashTransferVM.PropertyChanged += UcCashTransferVM_PropertyChanged;
                    __ucCashTransferVM.AddCashTransferCmd = new RelayCommand(() => AddCashTransfer());
                    __ucCashTransferVM.EditCashTransferCmd = new RelayCommand<object>((param) => EditCashTransfer(param));
                }

                return __ucCashTransferVM;
            }
        }

        private UcDebitDateViewModel __ucDebitDateVM;
        public UcDebitDateViewModel UcDebitDateVM {
            get {
                //Load when using control
                if (__ucDebitDateVM == null) {
                    __ucDebitDateVM = new UcDebitDateViewModel();
                    __ucDebitDateVM.PropertyChanged += UcDebitDateVM_PropertyChanged;
                }

                return __ucDebitDateVM;
            }
        }

        private UcDocumentLstViewModel __ucDocumentLstVM;
        public UcDocumentLstViewModel UcDocumentLstVM {
            get {
                if (__ucDocumentLstVM == null) {
                    __ucDocumentLstVM = new UcDocumentLstViewModel();
                    __ucDocumentLstVM.PropertyChanged += UcDocumentLstVM_PropertyChanged;
                }

                return __ucDocumentLstVM;
            }
        }

        private GetBookingResult __bookingResult;
        public GetBookingResult BookingResult {
            get { return __bookingResult; }
            set { Set(() => BookingResult, ref __bookingResult, value); }
        }

        private GetBookingFerryByBookingRidResult __bookingFerryResult;
        public GetBookingFerryByBookingRidResult BookingFerryResult {
            get { return __bookingFerryResult; }
            set {
                if (__bookingFerryResult != null)
                    __bookingFerryResult.PropertyChanged -= BookingFerryResultData_PropertyChanged;

                Set(() => BookingFerryResult, ref __bookingFerryResult, value);
                __bookingFerryResult.PropertyChanged += BookingFerryResultData_PropertyChanged;
            }
        }

        private ShipSupplierSuggestionProvider __shipSupplierSuggestionProvider;
        public ShipSupplierSuggestionProvider ShipSupplierSuggestionProvider {
            get { return __shipSupplierSuggestionProvider; }
            set { Set(() => ShipSupplierSuggestionProvider, ref __shipSupplierSuggestionProvider, value); }
        }

        private FerryTicketCollPointSuggestionProvider __tcpSuggestionProvider;
        public FerryTicketCollPointSuggestionProvider TCPSuggestionProvider {
            get { return __tcpSuggestionProvider; }
            private set { Set(() => TCPSuggestionProvider, ref __tcpSuggestionProvider, value); }
        }

        private FerryRouteSuggestionProvider __ferryRouteSuggestionProvider;
        public FerryRouteSuggestionProvider FerryRouteSuggestionProvider {
            get { return __ferryRouteSuggestionProvider ?? (__ferryRouteSuggestionProvider = new FerryRouteSuggestionProvider()); }
        }

        private GetDocumentByRefTable_ShareRt __getDocumentByRefTableRt;
        public GetDocumentByRefTable_ShareRt GetDocumentByRefTableRt {
            get { return __getDocumentByRefTableRt ?? (__getDocumentByRefTableRt = UcDocumentLstVM.GetDocumentByRefTableRt); }
        }

        private GetTaskSheetLst_Base_ShareRt __taskSheetLstRt;
        public GetTaskSheetLst_Base_ShareRt TaskSheetLstRt {
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstVM.TaskSheetLstRt); }
        }

        private GetTicketCollectionResult __ticketCollectionResult;
        public GetTicketCollectionResult TicketCollectionResult {
            get { return __ticketCollectionResult; }
            set { Set(() => TicketCollectionResult, ref __ticketCollectionResult, value); }
        }

        private ObservableCollection<GetPassengerDetailsByBookingId_BookingResult> __passengerLst;
        public ObservableCollection<GetPassengerDetailsByBookingId_BookingResult> PassengerLst {
            get { return __passengerLst ?? (__passengerLst = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>()); }
            set { Set(() => PassengerLst, ref __passengerLst, value); }
        }

        private ObservableCollection<Option> __giftReasonLst;
        public ObservableCollection<Option> GiftReasonLst {
            get { return __giftReasonLst; }
            set { Set(() => GiftReasonLst, ref __giftReasonLst, value); }
        }

        private ObservableCollection<Option> __travelAgencyLst;
        public ObservableCollection<Option> TravelAgencyLst {
            get { return __travelAgencyLst; }
            set { Set(() => TravelAgencyLst, ref __travelAgencyLst, value); }
        }

        private ObservableCollection<Option> __currencyLst;
        public ObservableCollection<Option> CurrencyLst {
            get { return __currencyLst; }
            set { Set(() => CurrencyLst, ref __currencyLst, value); }
        }

        private ObservableCollection<Option> __paymentMethodLst;
        public ObservableCollection<Option> PaymentMethodLst {
            get { return __paymentMethodLst; }
            set { Set(() => PaymentMethodLst, ref __paymentMethodLst, value); }
        }

        private ObservableCollection<Option> __routeLst;
        public ObservableCollection<Option> RouteLst {
            get { return __routeLst; }
            set { Set(() => RouteLst, ref __routeLst, value); }
        }

        private ObservableCollection<Option> __ticketCollectionPointLst;
        public ObservableCollection<Option> TicketCollectionPointLst {
            get { return __ticketCollectionPointLst; }
            set { Set(() => TicketCollectionPointLst, ref __ticketCollectionPointLst, value); }
        }

        private ObservableCollection<Option> __ticketTypeLst;
        public ObservableCollection<Option> TicketTypeLst {
            get { return __ticketTypeLst; }
            set { Set(() => TicketTypeLst, ref __ticketTypeLst, value); }
        }

        private ObservableCollection<Option> __travelClassLst;
        public ObservableCollection<Option> TravelClassLst {
            get { return __travelClassLst; }
            set { Set(() => TravelClassLst, ref __travelClassLst, value); }
        }

        private ObservableCollection<SetAllotmentTicketResult> __ticketAllotmentLst;
        public ObservableCollection<SetAllotmentTicketResult> TicketAllotmentLst {
            get { return __ticketAllotmentLst; }
            set { Set(() => TicketAllotmentLst, ref __ticketAllotmentLst, value); }
        }

        private ObservableCollection<SeteVoucherResult> __removeVoucherLst;
        public ObservableCollection<SeteVoucherResult> RemoveVoucherLst {
            get { return __removeVoucherLst; }
            set { Set(() => RemoveVoucherLst, ref __removeVoucherLst, value); }
        }

        private ObservableCollection<SeteVoucherResult> __voucherLst;
        public ObservableCollection<SeteVoucherResult> VoucherLst {
            get { return __voucherLst ?? (__voucherLst = new ObservableCollection<SeteVoucherResult>()); }
            set { Set(() => VoucherLst, ref __voucherLst, value); }
        }

        private bool __isAdditionalEnable;
        public bool IsAdditionalEnable {
            get { return __isAdditionalEnable; }
            set { Set(() => IsAdditionalEnable, ref __isAdditionalEnable, value); }
        }

        private bool __isAdditionalExpCancel;
        public bool IsAdditionalExpCancel {
            get { return __isAdditionalExpCancel; }
            set { Set(() => IsAdditionalExpCancel, ref __isAdditionalExpCancel, value); }
        }

        private bool __isBookingCompleted;
        public bool IsBookingCompleted {
            get { return __isBookingCompleted; }
            set { Set(() => IsBookingCompleted, ref __isBookingCompleted, value); }
        }

        private bool __isBookingEnable = true;
        public bool IsBookingEnable {
            get { return __isBookingEnable; }
            set { Set(() => IsBookingEnable, ref __isBookingEnable, value); }
        }

        private bool __isBookingRelatedEnable = true;
        public bool IsBookingRelatedEnable {
            get { return __isBookingRelatedEnable; }
            set { Set(() => IsBookingRelatedEnable, ref __isBookingRelatedEnable, value); }
        }

        private bool __isClientEnable = true;
        public bool IsClientEnable {
            get { return __isClientEnable; }
            set { Set(() => IsClientEnable, ref __isClientEnable, value); }
        }

        private bool __isCurrency;
        public bool IsCurrency {
            get { return __isCurrency; }
            set { Set(() => IsCurrency, ref __isCurrency, value); }
        }

        private bool __isDisplayAddionalExpenseMsg;
        public bool IsDisplayAddionalExpenseMsg {
            get { return __isDisplayAddionalExpenseMsg; }
            set { Set(() => IsDisplayAddionalExpenseMsg, ref __isDisplayAddionalExpenseMsg, value); }
        }

        private bool __isNotCancelled;
        public bool IsNotCancelled {
            get { return __isNotCancelled; }
            set { Set(() => IsNotCancelled, ref __isNotCancelled, value); }
        }

        private bool __isPaymentInProgress;
        public bool IsPaymentInProgress {
            get { return __isPaymentInProgress; }
            set { Set(() => IsPaymentInProgress, ref __isPaymentInProgress, value); }
        }

        private bool __isReceiptShow;
        public bool IsReceiptShow {
            get { return __isReceiptShow; }
            set { Set(() => IsReceiptShow, ref __isReceiptShow, value); }
        }

        private bool __isRelatedDocumentEnable = true;
        public bool IsRelatedDocumentEnable {
            get { return __isRelatedDocumentEnable; }
            set { Set(() => IsRelatedDocumentEnable, ref __isRelatedDocumentEnable, value); }
        }

        private bool __isTicketAllotmenEnable = true;
        public bool IsTicketAllotmenEnable {
            get { return __isTicketAllotmenEnable; }
            set { Set(() => IsTicketAllotmenEnable, ref __isTicketAllotmenEnable, value); }
        }

        private bool __isTicketCollectionEnable;
        public bool IsTicketCollectionEnable {
            get { return __isTicketCollectionEnable; }
            set { Set(() => IsTicketCollectionEnable, ref __isTicketCollectionEnable, value); }
        }

        private bool __isTicketEnable = true;
        public bool IsTicketEnable {
            get { return __isTicketEnable; }
            set { Set(() => IsTicketEnable, ref __isTicketEnable, value); }
        }

        private bool __isucCounterEnable = true;
        public bool IsucCounterEnable {
            get { return __isucCounterEnable; }
            set { Set(() => IsucCounterEnable, ref __isucCounterEnable, value); }
        }

        private bool __isVoucherEnable = true;
        public bool IsVoucherEnable {
            get { return __isVoucherEnable; }
            set { Set(() => IsVoucherEnable, ref __isVoucherEnable, value); }
        }

        private bool __isPaymentMethod_DC = true;
        public bool IsPaymentMethod_DC {
            get { return __isPaymentMethod_DC; }
            set { Set(() => IsPaymentMethod_DC, ref __isPaymentMethod_DC, value); }
        }

        private decimal __additionalFee;
        public decimal AdditionalFee {
            get { return __additionalFee; }
            set { Set(() => AdditionalFee, ref __additionalFee, value); }
        }

        private decimal __cost;
        public decimal Cost {
            get { return __cost; }
            set { Set(() => Cost, ref __cost, value); }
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
                            BookingFerryResult.wExpAmt = TotalAmount.GetValueOrDefault(0);
                            break;
                        default:
                            BookingFerryResult.wExpAmt = 0;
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
            get { return __unitPrice; }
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

        private int? __quantity;
        public int? Quantity {
            get { return __quantity; }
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

        private Option __selectedRoute;
        public Option SelectedRoute {
            get { return __selectedRoute; }
            set {
                Set(() => SelectedRoute, ref __selectedRoute, value);
                RouteRID = value != null && value.Key != " " ? Convert.ToInt64(value.Key) : 0;
            }
        }

        private Option __selectedSupplier;
        public Option SelectedSupplier {
            get { return __selectedSupplier; }
            set {
                Set(() => SelectedSupplier, ref __selectedSupplier, value);
                if (BookingFerryResult != null) { BookingFerryResult.wTravelAgencyRid = value != null ? Convert.ToInt64(value.Key) : 0; }
            }
        }

        private Option __selectedTicCollPoint;
        public Option SelectedTicCollPoint {
            get { return __selectedTicCollPoint; }
            set {
                Set(() => SelectedTicCollPoint, ref __selectedTicCollPoint, value);
                if (TicketCollectionResult != null) {
                    TicketCollectionResult.wTicCollPoint = value != null ? value.Key : string.Empty;
                    SelectedCollPointAddress = value != null ? value.wDescr : string.Empty;
                }
            }
        }

        private string __selectedCollPointAddress;
        public string SelectedCollPointAddress {
            get { return __selectedCollPointAddress; }
            set { Set(() => SelectedCollPointAddress, ref __selectedCollPointAddress, value); }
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
                        BookingFerryResult.wExpAmt = 0;
                        break;
                    case "DA": //Debit in account
                    case "ST-CASH": //Sun Travel-Cash
                    case "ST-AP": //Sun Travel-Alipay
                    case "ST-BT": //Sun Travel-Bank Transfer
                    case "ST-CC": //Sun Travel-Credit Card
                        BookingFerryResult.wExpAmt = TotalAmount.GetValueOrDefault(0);
                        break;
                    case "GC": //Gifts from company
                        BookingFerryResult.wExpAmt = TotalAmount.GetValueOrDefault(0);
                        break;
                    default:
                        BookingFerryResult.wExpAmt = 0;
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
                    BookingResult.wGiftReasonCd = "";
                }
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

        private string __routeName;
        public string RouteName {
            get { return __routeName; }
            set { Set(() => RouteName, ref __routeName, value); }
        }

        private string __supplierName;
        public string SupplierName {
            get { return __supplierName; }
            set { Set(() => SupplierName, ref __supplierName, value); }
        }

        private string __ticCollPointName;
        public string TicCollPointName {
            get { return __ticCollPointName; }
            set { Set(() => TicCollPointName, ref __ticCollPointName, value); }
        }

        private Visibility __isVisAddMode = Visibility.Collapsed;
        public Visibility IsVisAddMode {
            get { return __isVisAddMode; }
            set { Set(() => IsVisAddMode, ref __isVisAddMode, value); }
        }

        private Visibility __isVisPaymentMethod_DC = Visibility.Collapsed;
        public Visibility IsVisPaymentMethod_DC {
            get { return __isVisPaymentMethod_DC; }
            set { Set(() => IsVisPaymentMethod_DC, ref __isVisPaymentMethod_DC, value); }
        }

        private Visibility __isShowCopy = Visibility.Hidden;
        public Visibility IsShowCopy {
            get { return __isShowCopy; }
            set { Set(() => IsShowCopy, ref __isShowCopy, value); }
        }

        private Visibility __isVisPaymentMethod_GC = Visibility.Hidden;
        public Visibility IsVisPaymentMethod_GC {
            get { return __isVisPaymentMethod_GC; }
            set { Set(() => IsVisPaymentMethod_GC, ref __isVisPaymentMethod_GC, value); }
        }
        #endregion PROPERTY

        #region ICOMMAND
        #region 乘客
        private ICommand __addPassengerCommand;
        public ICommand AddPassengerCommand {
            get { return __addPassengerCommand ?? (__addPassengerCommand = new RelayCommand(() => AddPassenger())); }
        }

        private ICommand __editPassengerCommand;
        public ICommand EditPassengerCommand {
            get { return __editPassengerCommand ?? (__editPassengerCommand = new RelayCommand<object>(param => EditPassenger(param))); }
        }

        private ICommand __deletePassengerCommand;
        public ICommand DeletePassengerCommand {
            get { return __deletePassengerCommand ?? (__deletePassengerCommand = new RelayCommand<object>(param => DeletePassenger(param))); }
        }
        #endregion

        #region 消费券
        private ICommand __addVoucherCommand;
        public ICommand AddVoucherCommand {
            get { return __addVoucherCommand ?? (__addVoucherCommand = new RelayCommand(() => AddVoucher())); }
        }

        private ICommand __removeVoucherCommand;
        public ICommand RemoveVoucherCommand {
            get { return __removeVoucherCommand ?? (__removeVoucherCommand = new RelayCommand<object>((param) => RemoveVoucher(param))); }
        }
        #endregion

        #region 船票配额
        private ICommand __addAllotmentCommand;
        public ICommand AddAllotmentCommand {
            get { return __addAllotmentCommand ?? (__addAllotmentCommand = new RelayCommand(() => AddTicketAllotment())); }
        }

        private ICommand __removeTicketAllotmentCommand;
        public ICommand RemoveTicketAllotmentCommand {
            get { return __removeTicketAllotmentCommand ?? (__removeTicketAllotmentCommand = new RelayCommand<object>(param => RemoveTicketAllotment(param))); }
        }
        #endregion

        private ICommand __getTicketTypeSelectedCommand;
        public ICommand GetTicketTypeSelectedCommand {
            get { return __getTicketTypeSelectedCommand ?? (__getTicketTypeSelectedCommand = new RelayCommand<object>((param) => SelectTicketType((param as string)))); }
        }

        private ICommand __openRelatedCashTransferCommand;
        public ICommand OpenRelatedCashTransferCommand {
            get { return __openRelatedCashTransferCommand ?? (__openRelatedCashTransferCommand = new RelayCommand(() => OpenRelatedCashTransfer())); }
        }

        private ICommand __copyBookingCommand;
        public ICommand CopyBookingCommand {
            get { return __copyBookingCommand ?? (__copyBookingCommand = new RelayCommand<object>(param => CopyBooking(param))); }
        }
        #endregion

        #region CONSTRUCTOR
        public BookingFerryDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.BOOKINGFERRYDTL;
            ModuleTitle = "BOOKINGFERRYDTL";
            TitleName = Lang.typeBOOKINGFERRYDTL_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            __oldBookingResult = new GetBookingResult();
            __oldBookingFerryResult = new GetBookingFerryByBookingRidResult();
            __oldTicketAllotmentLst = new ObservableCollection<SetAllotmentTicketResult>();
            __oldTicketCollectionResult = new GetTicketCollectionResult();
            this.BookingResult = new GetBookingResult();
            this.BookingFerryResult = new GetBookingFerryByBookingRidResult();
            this.TicketCollectionResult = new GetTicketCollectionResult();
            this.VoucherLst = new ObservableCollection<SeteVoucherResult>();
            this.TicketAllotmentLst = new ObservableCollection<SetAllotmentTicketResult>();
            this.RemoveVoucherLst = new ObservableCollection<SeteVoucherResult>();

            UcStrCounterAndAccountVM.IsInitState = true;
            UcStrCounterAndAccountVM.IsUpdate = false;
            UcTravelPackageVM.IsInitState = true;

            await this.LoadDropDownData();

            if (ParamIn.bActionType == ActionType.UPDATE) {
                //工作日誌、不達標【相關訂務】： pBookingRid = ParamIn.bRowID;
                long pBookingRid = ParamIn.bRowID;

                bool hasError = await this.LoadData(pBookingRid);

                if (hasError) {
                    base.PopupClose();
                    return;
                }
            }

            if (ParamIn.bActionType == ActionType.INSERT && ParamIn.bPageActionType?.ToString() == "FerryTravelPackage") {
                EnableFerryFieldsForTravelPkg();

                var _travelPkg = (ParamIn?.bData as ActionBookingTravelPackageRt);
                if (_travelPkg != null) {
                    UcStrCounterAndAccountVM.IsEnable = true;
                    UcDebitDateVM.IsEnable = true;
                    UcDebitDateVM.wExpenseDateTime = DateTime.Now;

                    UcTravelPackageVM.wTravePkgRid = _travelPkg.pBookingTravelPackageResult.RowID.ToString();
                    BookingResult.wTravePkgRid = _travelPkg.pBookingTravelPackageResult.RowID;
                    await UpdateBookingDataByTravelPkg(_travelPkg);

                    PaymentMethod = "TP";
                    FerryClassCd = string.Empty;
                    TicketType = string.Empty;
                    Cost = 0;
                    Quantity = 1;
                    UcDebitDateVM.wExpenseDateTime = DateTime.Now;
                    BookingFerryResult = new GetBookingFerryByBookingRidResult() {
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
                        wDepartDt = DateTime.Now
                    };
                    KeepOldBookingFerryResult();
                }
            } else if (ParamIn.bActionType == ActionType.INSERT) {
                UcStrCounterAndAccountVM.IsEnable = true;
                UcDebitDateVM.IsEnable = true;
                BookingFerryResult.wCurrCode = "HKD";
                PaymentMethod = "DA";
                Quantity = 1;
                FerryClassCd = "";
                TicketType = "";
                Cost = 0;
                UcDebitDateVM.wExpenseDateTime = DateTime.Now;
                BookingFerryResult = new GetBookingFerryByBookingRidResult() {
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
                    wDepartDt = DateTime.Now
                };

                KeepOldBookingResult();
                KeepOldBookingFerryResult();
            } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                //暂时隐藏
                if (LoginInfo.RoleFunctionList.Any(x => x.wFunctionCd == FunctionCd && x.wActionType == "COPY")) {
                    IsShowCopy = Visibility.Visible;
                }

                UcDebitDateVM.Status = BookingFerryResult.wBookingStatus;
                UcDebitDateVM.UcUpdatedbyVM.IsShow = true;
                UcDebitDateVM.UcUpdatedbyVM.wUpdByCName = BookingFerryResult.wUpdByCName;
                UcDebitDateVM.UcUpdatedbyVM.wUpdDt = BookingFerryResult.wUpdDt;
                UcDebitDateVM.UcUpdatedbyVM.wCreateDate = BookingFerryResult.wCrtDt;
                UcDebitDateVM.UcUpdatedbyVM.wCreatedByCName = BookingFerryResult.wCreatedByCName;
                PaymentMethod = BookingFerryResult.wPaymentMethod;
                // Update eBooking View
                await UpdateBookingData(this.BookingResult);

                //如果該條record是昨天createb，按金 = 0 ,訂單 = 處理中，按金日期= 昨天的日期，但今天再開的時候，就要自動update至今天的日期
                if (BookingResult.wDepositAmt == 0 && BookingFerryResult.wBookingStatus == "P") {
                    BookingResult.wDepositDebitDt = DateTime.Now.Date;
                    UcStrCounterAndAccountVM.wDepositDebitDate = DateTime.Now.Date;
                }

                //Related Booking & UC TaskSheetLst & Booking Releated Expenses Transaction
                GetDocumentByRefTableRt.pRefRID = BookingFerryResult.wBookingRid;
                GetDocumentByRefTableRt.pRefTable = "eBooking";

                IsVisAddMode = Visibility.Visible;
                TaskSheetLstRt.pRelatedRid = BookingFerryResult.wBookingRid;
                TaskSheetLstRt.pRelatedType = "eBooking";

                #region Booking Related Expenses Transaction
                UcBookingRelatedExpTranVM.BookingRid = BookingFerryResult.wBookingRid;
                UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                UcBookingRelatedExpTranVM.Status = 'A';
                UcBookingRelatedExpTranVM.LoadData();
                #endregion

                UcCashTransferVM.BookingRid = BookingFerryResult.wBookingRid;
                await UcCashTransferVM.LoadData();

                /**********请不要随便修改以下代码的顺序***********/
                FerryClassCd = BookingFerryResult.wClassCd;
                TotalAmount = BookingFerryResult.wTotalAmt;
                Cost = BookingFerryResult.wCost;
                PaymentMethod = BookingFerryResult.wPaymentMethod;
                UnitPrice = BookingFerryResult.wUnitAmt;
                Quantity = BookingFerryResult.wQuantity;
                TicketType = BookingFerryResult.wTicketType;
                /**********************************************/

                KeepOldBookingFerryResult();
            } else if (ParamIn.bActionType.Equals(ActionType.COPY)) {
                var actionBooking = ParamIn.bData as ActionBookingFerryRt;
                var _bookingResult = new GetBookingResult();
                var _bookingFerryResult = new GetBookingFerryByBookingRidResult();
                RollsMary.Share.Utils.CopyClassProperties(actionBooking.pBookingResult, ref _bookingResult);
                RollsMary.Share.Utils.CopyClassProperties(actionBooking.pBookingFerryResult, ref _bookingFerryResult);

                BookingResult = _bookingResult;
                BookingFerryResult = _bookingFerryResult;
                //取票地点
                UpdateTicketCollectionByCopyData(actionBooking.pTicketCollectionResult);
                //场馆及户口
                await UpdateBookingResultByCopyData(this.BookingResult);
                //旅游套票
                UcTravelPackageVM.wTravePkgRid = BookingResult.wTravePkgRid.ToString();
                UcTravelPackageVM.wEventCodeRid = BookingResult.wEventCodeRid;
                if (UcTravelPackageVM.wEventCodeRid > 0 && UcTravelPackageVM.EventCodeLst?.Count > 0)
                    UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.FirstOrDefault(x => x.Key == UcTravelPackageVM.wEventCodeRid.ToString());

                UcStrCounterAndAccountVM.IsEnable = true;
                UcDebitDateVM.IsEnable = true;
                UcDebitDateVM.wExpenseDateTime = DateTime.Now;

                FerryClassCd = BookingFerryResult.wClassCd;
                TotalAmount = BookingFerryResult.wTotalAmt;
                Cost = BookingFerryResult.wCost;
                PaymentMethod = BookingFerryResult.wPaymentMethod;
                UnitPrice = BookingFerryResult.wUnitAmt;
                Quantity = BookingFerryResult.wQuantity;
                TicketType = BookingFerryResult.wTicketType;
                BookingFerryResult.wBookingStatus = "P";
                ParamIn.bActionType = ActionType.INSERT;

                KeepOldBookingFerryResult();
                KeepOldBookingResult();
            }

            // SMS
            __originalBookingStatus = BookingFerryResult.wBookingStatus;
            __update = true;
            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete && new[] { "P", "A", "I" }.Contains(this.BookingStatus?.ToUpper()));

            //设置InitState=true时，必须先update view，否则可能会影响到数据（例如：户主电话）
            System.Windows.Forms.Application.DoEvents();

            if (ParamIn != null) {
                this.PageActionType = ParamIn.bActionType;

                if (UcStrCounterAndAccountVM != null)
                    UcStrCounterAndAccountVM.PageActionType = this.PageActionType;
            }

            if (TravelAgencyLst?.Count > 0 && BookingFerryResult.wTravelAgencyRid > 0)
                SelectedSupplier = TravelAgencyLst.FirstOrDefault(obj => obj.Key == BookingFerryResult.wTravelAgencyRid.ToString());

            if (PaymentMethod == "DC" && UcCashTransferVM?.CashTransferLst_UserControlData?.Count > 0)
                IsPaymentMethod_DC = false;

            //即使被T掉的数据也能显示出来
            SelectedRoute = CRM.Share.Global.OptionLst.RouteLst.GetFerryRouteLst("ALL")?.FirstOrDefault(item => item.Key == BookingFerryResult?.wRouteRid.ToString());

            if (!string.IsNullOrWhiteSpace(TicketCollectionResult?.wTicCollPoint)) {
                var _collPointLst = CRM.Share.Global.OptionLst.TicketCollectionPointLst.GetFerryTicketCollectionPointLst("All");
                SelectedTicCollPoint = _collPointLst?.FirstOrDefault(item => item.Key == TicketCollectionResult.wTicCollPoint);
            }

            base.Preload();

            UcStrCounterAndAccountVM.IsInitState = false;
            UcTravelPackageVM.IsInitState = false;
            this.__isInitState = false;
            this.IsDirty = false;
            this.IsBusy = false;
        }

        protected override void PreCheckUpdateActionBar() {
            if (!string.IsNullOrEmpty(BookingFerryResult?.wRefNo)) {
                IsCollected = TicketCollectionResult?.wIsCollected != null;

                /*------- Status Management Comman Code Started ----*/
                TypeOfBooking = BookingType.FERRY;
                BookingStatus = BookingFerryResult.wBookingStatus;
                UpdateActionBarStausButtonHandler();
                /*------- Status Management Comman Code Ended ----*/
            }

            LockUnLockFields(BookingFerryResult.wBookingStatus);

            if (BookingFerryResult.wBookingStatus?.ToLower() == "rf")
                UcDebitDateVM.IsEnableCancelDebitDate = false;

            base.PreCheckUpdateActionBar();
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                if ((__oldBookingFerryResult != null) && (__oldBookingFerryResult.wReceiptNo != BookingFerryResult.wReceiptNo ||
                    __oldBookingFerryResult.wOrderNo != BookingFerryResult.wOrderNo ||
                    __oldBookingFerryResult.wDepartDt != BookingFerryResult.wDepartDt ||
                    __oldBookingFerryResult.wExpAmt != BookingFerryResult.wExpAmt ||
                    __oldBookingFerryResult.wUseBlackCard != BookingFerryResult.wUseBlackCard ||
                    __oldBookingFerryResult.wWaived != BookingFerryResult.wWaived ||
                    __oldBookingFerryResult.wRemark != BookingFerryResult.wRemark))
                    IsDirty = true;
            }
            if (!IsDirty) IsDirty = IsTicketCollectionChanged();
            if (!IsDirty) IsDirty = CompareVoucherChanges();
            if (!IsDirty) IsDirty = IsAllotmentChanged();

            return base.Before_CloseCommand();
        }

        public override void Run_CancelCommand() {
            BookingFerryResult.wBookingStatus = "CL";
            UcDebitDateVM.Status = BookingFerryResult.wBookingStatus;
            BookingResult.wCancelDt = DateTime.Now.Date;
            BookingResult.wCancelBy = (long)LoginInfo.wUserRid;
            UcDebitDateVM.wCancelDate = BookingResult.wCancelDt;
            BookingResult.wCancelReasonCd = UcDebitDateVM.wCancelReason;
            BookingResult.wOtherReason = UcDebitDateVM.wOtherReason;
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            UcDebitDateVM.IsCancelDebitVisible = false;
            UcDebitDateVM.IsCancelVisible = true;

            this.UpdatePassengerStatus(BookingFerryResult.wBookingStatus);

            base.Run_CancelCommand();
        }

        public override void Run_UnqualifiedCommand() {
            if (this.BookingFerryResult?.wBookingRid > 0) {
                var _result = new GetUnqualifiedResult {
                    wAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount,
                    wBookingRid = this.BookingFerryResult.wBookingRid,
                    wBookingType = "eBooking"
                };

                ModelBase _param = new ModelBase() { bData = _result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.BOOKINGFERRYDTL };
                CreatePopup(typeof(UnqualifiedDtlView), "", _param, true, ActionType.INSERT, true, false);

                if (_param.bRefNo == "UNQUILIFED" && _param.bRowID > 0) {
                    Set_CommandEnable(CommandLst.Ext1Command, false);
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                    Set_CommandEnable(CommandLst.Ext3Command, false);

                    BookingFerryResult.wBookingStatus = "UQ";
                    UcDebitDateVM.Status = BookingFerryResult.wBookingStatus;
                    UcStrCounterAndAccountVM.wDepositAmt = 0;
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    UcDebitDateVM.IsOtherReasonVisible = false;
                    UcDebitDateVM.IsCancelVisible = false;

                    this.UpdatePassengerStatus(BookingFerryResult.wBookingStatus);
                }
            }
        }

        public override async void Run_DelCommand() {
            try {
                this.IsBusy = true;

                var result = __oldBookingFerryResult;

                this.LoadVoucherCallback(await Task.Factory.StartNew(() => LoadVoucher(result.wBookingRid)));

                var _rt = new ActionBookingFerryRt();
                _rt.pBookingResult = SetBookingResult(result);
                _rt.pBookingFerryResult = SetBookingFerryResult(result);
                _rt.pAllotmentTicketResult = await LoadAllotment(result);
                _rt.pVoucherResult = VoucherLst?.ToArray();
                _rt.pAllotmentTicketResult = TicketAllotmentLst?.ToArray();
                _rt.bActionType = 'D';
                _rt.bNonceToken = __nonceGuid;
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bIp = LoginInfo.wCurrentIp;

                var _rp = await Task.Factory.StartNew(() => __repository.ActionBookingFerry(_rt, ActionType.DELETE));
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Ferry Delete", _rp.msg));
                } else {
                    base.Run_CloseCommand();
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Ferry Delete", e.Message));
            } finally {
                this.IsBusy = false;
            }
        }

        public override void Run_ConfirmPaymentCommand() {
            string tempStatus = BookingFerryResult.wBookingStatus;
            BookingFerryResult.wBookingStatus = "C";
            if (BeforeSaveBookingResult() && BeforeSaveBookingFerryResult() && UcDebitDateVM.ValidateCancelStatus(BookingFerryResult.wBookingStatus, Lang.wBookingFerry)) {
                //取消按金金額
                UcStrCounterAndAccountVM.wDepositAmt = 0;
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                UcDebitDateVM.IsOtherReasonVisible = false;
                UcDebitDateVM.IsCancelVisible = false;

                this.UpdatePassengerStatus(BookingFerryResult.wBookingStatus);

                base.Run_ConfirmPaymentCommand();
            } else {
                BookingFerryResult.wBookingStatus = tempStatus;
            }
        }

        public override void Run_RefundCommand() {
            BookingFerryResult.wBookingStatus = "RF";
            UcDebitDateVM.Status = BookingFerryResult.wBookingStatus;
            BookingResult.wCancelDebitDt = DateTime.Now.Date;
            BookingResult.wCancelDt = DateTime.Now.Date;
            UcDebitDateVM.wCancelDate = BookingResult.wCancelDt;
            UcDebitDateVM.wCancelDebitDate = BookingResult.wCancelDebitDt;
            BookingResult.wCancelBy = (long)LoginInfo.wUserRid;
            BookingResult.wCancelReasonCd = UcDebitDateVM.wCancelReason;
            BookingResult.wOtherReason = UcDebitDateVM.wOtherReason;
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            UcDebitDateVM.IsCancelVisible = true;
            UcDebitDateVM.IsCancelDebitVisible = true;

            //case :先Click取票，未Save，再Click退款，此时应该把取票的相关信息（「已取票」、「取票日期」、「經手人」）都清空，如果已经取票并Save，不清空
            if (!IsCollected) {
                TicketCollectionResult.wTicCollPoint = null;
                TicketCollectionResult.wIsCollected = null;
                TicketCollectionResult.wCollDate = null;
                TicketCollectionResult.wCollRemark = null;
                TicketCollectionResult.wSeqNo = null;
                TicketCollectionResult.wCrtBy = 0;
                TicketCollectionResult.wUpdBy = 0;
                TicketCollectionResult.wUpdDt = RollsMary.Share.Utils.Now;
                SelectedTicCollPoint = null;

            }

            this.UpdatePassengerStatus(BookingFerryResult.wBookingStatus);

            base.Run_RefundCommand();
        }

        public override void Run_TicketCollectionCommand() {
            if (string.IsNullOrWhiteSpace(TicketCollectionResult.wTicCollPoint)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketCollection, " " + Lang.wTicketCollectionPoint)));
            } else {
                // 取票狀態變成完成，否則先Click退款，再Click取票，此時狀態還是退款，但是票已經取了，還退了款
                BookingFerryResult.wBookingStatus = "C";

                TicketCollectionResult.wIsCollected = "true";
                TicketCollectionResult.wCollDate = DateTime.Now;
                TicketCollectionResult.wUpdDt = RollsMary.Share.Utils.Now;
                UcDebitDateVM.IsOtherReasonVisible = false;
                UcDebitDateVM.IsCancelDebitVisible = false;
                UcDebitDateVM.IsCancelVisible = false;

                this.UpdatePassengerStatus(BookingFerryResult.wBookingStatus);
            }
        }

        public override bool Before_SaveCommand() {
            string bookingStatus = BookingFerryResult?.wBookingStatus ?? "P";
            if (bookingStatus == "C" && __originalBookingStatus != "C"
                && BookingResult.wDepositAmt > 0
                && Convert.ToDateTime(UcDebitDateVM.wDebitDate).Date != Convert.ToDateTime(UcStrCounterAndAccountVM.wDepositDebitDate).Date) {
                if (MessageBox.Show(Lang.msg_DifferenceDates_IsSave, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                    return false;
                }
            }

            if (!BeforeSaveBookingResult()) {
                return false;
            } else if (!BeforeSaveBookingFerryResult()) {
                return false;
            }
            if (!UcDebitDateVM.ValidateCancelStatus(BookingFerryResult.wBookingStatus, Lang.wBookingFerry)) {
                return false;
            }

            ShowAddionalExpInProgressMsg(true);

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            if (BookingResult != null && BookingFerryResult != null && !this.IsBusy) {
                this.SaveBookingResult();

                base.Run_SaveCommand();
            }
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            IsAdditionalExpCancel = false;
            if (pRtn != null) {
                if (pFunctionCd == "BOOKINGFERRYTICKETALLOTMENT") {
                    AddTicketAllotmentLstData(pRtn);
                } else if (pFunctionCd == "VOUCHERLST" && pRtn.bFunctionCd?.ToLower() != "additionalexpensedtl") {
                    AddVoucherLstData(pRtn);
                }
            }

            if (pRtnType == PopupResultType.Cancel && pFunctionCd == "ADDITIONALEXPENSEDTL")
                IsAdditionalExpCancel = true;

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                case "ALLOTMENTOFFERRYRECORDLST":
                    OnDeleteTicketAllotment(pParam.bData as SetAllotmentTicketResult);
                    break;

                case "ADDITIONALEXPENSESLST":
                    OnDeleteAdditionalExpense(pParam.bData as AdditionalExpensesDetails);
                    break;

                case "BOOKINGCHECKINPASSENGERLST":
                    OnDeletePassenger(pParam.bData as GetPassengerDetailsByBookingId_BookingResult);
                    break;

                case "VOUCHERLST":
                    OnDeleteVoucher(pParam.bData as SeteVoucherResult);
                    break;
            }
        }

        #region Booking Receipt
        protected override long? BookingRefRid => this.BookingFerryResult?.wBookingRid;

        protected override GetBookingReceiptRt GetBookingReceiptRt() {
            return new GetBookingReceiptRt {
                FunctionCd = this.FunctionCd,
                CustomerName = this.UcStrCounterAndAccountVM.wOwnerName,
                CustomerPhone = this.UcStrCounterAndAccountVM.wOwnerAuthTelephone,
                CreateUsrName = this.BookingFerryResult.wCreatedByCName, //經手人為建立者
                ReceitNo = this.BookingFerryResult.wRefNo,  //發票單號為eBooking.wRefNo
                CurrencyType = this.BookingFerryResult.wCurrCode,
                PayMethod = this.PaymentMethodLst.FirstOrDefault(item => item.Key == this.PaymentMethod)?.Title?.Replace($"{this.PaymentMethod} - ", ""),
                Bookings = new BookingRt[] {
                    new BookingRt {
                        BookingRid = this.BookingRefRid,
                        BookingRefNo = this.BookingFerryResult.wRefNo,
                        BookingType = Lang.wFerryTicket,
                        UnitPrice = this.UnitPrice,
                        Quantity = this.Quantity,
                        DebitDate = this.UcDebitDateVM.wDebitDate,
                        Contents = new BookingFerryInfo[] {
                            new BookingFerryInfo {
                                TicketType = this.TicketTypeLst.FirstOrDefault(item => item.Key == this.TicketType)?.Title?.Replace($"{this.TicketType} - ", ""),
                                Route =  this.SelectedRoute?.Title?.Split(',').Last().Trim(),
                                TravalClass = this.TravelClassLst.FirstOrDefault(item => item.Key == this.FerryClassCd)?.Title?.Replace($"{this.FerryClassCd} - ", ""),
                                DepartureDateTime = BookingFerryResult.wDepartDt
                            }
                        }
                    }
                }
            };
        }
        #endregion
        #endregion

        #region PROPERTY CHANGED EVENTS
        private void BookingFerryResultData_PropertyChanged(object sender, PropertyChangedEventArgs e) {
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

        private void UcAdditionalExpensesLstVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            RaisePropertyChanged("ucAdditionalExpensesLstViewModel" + "_" + e.PropertyName);
        }

        private void UcBookingRelatedExpTranLstVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcBookingRelatedExpTranLstViewModel" + "_" + e.PropertyName);
        }

        private void UcCashTransferVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcCashTransferViewModel" + "_" + e.PropertyName);
        }

        private void UcDocumentLstVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDocumentLstViewModel" + "_" + e.PropertyName);
        }

        private void UcTaskSheetLstVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcTaskSheetLstViewModel" + "_" + e.PropertyName);
        }

        private void UcTravelPackageVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "IsUseTravelPackage":
                    if (BookingFerryResult.wBookingStatus == null || BookingFerryResult.wBookingStatus == "P") {
                        if (__ucTravelPackageVM.IsUseTravelPackage && !__ucTravelPackageVM.IsInitState) {
                            PaymentMethod = "TP";
                            BookingFerryResult.wExpAmt = 0;
                        } else {
                            PaymentMethod = "DA";
                        }
                    }
                    break;
            }
            if (UcTravelPackageVM.EventCodeLst?.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0) {
                UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.FirstOrDefault(item => item.Key == UcTravelPackageVM.wEventCodeRid.ToString());
            }

            RaisePropertyChanged("UcTravelPackageViewModel" + "_" + e.PropertyName);
        }

        private void UcDebitDateVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcTravelPackageViewModel" + "_" + e.PropertyName);
        }

        private void UcStrCounterAndAccountVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcStrCounterAndAccountViewModel" + "_" + e.PropertyName);
        }

        private void UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    TaskSheetLstRt.pRelateAgentCodeIn = __ucStrCounterAndAccountVM.UcAgentVM.wAgentCodeIn;
                    break;
            }
        }
        #endregion EVENTS

        #region ASYNC CALLS
        #region Load DropDown Data
        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _currencyLst = null;
                ObservableCollection<Option> _ticketTypeLst = null;
                ObservableCollection<Option> _travelClassLst = null;
                ObservableCollection<Option> _paymentMethodLst = null;
                ObservableCollection<Option> _giftReasonLst = null;
                ObservableCollection<Option> _routeLst = null;
                ObservableCollection<Option> _ticketCollectionPointLst = null;
                ObservableCollection<Option> _travelAgencyLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _currencyLst = Utils.GetLookupList(CRMConstant.Currency),
                        () => _ticketTypeLst = Utils.GetLookupList(CRMConstant.FerryTicketType),
                        () => _travelClassLst = Utils.GetLookupList(CRMConstant.FerryClass),
                        () => _paymentMethodLst = Utils.GetLookupList(CRMConstant.PaymentType),
                        () => _giftReasonLst = Utils.GetLookupList(CRMConstant.GiftReason),
                        () => _travelAgencyLst = this.LoadTravelAgency(),
                        () => _routeLst = this.LoadRouteData(),
                        () => _ticketCollectionPointLst = this.LoadTicketCollectionPoint(),
                        () => this.FerryRouteSuggestionProvider.LoadData());
                });

                CurrencyLst = _currencyLst;
                TicketTypeLst = _ticketTypeLst;
                TravelClassLst = _travelClassLst;
                PaymentMethodLst = _paymentMethodLst;
                GiftReasonLst = _giftReasonLst;
                TravelAgencyLst = _travelAgencyLst;
                this.ShipSupplierSuggestionProvider = new ShipSupplierSuggestionProvider(_travelAgencyLst);

                RouteLst = _routeLst;

                TicketCollectionPointLst = _ticketCollectionPointLst;
                TCPSuggestionProvider = new FerryTicketCollPointSuggestionProvider(_ticketCollectionPointLst);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wBookingFerry, ParamIn.bActionType.ToString(), e.Message));
            }
        }

        private ObservableCollection<Option> LoadRouteData() {
            return CRM.Share.Global.OptionLst.RouteLst.GetFerryRouteLst("A");
        }

        private ObservableCollection<Option> LoadTicketCollectionPoint() {
            return CRM.Share.Global.OptionLst.TicketCollectionPointLst.GetFerryTicketCollectionPointLst("A");
        }

        private ObservableCollection<Option> LoadTravelAgency() {
            var _travelAgencyLst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            var _rt = new GetTravelAgencyListRt() {
                pStatus = 'A',
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            var _rp = __repository.GetTravelAgencyList(_rt);
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0)
                _travelAgencyLst.AddRange(_rp.wLst.Where(item => item.wIsShip == 'Y').Select(item => new Option { Key = item.RowID.ToString(), Title = item.wCode + " - " + item.wName }));

            return _travelAgencyLst;
        }
        #endregion

        #region Load Booking Data
        private async Task<bool> LoadData(long pBookingRid) {
            bool hasError = false;

            if (pBookingRid > 0) {
                try {
                    GetBookingRp _bookingRp = null;
                    GetBookingFerryByBookingRidRp _ferryRp = null;

                    await Task.Factory.StartNew(() => {
                        Parallel.Invoke(
                            () => _bookingRp = this.LoadBookingData(pBookingRid),
                            () => _ferryRp = this.LoadBookingFerryData(pBookingRid));
                    });

                    if (!hasError)
                        hasError = this.LoadBookingDataCallback(_bookingRp);

                    if (!hasError)
                        hasError = this.LoadBookingFerryDataCallback(_ferryRp);

                    // load eBooking、eBookingFerry失敗，不再load其他數據
                    if (!hasError)
                        await this.LoadBookingRelatedData(pBookingRid);
                } catch (Exception e) {
                    hasError = true;
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wBookingFerry, ParamIn.bActionType.ToString(), e.Message));
                }
            } else {
                hasError = true;
                ShowMessage(DialogType.Error, string.Format(Lang.txtBookingNoError, pBookingRid));
            }

            return hasError;
        }

        private GetBookingRp LoadBookingData(long pBookingRid) {
            var _rt = new GetBookingRt() {
                pBookingId = pBookingRid,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetBooking(_rt);
        }

        private bool LoadBookingDataCallback(GetBookingRp _rp) {
            bool hasError = true;
            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        BookingResult = _rp.wLst.First(); // eBooking Record
                        hasError = false;
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, _rp.msg);
                }
            }

            return hasError;
        }

        private GetBookingFerryByBookingRidRp LoadBookingFerryData(long pBookingRid) {
            var _rt = new GetBookingFerryByBookingRidRt() {
                pBookingRid = pBookingRid,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetBookingFerryByBookingRid(_rt);
        }

        private bool LoadBookingFerryDataCallback(GetBookingFerryByBookingRidRp _rp) {
            bool hasError = true;
            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        BookingFerryResult = _rp.wLst.First(); // eBookingFerry Record
                        this.__oldBookingStatus = BookingFerryResult.wBookingStatus; // 唯一设置此值的地方
                        if (!string.IsNullOrEmpty(BookingFerryResult.wDepartDtStr))
                            BookingFerryResult.wDepartDt = Convert.ToDateTime(BookingFerryResult.wDepartDtStr);

                        hasError = false;
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, _rp.msg);
                }
            }

            return hasError;
        }

        private async Task LoadBookingRelatedData(long pBookingRid) {
            GetAllotmentTicketRp _allotmentTicketRp = null;
            GeteVoucherRp _voucherRp = null;
            GetTicketCollectionRp _ticketCollectionRp = null;
            GetAdditionalExpenseByBookingRidRp _addExpRp = null;
            GetPassengerDetailsByBookingIdRp _passengerRp = null;

            await Task.Factory.StartNew(() => {
                Parallel.Invoke(
                    () => _allotmentTicketRp = this.LoadAllotmentTicket(pBookingRid),
                    () => _voucherRp = this.LoadVoucher(pBookingRid),
                    () => _ticketCollectionRp = this.LoadTicketCollection(pBookingRid),
                    () => _addExpRp = this.LoadAdditionalExpenseDetails(pBookingRid),
                    () => _passengerRp = this.LoadPassengerData(pBookingRid));
            });

            this.LoadAllotmentTicketCallback(_allotmentTicketRp);
            this.LoadVoucherCallback(_voucherRp);
            this.LoadTicketCollectionCallback(_ticketCollectionRp);
            this.LoadAdditionalExpenseDetailsCallback(_addExpRp);
            this.LoadPassengerDataCallback(_passengerRp);
        }

        private GetAllotmentTicketRp LoadAllotmentTicket(long pBookingRid) {
            var _rt = new GetAllotmentTicketRt {
                pwBookingRid = pBookingRid,
                pwLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetAllotmentTicket(_rt);
        }

        private void LoadAllotmentTicketCallback(GetAllotmentTicketRp _rp) {
            TicketAllotmentLst = this.ParseAllotmentTicketLst(_rp?.wLst);
            __oldTicketAllotmentLst = this.ParseAllotmentTicketLst(_rp?.wLst);
        }

        private ObservableCollection<SetAllotmentTicketResult> ParseAllotmentTicketLst(GetAllotmentTicketResult[] list) {
            var _list = new ObservableCollection<SetAllotmentTicketResult>();
            var _lst = list?.Select(item => new SetAllotmentTicketResult {
                RowID = item.RowID,
                wBookingRid = item.wBookingRid,
                wTicketNo = item.wTicketNo,
                wCounterRid = item.wCounterRid,
                wSvCtrName = item.wSvCtrCode,
                wExpiryDate = item.wExpiryDate,
                wTicketType = item.TicketTypeCode,
                wRouteRid = item.wRouteRid,
                wTicketTypeName = item.wTicketType,
                wRoute = item.wRoute,
                wBookingClassCdName = item.wFerryClass,
                wBookingClassCd = item.wBookingClassCd,
                wAmount = item.wAmount,
                wTicketStatus = item.wTicketStatus,
                wCrtDt = item.wCrtDt,
                wCrtBy = item.wCrtBy,
                wUpdBy = item.wUpdBy,
                wUpdDt = item.wUpdDt,
            });

            _list.AddRange(_lst);

            return _list;
        }

        private async Task<SetAllotmentTicketResult[]> LoadAllotment(GetBookingFerryByBookingRidResult result) {
            var _rp = await Task.Factory.StartNew(() => this.LoadAllotmentTicket(result?.wBookingRid ?? 0));
            return _rp?.wLst?.Select(item => new SetAllotmentTicketResult {
                RowID = item.RowID,
                wBookingRid = item.wBookingRid,
                wTicketStatus = "N",
                wUpdDt = item.wUpdDt,
                wUpdBy = base.UpdateUserRid ?? 0
            }).ToArray();
        }

        private GeteVoucherRp LoadVoucher(long pBookingRid) {
            var _rt = new GeteVoucherRt() {
                pwBookingRid = pBookingRid,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GeteVoucher(_rt);
        }

        private void LoadVoucherCallback(GeteVoucherRp _rp) {
            VoucherLst = this.ParseVocherLst(_rp?.wLst);
            __oldVoucherLst = this.ParseVocherLst(_rp?.wLst);
        }

        private ObservableCollection<SeteVoucherResult> ParseVocherLst(GeteVoucherResult[] list) {
            var _list = new ObservableCollection<SeteVoucherResult>();
            var _lst = list?.Select(item => new SeteVoucherResult {
                RowID = item.RowID,
                wBookingRid = item.wBookingRid,
                wVoucherRid = item.wVoucherRid,
                wVoucherNo = item.wVoucherNo.ToString(),
                wVoucherType = item.wVoucherType,
                wAmount = item.wAmount,
                wServiceCounterName = item.wServiceCounterName,
                wServiceCounterRid = item.wServiceCounterRid,
                wLineGrp = string.IsNullOrWhiteSpace(item.wLineGrp) ? string.Empty : item.wLineGrp,
                wCurrCode = item.wCurrCode,
                wRemark = item.wRemark,
                wTicketType = item.wVoucherType,
                wSeqNo = item.wSeqNo,
                wStatus = item.wStatus,
                wCrtDt = item.wCrtDt,
                wCrtBy = item.wCrtBy,
                wUpdBy = item.wUpdBy,
                wUpdDt = item.wUpdDt
            });

            _list.AddRange(_lst);

            return _list;
        }

        private GetTicketCollectionRp LoadTicketCollection(long pBookingRid) {
            var _rt = new GetTicketCollectionRt() {
                pwBookingRid = pBookingRid,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetTicketCollection(_rt);
        }

        private void LoadTicketCollectionCallback(GetTicketCollectionRp _rp) {
            if (_rp?.wLst?.Length > 0) {
                TicketCollectionResult = _rp.wLst.FirstOrDefault();
                if (!string.IsNullOrWhiteSpace(TicketCollectionResult.wCollDateTime))
                    TicketCollectionResult.wCollDate = TicketCollectionResult.wCollDateTime.TryParse<DateTime>();

                if (!string.IsNullOrWhiteSpace(TicketCollectionResult.wTicCollPoint) && TicketCollectionPointLst?.Count > 0) {
                    SelectedTicCollPoint = TicketCollectionPointLst.FirstOrDefault(item => item.Key == TicketCollectionResult.wTicCollPoint);
                }

                __oldTicketCollectionResult = (GetTicketCollectionResult)RollsMary.Share.Utils.CloneObject(TicketCollectionResult);
            }
        }

        private GetAdditionalExpenseByBookingRidRp LoadAdditionalExpenseDetails(long pBookingRid) {
            var _rt = new GetAdditionalExpenseByBookingRidRt() {
                pBookingRid = pBookingRid,
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetAdditionalExpenseByBookingRid(_rt);
        }

        private async void LoadAdditionalExpenseDetailsCallback(GetAdditionalExpenseByBookingRidRp _addExpRp) {
            if (_addExpRp?.msg == "OK" && _addExpRp.wLst?.Length > 0) {
                var addExpLst = new List<AdditionalExpensesDetails>();
                foreach (var item in _addExpRp.wLst) {
                    var addExp = new AdditionalExpensesDetails();
                    addExp.RowID = item.RowID;
                    addExp.wDebitDate = item.wDebitDate;
                    addExp.wDebitServiceCounter = item.wDebitServiceCounter;
                    addExp.wDebitAccount = item.wDebitAccount;
                    addExp.wDebitClient = item.wDebitClient;
                    addExp.PaymentMethodName = item.PaymentMethodName;
                    addExp.wExpenseTypeName = item.wExpenseTypeName;
                    addExp.wExpenseSubtypeName = item.wExpenseSubtypeName;
                    addExp.wTotalAmt = item.wTotalAmt;
                    addExp.wOrderNo = item.wOrderNo;
                    addExp.wBookingId = item.wBookingRid;
                    addExp.wIsUseBlackCard = item.wIsUseBlackCard;
                    addExp.wCost = item.wCost;
                    addExp.wCrtBy = item.wCrtBy;
                    addExp.wCrtDt = item.wCrtDt;
                    addExp.wCurrcode = item.wCurrcode;
                    addExp.wExpAmt = item.wExpAmt;
                    addExp.wExpenseSubtype = item.wExpenseSubtype;
                    addExp.wExpenseType = item.wExpenseType;
                    addExp.wPaymentMethod = item.wPaymentMethod;
                    addExp.wReceiptNo = item.wReceiptNo;
                    addExp.wBookingStatus = item.wBookingStatus;
                    addExp.wStatusName = item.wStatusName;
                    addExp.wUpdBy = item.wUpdBy;
                    addExp.wUpdDt = item.wUpdDt;
                    addExp.wRemarks = item.wRemark;
                    addExp.wSeqNo = item.wSeqNo;
                    addExp.wAgentCode_Display = item.wDebitAccount;
                    addExp.wCreatedByCName = item.wCreatedByCName;
                    addExp.wUpdByCName = item.wUpdByCName;
                    addExp.wSpaRid = item.wSpaRid <= 0 ? -1 : item.wSpaRid;
                    addExp.wRestaurantRid = item.wRestaurantRid <= 0 ? -1 : item.wRestaurantRid;
                    addExp.wOtherReason = item.wOtherReason ?? string.Empty;
                    addExp.wTravelAgencyRid = item.wTravelAgencyRid <= 0 ? -1 : item.wTravelAgencyRid;

                    if (item.wBookingStatus == "CL" || item.wBookingStatus == "RF") {
                        addExp.wCancelReason = item.wCancelReasonCd;
                        addExp.wCancelDt = item.wCancelDt.GetValueOrDefault(DateTime.MinValue);
                        addExp.wCancelDebitDt = item.wCancelDebitDt.GetValueOrDefault(DateTime.MinValue);
                    }

                    addExp.wGiftReasonCd = item.wGiftReasonCd;
                    addExp.wRefNo = item.wRefNo;
                    addExp.wBookingRefRid = item.wBookingRefRid;
                    addExp.pAdditionalExpensesServiceCounter = await LoadAdditionalExpenseServiceCounterData(item.wBookingRefRid);
                    addExp.wDebitServiceCounter = UcStrCounterAndAccountVM.SelectedDebitStrCounter.Title;
                    addExp.pVoucherList = Utils.GetVoucherLst(await Task.Factory.StartNew(() => this.LoadVoucher(addExp.wBookingRefRid)));

                    addExpLst.Add(addExp);
                }

                UcAdditionalExpensesLstVM.AdditionalExpensesList = addExpLst;
            }

            bool _oldIsInitState = IsInitState;
            IsInitState = true;
            UpdateAdditionalFee();
            ShowAddionalExpInProgressMsg();
            IsInitState = _oldIsInitState;
        }

        private async Task<AdditionalExpenseServiceCounter> LoadAdditionalExpenseServiceCounterData(long pBookingRefRid) {
            var addExpServiceCounter = new AdditionalExpenseServiceCounter();

            if (pBookingRefRid > 0) {
                var _rp = await Task.Factory.StartNew(() => this.LoadBookingData(pBookingRefRid));

                GetBookingResult bookingResult = null;
                if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                    bookingResult = _rp.wLst.FirstOrDefault();
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }

                if (bookingResult != null) {
                    GetAgentAuthList_ByAgentCodeInForPassengerRp _reqAgentRp = null;
                    GetAgentAuthList_ByAgentCodeInForPassengerRp _debitAgentRp = null;
                    GetAgentAuthList_ByAgentCodeInForPassengerRp _reqCustomerRp = null;
                    GetAgentAuthList_ByAgentCodeInForPassengerRp _debitCustomerRp = null;
                    GetMUsr_ByIdRp _mUsrRp = null;

                    await Task.Factory.StartNew(() => {
                        Parallel.Invoke(
                            () => _reqAgentRp = this.LoadAgentAuthData(bookingResult.wReqAgentCodeIn),
                            () => _debitAgentRp = this.LoadAgentAuthData(bookingResult.wDebitAgentCodeIn),
                            () => _reqCustomerRp = bookingResult.wReqCustomerRid <= 0 ? null : this.LoadAgentAuthData(bookingResult.wReqCustomerRid.ToString()),
                            () => _debitCustomerRp = bookingResult.wDebitCustomerRid <= 0 ? null : this.LoadAgentAuthData(bookingResult.wDebitCustomerRid.ToString()),
                            () => _mUsrRp = bookingResult.wReqUserRid <= 0 ? null : __repository.GetMUsr_ById(new GetMUsr_ByIdRt() { pRowId = bookingResult.wReqUserRid, bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp }));
                    });

                    if (_reqAgentRp?.msg == "OK" && _reqAgentRp.wLst?.Length > 0) {
                        addExpServiceCounter.wAgentCode1 = _reqAgentRp.wLst[0].wAgentCode;
                        addExpServiceCounter.wAgentCName1 = _reqAgentRp.wLst[0].ChName;
                    }

                    if (_debitAgentRp?.msg == "OK" && _debitAgentRp.wLst?.Length > 0) {
                        addExpServiceCounter.wAgentCode2 = _debitAgentRp.wLst[0].wAgentCode;
                        addExpServiceCounter.wAgentCName2 = _debitAgentRp.wLst[0].ChName;
                        addExpServiceCounter.wDebitAccountName = _debitAgentRp.wLst[0].wCName;
                    }

                    if (_reqCustomerRp?.msg == "OK" && _reqCustomerRp.wLst?.Length > 0) {
                        addExpServiceCounter.wClientRequestedName = _reqCustomerRp.wLst[0].wCName;
                    }

                    if (_debitCustomerRp?.msg == "OK" && _debitCustomerRp.wLst?.Length > 0) {
                        addExpServiceCounter.wDebitClientAccountName = _debitCustomerRp.wLst[0].wCName;
                    }

                    if (_mUsrRp?.msg == "OK" && _mUsrRp.wLst?.Length > 0) {
                        addExpServiceCounter.wStaffRequestedName = _mUsrRp.wLst[0].wCName;
                    }

                    addExpServiceCounter.wAccountRequested = bookingResult.wReqAgentCodeIn;
                    addExpServiceCounter.wDebitStrCounter = bookingResult.wDebitCounterRid.ToString();

                    addExpServiceCounter.wAssistantBooker = bookingResult.wAsstBooker;
                    addExpServiceCounter.wAssistantBookerPhn = bookingResult.wAssBookerTel;

                    addExpServiceCounter.wDebitAccount = bookingResult.wDebitAgentCodeIn;
                    addExpServiceCounter.wClientRequested = bookingResult.wReqCustomerRid.ToString();
                    addExpServiceCounter.wDebitClientAccount = bookingResult.wDebitCustomerRid.ToString();
                    addExpServiceCounter.wDepartmentRequested = bookingResult.wReqDepartment;
                    addExpServiceCounter.wReqStrCounter = bookingResult.wReqCounterRid.ToString();
                    addExpServiceCounter.wStaffRequested = bookingResult.wReqUserRid.ToString();
                    addExpServiceCounter.wDebitDate = DateTime.Now.Date;
                    addExpServiceCounter.wEventCodeRid = bookingResult.wEventCodeRid;
                    addExpServiceCounter.wTravePkgRid = bookingResult.wTravePkgRid;
                    addExpServiceCounter.wDeptFollwedCd = bookingResult.wDeptFollwedCd;
                    addExpServiceCounter.wStaffTelephone = bookingResult.wStaffTelephone;
                    addExpServiceCounter.wStaffFollwedRid = bookingResult.wStaffFollwedRid;
                    addExpServiceCounter.wOwnerAuthTelephone = bookingResult.wOwnerAuthTelephone;
                    addExpServiceCounter.wAsstBookerEmail = bookingResult.wAsstBookerEmail;
                }
            }

            return addExpServiceCounter;
        }

        private GetPassengerDetailsByBookingIdRp LoadPassengerData(long pBookingRId) {
            var _rt = new GetPassengerDetailsByBookingIdRt() {
                pwType = "FERRY",
                pBookingRid = pBookingRId,
                pwLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRId <= 0 ? null : __repository.GetPassengerDetailsId(_rt);
        }

        private void LoadPassengerDataCallback(GetPassengerDetailsByBookingIdRp _rp) {
            var _oldIsInitState = IsInitState;
            IsInitState = true;

            if (_rp?.wLst?.Length > 0) {
                _rp.wLst.Foreach(item => item.wPersonRole = SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType == "PERSON_ROLE" && x.wCode == item.wPersonRole.Trim())?.wTitle);

                this.__setPassengerLst = new List<SetPassengerDetailsResult>();
                foreach (var item in _rp.wLst) {
                    var _passenger = new SetPassengerDetailsResult {
                        RowID = item.RowID,
                        wBookingRid = item.wBookingRid,
                        wCheckInServiceBookingRid = item.wCheckInServiceBookingRid,
                        wAirTicketGroupBookingRid = item.wAirTicketGroupBookingRid,
                        wAirTicketBookingRid = item.wAirTicketBookingRid,
                        wClientTicketNo = item.wClientTicketNo,
                        wAirlineId = item.wAirlineId,
                        wDepartFlightNo = item.wDepartFlightNo,
                        wTakeOffDt = item.wTakeOffDt,
                        wDestination = item.wDestination,
                        wPrivatePlaneBookingId = item.wPrivatePlaneBookingId,
                        wClientBookingId = item.wClientBookingId,
                        wRequesterAcc = item.wRequesterAcc,
                        wPersonRid = item.wPersonRid,
                        wPersonTravelDocRid = item.wPersonTravelDocRid,
                        wRemark = item.wRemark,
                        wStatus = item.wStatus,
                        wCrtBy = item.wCrtBy,
                        wCrtDt = item.wCrtDt,
                        wUpdDt = item.wUpdDt,
                        wUpdBy = item.wUpdBy,
                        wType = item.wType,
                        wIsValidDateLessThanSixMnth = item.wIsValidDateLessThanSixMnth,
                        wIsWaiting = 'N',
                        wOtherReason = item.wOtherReason == null ? string.Empty : item.wOtherReason,
                        wRefRid = item.wRefRid,
                        wPassengerSeqNo = item.wPassengerSeqNo,
                        wPassengerBookingStatus = item.wPassengerBookingStatus,
                        wRouteRid = -1,
                        wOrderNo = string.Empty
                    };

                    this.__setPassengerLst.Add(_passenger);
                }

                this.PassengerLst = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>(_rp.wLst);
                this.__oldPassengerLst = this.PassengerLst.Select(x => {
                    var item = new GetPassengerDetailsByBookingId_BookingResult();
                    RollsMary.Share.Utils.CopyClassProperties(x, ref item);
                    return item;
                }).ToList();
            }

            IsInitState = _oldIsInitState;
        }
        #endregion

        private GetAgentAuthList_ByAgentCodeInForPassengerRp LoadAgentAuthData(string pAgentCodeIn) {
            var _rt = new GetAgentAuthList_ByAgentCodeInForPassengerRt() {
                pAgentCodeIn = pAgentCodeIn,
                pwType = string.Empty,
                pwStatus = 'A',
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return string.IsNullOrWhiteSpace(pAgentCodeIn) ? null : __repository.GetAgentAuthList_ByAgentCodeInForPassenger(_rt);
        }

        private async void LoadAgentData(string pAgentCodeIn, UcPassengerInfoModel pPassenger) {
            try {
                var _rp = await Task.Factory.StartNew(() => this.LoadAgentAuthData(pAgentCodeIn));
                if (_rp.msg == "OK" && _rp.wLst?.Length > 0) {
                    pPassenger.ReqAgentCodeIn = _rp.wLst[0].wAgentCodeIn.TryParse<long>();
                    pPassenger.ReqAgentCode = _rp.wLst[0].wAgentCode;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private async void UpdateCost() {
            if (__update && (this.RouteRID == 0 || this.TicketType == null || string.IsNullOrEmpty(this.TicketType) || string.IsNullOrEmpty(this.FerryClassCd)) && (string.IsNullOrEmpty(this.TicketType) || TicketType != "CT")) {

            } else {
                try {
                    this.IsBusy = true;

                    var _rt = new GetUpdateFerryHelicopterTicketsCostRt() {
                        pTicketType = this.TicketType,
                        pClassCd = TicketType == "CT" ? "" : this.FerryClassCd,//由于粤通船票 的舱等可填可不填 需要所以需要全部查出来 再在下面过滤
                        bPageNum = 1,
                        bPageSize = int.MaxValue,
                        bLangCd = LoginInfo.wUsrSysLang,
                        bIp = LoginInfo.wCurrentIp
                    };
                    var _rp = await Task.Factory.StartNew(() => __repository.GetUpdateFerryHelicopterTicketsCost(_rt));
                    GetUpdateFerryHelicopterTicketsCostResult result = null;
                    //Filter by route id;
                    if (BookingFerryResult.wDepartDt != null && _rp.wLst != null && _rp.wLst.Count() > 0) {
                        List<GetUpdateFerryHelicopterTicketsCostResult> tmpResult = null; //_u.wLst.ToList().FindAll(obj => ((DateTime)BookingFerryResultData.wDepartDt).Date >= obj.wStartDate && ((DateTime)BookingFerryResultData.wDepartDt).Date <= obj.wEndDate.AddDays(1) && (obj.wRouteID == this.RouteRID || this.TicketType == "SC" || this.TicketType == "L") && obj.wStatus != 'T');
                        if (TicketType != "CT") {
                            tmpResult = _rp.wLst.ToList().FindAll(obj => ((DateTime)BookingFerryResult.wDepartDt).Date >= obj.wStartDate && ((DateTime)BookingFerryResult.wDepartDt).Date <= obj.wEndDate.AddDays(1) && (obj.wRouteID == this.RouteRID || this.TicketType == "SC" || this.TicketType == "L") && obj.wStatus != 'T');
                        } else {
                            if (this.RouteRID > 0 && !string.IsNullOrEmpty(this.FerryClassCd)) {
                                tmpResult = _rp.wLst.ToList().FindAll(obj => ((DateTime)BookingFerryResult.wDepartDt).Date >= obj.wStartDate && ((DateTime)BookingFerryResult.wDepartDt).Date <= obj.wEndDate.AddDays(1) && obj.wRouteID == this.RouteRID && obj.wFerryClass == this.FerryClassCd && obj.wStatus != 'T');
                                if (tmpResult == null || tmpResult.Count <= 0)
                                    tmpResult = _rp.wLst.ToList().FindAll(obj => ((DateTime)BookingFerryResult.wDepartDt).Date >= obj.wStartDate && ((DateTime)BookingFerryResult.wDepartDt).Date <= obj.wEndDate.AddDays(1) && obj.wRouteID == this.RouteRID && obj.wFerryClass == "" && obj.wStatus != 'T');
                                if (tmpResult == null || tmpResult.Count <= 0)
                                    tmpResult = _rp.wLst.ToList().FindAll(obj => ((DateTime)BookingFerryResult.wDepartDt).Date >= obj.wStartDate && ((DateTime)BookingFerryResult.wDepartDt).Date <= obj.wEndDate.AddDays(1) && obj.wFerryClass == this.FerryClassCd && obj.wRouteID == 0 && obj.wStatus != 'T');
                                if (tmpResult == null || tmpResult.Count <= 0)
                                    tmpResult = _rp.wLst.ToList().FindAll(obj => ((DateTime)BookingFerryResult.wDepartDt).Date >= obj.wStartDate && ((DateTime)BookingFerryResult.wDepartDt).Date <= obj.wEndDate.AddDays(1) && obj.wRouteID == 0 && obj.wFerryClass == "" && obj.wStatus != 'T');
                            } else if (this.RouteRID <= 0 && !string.IsNullOrEmpty(this.FerryClassCd)) {
                                tmpResult = _rp.wLst.ToList().FindAll(obj => ((DateTime)BookingFerryResult.wDepartDt).Date >= obj.wStartDate && ((DateTime)BookingFerryResult.wDepartDt).Date <= obj.wEndDate.AddDays(1) && obj.wRouteID <= 0 && obj.wFerryClass == this.FerryClassCd && obj.wStatus != 'T');
                                if (tmpResult == null || tmpResult.Count <= 0)
                                    tmpResult = _rp.wLst.ToList().FindAll(obj => ((DateTime)BookingFerryResult.wDepartDt).Date >= obj.wStartDate && ((DateTime)BookingFerryResult.wDepartDt).Date <= obj.wEndDate.AddDays(1) && obj.wFerryClass == this.FerryClassCd && obj.wStatus != 'T');
                                if (tmpResult == null || tmpResult.Count <= 0)
                                    tmpResult = _rp.wLst.ToList().FindAll(obj => ((DateTime)BookingFerryResult.wDepartDt).Date >= obj.wStartDate && ((DateTime)BookingFerryResult.wDepartDt).Date <= obj.wEndDate.AddDays(1) && obj.wRouteID == 0 && obj.wFerryClass == "" && obj.wStatus != 'T');
                            } else if (this.RouteRID > 0 && string.IsNullOrEmpty(this.FerryClassCd)) {
                                tmpResult = _rp.wLst.ToList().FindAll(obj => ((DateTime)BookingFerryResult.wDepartDt).Date >= obj.wStartDate && ((DateTime)BookingFerryResult.wDepartDt).Date <= obj.wEndDate.AddDays(1) && obj.wRouteID == this.RouteRID && obj.wFerryClass == "" && obj.wStatus != 'T');
                                if (tmpResult == null || tmpResult.Count <= 0)
                                    tmpResult = _rp.wLst.ToList().FindAll(obj => ((DateTime)BookingFerryResult.wDepartDt).Date >= obj.wStartDate && ((DateTime)BookingFerryResult.wDepartDt).Date <= obj.wEndDate.AddDays(1) && obj.wRouteID == this.RouteRID && obj.wStatus != 'T');
                                if (tmpResult == null || tmpResult.Count <= 0)
                                    tmpResult = _rp.wLst.ToList().FindAll(obj => ((DateTime)BookingFerryResult.wDepartDt).Date >= obj.wStartDate && ((DateTime)BookingFerryResult.wDepartDt).Date <= obj.wEndDate.AddDays(1) && obj.wRouteID <= 0 && obj.wFerryClass == "" && obj.wStatus != 'T');
                            } else {
                                tmpResult = _rp.wLst.ToList().FindAll(obj => ((DateTime)BookingFerryResult.wDepartDt).Date >= obj.wStartDate && ((DateTime)BookingFerryResult.wDepartDt).Date <= obj.wEndDate.AddDays(1) && obj.wRouteID <= 0 && obj.wFerryClass == "" && obj.wStatus != 'T');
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
                    if (BookingFerryResult != null && (BookingFerryResult.wBookingStatus == "P" || BookingFerryResult.wBookingStatus == null))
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
        }

        private async void UpdateCostforTickettype5() {
            if (__update && (this.UnitPrice == null || string.IsNullOrEmpty(this.TicketType))) {

            } else {
                try {
                    this.IsBusy = true;

                    var _rt = new GetUpdateFerryHelicopterTicketsCostRt() {
                        pTicketType = this.TicketType,
                        pClassCd = "",
                        bPageNum = 1,
                        bPageSize = int.MaxValue,
                        bLangCd = LoginInfo.wUsrSysLang,
                        bIp = LoginInfo.wCurrentIp
                    };
                    var _rp = await __repository.GetUpdateFerryHelicopterTicketsCostAsync(_rt);
                    GetUpdateFerryHelicopterTicketsCostResult result = null;
                    //Filter by route id;
                    if (BookingFerryResult.wDepartDt != null && _rp.wLst?.Length > 0) {
                        List<GetUpdateFerryHelicopterTicketsCostResult> tmpResult = _rp.wLst.ToList().FindAll(obj => BookingFerryResult.wDepartDt.Value >= obj.wStartDate && BookingFerryResult.wDepartDt.Value <= obj.wEndDate.AddDays(1) && obj.wTicType == "CO" && obj.wTicType == this.TicketType && obj.wPrice == this.UnitPrice && obj.wStatus != 'T');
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
        }

        private async void UpdateUnitPrice() {
            //粤通船票 没有票单价设定 所以不需要update
            if (this.RouteRID == 0 || this.TicketType == null || string.IsNullOrEmpty(this.TicketType) || string.IsNullOrEmpty(this.FerryClassCd) || this.TicketType == "CT") {

            } else {

                try {
                    this.IsBusy = true;

                    if (__update && (BookingFerryResult != null && (BookingFerryResult.wBookingStatus == "P" || BookingFerryResult.wBookingStatus == null))) {
                        var _rt = new GetTicketPricingRt() {
                            pStatus = 'A',
                            pVehicleType = "FERRY",
                            pTicketType = this.TicketType,
                            pRouteId = this.RouteRID,
                            pClassCd = this.FerryClassCd,
                            bPageNum = 1,
                            bPageSize = int.MaxValue,
                            pLangCd = LoginInfo.wUsrSysLang,
                            bIp = LoginInfo.wCurrentIp
                        };
                        var _rp = await __repository.GetTicketPricingAsync(_rt);
                        GetTicketPricingResult result = null;
                        if (BookingFerryResult.wDepartDt != null) {
                            //Check any special period record is exist for in provided date time range
                            result = _rp.wLst.FirstOrDefault(obj => ((DateTime)BookingFerryResult.wDepartDt.Value).Date >= obj.wStartDt && ((DateTime)BookingFerryResult.wDepartDt).Date <= obj.wEndDt && obj.wIsSpecialPeriod == 'Y');
                            if (result == null) { //No Special Period record is exist for this particuler date, then get whichever last updated normal period record exist
                                result = _rp.wLst.OrderByDescending(obj => obj.wUpdDt).FirstOrDefault(obj => ((DateTime)BookingFerryResult.wDepartDt).Date >= obj.wStartDt && obj.wIsSpecialPeriod != 'Y');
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
        }
        #endregion ASYNC CALLS

        #region PRIVATE FUNCTIONS

        #region Update Booking Detail And Copy Old value To Cache
        private async Task UpdateBookingData(GetBookingResult pBookingResult) {
            if (pBookingResult != null) {
                UcStrCounterAndAccountVM.IsEditMode = true;
                UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = "Y";
                UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = "Y";
                await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(
                    pBookingResult.wDebitCounterRid,
                    pBookingResult.wReqCounterRid,
                    pBookingResult.wReqAgentCodeIn,
                    pBookingResult.wDebitAgentCodeIn,
                    pBookingResult.wAsstBooker,
                    pBookingResult.wAssBookerTel,
                    pBookingResult.wReqCustomerRid,
                    pBookingResult.wReqDepartment,
                    pBookingResult.wReqUserRid,
                    pBookingResult.wDebitCustomerRid,
                    pBookingResult.wApprovalAgentCodeIn,
                    pBookingResult.wAsstBookerEmail,
                    pBookingResult.wDeptFollwedCd,
                    pBookingResult.wStaffFollwedRid,
                    pBookingResult.wStaffTelephone,
                    pBookingResult.wOwnerAuthTelephone,
                    pBookingResult.wDepositAmt,
                    pBookingResult.wDepositDebitDt);
                UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = string.Empty;
                UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = string.Empty;

                UcDebitDateVM.wDebitDate = pBookingResult.wDebitDt;
                UcDebitDateVM.wExpenseDateTime = pBookingResult.wExpDateTime.TryParse<DateTime>(pBookingResult.wExpDt);
                UcDebitDateVM.wCancelDate = pBookingResult.wCancelDt;
                UcDebitDateVM.wCancelDebitDate = pBookingResult.wCancelDebitDt;
                UcDebitDateVM.wCancelReason = pBookingResult.wCancelReasonCd;
                UcDebitDateVM.wOtherReason = pBookingResult.wOtherReason;

                UcTravelPackageVM.wTravePkgRid = pBookingResult.wTravePkgRid.ToString();
                UcTravelPackageVM.IsUseTravelPackage = pBookingResult.wUseTravelPkg == 'Y' ? true : false;
                UcTravelPackageVM.wEventCodeRid = pBookingResult.wEventCodeRid;
                if (UcTravelPackageVM?.EventCodeLst?.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0)
                    UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.FirstOrDefault(x => x.Key == UcTravelPackageVM.wEventCodeRid.ToString());

                KeepOldBookingResult();
            }
        }

        private async Task UpdateBookingResultByCopyData(GetBookingResult result) {
            if (result != null) {
                UcStrCounterAndAccountVM.IsEditMode = true;
                await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(
                    result.wDebitCounterRid,
                    result.wReqCounterRid,
                    result.wReqAgentCodeIn,
                    result.wDebitAgentCodeIn,
                    result.wAsstBooker,
                    result.wAssBookerTel,
                    result.wReqCustomerRid,
                    result.wReqDepartment,
                    result.wReqUserRid,
                    result.wDebitCustomerRid,
                    result.wApprovalAgentCodeIn,
                    result.wAsstBookerEmail,
                    result.wDeptFollwedCd,
                    result.wStaffFollwedRid,
                    result.wStaffTelephone,
                    result.wOwnerAuthTelephone,
                    result.wDepositAmt
                );
            }
        }

        private async Task UpdateBookingDataByTravelPkg(ActionBookingTravelPackageRt pTravelPkg) {
            if (pTravelPkg?.pBookingResult != null) {
                var pBookingResult = pTravelPkg.pBookingResult;

                UcStrCounterAndAccountVM.IsEditMode = true;
                await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(
                    pBookingResult.wDebitCounterRid,
                    pBookingResult.wReqCounterRid,
                    pBookingResult.wReqAgentCodeIn,
                    pBookingResult.wDebitAgentCodeIn,
                    pBookingResult.wAsstBooker,
                    pBookingResult.wAssBookerTel,
                    pBookingResult.wReqCustomerRid,
                    pBookingResult.wReqDepartment,
                    pBookingResult.wReqUserRid,
                    pBookingResult.wDebitCustomerRid,
                    pBookingResult.wApprovalAgentCodeIn,
                    pBookingResult.wAsstBookerEmail,
                    pBookingResult.wDeptFollwedCd,
                    pBookingResult.wStaffFollwedRid,
                    pBookingResult.wStaffTelephone,
                    pBookingResult.wOwnerAuthTelephone);

                UcDebitDateVM.wDebitDate = pBookingResult.wDebitDt;
                UcDebitDateVM.wExpenseDateTime = pBookingResult.wExpDt;
                UcDebitDateVM.wCancelDate = pBookingResult.wCancelDt;
                UcDebitDateVM.wCancelDebitDate = pBookingResult.wCancelDebitDt;
                UcDebitDateVM.wCancelReason = pBookingResult.wCancelReasonCd;
                UcDebitDateVM.wOtherReason = pBookingResult.wOtherReason;

                KeepOldBookingResult();
            }
        }

        private void UpdateTicketCollectionByCopyData(SetTicketCollectionResult pTicketCollectionResult) {
            TicketCollectionResult.wCollRemark = pTicketCollectionResult.wCollRemark;
            TicketCollectionResult.wTicCollPoint = pTicketCollectionResult.wTicCollPoint;
            if (!string.IsNullOrEmpty(TicketCollectionResult.wTicCollPoint) && TicketCollectionPointLst?.Count > 0)
                SelectedTicCollPoint = TicketCollectionPointLst.FirstOrDefault(x => x.Key == TicketCollectionResult.wTicCollPoint);
        }

        private void UpdatePassengerStatus(string pBookingStatus) {
            if (string.IsNullOrWhiteSpace(pBookingStatus))
                pBookingStatus = "P";

            var passengerBookingStatus = new[] { "CL", "UQ", "RF" }.Contains(pBookingStatus) ? "CL" : pBookingStatus;
            this.PassengerLst?.Where(item => item.wStatus == "A" && item.wPassengerBookingStatus != "DL")?.Foreach(item => item.wPassengerBookingStatus = passengerBookingStatus);
            this.__setPassengerLst?.Where(item => item.wStatus == "A" && item.wPassengerBookingStatus != "DL")?.Foreach(item => item.wPassengerBookingStatus = passengerBookingStatus);
        }

        private void KeepOldBookingResult() {
            UcStrCounterAndAccountVM.SetOldObject();
            __oldBookingResult = (GetBookingResult)RollsMary.Share.Utils.CloneObject(BookingResult);
            __oldBookingResult.wTravePkgRid = UcTravelPackageVM.IsUseTravelPackage ? UcTravelPackageVM.wTravePkgRid.TryParse<long>(-1) : -1;
        }

        private void KeepOldBookingFerryResult() {
            __oldBookingFerryResult = (GetBookingFerryByBookingRidResult)RollsMary.Share.Utils.CloneObject(BookingFerryResult);
            __oldBookingFerryResult.wClassCd = FerryClassCd;
            __oldBookingFerryResult.wCurrCode = BookingFerryResult.wCurrCode;
            __oldBookingFerryResult.wExpAmt = BookingFerryResult.wExpAmt;
            __oldBookingFerryResult.wOrderNo = BookingFerryResult.wOrderNo;
            __oldBookingFerryResult.wPaymentMethod = PaymentMethod;
            __oldBookingFerryResult.wQuantity = Quantity.GetValueOrDefault(0);
            __oldBookingFerryResult.wReceiptNo = BookingFerryResult.wReceiptNo;
            __oldBookingFerryResult.wRemark = BookingFerryResult.wRemark;
            __oldBookingFerryResult.wRouteRid = RouteRID;
            __oldBookingFerryResult.wSeqNo = BookingFerryResult.wSeqNo;
            __oldBookingFerryResult.wBookingStatus = BookingFerryResult.wBookingStatus;
            __oldBookingFerryResult.wTicketType = TicketType;
            __oldBookingFerryResult.wTotalAmt = TotalAmount.GetValueOrDefault(0);
            __oldBookingFerryResult.wUnitAmt = UnitPrice.GetValueOrDefault(0);
            __oldBookingFerryResult.wCost = Cost;
            __oldBookingFerryResult.wUseBlackCard = BookingFerryResult.wUseBlackCard;
            __oldBookingFerryResult.wWaived = BookingFerryResult.wWaived;
        }
        #endregion

        #region Save Action
        private async void SaveBookingResult() {
            try {
                this.IsBusy = true;

                if (string.IsNullOrWhiteSpace(BookingFerryResult.wBookingStatus))
                    BookingFerryResult.wBookingStatus = "P";

                //获取扣數櫃台的貨幣
                BookingFerryResult.wCurrCode = this.GetDebitCounterCurrrCode(BookingResult.wDebitCounterRid);

                var _rt = new ActionBookingFerryRt { bIp = LoginInfo.wCurrentIp };
                _rt.pBookingResult = this.SetBookingResult(BookingFerryResult.wBookingStatus);
                _rt.pBookingFerryResult = this.SetBookingFerryResult();
                _rt.pTicketCollectionResult = this.SetTicketCollectionResult(BookingResult.RowID);

                if (TicketAllotmentLst?.Count > 0) {
                    if (new[] { "CL", "UQ", "RF" }.Contains(_rt.pBookingFerryResult.wBookingStatus.ToUpper()))
                        TicketAllotmentLst.Foreach(item => item.wTicketStatus = "N");

                    //此处要更新经手人，否则会出现没有经手人的问题
                    _rt.pAllotmentTicketResult = TicketAllotmentLst.Foreach(item => {
                        item.wUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
                        item.wUpdDt = RollsMary.Share.Utils.Now;
                    }).ToArray();
                }


                this.UpdatePassengerStatus(_rt.pBookingFerryResult.wBookingStatus);
                _rt.pPassengerDetailsResult = this.__setPassengerLst?.ToArray();
                _rt.pSetPassengerTravelDocResult = this.__setPassengerTravelDocLst?.ToArray();

                VoucherLst.AddRange(RemoveVoucherLst);
                if (new[] { "CL", "UQ", "RF" }.Contains(_rt.pBookingFerryResult.wBookingStatus)) {
                    VoucherLst.Foreach(item => item.wStatus = "T");
                }
                _rt.pVoucherResult = VoucherLst?.ToArray();

                //datime 转string 转到WCF 解决时区
                _rt.pBookingResult.wCancelDate = _rt.pBookingResult.wCancelDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                _rt.pBookingResult.wDepositDebitDate = _rt.pBookingResult.wDepositDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                _rt.pBookingResult.wCancelDebitDate = _rt.pBookingResult.wCancelDebitDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                _rt.pBookingResult.wDebitDate = _rt.pBookingResult.wDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                _rt.pBookingResult.wExpDateTime = _rt.pBookingResult.wExpDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                _rt.pBookingFerryResult.wDepartDtStr = _rt.pBookingFerryResult.wDepartDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                _rt.pTicketCollectionResult.wCollDateTime = _rt.pTicketCollectionResult.wCollDate?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);

                this.SetDefualtValue(_rt);
                //Additional Expenses
                _rt.pAdditionalExpenses = SetAdditionalExpensesLst();
                _rt.bActionType = ParamIn.bActionType.ToString()[0];
                _rt.bNonceToken = __nonceGuid;
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bIp = LoginInfo.wCurrentIp;

                var _rp = await Task.Factory.StartNew(() => __repository.ActionBookingFerry(_rt, ParamIn.bActionType));
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Details", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    long pBookingRid = _rp.wBookingId;

                    if (pBookingRid > 0) {//For Insert case need to update the bookingid values, while updating it is not required
                        IsInitState = true;

                        BookingStatus = _rt.pBookingFerryResult.wBookingStatus;
                        BookingResult.RowID = pBookingRid;
                        BookingFerryResult.wBookingRid = pBookingRid;
                        TicketCollectionResult.wBookingRid = pBookingRid;

                        await this.LoadData(pBookingRid);

                        if (BookingResult != null) {
                            if (ParamIn.bActionType == ActionType.INSERT)
                                BookingFerryResult.wRefNo = BookingResult.wRefNo;

                            await UpdateBookingData(this.BookingResult);
                            PaymentMethod = _rt.pBookingFerryResult.wPaymentMethod;
                        }

                        RemoveVoucherLst?.Clear();

                        IsVisAddMode = Visibility.Visible;
                        TaskSheetLstRt.pRelatedRid = pBookingRid;
                        TaskSheetLstRt.pRelatedType = "eBooking";

                        //Related Booking
                        GetDocumentByRefTableRt.pRefRID = pBookingRid;
                        GetDocumentByRefTableRt.pRefTable = "eBooking";

                        #region Booking Related Expenses Transaction
                        UcBookingRelatedExpTranVM.BookingRid = pBookingRid;
                        UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                        UcBookingRelatedExpTranVM.Status = 'A';
                        UcBookingRelatedExpTranVM.LoadData();
                        #endregion

                        UcCashTransferVM.BookingRid = pBookingRid;
                        await UcCashTransferVM.LoadData();

                        KeepOldBookingFerryResult();
                        PreCheckUpdateActionBar();

                        ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);

                        if (ParamIn.bActionType == ActionType.INSERT)
                            ParamIn.bActionType = ActionType.UPDATE;

                        this.IsInitState = false;
                        this.IsDirty = false;

                        // Send SMS
                        //----------------------------------------------------------
                        if (__originalBookingStatus != BookingFerryResult.wBookingStatus &&
                             TicketCollectionResult.wIsCollected != "true" &&
                             (BookingFerryResult.wBookingStatus == "C" || BookingFerryResult.wBookingStatus == "RF")) {
                            string _smsTemplateType = "";
                            if (BookingFerryResult.wBookingStatus == "C") {
                                _smsTemplateType = SMSTemplateType.SMS_CRM_FERRYBOOKING;
                            } else if (BookingFerryResult.wBookingStatus == "RF") {
                                _smsTemplateType = SMSTemplateType.SMS_CRM_FERRYBOOKING_CANCEL;
                            }

                            try {
                                CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                                    bPageActionType = _smsTemplateType,
                                    bRowID = pBookingRid,
                                    bRefNo = "SMS_CRM_FERRYBOOKING",
                                    bGuid = __nonceGuid
                                }, true);

                                __originalBookingStatus = BookingFerryResult.wBookingStatus;
                            } catch (Exception ex) {
                                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), ex.Message));
                            }
                            //------------------------------------
                        }
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Details", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private SetBookingResult SetBookingResult(string pBookingStatus) {
            pBookingStatus = pBookingStatus?.ToUpper() ?? "P";

            var _bookingResult = new SetBookingResult() {
                RowID = BookingResult.RowID,
                wBookingType = BookingResult.wBookingType,
                wRefNo = BookingResult.wRefNo,
                wGUID = Guid.NewGuid(),
                wReqCounterRid = BookingResult.wReqCounterRid,
                wDebitCounterRid = BookingResult.wDebitCounterRid,
                wReqAgentCodeIn = BookingResult.wReqAgentCodeIn,
                wDebitAgentCodeIn = BookingResult.wDebitAgentCodeIn,
                wReqCustomerRid = BookingResult.wReqCustomerRid,
                wDebitCustomerRid = BookingResult.wDebitCustomerRid,
                wReqDepartment = BookingResult.wReqDepartment,
                wReqUserRid = BookingResult.wReqUserRid,
                wAsstBooker = BookingResult.wAsstBooker,
                wAssBookerTel = BookingResult.wAssBookerTel,
                wApprovalAgentCodeIn = BookingResult.wApprovalAgentCodeIn,
                wDebitDt = (DateTime)UcDebitDateVM.wDebitDate,
                wExpDt = (DateTime)UcDebitDateVM.wExpenseDateTime,
                wCrtBy = BookingResult.RowID > 0 ? BookingResult.wCrtBy : (base.UpdateUserRid ?? 0),
                wCrtDt = BookingResult.RowID > 0 ? BookingResult.wCrtDt : RollsMary.Share.Utils.Now,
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
                wDepositAmt = BookingResult.wDepositAmt,
                wDepositDebitDt = BookingResult.wDepositDebitDt ?? DateTime.Today,
                wGiftReasonCd = BookingResult.wGiftReasonCd ?? "",
                wBookingStatus = BookingFerryResult.wBookingStatus,
                wCancelBy = BookingResult.wCancelBy,
                wCancelDebitDt = BookingResult.wCancelDebitDt,
                wCancelDt = BookingResult.wCancelDt,
                wCancelReasonCd = string.Empty,
                wOtherReason = string.Empty,
            };

            if (new[] { "CL", "UQ", "RF" }.Contains(pBookingStatus)) {
                _bookingResult.wCancelBy = base.UpdateUserRid.GetValueOrDefault(0);
                _bookingResult.wCancelDt = UcDebitDateVM.wCancelDate;
                _bookingResult.wCancelDebitDt = UcDebitDateVM.wCancelDebitDate;

                _bookingResult.wOtherReason = UcDebitDateVM.wOtherReason ?? string.Empty;
                _bookingResult.wCancelReasonCd = new[] { "CL", "RF" }.Contains(pBookingStatus) ? UcDebitDateVM.wCancelReason : string.Empty;
            }

            return _bookingResult;
        }

        private SetBookingResult SetBookingResult(GetBookingFerryByBookingRidResult result) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRid,
                wCancelBy = base.UpdateUserRid ?? 0,
                wUpdBy = base.UpdateUserRid ?? 0
            };
        }

        private GetBookingFerryResult SetBookingFerryResult() {
            return new GetBookingFerryResult {
                RowID = BookingFerryResult.RowID,
                wBookingRid = BookingFerryResult.wBookingRid,
                wTicketId = BookingFerryResult.wTicketId,
                wClassCd = FerryClassCd,
                wTicketType = TicketType,
                wPaymentMethod = PaymentMethod,
                wRouteRid = RouteRID,
                wDepartDt = BookingFerryResult.wDepartDt.Value,
                wCurrCode = BookingFerryResult.wCurrCode,
                wExpAmt = BookingFerryResult.wExpAmt,
                wQuantity = Quantity.HasValue ? Quantity.Value : 0,
                wTotalAmt = TotalAmount.HasValue ? TotalAmount.Value : 0,
                wCost = Cost,
                wRemark = BookingFerryResult.wRemark ?? string.Empty,
                wCrtBy = BookingFerryResult.RowID > 0 ? BookingFerryResult.wCrtBy : (base.UpdateUserRid ?? 0),
                wCrtDt = BookingFerryResult.RowID > 0 ? BookingFerryResult.wCrtDt : RollsMary.Share.Utils.Now,
                wUpdBy = base.UpdateUserRid ?? 0,
                wUpdDt = RollsMary.Share.Utils.Now,
                wOrderNo = BookingFerryResult.wOrderNo,
                wReceiptNo = BookingFerryResult.wReceiptNo ?? string.Empty,
                wUnitAmt = UnitPrice.GetValueOrDefault(0),
                wStatus = 'A',
                wSeqNo = BookingFerryResult.wSeqNo,
                wBookingStatus = string.IsNullOrWhiteSpace(BookingFerryResult.wBookingStatus) ? "P" : BookingFerryResult.wBookingStatus,
                wUnqualifiedRid = BookingFerryResult.wUnqualifiedRid,
                wUseBlackCard = BookingFerryResult.wUseBlackCard != 'Y' ? 'N' : 'Y',
                wWaived = BookingFerryResult.wWaived != 'Y' ? 'N' : 'Y',
                wTravelAgencyRid = BookingFerryResult.wTravelAgencyRid,
                wOldBookingStatus = this.__oldBookingStatus // 返回此值用来判断订单是否被其他用户做了状态转换操作（确认消费等）
            };
        }

        private GetBookingFerryResult SetBookingFerryResult(GetBookingFerryByBookingRidResult result) {
            return result == null ? null : new GetBookingFerryResult {
                RowID = result.RowID,
                wBookingRid = result.wBookingRid,
                wBookingStatus = string.Compare(result.wBookingStatus, "C", true) == 0 ? "RF" : "CL",
                wOldBookingStatus = result.wBookingStatus, // 此值不能为空
                wStatus = 'T',
                wWaived = 'N',
                wUseBlackCard = 'N',
                wUpdBy = base.UpdateUserRid ?? 0
            };
        }

        private AdditionalExpensesResult[] SetAdditionalExpensesLst() {
            var addExpLst = new List<AdditionalExpensesResult>();

            if (UcAdditionalExpensesLstVM?.AdditionalExpensesList?.Count > 0) {
                foreach (var item in UcAdditionalExpensesLstVM.AdditionalExpensesList) {
                    var addExp = new AdditionalExpensesResult();
                    addExp.SetAdditionalExpenses = new SetAdditionalExpensesResult();
                    addExp.SetAdditionalExpenses.RowID = item.RowID;
                    addExp.SetAdditionalExpenses.PaymentMethodName = item.PaymentMethodName;
                    addExp.SetAdditionalExpenses.wBookingRid = BookingFerryResult.wBookingRid;
                    addExp.SetAdditionalExpenses.wBookingRefRid = item.wBookingRefRid;
                    addExp.SetAdditionalExpenses.wCost = item.wCost;
                    addExp.SetAdditionalExpenses.wCrtBy = item.wCrtBy;
                    addExp.SetAdditionalExpenses.wCrtDt = item.wCrtDt;
                    addExp.SetAdditionalExpenses.wCurrcode = item.wCurrcode;
                    addExp.SetAdditionalExpenses.wExpAmt = item.wExpAmt;
                    addExp.SetAdditionalExpenses.wExpenseSubtype = item.wExpenseSubtype;
                    addExp.SetAdditionalExpenses.wExpenseSubtypeName = item.wExpenseSubtypeName;
                    addExp.SetAdditionalExpenses.wExpenseType = item.wExpenseType;
                    addExp.SetAdditionalExpenses.wExpenseTypeName = item.wExpenseTypeName;
                    addExp.SetAdditionalExpenses.wIsUseBlackCard = item.wIsUseBlackCard;
                    addExp.SetAdditionalExpenses.wOrderNo = item.wOrderNo;
                    addExp.SetAdditionalExpenses.wPaymentMethod = item.wPaymentMethod;
                    addExp.SetAdditionalExpenses.wReceiptNo = item.wReceiptNo;
                    addExp.SetAdditionalExpenses.wRemark = item.wRemarks;
                    addExp.SetAdditionalExpenses.wSeqNo = item.wSeqNo;
                    addExp.SetAdditionalExpenses.wBookingStatus = item.wBookingStatus;
                    addExp.SetAdditionalExpenses.wStatusName = item.wStatusName;
                    addExp.SetAdditionalExpenses.wTotalAmt = item.wTotalAmt;
                    addExp.SetAdditionalExpenses.wUpdBy = item.wUpdBy;
                    addExp.SetAdditionalExpenses.wUpdDt = item.wUpdDt;
                    addExp.SetAdditionalExpenses.wSpaRid = item.wSpaRid;
                    addExp.SetAdditionalExpenses.wRestaurantRid = item.wRestaurantRid;
                    addExp.SetAdditionalExpenses.wTravelAgencyRid = item.wTravelAgencyRid;
                    if (item.pAdditionalExpensesServiceCounter != null) {
                        addExp.wSetBookingResult = SetBookingDataFromAdditionalExpensesServiceCounter(item.pAdditionalExpensesServiceCounter);
                        addExp.wSetBookingResult.wOtherReason = item.wOtherReason ?? string.Empty;
                        if (addExp.wSetBookingResult.RowID == 0)
                            addExp.wSetBookingResult.RowID = item.wBookingRefRid == 0 ? item.RowID : item.wBookingRefRid;

                        // Set cancel reson and date
                        if (item.wBookingStatus == "CL" || item.wBookingStatus == "RF") {
                            addExp.wSetBookingResult.wCancelDt = item.wCancelDt;
                            addExp.wSetBookingResult.wCancelReasonCd = item.wCancelReason;
                        }

                        addExp.wSetBookingResult.wGiftReasonCd = item.wGiftReasonCd;
                    }

                    var _setVoucherLst = new List<SeteVoucherResult>();
                    if (item.pVoucherList != null) {
                        foreach (var voucher in item.pVoucherList) {
                            var _voucher = new SeteVoucherResult {
                                RowID = voucher.RowID,
                                wVoucherRid = voucher.wVoucherRid,
                                wVoucherNo = voucher.wVoucherNo,
                                wVoucherType = voucher.wVoucherType,
                                wAmount = voucher.wAmount,
                                wServiceCounterName = voucher.wServiceCounterName,
                                wServiceCounterRid = voucher.wServiceCounterRid,
                                wLineGrp = voucher.wLineGrp,
                                wCurrCode = voucher.wCurrCode,
                                wRemark = voucher.wRemark,
                                wTicketType = voucher.wVoucherType,
                                wSeqNo = 1,
                                wStatus = voucher.wStatus,
                                wCrtDt = voucher.wCrtDt,
                                wCrtBy = voucher.wCrtBy,
                                wUpdBy = voucher.wUpdBy,
                                wUpdDt = voucher.wUpdDt
                            };

                            if (item.wBookingRefRid > 0)
                                _voucher.wBookingRid = item.wBookingRefRid;

                            _setVoucherLst.Add(_voucher);
                        }
                    }
                    addExp.wSeteVoucherList = _setVoucherLst.ToArray();

                    addExpLst.Add(addExp);
                }
            }
            return addExpLst.ToArray();
        }

        private SetBookingResult SetBookingDataFromAdditionalExpensesServiceCounter(AdditionalExpenseServiceCounter pServiceCounter) {
            return pServiceCounter == null ? new SetBookingResult() : new SetBookingResult {
                wAgentCode = pServiceCounter.wAgentCode1,
                wBookingType = "ADDITIONALEXPENSES",
                wDebitCounterRid = pServiceCounter.wDebitStrCounter.TryParse<long>(),
                wReqCounterRid = pServiceCounter.wReqStrCounter.TryParse<long>(),
                wReqAgentCodeIn = pServiceCounter.wAccountRequested,
                wDebitAgentCodeIn = pServiceCounter.wDebitAccount,
                wApprovalAgentCodeIn = pServiceCounter.wDebitAccount,
                wReqCustomerRid = pServiceCounter.wClientRequested.TryParse<long>(),
                wDebitCustomerRid = pServiceCounter.wDebitClientAccount.TryParse<long>(),
                wReqDepartment = pServiceCounter.wDepartmentRequested,
                wReqUserRid = pServiceCounter.wStaffRequested.TryParse<long>(),
                wAsstBooker = pServiceCounter.wAssistantBooker,
                wAssBookerTel = pServiceCounter.wAssistantBookerPhn,
                wDebitDt = pServiceCounter.wDebitDate.GetValueOrDefault(DateTime.Now.Date),
                wExpDt = pServiceCounter.wExpDt.GetValueOrDefault(DateTime.Now),
                wEventCodeRid = pServiceCounter.wEventCodeRid,
                wTravePkgRid = pServiceCounter.wTravePkgRid,
                wDeptFollwedCd = pServiceCounter.wDeptFollwedCd,
                wStaffFollwedRid = pServiceCounter.wStaffFollwedRid,
                wStaffTelephone = pServiceCounter.wStaffTelephone,
                wAsstBookerEmail = pServiceCounter.wAsstBookerEmail,
                wOwnerAuthTelephone = pServiceCounter.wOwnerAuthTelephone
            };
        }

        private SetTicketCollectionResult SetTicketCollectionResult(long pBookingRid) {
            //无论是否取票，都可以保存取票信息
            //if (TicketCollectionResultData.wIsCollected != null && TicketCollectionResultData.wIsCollected == "true")
            return TicketCollectionResult == null ? null : new SetTicketCollectionResult {
                RowID = TicketCollectionResult.RowID,
                wBookingRid = pBookingRid,
                wTicCollPoint = TicketCollectionResult.wTicCollPoint,
                wIsCollected = TicketCollectionResult.wIsCollected,
                wCollDate = TicketCollectionResult.wCollDate,
                wCollRemark = TicketCollectionResult.wCollRemark,
                wSeqNo = TicketCollectionResult.wSeqNo,
                wCrtBy = TicketCollectionResult.wIsCollected == "true" ? base.UpdateUserRid ?? 0 : 0,
                wUpdBy = TicketCollectionResult.wIsCollected == "true" ? base.UpdateUserRid ?? 0 : 0,
                wUpdDt = RollsMary.Share.Utils.Now,
                wCrtDt = RollsMary.Share.Utils.Now
            };
        }

        private void SetDefualtValue(ActionBookingFerryRt rt) {
            string _bookingStatus = BookingFerryResult?.wBookingStatus ?? "P";
            if (_bookingStatus == "P" || _bookingStatus == "RF" || _bookingStatus == "CL" || _bookingStatus == "UQ") {
                rt.pBookingResult.wReqDepartment = (rt.pBookingResult.wReqDepartment ?? "") == "" ? "0" : rt.pBookingResult.wReqDepartment;
                rt.pBookingFerryResult.wPaymentMethod = rt.pBookingFerryResult.wPaymentMethod ?? "DA";
            }
        }
        #endregion

        #region Delete Data
        private async void OnDeleteAdditionalExpense(AdditionalExpensesDetails result) {
            var _rt = new ActionBookingAdditionalExpensesRt();
            _rt.pAdditionalExpenseResult = new GetAdditionalExpenseResult();

            Utils.SetAdditionalExpensesDetailsForDelete(result, ref _rt);
            var __voucherLst = await Task.Factory.StartNew(() => Utils.LoadVoucherForDelete(result.wBookingRefRid, __repository));
            _rt.pVoucherLst = __voucherLst?.ToArray();
            _rt.bActionType = 'D';
            _rt.bNonceToken = __nonceGuid;
            _rt.bMainCompNo = LoginInfo.wCompMainNo;
            _rt.bIp = LoginInfo.wCurrentIp;

            var _rp = await Task.Factory.StartNew(() => __repository.ActionBookingAdditionalExpenses(_rt, result.wBookingId, ActionType.DELETE));
            if (_rp.msg != "OK") {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Additional Expenses Booking", ParamIn.bActionType.ToString(), _rp.msg));
            } else {
                this.LoadAdditionalExpenseDetailsCallback(await Task.Factory.StartNew(() => LoadAdditionalExpenseDetails(BookingResult.RowID)));
                this.UpdateAdditionalFee();
            }
        }

        private void OnDeletePassenger(GetPassengerDetailsByBookingId_BookingResult result) {
            var _passengerLst = this.__setPassengerLst;
            var _passengerTravelDocLst = this.__setPassengerTravelDocLst;

            // 删除乘客
            _passengerLst?.Where(x => x.wPassengerSeqNo == result.wPassengerSeqNo).Foreach(x => {
                x.wStatus = "T";
                x.wPassengerBookingStatus = "DL";
            });

            int index = this.PassengerLst.IndexOf(result);
            if (index > -1) {
                PassengerLst[index].wPassengerBookingStatus = "DL";
                PassengerLst[index].wStatus = "T";
            }

            // 删除乘客旅游证件
            SetPassengerTravelDocResult doc = null;
            while ((doc = _passengerTravelDocLst?.FirstOrDefault(x => x.wSeqNo == result.wPassengerSeqNo)) != null) {
                _passengerTravelDocLst.Remove(doc);
            }

            this.__setPassengerLst = _passengerLst;
            this.__setPassengerTravelDocLst = _passengerTravelDocLst;
        }

        private void OnDeleteTicketAllotment(SetAllotmentTicketResult result) {
            if (TicketAllotmentLst != null && result != null) {
                var ta = TicketAllotmentLst.FirstOrDefault(x => x.RowID == result.RowID);
                if (ta != null) {
                    if (result.RowID == 0)
                        TicketAllotmentLst.Remove(ta);
                    else
                        ta.wTicketStatus = "N";
                }
            }
        }

        private void OnDeleteVoucher(SeteVoucherResult result) {
            if (VoucherLst != null && result != null) {
                result.wStatus = "T";
                VoucherLst.Remove(result);
                RemoveVoucherLst.Add(result);
            }
        }
        #endregion

        #region COMMAND FUNTIONS
        private async void AddCashTransfer() {
            if (__oldBookingFerryResult.wPaymentMethod == PaymentMethod &&
                UcStrCounterAndAccountVM != null &&
                BookingResult.RowID > 0 &&
                BookingResult?.wDebitAgentCodeIn == UcStrCounterAndAccountVM.wDebitAccount &&
                BookingResult?.wDebitCounterRid == UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>()) {
                var _item = new GetBookingByCashTransferResult() {
                    RowID = BookingResult.RowID,
                    wDebitAgentCodeIn = BookingResult.wDebitAgentCodeIn,
                    wDebitCounterRid = UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>()
                };
                ModelBase _param = new ModelBase() { bData = _item, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                CreatePopup(typeof(CashTransferDtlView), "", _param, true, ActionType.UPDATE);

                UcCashTransferVM.BookingRid = BookingResult.RowID;
                await UcCashTransferVM.LoadData();
                if (UcCashTransferVM?.CashTransferLst_UserControlData?.Count() > 0) {
                    BookingFerryResult.wReceiptNo = string.Join(",", UcCashTransferVM.CashTransferLst_UserControlData.Select(obj => obj.wRefNo));
                    IsPaymentMethod_DC = false;
                }
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveHeliBookingFirst);
            }
        }

        private async void EditCashTransfer(object pRecord) {
            GetCashTransferLst_UserControlResult _rec = pRecord as GetCashTransferLst_UserControlResult;
            ModelBase _param = new ModelBase() { bRowID = _rec.RowID, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            CreatePopup(typeof(CashTransferDtlView), "", _param, true, ActionType.UPDATE);

            UcCashTransferVM.BookingRid = BookingFerryResult.wBookingRid;
            await UcCashTransferVM.LoadData();
        }

        private async void OpenRelatedCashTransfer() {
            if (BookingResult.RowID > 0) {
                GetCashTransferByBookingResult _item = new GetCashTransferByBookingResult() { wOutAgentCodeIn = BookingResult.wDebitAgentCodeIn, wCrtDt = BookingResult.wDebitDt };
                ModelBase _param = new ModelBase() { bData = _item, bFunctionCd = FunctionCd, bRowID = BookingResult.RowID, bRefNo = "" };
                CreatePopup(typeof(UcRelatedCashTransferView), "", _param, true);
                if (BookingFerryResult != null && !string.IsNullOrEmpty(_param.bRefNo) && BookingFerryResult.wReceiptNo != _param.bRefNo)
                    BookingFerryResult.wReceiptNo = _param.bRefNo;
                UcCashTransferVM.BookingRid = BookingResult.RowID;
                await UcCashTransferVM.LoadData();
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveHeliBookingFirst);
            }
        }

        private async void AddAdditonalExpense() {
            if (BookingResult.RowID <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveFerryBookingFirst);
            } else {
                ModelBase _param = new ModelBase() { bData = Utils.SetAdditionalExpensesServiceCounter(UcStrCounterAndAccountVM, UcDebitDateVM, UcTravelPackageVM.wEventCodeRid), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "AdditionalExpenseDetails";
                _param.bRowID = BookingResult.RowID;
                _param.bMsg = "Ferry";
                CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.INSERT, true, false);

                this.LoadAdditionalExpenseDetailsCallback(await Task.Factory.StartNew(() => LoadAdditionalExpenseDetails(BookingFerryResult.wBookingRid)));
            }
        }

        private async void EditAdditonalExpense(object pRecord) {
            var result = pRecord as AdditionalExpensesDetails;

            ModelBase _param = new ModelBase() { bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bPageActionType = "AdditionalExpenseDetails";
            _param.bRowID = result.wBookingRefRid;
            _param.bMsg = "Ferry";
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.UPDATE, true, false);

            this.LoadAdditionalExpenseDetailsCallback(await Task.Factory.StartNew(() => LoadAdditionalExpenseDetails(BookingFerryResult.wBookingRid)));
        }

        private void DeleteAdditonalExpense(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "ADDITIONALEXPENSESLST");
            }
        }

        private void AddPassenger() {
            if (BookingResult.RowID > 0 && BookingFerryResult.wBookingRid > 0) {
                UcPassengerInfoModel _passModel = SetupPassengerInfoDetails(new UcPassengerInfoModel(), null, true);
                if (PassengerLst != null) {
                    _passModel.GetPassengerDetailsResult.wPassengerSeqNo = (PassengerLst.Max(x => x.wPassengerSeqNo) + 1) > 0 ? (PassengerLst.Max(x => x.wPassengerSeqNo) + 1) : 1;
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
            }
        }

        private void EditPassenger(object pRecord) {
            var result = pRecord as GetPassengerDetailsByBookingId_BookingResult;
            ModelBase _param = new ModelBase() { bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bRowID = result.wPersonRid;
            _param.bPageActionType = "UpdatePassengerInfoPageGridDetails";
            _param.bData = SetupPassengerInfoDetails(new UcPassengerInfoModel(), result, false);
            CreatePopup(typeof(UcPassengerInfoView), "", _param, true, ActionType.UPDATE);

            if (_param.bPageActionType.Equals("UpdatePassengerInfoPageGridDetails") && _param.bData != null) {
                BindPersonDetails(_param);
            }
        }

        private void DeletePassenger(object pRecord) {
            Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "BOOKINGCHECKINPASSENGERLST");
        }

        private void AddTicketAllotment() {
            if (BookingResult.RowID > 0) {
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

        private async void RemoveTicketAllotment(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "ALLOTMENTOFFERRYRECORDLST");
                try {
                    var _rt = new ActionBookingFerryRt() { bIp = LoginInfo.wCurrentIp };
                    _rt.pBookingFerryResult = SetBookingFerryResult();
                    if (TicketAllotmentLst != null) {
                        if (new[] { "CL", "UQ", "RF" }.Contains(_rt.pBookingFerryResult.wBookingStatus.ToUpper())) {
                            TicketAllotmentLst.Foreach(x => x.wTicketStatus = "N");
                            _rt.pAllotmentTicketResult = TicketAllotmentLst.ToArray();
                        } else {
                            _rt.pAllotmentTicketResult = TicketAllotmentLst.ToArray();
                        }
                    }

                    _rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                    _rt.bNonceToken = __nonceGuid;
                    _rt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rt.bIp = LoginInfo.wCurrentIp;

                    var _rp = await Task.Factory.StartNew(() => __repository.ActionBookingFerry(_rt, ParamIn.bActionType));
                    if (_rp.msg == "OK") {
                        this.LoadAllotmentTicketCallback(await Task.Factory.StartNew(() => this.LoadAllotmentTicket(BookingFerryResult.wBookingRid)));
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Details", ParamIn.bActionType.ToString(), _rp.msg));
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
                }
            }
        }

        private void AddVoucher() {
            if (BookingResult.RowID > 0) {
                ModelBase _param = new ModelBase() { bData = Utils.GeTempUsedVoucherNo(VoucherLst, UcAdditionalExpensesLstVM), bFunctionCd = ViewModelCode.EVOUCHERLST };
                CreatePopup(typeof(eVoucherLstView), "", _param, true);
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveFerryBookingFirst);
            }
        }

        private void RemoveVoucher(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "VOUCHERLST");
            }
        }

        private void CopyBooking(object pRecord) {
            if (BookingFerryResult == null || BookingFerryResult.RowID <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveFerryBookingFirst);
                return;
            }

            var actionBooking = new ActionBookingFerryRt() { bIp = LoginInfo.wCurrentIp };
            actionBooking.pBookingResult = new SetBookingResult() {
                wBookingType = BookingResult.wBookingType,
                wRefNo = "",
                wReqCounterRid = BookingResult.wReqCounterRid,
                wDebitCounterRid = BookingResult.wDebitCounterRid,
                wReqAgentCodeIn = BookingResult.wReqAgentCodeIn,
                wDebitAgentCodeIn = BookingResult.wDebitAgentCodeIn,
                wReqCustomerRid = BookingResult.wReqCustomerRid,
                wDebitCustomerRid = BookingResult.wDebitCustomerRid,
                wReqDepartment = BookingResult.wReqDepartment,
                wReqUserRid = BookingResult.wReqUserRid,
                wAsstBooker = BookingResult.wAsstBooker,
                wAssBookerTel = BookingResult.wAssBookerTel,
                wApprovalAgentCodeIn = BookingResult.wApprovalAgentCodeIn,
                wDebitDt = DateTime.Now.Date,
                wExpDt = DateTime.Now,
                wUseTravelPkg = ((UcTravelPackageVM.IsUseTravelPackage)) ? 'Y' : 'N',
                wTravePkgRid = (string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) || !UcTravelPackageVM.IsUseTravelPackage) ? 0 : Convert.ToInt64(UcTravelPackageVM.wTravePkgRid),
                wEventCodeRid = ((UcTravelPackageVM.wEventCodeRid) == 0) ? 0 : UcTravelPackageVM.wEventCodeRid,
                wDeptFollwedCd = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDeptFollwedCd) ? string.Empty : UcStrCounterAndAccountVM.wDeptFollwedCd,
                wStaffTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wStaffTelephone) ? string.Empty : UcStrCounterAndAccountVM.wStaffTelephone,
                wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? UcStrCounterAndAccountVM.wStaffFollwedRid : -1,
                wAsstBookerEmail = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wAsstBookerEmail) ? string.Empty : UcStrCounterAndAccountVM.wAsstBookerEmail,
                wOwnerAuthTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wOwnerAuthTelephone) ? string.Empty : UcStrCounterAndAccountVM.wOwnerAuthTelephone,
                wDepositAmt = BookingResult.wDepositAmt
            };

            actionBooking.pBookingFerryResult = new GetBookingFerryResult {
                wBookingRid = -1,
                wClassCd = FerryClassCd,
                wTicketType = TicketType,
                wPaymentMethod = PaymentMethod,
                wRouteRid = RouteRID,
                wDepartDt = DateTime.Now,
                wCurrCode = BookingFerryResult.wCurrCode,
                wExpAmt = BookingFerryResult.wExpAmt,
                wQuantity = Quantity.HasValue ? Quantity.Value : 0,
                wTotalAmt = TotalAmount.HasValue ? TotalAmount.Value : 0,
                wCost = Cost,
                wRemark = string.IsNullOrEmpty(BookingFerryResult.wRemark) ? string.Empty : BookingFerryResult.wRemark,
                wOrderNo = BookingFerryResult.wOrderNo,
                wReceiptNo = BookingFerryResult.wReceiptNo == null ? string.Empty : BookingFerryResult.wReceiptNo,
                wUnitAmt = UnitPrice.HasValue ? UnitPrice.Value : 0,
                wStatus = 'A',
                wSeqNo = BookingFerryResult.wSeqNo,
                wBookingStatus = "",
                wUnqualifiedRid = BookingFerryResult.wUnqualifiedRid,
                wUseBlackCard = BookingFerryResult.wUseBlackCard == '\0' ? 'N' : 'Y',
                wWaived = BookingFerryResult.wWaived != 'Y' ? 'N' : 'Y',
                wTravelAgencyRid = BookingFerryResult.wTravelAgencyRid
            };
            actionBooking.pTicketCollectionResult = new SetTicketCollectionResult {
                wCollRemark = TicketCollectionResult.wCollRemark,
                wTicCollPoint = TicketCollectionResult.wTicCollPoint
            };

            Before_CloseCommand();
            base.Run_CloseCommand();

            ModelBase _param = new ModelBase() { bData = actionBooking, bActionType = ActionType.COPY, bFunctionCd = ViewModelCode.BOOKINGFERRYLST, bRowID = ParamIn.bRowID };
            CreatePopup(typeof(BookingFerryDtlView), string.Empty, _param, true, _param.bActionType);
        }

        private void SelectTicketType(string pTickType) {
            if (TicketAllotmentLst?.Count > 0) {
                string _oldTicket = TicketTypeLst?.FirstOrDefault(x => x.Key == __oldTicketType)?.Title ?? string.Empty;

                if (TicketAllotmentLst.Any(x => x.wTicketTypeName == _oldTicket && x.wTicketStatus == "I")) {
                    ShowMessage(DialogType.Warning, Lang.msg_RemoveAllotment);
                    TicketType = __oldTicketType;
                }
            }
        }
        #endregion

        private void AddTicketAllotmentLstData(ModelBase pRtn) {
            if (TicketAllotmentLst == null) {
                TicketAllotmentLst = new ObservableCollection<SetAllotmentTicketResult>();
                __oldTicketAllotmentLst = new ObservableCollection<SetAllotmentTicketResult>();
            }

            var result = pRtn.bData as List<GetBookingFerryTicketsAllotmentLstResult>;
            if (result?.Any() == true) {
                foreach (var item in result.Where(item => !TicketAllotmentLst.Any(x => x.RowID == x.RowID))) {
                    var rt = new SetAllotmentTicketResult {
                        RowID = item.RowID,
                        wTicketNo = item.wTicketNo,
                        wCounterRid = 0,
                        wSvCtrName = item.wCounterCName,
                        wExpiryDate = item.wValidDate,
                        wTicketType = item.wTicketTypeCode,
                        wRouteRid = (long)item.wRouteRid,
                        wRoute = item.wRoute,
                        wBookingClassCd = item.wFerryClassCode,
                        wAmount = (decimal)item.wAmount,
                        wTicketStatus = "I",  //SysInfo.mCRMDBLookup.Where(obj => obj.wType == "FERRY_TICKET_STATUS" && obj.wTitle == item.wStatus).First().wCode;//"U";
                        wCrtDt = item.wCrtDt, //船票配额创建时间不能修改
                        wCrtBy = item.wCrtBy, //船票票额创建者不能修改
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wUpdDt = RollsMary.Share.Utils.Now
                    };

                    if (BookingFerryResult?.wBookingRid > 0)
                        rt.wBookingRid = BookingFerryResult.wBookingRid;

                    TicketAllotmentLst.Add(rt);
                }
            }
        }

        private void AddVoucherLstData(ModelBase pRtn) {
            var _lst = pRtn.bData as List<GetVoucherResult>;

            if (_lst?.Count > 0) {
                foreach (var item in _lst) {
                    var rt = new SeteVoucherResult {
                        wVoucherRid = item.RowID,
                        wVoucherNo = item.wVoucherRefNo.ToString(),
                        wVoucherType = item.wVoucherType,
                        wAmount = item.wVoucherValue,
                        wServiceCounterName = item.wCounterCName,
                        wServiceCounterRid = item.wCounterRID,
                        wLineGrp = string.IsNullOrWhiteSpace(item.wCorporateCName) ? string.Empty : item.wCorporateCName,//CurrentLineGrp,
                        wCurrCode = item.wVoucherCurrCode,
                        wRemark = item.wRemark,
                        wTicketType = item.wVoucherType,
                        wSeqNo = 1,
                        wStatus = "I",
                        wCrtDt = RollsMary.Share.Utils.Now,
                        wCrtBy = base.UpdateUserRid ?? 0,
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wUpdDt = RollsMary.Share.Utils.Now
                    };

                    if (BookingFerryResult?.wBookingRid > 0)
                        rt.wBookingRid = BookingFerryResult.wBookingRid;

                    if (VoucherLst.FirstOrDefault(x => x.wVoucherRid == item.RowID) == null)
                        VoucherLst.Add(rt);
                }
            }
        }

        private void BindPersonDetails(ModelBase pRtn) {
            var _setPassengerLst = this.__setPassengerLst ?? new List<SetPassengerDetailsResult>();

            var _passenger = pRtn.bData as UcPassengerInfoModel;
            if (_passenger != null) {
                if (_passenger.GetPassengerDetailsResult.RowID > 0) {
                    _setPassengerLst.Remove(_setPassengerLst.FirstOrDefault(x => x.RowID == _passenger.GetPassengerDetailsResult.RowID));
                    PassengerLst.Remove(PassengerLst.FirstOrDefault(x => x.RowID == _passenger.GetPassengerDetailsResult.RowID));
                } else if (PassengerLst.Count > 0) {
                    _setPassengerLst.Remove(_setPassengerLst.FirstOrDefault(x => x.wPassengerSeqNo == _passenger.GetPassengerDetailsResult.wPassengerSeqNo));
                    PassengerLst.Remove(PassengerLst.FirstOrDefault(x => x.wPassengerSeqNo == _passenger.GetPassengerDetailsResult.wPassengerSeqNo));
                }

                _passenger.GetPassengerDetailsResult.wRefNo = Utils.GetPassengerRefNo(BookingFerryResult.wRefNo, _passenger.GetPassengerDetailsResult.wPassengerSeqNo);

                var _setPassenger = new SetPassengerDetailsResult();
                _setPassenger.RowID = _passenger.GetPassengerDetailsResult.RowID <= 0 ? 0 : _passenger.GetPassengerDetailsResult.RowID;
                _setPassenger.wBookingRid = _passenger.GetPassengerDetailsResult.wBookingRid;
                _setPassenger.wCheckInServiceBookingRid = 0;
                _setPassenger.wAirTicketGroupBookingRid = 0;
                _setPassenger.wAirTicketBookingRid = 0;
                _setPassenger.wClientTicketNo = "";
                _setPassenger.wAirlineId = "";
                _setPassenger.wDepartFlightNo = "";
                _setPassenger.wTakeOffDt = DateTime.Now;
                _setPassenger.wDestination = "";
                _setPassenger.wPrivatePlaneBookingId = 0;
                _setPassenger.wClientBookingId = 0;
                _setPassenger.wRequesterAcc = _passenger.GetPassengerDetailsResult.wRequesterAcc;
                _setPassenger.wPersonRid = _passenger.GetPassengerDetailsResult.wPersonRid;
                _setPassenger.wPersonTravelDocRid = _passenger.GetPassengerDetailsResult.wPersonTravelDocRid;
                _setPassenger.wRemark = _passenger.GetPassengerDetailsResult.wRemark;
                _setPassenger.wStatus = _passenger.GetPassengerDetailsResult.wStatus;
                _setPassenger.wCrtBy = _passenger.GetPassengerDetailsResult.wCrtBy;
                _setPassenger.wCrtDt = _passenger.GetPassengerDetailsResult.wCrtDt;
                _setPassenger.wUpdDt = _passenger.GetPassengerDetailsResult.wUpdDt;
                _setPassenger.wUpdBy = _passenger.GetPassengerDetailsResult.wUpdBy;
                _setPassenger.wType = _passenger.GetPassengerDetailsResult.wType;
                _setPassenger.wIsValidDateLessThanSixMnth = 'N';
                _setPassenger.wOtherReason = _passenger.GetPassengerDetailsResult.wOtherReason ?? string.Empty;
                _setPassenger.wIsWaiting = 'N';
                _setPassenger.wRouteRid = -1;
                _setPassenger.wOrderNo = string.Empty;
                _setPassenger.wRefRid = _passenger.GetPassengerDetailsResult.wRefRid;
                _setPassenger.wPassengerSeqNo = _passenger.GetPassengerDetailsResult.wPassengerSeqNo;
                _setPassenger.wPassengerBookingStatus = _passenger.GetPassengerDetailsResult.wPassengerBookingStatus;

                _setPassengerLst.Add(_setPassenger);

                this.PassengerLst.Add(_passenger.GetPassengerDetailsResult);

                if (_passenger.SetPassengerTravelDocResult?.Count > 0) {
                    var _passengerTravelDocLst = new List<SetPassengerTravelDocResult>();
                    if (this.__setPassengerTravelDocLst?.Count > 0) {
                        _passengerTravelDocLst = this.__setPassengerTravelDocLst;
                        SetPassengerTravelDocResult doc = null;
                        while ((doc = _passengerTravelDocLst.FirstOrDefault(x => x.wSeqNo == _passenger.SetPassengerTravelDocResult[0].wSeqNo)) != null) {
                            _passengerTravelDocLst.Remove(doc);
                        }
                    }
                    _passengerTravelDocLst.AddRange(_passenger.SetPassengerTravelDocResult);

                    this.__setPassengerTravelDocLst = _passengerTravelDocLst;
                }
            }

            this.__setPassengerLst = _setPassengerLst;
            RefundBookingByPassengerStatus();
        }

        private void CalculateTotalAmt() {
            TotalAmount = UnitPrice > 0 ? (Quantity > 0 ? (UnitPrice * Quantity) : 0) : 0;
        }

        private UcPassengerInfoModel SetupPassengerInfoDetails(UcPassengerInfoModel pUcPassengerInfoModel, GetPassengerDetailsByBookingId_BookingResult pResult, bool pIsNew) {
            UcPassengerInfoModel _ucPassengerInfoModel = new UcPassengerInfoModel();

            _ucPassengerInfoModel.ReqAgentCode = UcStrCounterAndAccountVM.wAccountRequested;

            if (!pIsNew && pUcPassengerInfoModel != null) {
                if (pResult != null) {
                    //Open Passenger Info Page from booking page to update data
                    _ucPassengerInfoModel.GetPassengerDetailsResult = new GetPassengerDetailsByBookingId_BookingResult();
                    _ucPassengerInfoModel.GetPassengerDetailsResult = pResult;
                    _ucPassengerInfoModel.BookingClientStatus = pResult.wPassengerBookingStatus;
                    _ucPassengerInfoModel.ReqAgentCodeIn = pResult.wRequesterAcc;
                    if (BookingResult != null && !string.IsNullOrEmpty(BookingResult.wRefNo)) {
                        _ucPassengerInfoModel.BookingRefNo = string.Format("{0}-{1}", BookingResult.wRefNo, _ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerSeqNo.ToString().PadLeft(3, '0'));
                    }

                    List<SetPassengerTravelDocResult> _setPassengerTravelDocLst = new List<SetPassengerTravelDocResult>();
                    if (this.__setPassengerTravelDocLst != null) {
                        List<SetPassengerTravelDocResult> _passengerTravelDocLst = this.__setPassengerTravelDocLst;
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

            _ucPassengerInfoModel.wDebitDt = UcDebitDateVM.wDebitDate;
            _ucPassengerInfoModel.wExpDt = UcDebitDateVM.wExpenseDateTime;
            _ucPassengerInfoModel.BookingType = BookingType.FERRY;

            if (BookingFerryResult != null) {
                _ucPassengerInfoModel.BookingRid = BookingFerryResult.wBookingRid;
                _ucPassengerInfoModel.BookingStatus = BookingFerryResult.wBookingStatus.ToString();
                _ucPassengerInfoModel.BookingClientStatus = BookingFerryResult.wBookingStatus.ToString();
            }
            return _ucPassengerInfoModel;
        }

        private void EnableFerryFieldsForTravelPkg() {
            UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
            UcStrCounterAndAccountVM.IsUpdate = false;
            UcStrCounterAndAccountVM.LoadData(false);
            UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

            UcStrCounterAndAccountVM.IsUpdate = false;

            UcStrCounterAndAccountVM.IsEnable = true;
            UcDebitDateVM.IsEnable = true;

            UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
            UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
            UcStrCounterAndAccountVM.IsClientReqEnable = true;
            UcStrCounterAndAccountVM.IsDebitClientEnable = true;

            BookingFerryResult.wCurrCode = "HKD";
            PaymentMethod = "DA";
            UcDebitDateVM.wExpenseDateTime = DateTime.Now;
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
            #endregion

            if (string.IsNullOrEmpty(pStatus)) {
                IsPaymentInProgress = true;
                IsBookingCompleted = true;
                IsCurrency = true;
                IsReceiptShow = true;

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
                UcDebitDateVM.IsExpenseDateEnable = true;
                UcDebitDateVM.IsDebitDateEnable = true;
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
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;

                //Debit Date Control
                UcDebitDateVM.IsCancelVisible = false;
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
                UcDebitDateVM.IsDebitDateEnable = false;
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsCancelDebitVisible = false;
                UcDebitDateVM.IsCancelVisible = true;
                if (pStatus.ToLower().Equals("rf")) {
                    UcDebitDateVM.IsCancelDebitVisible = true;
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
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;
                UcDebitDateVM.IsCancelVisible = false;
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
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;
                IsAdditionalEnable = true;
                IsPaymentInProgress = false;
                IsPaymentMethod_DC = false;
            }
        }

        // 计算其他消费总值
        private void UpdateAdditionalFee() {
            if (UcAdditionalExpensesLstVM?.AdditionalExpensesList?.Count > 0) {
                var _list = UcAdditionalExpensesLstVM.AdditionalExpensesList.Where(item => string.Compare(item.wBookingStatus, "C", true) == 0 || string.Compare(item.wBookingStatus, "P", true) == 0);
                AdditionalFee = _list.Sum(a => a.wTotalAmt);
            } else {
                AdditionalFee = 0;
            }
        }

        private void ShowAddionalExpInProgressMsg(bool pDisplayMsg = false) {
            if (UcAdditionalExpensesLstVM?.AdditionalExpensesList?.Count > 0) {
                // 未完成其他消费数量
                var _unCompletedCount = UcAdditionalExpensesLstVM.AdditionalExpensesList.Count(x => x.wBookingStatus == "P");
                if (_unCompletedCount > 0) {
                    if (pDisplayMsg && BookingFerryResult.wBookingStatus == "C")
                        ShowMessage(DialogType.Information, string.Format(Lang.Msg_AdditionalExpensesInInProgress, _unCompletedCount));
                    else
                        AddionalExpInProgressMsg = string.Format(Lang.Msg_AdditionalExpensesInInProgress, _unCompletedCount);
                } else
                    AddionalExpInProgressMsg = string.Empty;
            } else
                AddionalExpInProgressMsg = string.Empty;
        }

        // 所有乘客都退款，大单自动退款
        private void RefundBookingByPassengerStatus() {
            if (PassengerLst?.Count > 0) {
                if (PassengerLst.Any(x => x.wStatus == "A" && x.wPassengerBookingStatus == "RF")
                    && PassengerLst.Count(x => x.wStatus == "A") == PassengerLst.Count(x => x.wStatus == "A" && x.wPassengerBookingStatus == "RF")) {
                    Run_RefundCommand();
                }
            }
        }

        #region Validate Or Compare
        private bool BeforeSaveBookingResult() {
            if (!ValidateAutoComplete()) return false;

            SetBookingData();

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
            if (BookingFerryResult?.wBookingStatus == "C" && UcStrCounterAndAccountVM.UcAgentVM.AgentData?.wType == "AGENT" && string.IsNullOrEmpty(UcStrCounterAndAccountVM.cmbOwnerText)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingFerry, " " + Lang.wAccOwnerAuthorizer)));
                return false;
            }
            string tempStatus = BookingFerryResult?.wBookingStatus ?? "P";
            if (tempStatus != "P" && tempStatus != "RF" && tempStatus != "UQ" && tempStatus != "CL") {
                if (string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDepartmentRequested) || UcStrCounterAndAccountVM.wDepartmentRequested.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingFerry, " " + Lang.wDepReqForBooking)));
                    return false;
                } else if (__ucDebitDateVM.wExpenseDateTime == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingFerry, " " + Lang.txtExpenseDateTime)));
                    return false;
                } else if (__ucDebitDateVM.wDebitDate == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingFerry, " " + Lang.txtDebitDate)));
                    return false;
                } else if (TicketCollectionResult.wIsCollected == "true") {
                    if (string.IsNullOrWhiteSpace(TicketCollectionResult.wTicCollPoint)) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketCollection, " " + Lang.wTicketCollectionPoint)));
                        return false;
                    }
                    if (string.IsNullOrWhiteSpace(TicketCollectionResult.wCollRemark)) {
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

        private bool BeforeSaveBookingFerryResult() {
            string tempStatus = BookingFerryResult?.wBookingStatus ?? "P";
            if (tempStatus != "P" && tempStatus != "CL" && tempStatus != "UQ" && tempStatus != "RF") {
                if (string.IsNullOrEmpty(BookingFerryResult.wOrderNo)) {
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
                } else if (string.IsNullOrEmpty(BookingFerryResult.wOrderNo)) {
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
                } else if (BookingFerryResult.wDepartDt == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingFerry, " " + Lang.wFerryDateAndFerryTime)));
                    return false;
                } else if (string.IsNullOrEmpty(BookingFerryResult.wCurrCode) || BookingFerryResult.wCurrCode.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingFerry, " " + Lang.wCurrency)));
                    return false;
                } else if (RouteRID.Equals(0)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingFerry, " " + Lang.wRoute)));
                    return false;
                } else if (BookingFerryResult.wExpAmt < 0) {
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

        private void SetBookingData() {
            if (BookingResult == null)
                BookingResult = new GetBookingResult();

            BookingResult.wGUID = Guid.NewGuid();
            BookingResult.wBookingType = "FERRY";// booking type is Ferry need to modified with enum or mLookup table

            BookingResult.wDebitCounterRid = UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>();
            BookingResult.wReqCounterRid = UcStrCounterAndAccountVM.wReqStrCounter.TryParse<long>();

            BookingResult.wReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested;
            BookingResult.wDebitAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount;
            BookingResult.wApprovalAgentCodeIn = UcStrCounterAndAccountVM.wOwnerCode; // need to change Acount Owner/Authorizier - query how to get
            BookingResult.wReqCustomerRid = UcStrCounterAndAccountVM.wClientRequested.TryParse<long>();
            BookingResult.wDebitCustomerRid = UcStrCounterAndAccountVM.wDebitClientAccount.TryParse<long>();
            BookingResult.wReqDepartment = UcStrCounterAndAccountVM.wDepartmentRequested;

            BookingResult.wReqUserRid = UcStrCounterAndAccountVM.wStaffRequested.TryParse<long>();
            BookingResult.wAsstBooker = UcStrCounterAndAccountVM.ComboText ?? string.Empty;
            BookingResult.wAssBookerTel = UcStrCounterAndAccountVM.wAssistantBookerPhn ?? string.Empty;
            BookingResult.wDeptFollwedCd = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDeptFollwedCd) ? string.Empty : UcStrCounterAndAccountVM.wDeptFollwedCd;
            BookingResult.wStaffTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wStaffTelephone) ? string.Empty : UcStrCounterAndAccountVM.wStaffTelephone;
            BookingResult.wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? UcStrCounterAndAccountVM.wStaffFollwedRid : -1;
            BookingResult.wAsstBookerEmail = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wAsstBookerEmail) ? string.Empty : UcStrCounterAndAccountVM.wAsstBookerEmail;
            BookingResult.wOwnerAuthTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wOwnerAuthTelephone) ? string.Empty : UcStrCounterAndAccountVM.wOwnerAuthTelephone;
            BookingResult.wDepositAmt = UcStrCounterAndAccountVM.wDepositAmt;
            BookingResult.wDepositDebitDt = UcStrCounterAndAccountVM.wDepositDebitDate;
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

        private bool IsAllotmentChanged() {
            if (__oldTicketAllotmentLst.Count != TicketAllotmentLst.Count)
                return true;
            else if (TicketAllotmentLst != null && TicketAllotmentLst.Count > 0 && TicketAllotmentLst.ToList().Find(obj => obj.wTicketStatus == "N") != null) {
                return true;
            }
            return false;
        }

        private bool IsTicketCollectionChanged() {
            if ((__oldTicketCollectionResult == null || __oldTicketCollectionResult == default(GetTicketCollectionResult)) && TicketCollectionResult == null)
                return false;
            else if ((__oldTicketCollectionResult != null && __oldTicketCollectionResult.wCollRemark != TicketCollectionResult.wCollRemark) || (__oldTicketCollectionResult == null && !string.IsNullOrWhiteSpace(TicketCollectionResult.wCollRemark)))
                return true;
            else if ((__oldTicketCollectionResult != null && __oldTicketCollectionResult.wIsCollected != TicketCollectionResult.wIsCollected) || (__oldTicketCollectionResult == null && !string.IsNullOrWhiteSpace(TicketCollectionResult.wIsCollected)))
                return true;
            else if ((__oldTicketCollectionResult != null && __oldTicketCollectionResult.wTicCollPoint != TicketCollectionResult.wTicCollPoint) || (__oldTicketCollectionResult == null && !string.IsNullOrWhiteSpace(TicketCollectionResult.wTicCollPoint)))
                return true;
            return false;
        }

        private bool CompareVoucherChanges() {
            // Voucher check
            if (VoucherLst != null && __oldVoucherLst != null && __oldVoucherLst.Count != VoucherLst.Count)
                return true;
            else {
                if (RemoveVoucherLst.Count > 0)
                    return true;
            }
            return false;
        }
        #endregion
        #endregion
    }
}