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
using CRM.Share.View.Popup;
using CRM.Share.ViewModel.UserControls;
using GalaSoft.MvvmLight.Command;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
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
    public class BookingFerryDtlViewModel : BookingBase {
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

        private readonly IBookingRepository __repository;

        private GetBookingResult __oldBookingResult;
        private GetBookingFerryByBookingRidResult __oldBookingFerryResult;
        private GetTicketCollectionByBookingRidResult __oldTicketCollectionResult;
        private ObservableCollection<SeteVoucherResult> __oldVoucherLst;
        private ObservableCollection<SetAllotmentTicketResult> __oldTicketAllotmentLst;
        private List<GetPassengerByBookingRidResult> __oldPassengerLst;

        private List<GetPassengerDetailsResult> __setPassengerLst;
        private List<SetPassengerTravelDocResult> __setPassengerTravelDocLst;

        private ReadOnlyCollection<GetProgramAgentLstResult> __programAgentLst;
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
                    __ucAdditionalExpensesLstVM.AddAdditonalExpensesCmd = new RelayCommand(AddAdditonalExpense);
                    __ucAdditionalExpensesLstVM.EditAdditionalExpCmd = new RelayCommand<object>(EditAdditonalExpense);
                    __ucAdditionalExpensesLstVM.DeleteAdditionalExpCmd = new RelayCommand<object>(DeleteAdditonalExpense);
                }
                return __ucAdditionalExpensesLstVM;
            }
        }

        private UcBookingRelatedExpTranLstViewModel __ucBookingRelatedExpTranLstVM;
        public UcBookingRelatedExpTranLstViewModel UcBookingRelatedExpTranVM {
            get {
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
                if (__ucCashTransferVM == null) {
                    __ucCashTransferVM = new UcCashTransferViewModel();
                    __ucCashTransferVM.PropertyChanged += UcCashTransferVM_PropertyChanged;
                    __ucCashTransferVM.AddCashTransferCmd = new RelayCommand(AddCashTransfer);
                    __ucCashTransferVM.EditCashTransferCmd = new RelayCommand<object>(EditCashTransfer);
                }

                return __ucCashTransferVM;
            }
        }

        private UcDebitDateViewModel __ucDebitDateVM;
        public UcDebitDateViewModel UcDebitDateVM {
            get {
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
            get { return __bookingResult ?? (__bookingResult = new GetBookingResult()); }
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

        private GetDocumentByRefTable_ShareRt __getDocumentByRefTableRt;
        public GetDocumentByRefTable_ShareRt GetDocumentByRefTableRt {
            get { return __getDocumentByRefTableRt ?? (__getDocumentByRefTableRt = UcDocumentLstVM.GetDocumentByRefTableRt); }
        }

        private GetTaskSheetLst_Base_ShareRt __taskSheetLstRt;
        public GetTaskSheetLst_Base_ShareRt TaskSheetLstRt {
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstVM.TaskSheetLstRt); }
        }

        private GetTicketCollectionByBookingRidResult __ticketCollectionResult;
        public GetTicketCollectionByBookingRidResult TicketCollectionResult {
            get { return __ticketCollectionResult; }
            set { Set(() => TicketCollectionResult, ref __ticketCollectionResult, value); }
        }

        private ObservableCollection<GetPassengerByBookingRidResult> __passengerLst;
        public ObservableCollection<GetPassengerByBookingRidResult> PassengerLst {
            get { return __passengerLst ?? (__passengerLst = new ObservableCollection<GetPassengerByBookingRidResult>()); }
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

        private ObservableCollection<SeteVoucherResult> __voucherLst;
        public ObservableCollection<SeteVoucherResult> VoucherLst {
            get { return __voucherLst ?? (__voucherLst = new ObservableCollection<SeteVoucherResult>()); }
            set { Set(() => VoucherLst, ref __voucherLst, value); }
        }

        private ObservableCollection<Option> __ferryURLTypeLst;
        public ObservableCollection<Option> FerryURLTypeLst {
            get { return __ferryURLTypeLst; }
            set { Set(() => FerryURLTypeLst, ref __ferryURLTypeLst, value); }
        }

        private ObservableCollection<Option> __programLst;
        public ObservableCollection<Option> ProgramLst {
            get { return __programLst; }
            set { Set(() => ProgramLst, ref __programLst, value); }
        }

        private bool __isAdditionalEnable;
        public bool IsAdditionalEnable {
            get { return __isAdditionalEnable; }
            set { Set(() => IsAdditionalEnable, ref __isAdditionalEnable, value); }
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

        private bool __isCounterViewEnable = true;
        public bool IsCounterViewEnable {
            get { return __isCounterViewEnable; }
            set { Set(() => IsCounterViewEnable, ref __isCounterViewEnable, value); }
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
                    SetExpAmt();
                    if (TicketType != null && this.Cost == 0) {
                        UpdateFerryCost();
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
                CalculateTotalAmt();
                //粤通船票成本计算： (單售 - 回贈價) *數量 = 總成本
                if (!string.IsNullOrEmpty(TicketType))
                    UpdateFerryCost();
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

                    if (TicketType != null) {
                        UpdateUnitPrice();
                        UpdateFerryCost();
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
                if (BookingFerryResult != null) {
                    BookingFerryResult.wTravelAgencyRid = (value?.Key).TryParse<long>();
                }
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

        private Option __selectedProgram;
        public Option SelectedProgram {
            get { return __selectedProgram; }
            set {
                Set(() => SelectedProgram, ref __selectedProgram, value);
                BookingResult.wProgramCentreRid = (value?.Key).TryParse<long>();

                if (!this.IsInitState) {
                    this.IsPaymentMethod_DC = BookingResult.wProgramCentreRid <= 0; // 是否可以選擇付款方式（如果選擇了Program ID，禁止揀選其他付款方式）
                    this.UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = this.PaymentMethod != "PR"; //BookingResult.wProgramCentreRid <= 0; // 是否可以修改扣數戶口（如果選擇了Program ID，禁止修改其他扣數戶口，只能用公司戶口）

                    if (BookingResult.wProgramCentreRid > 0 && UcStrCounterAndAccountVM.UcAgentVM1.AgentData?.wAgentCode_Old != this.PRDebitAgentCode) {
                        UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode = this.PRDebitAgentCode;
                        UcStrCounterAndAccountVM.UcAgentVM1.wAgentCodeIn = null;
                    }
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
                    if (TicketType != null) {
                        UpdateUnitPrice();
                        UpdateFerryCost();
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
                var _oldValue = __paymentMethod;

                Set(() => PaymentMethod, ref __paymentMethod, value);
                SetExpAmt();

                if (PaymentMethod == "GC" || PaymentMethod == "GC0") {
                    IsVisPaymentMethod_GC = Visibility.Visible;
                    IsVisPaymentMethod_DC = Visibility.Collapsed;
                } else if (PaymentMethod == "DA" || PaymentMethod == "DC") {
                    IsVisPaymentMethod_DC = Visibility.Visible;
                    IsVisPaymentMethod_GC = Visibility.Collapsed;
                } else {
                    IsVisPaymentMethod_GC = Visibility.Collapsed;
                    IsVisPaymentMethod_DC = Visibility.Collapsed;

                    if (!this.IsInitState)
                        BookingResult.wGiftReasonCd = string.Empty;
                }

                // 由Program付款方式切換到其他付款方式，扣數戶口自動切換回使用戶口
                if (_oldValue == "PR" && value != "PR" && !this.IsInitState) {
                    this.SelectedProgram = null;
                    UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode = UcStrCounterAndAccountVM.UcAgentVM.AgentData?.wAgentCode_Old;
                    UcStrCounterAndAccountVM.UcAgentVM1.wAgentCodeIn = null;
                }

                // 由其他付款方式切換到Program付款方式，扣數戶口自動切換回公司戶口，默認選中首個Program ID
                if (_oldValue != "PR" && value == "PR" && !this.IsInitState) {
                    this.SetProgramPaymentMethodValue();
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
                    if (TicketType != null) {
                        UpdateUnitPrice();
                        UpdateFerryCost();
                    } else {
                        this.UnitPrice = 0;
                        this.Cost = this.TotalAmount.GetValueOrDefault();
                    }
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

        private string __programName;
        public string ProgramName {
            get { return __programName; }
            set { Set(() => ProgramName, ref __programName, value); }
        }

        private string __uRLTypeCd;
        public string URLTypeCd {
            get { return __uRLTypeCd; }
            set {
                Set(() => URLTypeCd, ref __uRLTypeCd, value);
                if (value == "QRCODE" || value == "LETTER") {
                    IsVisURLAddress = Visibility.Visible;
                } else {
                    IsVisURLAddress = Visibility.Collapsed;
                    BookingFerryResult.wURLAddress = string.Empty;
                }
            }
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

        private Visibility __isVisPaymentMethod_GC = Visibility.Hidden;
        public Visibility IsVisPaymentMethod_GC {
            get { return __isVisPaymentMethod_GC; }
            set { Set(() => IsVisPaymentMethod_GC, ref __isVisPaymentMethod_GC, value); }
        }
        private Visibility __isVisURLAddress = Visibility.Hidden;
        public Visibility IsVisURLAddress {
            get { return __isVisURLAddress; }
            set { Set(() => IsVisURLAddress, ref __isVisURLAddress, value); }
        }

        private bool __isProgramIDEnabled;
        public bool IsProgramIDEnabled {
            get { return __isProgramIDEnabled; }
            set { Set(() => IsProgramIDEnabled, ref __isProgramIDEnabled, value); }
        }
        #endregion PROPERTY

        #region ICOMMAND
        #region 乘客
        private ICommand __addPassengerCommand;
        public ICommand AddPassengerCommand {
            get { return __addPassengerCommand ?? (__addPassengerCommand = new RelayCommand(AddPassenger)); }
        }

        private ICommand __editPassengerCommand;
        public ICommand EditPassengerCommand {
            get { return __editPassengerCommand ?? (__editPassengerCommand = new RelayCommand<object>(EditPassenger)); }
        }

        private ICommand __deletePassengerCommand;
        public ICommand DeletePassengerCommand {
            get { return __deletePassengerCommand ?? (__deletePassengerCommand = new RelayCommand<object>(DeletePassenger)); }
        }
        #endregion

        #region 消费券
        private ICommand __addVoucherCommand;
        public ICommand AddVoucherCommand {
            get { return __addVoucherCommand ?? (__addVoucherCommand = new RelayCommand(AddVoucher)); }
        }

        private ICommand __removeVoucherCommand;
        public ICommand RemoveVoucherCommand {
            get { return __removeVoucherCommand ?? (__removeVoucherCommand = new RelayCommand<object>(RemoveVoucher)); }
        }
        #endregion

        #region 船票配额
        private ICommand __addAllotmentCommand;
        public ICommand AddAllotmentCommand {
            get { return __addAllotmentCommand ?? (__addAllotmentCommand = new RelayCommand(AddTicketAllotment)); }
        }

        private ICommand __removeTicketAllotmentCommand;
        public ICommand RemoveTicketAllotmentCommand {
            get { return __removeTicketAllotmentCommand ?? (__removeTicketAllotmentCommand = new RelayCommand<object>(RemoveTicketAllotment)); }
        }
        #endregion

        private ICommand __getTicketTypeSelectedCommand;
        public ICommand GetTicketTypeSelectedCommand {
            get { return __getTicketTypeSelectedCommand ?? (__getTicketTypeSelectedCommand = new RelayCommand<string>(SelectTicketType)); }
        }

        private ICommand __openRelatedCashTransferCommand;
        public ICommand OpenRelatedCashTransferCommand {
            get { return __openRelatedCashTransferCommand ?? (__openRelatedCashTransferCommand = new RelayCommand(OpenRelatedCashTransfer)); }
        }

        private ICommand __copyBookingCommand;
        public ICommand CopyBookingCommand {
            get { return __copyBookingCommand ?? (__copyBookingCommand = new RelayCommand<object>(CopyBooking)); }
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
            __oldTicketCollectionResult = new GetTicketCollectionByBookingRidResult();
            this.BookingResult = new GetBookingResult();
            this.BookingFerryResult = new GetBookingFerryByBookingRidResult();
            this.TicketCollectionResult = new GetTicketCollectionByBookingRidResult();
            this.VoucherLst = new ObservableCollection<SeteVoucherResult>();
            this.TicketAllotmentLst = new ObservableCollection<SetAllotmentTicketResult>();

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

            var _bookingStatus = BookingFerryResult.wBookingStatus?.ToUpper() ?? "P";

            if (ParamIn.bActionType == ActionType.INSERT && ParamIn.bPageActionType?.ToString() == "FerryTravelPackage") {
                SetDefaultValueForTravelPkg();

                var _travelPkg = (ParamIn?.bData as ActionBookingTravelPkgRt);
                if (_travelPkg != null) {
                    UcStrCounterAndAccountVM.IsEnable = true;
                    UcDebitDateVM.IsEnable = true;
                    UcDebitDateVM.wExpenseDateTime = DateTime.Now;

                    UcTravelPackageVM.wTravePkgRid = _travelPkg.pBookingTravelPkgResult.RowID.ToString();
                    BookingResult.wTravePkgRid = _travelPkg.pBookingTravelPkgResult.RowID;
                    await UpdateBookingDetailByTravelPkg(_travelPkg);

                    PaymentMethod = "TP";
                    FerryClassCd = string.Empty;
                    TicketType = string.Empty;
                    URLTypeCd = string.Empty;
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
                        wDepartDt = DateTime.Now,
                        wURLType = string.Empty
                    };
                }
            } else if (ParamIn.bActionType == ActionType.INSERT) {
                UcStrCounterAndAccountVM.IsEnable = true;
                UcDebitDateVM.IsEnable = true;
                BookingFerryResult.wCurrCode = "HKD";
                PaymentMethod = "DA";
                Quantity = 1;
                FerryClassCd = "";
                TicketType = "";
                URLTypeCd = "";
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
                    wDepartDt = DateTime.Now,
                    wURLType = string.Empty
                };
            } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {

                UcDebitDateVM.Status = _bookingStatus;
                UcDebitDateVM.UcUpdatedbyVM.IsShow = true;
                UcDebitDateVM.UcUpdatedbyVM.wUpdByCName = BookingFerryResult.wUpdByCName;
                UcDebitDateVM.UcUpdatedbyVM.wUpdDt = BookingFerryResult.wUpdDt;
                UcDebitDateVM.UcUpdatedbyVM.wCreateDate = BookingFerryResult.wCrtDt;
                UcDebitDateVM.UcUpdatedbyVM.wCreatedByCName = BookingFerryResult.wCreatedByCName;
                PaymentMethod = BookingFerryResult.wPaymentMethod;
                // Update eBooking View
                await UpdateBookingData();

                //如果該條record是昨天createb，按金 = 0 ,訂單 = 處理中，按金日期= 昨天的日期，但今天再開的時候，就要自動update至今天的日期
                if (BookingResult.wDepositAmt == 0 && _bookingStatus == "P") {
                    BookingResult.wDepositDebitDt = DateTime.Now.Date;
                    UcStrCounterAndAccountVM.wDepositDebitDate = DateTime.Now.Date;
                }

                //Related Booking & UC TaskSheetLst & Booking Releated Expenses Transaction
                GetDocumentByRefTableRt.pRefRID = BookingFerryResult.wBookingRid;
                GetDocumentByRefTableRt.pRefTable = "eBooking";

                IsVisAddMode = Visibility.Visible;
                TaskSheetLstRt.pRelatedRid = BookingFerryResult.wBookingRid;
                TaskSheetLstRt.pRelatedType = "eBooking";

                // Booking Related Expenses Transaction
                UcBookingRelatedExpTranVM.BookingRid = BookingFerryResult.wBookingRid;
                UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                UcBookingRelatedExpTranVM.Status = 'A';
                UcBookingRelatedExpTranVM.LoadData();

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
                URLTypeCd = BookingFerryResult.wURLType;
                /**********************************************/

                __originalBookingStatus = _bookingStatus;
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

                /**********请不要随便修改以下代码的顺序***********/
                FerryClassCd = BookingFerryResult.wClassCd;
                TotalAmount = BookingFerryResult.wTotalAmt;
                Cost = BookingFerryResult.wCost;
                PaymentMethod = BookingFerryResult.wPaymentMethod;
                UnitPrice = BookingFerryResult.wUnitAmt;
                Quantity = BookingFerryResult.wQuantity;
                TicketType = BookingFerryResult.wTicketType;
                BookingFerryResult.wBookingStatus = "P";
                URLTypeCd = BookingFerryResult.wURLType;
                /**********************************************/

                ParamIn.bActionType = ActionType.INSERT;
            }

            __update = true;
            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete && new[] { "P", "A", "I" }.Contains(_bookingStatus));

            if (ParamIn != null) {
                this.PageActionType = ParamIn.bActionType;
                UcStrCounterAndAccountVM.PageActionType = ParamIn.bActionType;
            }

            if (BookingFerryResult.wTravelAgencyRid > 0) {
                var _supplierLst = Share.Global.OptionLst.TravelAgencyList.GetFerryTicketTravelAgencyLst(true);
                SelectedSupplier = _supplierLst.FirstOrDefault(x => x.Key == BookingFerryResult.wTravelAgencyRid.ToString());
            }

            if (PaymentMethod == "DC" && UcCashTransferVM?.CashTransferLst_UserControlData?.Count > 0) {
                IsPaymentMethod_DC = false;
            }

            // 使用戶口Program Setting
            if (BookingFerryResult.wPaymentMethod == "PR") {
                await this.LoadProgramLst(BookingResult.wReqAgentCodeIn);
            }

            if (BookingResult.wProgramCentreRid > 0) {
                SelectedProgram = ProgramLst?.FirstOrDefault(item => item.Key == BookingResult.wProgramCentreRid.ToString());
            }

            //即使被T掉的数据也能显示出来
            SelectedRoute = Share.Global.OptionLst.RouteLst.GetFerryRoute(BookingFerryResult.wRouteRid);

            KeepOldBookingResult();
            KeepOldBookingFerryResult();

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

            if (BookingFerryResult.wBookingStatus?.ToUpper() == "RF")
                UcDebitDateVM.IsEnableCancelDebitDate = false;

            base.PreCheckUpdateActionBar();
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

        public override async void Run_SaveCommand() {
            if (BookingResult != null && BookingFerryResult != null && !this.IsBusy) {
                var hasError = await this.SaveBookingResult(base.UpdateUserRid.GetValueOrDefault(0));
                if (!hasError) {
                    this.PreCheckUpdateActionBar();
                    base.Run_SaveCommand();
                }
            }
        }

        public override void Run_CancelCommand() {
            BookingFerryResult.wBookingStatus = "CL";
            UcDebitDateVM.Status = BookingFerryResult.wBookingStatus;
            UcDebitDateVM.wCancelDate = DateTime.Now.Date;
            BookingResult.wCancelDt = UcDebitDateVM.wCancelDate;
            BookingResult.wCancelReasonCd = UcDebitDateVM.wCancelReason;
            BookingResult.wOtherReason = UcDebitDateVM.wOtherReason;
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            UcDebitDateVM.IsCancelDebitVisible = false;
            UcDebitDateVM.IsCancelVisible = true;

            this.UpdatePassengerStatus(BookingFerryResult.wBookingStatus);
        }

        public override async void Run_UnqualifiedCommand() {
            //取消按金的日期 不可早於 確認該筆按金時的日期
            if (__oldBookingResult != null && __oldBookingResult.wDepositAmt > 0 &&
                (Convert.ToDateTime(UcDebitDateVM.wDebitDate).Date < __oldBookingResult.wDepositDebitDt.Date)) {
                ShowMessage(DialogType.Caution, Lang.msgCancelDepositError);
                return;
            }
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

                    _result = _param.bData as GetUnqualifiedResult;
                    if (_result?.wUpdBy > 0) {
                        // Update this.BookingResult
                        this.SetBookingResult();
                        // Save UQ Result
                        var hasError = await this.SaveBookingResult(_result.wUpdBy);
                        if (!hasError) {
                            this.PreCheckUpdateActionBar();
                            base.Run_SaveCommand();
                        }
                    }
                }
            }
        }

        public override void Run_ConfirmPaymentCommand() {
            // 如果完成有一些必填項沒有填，就恢復上一次的狀態
            string _oldBookingStatus = BookingFerryResult.wBookingStatus;
            BookingFerryResult.wBookingStatus = "C";
            if (BeforeSaveBookingResult() && BeforeSaveBookingFerryResult() && UcDebitDateVM.ValidateCancelStatus(BookingFerryResult.wBookingStatus, Lang.wBookingFerry)) {
                UcDebitDateVM.Status = BookingFerryResult.wBookingStatus;
                //取消按金金額
                UcStrCounterAndAccountVM.wDepositAmt = 0;
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                UcDebitDateVM.IsOtherReasonVisible = false;
                UcDebitDateVM.IsCancelVisible = false;

                this.UpdatePassengerStatus(BookingFerryResult.wBookingStatus);
            } else {
                BookingFerryResult.wBookingStatus = _oldBookingStatus;
            }
        }

        public override void Run_RefundCommand() {
            BookingFerryResult.wBookingStatus = "RF";
            UcDebitDateVM.Status = BookingFerryResult.wBookingStatus;
            BookingResult.wCancelDebitDt = DateTime.Now.Date;
            BookingResult.wCancelDt = DateTime.Now.Date;
            UcDebitDateVM.wCancelDate = BookingResult.wCancelDt;
            UcDebitDateVM.wCancelDebitDate = BookingResult.wCancelDebitDt;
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
        }

        public override void Run_TicketCollectionCommand() {
            if (string.IsNullOrWhiteSpace(TicketCollectionResult.wTicCollPoint)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketCollection, " " + Lang.wTicketCollectionPoint)));
            } else {
                // 取票狀態變成完成，否則先Click退款，再Click取票，此時狀態還是退款，但是票已經取了，還退了款
                BookingFerryResult.wBookingStatus = "C";
                UcDebitDateVM.Status = BookingFerryResult.wBookingStatus;

                TicketCollectionResult.wIsCollected = "true";
                TicketCollectionResult.wCollDate = DateTime.Now;
                TicketCollectionResult.wUpdDt = RollsMary.Share.Utils.Now;
                UcDebitDateVM.IsOtherReasonVisible = false;
                UcDebitDateVM.IsCancelDebitVisible = false;
                UcDebitDateVM.IsCancelVisible = false;

                this.UpdatePassengerStatus(BookingFerryResult.wBookingStatus);
            }
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                if ((__oldBookingFerryResult != null) && (__oldBookingFerryResult.wReceiptNo != BookingFerryResult.wReceiptNo ||
                    __oldBookingFerryResult.wOrderNo != BookingFerryResult.wOrderNo ||
                    __oldBookingFerryResult.wDepartDt != BookingFerryResult.wDepartDt ||
                    __oldBookingFerryResult.wExpAmt != BookingFerryResult.wExpAmt ||
                    __oldBookingFerryResult.wUseBlackCard != BookingFerryResult.wUseBlackCard ||
                    __oldBookingFerryResult.wWaived != BookingFerryResult.wWaived ||
                    __oldBookingFerryResult.wRemark != BookingFerryResult.wRemark ||
                    __oldBookingFerryResult.wURLAddress != BookingFerryResult.wURLAddress))
                    IsDirty = true;
            }
            if (!IsDirty) IsDirty = IsTicketCollectionChanged();
            if (!IsDirty) IsDirty = IsVoucherChanged();
            if (!IsDirty) IsDirty = IsAllotmentChanged();

            return base.Before_CloseCommand();
        }

        public override async void Run_DelCommand() {
            var hasError = await this.DeleteBookingResult();
            if (!hasError) {
                base.Run_DelCommand();
                base.Run_CloseCommand();
            }
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pFunctionCd == "BOOKINGFERRYTICKETALLOTMENT") {
                AddTicketAllotmentLstData(pRtn);
            }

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

                case "BOOKINGFERRYDTL":
                    OnDeletePassenger(pParam.bData as GetPassengerByBookingRidResult);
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
                    if (TicketType != null) {
                        UpdateUnitPrice();
                        UpdateFerryCost();
                    }
                    break;
            }
        }

        private void UcAdditionalExpensesLstVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcAdditionalExpensesLstVM" + "_" + e.PropertyName);
        }

        private void UcBookingRelatedExpTranLstVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcBookingRelatedExpTranLstVM" + "_" + e.PropertyName);
        }

        private void UcCashTransferVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcCashTransferVM" + "_" + e.PropertyName);
        }

        private void UcDocumentLstVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDocumentLstVM" + "_" + e.PropertyName);
        }

        private void UcTaskSheetLstVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcTaskSheetLstVM" + "_" + e.PropertyName);
        }

        private void UcTravelPackageVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "IsUseTravelPackage":
                    if (BookingFerryResult.wBookingStatus.IsNull("P") == "P" && !UcTravelPackageVM.IsInitState) {
                        if (UcTravelPackageVM.IsUseTravelPackage) {
                            PaymentMethod = "TP";
                            BookingFerryResult.wExpAmt = 0;
                        } else if (PaymentMethod == "TP") {
                            PaymentMethod = "DA";
                        }
                    }
                    break;
            }
            if (UcTravelPackageVM.EventCodeLst?.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0) {
                UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.FirstOrDefault(item => item.Key == UcTravelPackageVM.wEventCodeRid.ToString());
            }

            RaisePropertyChanged("UcTravelPackageVM" + "_" + e.PropertyName);
        }

        private void UcDebitDateVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDebitDateVM" + "_" + e.PropertyName);
        }

        private void UcStrCounterAndAccountVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcStrCounterAndAccountVM" + "_" + e.PropertyName);
        }

        private void UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    TaskSheetLstRt.pRelateAgentCodeIn = UcStrCounterAndAccountVM.UcAgentVM.wAgentCodeIn;

                    // 是否可以揀選Program付款方式
                    var _programAgent = this.__programAgentLst?.FirstOrDefault(ma => ma.wAgentCodeIn == UcStrCounterAndAccountVM.UcAgentVM.wAgentCodeIn);
                    this.PaymentMethodLst.Where(item => item.Key == "PR").Foreach(item => item.IsEnabled = _programAgent != null);

                    // 2020-02-12：不需要Default付款方式為Program，如果付款方式原來如果是PR，使用戶口不支持PR，付款方式Default為DA
                    if (!this.IsInitState && _programAgent == null && this.PaymentMethod == "PR") {
                        this.PaymentMethod = "DA";
                    }
                    break;
            }
        }
        #endregion EVENTS

        #region Load DropDown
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
                ObservableCollection<Option> _ferryURLTypeLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => this.LoadProgramAgentLst(),
                        () => _currencyLst = Utils.GetLookupList(CRMConstant.Currency),
                        () => _ticketTypeLst = Utils.GetLookupList(CRMConstant.FerryTicketType),
                        () => _travelClassLst = Utils.GetLookupList(CRMConstant.FerryClass),
                        () => _paymentMethodLst = Utils.GetLookupList(CRMConstant.PaymentType),
                        () => _giftReasonLst = Utils.GetLookupList(CRMConstant.GiftReason),
                        () => _routeLst = Share.Global.OptionLst.RouteLst.GetFerryRouteLst(),
                        () => _travelAgencyLst = Share.Global.OptionLst.TravelAgencyList.GetFerryTicketTravelAgencyLst(),
                        () => _ticketCollectionPointLst = Share.Global.OptionLst.TicketCollectionPointLst.GetFerryTicketCollectionPointLst(),
                        () => _ferryURLTypeLst = Utils.GetLookupList(CRMConstant.FerryURLType));
                });

                CurrencyLst = _currencyLst;
                TicketTypeLst = _ticketTypeLst;
                TravelClassLst = _travelClassLst;
                GiftReasonLst = _giftReasonLst;
                TravelAgencyLst = _travelAgencyLst;
                RouteLst = _routeLst;
                TicketCollectionPointLst = _ticketCollectionPointLst;
                FerryURLTypeLst = _ferryURLTypeLst;
                PaymentMethodLst = new ObservableCollection<Option>(_paymentMethodLst.Foreach(item => item.IsEnabled = item.Key != "PR"));
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wBookingFerry, ParamIn.bActionType.ToString(), e.Message));
            }
        }

        private void LoadProgramAgentLst() {
            var _rt = new GetProgramAgentLstRt { bIp = LoginInfo.wCurrentIp };
            var _rp = this.__repository.GetProgramAgentLst(_rt);
            var _lst = new ObservableCollection<GetProgramAgentLstResult>();
            _lst.AddRange(_rp.wLst);

            this.__programAgentLst = new ReadOnlyCollection<GetProgramAgentLstResult>(_lst);
        }

        private async Task LoadProgramLst(string pAgentCodeIn) {
            var _rt = new GetProgramLstRt { pAgentCodeIn = pAgentCodeIn, bIp = LoginInfo.wCurrentIp };
            var _rp = await Task.Run(() => this.__repository.GetProgramLst(_rt));
            var _lst = new ObservableCollection<Option> { new Option { Key = "0", Title = string.Empty } };
            _lst.AddRange(_rp?.wLst?.Select(item => new Option { Key = item.RowID.ToString(), KeyID = item.RowID, Title = $"{item.wRefNo} - {item.wName}", IsEnabled = item.wStatus == "A" }).OrderBy(item => item.Title));

            this.ProgramLst = new ObservableCollection<Option>(_lst);
        }
        #endregion

        #region Load Booking
        private async Task<bool> LoadData(long pBookingRid) {
            bool hasError = false;

            if (pBookingRid > 0) {
                try {
                    GetBookingRp _bookingRp = null;
                    GetBookingFerryByBookingRidRp _ferryRp = null;

                    await Task.Run(() => {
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
                pBookingRid = pBookingRid,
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
            GetVoucherByBookingRidRp _voucherRp = null;
            GetTicketCollectionByBookingRidRp _ticketCollectionRp = null;
            GetAdditionalExpenseByBookingRidRp _addExpRp = null;
            GetPassengerByBookingRidRp _passengerRp = null;

            await Task.Run(() => {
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
                pBookingRid = pBookingRid,
                pLangCd = LoginInfo.wUsrSysLang,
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

        private GetVoucherByBookingRidRp LoadVoucher(long pBookingRid) {
            var _rt = new GetVoucherByBookingRidRt() {
                pBookingRid = pBookingRid,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetVoucherByBookingRid(_rt);
        }

        private void LoadVoucherCallback(GetVoucherByBookingRidRp _rp) {
            VoucherLst = this.ParseVocherLst(_rp?.wLst);
            __oldVoucherLst = this.ParseVocherLst(_rp?.wLst);
        }

        private ObservableCollection<SeteVoucherResult> ParseVocherLst(GetVoucherByBookingRidResult[] list) {
            var _list = new ObservableCollection<SeteVoucherResult>();
            var _lst = list?.Select(item => new SeteVoucherResult {
                RowID = item.RowID,
                wBookingRid = item.wBookingRid,
                wVoucherRid = item.wVoucherRid,
                wVoucherNo = item.wVoucherNo,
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

        private GetTicketCollectionByBookingRidRp LoadTicketCollection(long pBookingRid) {
            var _rt = new GetTicketCollectionByBookingRidRt() {
                pBookingRid = pBookingRid,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetTicketCollectionByBookingRid(_rt);
        }

        private void LoadTicketCollectionCallback(GetTicketCollectionByBookingRidRp _rp) {
            if (_rp?.wLst?.Length > 0) {
                TicketCollectionResult = _rp.wLst.FirstOrDefault();
                if (!string.IsNullOrWhiteSpace(TicketCollectionResult.wCollDateTime))
                    TicketCollectionResult.wCollDate = TicketCollectionResult.wCollDateTime.TryParse<DateTime>();

                if (!string.IsNullOrWhiteSpace(TicketCollectionResult?.wTicCollPoint)) {
                    var _collPointLst = Share.Global.OptionLst.TicketCollectionPointLst.GetFerryTicketCollectionPointLst(true);
                    SelectedTicCollPoint = _collPointLst?.FirstOrDefault(item => item.Key == TicketCollectionResult.wTicCollPoint);
                }


                __oldTicketCollectionResult = (GetTicketCollectionByBookingRidResult)RollsMary.Share.Utils.CloneObject(TicketCollectionResult);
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

        private void LoadAdditionalExpenseDetailsCallback(GetAdditionalExpenseByBookingRidRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                var addExpLst = new List<AdditionalExpensesDetails>();
                foreach (var item in _rp.wLst) {
                    var addExp = new AdditionalExpensesDetails {
                        RowID = item.RowID,
                        wDebitDate = item.wDebitDate,
                        wDebitServiceCounter = item.wDebitServiceCounter,
                        wDebitAccount = item.wDebitAccount,
                        wDebitClient = item.wDebitClient,
                        PaymentMethodName = item.PaymentMethodName,
                        wExpenseTypeName = item.wExpenseTypeName,
                        wExpenseSubtypeName = item.wExpenseSubtypeName,
                        wTotalAmt = item.wTotalAmt,
                        wOrderNo = item.wOrderNo,
                        wBookingId = item.wBookingRid,
                        wIsUseBlackCard = item.wIsUseBlackCard,
                        wCost = item.wCost,
                        wCrtBy = item.wCrtBy,
                        wCrtDt = item.wCrtDt,
                        wCurrcode = item.wCurrcode,
                        wExpAmt = item.wExpAmt,
                        wExpenseSubtype = item.wExpenseSubtype,
                        wExpenseType = item.wExpenseType,
                        wPaymentMethod = item.wPaymentMethod,
                        wReceiptNo = item.wReceiptNo,
                        wBookingStatus = item.wBookingStatus,
                        wStatusName = item.wStatusName,
                        wUpdBy = item.wUpdBy,
                        wUpdDt = item.wUpdDt,
                        wRemarks = item.wRemark,
                        wSeqNo = item.wSeqNo,
                        wAgentCode_Display = item.wDebitAccount,
                        wAgentCodeIn = item.wAgentCodeIn,
                        wCreatedByCName = item.wCreatedByCName,
                        wUpdByCName = item.wUpdByCName,
                        wSpaRid = item.wSpaRid <= 0 ? -1 : item.wSpaRid,
                        wRestaurantRid = item.wRestaurantRid <= 0 ? -1 : item.wRestaurantRid,
                        wOtherReason = item.wOtherReason.IsNull(string.Empty),
                        wTravelAgencyRid = item.wTravelAgencyRid <= 0 ? -1 : item.wTravelAgencyRid,
                        wGiftReasonCd = item.wGiftReasonCd,
                        wRefNo = item.wRefNo,
                        wBookingRefRid = item.wBookingRefRid
                    };

                    if (item.wBookingStatus == "CL" || item.wBookingStatus == "RF") {
                        addExp.wCancelReason = item.wCancelReasonCd;
                        addExp.wCancelDt = item.wCancelDt.GetValueOrDefault(DateTime.MinValue);
                        addExp.wCancelDebitDt = item.wCancelDebitDt.GetValueOrDefault(DateTime.MinValue);
                    }

                    addExpLst.Add(addExp);
                }

                UcAdditionalExpensesLstVM.AdditionalExpensesList = addExpLst;
            }

            bool _oldIsInitState = IsInitState;
            this.IsInitState = true;
            this.UpdateAdditionalFee();
            this.ShowAddionalExpInProgressMsg();
            this.IsInitState = _oldIsInitState;
        }

        private GetPassengerByBookingRidRp LoadPassengerData(long pBookingRId) {
            var _rt = new GetPassengerByBookingRidRt() {
                pType = "FERRY",
                pBookingRid = pBookingRId,
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRId <= 0 ? null : __repository.GetPassengerByBookingRid(_rt);
        }

        private void LoadPassengerDataCallback(GetPassengerByBookingRidRp _rp) {
            if (_rp?.wLst?.Length > 0) {
                _rp.wLst.Foreach(item => item.wPersonRole = SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType == "PERSON_ROLE" && x.wCode == item.wPersonRole.Trim())?.wTitle);

                this.__setPassengerLst = new List<GetPassengerDetailsResult>();
                foreach (var item in _rp.wLst) {
                    var _passenger = new GetPassengerDetailsResult {
                        RowID = item.RowID,
                        wBookingRid = item.wBookingRid,
                        wClientTicketNo = item.wClientTicketNo,
                        wRequesterAcc = item.wRequesterAcc,
                        wPersonRid = item.wPersonRid,
                        wRemark = item.wRemark,
                        wStatus = item.wStatus,
                        wCrtBy = item.wCrtBy,
                        wCrtDt = item.wCrtDt,
                        wUpdDt = item.wUpdDt,
                        wUpdBy = item.wUpdBy,
                        wType = item.wType,
                        wIsWaiting = 'N',
                        wOtherReason = item.wOtherReason.IsNull(string.Empty),
                        wPassengerSeqNo = item.wPassengerSeqNo,
                        wPassengerBookingStatus = item.wPassengerBookingStatus,
                        wRouteRid = -1,
                    };

                    this.__setPassengerLst.Add(_passenger);
                }

                this.PassengerLst = new ObservableCollection<GetPassengerByBookingRidResult>(_rp.wLst);
                this.__oldPassengerLst = this.PassengerLst.Select(x => {
                    var item = new GetPassengerByBookingRidResult();
                    RollsMary.Share.Utils.CopyClassProperties(x, ref item);
                    return item;
                }).ToList();
            }
        }

        private async void LoadAgentData(string pAgentCodeIn, UcPassengerInfoModel pPassenger) {
            try {
                var _rp = await Task.Run(() => this.LoadAgentAuthData(pAgentCodeIn));
                if (_rp.msg == "OK" && _rp.wLst?.Length > 0) {
                    pPassenger.ReqAgentCodeIn = _rp.wLst[0].wAgentCodeIn.TryParse<long>();
                    pPassenger.ReqAgentCode = _rp.wLst[0].wAgentCode;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetAgentAuthList_ByAgentCodeInForPassengerRp LoadAgentAuthData(string pAgentCodeIn) {
            var _rt = new GetAgentAuthList_ByAgentCodeInForPassengerRt() {
                pAgentCodeIn = pAgentCodeIn,
                pType = string.Empty,
                pStatus = 'A',
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return string.IsNullOrWhiteSpace(pAgentCodeIn) ? null : __repository.GetAgentAuthList_ByAgentCodeInForPassenger(_rt);
        }
        #endregion

        #region 票價/成本
        private async void UpdateFerryCost() {
            if (__update && (this.TicketType == null || string.IsNullOrEmpty(this.TicketType))) {

            } else {
                try {
                    this.IsBusy = true;

                    var _rt = new GetUpdateFerryHelicopterTicketsCostRt() {
                        pTicketType = this.TicketType,
                        pClassCd = "",//由于粤通船票 的舱等可填可不填 需要所以需要全部查出来 再在下面过滤
                        bPageNum = 1,
                        bPageSize = int.MaxValue,
                        bLangCd = LoginInfo.wUsrSysLang,
                        bIp = LoginInfo.wCurrentIp
                    };
                    var _rp = await Task.Run(() => __repository.GetUpdateFerryHelicopterTicketsCost(_rt));
                    GetUpdateFerryHelicopterTicketsCostResult result = null;
                    //Filter by route id;
                    if (BookingFerryResult.wDepartDt != null && _rp.wLst != null && _rp.wLst.Count() > 0) {
                        var _allResult = _rp.wLst.ToList().FindAll(obj => ((DateTime)BookingFerryResult.wDepartDt).Date >= obj.wStartDate && ((DateTime)BookingFerryResult.wDepartDt).Date <= obj.wEndDate.AddDays(1) && obj.wStatus != 'T');
                        if (_allResult?.Count > 0) {
                            List<GetUpdateFerryHelicopterTicketsCostResult> _result = _allResult.FindAll(obj => (obj.wRouteID == this.RouteRID || obj.wCalculateCostWay == "ME") && obj.wFerryClass == this.FerryClassCd && obj.wCalculateCostWay != "RR" && obj.wCalculateCostWay != "DP"); //票價—稅 x 月息率 + 稅 或 手動輸入

                            List<GetUpdateFerryHelicopterTicketsCostResult> _resultCT = null;
                            var _allResultCT = _allResult.FindAll(obj => obj.wCalculateCostWay == "RR");
                            if (_allResultCT?.Count > 0) {
                                if (this.RouteRID > 0 && !string.IsNullOrEmpty(this.FerryClassCd)) {
                                    _resultCT = _allResultCT.FindAll(obj => obj.wRouteID == this.RouteRID && obj.wFerryClass == this.FerryClassCd);
                                    if (_resultCT == null || _resultCT.Count <= 0)
                                        _resultCT = _allResultCT.FindAll(obj => obj.wRouteID == this.RouteRID && obj.wFerryClass == "");
                                    if (_resultCT == null || _resultCT.Count <= 0)
                                        _resultCT = _allResultCT.FindAll(obj => obj.wFerryClass == this.FerryClassCd && obj.wRouteID == 0);
                                    if (_resultCT == null || _resultCT.Count <= 0)
                                        _resultCT = _allResultCT.FindAll(obj => obj.wRouteID == 0 && obj.wFerryClass == "");
                                } else if (this.RouteRID <= 0 && !string.IsNullOrEmpty(this.FerryClassCd)) {
                                    _resultCT = _allResultCT.FindAll(obj => obj.wRouteID <= 0 && obj.wFerryClass == this.FerryClassCd);
                                    if (_resultCT == null || _resultCT.Count <= 0)
                                        _resultCT = _allResultCT.FindAll(obj => obj.wFerryClass == this.FerryClassCd);
                                    if (_resultCT == null || _resultCT.Count <= 0)
                                        _resultCT = _allResultCT.FindAll(obj => obj.wRouteID == 0 && obj.wFerryClass == "");
                                } else if (this.RouteRID > 0 && string.IsNullOrEmpty(this.FerryClassCd)) {
                                    _resultCT = _allResultCT.FindAll(obj => obj.wRouteID == this.RouteRID && obj.wFerryClass == "");
                                    if (_resultCT == null || _resultCT.Count <= 0)
                                        _resultCT = _allResultCT.FindAll(obj => obj.wRouteID == this.RouteRID);
                                    if (_resultCT == null || _resultCT.Count <= 0)
                                        _resultCT = _allResultCT.FindAll(obj => obj.wRouteID <= 0 && obj.wFerryClass == "");
                                } else {
                                    _resultCT = _allResultCT.FindAll(obj => obj.wRouteID <= 0 && obj.wFerryClass == "");
                                }
                            }

                            List<GetUpdateFerryHelicopterTicketsCostResult> _resultCO = null;
                            _resultCO = _allResult.FindAll(obj => obj.wCalculateCostWay == "DP" && obj.wPrice == this.UnitPrice && obj.wRouteID == this.RouteRID);
                            if (_resultCO == null || _resultCO.Count <= 0)
                                _resultCO = _allResult.FindAll(obj => obj.wCalculateCostWay == "DP" && obj.wPrice == this.UnitPrice && obj.wRouteID <= 0);


                            if (_result != null && _resultCT != null) {
                                _result.AddRange(_resultCT);
                                _allResult = _result;
                            } else if (_result != null && _resultCT == null) {
                                _allResult = _result;
                            } else if (_result == null && _resultCT != null) {
                                _allResult = _resultCT;
                            } else {
                                _allResult = null;
                            }

                            if (_resultCO != null) {
                                if (_allResult == null) {
                                    _allResult = _resultCO;
                                } else {
                                    _allResult.AddRange(_resultCO);
                                }
                            }

                            if (_allResult?.Count > 0) {
                                result = _allResult.OrderByDescending(obj => obj.wUpdDt).FirstOrDefault();
                            }
                        }
                    }


                    bool _notSetCost = false;
                    if (BookingFerryResult != null && (BookingFerryResult.wBookingStatus == "P" || BookingFerryResult.wBookingStatus == null))
                        _notSetCost = true;

                    if (result != null && result.wCalculateCostWay != null) {
                        switch (result.wCalculateCostWay) {
                            //票價—稅 x 月息率 + 稅
                            case "FT":
                                if (_notSetCost) {
                                    // 單價
                                    decimal tmpUnitPrice = UnitPrice.GetValueOrDefault(0);
                                    //單票成本：[cost] = ([sellPrice] - [tax])*[rate] + [tax]
                                    decimal tmpUnitCost = (tmpUnitPrice - result.wTax) * result.wRate / 100 + result.wTax;
                                    //如果單價為0，成本也為0
                                    this.Cost = tmpUnitPrice == 0 ? 0 : (tmpUnitCost * Quantity.GetValueOrDefault(0));
                                }
                                break;

                            //手動輸入
                            case "ME":
                                if (_notSetCost) {
                                    this.Cost = result.wSellingAmt * this.Quantity.GetValueOrDefault(0);
                                }
                                break;

                            //每張回贈定額
                            case "RR":
                                if (_notSetCost) {
                                    // 單價
                                    decimal tmpUnitPrice = UnitPrice.GetValueOrDefault(0);
                                    // 單票成本： [cost] = [sellPrice] - [rebatePrice]
                                    decimal tmpUnitCost = tmpUnitPrice - result.wRebatePrice;
                                    //如果單價為0，成本也為0
                                    this.Cost = tmpUnitPrice == 0 ? 0 : (tmpUnitCost * this.Quantity.GetValueOrDefault(0));
                                }
                                break;

                            //根據不同票價而對應不同成本
                            case "DP":
                                if (_notSetCost) {
                                    this.Cost = Quantity.HasValue && Quantity.Value > 0 ? (result.wSellingAmt * Quantity.Value) : 0;
                                }
                                break;
                        }
                    } else {
                        this.Cost = 0;
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format(__errorMessageFormat, ParamIn.bActionType.ToString(), e.Message));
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
                            bLangCd = LoginInfo.wUsrSysLang,
                            bIp = LoginInfo.wCurrentIp
                        };
                        var _rp = await Task.Run(() => __repository.GetTicketPricing(_rt));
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
        #endregion

        #region CashTransfer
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
            var _result = pRecord as GetCashTransferLst_UserControlResult;
            ModelBase _param = new ModelBase() { bRowID = _result.RowID, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            CreatePopup(typeof(CashTransferDtlView), "", _param, true, ActionType.UPDATE);

            UcCashTransferVM.BookingRid = BookingFerryResult.wBookingRid;
            await UcCashTransferVM.LoadData();
        }

        private async void OpenRelatedCashTransfer() {
            if (BookingResult.RowID > 0) {
                var _item = new GetCashTransferByBookingResult() { wOutAgentCodeIn = BookingResult.wDebitAgentCodeIn, wCrtDt = BookingResult.wDebitDt };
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
        #endregion

        #region AdditonalExpense
        private async void AddAdditonalExpense() {
            if (BookingFerryResult.wBookingRid <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveFerryBookingFirst);
            } else {
                ModelBase _param = new ModelBase() { bData = Utils.SetAdditionalExpensesServiceCounter(UcStrCounterAndAccountVM, UcDebitDateVM, UcTravelPackageVM.wEventCodeRid), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "AdditionalExpenseDetails";
                _param.bRowID = BookingFerryResult.wBookingRid;
                _param.bMsg = "Ferry";
                CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.INSERT, true, false);

                this.LoadAdditionalExpenseDetailsCallback(await Task.Run(() => LoadAdditionalExpenseDetails(BookingFerryResult.wBookingRid)));
            }
        }

        private async void EditAdditonalExpense(object pRecord) {
            var _result = pRecord as AdditionalExpensesDetails;

            ModelBase _param = new ModelBase() { bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bPageActionType = "AdditionalExpenseDetails";
            _param.bRowID = _result.wBookingRefRid;
            _param.bMsg = "Ferry";
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.UPDATE, true, false);

            this.LoadAdditionalExpenseDetailsCallback(await Task.Run(() => LoadAdditionalExpenseDetails(BookingFerryResult.wBookingRid)));
        }

        private void DeleteAdditonalExpense(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "ADDITIONALEXPENSESLST");
            }
        }

        private async void OnDeleteAdditionalExpense(AdditionalExpensesDetails result) {
            // Check經手人，如果沒有，提示經手人錯誤
            long _wUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
            if (_wUpdBy <= 0) {
                ShowMessage(DialogType.Warning, Lang.global_msgMissActionCode);
            } else {
                var _rt = new ActionBookingAdditionalExpensesRt() {
                    bActionType = 'D',
                    bNonceToken = __nonceGuid,
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };
                _rt.pBookingResult = SetBookingResult(result, _wUpdBy);
                _rt.pAdditionalExpenseResult = SetAdditionalExpenseResult(result, _wUpdBy);
                _rt.pVoucherLst = null;

                var _rp = await Task.Run(() => __repository.ActionBookingAdditionalExpenses(_rt, result.wBookingRefRid, ActionType.DELETE));
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Additional Expenses Booking", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    this.LoadAdditionalExpenseDetailsCallback(await Task.Run(() => LoadAdditionalExpenseDetails(BookingFerryResult.wBookingRid)));
                }
            }
        }

        private SetBookingResult SetBookingResult(AdditionalExpensesDetails result, long pUpdBy) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRefRid,
                wCancelBy = pUpdBy,
                wUpdBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetAdditionalExpenseResult SetAdditionalExpenseResult(AdditionalExpensesDetails result, long pUpdBy) {
            return result == null ? null : new GetAdditionalExpenseResult() {
                RowID = result.RowID,
                wBookingRefRid = result.wBookingRefRid,
                wBookingStatus = string.Compare(result.wBookingStatus, "C", true) == 0 ? "RF" : "CL",
                wOldBookingStatus = result.wBookingStatus,
                wStatus = 'T',
                wIsUseBlackCard = result.wIsUseBlackCard,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now
            };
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
            // 未完成其他消费数量
            var _unCompletedCount = UcAdditionalExpensesLstVM?.AdditionalExpensesList?.Count(x => x.wBookingStatus == "P");
            if (_unCompletedCount > 0) {
                if (pDisplayMsg && BookingFerryResult.wBookingStatus == "C")
                    ShowMessage(DialogType.Information, string.Format(Lang.Msg_AdditionalExpensesInInProgress, _unCompletedCount));
                else
                    AddionalExpInProgressMsg = string.Format(Lang.Msg_AdditionalExpensesInInProgress, _unCompletedCount);
            } else
                AddionalExpInProgressMsg = string.Empty;
        }
        #endregion

        #region Passenger
        private void AddPassenger() {
            if (BookingResult.RowID > 0 && BookingFerryResult.wBookingRid > 0) {
                UcPassengerInfoModel _passModel = SetPassengerDetails(null, true);
                _passModel.GetPassengerDetailsResult.wPassengerSeqNo = (PassengerLst?.Max(x => x.wPassengerSeqNo) ?? 0) + 1;
                if ((_passModel.GetPassengerDetailsResult.wPassengerSeqNo ?? 0) <= 0)
                    _passModel.GetPassengerDetailsResult.wPassengerSeqNo = 1;

                ModelBase _param = new ModelBase() { bData = null, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "AddPassengerInfoPageGridDetails";
                LoadAgentData(UcStrCounterAndAccountVM.wAccountRequested, _passModel);
                _param.bData = _passModel;
                CreatePopup(typeof(UcPassengerInfoView), "", _param, true, ActionType.INSERT);

                if (_param.bPageActionType.Equals("AddPassengerInfoPageGridDetails") && _param.bData != null) {
                    SetPassengerLst(_param);
                    UpdatePassengerStatus(BookingFerryResult.wBookingStatus);
                }
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveHeliBookingFirst);
            }
        }

        private void EditPassenger(object pRecord) {
            var result = pRecord as GetPassengerByBookingRidResult;
            ModelBase _param = new ModelBase() { bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bRowID = result.wPersonRid;
            _param.bPageActionType = "UpdatePassengerInfoPageGridDetails";
            _param.bData = SetPassengerDetails(result, false);
            CreatePopup(typeof(UcPassengerInfoView), "", _param, true, ActionType.UPDATE);

            if (_param.bPageActionType.Equals("UpdatePassengerInfoPageGridDetails") && _param.bData != null) {
                SetPassengerLst(_param);
            }
        }

        private UcPassengerInfoModel SetPassengerDetails(GetPassengerByBookingRidResult pResult, bool pIsNew) {
            var _ucPassengerInfo = new UcPassengerInfoModel();

            _ucPassengerInfo.ReqAgentCode = UcStrCounterAndAccountVM.wAccountRequested;

            if (!pIsNew) {
                if (pResult != null) {
                    //Open Passenger Info Page from booking page to update data
                    _ucPassengerInfo.GetPassengerDetailsResult = pResult;
                    _ucPassengerInfo.PassengerBookingStatus = pResult.wPassengerBookingStatus;
                    _ucPassengerInfo.ReqAgentCodeIn = pResult.wRequesterAcc;
                    if (!string.IsNullOrEmpty(BookingResult?.wRefNo)) {
                        _ucPassengerInfo.BookingRefNo = string.Format("{0}-{1}", BookingResult.wRefNo, _ucPassengerInfo.GetPassengerDetailsResult.wPassengerSeqNo.ToString().PadLeft(3, '0'));
                    }

                    var _setPassengerTravelDocLst = new List<SetPassengerTravelDocResult>();
                    if (__setPassengerTravelDocLst != null)
                        _setPassengerTravelDocLst.AddRange(this.__setPassengerTravelDocLst?.Where(item => item.wSeqNo == pResult.wPassengerSeqNo));

                    _ucPassengerInfo.SetPassengerTravelDocResult = _setPassengerTravelDocLst;
                }
            } else {
                _ucPassengerInfo.GetPassengerDetailsResult = new GetPassengerByBookingRidResult {
                    RowID = 0,
                    wStatus = "A",
                    wCrtDt = RollsMary.Share.Utils.Now
                };
                _ucPassengerInfo.ReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested.TryParse<long>();
            }

            _ucPassengerInfo.wDebitDt = UcDebitDateVM.wDebitDate;
            _ucPassengerInfo.wExpDt = UcDebitDateVM.wExpenseDateTime;
            _ucPassengerInfo.BookingType = BookingType.FERRY;

            if (BookingFerryResult != null) {
                _ucPassengerInfo.BookingRid = BookingFerryResult.wBookingRid;
                _ucPassengerInfo.BookingStatus = BookingFerryResult.wBookingStatus;
                _ucPassengerInfo.PassengerBookingStatus = BookingFerryResult.wBookingStatus;
            }

            return _ucPassengerInfo;
        }

        private void SetPassengerLst(ModelBase pRtn) {
            var _setPassengerLst = this.__setPassengerLst ?? new List<GetPassengerDetailsResult>();

            var _passenger = pRtn.bData as UcPassengerInfoModel;
            if (_passenger != null) {
                // 刪除舊的緩存記錄
                if (_passenger.GetPassengerDetailsResult.RowID > 0) {
                    _setPassengerLst.Remove(_setPassengerLst.FirstOrDefault(x => x.RowID == _passenger.GetPassengerDetailsResult.RowID));
                    PassengerLst.Remove(PassengerLst.FirstOrDefault(x => x.RowID == _passenger.GetPassengerDetailsResult.RowID));
                } else if (PassengerLst.Count > 0) {
                    _setPassengerLst.Remove(_setPassengerLst.FirstOrDefault(x => x.wPassengerSeqNo == _passenger.GetPassengerDetailsResult.wPassengerSeqNo));
                    PassengerLst.Remove(PassengerLst.FirstOrDefault(x => x.wPassengerSeqNo == _passenger.GetPassengerDetailsResult.wPassengerSeqNo));
                }
                // 乘客編號
                _passenger.GetPassengerDetailsResult.wRefNo = Utils.GetPassengerRefNo(BookingFerryResult.wRefNo, _passenger.GetPassengerDetailsResult.wPassengerSeqNo);

                var _setPassenger = new GetPassengerDetailsResult() {
                    RowID = _passenger.GetPassengerDetailsResult.RowID <= 0 ? 0 : _passenger.GetPassengerDetailsResult.RowID,
                    wBookingRid = _passenger.GetPassengerDetailsResult.wBookingRid,
                    wClientTicketNo = "",
                    wRequesterAcc = _passenger.GetPassengerDetailsResult.wRequesterAcc,
                    wPersonRid = _passenger.GetPassengerDetailsResult.wPersonRid,
                    wRemark = _passenger.GetPassengerDetailsResult.wRemark,
                    wStatus = _passenger.GetPassengerDetailsResult.wStatus,
                    wCrtBy = _passenger.GetPassengerDetailsResult.wCrtBy,
                    wCrtDt = _passenger.GetPassengerDetailsResult.wCrtDt,
                    wUpdDt = _passenger.GetPassengerDetailsResult.wUpdDt,
                    wUpdBy = _passenger.GetPassengerDetailsResult.wUpdBy,
                    wType = _passenger.GetPassengerDetailsResult.wType,
                    wOtherReason = _passenger.GetPassengerDetailsResult.wOtherReason ?? string.Empty,
                    wIsWaiting = 'N',
                    wRouteRid = -1,
                    wPassengerSeqNo = _passenger.GetPassengerDetailsResult.wPassengerSeqNo,
                    wPassengerBookingStatus = _passenger.GetPassengerDetailsResult.wPassengerBookingStatus
                };

                _setPassengerLst.Add(_setPassenger);

                this.PassengerLst.Add(_passenger.GetPassengerDetailsResult);

                // 旅遊證件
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
            // 船票乘客沒有退款狀態
            //RefundBookingByPassengerStatus();
        }

        // 所有乘客都退款，大单自动退款
        //private void RefundBookingByPassengerStatus() {
        //    if (PassengerLst?.Count > 0) {
        //        if (PassengerLst.Any(x => x.wStatus == "A" && x.wPassengerBookingStatus == "RF")
        //            && PassengerLst.Count(x => x.wStatus == "A") == PassengerLst.Count(x => x.wStatus == "A" && x.wPassengerBookingStatus == "RF")) {
        //            Run_RefundCommand();
        //        }
        //    }
        //}

        private void DeletePassenger(object pRecord) {
            Check_ActionCodeProcess("DELPASSENGER", new ModelBase() { bData = pRecord }, "BOOKINGFERRYDTL");
        }

        private void OnDeletePassenger(GetPassengerByBookingRidResult result) {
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
        #endregion

        #region Ticket Allotment
        private void AddTicketAllotment() {
            if (BookingResult.RowID > 0) {
                ModelBase _param = new ModelBase();
                _param.bPageActionType = "BookingPageGridList";
                _param.bData = new GetAllotmentsofFerryRecordResult() { wTicketTypeCode = TicketType };
                CreatePopup(typeof(BookingFerryTicketsAllotmentView), "", _param, true);
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveFerryBookingFirst);
            }
        }

        private void AddTicketAllotmentLstData(ModelBase pRtn) {
            if (TicketAllotmentLst == null) {
                TicketAllotmentLst = new ObservableCollection<SetAllotmentTicketResult>();
                __oldTicketAllotmentLst = new ObservableCollection<SetAllotmentTicketResult>();
            }

            var result = pRtn?.bData as List<GetBookingFerryTicketsAllotmentLstResult>;
            if (result?.Any() == true) {
                foreach (var item in result.Where(item => !TicketAllotmentLst.Any(x => x.RowID == item.RowID))) {
                    var rt = new SetAllotmentTicketResult {
                        RowID = item.RowID,
                        wTicketNo = item.wTicketNo,
                        wCounterRid = 0,
                        wSvCtrName = item.wCounterCName,
                        wExpiryDate = item.wValidDate,
                        wTicketType = item.wTicketTypeCode,
                        wRouteRid = item.wRouteRid.GetValueOrDefault(0),
                        wRoute = item.wRoute,
                        wBookingClassCd = item.wFerryClassCode,
                        wAmount = (decimal)item.wAmount,
                        wTicketStatus = "I",
                        wCrtDt = item.wCrtDt, //船票配额创建时间不能修改
                        wCrtBy = item.wCrtBy, //船票票额创建者不能修改
                        wUpdDt = RollsMary.Share.Utils.Now
                    };

                    if (BookingFerryResult?.wBookingRid > 0)
                        rt.wBookingRid = BookingFerryResult.wBookingRid;

                    TicketAllotmentLst.Add(rt);
                }
            }
        }

        private void RemoveTicketAllotment(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "ALLOTMENTOFFERRYRECORDLST");
            }
        }

        private async void OnDeleteTicketAllotment(SetAllotmentTicketResult result) {
            if (result != null) {
                var ta = TicketAllotmentLst?.FirstOrDefault(x => x.RowID == result.RowID);
                if (ta != null) {
                    if (result.RowID == 0)
                        TicketAllotmentLst.Remove(ta);
                    else {
                        ta.wTicketStatus = "N";

                        // 刪除船票記錄，不需要保存大單，也不能影響到其他船票記錄， 只能刪除船票記錄本身，所以此處只需要偉船票記錄的數據
                        try {
                            var _rt = new ActionBookingFerryRt() {
                                bActionType = ParamIn.bActionType.ToString()[0],
                                bNonceToken = __nonceGuid,
                                bMainCompNo = LoginInfo.wCompMainNo,
                                bIp = LoginInfo.wCurrentIp
                            };
                            _rt.pAllotmentTicketLst = TicketAllotmentLst.ToArray();

                            var _rp = await Task.Run(() => __repository.ActionBookingFerry(_rt, ParamIn.bActionType));
                            if (_rp.msg == "OK") {
                                this.LoadAllotmentTicketCallback(await Task.Run(() => this.LoadAllotmentTicket(BookingFerryResult.wBookingRid)));
                            } else {
                                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Details", ParamIn.bActionType.ToString(), _rp.msg));
                            }
                        } catch (Exception e) {
                            ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
                        }
                    }
                }
            }
        }
        #endregion

        #region Voucher
        private void AddVoucher() {
            if (BookingResult.RowID > 0) {
                ModelBase _param = new ModelBase();
                _param.bFunctionCd = ViewModelCode.EVOUCHERLST;
                _param.bData = Utils.GeTempUsedVoucherNo(VoucherLst, UcAdditionalExpensesLstVM);
                CreatePopup(typeof(eVoucherLstView), "", _param, true);

                AddVoucherLstData(_param);
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveFerryBookingFirst);
            }
        }

        private void AddVoucherLstData(ModelBase pRtn) {
            var _lst = pRtn.bData as List<GetVoucherResult>;

            if (_lst?.Count > 0) {
                foreach (var item in _lst) {
                    var _voucher = new SeteVoucherResult {
                        wVoucherRid = item.RowID,
                        wBookingRid = BookingFerryResult.wBookingRid <= 0 ? 0 : BookingFerryResult.wBookingRid,
                        wVoucherNo = item.wVoucherRefNo.ToString(),
                        wVoucherType = item.wVoucherType,
                        wAmount = item.wVoucherValue,
                        wServiceCounterName = item.wCounterCName,
                        wServiceCounterRid = item.wCounterRID,
                        wLineGrp = item.wCorporateCName.IsNull(string.Empty),
                        wCurrCode = item.wVoucherCurrCode,
                        wRemark = item.wRemark,
                        wTicketType = item.wVoucherType,
                        wSeqNo = 1,
                        wStatus = "I",
                        wCrtDt = RollsMary.Share.Utils.Now,
                        wUpdDt = RollsMary.Share.Utils.Now
                    };

                    if (VoucherLst.FirstOrDefault(x => x.wVoucherRid == item.RowID) == null)
                        VoucherLst.Add(_voucher);
                }
            }
        }

        private void RemoveVoucher(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "VOUCHERLST");
            }
        }

        private void OnDeleteVoucher(SeteVoucherResult result) {
            if (result != null) {
                result.wStatus = "T";
                VoucherLst?.Remove(result);
            }
        }
        #endregion

        #region COMMAND FUNCTIONS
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

        #region Save Booking
        private async Task<bool> SaveBookingResult(long pUpdBy) {
            bool hasError = true;

            if (!this.IsBusy) {
                try {
                    // 如果沒有經手人，拋出異常
                    if (pUpdBy <= 0)
                        throw new ArgumentException(Lang.global_msgMissActionCode);

                    this.IsBusy = true;

                    if (string.IsNullOrWhiteSpace(BookingFerryResult.wBookingStatus))
                        BookingFerryResult.wBookingStatus = "P";

                    var _rt = new ActionBookingFerryRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bNonceToken = __nonceGuid,
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };

                    _rt.pBookingResult = this.SetBookingResult(BookingFerryResult.wBookingStatus, pUpdBy);
                    _rt.pBookingFerryResult = this.SetBookingFerryResult(BookingFerryResult.wBookingStatus, pUpdBy);
                    _rt.pTicketCollectionResult = this.SetTicketCollectionResult(BookingResult.RowID, pUpdBy);
                    _rt.pAllotmentTicketLst = this.SetTicketAllotmentResult(_rt.pBookingFerryResult.wBookingStatus, pUpdBy);
                    _rt.pVoucherLst = this.SetVoucherResult(_rt.pBookingFerryResult.wBookingStatus, pUpdBy);
                    _rt.pPassengerLst = this.SetPassengerResult(pUpdBy);
                    _rt.pPassengerTravelDocLst = this.SetPassengerTravelDocResult(pUpdBy);

                    //获取扣數櫃台的貨幣
                    _rt.pBookingFerryResult.wCurrCode = this.GetDebitCounterCurrrCode(_rt.pBookingResult.wDebitCounterRid);

                    //datime 转string 转到WCF 解决时区
                    _rt.pBookingResult.wCancelDate = _rt.pBookingResult.wCancelDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                    _rt.pBookingResult.wDepositDebitDate = _rt.pBookingResult.wDepositDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                    _rt.pBookingResult.wCancelDebitDate = _rt.pBookingResult.wCancelDebitDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                    _rt.pBookingResult.wDebitDate = _rt.pBookingResult.wDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                    _rt.pBookingResult.wExpDateTime = _rt.pBookingResult.wExpDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                    _rt.pBookingFerryResult.wDepartDtStr = _rt.pBookingFerryResult.wDepartDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                    _rt.pTicketCollectionResult.wCollDateTime = _rt.pTicketCollectionResult.wCollDate?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);

                    this.SetDefualtValue(_rt);

                    var _rp = await Task.Run(() => __repository.ActionBookingFerry(_rt, ParamIn.bActionType));
                    if (_rp.msg != "OK") {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Details", ParamIn.bActionType.ToString(), _rp.msg));
                    } else {
                        hasError = false;

                        long pBookingRid = _rp.wBookingRid;

                        if (pBookingRid > 0) {//For Insert case need to update the bookingid values, while updating it is not required
                            IsInitState = true;

                            await this.LoadData(pBookingRid);
                            await UpdateBookingData();

                            PaymentMethod = BookingFerryResult.wPaymentMethod;

                            IsVisAddMode = Visibility.Visible;
                            TaskSheetLstRt.pRelatedRid = pBookingRid;
                            TaskSheetLstRt.pRelatedType = "eBooking";

                            //Related Booking
                            GetDocumentByRefTableRt.pRefRID = pBookingRid;
                            GetDocumentByRefTableRt.pRefTable = "eBooking";

                            // Booking Related Expenses Transaction
                            UcBookingRelatedExpTranVM.BookingRid = pBookingRid;
                            UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                            UcBookingRelatedExpTranVM.Status = 'A';
                            UcBookingRelatedExpTranVM.LoadData();

                            UcCashTransferVM.BookingRid = pBookingRid;
                            await UcCashTransferVM.LoadData();

                            KeepOldBookingResult();
                            KeepOldBookingFerryResult();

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

            return hasError;
        }

        private SetBookingResult SetBookingResult(string pBookingStatus, long pUpdBy) {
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
                wCrtBy = BookingResult.RowID > 0 ? BookingResult.wCrtBy : pUpdBy,
                wCrtDt = BookingResult.RowID > 0 ? BookingResult.wCrtDt : RollsMary.Share.Utils.Now,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
                wUseTravelPkg = ((UcTravelPackageVM.IsUseTravelPackage)) ? 'Y' : 'N',
                wTravePkgRid = !UcTravelPackageVM.IsUseTravelPackage ? 0 : UcTravelPackageVM.wTravePkgRid.TryParse<long>(0),
                wEventCodeRid = ((UcTravelPackageVM.wEventCodeRid) == 0) ? 0 : UcTravelPackageVM.wEventCodeRid,
                wDeptFollwedCd = UcStrCounterAndAccountVM.wDeptFollwedCd.IsNull(string.Empty),
                wStaffTelephone = UcStrCounterAndAccountVM.wStaffTelephone.IsNull(string.Empty),
                wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? UcStrCounterAndAccountVM.wStaffFollwedRid : -1,
                wAsstBookerEmail = UcStrCounterAndAccountVM.wAsstBookerEmail.IsNull(string.Empty),
                wOwnerAuthTelephone = UcStrCounterAndAccountVM.wOwnerAuthTelephone.IsNull(string.Empty),
                wDepositAmt = BookingResult.wDepositAmt,
                wDepositDebitDt = BookingResult.wDepositDebitDt == null ? DateTime.Today : BookingResult.wDepositDebitDt,
                wGiftReasonCd = BookingResult.wGiftReasonCd ?? "",
                wBookingStatus = pBookingStatus,
                wCancelBy = BookingResult.wCancelBy,
                wCancelDebitDt = BookingResult.wCancelDebitDt,
                wCancelDt = BookingResult.wCancelDt,
                wCancelReasonCd = string.Empty,
                wOtherReason = string.Empty,
                wCoordinator = UcStrCounterAndAccountVM.wCoordinator,
                wIsUser = UcStrCounterAndAccountVM.IsUser ? 'Y' : 'N',
                wUser = UcStrCounterAndAccountVM.wUser,
                wProgramCentreRid = BookingResult.wProgramCentreRid,
            };

            if (new[] { "CL", "UQ", "RF" }.Contains(pBookingStatus)) {
                _bookingResult.wCancelBy = pUpdBy;
                _bookingResult.wCancelDt = UcDebitDateVM.wCancelDate;
                _bookingResult.wCancelDebitDt = UcDebitDateVM.wCancelDebitDate;

                _bookingResult.wOtherReason = UcDebitDateVM.wOtherReason ?? string.Empty;
                _bookingResult.wCancelReasonCd = new[] { "CL", "RF" }.Contains(pBookingStatus) ? UcDebitDateVM.wCancelReason : string.Empty;
            }

            return _bookingResult;
        }

        private GetBookingFerryResult SetBookingFerryResult(string pBookingStatus, long pUpdBy) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            return new GetBookingFerryResult {
                RowID = BookingFerryResult.RowID,
                wBookingRid = BookingFerryResult.wBookingRid,
                wTicketId = BookingFerryResult.wTicketId,
                wClassCd = FerryClassCd,
                wTicketType = TicketType,
                wPaymentMethod = PaymentMethod,
                wRouteRid = RouteRID,
                wDepartDt = BookingFerryResult.wDepartDt.GetValueOrDefault(),
                wCurrCode = BookingFerryResult.wCurrCode,
                wExpAmt = BookingFerryResult.wExpAmt,
                wQuantity = Quantity.HasValue ? Quantity.Value : 0,
                wTotalAmt = TotalAmount.HasValue ? TotalAmount.Value : 0,
                wCost = Cost,
                wRemark = BookingFerryResult.wRemark ?? string.Empty,
                wCrtBy = BookingFerryResult.RowID > 0 ? BookingFerryResult.wCrtBy : pUpdBy,
                wCrtDt = BookingFerryResult.RowID > 0 ? BookingFerryResult.wCrtDt : RollsMary.Share.Utils.Now,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
                wOrderNo = BookingFerryResult.wOrderNo,
                wReceiptNo = BookingFerryResult.wReceiptNo ?? string.Empty,
                wUnitAmt = UnitPrice.GetValueOrDefault(0),
                wStatus = 'A',
                wSeqNo = BookingFerryResult.wSeqNo,
                wBookingStatus = pBookingStatus,
                wUnqualifiedRid = BookingFerryResult.wUnqualifiedRid,
                wUseBlackCard = BookingFerryResult.wUseBlackCard != 'Y' ? 'N' : 'Y',
                wWaived = BookingFerryResult.wWaived != 'Y' ? 'N' : 'Y',
                wTravelAgencyRid = BookingFerryResult.wTravelAgencyRid,
                wOldBookingStatus = this.__oldBookingStatus, // 返回此值用来判断订单是否被其他用户做了状态转换操作（确认消费等）
                wURLType = URLTypeCd,
                wURLAddress = BookingFerryResult.wURLAddress ?? string.Empty
            };
        }

        private SetTicketCollectionResult SetTicketCollectionResult(long pBookingRid, long pUpdBy) {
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
                wCrtBy = TicketCollectionResult.wIsCollected == "true" ? (TicketCollectionResult.wCrtBy > 0 ? TicketCollectionResult.wCrtBy : pUpdBy) : 0,
                wUpdBy = TicketCollectionResult.wIsCollected == "true" ? pUpdBy : 0,
                wUpdDt = RollsMary.Share.Utils.Now,
                wCrtDt = RollsMary.Share.Utils.Now
            };
        }

        private SetAllotmentTicketResult[] SetTicketAllotmentResult(string pBookingStatus, long pUpdBy) {
            if (new[] { "CL", "UQ", "RF" }.Contains(pBookingStatus?.ToUpper()))
                TicketAllotmentLst?.Foreach(item => item.wTicketStatus = "N");

            //此处要更新经手人，否则会出现没有经手人的问题
            return TicketAllotmentLst?.Foreach(item => {
                item.wCrtBy = item.wCrtBy > 0 ? item.wCrtBy : pUpdBy;
                item.wUpdBy = pUpdBy;
                item.wUpdDt = RollsMary.Share.Utils.Now;
            }).ToArray();
        }

        private SeteVoucherResult[] SetVoucherResult(string pBookingStatus, long pUpdBy) {
            if (new[] { "CL", "UQ", "RF" }.Contains(pBookingStatus?.ToUpper()))
                VoucherLst?.Foreach(item => item.wStatus = "T");

            return VoucherLst?.Foreach(item => {
                item.wCrtBy = item.wCrtBy > 0 ? item.wCrtBy : pUpdBy;
                item.wUpdBy = pUpdBy;
                item.wUpdDt = RollsMary.Share.Utils.Now;
            }).ToArray();
        }

        private GetPassengerDetailsResult[] SetPassengerResult(long pUpdBy) {
            return this.__setPassengerLst?.Foreach(item => {
                item.wCrtBy = item.wCrtBy > 0 ? item.wCrtBy : pUpdBy;
                item.wCrtDt = item.wCrtDt != default(DateTime) ? item.wCrtDt : RollsMary.Share.Utils.Now;
                item.wUpdBy = pUpdBy;
                item.wUpdDt = RollsMary.Share.Utils.Now;
            }).ToArray();
        }

        private SetPassengerTravelDocResult[] SetPassengerTravelDocResult(long pUpdBy) {
            return this.__setPassengerTravelDocLst?.Foreach(item => {
                item.wUpdBy = pUpdBy.ToString();
                item.wUpdDt = RollsMary.Share.Utils.Now;
            }).ToArray();
        }

        private void SetDefualtValue(ActionBookingFerryRt rt) {
            var pBookingStatus = rt.pBookingFerryResult.wBookingStatus.ToUpper() ?? "P";

            if (new[] { "P", "RF", "CL", "UQ" }.Contains(pBookingStatus)) {
                rt.pBookingResult.wReqDepartment = (rt.pBookingResult.wReqDepartment ?? "") == "" ? "0" : rt.pBookingResult.wReqDepartment;
                rt.pBookingFerryResult.wPaymentMethod = rt.pBookingFerryResult.wPaymentMethod ?? "DA";
            }
        }
        #endregion

        #region Delete Booking
        private async Task<bool> DeleteBookingResult() {
            var hasError = true;

            try {
                // 檢查是否輸入經手人
                long _wUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
                if (_wUpdBy <= 0)
                    throw new ArgumentException(Lang.global_msgMissActionCode);

                this.IsBusy = true;

                var result = __oldBookingFerryResult;

                var _rt = new ActionBookingFerryRt() {
                    bActionType = 'D',
                    bNonceToken = __nonceGuid,
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };
                _rt.pBookingResult = SetBookingResult(result, _wUpdBy);
                _rt.pBookingFerryResult = SetBookingFerryResult(result, _wUpdBy);
                _rt.pAllotmentTicketLst = await LoadAllotmentTicket(result, _wUpdBy);
                _rt.pVoucherLst = null; // 傳空值，刪除所有使用的消費券

                var _rp = await Task.Run(() => __repository.ActionBookingFerry(_rt, ActionType.DELETE));
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Ferry Delete", _rp.msg));
                } else {
                    hasError = false;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Ferry Delete", e.Message));
            } finally {
                this.IsBusy = false;
            }

            return hasError;
        }

        private SetBookingResult SetBookingResult(GetBookingFerryByBookingRidResult result, long pUpdBy) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRid,
                wCancelBy = pUpdBy,
                wUpdBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetBookingFerryResult SetBookingFerryResult(GetBookingFerryByBookingRidResult result, long pUpdBy) {
            return result == null ? null : new GetBookingFerryResult {
                RowID = result.RowID,
                wBookingRid = result.wBookingRid,
                wBookingStatus = string.Compare(result.wBookingStatus, "C", true) == 0 ? "RF" : "CL",
                wOldBookingStatus = result.wBookingStatus, // 此值不能为空
                wStatus = 'T',
                wWaived = 'N',
                wUseBlackCard = 'N',
                wUpdBy = pUpdBy
            };
        }

        private async Task<SetAllotmentTicketResult[]> LoadAllotmentTicket(GetBookingFerryByBookingRidResult result, long pUpdBy) {
            var _rp = await Task.Run(() => this.LoadAllotmentTicket(result?.wBookingRid ?? 0));
            return _rp?.wLst?.Select(item => new SetAllotmentTicketResult {
                RowID = item.RowID,
                wBookingRid = item.wBookingRid,
                wTicketStatus = "N",
                wUpdDt = item.wUpdDt,
                wUpdBy = pUpdBy
            }).ToArray();
        }
        #endregion

        #region Copy Booking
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
                wTravePkgRid = !UcTravelPackageVM.IsUseTravelPackage ? 0 : UcTravelPackageVM.wTravePkgRid.TryParse<long>(0),
                wEventCodeRid = ((UcTravelPackageVM.wEventCodeRid) == 0) ? 0 : UcTravelPackageVM.wEventCodeRid,
                wDeptFollwedCd = UcStrCounterAndAccountVM.wDeptFollwedCd.IsNull(string.Empty),
                wStaffTelephone = UcStrCounterAndAccountVM.wStaffTelephone.IsNull(string.Empty),
                wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? UcStrCounterAndAccountVM.wStaffFollwedRid : -1,
                wAsstBookerEmail = UcStrCounterAndAccountVM.wAsstBookerEmail.IsNull(string.Empty),
                wOwnerAuthTelephone = UcStrCounterAndAccountVM.wOwnerAuthTelephone.IsNull(string.Empty),
                wDepositAmt = 0,
                wDepositDebitDt = DateTime.Now.Date,
                wCoordinator = UcStrCounterAndAccountVM.wCoordinator,
                wIsUser = UcStrCounterAndAccountVM.IsUser ? 'Y' : 'N',
                wUser = UcStrCounterAndAccountVM.wUser,
                wProgramCentreRid = BookingResult.wProgramCentreRid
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
                wRemark = BookingFerryResult.wRemark.IsNull(string.Empty),
                wOrderNo = BookingFerryResult.wOrderNo,
                wReceiptNo = BookingFerryResult.wReceiptNo ?? string.Empty,
                wUnitAmt = UnitPrice.HasValue ? UnitPrice.Value : 0,
                wStatus = 'A',
                wSeqNo = BookingFerryResult.wSeqNo,
                wBookingStatus = "",
                wUnqualifiedRid = BookingFerryResult.wUnqualifiedRid,
                wUseBlackCard = BookingFerryResult.wUseBlackCard == 'Y' ? 'Y' : 'N',
                wWaived = BookingFerryResult.wWaived == 'Y' ? 'Y' : 'N',
                wTravelAgencyRid = BookingFerryResult.wTravelAgencyRid,
                wURLType = URLTypeCd,
                wURLAddress = BookingFerryResult.wURLAddress.IsNull(string.Empty)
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
                    result.wCoordinator,
                    result.wIsUser,
                    result.wUser,
                    result.wAsstBookerEmail,
                    result.wDeptFollwedCd,
                    result.wStaffFollwedRid,
                    result.wStaffTelephone,
                    result.wOwnerAuthTelephone,
                    result.wDepositAmt
                );
            }
        }

        private void UpdateTicketCollectionByCopyData(SetTicketCollectionResult pTicketCollectionResult) {
            TicketCollectionResult.wCollRemark = pTicketCollectionResult.wCollRemark;
            TicketCollectionResult.wTicCollPoint = pTicketCollectionResult.wTicCollPoint;
            if (!string.IsNullOrEmpty(TicketCollectionResult.wTicCollPoint) && TicketCollectionPointLst?.Count > 0)
                SelectedTicCollPoint = TicketCollectionPointLst.FirstOrDefault(x => x.Key == TicketCollectionResult.wTicCollPoint);
        }
        #endregion

        #region PRIVATE FUNCTIONS

        private void SetExpAmt() {
            switch (PaymentMethod) {
                case "DA": //Debit in account
                case "ST-CASH": //Sun Travel-Cash
                case "ST-AP": //Sun Travel-Alipay
                case "ST-BT": //Sun Travel-Bank Transfer
                case "ST-CC": //Sun Travel-Credit Card
                case "ST-WC": // Sun Travel -WeChat
                case "PR": // Program
                    BookingFerryResult.wExpAmt = TotalAmount.GetValueOrDefault(0);
                    break;
                case "GC": //Gifts from company
                    BookingFerryResult.wExpAmt = TotalAmount.GetValueOrDefault(0);
                    break;
                default:
                    BookingFerryResult.wExpAmt = 0;
                    break;
            }
        }

        private async void SetProgramPaymentMethodValue() {
            var _programAgent = this.__programAgentLst?.FirstOrDefault(ma => ma.wAgentCodeIn == UcStrCounterAndAccountVM.UcAgentVM.wAgentCodeIn);
            if (_programAgent != null) {
                UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode = this.PRDebitAgentCode;
                UcStrCounterAndAccountVM.UcAgentVM1.wAgentCodeIn = null;
                await this.LoadProgramLst(_programAgent.wAgentCodeIn);
            } else {
                this.ProgramLst?.Clear();
            }

            this.SelectedProgram = this.ProgramLst?.Where(item => item.Key.TryParse<long>() > 0 && item.IsEnabled).FirstOrDefault();
        }

        private async Task UpdateBookingData() {
            if (BookingResult != null) {
                UcStrCounterAndAccountVM.IsEditMode = true;
                UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = "Y";
                UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = "Y";
                await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(
                    BookingResult.wDebitCounterRid,
                    BookingResult.wReqCounterRid,
                    BookingResult.wReqAgentCodeIn,
                    BookingResult.wDebitAgentCodeIn,
                    BookingResult.wAsstBooker,
                    BookingResult.wAssBookerTel,
                    BookingResult.wReqCustomerRid,
                    BookingResult.wReqDepartment,
                    BookingResult.wReqUserRid,
                    BookingResult.wDebitCustomerRid,
                    BookingResult.wApprovalAgentCodeIn,
                    BookingResult.wCoordinator,
                    BookingResult.wIsUser,
                    BookingResult.wUser,
                    BookingResult.wAsstBookerEmail,
                    BookingResult.wDeptFollwedCd,
                    BookingResult.wStaffFollwedRid,
                    BookingResult.wStaffTelephone,
                    BookingResult.wOwnerAuthTelephone,
                    BookingResult.wDepositAmt,
                    BookingResult.wDepositDebitDt);
                UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = string.Empty;
                UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = string.Empty;

                UcDebitDateVM.wDebitDate = BookingResult.wDebitDt;
                UcDebitDateVM.wExpenseDateTime = BookingResult.wExpDateTime.TryParse<DateTime>(BookingResult.wExpDt);
                UcDebitDateVM.wCancelDate = BookingResult.wCancelDt;
                UcDebitDateVM.wCancelDebitDate = BookingResult.wCancelDebitDt;
                UcDebitDateVM.wCancelReason = BookingResult.wCancelReasonCd;
                UcDebitDateVM.wOtherReason = BookingResult.wOtherReason;

                UcTravelPackageVM.wTravePkgRid = BookingResult.wTravePkgRid.ToString();
                UcTravelPackageVM.IsUseTravelPackage = BookingResult.wUseTravelPkg == 'Y' ? true : false;
                UcTravelPackageVM.wEventCodeRid = BookingResult.wEventCodeRid;
                if (UcTravelPackageVM?.EventCodeLst?.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0)
                    UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.FirstOrDefault(x => x.Key == UcTravelPackageVM.wEventCodeRid.ToString());
            }
        }

        private async Task UpdateBookingDetailByTravelPkg(ActionBookingTravelPkgRt pTravelPkg) {
            var pBookingResult = pTravelPkg?.pBookingResult;

            if (pBookingResult != null) {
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
                    pBookingResult.wCoordinator,
                    pBookingResult.wIsUser,
                    pBookingResult.wUser,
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
                UcDebitDateVM.wOtherReason = pBookingResult.wOtherReason.IsNull(string.Empty);
            }
        }

        private void UpdatePassengerStatus(string pBookingStatus) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            var passengerBookingStatus = new[] { "CL", "UQ", "RF" }.Contains(pBookingStatus) ? "CL" : pBookingStatus;
            this.PassengerLst?.Where(item => item.wStatus == "A" && item.wPassengerBookingStatus != "DL")?.Foreach(item => item.wPassengerBookingStatus = passengerBookingStatus);
            this.__setPassengerLst?.Where(item => item.wStatus == "A" && item.wPassengerBookingStatus != "DL")?.Foreach(item => item.wPassengerBookingStatus = passengerBookingStatus);
        }

        private void CalculateTotalAmt() {
            TotalAmount = UnitPrice > 0 && Quantity > 0 ? (UnitPrice * Quantity) : 0;
        }

        private void SetDefaultValueForTravelPkg() {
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

        private void LockUnLockFields(string pBookingStatus) {
            /* ----- Grid Visibility Common Code Started ----- */
            UpdateGridVisibilityHandler(pBookingStatus);
            //ucAdditionalExpensesLstVM.IsVisibleAddAdditionalExpBtn = AdditionalExpGridStatusHandler.AddVisibility;
            //ucAdditionalExpensesLstVM.IsVisibleDeleteAdditionalExpBtn = AdditionalExpGridStatusHandler.DeleteVisibility;
            //ucAdditionalExpensesLstVM.IsVisibleEditAdditionalExpBtn = AdditionalExpGridStatusHandler.EditVisibility;

            IsReceiptShow = false;
            IsNotCancelled = true;

            if (ParamIn.bActionType == ActionType.UPDATE)
                this.SetCopyButtonVisible();

            #region Booking Related Expenses Transaction
            UcBookingRelatedExpTranVM.IsVisible = true;
            #endregion

            if (string.IsNullOrEmpty(pBookingStatus)) {
                IsPaymentInProgress = true;
                IsBookingCompleted = true;
                IsCurrency = true;
                IsReceiptShow = true;

                return;
            }

            if (pBookingStatus.ToLower().Equals("p")) { // In progress
                IsCurrency = false;
                //Service Counter Fields
                UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = true;
                UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true;
                UcStrCounterAndAccountVM.IsAccReqEnable = true;
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = this.PaymentMethod != "PR";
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
                IsPaymentMethod_DC = (this.SelectedProgram?.Key).TryParse<long>() <= 0;
                IsProgramIDEnabled = true;
            } else if (pBookingStatus.ToLower().Equals("c")) { // Completed
                IsCurrency = false;
                IsPaymentInProgress = false;
                IsPaymentMethod_DC = false;
                IsBookingCompleted = true;
                IsClientEnable = false;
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
                IsProgramIDEnabled = false;
            } else if (pBookingStatus.ToLower().Equals("cl") || pBookingStatus.ToLower().Equals("rf")) {
                IsCurrency = false;
                IsNotCancelled = false;
                IsPaymentInProgress = false;
                IsPaymentMethod_DC = false;
                IsBookingCompleted = false;
                IsClientEnable = false;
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
                if (pBookingStatus.ToLower().Equals("rf")) {
                    UcDebitDateVM.IsCancelDebitVisible = true;
                }
                IsAdditionalEnable = true;
                IsProgramIDEnabled = false;
            } else if (pBookingStatus.ToLower().Equals("uq")) {
                IsCurrency = false;
                IsNotCancelled = false;
                IsPaymentInProgress = false;
                IsPaymentMethod_DC = false;
                IsBookingCompleted = false;
                IsClientEnable = false;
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
                IsProgramIDEnabled = false;
            } else if (pBookingStatus.ToLower().Equals("dl")) {
                IsCounterViewEnable = false;
                IsBookingEnable = false;
                IsTicketEnable = false;
                IsClientEnable = false;

                IsAdditionalEnable = false;
                IsTicketAllotmenEnable = false;
                IsRelatedDocumentEnable = false;
                IsBookingRelatedEnable = false;
                IsProgramIDEnabled = false;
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
                IsProgramIDEnabled = false;
            }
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
            __oldBookingFerryResult.wURLType = URLTypeCd;
            __oldBookingFerryResult.wURLAddress = BookingFerryResult.wURLAddress;
        }
        #endregion

        #region Validate Or Compare
        private bool BeforeSaveBookingResult() {
            if (!ValidateAutoComplete()) return false;

            this.SetBookingResult();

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
                if ((PaymentMethod == "GC" || PaymentMethod == "GC0") && tempStatus == "C" && UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingFerry, " " + Lang.wStaffReqForBooking)));
                    return false;
                }
                if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wCoordinator))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingFerry, " " + Lang.wCoordinator)));
                    return false;
                } else if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wUser))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingFerry, " " + Lang.wUser)));
                    return false;
                } else if (string.IsNullOrWhiteSpace(URLTypeCd)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingFerry, " " + Lang.wURLType)));
                    return false;
                } else if ((URLTypeCd == "QRCODE" || URLTypeCd == "LETTER") && string.IsNullOrWhiteSpace(BookingFerryResult.wURLAddress)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingFerry, " " + Lang.wURLAddress)));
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
                } else if (PaymentMethod == "PR" && BookingResult.wProgramCentreRid <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingFerry, " " + Lang.wProgramID)));
                    return false;
                }
            }

            if (this.PaymentMethod == "PR" && UcStrCounterAndAccountVM.UcAgentVM1.AgentData?.wAgentCode_Old != this.PRDebitAgentCode) {
                ShowMessage(DialogType.Caution, Lang.msgProgramPayDebitAgentError);
                return false;
            }

            if (!string.IsNullOrEmpty(TicketType) && TicketType.Trim() == "CT" && Cost < 0 && tempStatus != "CL" && tempStatus != "UQ" && tempStatus != "RF") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingFerry, " " + Lang.wUnitPrice + Lang.wCannotLessThan + Lang.wRebatePrice)));
                return false;
            }
            // Check for availability of of existing Account Clients
            return true;
        }

        private void SetBookingResult() {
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
            BookingResult.wDepositDebitDt = (DateTime)UcStrCounterAndAccountVM.wDepositDebitDate;
            BookingResult.wCoordinator = UcStrCounterAndAccountVM.wCoordinator;
            BookingResult.wIsUser = UcStrCounterAndAccountVM.IsUser ? 'Y' : 'N';
            BookingResult.wUser = UcStrCounterAndAccountVM.wUser;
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
            // Program ID
            if (SelectedProgram == null) {
                if (!string.IsNullOrWhiteSpace(ProgramName)) {
                    SelectedProgram = ProgramLst?.FirstOrDefault(item => item.Title == ProgramName);
                    if (SelectedProgram == null) {
                        ProgramName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgProgramIDError);
                        return false;
                    }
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
            if ((__oldTicketCollectionResult == null || __oldTicketCollectionResult == default(GetTicketCollectionByBookingRidResult)) && TicketCollectionResult == null)
                return false;
            else if ((__oldTicketCollectionResult != null && __oldTicketCollectionResult.wCollRemark != TicketCollectionResult.wCollRemark) || (__oldTicketCollectionResult == null && !string.IsNullOrWhiteSpace(TicketCollectionResult.wCollRemark)))
                return true;
            else if ((__oldTicketCollectionResult != null && __oldTicketCollectionResult.wIsCollected != TicketCollectionResult.wIsCollected) || (__oldTicketCollectionResult == null && !string.IsNullOrWhiteSpace(TicketCollectionResult.wIsCollected)))
                return true;
            else if ((__oldTicketCollectionResult != null && __oldTicketCollectionResult.wTicCollPoint != TicketCollectionResult.wTicCollPoint) || (__oldTicketCollectionResult == null && !string.IsNullOrWhiteSpace(TicketCollectionResult.wTicCollPoint)))
                return true;
            return false;
        }

        private bool IsVoucherChanged() {
            // Voucher check
            if (VoucherLst == null && __oldVoucherLst == null) {

            } else if (VoucherLst == null && __oldVoucherLst != null) {
                return true;
            } else if (VoucherLst != null && __oldVoucherLst == null) {
                return true;
            } else if (VoucherLst.Count != __oldVoucherLst.Count) {
                return true;
            } else if (VoucherLst.Any(item => item.RowID <= 0)) {
                return true;
            }

            return false;
        }
        #endregion
    }
}