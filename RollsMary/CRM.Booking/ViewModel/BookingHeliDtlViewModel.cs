using CRM.Booking.BookingReceipt;
using CRM.Booking.BookingService;
using CRM.Booking.Helper;
using CRM.Booking.Model;
using CRM.Booking.Provider;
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
using System.Collections;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace CRM.Booking.ViewModel {

    internal class BookingHeliDtlViewModel : BookingBase {
        #region CLEANUP
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcStrCounterAndAccountVM != null) {
                _UcStrCounterAndAccountVM.PropertyChanged -= _UcStrCounterAndAccountVM_PropertyChanged;
                _UcStrCounterAndAccountVM.UcAgentVM.PropertyChanged -= _UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                _UcStrCounterAndAccountVM.Cleanup();
            }
            if (__ucAdditionalExpensesLstVM != null) {
                __ucAdditionalExpensesLstVM.PropertyChanged -= __ucAdditionalExpensesLstVM_PropertyChanged;
                __ucAdditionalExpensesLstVM.Cleanup();
            }
            if (_UCDebitDateVM != null) {
                _UCDebitDateVM.Cleanup();
            }
            if (__ucTaskSheetLstViewModel != null) {
                __ucTaskSheetLstViewModel.PropertyChanged -= __ucTaskSheetLstViewModel_PropertyChanged;
                __ucTaskSheetLstViewModel.Cleanup();
                __ucTaskSheetLstViewModel = null;
            }
            if (__ucTravelPackageVM != null) {
                __ucTravelPackageVM.Cleanup();
            }
            if (__ucDocumentLstViewModel != null) {
                __ucDocumentLstViewModel.Cleanup();
                __ucDocumentLstViewModel = null;
            }
            if (__ucCashTransferVM != null) {
                __ucCashTransferVM.PropertyChanged -= __ucCashTransferVM_PropertyChanged;
                __ucCashTransferVM.Cleanup();
                __ucCashTransferVM = null;
            }

            if (__ucBookingRelatedExpTranLstVM != null)
                __ucBookingRelatedExpTranLstVM.PropertyChanged -= __ucBookingRelatedExpTranLstVM_PropertyChanged;

            #region Booking Related Expenses Transaction
            if (__ucBookingRelatedExpTranLstVM != null) {
                __ucBookingRelatedExpTranLstVM.Cleanup();
                __ucBookingRelatedExpTranLstVM = null;
            }
            #endregion Booking Related Expenses Transaction
            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BookingHeliDtlViewModel>(TypeKey);
            /******************************************************/
        }

        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private ActionBookingHeliRt ActionBookingHelicopterResultDataCopy;
        private AdditionalExpensesDetails __additionalExpensesDetails;
        private bool __isChangeOrderForSMS = false;
        // Change Order
        private bool __isPassengerInfoCO = false;
        // Refund
        private bool __isPassengerInfoRF = false;
        private IBookingRepository __repository;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __originalbookingStatus = string.Empty;
        private string __personRid;
        private string __personRidCO;
        private string __personRidRF;
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        private ActionBookingHeliRt __actionBookingHelicopterResultData;
        public ActionBookingHeliRt ActionBookingHelicopterResultData {
            get { return __actionBookingHelicopterResultData; }
            set {
                Set(() => ActionBookingHelicopterResultData, ref __actionBookingHelicopterResultData, value);
            }
        }

        private ActionBookingHeliRt __actionBookingheliResultData;
        public ActionBookingHeliRt ActionBookingheliResultData {
            get { return __actionBookingheliResultData; }
            set {
                Set(() => ActionBookingheliResultData, ref __actionBookingheliResultData, value);
            }
        }

        private ActionBookingHeliRt __oldactionBookingHelicopterResultData;
        public ActionBookingHeliRt OldActionBookingHelicopterResultData {
            get { return __oldactionBookingHelicopterResultData; }
            set {
                Set(() => OldActionBookingHelicopterResultData, ref __oldactionBookingHelicopterResultData, value);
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

        private AdditionalExpensesModel __additionalExpensesDtl;
        public AdditionalExpensesModel AdditionalExpensesDtl {
            get {
                return __additionalExpensesDtl;
            }
            set {
                Set(() => AdditionalExpensesDtl, ref __additionalExpensesDtl, value);
                RaisePropertyChanged("AdditionalExpensesDtl");
            }
        }

        private bool __changeOrderCount;
        public bool ChangeOrderCount {
            get { return this.__changeOrderCount; }
            set {
                Set(() => ChangeOrderCount, ref __changeOrderCount, value);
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

        private bool __isChangeOrderEnable;
        public bool IsChangeOrderEnable {
            get { return this.__isChangeOrderEnable; }
            set {
                Set(() => IsChangeOrderEnable, ref __isChangeOrderEnable, value);
            }
        }

        private bool __isCharteredFlight;
        public bool IsCharteredFlight {
            get { return __isCharteredFlight; }
            set {
                Set(() => IsCharteredFlight, ref __isCharteredFlight, value);
                bool _res = UpdateCharteredFlight();
                if (!_res) {
                    Set(() => IsCharteredFlight, ref __isCharteredFlight, !value);
                }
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

        private bool __isDisplayHandlingFee;
        public bool IsDisplayHandlingFee {
            get { return this.__isDisplayHandlingFee; }
            set {
                Set(() => IsDisplayHandlingFee, ref __isDisplayHandlingFee, value);
            }
        }

        private bool __isEnable;
        public bool IsEnable {
            get { return __isEnable; }
            set {
                Set(() => IsEnable, ref __isEnable, value);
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
        private bool __isPaymentMethod_DC = true;
        public bool IsPaymentMethod_DC {
            get { return this.__isPaymentMethod_DC; }
            set {
                Set(() => IsPaymentMethod_DC, ref __isPaymentMethod_DC, value);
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

        private bool __isRouteAndDateEnabled;
        public bool IsRouteAndDateEnabled {
            get { return __isRouteAndDateEnabled; }
            set {
                Set(() => IsRouteAndDateEnabled, ref __isRouteAndDateEnabled, value);
            }
        }

        private bool __isShowGrid;
        public bool IsShowGrid {
            get { return __isShowGrid; }
            set {
                Set(() => IsShowGrid, ref __isShowGrid, value);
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

        private DateTime __wDepartDt;
        public DateTime wDepartDt {
            get { return __wDepartDt; }
            set {
                if (Set(() => wDepartDt, ref __wDepartDt, value)) {
                    GetPriceCostAndHandlingFee();
                    //直升機，處理中狀態，包機更改行程，修改了大單的出發日期，客戶資料那裡的出發日期要跟著變化
                    // 不能在save那里设置 因为客户会可能修改日期后直接确认消费
                    if ((OldActionBookingHelicopterResultData?.pBookingHeliResult?.wBookingStatus ?? "P") == "P"
                    || (ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus == "CO" && ActionBookingHelicopterResultData.pBookingHeliResult.wIsCharteredFlight == 'Y'))
                        ActionBookingHelicopterResultData?.pPassengerDetailsResult?.Foreach(x => x.wTakeOffDt = value);
                }
            }
        }

        private decimal __cost;
        public decimal Cost {
            get { return __cost; }
            set {
                Set(() => Cost, ref __cost, value);
            }
        }

        private decimal __totalAmount;
        public decimal TotalAmount {
            get { return __totalAmount; }
            set {
                Set(() => TotalAmount, ref __totalAmount, value);
                switch (PaymentMethod) {
                    case "DA": //Debit in account
                    case "GC": //Gifts from company
                    case "ST-CASH": //Sun Travel-Cash
                    case "ST-AP": //Sun Travel-Alipay
                    case "ST-BT": //Sun Travel-Bank Transfer
                    case "ST-CC": //Sun Travel-Credit Card
                        ActionBookingHelicopterResultData.pBookingHeliResult.wExpAmt = TotalAmount;
                        break;

                    default:
                        ActionBookingHelicopterResultData.pBookingHeliResult.wExpAmt = 0;
                        break;
                }
            }
        }

        private decimal __unitPrice;
        public decimal UnitPrice {
            get { return this.__unitPrice; }
            set {
                Set(() => UnitPrice, ref __unitPrice, value);
                CalculateTotalAmt();
            }
        }

        private GetBookingHeliResult __BookingHeliResultData;
        public GetBookingHeliResult BookingHeliResultData {
            get { return __BookingHeliResultData; }
            set {
                Set(() => BookingHeliResultData, ref __BookingHeliResultData, value);
            }
        }

        private GetBookingResult __BookingResultData;
        public GetBookingResult BookingResultData {
            get { return __BookingResultData; }
            set {
                Set(() => BookingResultData, ref __BookingResultData, value);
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

        private GetHeliDetailsByPackageIdResult __getHeliDetailsByPackageIdResultData;
        public GetHeliDetailsByPackageIdResult GetHeliDetailsByPackageIdResultData {
            get {
                if (__getHeliDetailsByPackageIdResultData == null) {
                    __getHeliDetailsByPackageIdResultData = new GetHeliDetailsByPackageIdResult();
                }
                return __getHeliDetailsByPackageIdResultData;
            }
            set {
                Set(() => GetHeliDetailsByPackageIdResultData, ref __getHeliDetailsByPackageIdResultData, value);
            }
        }

        private GetPriceCostAndHandlingFeeResult __getPriceCostAndHandlingFeeResult;
        public GetPriceCostAndHandlingFeeResult GetPriceCostAndHandlingFeeResult {
            get { return __getPriceCostAndHandlingFeeResult; }
            set {
                Set(() => GetPriceCostAndHandlingFeeResult, ref __getPriceCostAndHandlingFeeResult, value);
            }
        }

        private GetTaskSheetLst_Base_ShareRt __taskSheetLstRt;
        public GetTaskSheetLst_Base_ShareRt TaskSheetLstRt {
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstViewModel.TaskSheetLstRt); }
        }

        private HeliLocationSuggestionProvider __supplierSuggestionProvider;
        public HeliLocationSuggestionProvider SupplierSuggestionProvider {
            get { return __supplierSuggestionProvider; }
            set { Set(() => SupplierSuggestionProvider, ref __supplierSuggestionProvider, value); }
        }

        private ObservableCollection<Option> __supplierLst;
        public ObservableCollection<Option> SupplierLst {
            get { return __supplierLst; }
            set {
                Set(() => SupplierLst, ref __supplierLst, value);
                this.SupplierSuggestionProvider = new HeliLocationSuggestionProvider(value);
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

        private int __handlingFee;
        public int HandlingFee {
            get { return this.__handlingFee; }
            set {
                Set(() => HandlingFee, ref __handlingFee, value);
            }
        }

        private int __quantity;
        public int Quantity {
            get { return this.__quantity; }
            set {
                Set(() => Quantity, ref __quantity, value);
                CalculateTotalAmt();
                UpdatePriceAndCost();
            }
        }

        private List<AirTicketChangeModel> __ChangePassengerActionLst;
        public List<AirTicketChangeModel> ChangePassengerActionLst {
            get {
                return __ChangePassengerActionLst;
            }
            set {
                Set(() => ChangePassengerActionLst, ref __ChangePassengerActionLst, value);
            }
        }

        private List<long> __editedPassInfoLst;
        public List<long> EditedPassInfoLst {
            get {
                if (__editedPassInfoLst == null)
                    __editedPassInfoLst = new List<long>();

                return __editedPassInfoLst;
            }
            set { __editedPassInfoLst = value; }
        }

        private List<Option> _heliStatusLst;
        public List<Option> HeliStatusLst {
            get { return this._heliStatusLst; }
            set {
                Set(() => HeliStatusLst, ref _heliStatusLst, value);
            }
        }

        private long __routeRID;
        public long RouteRID {
            get { return __routeRID; }
            set {
                Set(() => RouteRID, ref __routeRID, value);
                GetPriceCostAndHandlingFee();
                //直升機，處理中狀態，包機更改行程，修改了大單的出發日期，客戶資料的航線要跟著變化
                // 不能在save那里设置 因为客户会可能修改航線后直接确认消费
                if ((OldActionBookingHelicopterResultData?.pBookingHeliResult?.wBookingStatus ?? "P") == "P"
                     || (ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus == "CO" && ActionBookingHelicopterResultData.pBookingHeliResult.wIsCharteredFlight == 'Y'))
                    ActionBookingHelicopterResultData?.pPassengerDetailsResult?.Foreach(x => x.wRouteRid = value);
            }
        }

        private ObservableCollection<GetPassengerDetailsByBookingId_BookingResult> __getPassengerDetailsByBookingIdResult;
        public ObservableCollection<GetPassengerDetailsByBookingId_BookingResult> GetPassengerDetailsByBookingIdResult {
            get { return this.__getPassengerDetailsByBookingIdResult; }
            set {
                Set(() => GetPassengerDetailsByBookingIdResult, ref __getPassengerDetailsByBookingIdResult, value);
            }
        }

        private ObservableCollection<GetPassengerDetailsByBookingId_BookingResult> __originalGetPassengerDetailsByBookingIdResult;
        public ObservableCollection<GetPassengerDetailsByBookingId_BookingResult> OriginalGetPassengerDetailsByBookingIdResult {
            get { return __originalGetPassengerDetailsByBookingIdResult; }
            set {
                Set(() => OriginalGetPassengerDetailsByBookingIdResult, ref __originalGetPassengerDetailsByBookingIdResult, value);
            }
        }

        private ObservableCollection<Option> __giftReasonLst;
        public ObservableCollection<Option> GiftReasonLst {
            get { return this.__giftReasonLst; }
            set {
                Set(() => GiftReasonLst, ref __giftReasonLst, value);
            }
        }

        private ObservableCollection<Option> _currencyLst;
        public ObservableCollection<Option> CurrencyLst {
            get { return this._currencyLst; }
            set {
                Set(() => CurrencyLst, ref _currencyLst, value);
            }
        }

        private ObservableCollection<Option> _locationLst;
        public ObservableCollection<Option> LocationLst {
            get { return this._locationLst; }
            set {
                Set(() => LocationLst, ref _locationLst, value);
            }
        }

        private ObservableCollection<Option> _paymentMethodLst;
        public ObservableCollection<Option> PaymentMethodLst {
            get { return this._paymentMethodLst; }
            set {
                Set(() => PaymentMethodLst, ref _paymentMethodLst, value);
            }
        }

        private HeliRouteSuggestionProvider __routeSuggestionProvider;
        public HeliRouteSuggestionProvider RouteSuggestionProvider {
            get { return __routeSuggestionProvider; }
            set { Set(() => RouteSuggestionProvider, ref __routeSuggestionProvider, value); }
        }

        private ObservableCollection<Option> _routeLst;
        public ObservableCollection<Option> RouteLst {
            get { return this._routeLst; }
            set {
                Set(() => RouteLst, ref _routeLst, value);
                this.RouteSuggestionProvider = new HeliRouteSuggestionProvider(value);
            }
        }

        private ObservableCollection<SeteVoucherResult> __oldVoucherLstData;
        public ObservableCollection<SeteVoucherResult> OldVoucherLstData {
            get { return __oldVoucherLstData; }
            set { Set(() => OldVoucherLstData, ref __oldVoucherLstData, value); }
        }

        private ObservableCollection<SeteVoucherResult> __RemoveVoucherLstData;
        public ObservableCollection<SeteVoucherResult> RemoveVoucherLstData {
            get { return __RemoveVoucherLstData; }
            set { Set(() => RemoveVoucherLstData, ref __RemoveVoucherLstData, value); }
        }

        private ObservableCollection<SeteVoucherResult> __VoucherLstData;
        public ObservableCollection<SeteVoucherResult> VoucherLstData {
            get { return __VoucherLstData; }
            set { Set(() => VoucherLstData, ref __VoucherLstData, value); }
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
                if (ActionBookingHelicopterResultData != null && ActionBookingHelicopterResultData.pBookingHeliResult != null) {
                    ActionBookingHelicopterResultData.pBookingHeliResult.wBookingLocation = value != null ? value.Key : string.Empty;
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

        private string __chargeGuid { get; set; }

        private string __createdBy;
        public string CreatedBy {
            get { return __createdBy; }
            set {
                Set(() => CreatedBy, ref __createdBy, value);
            }
        }

        private string CurrentLineGrp {
            get { return string.IsNullOrEmpty(LoginInfo.wLineGrp) ? " " : LoginInfo.wLineGrp; }
        }

        private string __heliCopterBookingStatus;
        public string HeliCopterBookingStatus {
            get { return __heliCopterBookingStatus; }
            set {
                Set(() => HeliCopterBookingStatus, ref __heliCopterBookingStatus, value);
            }
        }

        private string __paymentMethod;
        public string PaymentMethod {
            get { return __paymentMethod; }
            set {
                Set(() => PaymentMethod, ref __paymentMethod, value);
                switch (PaymentMethod) {
                    case "DC":
                    case "BT":
                    case "CASH":
                    case "AP": //Alipay
                    case "OS": //Oversea
                        ActionBookingHelicopterResultData.pBookingHeliResult.wExpAmt = 0;
                        break;

                    case "DA": //Debit in account
                    case "ST-CASH": //Sun Travel-Cash
                    case "ST-AP": //Sun Travel-Alipay
                    case "ST-BT": //Sun Travel-Bank Transfer
                    case "ST-CC": //Sun Travel-Credit Card
                        ActionBookingHelicopterResultData.pBookingHeliResult.wExpAmt = TotalAmount;
                        break;

                    case "GC": //Gifts from company
                        ActionBookingHelicopterResultData.pBookingHeliResult.wExpAmt = TotalAmount;
                        break;

                    case "TP":
                        ActionBookingHelicopterResultData.pBookingHeliResult.wExpAmt = 0;
                        break;

                    default:
                        ActionBookingHelicopterResultData.pBookingHeliResult.wExpAmt = 0;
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
                    ActionBookingHelicopterResultData.pBookingResult.wGiftReasonCd = "";
                }
            }
        }

        private string __statusName;
        public string StatusName {
            get { return GetStatus(__statusName); }
            set {
                Set(() => StatusName, ref __statusName, value);
            }
        }

        private string __ticketNo;
        public string TicketNo {
            get { return __ticketNo; }
            set {
                Set(() => TicketNo, ref __ticketNo, value);
            }
        }

        private string __ticketType;
        public string TicketType {
            get { return __ticketType; }
            set {
                Set(() => TicketType, ref __ticketType, value);
            }
        }
        private string __routeName;
        public string RouteName {
            get { return __routeName; }
            set {
                Set(() => RouteName, ref __routeName, value);
            }
        }
        private string __supplierName;
        public string SupplierName {
            get { return __supplierName; }
            set {
                Set(() => SupplierName, ref __supplierName, value);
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

        private UcDebitDateViewModel _UCDebitDateVM;
        public UcDebitDateViewModel UCDebitDateVM {
            get {
                //Load when using control
                if (_UCDebitDateVM == null) {
                    _UCDebitDateVM = new UcDebitDateViewModel();
                    _UCDebitDateVM.PropertyChanged += _UCDebitDateVM_PropertyChanged;
                }
                return _UCDebitDateVM;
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

        private UcStrCounterAndAccountViewModel _UcStrCounterAndAccountVM;
        public UcStrCounterAndAccountViewModel UcStrCounterAndAccountVM {
            get {
                //Load when using control
                if (_UcStrCounterAndAccountVM == null) {
                    _UcStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Visible, false, false);
                    _UcStrCounterAndAccountVM.PropertyChanged += _UcStrCounterAndAccountVM_PropertyChanged;
                    _UcStrCounterAndAccountVM.UcAgentVM.PropertyChanged += _UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                }
                return _UcStrCounterAndAccountVM;
            }
            set {
                if (_UcStrCounterAndAccountVM != null)
                    _UcStrCounterAndAccountVM.UcAgentVM.PropertyChanged -= _UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;

                Set(() => UcStrCounterAndAccountVM, ref _UcStrCounterAndAccountVM, value);

                if (_UcStrCounterAndAccountVM != null)
                    _UcStrCounterAndAccountVM.UcAgentVM.PropertyChanged += _UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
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
                //Load when using control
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

        public bool __isChangeOrder = false;
        public bool IsChangeOrder {
            get { return __isChangeOrder; }
            set {
                Set(() => IsChangeOrder, ref __isChangeOrder, value);
            }
        }

        #endregion PROPERTY

        #region CONSTRUCTOR
        public BookingHeliDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        protected override long? BookingRefRid => this.BookingHeliResultData?.wBookingRid;

        protected override GetBookingReceiptRt GetBookingReceiptRt() {
            return new GetBookingReceiptRt {
                FunctionCd = this.FunctionCd,
                CustomerName = this.UcStrCounterAndAccountVM.wOwnerName,
                CustomerPhone = this.UcStrCounterAndAccountVM.wOwnerAuthTelephone,
                CreateUsrName = this.BookingHeliResultData.wCreatedByCName,
                ReceitNo = this.BookingHeliResultData.wTicketNo,//發票單號為eBooking.wRefNo
                CurrencyType = this.BookingHeliResultData.wCurrCode,
                PayMethod = this.PaymentMethodLst.FirstOrDefault(item => item.Key == this.PaymentMethod)?.Title?.Replace($"{this.PaymentMethod} - ", ""),
                Bookings = this.IsCharteredFlight ? new BookingRt[] { //是否包机
                    new BookingRt {
                        BookingRid = this.BookingRefRid,
                        BookingRefNo = this.BookingHeliResultData.wTicketNo,
                        BookingType = Lang.wHelicopter,
                        UnitPrice = this.UnitPrice,
                        Quantity = 1, //包机不跟大单数量
                        DebitDate = this.UCDebitDateVM.wDebitDate,
                        Contents = new BookingHeliInfo[] {
                            new BookingHeliInfo {
                                BookerName = this.UcStrCounterAndAccountVM.wOwnerName,
                                DepartureDateTime = wDepartDt,
                                Route =  this.SelectedRoute?.Title?.Split(',').Last().Trim(),
                            }
                        }
                    }//非包机，按客户资料打印
                } : this.GetPassengerDetailsByBookingIdResult?.Where(item => string.Compare(item.wPassengerBookingStatus, "DL", true) != 0).OrderBy(item => item.wRefNo).Select(item => new BookingRt {
                    BookingRid = this.BookingRefRid,
                    BookingRefNo = item.wRefNo,
                    BookingType = Lang.wHelicopter,
                    UnitPrice = this.UnitPrice,
                    Quantity = 1,
                    DebitDate = this.UCDebitDateVM.wDebitDate,
                    Contents = new BookingHeliInfo[] {
                            new BookingHeliInfo {
                                BookerName = item.wCName,
                                DepartureDateTime = item.wTakeOffDt,
                                Route =  this.SelectedRoute?.Title?.Split(',').Last().Trim(),
                            }
                        }
                }).ToArray()
            };
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                if (OldActionBookingHelicopterResultData != null) {
                    if (OldActionBookingHelicopterResultData.pBookingHeliResult.wOrderNo != ActionBookingHelicopterResultData.pBookingHeliResult.wOrderNo ||
                       OldActionBookingHelicopterResultData.pBookingHeliResult.wReceiptNo != ActionBookingHelicopterResultData.pBookingHeliResult.wReceiptNo ||
                       OldActionBookingHelicopterResultData.pBookingHeliResult.wUseBlackCardFlag != ActionBookingHelicopterResultData.pBookingHeliResult.wUseBlackCardFlag ||
                       OldActionBookingHelicopterResultData.pBookingHeliResult.wRemark != ActionBookingHelicopterResultData.pBookingHeliResult.wRemark)
                        IsDirty = true;
                }
            }
            if (!IsDirty) IsDirty = CheckVoucherChanges();

            if (IsDirty && BookingStatus == "CO") {
                Run_ConfirmPaymentCommand();
                if (BookingStatus == "C") {
                    return false;
                } else {
                    return true;
                }
            } else {
                return base.Before_CloseCommand();
            }
        }

        public override bool Before_Ext2Command() {
            if (BookingStatus == "C") {
                //change order command,no need to input action code
                Run_Ext2Command();
                return false;
            } else {
                return base.Before_Ext2Command();
            }
        }

        public override bool Before_Ext4Command() {
            if (BookingStatus == "CO") {
                //cnofirm order command,no need to input action code
                Run_Ext4Command();
                return false;
            } else {
                return base.Before_Ext4Command();
            }
        }

        public override bool Before_SaveCommand() {
            string locationName = LoginInfo.wLocationName;
            string location = LoginInfo.wLocation;
            if (!ValidateBooking()) {
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            IsAdditionalExpCancel = false;
            if (!pRtnType.Equals(PopupResultType.Cancel)) {
                if (string.Equals(pFunctionCd, "VOUCHERLST") && ((string.IsNullOrEmpty(pRtn.bFunctionCd)) || (!pRtn.bFunctionCd.ToLower().Equals("additionalexpensedtl")))) {
                    AddVoucherLstData(pRtn);
                }
            }
            if (pRtnType == PopupResultType.Cancel && string.Equals(pFunctionCd, "ADDITIONALEXPENSEDTL")) {
                IsAdditionalExpCancel = true;
            }
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        public override void Preload() {
            this.OnLoadData();
        }

        public async void OnLoadData() {
            __personRid = string.Empty;
            __personRidCO = string.Empty;
            __personRidRF = string.Empty;
            //Convert GetBookingHeli_MasterResult to GetBookingHeliResult, which come from worklog
            if (ParamIn.bActionType == ActionType.UPDATE && ParamIn.bPageActionType?.Equals("WorkLogLst") == true)
                ParamIn.bData = Utils.CopyTo<object, GetBookingHeliResult>(ParamIn.bData);

            IsBusy = true;

            // bind dropdown data
            await this.LoadDropDownData();

            ////工作日誌、不達標【相關訂務】
            //if (ParamIn.bActionType == ActionType.UPDATE && new[] { "TaskSheetDtl", "UnqualifiedDtl" }.Contains(ParamIn.bPageActionType?.ToString())) {
            //    ParamIn.bData = null;
            //    var result = await Task.Factory.StartNew(() => this.__repository.GetBookingHeli(new GetBookingHeliRt {
            //        pBookingRefRid = ParamIn.bRowID,
            //        bLangCd = LoginInfo.wUsrSysLang,
            //        bIp = LoginInfo.wCurrentIp
            //    }));
            //    if (result.msg == "OK") {
            //        if (result.wLst?.Any() == true) {
            //            ParamIn.bData = result.wLst.FirstOrDefault();
            //        } else {
            //            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
            //        }
            //    } else {
            //        ShowMessage(DialogType.Error, result.msg);
            //    }

            //    //No Record, close the detail window
            //    if (ParamIn.bData == null) {
            //        base.PopupClose();
            //        return;
            //    }
            //}

            try {
                UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
                UcStrCounterAndAccountVM.IsUpdate = false;
                UcStrCounterAndAccountVM.LoadData(false);
                UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

                UcStrCounterAndAccountVM.IsUpdate = false;

                ActionBookingHelicopterResultData = new ActionBookingHeliRt() { bIp = LoginInfo.wCurrentIp };
                ActionBookingHelicopterResultData.pBookingResult = new SetBookingResult();
                ActionBookingHelicopterResultData.pBookingHeliResult = new GetBookingHeliResult();
                ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter = new AdditionalExpensesServiceCounterRt() { bIp = LoginInfo.wCurrentIp };
                RemoveVoucherLstData = new ObservableCollection<SeteVoucherResult>();

                IsVisAddMode = Visibility.Collapsed;
                IsShowCopy = Visibility.Hidden;

                __isPassengerInfoCO = false;
                __isPassengerInfoRF = false;

                ChangePassengerActionLst = new List<AirTicketChangeModel>();

                if (ParamIn.bPageActionType != null && ParamIn.bPageActionType.Equals("HeliTravelPackage")) {
                    if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                        OldVoucherLstData = new ObservableCollection<SeteVoucherResult>();
                        EnableHeliFieldsForTravelPkg();
                        StatusName = "P";
                        Quantity = 0;
                        if (ParamIn != null && ParamIn.bData != null) {
                            PaymentMethod = "DA";
                            ActionBookingHelicopterResultData.pBookingHeliResult.wCurrCode = "HKD";
                            ActionBookingTravelPkgResultData = (ParamIn.bData as ActionBookingTravelPackageRt);
                            if (ActionBookingTravelPkgResultData != null) {
                                UcTravelPackageVM.wTravePkgRid = ActionBookingTravelPkgResultData.pBookingTravelPackageResult.RowID.ToString();
                                ActionBookingHelicopterResultData.pBookingResult.wTravePkgRid = ActionBookingTravelPkgResultData.pBookingTravelPackageResult.RowID;
                                await LoadBookingDetailsByTravelPackage(ActionBookingTravelPkgResultData);
                            }
                        }
                        wDepartDt = ActionBookingHelicopterResultData.pBookingHeliResult.wDepartDt = DateTime.Now;
                    } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                        EnableHeliFieldsForTravelPkg();

                        GetHeliDetailsByPackageIdResultData = (ParamIn.bData as GetHeliDetailsByPackageIdResult);
                        if (GetHeliDetailsByPackageIdResultData != null) {
                            UCDebitDateVM.Status = GetHeliDetailsByPackageIdResultData.wBookingStatus;
                            ActionBookingHelicopterResultData.pBookingResult.wTravePkgRid = GetHeliDetailsByPackageIdResultData.wTravePkgRid;

                            await LoadBookingDetailsByTravelPackage(GetHeliDetailsByPackageIdResultData);
                            List<Task> _taskList = new List<Task>();
                            LoadHeliBookingDetailsByTravelPkg(GetHeliDetailsByPackageIdResultData);
                            _taskList.Add(Task.Factory.StartNew(() => LoadOtherDataByTravelPkg(GetHeliDetailsByPackageIdResultData)));
                            if (GetHeliDetailsByPackageIdResultData != null) {
                                _taskList.Add(Task.Factory.StartNew(() => LoadPersonDetails(GetHeliDetailsByPackageIdResultData.wBookingRid)));
                                _taskList.Add(Task.Factory.StartNew(() => LoadAdditionalExpenseDetails(GetHeliDetailsByPackageIdResultData.wBookingRid)));
                            }
                            Task.WaitAll(_taskList.ToArray());

                            StatusName = GetHeliDetailsByPackageIdResultData.wBookingStatus;
                            // SMS for checking
                            __originalbookingStatus = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus;

                            //Related Document & Booking Related Expenses Transaction
                            if (GetHeliDetailsByPackageIdResultData.wBookingRid > 0) {
                                GetDocumentByRefTableRt.pRefRID = GetHeliDetailsByPackageIdResultData.wBookingRid;
                                GetDocumentByRefTableRt.pRefTable = "eBooking";

                                #region Booking Related Expenses Transaction
                                UcBookingRelatedExpTranVM.BookingRid = GetHeliDetailsByPackageIdResultData.wBookingRid;
                                UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                                UcBookingRelatedExpTranVM.Status = 'A';
                                UcBookingRelatedExpTranVM.LoadData();
                                #endregion Booking Related Expenses Transaction

                                UcCashTransferVM.BookingRid = GetHeliDetailsByPackageIdResultData.wBookingRid;
                                await UcCashTransferVM.LoadData();
                            }
                            //如果該條record是昨天createb，按金 = 0 ,訂單 = 處理中，按金日期= 昨天的日期，但今天再開的時候，就要自動update至今天的日期
                            if (BookingResultData?.wDepositAmt == 0 && GetHeliDetailsByPackageIdResultData?.wBookingStatus == "P") {
                                BookingResultData.wDepositDebitDt = DateTime.Now.Date;
                                UcStrCounterAndAccountVM.wDepositDebitDate = DateTime.Now.Date;
                            }

                        }
                    }
                } else {
                    if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                        PaymentMethod = ActionBookingHelicopterResultData.pBookingHeliResult.wPaymentMethod = "DA";
                        BookingStatus = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus = "P";
                        StatusName = "P";
                        ActionBookingHelicopterResultData.pBookingHeliResult.wCurrCode = "HKD";
                        wDepartDt = ActionBookingHelicopterResultData.pBookingHeliResult.wDepartDt = DateTime.Now;
                        IsEnable = true;
                        UcStrCounterAndAccountVM.IsEnable = true;
                        UCDebitDateVM.IsEnable = true;
                        UCDebitDateVM.wExpenseDateTime = DateTime.Now;
                        OldVoucherLstData = new ObservableCollection<SeteVoucherResult>();
                    } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                        //暂时隐藏
                        if (LoginInfo.RoleFunctionList.Where(q => q.wFunctionCd == FunctionCd && q.wActionType == "COPY").Any()) {
                            IsShowCopy = Visibility.Visible;
                        }
                        // Heli Booking
                        GetBookingHeliRp _rp1 = __repository.GetBookingHeli(new GetBookingHeliRt() {
                            pBookingRefRid = ParamIn.bRowID,
                            bLangCd = LoginInfo.wUsrSysLang,
                            bIp = LoginInfo.wCurrentIp
                        });
                        if (_rp1.msg.Equals("OK") && _rp1.wRecordCount > 0) {
                            BookingHeliResultData = _rp1.wLst.FirstOrDefault();
                            ParamIn.bData = BookingHeliResultData;
                            UCDebitDateVM.Status = BookingHeliResultData.wBookingStatus;
                            // SMS for checking
                            __originalbookingStatus = BookingHeliResultData.wBookingStatus;
                        } else {
                            if (new[] { "TaskSheetDtl", "UnqualifiedDtl" }.Contains(ParamIn.bPageActionType?.ToString())) {
                                //No Record, close the detail window                             
                                base.PopupClose();
                                return;
                            }
                        }

                        // Main Booking
                        GetBookingRp _rp = await __repository.GetBookingAsync(new GetBookingRt() { pBookingId = ParamIn.bRowID, bIp = LoginInfo.wCurrentIp });

                        if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {
                            BookingResultData = _rp.wLst.FirstOrDefault();
                            await LoadBookingDetailData();
                            ActionBookingHelicopterResultData.pBookingHeliResult.wPaymentMethod = PaymentMethod = BookingHeliResultData.wPaymentMethod;
                        }

                        //如果該條record是昨天createb，按金 = 0 ,訂單 = 處理中，按金日期= 昨天的日期，但今天再開的時候，就要自動update至今天的日期
                        if (BookingResultData?.wDepositAmt == 0 && BookingHeliResultData?.wBookingStatus == "P") {
                            BookingResultData.wDepositDebitDt = DateTime.Now.Date;
                            UcStrCounterAndAccountVM.wDepositDebitDate = DateTime.Now.Date;
                        }

                        LoadHeliBookingDetailData(BookingHeliResultData);
                        List<Task> _taskList = new List<Task>();
                        _taskList.Add(Task.Factory.StartNew(() => LoadPersonDetails(BookingHeliResultData.wBookingRid)));
                        _taskList.Add(Task.Factory.StartNew(() => LoadAdditionalExpenseDetails(BookingHeliResultData.wBookingRid)));
                        Task.WaitAll(_taskList.ToArray());
                        //LoadPersonDetails(BookingHeliResultData.wBookingRid);
                        //LoadAdditionalExpenseDetails(BookingHeliResultData.wBookingRid);

                        //Related Document & Booking Related Expenses Transaction
                        if (BookingHeliResultData.wBookingRid > 0) {
                            GetDocumentByRefTableRt.pRefRID = BookingHeliResultData.wBookingRid;
                            GetDocumentByRefTableRt.pRefTable = "eBooking";

                            #region Booking Related Expenses Transaction
                            UcBookingRelatedExpTranVM.BookingRid = BookingHeliResultData.wBookingRid;
                            UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                            UcBookingRelatedExpTranVM.Status = 'A';
                            UcBookingRelatedExpTranVM.LoadData();
                            #endregion Booking Related Expenses Transaction

                            UcCashTransferVM.BookingRid = BookingHeliResultData.wBookingRid;
                            await UcCashTransferVM.LoadData();
                        }

                        StatusName = BookingHeliResultData.wBookingStatus;
                        GeteVoucherRp _eVoucherLst = await __repository.GeteVoucherAsync(new GeteVoucherRt() { pwBookingRid = BookingHeliResultData.wBookingRid, bIp = LoginInfo.wCurrentIp });
                        if (_eVoucherLst.wRecordCount > 0) {
                            LoadVocherLst(_eVoucherLst.wLst.ToList());
                        } else {
                            OldVoucherLstData = new ObservableCollection<SeteVoucherResult>();
                        }

                        //UC TaskSheetLst
                        if (BookingResultData.RowID > 0) {
                            IsVisAddMode = Visibility.Visible;
                            TaskSheetLstRt.pRelatedRid = BookingResultData.RowID;
                            TaskSheetLstRt.pRelatedType = "eBooking";
                        }
                    } else if (ParamIn.bActionType.Equals(ActionType.COPY)) {
                        IsEnable = true;
                        UcStrCounterAndAccountVM.IsEnable = true;
                        UCDebitDateVM.IsEnable = true;
                        UCDebitDateVM.wExpenseDateTime = DateTime.Now;
                        BookingHeliResultData = new GetBookingHeliResult();
                        BookingResultData = new GetBookingResult();
                        ActionBookingHeliRt tempActionBookingHelicopterResultDataCopy = (ParamIn.bData as ActionBookingHeliRt);
                        if (tempActionBookingHelicopterResultDataCopy != null) {
                            //加载户口和场馆数据
                            await LoadUcStrCounterAndAccountCopy(tempActionBookingHelicopterResultDataCopy);
                            //加载旅游套票
                            UcTravelPackageVM.IsUseTravelPackage = tempActionBookingHelicopterResultDataCopy.pBookingResult.wUseTravelPkg == 'Y' ? true : false;
                            UcTravelPackageVM.wTravePkgRid = tempActionBookingHelicopterResultDataCopy.pBookingResult.wTravePkgRid.ToString();
                            UcTravelPackageVM.wEventCodeRid = tempActionBookingHelicopterResultDataCopy.pBookingResult.wEventCodeRid;
                            if (UcTravelPackageVM.EventCodeLst != null && UcTravelPackageVM.EventCodeLst.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0) {
                                UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.Where(obj => obj.Key == UcTravelPackageVM.wEventCodeRid.ToString()).FirstOrDefault();
                            }
                            //预订资料
                            LoadHeliBookingDetailDataCopy(tempActionBookingHelicopterResultDataCopy);
                        }
                        BookingStatus = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus = "P";
                        StatusName = "P";
                        ParamIn.bActionType = ActionType.INSERT;
                    }
                }
                SetOldObject();
                this.Set_ViewModel();

                Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
                (string.Equals(this.BookingStatus, "P", StringComparison.OrdinalIgnoreCase) ||
                string.Equals(this.BookingStatus, "A", StringComparison.OrdinalIgnoreCase) ||
                string.Equals(this.BookingStatus, "I", StringComparison.OrdinalIgnoreCase)));

                if (ParamIn != null) {
                    this.PageActionType = ParamIn.bActionType;

                    if (UcStrCounterAndAccountVM != null)
                        UcStrCounterAndAccountVM.PageActionType = this.PageActionType;
                }
                if (LocationLst != null && LocationLst.Count > 0 && ActionBookingHelicopterResultData != null && ActionBookingHelicopterResultData.pBookingHeliResult != null && ActionBookingHelicopterResultData.pBookingHeliResult.wBookingLocation != null) {
                    SelectedSupplier = LocationLst.Where(obj => obj.Key == ActionBookingHelicopterResultData.pBookingHeliResult.wBookingLocation).FirstOrDefault();
                }

                if (BookingStatus == "C" && IsCharteredFlight) {
                    Set_CommandEnable(CommandLst.Ext4Command, false);
                }
                if (PaymentMethod == "DC" && UcCashTransferVM != null && UcCashTransferVM.CashTransferLst_UserControlData != null && UcCashTransferVM.CashTransferLst_UserControlData.Count > 0)
                    IsPaymentMethod_DC = false;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Heli Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }

            UcStrCounterAndAccountVM.IsInitState = false;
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
            SetPassangerStatus("CL");
            StatusName = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus = "CL";
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            UCDebitDateVM.Status = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus;
            UCDebitDateVM.wCancelDate = DateTime.Now.Date;
            //if (ActionBookingHelicopterResultData != null && ActionBookingHelicopterResultData.pBookingHeliResult != null)
            //    LockUnLockFields(ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus);
            UCDebitDateVM.IsCancelDebitVisible = false;
            UCDebitDateVM.IsCancelVisible = true;

            base.Run_CancelCommand();
        }

        public override void Run_ChangeOrderCommand() {
            StatusName = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus = "CO";
            BookingStatus = "CO";
            IsRouteAndDateEnabled = true; // If LockUnLockFields("CO"); is uncommented, pls delete this line
            //LockUnLockFields("CO");
            IsChangeOrder = true;
            UCDebitDateVM.IsCancelVisible = false;
            __isChangeOrderForSMS = true;
            Set_CommandEnable(CommandLst.SaveCommand, false);
            Set_CommandEnable(CommandLst.Ext4Command, true);
            //点击了改票不能再點擊退款
            if (Ext1ActionType == "REFUND") {
                Set_CommandEnable(CommandLst.Ext1Command, false);
            }
            base.Run_ChangeOrderCommand();
        }

        public override void Run_ConfirmPaymentCommand() {
            bool isSetStatus = false;
            if (ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus == "CO") {  //完成鍵
                if (MessageBox.Show(Lang.msg_ConfirmChange, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                    Set_CommandEnable(CommandLst.SaveCommand, true);
                    BookingStatus = "C";
                    ActionBookingHelicopterResultData.pBookingHeliResult.wChangeOrderCount++;
                    IsChangeOrder = true;
                    IsDisplayHandlingFee = true;
                    IsChangeOrderEnable = true;
                    HandlingFee = 0;
                    isSetStatus = true;
                    __isPassengerInfoCO = true;
                }
            } else {  //確認消費鍵   //if (ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus == "P")
                ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus = "C";  //  臨時設為C，用來check
                bool flag = !ValidateCommonBookingObject() || !ValidateHelicopterBookingObject();
                ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus = "P";
                if (flag) {
                    return;
                }
                isSetStatus = true;
            }
            if (isSetStatus) {
                SetPassangerStatus("C");
                StatusName = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus = "C";
                UcStrCounterAndAccountVM.wDepositAmt = 0;
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                UCDebitDateVM.IsCancelVisible = false;
                //if (ActionBookingHelicopterResultData != null && ActionBookingHelicopterResultData.pBookingHeliResult != null) {
                //    LockUnLockFields(ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus);
                //}
                UCDebitDateVM.IsOtherReasonVisible = false;
                UCDebitDateVM.IsCancelVisible = false;
            }
            base.Run_ConfirmPaymentCommand();
        }

        public override void Run_DelCommand() {
            try {
                GetBookingHeliResult result = BookingHeliResultData;
                ActionBookingHeliRt _rt = new ActionBookingHeliRt();
                ActionBookingheliResultData = new ActionBookingHeliRt() { bIp = LoginInfo.wCurrentIp };
                ActionBookingheliResultData.pBookingHeliResult = new GetBookingHeliResult();
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();

                SetFerryBookingDetails(result);
                SetBookingFerryActivityLogForDelete(result);
                LoadVoucher(result.wBookingRid);
                if (VoucherLstData != null && VoucherLstData.Count > 0) {
                    ActionBookingheliResultData.pVoucherResult = VoucherLstData.ToArray();
                }
                _rt = ActionBookingheliResultData;
                _rt.bActionType = 'D';
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;

                ActionBookingHeliRp _rp = __repository.ActionBookingHeli(_rt, result.wBookingRid, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Ferry Ticket Allotment Delete", ex.Message));
            }

            base.Run_DelCommand();
            base.Run_CloseCommand();
        }

        public override void Run_RefundCommand() {
            if (VerifyClientStatus("RF")) {
                UcStrCounterAndAccountVM.wDepositAmt = 0;
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                if (MessageBox.Show(Lang.msg_ConfirmRefund, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                    Refund();
                }
                base.Run_RefundCommand();
            }
        }

        public override void Run_ResetCommand() {
            base.Run_ResetCommand();
        }

        public async override void Run_SaveCommand() {
            IsBusy = true;
            try {
                await SaveBookingResults();
                Set_ViewModel();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Ferry Detail", ParamIn.bActionType.ToString(), ex.Message));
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

                ModelBase _param = new ModelBase() { bData = result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.HELICOPTERTICKETBOOKINGDTL };
                CreatePopup(typeof(UnqualifiedDtlView), "", _param, true, ActionType.INSERT, true, false);

                if (_param.bRefNo == "UNQUILIFED" && _param.bRowID > 0) {
                    ActionBookingHelicopterResultData.pBookingHeliResult.wUnqualifiedRid = _param.bRowID;
                    Set_CommandEnable(CommandLst.Ext1Command, false);
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                    Set_CommandEnable(CommandLst.Ext3Command, false);
                    SetPassangerStatus("CL");
                    StatusName = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus = "UQ";
                    UcStrCounterAndAccountVM.wDepositAmt = 0;
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    UCDebitDateVM.Status = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus;
                    //if (ActionBookingHelicopterResultData != null && ActionBookingHelicopterResultData.pBookingHeliResult != null)
                    //    LockUnLockFields(ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus);
                    UCDebitDateVM.IsOtherReasonVisible = false;
                    UCDebitDateVM.IsCancelVisible = false;
                }
            }
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.HELICOPTERTICKETBOOKINGDTL;
            ModuleTitle = "HELICOPTERTICKETBOOKINGDTL";
            TitleName = Lang.typeBOOKINGHELIDTL_Core;

            if (ActionBookingHelicopterResultData != null && ActionBookingHelicopterResultData.pBookingHeliResult != null) {
                /*------- Status Management Comman Code Started ----*/
                TypeOfBooking = BookingType.HELI;
                BookingStatus = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus;
                IsChangeOrderVisible = IsCharteredFlight;
                UpdateActionBarStausButtonHandler();
                /*------- Status Management Common Code Ended ----*/
            }
            if (ActionBookingHelicopterResultData != null && ActionBookingHelicopterResultData.pBookingHeliResult != null) {
                LockUnLockFields(ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus);
                if (ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus != null &&
                    ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus.ToLower().Equals("rf")) {
                    UCDebitDateVM.IsEnableCancelDebitDate = false;
                }
            }
            base.Set_ViewModel();
            if (BookingStatus == "C" && IsCharteredFlight) {
                Set_CommandEnable(CommandLst.Ext4Command, false);
            }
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

        private void __ucTaskSheetLstViewModel_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcTaskSheetLstViewModel" + "_" + e.PropertyName);
        }

        private void __ucTravelPackageVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "IsUseTravelPackage":
                    if (ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus == null || ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus == "P") {
                        if (__ucTravelPackageVM.IsUseTravelPackage) {
                            ActionBookingHelicopterResultData.pBookingHeliResult.wPaymentMethod = PaymentMethod = "TP";
                            ActionBookingHelicopterResultData.pBookingHeliResult.wExpAmt = 0;
                        } else {
                            ActionBookingHelicopterResultData.pBookingHeliResult.wPaymentMethod = PaymentMethod = "DA";
                        }
                    }
                    break;
            }

            RaisePropertyChanged("UcTravelPackageViewModel" + "_" + e.PropertyName);
        }

        private void _UCDebitDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDebitDateViewModel" + "_" + e.PropertyName);
        }

        private void _UcStrCounterAndAccountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcStrCounterAndAccountViewModel" + "_" + e.PropertyName);
        }

        private void _UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    TaskSheetLstRt.pRelateAgentCodeIn = _UcStrCounterAndAccountVM.UcAgentVM.wAgentCodeIn;
                    break;
            }
        }
        #endregion EVENTS

        #region ASYNC CALLS
        private async Task<AdditionalExpenseServiceCounter> GetAdditionalExpenseServiceCounterDetails(long wBookingRefRid) {
            AdditionalExpenseServiceCounter additionalExpenseServiceCounter = new AdditionalExpenseServiceCounter();

            GetBookingResult AdditionalExpBookingResultData = new GetBookingResult();
            GetBookingRp _rp = await GetBookingDetails(wBookingRefRid);
            if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {
                AdditionalExpBookingResultData = _rp.wLst.FirstOrDefault();
            } else {
                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
            }
            if (AdditionalExpBookingResultData != null) {
                if (!string.IsNullOrEmpty(AdditionalExpBookingResultData.wReqAgentCodeIn)) {
                    var response = await __repository.GetAgentAuthList_ByAgentCodeInForPassengerAsync(new GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = AdditionalExpBookingResultData.wReqAgentCodeIn, pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                    if (response.msg.Equals("OK") && response.wRecordCount > 0 && response.wLst != null && response.wLst.Length > 0) {
                        additionalExpenseServiceCounter.wAgentCode1 = response.wLst[0].wAgentCode;
                        additionalExpenseServiceCounter.wAgentCName1 = response.wLst[0].ChName;
                    }
                }

                if (!string.IsNullOrEmpty(AdditionalExpBookingResultData.wDebitAgentCodeIn)) {
                    var response = await __repository.GetAgentAuthList_ByAgentCodeInForPassengerAsync(new GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = AdditionalExpBookingResultData.wDebitAgentCodeIn, pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                    if (response.msg.Equals("OK") && response.wRecordCount > 0 && response.wLst != null && response.wLst.Length > 0) {
                        additionalExpenseServiceCounter.wAgentCode2 = response.wLst[0].wAgentCode;
                        additionalExpenseServiceCounter.wAgentCName2 = response.wLst[0].ChName;
                        additionalExpenseServiceCounter.wDebitAccountName = response.wLst[0].wCName;
                    }
                }

                if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wClientRequested)) {
                    var response = await __repository.GetAgentAuthList_ByAgentCodeInForPassengerAsync(new GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = AdditionalExpBookingResultData.wReqCustomerRid.ToString(), pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                    if (response.msg.Equals("OK") && response.wRecordCount > 0 && response.wLst != null && response.wLst.Length > 0) {
                        additionalExpenseServiceCounter.wClientRequestedName = response.wLst[0].wCName;
                    }
                }

                if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitClientAccount)) {
                    var response = await __repository.GetAgentAuthList_ByAgentCodeInForPassengerAsync(new GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = AdditionalExpBookingResultData.wDebitCustomerRid.ToString(), pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                    if (response.msg.Equals("OK") && response.wRecordCount > 0 && response.wLst != null && response.wLst.Length > 0) {
                        additionalExpenseServiceCounter.wDebitClientAccountName = response.wLst[0].wCName;
                    }
                }

                if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wStaffRequested)) {
                    var response = await __repository.GetMUsr_ByIdAsync(new GetMUsr_ByIdRt() { pRowId = AdditionalExpBookingResultData.wReqUserRid, bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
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
            return additionalExpenseServiceCounter;
        }

        private async Task<GetBookingRp> GetBookingDetails(long wBookingRid) {
            return await __repository.GetBookingAsync(new GetBookingRt() { pBookingId = wBookingRid, bIp = LoginInfo.wCurrentIp });
        }

        private async void GetPriceCostAndHandlingFee() {
            if (wDepartDt != null && wDepartDt != DateTime.MinValue && RouteRID > 0) {
                GetPriceCostAndHandlingFeeRt _rt = new GetPriceCostAndHandlingFeeRt() {
                    pRouteRid = RouteRID,
                    pDepartureDate = wDepartDt,
                    bIp = LoginInfo.wCurrentIp
                };
                GetPriceCostAndHandlingFeeRp _u = await __repository.GetPriceCostAndHandlingFee(_rt);
                GetPriceCostAndHandlingFeeResult = new GetPriceCostAndHandlingFeeResult();
                if (_u.msg == "OK" && _u.wRecordCount > 0) {
                    GetPriceCostAndHandlingFeeResult = _u.wLst[0];
                    if (GetPriceCostAndHandlingFeeResult.wAmount >= 0) {
                        UpdatePriceAndCost();
                        if (ActionBookingHelicopterResultData != null && ActionBookingHelicopterResultData.pBookingHeliResult != null) {
                            ActionBookingHelicopterResultData.pBookingHeliResult.wHandlingFee = IsCharteredFlight ? GetPriceCostAndHandlingFeeResult.wCharteredHandlingFee : (decimal)(GetPriceCostAndHandlingFeeResult.wHandlingFee == null ? 0 : GetPriceCostAndHandlingFeeResult.wHandlingFee);
                        }
                    } else {
                        ClearCostAndPrice();
                    }
                } else {
                    ClearCostAndPrice();
                }
                CalculateTotalAmt();
            }
        }

        private async void LoadAdditionalExpenseDetails(long wBookingRid) {
            if (wBookingRid > 0) {
                AdditionalExpensesDetails tmpAdditionalExpenseInfo;
                GetAdditionalExpensesByBookingIdRp _additionalExpenseList = await __repository.GetAdditionalExpensesByBookingIdAsync(new GetAdditionalExpensesByBookingIdRt() { pwBookingId = wBookingRid, bLangCd = LoginInfo.wUsrSysLang, bPageNum = 1, bPageSize = 999, pLangcd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });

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
                        tmpAdditionalExpenseInfo.wSpaRid = Convert.ToInt64(result.wSpaRid);
                        tmpAdditionalExpenseInfo.wRestaurantRid = Convert.ToInt64(result.wRestaurantRid);
                        tmpAdditionalExpenseInfo.wOtherReason = (result.wOtherReason == null ? string.Empty : result.wOtherReason);
                        tmpAdditionalExpenseInfo.wTravelAgencyRid = Convert.ToInt64(result.wTravelAgencyRid);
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

                        tmpAdditionalExpenseInfo.wDebitServiceCounter = UcStrCounterAndAccountVM.SelectedDebitStrCounter?.Title;

                        GeteVoucherRp _eVoucherLst = await __repository.GeteVoucherAsync(new GeteVoucherRt() { pwBookingRid = tmpAdditionalExpenseInfo.wBookingRefRid, bIp = LoginInfo.wCurrentIp });
                        tmpAdditionalExpenseInfo.pVoucherList = Utils.GetVoucherLst(_eVoucherLst);
                        tmpAdditionalExpenseLst.Add(tmpAdditionalExpenseInfo);
                    }
                    if (tmpAdditionalExpenseLst != null && tmpAdditionalExpenseLst.Count > 0) {
                        ucAdditionalExpensesLstVM.AdditionalExpensesList = tmpAdditionalExpenseLst;
                    }
                }

                SetAdditionalFee();
                ShowAddionalExpInProgressMsg();
                ShowAddionalExpInProgressMsg(true);
            }
        }

        private async void LoadPersonDetails(long wBookingRid) {
            if (wBookingRid > 0) {
                var response = await __repository.GetPassengerDetailsIdAsync(new GetPassengerDetailsByBookingIdRt() { pBookingRid = wBookingRid, pwType = "HELI", pwLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });

                List<SetPassengerDetailsResult> _setPassengerDetailsLst = new List<SetPassengerDetailsResult>();
                if (response.msg.Equals("OK") && response.wRecordCount > 0) {
                    GetPassengerDetailsByBookingIdResult = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>(response.wLst);
                    OriginalGetPassengerDetailsByBookingIdResult = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>(response.wLst);
                    //数量只包含状态：处理中（P）、完成（C）、取消（CL）、退款（RF），不包含删除（DL）
                    Quantity = GetPassengerDetailsByBookingIdResult.Count(r => new string[] { "C", "CL", "P", "RF" }.Contains(r.wPassengerBookingStatus?.ToUpper()));
                    foreach (var item in GetPassengerDetailsByBookingIdResult.Foreach(item => item.wTakeOffDtStr.TryParse(item.wTakeOffDt))) {
                        item.wPersonRole = SysInfo.mCRMDBLookup.Where(x => x.wType == "PERSON_ROLE" && x.wCode == item.wPersonRole.Trim()).FirstOrDefault()?.wTitle;
                        SetPassengerDetailsResult _setPassengerDetailsResult = new SetPassengerDetailsResult();
                        _setPassengerDetailsResult.RowID = item.RowID;
                        _setPassengerDetailsResult.wBookingRid = item.wBookingRid;
                        _setPassengerDetailsResult.wCheckInServiceBookingRid = item.wCheckInServiceBookingRid;
                        _setPassengerDetailsResult.wAirTicketGroupBookingRid = item.wAirTicketGroupBookingRid;
                        _setPassengerDetailsResult.wAirTicketBookingRid = item.wAirTicketBookingRid;
                        _setPassengerDetailsResult.wClientTicketNo = item.wClientTicketNo;
                        _setPassengerDetailsResult.wAirlineId = item.wAirlineId;
                        _setPassengerDetailsResult.wDepartFlightNo = item.wDepartFlightNo;
                        _setPassengerDetailsResult.wTakeOffDt = item.wTakeOffDt;
                        _setPassengerDetailsResult.wDestination = item.wDestination;
                        _setPassengerDetailsResult.wPrivatePlaneBookingId = item.wPrivatePlaneBookingId;
                        _setPassengerDetailsResult.wClientBookingId = item.wClientBookingId;
                        _setPassengerDetailsResult.wRequesterAcc = item.wRequesterAcc;
                        _setPassengerDetailsResult.wPersonRid = item.wPersonRid;
                        _setPassengerDetailsResult.wPersonTravelDocRid = item.wPersonTravelDocRid;
                        _setPassengerDetailsResult.wRemark = item.wRemark;
                        _setPassengerDetailsResult.wStatus = item.wStatus;
                        _setPassengerDetailsResult.wCrtBy = item.wCrtBy;
                        _setPassengerDetailsResult.wCrtDt = item.wCrtDt;
                        _setPassengerDetailsResult.wUpdDt = item.wUpdDt;
                        _setPassengerDetailsResult.wUpdBy = item.wUpdBy;
                        _setPassengerDetailsResult.wType = item.wType;
                        _setPassengerDetailsResult.wIsValidDateLessThanSixMnth = item.wIsValidDateLessThanSixMnth;
                        _setPassengerDetailsResult.wIsWaiting = 'N';
                        _setPassengerDetailsResult.wOtherReason = item.wOtherReason == null ? string.Empty : item.wOtherReason;
                        _setPassengerDetailsResult.wRefRid = item.wRefRid;
                        _setPassengerDetailsResult.wPassengerSeqNo = item.wPassengerSeqNo;
                        _setPassengerDetailsResult.wPassengerBookingStatus = item.wPassengerBookingStatus;
                        _setPassengerDetailsResult.wRouteRid = item.wRouteRid;
                        _setPassengerDetailsResult.wOrderNo = string.Empty;
                        _setPassengerDetailsResult.wAmount = item.wAmount;
                        _setPassengerDetailsResult.wChangeOrderCount = item.wChangeOrderCount;
                        _setPassengerDetailsLst.Add(_setPassengerDetailsResult);
                    }
                    ActionBookingHelicopterResultData.pPassengerDetailsResult = _setPassengerDetailsLst.ToArray();
                } else {
                    OriginalGetPassengerDetailsByBookingIdResult = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>();
                }

            }
        }

        private async Task<bool> SaveBookingResults() {
            try {
                ActionBookingHelicopterResultData.pBookingHeliResult.wStatus = 'A';
                ActionBookingHelicopterResultData.pBookingResult.wCrtBy = base.UpdateUserRid ?? 0;
                ActionBookingHelicopterResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionBookingHelicopterResultData.pBookingResult.wCrtDt = RollsMary.Share.Utils.Now;
                ActionBookingHelicopterResultData.pBookingResult.wUpdDt = RollsMary.Share.Utils.Now;
                ActionBookingHelicopterResultData.pBookingHeliResult.wCrtDt = RollsMary.Share.Utils.Now;
                ActionBookingHelicopterResultData.pBookingHeliResult.wCrtBy = base.UpdateUserRid ?? 0;
                ActionBookingHelicopterResultData.pBookingHeliResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionBookingHelicopterResultData.pBookingHeliResult.wUpdDt = RollsMary.Share.Utils.Now;

                if (ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus == null) {
                    StatusName = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus = "P";
                }
                if (string.IsNullOrWhiteSpace(ActionBookingHelicopterResultData.pBookingHeliResult.wReceiptNo)) {
                    ActionBookingHelicopterResultData.pBookingHeliResult.wReceiptNo = string.Empty;
                }
                if (ActionBookingHelicopterResultData.pBookingHeliResult.wHandlingFee <= 0)
                    ActionBookingHelicopterResultData.pBookingHeliResult.wHandlingFee = 0;

                if (ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus == "C") {
                    UcStrCounterAndAccountVM.wDepositAmt = 0;
                    if (ActionBookingHelicopterResultData.pBookingHeliResult.wChangeOrderCount > 0 && HandlingFee > 0) {
                        //CreateAddtionalExpAsHandlingFee(HandlingFee);
                        HandlingFee = 0;
                        IsDisplayHandlingFee = false;
                    }
                }
                //获取扣數櫃台的貨幣
                ActionBookingHelicopterResultData.pBookingHeliResult.wCurrCode = this.GetDebitCounterCurrrCode(ActionBookingHelicopterResultData.pBookingResult.wDebitCounterRid);
                ActionBookingHeliRt _rt = new ActionBookingHeliRt();

                if (VoucherLstData == null) {
                    VoucherLstData = new ObservableCollection<SeteVoucherResult>();
                }
                if (RemoveVoucherLstData != null && RemoveVoucherLstData.Count > 0) {
                    foreach (var _rec in RemoveVoucherLstData) {
                        VoucherLstData.Add(_rec);
                    }
                }
                if (ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus.Equals("CL") || ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus.Equals("RF") || ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus.Equals("UQ")) {
                    if (VoucherLstData != null && VoucherLstData.Count > 0) {
                        VoucherLstData.Select(c => { c.wStatus = "T"; return c; }).ToList();
                    }
                }
                ActionBookingHelicopterResultData.pVoucherResult = VoucherLstData.ToArray();
                ActionBookingHelicopterResultData.pAdditionalExpenses = SetAdditionalExpensesList();

                _rt = ActionBookingHelicopterResultData;
                _rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;

                SetDefualtValue(_rt);
                //设置小单取消/退款原因
                if (_rt.pPassengerDetailsResult?.Any() == true) {
                    foreach (var item in _rt.pPassengerDetailsResult) {
                        var passenger = this.GetPassengerDetailsByBookingIdResult?.FirstOrDefault(pas => pas.RowID == item.RowID);
                        if (passenger != null && (passenger.wPassengerBookingStatus == "CL" || passenger.wPassengerBookingStatus == "RF")) {
                            //如果小单没有取消/退款原因，使用大单取消/退款原因
                            if (string.IsNullOrWhiteSpace(passenger.wCancelReasonCd) || passenger.wCancelDt == null) {
                                item.wCancelDt = this.UCDebitDateVM.wCancelDate;
                                item.wCancelDebitDt = this.UCDebitDateVM.wCancelDebitDate;
                                item.wCancelReasonCd = this.UCDebitDateVM.wCancelReason ?? string.Empty;
                                item.wOtherReason = this.UCDebitDateVM.wOtherReason ?? string.Empty;
                            } else {
                                //取消/退款日期
                                item.wCancelDt = passenger.wCancelDt;
                                //取消/退款日期
                                item.wCancelDebitDt = passenger.wCancelDebitDt;
                                //取消/退款原因类型
                                //原因不能为null，当null时，使用string.Empty
                                item.wCancelReasonCd = passenger.wCancelReasonCd ?? string.Empty;
                                //取消/退款其他原因
                                //原因不能为null，当null时，使用string.Empty
                                item.wOtherReason = passenger.wOtherReason ?? string.Empty;
                            }
                        }
                    }
                }

                //设置大单取消/退款日期
                //if (_rt.pBookingHeliResult.wBookingStatus == "CL" || _rt.pBookingHeliResult.wBookingStatus == "RF") {
                //    _rt.pBookingResult.wCancelDt = UCDebitDateVM.wCancelDate;
                //    _rt.pBookingResult.wCancelDebitDt = UCDebitDateVM.wCancelDebitDate;
                //}

                //根据大单改变小单的状态，否则会出现大、小单状态不一致的情况
                //e.g. 新建一张单，保存完成后（此时没有客户）， 完成 --> 不保存 --> 添加客户 --> 保存（大单完成，小单处理中）
                if (ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus != "P" && ActionBookingHelicopterResultData.pPassengerDetailsResult?.Length > 0) {
                    foreach (var item in ActionBookingHelicopterResultData.pPassengerDetailsResult.Where(item => item.wStatus == "A")) {
                        switch (ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus) {
                            case "CL":
                            case "UQ":
                                item.wPassengerBookingStatus = "CL";
                                break;
                            case "C": // C狀態，只改變P的情況，其他狀態不變
                                if (item.wPassengerBookingStatus == "P")
                                    item.wPassengerBookingStatus = "C";
                                break;
                            case "RF":// RF狀態，只改變P的情況，其他狀態不變
                                if (item.wPassengerBookingStatus == "P")
                                    item.wPassengerBookingStatus = "RF";
                                break;
                            default:
                                break;
                        }

                    }
                }


                //datime 转string 转到WCF 解决时区
                _rt.pBookingResult.wCancelDate = _rt.pBookingResult.wCancelDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME) ?? null;
                _rt.pBookingResult.wDepositDebitDate = _rt.pBookingResult.wDepositDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE) ?? null;
                _rt.pBookingResult.wCancelDebitDate = _rt.pBookingResult.wCancelDebitDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE) ?? null;
                _rt.pBookingResult.wDebitDate = _rt.pBookingResult.wDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE) ?? null;
                _rt.pBookingResult.wExpDateTime = _rt.pBookingResult.wExpDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME) ?? null;
                _rt.pBookingHeliResult.wDepartDateTime = wDepartDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME) ?? null;

                ActionBookingHeliRp _rp = await Task.Factory.StartNew(() => __repository.ActionBookingHeli(_rt, ActionBookingHelicopterResultData.pBookingHeliResult.wBookingRid, ParamIn.bActionType));
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Details", ParamIn.bActionType.ToString(), _rp.msg));
                    if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                        ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus = null;
                        StatusName = string.Empty;
                    }
                    return false;
                } else {
                    if (_rp.wBookingId > 0) {//For Insert case need to update the bookingid values, while updating it is not required
                        ActionBookingHelicopterResultData.pBookingResult.RowID = _rp.wBookingId;
                        ActionBookingHelicopterResultData.pBookingHeliResult.wBookingRid = _rp.wBookingId;
                        GetBookingRp _rpp = await Task.Factory.StartNew(() => __repository.GetBooking(new GetBookingRt() { pBookingId = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingRid, bIp = LoginInfo.wCurrentIp }));
                        IsInitState = true;
                        if (_rpp.msg.Equals("OK") && _rpp.wRecordCount > 0) {
                            ObjBookingResultData = _rpp.wLst.FirstOrDefault();
                            BookingResultData = _rpp.wLst.FirstOrDefault();
                            TicketNo = Lang.wBookingRefNo + " " + BookingResultData.wRefNo;
                        }

                        if (ObjBookingResultData != null && !string.IsNullOrEmpty(ObjBookingResultData.wRefNo)) {
                            TicketNo = Lang.wBookingRefNo + " " + ObjBookingResultData.wRefNo;
                        }

                        IsVisAddMode = Visibility.Visible;
                        TaskSheetLstRt.pRelatedRid = _rp.wBookingId;
                        TaskSheetLstRt.pRelatedType = "eBooking";
                        //Related Document
                        if (_rp.wBookingId > 0) {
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
                        }
                        GeteVoucherRp _eVoucherLst = await Task.Factory.StartNew(() => __repository.GeteVoucher(new GeteVoucherRt() { pwBookingRid = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingRid, bIp = LoginInfo.wCurrentIp }));
                        if (_eVoucherLst.wRecordCount > 0) {
                            LoadVocherLst(_eVoucherLst.wLst.ToList());
                        } else {
                            VoucherLstData = new ObservableCollection<SeteVoucherResult>();
                            OldVoucherLstData = new ObservableCollection<SeteVoucherResult>();
                        }
                        //LoadPersonDetails(ActionBookingHelicopterResultData.pBookingHeliResult.wBookingRid);
                        List<Task> __task = new List<Task>();
                        __task.Add(Task.Factory.StartNew(() => LoadPersonDetails(ActionBookingHelicopterResultData.pBookingHeliResult.wBookingRid)));
                        Task.WaitAll(__task.ToArray());
                        await LoadBookingDetailData();
                        PaymentMethod = ActionBookingHelicopterResultData.pBookingHeliResult.wPaymentMethod;
                        RemoveVoucherLstData.Clear();
                        SetOldObject();
                        Set_ViewModel();

                        // Send SMS
                        //----------------------------------------------------------
                        if (ParamIn.bActionType == ActionType.INSERT) {
                            ParamIn.bActionType = ActionType.UPDATE;
                            __originalbookingStatus = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus;
                            __isChangeOrderForSMS = false;
                        }

                        ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);

                        if (__isPassengerInfoCO) {
                            if (MessageBox.Show(Lang.Msg_AddAdditionExpConfForChangeOrder, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK))
                                await SetAdditionalExpensesServiceCounterAsync(10000000010031);
                            __isPassengerInfoCO = false;
                        }
                        // Send SMS for Change Order
                        if (ChangePassengerActionLst != null && ChangePassengerActionLst.Where(x => x.wChangeActionType == "CO").Any()) {
                            try {
                                CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                                    bPageActionType = SMSTemplateType.SMS_CRM_HELICLIENT,
                                    bType = AcsFabric.Data.Helper.Transform.ToXML(ChangePassengerActionLst.Where(x => x.wChangeActionType == "CO").ToList()).InnerXml,
                                    bRowID = _rp.wBookingId,
                                    bRefNo = "SMS_CRM_HELICLIENT",
                                    bGuid = __nonceGuid,
                                    bData = __chargeGuid
                                }, true);

                                // remove
                                __chargeGuid = "";
                                ChangePassengerActionLst.RemoveAll(x => x.wChangeActionType == "CO");
                                __originalbookingStatus = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus;
                            } catch (Exception ex) {
                                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), ex.Message));
                            }
                        }

                        if (__isPassengerInfoRF) {
                            if (MessageBox.Show(Lang.Msg_AddAdditionExpConfForRefund, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK))
                                await SetAdditionalExpensesServiceCounterAsync(10000000010032);
                            __isPassengerInfoRF = false;
                        }
                        // Send SMS for Refund
                        if (ChangePassengerActionLst != null && ChangePassengerActionLst.Where(x => x.wChangeActionType == "RF").Any()) {
                            try {
                                CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                                    bPageActionType = SMSTemplateType.SMS_CRM_HELICLIENT_REFUND,
                                    bType = AcsFabric.Data.Helper.Transform.ToXML(ChangePassengerActionLst.Where(x => x.wChangeActionType == "RF").ToList()).InnerXml,
                                    bRowID = _rp.wBookingId,
                                    bRefNo = "SMS_CRM_HELICLIENT",
                                    bGuid = __nonceGuid,
                                    bData = __chargeGuid
                                }, true);

                                // remove
                                __chargeGuid = "";
                                ChangePassengerActionLst.RemoveAll(x => x.wChangeActionType == "RF");
                                __originalbookingStatus = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus;
                            } catch (Exception ex) {
                                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), ex.Message));
                            }
                        }

                        if (ParamIn.bActionType != ActionType.INSERT && ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus != __originalbookingStatus && (ChangePassengerActionLst == null || ChangePassengerActionLst.Count == 0)) {
                            if (ParamIn.bActionType == ActionType.UPDATE &&
                                (__originalbookingStatus != ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus || __isChangeOrderForSMS) &&
                                ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus != "UQ") {
                                string _smsTemplateType = "";
                                if (ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus != __originalbookingStatus &&
                                                                            ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus == "C") {
                                    if (ActionBookingHelicopterResultData.pBookingHeliResult.wIsCharteredFlight == 'Y')
                                        _smsTemplateType = SMSTemplateType.SMS_CRM_HELIBOOKING_CHARTER;
                                    else
                                        _smsTemplateType = SMSTemplateType.SMS_CRM_HELIBOOKING;
                                } else if (ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus != __originalbookingStatus &&
                                                                              ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus == "RF") {
                                    if (ActionBookingHelicopterResultData.pBookingHeliResult.wIsCharteredFlight == 'Y')
                                        _smsTemplateType = SMSTemplateType.SMS_CRM_HELIBOOKING_CHARTER_REFUND;
                                    else
                                        _smsTemplateType = SMSTemplateType.SMS_CRM_HELIBOOKING_REFUND;
                                } else if (__isChangeOrderForSMS) {
                                    if (ActionBookingHelicopterResultData.pBookingHeliResult.wIsCharteredFlight == 'Y')
                                        _smsTemplateType = SMSTemplateType.SMS_CRM_HELIBOOKING_CHARTER_UPDATE;
                                    else
                                        _smsTemplateType = SMSTemplateType.SMS_CRM_HELIBOOKING_UPDATE;
                                }

                                try {
                                    if (!string.IsNullOrEmpty(_smsTemplateType)) {
                                        CreatePopup(typeof(Share.View.Popup.PopupCRMSMSPreviewView), "", new ModelBase() {
                                            bPageActionType = _smsTemplateType,
                                            bRowID = _rp.wBookingId,
                                            bRefNo = "SMS_CRM_HELIBOOKING",
                                            bGuid = __chargeGuid
                                        }, true);
                                    }
                                    __chargeGuid = "";
                                    __originalbookingStatus = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus;
                                    __isChangeOrderForSMS = false;
                                } catch (Exception ex) {
                                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), ex.Message));
                                }
                            }
                        }
                        LoadAdditionalExpenseDetails(ActionBookingHelicopterResultData.pBookingHeliResult.wBookingRid);
                        IsInitState = false;
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Details", ParamIn.bActionType.ToString(), ex.Message));
            }
            return true;
        }

        private async Task SetAdditionalExpensesServiceCounterAsync(long pExpenseSubType = 0) {
            try {
                GetBookingResult _getBookingResult;
                GetBookingRp _rp = await __repository.GetBookingAsync(new GetBookingRt() { pBookingId = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingRid, bIp = LoginInfo.wCurrentIp });
                if (!_rp.msg.Equals("OK") || _rp.wRecordCount <= 0) {
                    return;
                } else {
                    _getBookingResult = _rp.wLst.FirstOrDefault();
                    //“其他消费”关联到指定客户
                    if (pExpenseSubType == 10000000010031) __personRid = __personRidCO;
                    if (pExpenseSubType == 10000000010032) __personRid = __personRidRF;
                    __additionalExpensesDetails = new AdditionalExpensesDetails() { wPersonRid = __personRid };
                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter = new AdditionalExpenseServiceCounter();
                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wAccountRequested = Convert.ToString(_getBookingResult.wReqAgentCodeIn);
                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wDebitStrCounter = Convert.ToString(_getBookingResult.wDebitCounterRid);

                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wAssistantBooker = _getBookingResult.wAsstBooker;
                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wAssistantBookerPhn = _getBookingResult.wAssBookerTel;

                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wDebitAccount = _getBookingResult.wDebitAgentCodeIn;
                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wDebitAccountName = Convert.ToString(_getBookingResult.wDebitCustomerRid);
                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wDebitClientAccount = Convert.ToString(_getBookingResult.wDebitCustomerRid);

                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wClientRequested = Convert.ToString(_getBookingResult.wReqCustomerRid);
                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wDepartmentRequested = _getBookingResult.wReqDepartment;
                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wReqStrCounter = _getBookingResult.wReqCounterRid.ToString();

                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wStaffRequested = _getBookingResult.wReqUserRid.ToString();

                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wAgentCode1 = _getBookingResult.wDebitAgentCodeIn;
                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wAgentCode2 = _getBookingResult.wReqAgentCodeIn;

                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wDebitDate = UCDebitDateVM.wDebitDate;
                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wExpDt = UCDebitDateVM.wExpenseDateTime;
                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wEventCodeRid = _getBookingResult.wEventCodeRid;

                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wDeptFollwedCd = _getBookingResult.wDeptFollwedCd;
                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wStaffTelephone = _getBookingResult.wStaffTelephone;
                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wStaffFollwedRid = _getBookingResult.wStaffFollwedRid;
                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wOwnerAuthTelephone = _getBookingResult.wOwnerAuthTelephone;
                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wAsstBookerEmail = _getBookingResult.wAsstBookerEmail;

                    __additionalExpensesDetails.wOrderNo = ActionBookingHelicopterResultData.pBookingHeliResult.wOrderNo;
                    __additionalExpensesDetails.wBookingId = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingRid;
                    __additionalExpensesDetails.wTotalAmt = ActionBookingHelicopterResultData.pBookingHeliResult.wHandlingFee;
                    __additionalExpensesDetails.wPaymentMethod = ActionBookingHelicopterResultData.pBookingHeliResult.wPaymentMethod;
                    __additionalExpensesDetails.wCurrcode = ActionBookingHelicopterResultData.pBookingHeliResult.wCurrCode;
                    __additionalExpensesDetails.wExpenseSubtype = pExpenseSubType;

                    OpenAddionalExpense();
                    __personRid = string.Empty;
                    if (pExpenseSubType == 10000000010031) __personRidCO = string.Empty;
                    if (pExpenseSubType == 10000000010032) __personRidRF = string.Empty;
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        #endregion ASYNC CALLS

        #region PRIVATE FUNCTIONS
        private async void AddCashTransfer() {
            if (OldActionBookingHelicopterResultData.pBookingHeliResult.wPaymentMethod == PaymentMethod &&
                ActionBookingHelicopterResultData != null &&
                ActionBookingHelicopterResultData.pBookingResult != null &&
                UcStrCounterAndAccountVM != null &&
                ActionBookingHelicopterResultData.pBookingResult.RowID > 0 &&
                BookingResultData?.wDebitAgentCodeIn == UcStrCounterAndAccountVM.wDebitAccount &&
                BookingResultData?.wDebitCounterRid == UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>()) {
                GetBookingByCashTransferResult _item = new GetBookingByCashTransferResult() {
                    RowID = ActionBookingHelicopterResultData.pBookingResult.RowID,
                    wDebitAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount,
                    wDebitCounterRid = UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>()
                };
                ModelBase _param = new ModelBase() { bData = _item, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                CreatePopup(typeof(CashTransferDtlView), "", _param, true, ActionType.UPDATE);
                UcCashTransferVM.BookingRid = ActionBookingHelicopterResultData.pBookingResult.RowID;
                await UcCashTransferVM.LoadData();
                if (UcCashTransferVM != null && UcCashTransferVM.CashTransferLst_UserControlData != null && UcCashTransferVM.CashTransferLst_UserControlData.Count() > 0) {
                    ActionBookingHelicopterResultData.pBookingHeliResult.wReceiptNo = string.Join(",", UcCashTransferVM.CashTransferLst_UserControlData.Select(obj => obj.wRefNo));
                    IsPaymentMethod_DC = false;
                }

            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveHeliBookingFirst);
            }
        }

        private void AdditionalDetailsCmd(decimal pHandlingFee = 0, bool pisChangeOrder = false) {
            if (ActionBookingHelicopterResultData == null || ActionBookingHelicopterResultData.pBookingHeliResult == null || ActionBookingHelicopterResultData.pBookingHeliResult.wBookingRid <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveHeliBookingFirst);
                return;
            } else {
                AdditionalExpensesDetails _additionalExpensesDetails = new AdditionalExpensesDetails();

                if (pHandlingFee > 0 || pisChangeOrder) {
                    _additionalExpensesDetails.wTotalAmt = pHandlingFee;
                    _additionalExpensesDetails.wPaymentMethod = PaymentMethod;
                    _additionalExpensesDetails.wCurrcode = ActionBookingHelicopterResultData.pBookingHeliResult.wCurrCode;
                    _additionalExpensesDetails.wExpenseSubtype = 10000000010012;
                }

                _additionalExpensesDetails.pAdditionalExpensesServiceCounter = Utils.SetAdditionalExpensesServiceCounter(UcStrCounterAndAccountVM, UCDebitDateVM, UcTravelPackageVM.wEventCodeRid);
                ModelBase _param = new ModelBase() { bData = _additionalExpensesDetails, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bMsg = "Heli";
                _param.bPageActionType = "AdditionalExpenseDetails";
                _param.bRowID = BookingResultData.RowID;
                CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.INSERT, true, false);
                //when save, it will change to update
                if (_param.bActionType == ActionType.UPDATE) {
                    //其他消費保存后就不能再點擊完成鍵
                    Set_CommandEnable(CommandLst.Ext4Command, false);
                }
                LoadAdditionalExpenseDetails(BookingResultData.RowID);
            }
        }

        private void AddPassengerInfo() {
            if (ActionBookingHelicopterResultData.pBookingResult.RowID > 0 && ActionBookingHelicopterResultData.pBookingHeliResult.wBookingRid > 0) {
                //Note : This List contains only 2 elements, first, passenger info data,  and second, its copy of original one that can be used to reset data.
                List<UcPassengerInfoModel> _passengerInfoLst = new List<UcPassengerInfoModel>();

                UcPassengerInfoModel _passModel = DoSetupPassengerInfoDetails(new UcPassengerInfoModel(), null, true);
                if (GetPassengerDetailsByBookingIdResult != null) {
                    _passModel.GetPassengerDetailsResult.wPassengerSeqNo = (GetPassengerDetailsByBookingIdResult.Max(x => x.wPassengerSeqNo) + 1) > 0 ? (GetPassengerDetailsByBookingIdResult.Max(x => x.wPassengerSeqNo) + 1) : 1;
                } else {
                    _passModel.GetPassengerDetailsResult.wPassengerSeqNo = 1;
                }

                //Actual passenger info data, the first element
                _passengerInfoLst.Add(_passModel);
                //Original passenger info data, the second element
                _passengerInfoLst.Add(_passModel);

                ModelBase _param = new ModelBase() { bData = null, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "AddPassengerInfoPageGridDetails";
                _param.bMsg = BookingType.HELI.ToString();
                _param.bData = _passengerInfoLst;
                CreatePopup(typeof(UcPassengerInfoView), "", _param, true, ActionType.INSERT);
                if (_param.bPageActionType.Equals("AddPassengerInfoPageGridDetails") && _param.bData != null) {
                    BindPassengerInfo(_param);
                }
                GetPriceCostAndHandlingFee();
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveHeliBookingFirst);
                return;
            }
        }

        private void AddVoucher() {
            if (ActionBookingHelicopterResultData.pBookingHeliResult.wBookingRid > 0) {
                ModelBase _param = new ModelBase() { bData = Utils.GeTempUsedVoucherNo(VoucherLstData, ucAdditionalExpensesLstVM), bFunctionCd = ViewModelCode.VOUCHERLST };
                CreatePopup(typeof(eVoucherLstView), "", _param, true);
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveHeliBookingFirst);
                return;
            }
        }

        private void AddVoucherLstData(ModelBase pRtn) {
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
                    rt.wLineGrp = string.IsNullOrWhiteSpace(item.wCorporateCName) ? string.Empty : item.wCorporateCName; //CurrentLineGrp;
                    rt.wCurrCode = item.wVoucherCurrCode;
                    rt.wRemark = item.wRemark;
                    rt.wTicketType = "HELI";
                    rt.wSeqNo = 1;
                    rt.wStatus = "I";
                    rt.wCrtDt = RollsMary.Share.Utils.Now;
                    rt.wCrtBy = base.UpdateUserRid ?? 0;
                    //rt.wUpdBy = (long)LoginInfo.wUserRid;
                    rt.wUpdBy = base.UpdateUserRid ?? 0;
                    rt.wUpdDt = RollsMary.Share.Utils.Now;

                    if (BookingHeliResultData != null && BookingHeliResultData.wBookingRid > 0) {
                        rt.wBookingRid = BookingHeliResultData.wBookingRid;
                    } else {
                        rt.wBookingRid = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingRid;
                    }

                    var q = VoucherLstData.ToList().IndexOf(VoucherLstData.Where(obj => obj.wVoucherRid == item.RowID).FirstOrDefault());
                    if (q > -1) {
                    } else
                        VoucherLstData.Add(rt);
                }
            }
        }

        private void BindPassengerInfo(ModelBase pRtn) {
            List<SetPassengerDetailsResult> result = new List<SetPassengerDetailsResult>();
            if (ActionBookingHelicopterResultData != null)
                if (ActionBookingHelicopterResultData.pPassengerDetailsResult != null)
                    if (ActionBookingHelicopterResultData.pPassengerDetailsResult.Count() > 0)
                        result = ActionBookingHelicopterResultData.pPassengerDetailsResult.ToList();

            //Get edited data
            UcPassengerInfoModel _passengerData = new UcPassengerInfoModel();
            if (IsList(pRtn.bData)) {
                List<UcPassengerInfoModel> _dataLst = pRtn.bData as List<UcPassengerInfoModel>;
                PassengerInfoModelData = _dataLst.FirstOrDefault() ?? new UcPassengerInfoModel();
            } else {
                PassengerInfoModelData = pRtn.bData as UcPassengerInfoModel;
            }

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
                _setPassengerDetailsResult.wTakeOffDt = PassengerInfoModelData.GetPassengerDetailsResult.wTakeOffDt;
                _setPassengerDetailsResult.wTakeOffDtStr = PassengerInfoModelData.GetPassengerDetailsResult.wTakeOffDtStr;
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
                _setPassengerDetailsResult.wRefRid = PassengerInfoModelData.GetPassengerDetailsResult.wRefRid;
                _setPassengerDetailsResult.wPassengerSeqNo = PassengerInfoModelData.GetPassengerDetailsResult.wPassengerSeqNo;
                //Note : Revert back to orginal status
                if (PassengerInfoModelData.GetPassengerDetailsResult.wPassengerBookingStatus == "CO" || PassengerInfoModelData.GetPassengerDetailsResult.wPassengerBookingStatus == "WT")
                    _setPassengerDetailsResult.wPassengerBookingStatus = "C";
                else
                    _setPassengerDetailsResult.wPassengerBookingStatus = PassengerInfoModelData.GetPassengerDetailsResult.wPassengerBookingStatus;
                _setPassengerDetailsResult.wChangeOrderCount = PassengerInfoModelData.GetPassengerDetailsResult.wChangeOrderCount;
                _setPassengerDetailsResult.wRouteRid = PassengerInfoModelData.GetPassengerDetailsResult.wRouteRid;
                _setPassengerDetailsResult.wOrderNo = string.Empty;
                _setPassengerDetailsResult.wAmount = PassengerInfoModelData.GetPassengerDetailsResult.wAmount;

                GetPassengerDetailsByBookingIdResult.Add(PassengerInfoModelData.GetPassengerDetailsResult);

                __isPassengerInfoCO = GetPassengerDetailsByBookingIdResult.Any(q => q.wPassengerBookingStatus == "CO" && EditedPassInfoLst.Contains(q.RowID));
                __isPassengerInfoRF = GetPassengerDetailsByBookingIdResult.Any(q => q.wPassengerBookingStatus == "RF" && EditedPassInfoLst.Contains(q.RowID));

                //Note : OriginalGetPassengerDetailsByBookingIdResult is used to revert change when edit passenger info data again
                if (!OriginalGetPassengerDetailsByBookingIdResult?.Any(obj => obj.RowID == PassengerInfoModelData.GetPassengerDetailsResult.RowID) ?? false)
                    OriginalGetPassengerDetailsByBookingIdResult.Add(PassengerInfoModelData.GetPassengerDetailsResult);

                result.Add(_setPassengerDetailsResult);
                if (PassengerInfoModelData.SetPassengerTravelDocResult != null && PassengerInfoModelData.SetPassengerTravelDocResult.Count > 0) {
                    List<SetPassengerTravelDocResult> _passengerTravelDocLst = new List<SetPassengerTravelDocResult>();
                    if (ActionBookingHelicopterResultData.pSetPassengerTravelDocResult != null && ActionBookingHelicopterResultData.pSetPassengerTravelDocResult.Length > 0) {
                        _passengerTravelDocLst = ActionBookingHelicopterResultData.pSetPassengerTravelDocResult.ToList();
                        SetPassengerTravelDocResult _item = _passengerTravelDocLst.FirstOrDefault(p => p.wSeqNo == PassengerInfoModelData.SetPassengerTravelDocResult[0].wSeqNo);
                        if (_item != null) {
                            _passengerTravelDocLst.Remove(_item);
                        }
                    }
                    _passengerTravelDocLst.Add(PassengerInfoModelData.SetPassengerTravelDocResult[0]);

                    ActionBookingHelicopterResultData.pSetPassengerTravelDocResult = _passengerTravelDocLst.ToArray();
                }
            }
            ActionBookingHelicopterResultData.pPassengerDetailsResult = result.ToArray();
            if (GetPassengerDetailsByBookingIdResult?.Any() == true) {
                //数量只包含状态：处理中（P）、完成（C）、取消（CL）、退款（RF）、改票(CO)、待飛(WT)，不包含删除（DL）
                Quantity = GetPassengerDetailsByBookingIdResult.Count(r => new string[] { "C", "CL", "CO", "P", "RF", "WT" }.Contains(r.wPassengerBookingStatus?.ToUpper()));
            }
            ActionBookingHelicopterResultData.pBookingHeliResult.wQuantity = Quantity;

            //if (PassengerInfoModelData.GetPassengerDetailsResult.wChangeOrderCount > 0)
            //    LoadAdditionalExpenseDetails(BookingResultData.RowID);
            UpdateBookingByPassengerActions();
        }

        private void CalculateTotalAmt() {
            TotalAmount = IsCharteredFlight ? UnitPrice : UnitPrice * Quantity;
            ActionBookingHelicopterResultData.pBookingHeliResult.wQuantity = Quantity;
        }

        private bool CheckHeliChange() {
            if (OldActionBookingHelicopterResultData != null) {
                if (OldActionBookingHelicopterResultData.pBookingHeliResult.wTicketId != ActionBookingHelicopterResultData.pBookingHeliResult.wTicketId) {
                    return true;
                } else if (OldActionBookingHelicopterResultData.pBookingHeliResult.wOrderNo != ActionBookingHelicopterResultData.pBookingHeliResult.wOrderNo) {
                    return true;
                } else if (OldActionBookingHelicopterResultData.pBookingHeliResult.wBookingLocation != (ActionBookingHelicopterResultData.pBookingHeliResult.wBookingLocation == string.Empty ? "0" : ActionBookingHelicopterResultData.pBookingHeliResult.wBookingLocation)) {
                    return true;
                } else if (OldActionBookingHelicopterResultData.pBookingHeliResult.wUseBlackCardFlag != ActionBookingHelicopterResultData.pBookingHeliResult.wUseBlackCardFlag) {
                    return true;
                } else if (OldActionBookingHelicopterResultData.pBookingHeliResult.wIsCharteredFlight != ActionBookingHelicopterResultData.pBookingHeliResult.wIsCharteredFlight) {
                    return true;
                } else if (OldActionBookingHelicopterResultData.pBookingHeliResult.wPaymentMethod != ActionBookingHelicopterResultData.pBookingHeliResult.wPaymentMethod) {
                    return true;
                } else if (OldActionBookingHelicopterResultData.pBookingHeliResult.wReceiptNo != ActionBookingHelicopterResultData.pBookingHeliResult.wReceiptNo) {
                    return true;
                } else if (OldActionBookingHelicopterResultData.pBookingHeliResult.wRouteRid != ActionBookingHelicopterResultData.pBookingHeliResult.wRouteRid) {
                    return true;
                } else if (OldActionBookingHelicopterResultData.pBookingHeliResult.wDepartDt != ActionBookingHelicopterResultData.pBookingHeliResult.wDepartDt) {
                    return true;
                } else if (OldActionBookingHelicopterResultData.pBookingHeliResult.wUnitAmt != ActionBookingHelicopterResultData.pBookingHeliResult.wUnitAmt) {
                    return true;
                } else if (OldActionBookingHelicopterResultData.pBookingHeliResult.wQuantity != ActionBookingHelicopterResultData.pBookingHeliResult.wQuantity) {
                    return true;
                } else if (OldActionBookingHelicopterResultData.pBookingHeliResult.wExpAmt != ActionBookingHelicopterResultData.pBookingHeliResult.wExpAmt) {
                    return true;
                } else if (OldActionBookingHelicopterResultData.pBookingHeliResult.wTotalAmt != ActionBookingHelicopterResultData.pBookingHeliResult.wTotalAmt) {
                    return true;
                } else if (OldActionBookingHelicopterResultData.pBookingHeliResult.wCost != ActionBookingHelicopterResultData.pBookingHeliResult.wCost) {
                    return true;
                } else if (OldActionBookingHelicopterResultData.pBookingHeliResult.wCurrCode != ActionBookingHelicopterResultData.pBookingHeliResult.wCurrCode) {
                    return true;
                } else if (OldActionBookingHelicopterResultData.pBookingHeliResult.wAdditionalExp != ActionBookingHelicopterResultData.pBookingHeliResult.wAdditionalExp) {
                    return true;
                } else if (OldActionBookingHelicopterResultData.pBookingHeliResult.wRemark != ActionBookingHelicopterResultData.pBookingHeliResult.wRemark) {
                    return true;
                } else if (OldActionBookingHelicopterResultData.pBookingHeliResult.wHandlingFee != ActionBookingHelicopterResultData.pBookingHeliResult.wHandlingFee) {
                    return true;
                } else if (OldActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus != ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus) {
                    return true;
                } else if (OldActionBookingHelicopterResultData.pBookingResult.wEventCodeRid != UcTravelPackageVM.wEventCodeRid) {
                    return true;
                } else if (OldActionBookingHelicopterResultData.pBookingResult.wTravePkgRid.ToString() != UcTravelPackageVM.wTravePkgRid) {
                    return true;
                } else if (OldActionBookingHelicopterResultData.pBookingResult.wDebitDt != UCDebitDateVM.wDebitDate) {
                    return true;
                } else if (OldActionBookingHelicopterResultData.pBookingResult.wExpDt != UCDebitDateVM.wExpenseDateTime) {
                    return true;
                }
            }
            return false;
        }

        private bool CheckVoucherChanges() {
            // Voucher check
            if (VoucherLstData != null && OldVoucherLstData != null && OldVoucherLstData.Count != VoucherLstData.Count)
                return true;
            else {
                if (RemoveVoucherLstData.Count > 0)
                    return true;
            }
            return false;
        }

        private void ClearCostAndPrice() {
            ShowMessage(DialogType.Caution, Lang.msgUpdatePriceCostOnSettingPageFirst);
            GetPriceCostAndHandlingFeeResult = null;
            UnitPrice = 0;
            Cost = 0;
            if (ActionBookingHelicopterResultData != null && ActionBookingHelicopterResultData.pBookingHeliResult != null) {
                ActionBookingHelicopterResultData.pBookingHeliResult.wHandlingFee = 0;
            }
        }

        private bool ComparePassengerInfoDataChanges() {
            if (GetPassengerDetailsByBookingIdResult != null && GetPassengerDetailsByBookingIdResult.Count() > 0 && OriginalGetPassengerDetailsByBookingIdResult == null)
                return true;
            if (OriginalGetPassengerDetailsByBookingIdResult != null && OriginalGetPassengerDetailsByBookingIdResult.Count() > 0) {
                if (GetPassengerDetailsByBookingIdResult.Count() != OriginalGetPassengerDetailsByBookingIdResult.Count())
                    return true;
                else {
                    for (int i = 0; i < GetPassengerDetailsByBookingIdResult.Count(); i++) {
                        if (OriginalGetPassengerDetailsByBookingIdResult[i].wCasinoCardRid != GetPassengerDetailsByBookingIdResult[i].wCasinoCardRid ||
                            OriginalGetPassengerDetailsByBookingIdResult[i].wPersonRid != GetPassengerDetailsByBookingIdResult[i].wPersonRid ||
                            OriginalGetPassengerDetailsByBookingIdResult[i].wRemark != GetPassengerDetailsByBookingIdResult[i].wRemark ||
                            OriginalGetPassengerDetailsByBookingIdResult[i].wRequesterAcc != GetPassengerDetailsByBookingIdResult[i].wRequesterAcc ||
                            OriginalGetPassengerDetailsByBookingIdResult[i].wApplicationType != GetPassengerDetailsByBookingIdResult[i].wApplicationType ||
                            OriginalGetPassengerDetailsByBookingIdResult[i].wApplicationStatus != GetPassengerDetailsByBookingIdResult[i].wApplicationStatus ||
                            OriginalGetPassengerDetailsByBookingIdResult[i].wAmount != GetPassengerDetailsByBookingIdResult[i].wAmount ||
                            OriginalGetPassengerDetailsByBookingIdResult[i].wCost != GetPassengerDetailsByBookingIdResult[i].wCost ||
                            OriginalGetPassengerDetailsByBookingIdResult[i].wIsValidDateLessThanSixMnth != GetPassengerDetailsByBookingIdResult[i].wIsValidDateLessThanSixMnth ||
                            OriginalGetPassengerDetailsByBookingIdResult[i].wRefRid != GetPassengerDetailsByBookingIdResult[i].wRefRid ||
                            OriginalGetPassengerDetailsByBookingIdResult[i].wCancelDebitDt != GetPassengerDetailsByBookingIdResult[i].wCancelDebitDt ||
                            OriginalGetPassengerDetailsByBookingIdResult[i].wCancelDt != GetPassengerDetailsByBookingIdResult[i].wCancelDt ||
                            OriginalGetPassengerDetailsByBookingIdResult[i].wCancelReasonCd != GetPassengerDetailsByBookingIdResult[i].wCancelReasonCd ||
                            OriginalGetPassengerDetailsByBookingIdResult[i].wOtherReason != GetPassengerDetailsByBookingIdResult[i].wOtherReason ||
                            OriginalGetPassengerDetailsByBookingIdResult[i].wStatus != GetPassengerDetailsByBookingIdResult[i].wStatus ||
                            OriginalGetPassengerDetailsByBookingIdResult[i].wPassengerBookingStatus != GetPassengerDetailsByBookingIdResult[i].wPassengerBookingStatus)
                            return true;
                    }
                }
            }

            return false;
        }

        private void CopyOrderData(Object pRecord) {
            if (ActionBookingHelicopterResultData.pBookingResult.RowID > 0 && ActionBookingHelicopterResultData.pBookingHeliResult.wBookingRid > 0) {
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveHeliBookingFirst);
                return;
            }
            SetBookingDetailObject();
            SetBookingHeliDatailObject();
            ActionBookingHelicopterResultDataCopy = ActionBookingHelicopterResultData;
            base.Run_CloseCommand();
            ModelBase _param = new ModelBase() { bData = ActionBookingHelicopterResultDataCopy, bActionType = ActionType.COPY, bFunctionCd = ViewModelCode.HELICOPTERTICKETBOOKINGLST, bRowID = ParamIn.bRowID };
            CreatePopup(typeof(BookingHeliDtlView), string.Empty, _param, true, _param.bActionType);
        }

        private void CreateAdditionalExpenseForChangeOrder(ref UcPassengerInfoModel pModel) {
            AdditionalExpensesDtl = new AdditionalExpensesModel();
            AdditionalExpensesDtl.pAdditionalExpensesDetails = new AdditionalExpensesDetails();
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter = new AdditionalExpenseServiceCounter();
            AdditionalExpensesDtl.pVoucherDetails = new List<VoucherDetails>();
            AdditionalExpensesDtl.pUsedVoucherNoLst = Utils.GeTempUsedVoucherNo(VoucherLstData, ucAdditionalExpensesLstVM);
            SetAdditionalExpensesServiceCounter();
            AdditionalExpensesDtl.pAdditionalExpensesDetails.wOrderNo = ActionBookingHelicopterResultData.pBookingHeliResult.wOrderNo;
            AdditionalExpensesDtl.pAdditionalExpensesDetails.wBookingId = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingRid;
            var response = __repository.GetExpenseTypeAsync(new GetExpenseTypeRt() { pName = null, pwCode = null, pwExpenseCategory = null, bLangCd = LoginInfo.wUsrSysLang, bPageSize = int.MaxValue, pStatus = "A", bIp = LoginInfo.wCurrentIp });
            AdditionalExpensesDtl.pAdditionalExpensesDetails.wOrderNo = ActionBookingHelicopterResultData.pBookingHeliResult.wOrderNo;
            AdditionalExpensesDtl.pAdditionalExpensesDetails.wPaymentMethod = PaymentMethod;
            AdditionalExpensesDtl.pAdditionalExpensesDetails.wCurrcode = ActionBookingHelicopterResultData.pBookingHeliResult.wCurrCode;
            pModel.AdditionalExpenseModel = AdditionalExpensesDtl;
        }

        private void CreateAddtionalExpAsHandlingFee(List<AdditionalExpensesModel> AdditionalExpenseModelList) {
            foreach (AdditionalExpensesModel item in AdditionalExpenseModelList) {
                if (ucAdditionalExpensesLstVM.AdditionalExpensesList != null)
                    item.pAdditionalExpensesDetails.wSeqNo = ucAdditionalExpensesLstVM.AdditionalExpensesList.Count + 1;
                else
                    item.pAdditionalExpensesDetails.wSeqNo = 1;
                LoadExpDataFromAdditionalExpPopup(item);
            }
        }

        private void DeleteAdditonalExpenseDetails(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "ADDITIONALEXPENSESLST");
            }
        }

        private void DeletePassengerInfo(object pRecord) {
            Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "BOOKINGCHECKINPASSENGERLST");
        }

        private UcPassengerInfoModel DoSetupPassengerInfoDetails(UcPassengerInfoModel pUcPassengerInfoModel,
            GetPassengerDetailsByBookingId_BookingResult result, bool isNew) {
            UcPassengerInfoModel _ucPassengerInfoModel = new UcPassengerInfoModel();

            _ucPassengerInfoModel.ReqAgentCode = UcStrCounterAndAccountVM.wAccountRequested;

            if (!isNew && pUcPassengerInfoModel != null) {
                if (ActionBookingHelicopterResultData != null && result != null) {
                    //Open Passenger Info Page from booking page to update data
                    _ucPassengerInfoModel.GetPassengerDetailsResult = new GetPassengerDetailsByBookingId_BookingResult();
                    _ucPassengerInfoModel.GetPassengerDetailsResult = (GetPassengerDetailsByBookingId_BookingResult)RollsMary.Share.Utils.CloneObject(result);
                    _ucPassengerInfoModel.BookingClientStatus = result.wPassengerBookingStatus;
                    _ucPassengerInfoModel.BookingStatus = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus;
                    _ucPassengerInfoModel.ReqAgentCodeIn = result.wRequesterAcc;
                    _ucPassengerInfoModel.GetPassengerDetailsResult.wRouteRid = result.wRouteRid;
                    _ucPassengerInfoModel.GetPassengerDetailsResult.wAmount = result.wAmount;
                    _ucPassengerInfoModel.GetPassengerDetailsResult.wTakeOffDt = result.wTakeOffDt;
                    if (BookingResultData != null && !string.IsNullOrEmpty(BookingResultData.wRefNo)) {
                        _ucPassengerInfoModel.BookingRefNo = Utils.GetPassengerRefNo(BookingResultData.wRefNo, _ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerSeqNo);
                        //_ucPassengerInfoModel.ReqAgentCodeIn = Convert.ToInt64(BookingResultData.wReqAgentCodeIn);
                    } else if (ObjBookingResultData != null && !string.IsNullOrEmpty(ObjBookingResultData.wRefNo)) {
                        _ucPassengerInfoModel.BookingRefNo = ObjBookingResultData.wRefNo;
                        _ucPassengerInfoModel.BookingRefNo = Utils.GetPassengerRefNo(ObjBookingResultData.wRefNo, _ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerSeqNo);
                    }

                    List<SetPassengerTravelDocResult> _setPassengerTravelDocLst = new List<SetPassengerTravelDocResult>();
                    if (ActionBookingHelicopterResultData.pSetPassengerTravelDocResult != null) {
                        List<SetPassengerTravelDocResult> _passengerTravelDocLst = ActionBookingHelicopterResultData.pSetPassengerTravelDocResult.ToList();
                        foreach (var item in _passengerTravelDocLst) {
                            if (item.wSeqNo == result.wPassengerSeqNo) {
                                _setPassengerTravelDocLst.Add(item);
                            }
                            _ucPassengerInfoModel.SetPassengerTravelDocResult = _setPassengerTravelDocLst;
                        }
                    }
                }
            } else {
                _ucPassengerInfoModel.GetPassengerDetailsResult = new GetPassengerDetailsByBookingId_BookingResult();
                _ucPassengerInfoModel.GetPassengerDetailsResult.wRouteRid = RouteRID;
                _ucPassengerInfoModel.wTicketPrice = ActionBookingHelicopterResultData.pBookingHeliResult.wUnitAmt;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wTakeOffDt = wDepartDt;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCrtDt = RollsMary.Share.Utils.Now;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCrtBy = base.UpdateUserRid ?? 0;
                _ucPassengerInfoModel.GetPassengerDetailsResult.RowID = 0;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wStatus = "A";
                _ucPassengerInfoModel.ReqAgentCodeIn = Convert.ToInt64(UcStrCounterAndAccountVM.wAccountRequested);
            }
            _ucPassengerInfoModel.wHandlingFee = ActionBookingHelicopterResultData.pBookingHeliResult.wHandlingFee;
            _ucPassengerInfoModel.wTicketPrice = IsCharteredFlight ? ActionBookingHelicopterResultData.pBookingHeliResult.wTotalAmt : ActionBookingHelicopterResultData.pBookingHeliResult.wUnitAmt;
            _ucPassengerInfoModel.wDepartDt = ActionBookingHelicopterResultData.pBookingHeliResult.wDepartDt;
            _ucPassengerInfoModel.wDebitDt = UCDebitDateVM.wDebitDate;
            _ucPassengerInfoModel.wExpDt = UCDebitDateVM.wExpenseDateTime;
            _ucPassengerInfoModel.BookingType = BookingType.HELI;
            _ucPassengerInfoModel.IsCharteredFlight = IsCharteredFlight;
            if (ActionBookingHelicopterResultData != null && ActionBookingHelicopterResultData.pBookingHeliResult != null) {
                _ucPassengerInfoModel.BookingRid = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingRid;
                _ucPassengerInfoModel.BookingStatus = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus.ToString();
            }
            return _ucPassengerInfoModel;
        }

        private void EditAdditonalExpenseDetails(object pRecord) {
            AdditionalExpensesDetails result = pRecord as AdditionalExpensesDetails;
            ModelBase _param = new ModelBase() { bData = new GetAdditionalExpenseResult(), bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bPageActionType = "AdditionalExpenseDetails";
            _param.bRowID = result.wBookingRefRid;
            _param.bMsg = "Room";
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.UPDATE, true, false);
            LoadAdditionalExpenseDetails(BookingResultData.RowID);
        }

        private async void EditCashTransfer(object pRecord) {
            GetCashTransferLst_UserControlResult _rec = pRecord as GetCashTransferLst_UserControlResult;
            ModelBase _param = new ModelBase() { bRowID = _rec.RowID, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            CreatePopup(typeof(CashTransferDtlView), "", _param, true, ActionType.UPDATE);
            UcCashTransferVM.BookingRid = ActionBookingHelicopterResultData.pBookingResult.RowID;
            await UcCashTransferVM.LoadData();
        }

        private void EditPassengerInfo(object pRecord) {
            // 如果包機狀態下，修改行程，沒有保存就Edit小單，在小單Save，但是大單放棄Save，可能會導致航線、出發時間不一致
            // 此處Popup Message，先保存后才能Edit小單
            if (ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus == "CO") {
                ShowMessage(DialogType.Caution, Lang.txtChangingHeliOrder);
                return;
            }

            //Note : This List contains only 2 elements, first, passenger info data,  and second, its copy of original one that can be used to reset data.
            List<UcPassengerInfoModel> _passengerInfoLst = new List<UcPassengerInfoModel>();

            // ---- SMS
            long _rowIDSMS = (pRecord as GetPassengerDetailsByBookingId_BookingResult).RowID;
            //-------------------------------------------

            //Actual passenger info data, the first element
            GetPassengerDetailsByBookingId_BookingResult result = pRecord as GetPassengerDetailsByBookingId_BookingResult;
            UcPassengerInfoModel _passengerinfoData = DoSetupPassengerInfoDetails(new UcPassengerInfoModel(), result, false);
            _passengerinfoData.wRouteRid = RouteRID; //ActionBookingHelicopterResultData.pBookingHeliResult.wRouteRid;
            _passengerinfoData.wTicketPrice = UnitPrice;//(decimal)ActionBookingHelicopterResultData.pBookingHeliResult.wExpAmt;
            //處理中狀態，修改了大單的出發日期，客戶資料那裡的出發日期要跟著變化
            if (ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus == "P") {
                _passengerinfoData.wDepartDt = wDepartDt;
            } else {
                _passengerinfoData.wDepartDt = result.wTakeOffDt;
            }
            _passengerInfoLst.Add(_passengerinfoData);

            //Original passenger info data, the second element
            result = OriginalGetPassengerDetailsByBookingIdResult.Where(obj => obj.RowID == result.RowID).FirstOrDefault(); // Reload original data
            _passengerinfoData = DoSetupPassengerInfoDetails(new UcPassengerInfoModel(), result, false);
            _passengerinfoData.wRouteRid = RouteRID; //ActionBookingHelicopterResultData.pBookingHeliResult.wRouteRid;
            _passengerinfoData.wTicketPrice = UnitPrice;//(decimal)ActionBookingHelicopterResultData.pBookingHeliResult.wExpAmt;
            //處理中狀態，修改了大單的出發日期，客戶資料那裡的出發日期要跟著變化
            if (ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus == "P") {
                _passengerinfoData.wDepartDt = wDepartDt;
            } else {
                _passengerinfoData.wDepartDt = result.wTakeOffDt;
            }
            _passengerInfoLst.Add(_passengerinfoData);

            ModelBase _param = new ModelBase() { bData = new UcPassengerInfoModel(), bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bRowID = result.wPersonRid;
            _param.bMsg = BookingType.HELI.ToString();
            _param.bPageActionType = "UpdatePassengerInfoPageGridDetails";
            _param.bData = _passengerInfoLst;
            CreatePopup(typeof(UcPassengerInfoView), "", _param, true, ActionType.UPDATE);
            if (_param.bPageActionType.Equals("UpdatePassengerInfoPageGridDetails") && _param.bData != null) {
                if (!EditedPassInfoLst.Contains(result.RowID))
                    EditedPassInfoLst.Add(result.RowID);

                if (IsList(_param.bData)) {
                    List<UcPassengerInfoModel> _dataLst = _param.bData as List<UcPassengerInfoModel>;
                    _passengerinfoData = _dataLst.FirstOrDefault() ?? new UcPassengerInfoModel();
                } else {
                    _passengerinfoData = _param.bData as UcPassengerInfoModel;
                }

                BindPassengerInfo(_param);

                if (result.wChangeOrderCount != _passengerinfoData.GetPassengerDetailsResult?.wChangeOrderCount) {
                    if (string.IsNullOrEmpty(__personRidCO)) {
                        __personRidCO += _param.bRowID.ToString();
                    } else {
                        if (!__personRidCO.Contains(_param.bRowID.ToString()))
                            __personRidCO += "," + _param.bRowID.ToString();
                    }
                }
                if (_passengerinfoData.GetPassengerDetailsResult?.wPassengerBookingStatus == "RF") {
                    if (result.wPassengerBookingStatus != _passengerinfoData.GetPassengerDetailsResult?.wPassengerBookingStatus) {
                        if (string.IsNullOrEmpty(__personRidRF)) {
                            __personRidRF += _param.bRowID.ToString();
                        } else {
                            if (!__personRidRF.Contains(_param.bRowID.ToString()))
                                __personRidRF += "," + _param.bRowID.ToString();
                        }
                    }
                }

                //Set For SMS Info
                if (ParamIn.bActionType != ActionType.INSERT && ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus != "P") {
                    VerifyAndBindSMSActionInfo(_rowIDSMS);
                }
            }
        }

        private void EnableHeliFieldsForTravelPkg() {
            UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
            UcStrCounterAndAccountVM.IsUpdate = false;
            UcStrCounterAndAccountVM.LoadData(false);
            UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

            UcStrCounterAndAccountVM.IsUpdate = false;

            IsEnable = true;
            UcStrCounterAndAccountVM.IsEnable = true;
            UCDebitDateVM.IsEnable = true;

            UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
            UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
            UcStrCounterAndAccountVM.IsClientReqEnable = true;
            UcStrCounterAndAccountVM.IsDebitClientEnable = true;

            ActionBookingHelicopterResultData.pBookingHeliResult.wCurrCode = "HKD";
            ActionBookingHelicopterResultData.pBookingHeliResult.wPaymentMethod = PaymentMethod = "DA";
            UCDebitDateVM.wExpenseDateTime = DateTime.Now;
        }

        private string GetStatus(string pStatusCode) {
            if (HeliStatusLst == null) {
                HeliStatusLst = Helper.Utils.GetLookupList("HELICOPTER_BOOKING_STATUS", true, false).ToList();
            }

            if (!string.IsNullOrEmpty(pStatusCode)) {
                return HeliStatusLst.Where(x => x.Key == pStatusCode).FirstOrDefault().Title;
            }
            return string.Empty;
        }

        private bool IsList(object pObj) {
            return pObj is IList && pObj.GetType().IsGenericType && pObj.GetType().GetGenericTypeDefinition().IsAssignableFrom(typeof(List<>));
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
                    BookingResultData.wAsstBookerEmail, BookingResultData.wDeptFollwedCd, BookingResultData.wStaffFollwedRid, BookingResultData.wStaffTelephone,
                    BookingResultData.wOwnerAuthTelephone, BookingResultData.wDepositAmt, BookingResultData.wDepositDebitDt);

                UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = string.Empty;
                UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = string.Empty;
                UCDebitDateVM.wDebitDate = BookingResultData.wDebitDt;
                //UCDebitDateVM.wExpenseDateTime = BookingResultData.wExpDt;
                UCDebitDateVM.wExpenseDateTime = string.IsNullOrEmpty(BookingResultData.wExpDateTime) ? BookingResultData.wExpDt : Convert.ToDateTime(BookingResultData.wExpDateTime);

                UCDebitDateVM.wCancelDate = BookingResultData.wCancelDt;
                UCDebitDateVM.wCancelDebitDate = BookingResultData.wCancelDebitDt;
                UCDebitDateVM.wCancelReason = BookingResultData.wCancelReasonCd;
                UCDebitDateVM.wOtherReason = BookingResultData.wOtherReason;
                //Assign Travel Package Id
                UcTravelPackageVM.wEventCodeRid = BookingResultData.wEventCodeRid;
                if (UcTravelPackageVM.EventCodeLst != null && UcTravelPackageVM.EventCodeLst.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0) {
                    UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.Where(obj => obj.Key == UcTravelPackageVM.wEventCodeRid.ToString()).FirstOrDefault();
                }
                UcTravelPackageVM.wTravePkgRid = BookingResultData.wTravePkgRid.ToString();
                UcTravelPackageVM.IsUseTravelPackage = BookingResultData.wUseTravelPkg == 'Y' ? true : false;

                ActionBookingHelicopterResultData.pBookingResult.RowID = BookingResultData.RowID;
                ActionBookingHelicopterResultData.pBookingResult.wAgentCode = UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode;
                ActionBookingHelicopterResultData.pBookingResult.wGiftReasonCd = BookingResultData.wGiftReasonCd;
                ActionBookingHelicopterResultData.pBookingResult.wDebitDt = BookingResultData.wDebitDt;
                ActionBookingHelicopterResultData.pBookingResult.wExpDt = BookingResultData.wExpDt;
                ActionBookingHelicopterResultData.pBookingResult.wEventCodeRid = BookingResultData.wEventCodeRid;
                ActionBookingHelicopterResultData.pBookingResult.wTravePkgRid = BookingResultData.wTravePkgRid;
            }
        }

        private async Task LoadBookingDetailsByTravelPackage(ActionBookingTravelPackageRt objTravelPackage) {
            if (objTravelPackage != null) {
                UcStrCounterAndAccountVM.IsEditMode = true;
                await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(objTravelPackage.pBookingResult.wDebitCounterRid,
                    objTravelPackage.pBookingResult.wReqCounterRid, objTravelPackage.pBookingResult.wReqAgentCodeIn,
                    objTravelPackage.pBookingResult.wDebitAgentCodeIn, objTravelPackage.pBookingResult.wAsstBooker,
                    objTravelPackage.pBookingResult.wAssBookerTel, objTravelPackage.pBookingResult.wReqCustomerRid,
                    objTravelPackage.pBookingResult.wReqDepartment, objTravelPackage.pBookingResult.wReqUserRid,
                    objTravelPackage.pBookingResult.wDebitCustomerRid, objTravelPackage.pBookingResult.wApprovalAgentCodeIn,
                    objTravelPackage.pBookingResult.wAsstBookerEmail, objTravelPackage.pBookingResult.wDeptFollwedCd, objTravelPackage.pBookingResult.wStaffFollwedRid, objTravelPackage.pBookingResult.wStaffTelephone, objTravelPackage.pBookingResult.wOwnerAuthTelephone);

                UCDebitDateVM.wDebitDate = objTravelPackage.pBookingResult.wDebitDt;
                UCDebitDateVM.wExpenseDateTime = objTravelPackage.pBookingResult.wExpDt;
                UCDebitDateVM.wCancelDate = objTravelPackage.pBookingResult.wCancelDt;
                UCDebitDateVM.wCancelDebitDate = objTravelPackage.pBookingResult.wCancelDebitDt;
                UCDebitDateVM.wCancelReason = objTravelPackage.pBookingResult.wCancelReasonCd;
                UCDebitDateVM.wOtherReason = objTravelPackage.pBookingResult.wOtherReason == null ? string.Empty : objTravelPackage.pBookingResult.wOtherReason;
            }
        }

        private async Task LoadBookingDetailsByTravelPackage(GetHeliDetailsByPackageIdResult objTravelPackage) {
            GetBookingRp _rp = __repository.GetBooking(new GetBookingRt() { pBookingId = objTravelPackage.wBookingRid, bIp = LoginInfo.wCurrentIp });
            if (!_rp.msg.Equals("OK") || _rp.wRecordCount <= 0) {
                return;
            }
            BookingResultData = _rp.wLst.FirstOrDefault();
            await LoadBookingDetailData();
        }

        private async Task LoadDropDownData() {
            try {
                IsReceiptShow = true;

                ObservableCollection<Option> _currencyLst = null;
                ObservableCollection<Option> _paymentMethodLst = null;
                ObservableCollection<Option> _locationLst = null;
                ObservableCollection<Option> _giftReasonLst = null;
                ObservableCollection<Option> _routeList = null;
                ObservableCollection<Option> _supplierLst = null;
                List<Option> _heliStatusLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _currencyLst = Helper.Utils.GetLookupList("CURRENCY"),
                        () => _paymentMethodLst = Helper.Utils.GetLookupList("PAYMENT_TYPE"),
                        () => _locationLst = Helper.Utils.GetLookupList("HELICOPTER_BOOKING_LOCATION"),
                        () => _routeList = this.LoadRoute(),
                        () => _heliStatusLst = Helper.Utils.GetLookupList("HELICOPTER_BOOKING_STATUS", true, false).ToList(),
                        () => _giftReasonLst = Helper.Utils.GetLookupList(CRMConstant.GiftReason),
                        () => _supplierLst = Helper.Utils.GetLookupList("HELICOPTER_BOOKING_LOCATION"));
                });

                CurrencyLst = _currencyLst;
                PaymentMethodLst = _paymentMethodLst;
                LocationLst = _locationLst;
                RouteLst = _routeList;
                SupplierLst = _supplierLst;
                if (RouteRID >= 0 && RouteLst != null && RouteLst.Count > 0) {
                    SelectedRoute = RouteLst.Where(dl => dl.Key == RouteRID.ToString()).FirstOrDefault();
                }
                HeliStatusLst = _heliStatusLst;
                GiftReasonLst = _giftReasonLst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private void LoadExpDataFromAdditionalExpPopup(object param) {
            List<AdditionalExpensesDetails> tmpGridList = new List<AdditionalExpensesDetails>();
            if (ucAdditionalExpensesLstVM.AdditionalExpensesList != null) {
                tmpGridList = ucAdditionalExpensesLstVM.AdditionalExpensesList;
            }
            ucAdditionalExpensesLstVM.AdditionalExpensesList = null;

            AdditionalExpensesModel output = param as AdditionalExpensesModel;
            output.pAdditionalExpensesDetails.pVoucherList = output.pVoucherDetails;
            tmpGridList.Add(output.pAdditionalExpensesDetails);
            ucAdditionalExpensesLstVM.AdditionalExpensesList = tmpGridList;
            SetAdditionalFee();
        }

        private void LoadHeliBookingDetailData(GetBookingHeliResult BookingHeliResultData) {
            if (BookingHeliResultData != null) {
                GetBookingHeliResult _result;
                _result = (ParamIn.bData as GetBookingHeliResult);

                if (_result == null)
                    return;

                ActionBookingHelicopterResultData.pBookingHeliResult.wChangeOrderCount = _result.wChangeOrderCount;
                ActionBookingHelicopterResultData.pBookingHeliResult.RowID = _result.RowID;
                ActionBookingHelicopterResultData.pBookingHeliResult.wBookingRid = _result.wBookingRid;

                ActionBookingHelicopterResultData.pBookingHeliResult.wOrderNo = _result.wOrderNo;
                PaymentMethod = _result.wPaymentMethod;
                ActionBookingHelicopterResultData.pBookingHeliResult.wUseBlackCardFlag = _result.wUseBlackCardFlag;
                IsCharteredFlight = _result.wIsCharteredFlight == 'Y';

                if (_result.wDepartDt != null && (!_result.wDepartDt.Equals(DateTime.MinValue))) {
                    ActionBookingHelicopterResultData.pBookingHeliResult.wDepartDt = _result.wDepartDt;
                    //wDepartDt = _result.wDepartDt;
                    wDepartDt = string.IsNullOrEmpty(_result.wDepartDateTime) ? _result.wDepartDt : Convert.ToDateTime(_result.wDepartDateTime);
                }

                ActionBookingHelicopterResultData.pBookingHeliResult.wRouteRid = RouteRID = _result.wRouteRid;
                if (RouteRID >= 0 && RouteLst != null && RouteLst.Count > 0) {
                    SelectedRoute = RouteLst.Where(dl => dl.Key == RouteRID.ToString()).FirstOrDefault();
                }

                UnitPrice = _result.wUnitAmt;
                Quantity = _result.wQuantity;
                TotalAmount = _result.wTotalAmt;

                ActionBookingHelicopterResultData.pBookingHeliResult.wHandlingFee = _result.wHandlingFee;
                ActionBookingHelicopterResultData.pBookingHeliResult.wExpAmt = _result.wExpAmt;
                ActionBookingHelicopterResultData.pBookingHeliResult.wBookingLocation = _result.wBookingLocation;
                ActionBookingHelicopterResultData.pBookingHeliResult.wCurrCode = _result.wCurrCode;
                ActionBookingHelicopterResultData.pBookingHeliResult.wAdditionalExp = _result.wAdditionalExp;
                ActionBookingHelicopterResultData.pBookingHeliResult.wRemark = _result.wRemark;
                ActionBookingHelicopterResultData.pBookingHeliResult.wReceiptNo = _result.wReceiptNo;
                ActionBookingHelicopterResultData.pBookingHeliResult.wSeqNo = _result.wSeqNo;
                ActionBookingHelicopterResultData.pBookingHeliResult.wTicketId = _result.wTicketId;
                ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus = _result.wBookingStatus;

                if (!string.IsNullOrEmpty(_result.wTicketNo)) {
                    TicketNo = Lang.wBookingRefNo + " " + _result.wTicketNo;
                }

                HeliCopterBookingStatus = _result.wBookingStatus;

                UCDebitDateVM.UcUpdatedbyVM.wUpdByCName = _result.wUpdByCName;
                UCDebitDateVM.UcUpdatedbyVM.wUpdDt = _result.wUpdDt;
                UCDebitDateVM.UcUpdatedbyVM.wCreateDate = _result.wCrtDt;
                UCDebitDateVM.UcUpdatedbyVM.wCreatedByCName = _result.wCreatedByCName;
                UCDebitDateVM.UcUpdatedbyVM.IsShow = true;

                Cost = _result.wCost;
                IsChangeOrder = _result.wChangeOrderCount > 0;
            }
        }

        private void LoadHeliBookingDetailDataCopy(ActionBookingHeliRt tempActionBookingHelicopterResultDataCopy) {
            ActionBookingHelicopterResultData.pBookingHeliResult.wOrderNo = tempActionBookingHelicopterResultDataCopy.pBookingHeliResult.wOrderNo;
            PaymentMethod = tempActionBookingHelicopterResultDataCopy.pBookingHeliResult.wPaymentMethod;
            ActionBookingHelicopterResultData.pBookingHeliResult.wUseBlackCardFlag = tempActionBookingHelicopterResultDataCopy.pBookingHeliResult.wUseBlackCardFlag;
            ActionBookingHelicopterResultData.pBookingHeliResult.wRouteRid = RouteRID = tempActionBookingHelicopterResultDataCopy.pBookingHeliResult.wRouteRid;
            ActionBookingHelicopterResultData.pBookingHeliResult.wBookingLocation = tempActionBookingHelicopterResultDataCopy.pBookingHeliResult.wBookingLocation;
            if (RouteRID >= 0 && RouteLst != null && RouteLst.Count > 0) {
                SelectedRoute = RouteLst.Where(dl => dl.Key == RouteRID.ToString()).FirstOrDefault();
            }
            if (tempActionBookingHelicopterResultDataCopy.pBookingHeliResult.wDepartDt != null && (!tempActionBookingHelicopterResultDataCopy.pBookingHeliResult.wDepartDt.Equals(DateTime.MinValue))) {
                wDepartDt = ActionBookingHelicopterResultData.pBookingHeliResult.wDepartDt = tempActionBookingHelicopterResultDataCopy.pBookingHeliResult.wDepartDt;
                if (!string.IsNullOrEmpty((ActionBookingHelicopterResultData.pBookingHeliResult.wDepartDateTime)))
                    wDepartDt = Convert.ToDateTime(ActionBookingHelicopterResultData.pBookingHeliResult.wDepartDateTime);
            }
            UnitPrice = tempActionBookingHelicopterResultDataCopy.pBookingHeliResult.wUnitAmt;
            Quantity = 0; //tempActionBookingHelicopterResultDataCopy.pBookingHeliResult.wQuantity;
            TotalAmount = 0; //tempActionBookingHelicopterResultDataCopy.pBookingHeliResult.wTotalAmt;

            ActionBookingHelicopterResultData.pBookingHeliResult.wHandlingFee = tempActionBookingHelicopterResultDataCopy.pBookingHeliResult.wHandlingFee;
            ActionBookingHelicopterResultData.pBookingHeliResult.wExpAmt = tempActionBookingHelicopterResultDataCopy.pBookingHeliResult.wExpAmt;
            ActionBookingHelicopterResultData.pBookingHeliResult.wCurrCode = tempActionBookingHelicopterResultDataCopy.pBookingHeliResult.wCurrCode;
            ActionBookingHelicopterResultData.pBookingHeliResult.wRemark = tempActionBookingHelicopterResultDataCopy.pBookingHeliResult.wRemark;
            ActionBookingHelicopterResultData.pBookingHeliResult.wReceiptNo = tempActionBookingHelicopterResultDataCopy.pBookingHeliResult.wReceiptNo;
            ActionBookingHelicopterResultData.pBookingHeliResult.wSeqNo = tempActionBookingHelicopterResultDataCopy.pBookingHeliResult.wSeqNo;
            ActionBookingHelicopterResultData.pBookingHeliResult.wTicketId = tempActionBookingHelicopterResultDataCopy.pBookingHeliResult.wTicketId;
            Cost = 0; //tempActionBookingHelicopterResultDataCopy.pBookingHeliResult.wCost;
            IsCharteredFlight = ActionBookingHelicopterResultData.pBookingHeliResult.wIsCharteredFlight == 'Y' ? true : false;
            ActionBookingHelicopterResultData.pBookingHeliResult.wBookingLocation = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingLocation;
        }

        private void LoadHeliBookingDetailsByTravelPkg(GetHeliDetailsByPackageIdResult objTravelPackage) {
            if (objTravelPackage != null) {
                wDepartDt = objTravelPackage.wDepartDt;

                ActionBookingHelicopterResultData.pBookingHeliResult.RowID = objTravelPackage.RowID;
                ActionBookingHelicopterResultData.pBookingHeliResult.wBookingRid = objTravelPackage.wBookingRid;

                ActionBookingHelicopterResultData.pBookingHeliResult.wOrderNo = objTravelPackage.wOrderNo;
                PaymentMethod = objTravelPackage.wPaymentMethod;
                ActionBookingHelicopterResultData.pBookingHeliResult.wUseBlackCardFlag = objTravelPackage.wUseBlackCardFlag;
                RouteRID = objTravelPackage.wRouteRid;
                if (RouteRID >= 0 && RouteLst != null && RouteLst.Count > 0) {
                    SelectedRoute = RouteLst.Where(dl => dl.Key == RouteRID.ToString()).FirstOrDefault();
                }
                if (objTravelPackage.wDepartDt != null && (!objTravelPackage.wDepartDt.Equals(DateTime.MinValue))) {
                    ActionBookingHelicopterResultData.pBookingHeliResult.wDepartDt = objTravelPackage.wDepartDt;
                    wDepartDt = objTravelPackage.wDepartDt;
                }

                UnitPrice = objTravelPackage.wUnitAmt;
                Quantity = objTravelPackage.wQuantity;
                TotalAmount = objTravelPackage.wTotalAmt;

                ActionBookingHelicopterResultData.pBookingHeliResult.wHandlingFee = objTravelPackage.wHandlingFee;
                ActionBookingHelicopterResultData.pBookingHeliResult.wExpAmt = objTravelPackage.wExpAmt;
                ActionBookingHelicopterResultData.pBookingHeliResult.wBookingLocation = objTravelPackage.wBookingLocationCode;
                ActionBookingHelicopterResultData.pBookingHeliResult.wCurrCode = objTravelPackage.wCurrCode;
                ActionBookingHelicopterResultData.pBookingHeliResult.wAdditionalExp = objTravelPackage.wAdditionalExp.HasValue ? objTravelPackage.wAdditionalExp.Value : 0;
                ActionBookingHelicopterResultData.pBookingHeliResult.wRemark = objTravelPackage.wRemark;
                ActionBookingHelicopterResultData.pBookingHeliResult.wReceiptNo = objTravelPackage.wReceiptNo;
                ActionBookingHelicopterResultData.pBookingHeliResult.wSeqNo = objTravelPackage.wSeqNo;
                ActionBookingHelicopterResultData.pBookingHeliResult.wTicketId = objTravelPackage.wTicketId;
                ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus = objTravelPackage.wBookingStatus;
                TicketNo = Lang.wBookingRefNo + " " + objTravelPackage.wRefNo;
                HeliCopterBookingStatus = objTravelPackage.wBookingStatus;

                UCDebitDateVM.UcUpdatedbyVM.wUpdByCName = objTravelPackage.wUpdByCName;
                UCDebitDateVM.UcUpdatedbyVM.wUpdDt = objTravelPackage.wUpdDt;
                UCDebitDateVM.UcUpdatedbyVM.wCreateDate = objTravelPackage.wCrtDt;
                UCDebitDateVM.UcUpdatedbyVM.wCreatedByCName = objTravelPackage.wCreatedByCName;
                UCDebitDateVM.UcUpdatedbyVM.IsShow = true;

                Cost = objTravelPackage.wCost;
            }
        }

        private void LoadOtherDataByTravelPkg(GetHeliDetailsByPackageIdResult objTravelPackage) {
            if (objTravelPackage != null) {
                UCDebitDateVM.UcUpdatedbyVM.wUpdByCName = objTravelPackage.wUpdByCName;
                UCDebitDateVM.UcUpdatedbyVM.wUpdDt = objTravelPackage.wUpdDt;
                UCDebitDateVM.UcUpdatedbyVM.wCreateDate = objTravelPackage.wCrtDt;
                UCDebitDateVM.UcUpdatedbyVM.wCreatedByCName = objTravelPackage.wCreatedByCName;
                UCDebitDateVM.UcUpdatedbyVM.IsShow = true;

                GeteVoucherRp _eVoucherLst = __repository.GeteVoucher(new GeteVoucherRt() { pwBookingRid = objTravelPackage.wBookingRid, bIp = LoginInfo.wCurrentIp });
                if (_eVoucherLst.wRecordCount > 0) {
                    LoadVocherLst(_eVoucherLst.wLst.ToList());
                }
            }
        }

        private ObservableCollection<Option> LoadRoute() {
            ObservableCollection<Option> _routeList = new ObservableCollection<Option>();
            var _u = Common.GetRouteLst();
            _routeList.Add(new Option { Title = string.Empty, Key = " " });
            if (_u != null) {
                foreach (var result in _u.Where(x => x.wVehicle == "HELI").ToList()) {
                    _routeList.Add(new Option { Title = result.wRouteFromCode + "->" + result.wRouteToCode + ", " + result.wRouteFrom + "->" + result.wRouteTo, Key = result.RowID.ToString() });
                }
                RouteLst = _routeList;
                if (RouteRID >= 0 && RouteLst != null && RouteLst.Count > 0) {
                    SelectedRoute = RouteLst.Where(dl => dl.Key == RouteRID.ToString()).FirstOrDefault();
                }
            }
            return _routeList;
        }

        //private void LoadTravelAgency() { ---没看到别的地方调用到travelAgencyList
        //    List<Option> travelAgencyList = new List<Option>();
        //    GetTravelAgencyListRp _u = __repository.GetTravelAgencyList(new GetTravelAgencyListRt() { bPageSize = int.MaxValue, pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang });
        //    travelAgencyList.Add(new Option { Title = string.Empty, Key = "0" });
        //    if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
        //        foreach (GetTravelAgencyList_BookingResult result in _u.wLst.Where(obj => obj.wIsHelicopter == 'Y'))
        //            travelAgencyList.Add(new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString() });
        //    }
        //}

        private async Task LoadUcStrCounterAndAccountCopy(ActionBookingHeliRt tempActionBookingHelicopterResultDataCopy) {
            UcStrCounterAndAccountVM.IsEditMode = true;
            BookingResultData.wDebitCounterRid = tempActionBookingHelicopterResultDataCopy.pBookingResult.wDebitCounterRid;
            BookingResultData.wReqCounterRid = tempActionBookingHelicopterResultDataCopy.pBookingResult.wReqCounterRid;
            BookingResultData.wReqAgentCodeIn = tempActionBookingHelicopterResultDataCopy.pBookingResult.wReqAgentCodeIn;
            BookingResultData.wDebitAgentCodeIn = tempActionBookingHelicopterResultDataCopy.pBookingResult.wDebitAgentCodeIn;
            BookingResultData.wAsstBooker = tempActionBookingHelicopterResultDataCopy.pBookingResult.wAsstBooker;
            BookingResultData.wAssBookerTel = tempActionBookingHelicopterResultDataCopy.pBookingResult.wAssBookerTel;
            BookingResultData.wReqCustomerRid = tempActionBookingHelicopterResultDataCopy.pBookingResult.wReqCustomerRid;
            BookingResultData.wReqDepartment = tempActionBookingHelicopterResultDataCopy.pBookingResult.wReqDepartment;
            BookingResultData.wReqUserRid = tempActionBookingHelicopterResultDataCopy.pBookingResult.wReqUserRid;
            BookingResultData.wDebitCustomerRid = tempActionBookingHelicopterResultDataCopy.pBookingResult.wDebitCustomerRid;
            BookingResultData.wApprovalAgentCodeIn = tempActionBookingHelicopterResultDataCopy.pBookingResult.wApprovalAgentCodeIn;
            BookingResultData.wAsstBookerEmail = tempActionBookingHelicopterResultDataCopy.pBookingResult.wAsstBookerEmail;
            BookingResultData.wDeptFollwedCd = tempActionBookingHelicopterResultDataCopy.pBookingResult.wDeptFollwedCd;
            BookingResultData.wStaffFollwedRid = tempActionBookingHelicopterResultDataCopy.pBookingResult.wStaffFollwedRid;
            BookingResultData.wStaffTelephone = tempActionBookingHelicopterResultDataCopy.pBookingResult.wStaffTelephone;
            BookingResultData.wOwnerAuthTelephone = tempActionBookingHelicopterResultDataCopy.pBookingResult.wOwnerAuthTelephone;
            BookingResultData.wDepositAmt = tempActionBookingHelicopterResultDataCopy.pBookingResult.wDepositAmt;
            BookingResultData.wEventCodeRid = tempActionBookingHelicopterResultDataCopy.pBookingResult.wEventCodeRid;
            BookingResultData.wTravePkgRid = tempActionBookingHelicopterResultDataCopy.pBookingResult.wTravePkgRid;
            await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(BookingResultData.wDebitCounterRid, BookingResultData.wReqCounterRid,
                BookingResultData.wReqAgentCodeIn, BookingResultData.wDebitAgentCodeIn, BookingResultData.wAsstBooker, BookingResultData.wAssBookerTel,
                BookingResultData.wReqCustomerRid, BookingResultData.wReqDepartment, BookingResultData.wReqUserRid,
                BookingResultData.wDebitCustomerRid, BookingResultData.wApprovalAgentCodeIn,
                BookingResultData.wAsstBookerEmail, BookingResultData.wDeptFollwedCd, BookingResultData.wStaffFollwedRid, BookingResultData.wStaffTelephone,
                BookingResultData.wOwnerAuthTelephone, BookingResultData.wDepositAmt);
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
                    rt.wLineGrp = string.IsNullOrWhiteSpace(item.wLineGrp) ? string.Empty : item.wLineGrp; //item.wLineGrp;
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
                OldVoucherLstData = new ObservableCollection<SeteVoucherResult>(VoucherLstData);
            }
        }

        private void LoadVoucher(long pBookingRid) {
            GeteVoucherRp _eVoucherLst = __repository.GeteVoucher(new GeteVoucherRt() { pwBookingRid = pBookingRid, bIp = LoginInfo.wCurrentIp });
            if (_eVoucherLst.wRecordCount > 0) {
                LoadVocherLst(_eVoucherLst.wLst.ToList());
            } else {
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();
            }
        }

        private void LoadVoucherDataFromAdditionalExpPopup(object param) {
            AdditionalExpensesModel result = param as AdditionalExpensesModel;

            if (VoucherLstData == null)
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();
            SeteVoucherResult rt;

            if (result != null && result.pVoucherDetails != null && result.pVoucherDetails.Count > 0) {
                foreach (VoucherDetails item in result.pVoucherDetails) {
                    rt = new SeteVoucherResult();
                    rt.RowID = item.RowID;
                    rt.wVoucherRid = item.wVoucherRid;
                    rt.wVoucherNo = item.wVoucherNo.ToString();
                    rt.wVoucherType = item.wVoucherType;
                    rt.wAmount = item.wAmount;
                    rt.wServiceCounterName = item.wServiceCounterName;
                    rt.wServiceCounterRid = item.wServiceCounterRid;
                    rt.wLineGrp = item.wLineGrp;//CurrentLineGrp;
                    rt.wCurrCode = item.wCurrCode;
                    rt.wRemark = item.wRemark;
                    rt.wTicketType = item.wVoucherType;
                    rt.wSeqNo = 1;
                    rt.wStatus = "I";
                    rt.wCrtDt = RollsMary.Share.Utils.Now;
                    rt.wCrtBy = base.UpdateUserRid ?? 0;
                    //rt.wUpdBy = (long)LoginInfo.wUserRid;
                    rt.wUpdBy = base.UpdateUserRid ?? 0;
                    rt.wUpdDt = RollsMary.Share.Utils.Now;
                    if (ActionBookingHelicopterResultData != null && ActionBookingHelicopterResultData.pBookingHeliResult != null && ActionBookingHelicopterResultData.pBookingHeliResult.wBookingRid > 0) {
                        rt.wBookingRid = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingRid;
                    }

                    var q = VoucherLstData.ToList().IndexOf(VoucherLstData.Where(obj => obj.wVoucherRid == item.wVoucherRid).FirstOrDefault());
                    if (q > -1) {
                        VoucherLstData[q] = rt;
                    } else
                        VoucherLstData.Add(rt);
                }
            }
        }

        private void LockUnLockFields(string status) {
            /* ----- Grid Visibility Common Code Started ----- */
            UpdateGridVisibilityHandler(status);
            ucAdditionalExpensesLstVM.IsVisibleAddAdditionalExpBtn = AdditionalExpGridStatusHandler.AddVisibility;
            ucAdditionalExpensesLstVM.IsVisibleDeleteAdditionalExpBtn = AdditionalExpGridStatusHandler.DeleteVisibility;
            ucAdditionalExpensesLstVM.IsVisibleEditAdditionalExpBtn = AdditionalExpGridStatusHandler.EditVisibility;
            /* ----- Grid Visibility Common Code Ended ----- */
            IsRouteAndDateEnabled = false;
            IsNotCancelled = true;
            IsReceiptShow = false;
            #region Booking Related Expenses Transaction
            UcBookingRelatedExpTranVM.IsVisible = true;
            #endregion Booking Related Expenses Transaction
            if (status == null) {
                IsPaymentInProgress = true;
                IsShowGrid = true;
                IsCurrency = true;
                TicketNo = Lang.wBookingRefNo;
                IsRouteAndDateEnabled = true;
                IsReceiptShow = true;
                return;
            }

            if (status.ToLower().Equals("p")) { // In progress
                IsShowGrid = true;
                IsCurrency = false;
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
                IsRouteAndDateEnabled = true;
                IsAdditionalEnable = true;
            } else if (status.ToLower().Equals("c")) { // Completed
                IsCurrency = false;
                IsRouteAndDateEnabled = false;
                IsPaymentInProgress = false;
                IsPaymentMethod_DC = false;
                IsShowGrid = true;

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
            } else if (status.ToLower().Equals("cl") || status.ToLower().Equals("rf")) { // Cancelled
                IsCurrency = false;
                IsNotCancelled = false;
                IsPaymentInProgress = false;
                IsPaymentMethod_DC = false;
                IsRouteAndDateEnabled = false;
                IsShowGrid = false;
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
                UCDebitDateVM.IsCancelVisible = true;
                if (status.ToLower().Equals("rf")) {
                    UCDebitDateVM.IsCancelDebitVisible = true;
                }
                IsAdditionalEnable = true;
            } else if (status.ToLower().Equals("uq")) { // unqualified
                IsCurrency = false;
                IsNotCancelled = false;
                IsPaymentInProgress = false;
                IsPaymentMethod_DC = false;
                IsRouteAndDateEnabled = false;
                IsShowGrid = false;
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
                IsAdditionalEnable = true;
            } else if (status.ToLower().Equals("co")) {
                IsRouteAndDateEnabled = true;
                IsChangeOrder = true;
            } else if (status.ToLower().Equals("dl")) {
                IsucCounterEnable = false;
                IsBookingEnable = false;
                IsClientEnable = false;
                IsVoucherEnable = false;
                IsAdditionalEnable = false;
                IsRelatedDocumentEnable = false;
                IsShowCopy = Visibility.Hidden;
                IsBookingRelatedEnable = false;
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
                UcTravelPackageVM.IsEnable = false;

                // Booking Date fields
                UCDebitDateVM.IsExpenseDateEnable = false;
                UCDebitDateVM.IsDebitDateEnable = false;
                IsAdditionalEnable = true;
            }
        }

        private void OnDeleteAdditionalExpenseData(AdditionalExpensesDetails pRecord) {
            AdditionalExpensesDetails result = pRecord;
            ObservableCollection<SeteVoucherResult> _voucherLstData = VoucherLstData;
            //VoucherLstData = new ObservableCollection<SeteVoucherResult>();
            ActionBookingAdditionalExpensesRt _rt = new ActionBookingAdditionalExpensesRt();
            ActionBookingAdditionalExpensesRt ActionAdditionalExpensesResultData = new ActionBookingAdditionalExpensesRt() { bIp = LoginInfo.wCurrentIp };
            ActionAdditionalExpensesResultData.pAdditionalExpenses = new GetAdditionalExpenseResult();

            Utils.SetAdditionalExpensesDetailsForDelete(result, ref ActionAdditionalExpensesResultData);
            //VoucherLstData = Utils.LoadVoucherForDelete(result.wBookingRefRid, __repository);
            _voucherLstData = Utils.LoadVoucherForDelete(result.wBookingRefRid, __repository);
            if (_voucherLstData != null && _voucherLstData.Count > 0) {
                ActionAdditionalExpensesResultData.pVoucherResult = VoucherLstData.ToArray();
                VoucherLstData = _voucherLstData;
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
            GetPassengerDetailsByBookingId_BookingResult result = pRecord as GetPassengerDetailsByBookingId_BookingResult;
            List<SetPassengerDetailsResult> _passengerList = new List<SetPassengerDetailsResult>();
            if (ActionBookingHelicopterResultData.pPassengerDetailsResult != null) {
                _passengerList = ActionBookingHelicopterResultData.pPassengerDetailsResult.ToList();
            }
            if (ActionBookingHelicopterResultData.pSetPassengerTravelDocResult == null) {
                ActionBookingHelicopterResultData.pSetPassengerTravelDocResult = new List<SetPassengerTravelDocResult>().ToArray();
            }
            var _passengerTravelDocList = ActionBookingHelicopterResultData.pSetPassengerTravelDocResult.ToList();
            //_passengerList.Remove(_passengerList.FirstOrDefault(r => r.wPassengerSeqNo == result.wPassengerSeqNo));
            _passengerList.FindAll(r => r.wPassengerSeqNo == pRecord.wPassengerSeqNo).ForEach(x => x.wStatus = "T");
            _passengerList.FindAll(r => r.wPassengerSeqNo == pRecord.wPassengerSeqNo).ForEach(x => x.wPassengerBookingStatus = "DL");
            //GetPassengerDetailsByBookingIdResult.Remove(result);
            int infoIndex = GetPassengerDetailsByBookingIdResult.IndexOf(pRecord);
            if (infoIndex > -1) {
                GetPassengerDetailsByBookingIdResult[infoIndex].wPassengerBookingStatus = "DL";
                GetPassengerDetailsByBookingIdResult[infoIndex].wStatus = "T";
            }
            if (_passengerTravelDocList != null && _passengerTravelDocList.Count > 0) {
                _passengerTravelDocList.Remove(_passengerTravelDocList.FirstOrDefault(r => r.wSeqNo == result.wPassengerSeqNo));
            }
            ActionBookingHelicopterResultData.pPassengerDetailsResult = _passengerList.ToArray();
            ActionBookingHelicopterResultData.pSetPassengerTravelDocResult = _passengerTravelDocList.ToArray();
            if (GetPassengerDetailsByBookingIdResult?.Any() == true) {
                //数量只包含状态：处理中（P）、完成（C）、取消（CL）、退款（RF），不包含删除（DL）
                Quantity = GetPassengerDetailsByBookingIdResult.Count(r => new string[] { "C", "CL", "P", "RF" }.Contains(r.wPassengerBookingStatus?.ToUpper()));
            }
            ActionBookingHelicopterResultData.pBookingHeliResult.wQuantity = Quantity;

            UpdateBookingByPassengerActions();
        }

        private void OnDeleteVoucherData(SeteVoucherResult pRecord) {
            SeteVoucherResult _temp = pRecord;
            if (VoucherLstData != null && _temp != null) {
                VoucherLstData.Remove(_temp);
                _temp.wStatus = "T";
                RemoveVoucherLstData.Add(_temp);
            }
        }

        private void OpenAddionalExpense() {
            ModelBase _paramAddionalExp = new ModelBase() { bData = new ucAdditionalExpensesDtlView(), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            _paramAddionalExp.bPageActionType = ViewModelCode.ADDITIONALEXPENESINFODTL;
            _paramAddionalExp.bMsg = "Heli";
            __additionalExpensesDetails.wTotalAmt = ActionBookingHelicopterResultData.pBookingHeliResult.wHandlingFee;

            ModelBase _param = new ModelBase() { bData = __additionalExpensesDetails, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            _param.bMsg = string.IsNullOrEmpty(_paramAddionalExp.bMsg) ? "Passanger" : _paramAddionalExp.bMsg;
            _param.bPageActionType = "AdditionalExpenseDetails";
            _param.bRowID = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingRid;
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), "AdditionalExpensesInfoDtlView", _param, true, ActionType.INSERT, true, false);
            if (_param.bPageActionType.Equals("AdditionalExpenseDetails") && !string.IsNullOrEmpty(_param.bGuid)) {
                __chargeGuid = _param.bGuid;
            }
        }

        private async void OpenRelatedCashTransfer() {
            if (UcStrCounterAndAccountVM != null &&
                UCDebitDateVM != null &&
                ActionBookingHelicopterResultData != null &&
                ActionBookingHelicopterResultData.pBookingResult != null &&
                ActionBookingHelicopterResultData.pBookingResult.RowID > 0) {
                GetCashTransferByBookingResult _item = new GetCashTransferByBookingResult() { wOutAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount, wCrtDt = (DateTime)UCDebitDateVM.wDebitDate };
                ModelBase _param = new ModelBase() { bData = _item, bFunctionCd = FunctionCd, bRowID = ActionBookingHelicopterResultData.pBookingResult.RowID, bRefNo = "" };
                CreatePopup(typeof(UcRelatedCashTransferView), "", _param, true);
                if (ActionBookingHelicopterResultData.pBookingHeliResult != null && !string.IsNullOrEmpty(_param.bRefNo) && ActionBookingHelicopterResultData.pBookingHeliResult.wReceiptNo != _param.bRefNo)
                    ActionBookingHelicopterResultData.pBookingHeliResult.wReceiptNo = _param.bRefNo;
                UcCashTransferVM.BookingRid = ActionBookingHelicopterResultData.pBookingResult.RowID;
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

        private void SetAdditionalExpenseServiceCounter() {
            ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter.wAccountRequested = UcStrCounterAndAccountVM.wAccountRequested;
            ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter.wDebitStrCounter = UcStrCounterAndAccountVM.wDebitStrCounter;

            ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter.wAssistantBooker = UcStrCounterAndAccountVM.ComboText;
            ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter.wAssistantBookerPhn = UcStrCounterAndAccountVM.wAssistantBookerPhn;

            ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter.wDebitAccount = UcStrCounterAndAccountVM.wDebitAccount;
            ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter.wDebitAccountName = UcStrCounterAndAccountVM.wDebitAccountName;

            ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter.wClientRequested = UcStrCounterAndAccountVM.wClientRequested;
            ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter.wClientRequestedName = UcStrCounterAndAccountVM.wClientRequestedName;

            ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter.wDebitClientAccount = UcStrCounterAndAccountVM.wDebitClientAccount;
            ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter.wDebitClientAccountName = UcStrCounterAndAccountVM.wDebitClientAccountName;

            ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter.wDepartmentRequested = UcStrCounterAndAccountVM.wDepartmentRequested;
            ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter.wReqStrCounter = UcStrCounterAndAccountVM.wReqStrCounter;
            ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter.wStaffRequested = UcStrCounterAndAccountVM.wStaffRequested;
            ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter.wStaffRequestedName = UcStrCounterAndAccountVM.wStaffRequestedName;

            ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter.wAgentCode1 = UcStrCounterAndAccountVM.UcAgentVM.wAgentCode;
            ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter.wAgentCode2 = UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode;
            ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter.wAgentCName1 = UcStrCounterAndAccountVM.UcAgentVM.wAgentCName;
            ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter.wAgentCName2 = UcStrCounterAndAccountVM.UcAgentVM1.wAgentCName;
            //ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter.wEventCodeRid = UcStrCounterAndAccountVM.wEventCodeRid;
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
                    objAdditionalExpensesResult.SetAdditionalExpenses.wBookingRid = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingRid;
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

        private void SetAdditionalExpensesServiceCounter() {
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wAccountRequested = UcStrCounterAndAccountVM.wAccountRequested;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wDebitStrCounter = UcStrCounterAndAccountVM.wDebitStrCounter;

            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wAssistantBooker = UcStrCounterAndAccountVM.ComboText;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wAssistantBookerPhn = UcStrCounterAndAccountVM.wAssistantBookerPhn;

            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wDebitAccount = UcStrCounterAndAccountVM.wDebitAccount;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wDebitAccountName = UcStrCounterAndAccountVM.wDebitAccountName;

            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wClientRequested = UcStrCounterAndAccountVM.wClientRequested;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wClientRequestedName = UcStrCounterAndAccountVM.wClientRequestedName;

            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wDebitClientAccount = UcStrCounterAndAccountVM.wDebitClientAccount;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wDebitClientAccountName = UcStrCounterAndAccountVM.wDebitClientAccountName;

            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wDepartmentRequested = UcStrCounterAndAccountVM.wDepartmentRequested;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wReqStrCounter = UcStrCounterAndAccountVM.wReqStrCounter;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wStaffRequested = UcStrCounterAndAccountVM.wStaffRequested;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wStaffRequestedName = UcStrCounterAndAccountVM.wStaffRequestedName;

            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wAgentCode1 = UcStrCounterAndAccountVM.UcAgentVM.wAgentCode;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wAgentCode2 = UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wAgentCName1 = UcStrCounterAndAccountVM.UcAgentVM.wAgentCName;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wAgentCName2 = UcStrCounterAndAccountVM.UcAgentVM1.wAgentCName;

            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wDebitDate = UCDebitDateVM.wDebitDate;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wExpDt = UCDebitDateVM.wExpenseDateTime;

            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wDeptFollwedCd = UcStrCounterAndAccountVM.wDeptFollwedCd;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wStaffTelephone = UcStrCounterAndAccountVM.wStaffTelephone;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wOwnerAuthTelephone = UcStrCounterAndAccountVM.wOwnerAuthTelephone;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wAsstBookerEmail = UcStrCounterAndAccountVM.wAsstBookerEmail;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wEventCodeRid = UcTravelPackageVM.wEventCodeRid;
        }

        private void SetAdditionalFee() {
            if (ActionBookingHelicopterResultData != null && ActionBookingHelicopterResultData.pBookingHeliResult != null) {
                ActionBookingHelicopterResultData.pBookingHeliResult.wAdditionalExp = 0;
                if (ucAdditionalExpensesLstVM.AdditionalExpensesList != null && ucAdditionalExpensesLstVM.AdditionalExpensesList.Count > 0) {
                    var _additionalExpensesLst = ucAdditionalExpensesLstVM.AdditionalExpensesList.Where(a => a.wBookingStatus.ToUpper().Equals("C") || a.wBookingStatus.ToUpper().Equals("P"));
                    if (_additionalExpensesLst != null) {
                        ActionBookingHelicopterResultData.pBookingHeliResult.wAdditionalExp = _additionalExpensesLst.Sum(a => a.wTotalAmt);
                    }
                }
            }
        }

        private SetBookingResult SetBookingDetailObject() {
            ActionBookingHelicopterResultData.pBookingResult.wRefNo = this.BookingResultData?.wRefNo;
            ActionBookingHelicopterResultData.pBookingResult.wGUID = Guid.NewGuid();
            ActionBookingHelicopterResultData.pBookingResult.wBookingType = "HELI";// booking type is Helicopter need to modified with enum or mLookup table

            ActionBookingHelicopterResultData.pBookingResult.wDebitCounterRid = Convert.ToInt64(UcStrCounterAndAccountVM.wDebitStrCounter);
            ActionBookingHelicopterResultData.pBookingResult.wReqCounterRid = UcStrCounterAndAccountVM.wReqStrCounter == "" ? 0 : Convert.ToInt64(UcStrCounterAndAccountVM.wReqStrCounter);
            ActionBookingHelicopterResultData.pBookingResult.wAgentCode = UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode;

            ActionBookingHelicopterResultData.pBookingResult.wReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested;

            ActionBookingHelicopterResultData.pBookingResult.wDebitAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount;
            ActionBookingHelicopterResultData.pBookingResult.wApprovalAgentCodeIn = UcStrCounterAndAccountVM.wOwnerCode; // need to change Acount Owner/Authorizier - query how to get

            ActionBookingHelicopterResultData.pBookingResult.wReqCustomerRid = UcStrCounterAndAccountVM.wClientRequested == "" ? 0 : Convert.ToInt64(UcStrCounterAndAccountVM.wClientRequested);
            ActionBookingHelicopterResultData.pBookingResult.wDebitCustomerRid = UcStrCounterAndAccountVM.wDebitClientAccount == "" ? 0 : Convert.ToInt64(UcStrCounterAndAccountVM.wDebitClientAccount);

            ActionBookingHelicopterResultData.pBookingResult.wReqDepartment = UcStrCounterAndAccountVM.wDepartmentRequested;

            ActionBookingHelicopterResultData.pBookingResult.wReqUserRid = 0;
            ActionBookingHelicopterResultData.pBookingResult.wDepositAmt = UcStrCounterAndAccountVM.wDepositAmt;
            ActionBookingHelicopterResultData.pBookingResult.wDepositDebitDt = UcStrCounterAndAccountVM.wDepositDebitDate ?? DateTime.Today;
            ActionBookingHelicopterResultData.pBookingResult.wBookingStatus = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus;

            //if (UcStrCounterAndAccountVM.IsEnable) {
            //    if ((!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wStaffRequested)) && UcStrCounterAndAccountVM.StaffReqLst != null && UcStrCounterAndAccountVM.StaffReqLst.Count > 0) {
            //        string staffSelected = UcStrCounterAndAccountVM.cmbStaffReqText;
            //        var staff = UcStrCounterAndAccountVM.StaffReqLst.FirstOrDefault(obj => obj.wCName == staffSelected);
            //        if (staff != null)
            //            ActionBookingHelicopterResultData.pBookingResult.wReqUserRid = Convert.ToInt64(staff.RowID);
            //    }
            //} else {
            //    ActionBookingHelicopterResultData.pBookingResult.wReqUserRid = UcStrCounterAndAccountVM.wStaffRequested == "" ? 0 : Convert.ToInt64(UcStrCounterAndAccountVM.wStaffRequested);
            //}
            ActionBookingHelicopterResultData.pBookingResult.wReqUserRid = UcStrCounterAndAccountVM.wStaffRequested == "" ? 0 : Convert.ToInt64(UcStrCounterAndAccountVM.wStaffRequested);

            ActionBookingHelicopterResultData.pBookingResult.wAsstBooker = UcStrCounterAndAccountVM.ComboText == null ? "" : UcStrCounterAndAccountVM.ComboText;
            ActionBookingHelicopterResultData.pBookingResult.wAssBookerTel = UcStrCounterAndAccountVM.wAssistantBookerPhn == null ? "" : UcStrCounterAndAccountVM.wAssistantBookerPhn;

            ActionBookingHelicopterResultData.pBookingResult.wDebitDt = (DateTime)UCDebitDateVM.wDebitDate;
            ActionBookingHelicopterResultData.pBookingResult.wExpDt = (DateTime)UCDebitDateVM.wExpenseDateTime;
            ActionBookingHelicopterResultData.pBookingResult.wOtherReason = string.Empty;
            if (new string[] { "RF", "CL" }.Contains(ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus)) {
                ActionBookingHelicopterResultData.pBookingResult.wCancelDt = UCDebitDateVM.wCancelDate;
                ActionBookingHelicopterResultData.pBookingResult.wCancelBy = LoginInfo.wUserRid;
                ActionBookingHelicopterResultData.pBookingResult.wCancelReasonCd = UCDebitDateVM.wCancelReason;
                ActionBookingHelicopterResultData.pBookingResult.wOtherReason = UCDebitDateVM.wOtherReason == null ? string.Empty : UCDebitDateVM.wOtherReason;
                if (ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus == "RF") {
                    ActionBookingHelicopterResultData.pBookingResult.wCancelDebitDt = UCDebitDateVM.wCancelDebitDate;
                }
            }
            ActionBookingHelicopterResultData.pBookingResult.wUseTravelPkg = ((UcTravelPackageVM.IsUseTravelPackage)) ? 'Y' : 'N';
            ActionBookingHelicopterResultData.pBookingResult.wTravePkgRid = (string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) || !UcTravelPackageVM.IsUseTravelPackage) ? 0 : Convert.ToInt64(UcTravelPackageVM.wTravePkgRid);
            ActionBookingHelicopterResultData.pBookingResult.wEventCodeRid = ((UcTravelPackageVM.wEventCodeRid) == 0) ? 0 : UcTravelPackageVM.wEventCodeRid;
            ActionBookingHelicopterResultData.pBookingResult.wDeptFollwedCd = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDeptFollwedCd) ? string.Empty : UcStrCounterAndAccountVM.wDeptFollwedCd;
            ActionBookingHelicopterResultData.pBookingResult.wStaffTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wStaffTelephone) ? string.Empty : UcStrCounterAndAccountVM.wStaffTelephone;
            ActionBookingHelicopterResultData.pBookingResult.wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? UcStrCounterAndAccountVM.wStaffFollwedRid : -1;
            ActionBookingHelicopterResultData.pBookingResult.wAsstBookerEmail = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wAsstBookerEmail) ? string.Empty : UcStrCounterAndAccountVM.wAsstBookerEmail;
            ActionBookingHelicopterResultData.pBookingResult.wOwnerAuthTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wOwnerAuthTelephone) ? string.Empty : UcStrCounterAndAccountVM.wOwnerAuthTelephone;

            return ActionBookingHelicopterResultData.pBookingResult;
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

        private void SetBookingFerryActivityLogForDelete(GetBookingHeliResult result) {
            if (result == null) {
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

        private void SetBookingHeliDatailObject() {
            if (ActionBookingHelicopterResultData.pBookingHeliResult.wUseBlackCardFlag <= 0 || ActionBookingHelicopterResultData.pBookingHeliResult.wUseBlackCardFlag == '\0') {
                ActionBookingHelicopterResultData.pBookingHeliResult.wUseBlackCardFlag = 'F';
            }
            if (ActionBookingHelicopterResultData.pBookingHeliResult.wRemark == null) {
                ActionBookingHelicopterResultData.pBookingHeliResult.wRemark = string.Empty;
            }
            ActionBookingHelicopterResultData.pBookingHeliResult.wIsCharteredFlight = IsCharteredFlight ? 'Y' : 'N';
            ActionBookingHelicopterResultData.pBookingHeliResult.wUnitAmt = UnitPrice;
            ActionBookingHelicopterResultData.pBookingHeliResult.wQuantity = Quantity;
            ActionBookingHelicopterResultData.pBookingHeliResult.wTotalAmt = TotalAmount;
            ActionBookingHelicopterResultData.pBookingHeliResult.wCost = Cost;

            if (wDepartDt != null) {
                ActionBookingHelicopterResultData.pBookingHeliResult.wDepartDt = wDepartDt;
            }
            ActionBookingHelicopterResultData.pBookingHeliResult.wRouteRid = RouteRID;
            ActionBookingHelicopterResultData.pBookingHeliResult.wPaymentMethod = PaymentMethod;
            ActionBookingHelicopterResultData.pBookingHeliResult.wAdditionalExp = ActionBookingHelicopterResultData.pBookingHeliResult.wAdditionalExp;
        }

        private void SetFerryBookingDetails(GetBookingHeliResult result) {
            if (result != null) {
                ActionBookingheliResultData.pBookingHeliResult.RowID = result.RowID;
                if (result.wBookingStatus == "C")
                    ActionBookingheliResultData.pBookingHeliResult.wBookingStatus = "RF";
                else
                    ActionBookingheliResultData.pBookingHeliResult.wBookingStatus = "CL";
                ActionBookingheliResultData.pBookingHeliResult.wUseBlackCardFlag = 'F';
                ActionBookingheliResultData.pBookingHeliResult.wStatus = 'A';
                ActionBookingheliResultData.pBookingHeliResult.wIsCharteredFlight = 'N';
                //ActionBookingheliResultData.pBookingHeliResult.wUpdBy = LoginInfo.wUserRid.GetValueOrDefault();
                ActionBookingheliResultData.pBookingHeliResult.wUpdBy = base.UpdateUserRid ?? 0;

                ActionBookingheliResultData.pBookingResult = new SetBookingResult();
                ActionBookingheliResultData.pBookingResult.RowID = result.wBookingRid;
                //ActionBookingheliResultData.pBookingResult.wUpdBy = LoginInfo.wUserRid.GetValueOrDefault();
                ActionBookingheliResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionBookingheliResultData.pBookingResult.wCancelBy = LoginInfo.wUserRid.GetValueOrDefault();
            }
        }

        private void SetOldObject() {
            OldActionBookingHelicopterResultData = new ActionBookingHeliRt() { bIp = LoginInfo.wCurrentIp };
            OldActionBookingHelicopterResultData.pBookingHeliResult = new GetBookingHeliResult();

            OldActionBookingHelicopterResultData.pBookingHeliResult = (GetBookingHeliResult)RollsMary.Share.Utils.CloneObject(ActionBookingHelicopterResultData.pBookingHeliResult);

            OldActionBookingHelicopterResultData.pBookingResult = new SetBookingResult();
            OldActionBookingHelicopterResultData.pBookingResult = (SetBookingResult)RollsMary.Share.Utils.CloneObject(ActionBookingHelicopterResultData.pBookingResult);
        }

        private void SetPassangerStatus(string pStatus) {
            if (ActionBookingHelicopterResultData.pPassengerDetailsResult != null) {
                string _stauts = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus == "UQ" ? "CL" : ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus;
                if (ActionBookingHelicopterResultData.pPassengerDetailsResult.Count() > 0) {
                    ActionBookingHelicopterResultData.pPassengerDetailsResult.Where(c => c.wPassengerBookingStatus == _stauts).ToList().Select(c => { c.wPassengerBookingStatus = pStatus; return c; }).ToList();
                    GetPassengerDetailsByBookingIdResult.Where(c => c.wPassengerBookingStatus == _stauts).ToList().Select(c => { c.wPassengerBookingStatus = pStatus; return c; }).ToList();
                }
            }
        }

        private List<VoucherDetails> SetVoucherListForPopUp() {
            if (VoucherLstData == null || VoucherLstData.Count == 0) {
                return null;
            }
            List<VoucherDetails> tmpVoucherList = new List<VoucherDetails>();
            VoucherDetails tmpVoucherDetails = new VoucherDetails();

            foreach (SeteVoucherResult result in VoucherLstData) {
                tmpVoucherDetails = new VoucherDetails();
                tmpVoucherDetails.RowID = result.RowID;
                tmpVoucherDetails.wAmount = result.wAmount;
                tmpVoucherDetails.wBookingRid = result.wBookingRid;
                tmpVoucherDetails.wCrtBy = result.wCrtBy;
                tmpVoucherDetails.wCrtDt = result.wCrtDt;
                tmpVoucherDetails.wCurrCode = result.wCurrCode;
                tmpVoucherDetails.wLineGrp = result.wLineGrp;
                tmpVoucherDetails.wRemark = result.wRemark;
                tmpVoucherDetails.wSeqNo = result.wSeqNo;
                tmpVoucherDetails.wServiceCounterName = result.wServiceCounterName;
                tmpVoucherDetails.wServiceCounterRid = result.wServiceCounterRid;
                tmpVoucherDetails.wStatus = result.wStatus;
                tmpVoucherDetails.wTicketType = result.wTicketType;
                tmpVoucherDetails.wUpdBy = result.wUpdBy;
                tmpVoucherDetails.wUpdDt = result.wUpdDt;
                tmpVoucherDetails.wVoucherNo = result.wVoucherNo;
                tmpVoucherDetails.wVoucherRid = result.wVoucherRid;
                tmpVoucherDetails.wVoucherType = result.wVoucherType;

                tmpVoucherList.Add(tmpVoucherDetails);
            }
            return tmpVoucherList;
        }

        private void ShowAddionalExpInProgressMsg(bool pDisplayMsg = false) {
            if (ucAdditionalExpensesLstVM != null && ucAdditionalExpensesLstVM.AdditionalExpensesList != null && ucAdditionalExpensesLstVM.AdditionalExpensesList.Count > 0) {
                List<AdditionalExpensesDetails> _additionalExpensesList = ucAdditionalExpensesLstVM.AdditionalExpensesList.ToList().FindAll(x => x.wBookingStatus == "P");
                if (_additionalExpensesList != null && _additionalExpensesList.Count > 0) {
                    if (ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus == "C" && pDisplayMsg)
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
                    Refund();
                }
            }
        }

        private bool UpdateCharteredFlight() {
            if (GetPassengerDetailsByBookingIdResult != null && GetPassengerDetailsByBookingIdResult.Count > 0) {
                if (MessageBox.Show(Lang.msgConfirmClientAddedToBookingMightGetAffected, Lang.global_txtAskConfirm, MessageBoxButton.YesNo).Equals(MessageBoxResult.Yes)) {
                    UpdateCostAndPrice();
                    return true;
                } else {
                    return false;
                }
            } else {
                GetPriceCostAndHandlingFee();
                UpdateCostAndPrice();
            }
            return true;
        }

        private void UpdateCostAndPrice() {
            if (GetPriceCostAndHandlingFeeResult != null && GetPriceCostAndHandlingFeeResult.wAmount >= 0) {
                UnitPrice = IsCharteredFlight ? GetPriceCostAndHandlingFeeResult.wCharteredAmount : GetPriceCostAndHandlingFeeResult.wAmount;
                Cost = IsCharteredFlight ? GetPriceCostAndHandlingFeeResult.wCharteredCost : GetPriceCostAndHandlingFeeResult.wCost * Quantity;
                if (ActionBookingHelicopterResultData != null && ActionBookingHelicopterResultData.pBookingHeliResult != null) {
                    ActionBookingHelicopterResultData.pBookingHeliResult.wHandlingFee = IsCharteredFlight ? GetPriceCostAndHandlingFeeResult.wCharteredHandlingFee : GetPriceCostAndHandlingFeeResult.wHandlingFee == null ? 0 : (decimal)GetPriceCostAndHandlingFeeResult.wHandlingFee;
                }
            }
        }

        private void UpdatePriceAndCost() {
            if (GetPriceCostAndHandlingFeeResult != null) {
                if (!IsCharteredFlight) {
                    Cost = (decimal)GetPriceCostAndHandlingFeeResult.wCost * Quantity;
                    UnitPrice = (decimal)GetPriceCostAndHandlingFeeResult.wAmount;
                } else {
                    Cost = (decimal)GetPriceCostAndHandlingFeeResult.wCharteredCost;
                    UnitPrice = (decimal)GetPriceCostAndHandlingFeeResult.wCharteredAmount;
                }
            } else {
                UnitPrice = 0;
                Cost = 0;
            }
        }

        private bool ValidateBooking() {
            if (!ValidateCommonBookingObject()) {
                return false;
            } else if (!ValidateHelicopterBookingObject()) {
                return false;
            }

            //所有客户都已经取消或退款
            //没有客户资料，set false
            bool isAllPassengerRefundOrCancel = this.GetPassengerDetailsByBookingIdResult?.Any() == true && this.GetPassengerDetailsByBookingIdResult.ToList().TrueForAll(item => (item.wPassengerBookingStatus == "RF" || item.wPassengerBookingStatus == "CL") && !string.IsNullOrWhiteSpace(item.wCancelReasonCd));
            //如果小单没有全部填写取消/退款原因，大单必填原因
            if (!isAllPassengerRefundOrCancel && !UCDebitDateVM.ValidateCancelStatus(ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus, Lang.wBookingHelicopter)) {
                return false;
            }

            SetBookingDetailObject();
            SetBookingHeliDatailObject();
            return true;
        }

        private bool ValidateCommonBookingObject() {
            if (!ValidateAutoComplete()) return false;
            if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDebitStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingHelicopter, " " + Lang.wDebitServiceCounter)));
                return false;
            } else if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wReqStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingHelicopter, " " + Lang.wStrCntRequestedForBooking)));
                return false;
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingHelicopter, " " + Lang.wAccountRequest)));
                return false;
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingHelicopter, " " + Lang.wDebitAccount)));
                return false;
            }
            //确认消费时要check確認戶主/授權人
            if (ActionBookingHelicopterResultData?.pBookingHeliResult?.wBookingStatus == "C" && UcStrCounterAndAccountVM.UcAgentVM.AgentData?.wType == "AGENT" && string.IsNullOrEmpty(UcStrCounterAndAccountVM.cmbOwnerText)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingHelicopter, " " + Lang.wAccOwnerAuthorizer)));
                return false;
            }
            string tempStatus = ActionBookingHelicopterResultData?.pBookingHeliResult?.wBookingStatus ?? "P";
            if (tempStatus != "P" && tempStatus != "RF" && tempStatus != "UQ" && tempStatus != "CL") {
                if (string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDepartmentRequested) || UcStrCounterAndAccountVM.wDepartmentRequested.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingHelicopter, " " + Lang.wDepReqForBooking)));
                    return false;
                } else if (UCDebitDateVM.wExpenseDateTime == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingHelicopter, " " + Lang.txtExpenseDateTime)));
                    return false;
                } else if (UCDebitDateVM.wDebitDate == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingHelicopter, " " + Lang.txtDebitDate)));
                    return false;
                } else if ((!((!string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) ? Convert.ToInt64(UcTravelPackageVM.wTravePkgRid) : 0) > 0) && UcTravelPackageVM.IsUseTravelPackage)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingHelicopter, " " + Lang.wTravelPackage)));
                    return false;
                }

                if (PaymentMethod == "GC" && tempStatus == "C" && UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingHelicopter, " " + Lang.wStaffReqForBooking)));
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
                if (!string.IsNullOrWhiteSpace(SupplierName) && LocationLst != null && LocationLst.Count > 0) {
                    if (LocationLst.Where(obj => obj.Title == SupplierName).ToList().Count == 0) {
                        SupplierName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                        return false;
                    } else {
                        SelectedSupplier = LocationLst.Where(dl => dl.Title == SupplierName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(SupplierName) && (LocationLst == null || LocationLst.Count == 0)) {
                    SupplierName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                    return false;
                }
            }

            return true;
        }

        private bool ValidateHelicopterBookingObject() {
            string tempStatus = ActionBookingHelicopterResultData?.pBookingHeliResult?.wBookingStatus ?? "P";
            if (tempStatus != "P" && tempStatus != "CL" && tempStatus != "UQ" && tempStatus != "RF") {
                if (string.IsNullOrEmpty(ActionBookingHelicopterResultData.pBookingHeliResult.wOrderNo)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingHelicopter, " " + Lang.wOrderNoOrConfirmationNo)));
                    return false;
                } else if (string.IsNullOrEmpty(PaymentMethod) || PaymentMethod.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgPaymentMethodError));
                    return false;
                } else if (RouteRID.Equals(0)) {
                    ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.wBookingHelicopter, " " + Lang.msgRouteError)));
                    return false;
                } else if (ActionBookingHelicopterResultData.pBookingHeliResult.wExpAmt < 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingHelicopter, " " + Lang.wExpAmt)));
                    return false;
                } else if (TotalAmount < 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingHelicopter, " " + Lang.wTotalAmt)));
                    return false;
                } else if (string.IsNullOrEmpty(ActionBookingHelicopterResultData.pBookingHeliResult.wBookingLocation) || ActionBookingHelicopterResultData.pBookingHeliResult.wBookingLocation.Trim() == "" || ActionBookingHelicopterResultData.pBookingHeliResult.wBookingLocation.Trim() == "0") {  //新增的時候如果沒有設置供應商，保存的時候會賦值為0
                    ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.wBookingHelicopter, " " + Lang.msgSupplierError)));
                    return false;
                } else if (string.IsNullOrEmpty(ActionBookingHelicopterResultData.pBookingHeliResult.wCurrCode) || ActionBookingHelicopterResultData.pBookingHeliResult.wCurrCode.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingHelicopter, " " + Lang.wCurrCode)));
                    return false;
                } else if (GetPriceCostAndHandlingFeeResult == null) {
                    ShowMessage(DialogType.Caution, Lang.msgUpdatePriceCostOnSettingPageFirst);
                    return false;
                }
            }
            return true;
        }

        private void VerifyAndBindSMSActionInfo(long pRowID) {
            string _action = "";
            if (__isPassengerInfoCO) {
                _action = "CO";
            } else if (__isPassengerInfoRF) {
                _action = "RF";
            }
            if (!string.IsNullOrEmpty(_action)) {
                if (ChangePassengerActionLst == null || !ChangePassengerActionLst.Where(q => q.RowID == pRowID).Any()) {
                    // Add
                    ChangePassengerActionLst.Add(new AirTicketChangeModel { wChangeActionType = _action, RowID = pRowID });
                } else {
                    // update
                    ChangePassengerActionLst.Where(q => q.RowID == pRowID).ToList().ForEach(r => r.wChangeActionType = _action);
                }
            }
        }

        private bool VerifyClientStatus(string pStatusCode) {
            if (GetPassengerDetailsByBookingIdResult != null && GetPassengerDetailsByBookingIdResult.Count > 1) {
                if (GetPassengerDetailsByBookingIdResult.ToList().Find(x => x.wPassengerBookingStatus == "CO") != null) {
                    ShowMessage(DialogType.Information, Lang.msgPassChangeOrderValidation);
                    return false;
                }
            }
            return true;
        }

        public void Refund() {
            Set_CommandEnable(CommandLst.Ext4Command, false);
            //点击了退款不能再點擊改票
            if (Ext2ActionType == "CHANGEORDER") {
                Set_CommandEnable(CommandLst.Ext2Command, false);
            }

            SetPassangerStatus("RF");
            StatusName = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus = "RF";
            UCDebitDateVM.Status = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus;
            UCDebitDateVM.wCancelDate = RollsMary.Share.Utils.Now;
            UCDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
            //if (ActionBookingHelicopterResultData != null && ActionBookingHelicopterResultData.pBookingHeliResult != null)
            //    LockUnLockFields(ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus);
            UCDebitDateVM.IsCancelVisible = true;
            UCDebitDateVM.IsCancelDebitVisible = true;
            __isPassengerInfoRF = true;
        }
        #endregion PRIVATE FUNCTIONS

        #region PUBLIC FUNCTIONS
        public void SetDefualtValue(ActionBookingHeliRt rt) {
            string tempStatus = ActionBookingHelicopterResultData?.pBookingHeliResult?.wBookingStatus ?? "P";
            if (tempStatus == "P" || tempStatus == "RF" || tempStatus == "CL" || tempStatus == "UQ") {
                rt.pBookingResult.wReqDepartment = (rt.pBookingResult.wReqDepartment = rt.pBookingResult.wReqDepartment ?? "") == "" ? "0" : rt.pBookingResult.wReqDepartment;
                rt.pBookingHeliResult.wPaymentMethod = (rt.pBookingHeliResult.wPaymentMethod = rt.pBookingHeliResult.wPaymentMethod ?? "DA") == "" ? "DA" : rt.pBookingHeliResult.wPaymentMethod;
                rt.pBookingHeliResult.wRouteRid = rt.pBookingHeliResult.wRouteRid == 0 ? 1 : rt.pBookingHeliResult.wRouteRid;
                rt.pBookingHeliResult.wCurrCode = (rt.pBookingHeliResult.wCurrCode = rt.pBookingHeliResult.wCurrCode ?? "AUD") == "" ? "AUD" : rt.pBookingHeliResult.wCurrCode;
                rt.pBookingHeliResult.wOrderNo = (rt.pBookingHeliResult.wOrderNo = rt.pBookingHeliResult.wOrderNo ?? "0") == "" ? "0" : rt.pBookingHeliResult.wOrderNo;
                rt.pBookingHeliResult.wBookingLocation = (rt.pBookingHeliResult.wBookingLocation = rt.pBookingHeliResult.wBookingLocation ?? "0") == "" ? "0" : rt.pBookingHeliResult.wBookingLocation;
            }
        }
        #endregion PUBLIC FUNCTIONS
    }
}