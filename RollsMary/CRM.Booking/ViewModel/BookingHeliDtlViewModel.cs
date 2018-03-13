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
    public class BookingHeliDtlViewModel : BookingBase {

        #region CLEANUP
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucStrCounterAndAccountVM != null) {
                __ucStrCounterAndAccountVM.PropertyChanged -= UcStrCounterAndAccountVM_PropertyChanged;
                __ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged -= UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                __ucStrCounterAndAccountVM.Cleanup();
            }
            if (__ucAdditionalExpensesLstVM != null) {
                __ucAdditionalExpensesLstVM.PropertyChanged -= UcAdditionalExpensesLstVM_PropertyChanged;
                __ucAdditionalExpensesLstVM.Cleanup();
            }
            if (__ucDebitDateVM != null) {
                __ucDebitDateVM.Cleanup();
            }
            if (__ucTaskSheetLstVM != null) {
                __ucTaskSheetLstVM.PropertyChanged -= UcTaskSheetLstViewModel_PropertyChanged;
                __ucTaskSheetLstVM.Cleanup();
                __ucTaskSheetLstVM = null;
            }
            if (__ucTravelPackageVM != null) {
                __ucTravelPackageVM.Cleanup();
            }
            if (__ucDocumentLstVM != null) {
                __ucDocumentLstVM.Cleanup();
                __ucDocumentLstVM = null;
            }
            if (__ucCashTransferVM != null) {
                __ucCashTransferVM.PropertyChanged -= UcCashTransferVM_PropertyChanged;
                __ucCashTransferVM.Cleanup();
                __ucCashTransferVM = null;
            }

            if (__ucBookingRelatedExpTranLstVM != null)
                __ucBookingRelatedExpTranLstVM.PropertyChanged -= UcBookingRelatedExpTranLstVM_PropertyChanged;

            if (__ucBookingRelatedExpTranLstVM != null) {
                __ucBookingRelatedExpTranLstVM.Cleanup();
                __ucBookingRelatedExpTranLstVM = null;
            }

            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BookingHeliDtlViewModel>(TypeKey);
            /******************************************************/
        }
        #endregion

        #region FIELDS
        private ActionBookingHeliRt ActionBookingHelicopterResultDataCopy;
        private AdditionalExpensesDetails __additionalExpensesDetails;
        private GetPriceCostAndHandlingFeeResult __getPriceCostAndHandlingFeeResult;
        private bool __isChangeOrderForSMS = false;
        // Change Order
        private bool __isPassengerInfoCO = false;
        // Refund
        private bool __isPassengerInfoRF = false;
        private IBookingRepository __repository;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __originalbookingStatus = string.Empty;
        private string __personRid = string.Empty;
        private string __personRidCO = string.Empty;
        private string __personRidRF = string.Empty;
        private string __chargeGuid = string.Empty;
        #endregion

        #region PROPERTY
        private UcStrCounterAndAccountViewModel __ucStrCounterAndAccountVM;
        public UcStrCounterAndAccountViewModel UcStrCounterAndAccountVM {
            get {
                //Load when using control
                if (__ucStrCounterAndAccountVM == null) {
                    __ucStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Visible, false, false);
                    __ucStrCounterAndAccountVM.PropertyChanged += UcStrCounterAndAccountVM_PropertyChanged;
                    __ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged += UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                }

                return __ucStrCounterAndAccountVM;
            }
        }

        private UcAdditionalExpensesLstViewModel __ucAdditionalExpensesLstVM;
        public UcAdditionalExpensesLstViewModel UcAdditionalExpensesLstVM {
            get {
                if (__ucAdditionalExpensesLstVM == null) {
                    __ucAdditionalExpensesLstVM = new UcAdditionalExpensesLstViewModel();
                    __ucAdditionalExpensesLstVM.PropertyChanged += UcAdditionalExpensesLstVM_PropertyChanged;
                    __ucAdditionalExpensesLstVM.wOtherExpText = Lang.wAddExp;
                    __ucAdditionalExpensesLstVM.AddAdditonalExpensesCmd = new RelayCommand(() => AddAdditionalExpenseDetails());
                    __ucAdditionalExpensesLstVM.EditAdditionalExpCmd = new RelayCommand<object>((param) => EditAdditonalExpenseDetails(param));
                    __ucAdditionalExpensesLstVM.DeleteAdditionalExpCmd = new RelayCommand<object>((param) => DeleteAdditonalExpenseDetails(param));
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
                    __ucDocumentLstVM.PropertyChanged += UcDocumentLstViewModel_PropertyChanged;
                }

                return __ucDocumentLstVM;
            }
        }

        private UcTaskSheetLstViewModel __ucTaskSheetLstVM;
        public UcTaskSheetLstViewModel UcTaskSheetLstVM {
            get {
                if (__ucTaskSheetLstVM == null) {
                    __ucTaskSheetLstVM = new UcTaskSheetLstViewModel();
                    __ucTaskSheetLstVM.PropertyChanged += UcTaskSheetLstViewModel_PropertyChanged;
                }

                return __ucTaskSheetLstVM;
            }
        }

        private UcTravelPackageViewModel __ucTravelPackageVM;
        public UcTravelPackageViewModel UcTravelPackageVM {
            get {
                //Load when using control
                if (__ucTravelPackageVM == null) {
                    __ucTravelPackageVM = new UcTravelPackageViewModel();
                    __ucTravelPackageVM.PropertyChanged += UcTravelPackageVM_PropertyChanged;
                }

                return __ucTravelPackageVM;
            }
        }

        private ActionBookingHeliRt __actionBookingHelicopterResultData;
        public ActionBookingHeliRt ActionBookingHelicopterResultData {
            get { return __actionBookingHelicopterResultData; }
            set { Set(() => ActionBookingHelicopterResultData, ref __actionBookingHelicopterResultData, value); }
        }

        private ActionBookingHeliRt __actionBookingheliResultData;
        public ActionBookingHeliRt ActionBookingheliResultData {
            get { return __actionBookingheliResultData; }
            set { Set(() => ActionBookingheliResultData, ref __actionBookingheliResultData, value); }
        }

        private ActionBookingHeliRt __oldactionBookingHelicopterResultData;
        public ActionBookingHeliRt OldActionBookingHelicopterResultData {
            get { return __oldactionBookingHelicopterResultData; }
            set { Set(() => OldActionBookingHelicopterResultData, ref __oldactionBookingHelicopterResultData, value); }
        }

        private AdditionalExpensesModel __additionalExpensesDtl;
        public AdditionalExpensesModel AdditionalExpensesDtl {
            get { return __additionalExpensesDtl; }
            set { Set(() => AdditionalExpensesDtl, ref __additionalExpensesDtl, value); }
        }

        private bool __changeOrderCount;
        public bool ChangeOrderCount {
            get { return __changeOrderCount; }
            set { Set(() => ChangeOrderCount, ref __changeOrderCount, value); }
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

        private bool __isChangeOrderEnable;
        public bool IsChangeOrderEnable {
            get { return __isChangeOrderEnable; }
            set { Set(() => IsChangeOrderEnable, ref __isChangeOrderEnable, value); }
        }

        private bool __isCharteredFlight;
        public bool IsCharteredFlight {
            get { return __isCharteredFlight; }
            set {
                Set(() => IsCharteredFlight, ref __isCharteredFlight, value);
                if (!UpdateCharteredFlight()) {
                    Set(() => IsCharteredFlight, ref __isCharteredFlight, !value);
                }
            }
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

        private bool __isDisplayHandlingFee;
        public bool IsDisplayHandlingFee {
            get { return __isDisplayHandlingFee; }
            set { Set(() => IsDisplayHandlingFee, ref __isDisplayHandlingFee, value); }
        }

        private bool __isEnable;
        public bool IsEnable {
            get { return __isEnable; }
            set { Set(() => IsEnable, ref __isEnable, value); }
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

        private bool __isPaymentMethod_DC = true;
        public bool IsPaymentMethod_DC {
            get { return __isPaymentMethod_DC; }
            set { Set(() => IsPaymentMethod_DC, ref __isPaymentMethod_DC, value); }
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

        private bool __isRouteAndDateEnabled;
        public bool IsRouteAndDateEnabled {
            get { return __isRouteAndDateEnabled; }
            set { Set(() => IsRouteAndDateEnabled, ref __isRouteAndDateEnabled, value); }
        }

        private bool __isShowGrid;
        public bool IsShowGrid {
            get { return __isShowGrid; }
            set { Set(() => IsShowGrid, ref __isShowGrid, value); }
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
            set { Set(() => Cost, ref __cost, value); }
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
            get { return __unitPrice; }
            set {
                Set(() => UnitPrice, ref __unitPrice, value);
                CalculateTotalAmt();
            }
        }

        private GetBookingHeliResult __BookingHeliResultData;
        public GetBookingHeliResult BookingHeliResultData {
            get { return __BookingHeliResultData; }
            set { Set(() => BookingHeliResultData, ref __BookingHeliResultData, value); }
        }

        private GetBookingResult __BookingResultData;
        public GetBookingResult BookingResultData {
            get { return __BookingResultData; }
            set { Set(() => BookingResultData, ref __BookingResultData, value); }
        }

        private GetBookingResult __objBookingResultData;
        public GetBookingResult ObjBookingResultData {
            get { return __objBookingResultData; }
            set { Set(() => ObjBookingResultData, ref __objBookingResultData, value); }
        }

        private GetDocumentByRefTable_ShareRt __getDocumentByRefTableRt;
        public GetDocumentByRefTable_ShareRt GetDocumentByRefTableRt {
            get { return __getDocumentByRefTableRt ?? (__getDocumentByRefTableRt = UcDocumentLstVM.GetDocumentByRefTableRt); }
        }

        private GetHeliDetailsByPackageIdResult __getHeliDetailsByPackageIdResultData;
        public GetHeliDetailsByPackageIdResult GetHeliDetailsByPackageIdResultData {
            get { return __getHeliDetailsByPackageIdResultData ?? (__getHeliDetailsByPackageIdResultData = new GetHeliDetailsByPackageIdResult()); }
            set { Set(() => GetHeliDetailsByPackageIdResultData, ref __getHeliDetailsByPackageIdResultData, value); }
        }

        private GetTaskSheetLst_Base_ShareRt __taskSheetLstRt;
        public GetTaskSheetLst_Base_ShareRt TaskSheetLstRt {
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstVM.TaskSheetLstRt); }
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

        private int __handlingFee;
        public int HandlingFee {
            get { return __handlingFee; }
            set { Set(() => HandlingFee, ref __handlingFee, value); }
        }

        private int __quantity;
        public int Quantity {
            get { return __quantity; }
            set {
                Set(() => Quantity, ref __quantity, value);
                CalculateTotalAmt();
                UpdatePriceAndCost(__getPriceCostAndHandlingFeeResult);
            }
        }

        private List<AirTicketChangeModel> __ChangePassengerActionLst;
        public List<AirTicketChangeModel> ChangePassengerActionLst {
            get { return __ChangePassengerActionLst; }
            set { Set(() => ChangePassengerActionLst, ref __ChangePassengerActionLst, value); }
        }

        private List<long> __editedPassInfoLst;
        public List<long> EditedPassInfoLst {
            get { return __editedPassInfoLst ?? (__editedPassInfoLst = new List<long>()); }
            set { __editedPassInfoLst = value; }
        }

        private ObservableCollection<Option> __heliStatusLst;
        public ObservableCollection<Option> HeliStatusLst {
            get { return __heliStatusLst; }
            set { Set(() => HeliStatusLst, ref __heliStatusLst, value); }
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
            get { return __getPassengerDetailsByBookingIdResult; }
            set { Set(() => GetPassengerDetailsByBookingIdResult, ref __getPassengerDetailsByBookingIdResult, value); }
        }

        private ObservableCollection<GetPassengerDetailsByBookingId_BookingResult> __originalGetPassengerDetailsByBookingIdResult;
        public ObservableCollection<GetPassengerDetailsByBookingId_BookingResult> OriginalGetPassengerDetailsByBookingIdResult {
            get { return __originalGetPassengerDetailsByBookingIdResult; }
            set { Set(() => OriginalGetPassengerDetailsByBookingIdResult, ref __originalGetPassengerDetailsByBookingIdResult, value); }
        }

        private ObservableCollection<Option> __giftReasonLst;
        public ObservableCollection<Option> GiftReasonLst {
            get { return __giftReasonLst; }
            set { Set(() => GiftReasonLst, ref __giftReasonLst, value); }
        }

        private ObservableCollection<Option> __currencyLst;
        public ObservableCollection<Option> CurrencyLst {
            get { return __currencyLst; }
            set { Set(() => CurrencyLst, ref __currencyLst, value); }
        }

        private ObservableCollection<Option> __locationLst;
        public ObservableCollection<Option> LocationLst {
            get { return __locationLst; }
            set { Set(() => LocationLst, ref __locationLst, value); }
        }

        private ObservableCollection<Option> __paymentMethodLst;
        public ObservableCollection<Option> PaymentMethodLst {
            get { return __paymentMethodLst; }
            set { Set(() => PaymentMethodLst, ref __paymentMethodLst, value); }
        }

        private HeliRouteSuggestionProvider __routeSuggestionProvider;
        public HeliRouteSuggestionProvider RouteSuggestionProvider {
            get { return __routeSuggestionProvider; }
            set { Set(() => RouteSuggestionProvider, ref __routeSuggestionProvider, value); }
        }

        private ObservableCollection<Option> __routeLst;
        public ObservableCollection<Option> RouteLst {
            get { return __routeLst; }
            set {
                Set(() => RouteLst, ref __routeLst, value);
                this.RouteSuggestionProvider = new HeliRouteSuggestionProvider(value);
            }
        }

        private ObservableCollection<SeteVoucherResult> __oldVoucherLstData;
        public ObservableCollection<SeteVoucherResult> OldVoucherLstData {
            get { return __oldVoucherLstData; }
            set { Set(() => OldVoucherLstData, ref __oldVoucherLstData, value); }
        }

        private ObservableCollection<SeteVoucherResult> __removeVoucherLst;
        public ObservableCollection<SeteVoucherResult> RemoveVoucherLstData {
            get { return __removeVoucherLst; }
            set { Set(() => RemoveVoucherLstData, ref __removeVoucherLst, value); }
        }

        private ObservableCollection<SeteVoucherResult> __VoucherLstData;
        public ObservableCollection<SeteVoucherResult> VoucherLstData {
            get { return __VoucherLstData; }
            set { Set(() => VoucherLstData, ref __VoucherLstData, value); }
        }

        private Option __selectedRoute;
        public Option SelectedRoute {
            get { return __selectedRoute; }
            set {
                Set(() => SelectedRoute, ref __selectedRoute, value);
                RouteRID = !string.IsNullOrWhiteSpace(value?.Key) ? Convert.ToInt64(value.Key) : 0;
            }
        }

        private Option __selectedSupplier;
        public Option SelectedSupplier {
            get { return __selectedSupplier; }
            set {
                Set(() => SelectedSupplier, ref __selectedSupplier, value);
                if (ActionBookingHelicopterResultData?.pBookingHeliResult != null) {
                    ActionBookingHelicopterResultData.pBookingHeliResult.wBookingLocation = value?.Key ?? string.Empty;
                }
            }
        }

        private string __addionalExpInProgressMsg;
        public string AddionalExpInProgressMsg {
            get { return __addionalExpInProgressMsg; }
            set {
                Set(() => AddionalExpInProgressMsg, ref __addionalExpInProgressMsg, value);
                IsDisplayAddionalExpenseMsg = !string.IsNullOrWhiteSpace(value);
            }
        }

        private string __createdBy;
        public string CreatedBy {
            get { return __createdBy; }
            set { Set(() => CreatedBy, ref __createdBy, value); }
        }

        private string __heliCopterBookingStatus;
        public string HeliCopterBookingStatus {
            get { return __heliCopterBookingStatus; }
            set { Set(() => HeliCopterBookingStatus, ref __heliCopterBookingStatus, value); }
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
            set { Set(() => StatusName, ref __statusName, value); }
        }

        private string __ticketNo;
        public string TicketNo {
            get { return __ticketNo; }
            set { Set(() => TicketNo, ref __ticketNo, value); }
        }

        private string __ticketType;
        public string TicketType {
            get { return __ticketType; }
            set { Set(() => TicketType, ref __ticketType, value); }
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

        private UcPassengerInfoModel __passengerInfoModelData;
        public UcPassengerInfoModel PassengerInfoModelData {
            get { return __passengerInfoModelData; }
            set { Set(() => PassengerInfoModelData, ref __passengerInfoModelData, value); }
        }

        private Visibility __IsVisAddMode = Visibility.Collapsed;
        public Visibility IsVisAddMode {
            get { return __IsVisAddMode; }
            set { Set(() => IsVisAddMode, ref __IsVisAddMode, value); }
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

        public bool __isChangeOrder;
        public bool IsChangeOrder {
            get { return __isChangeOrder; }
            set { Set(() => IsChangeOrder, ref __isChangeOrder, value); }
        }

        #endregion PROPERTY

        #region ICOMMAND
        private ICommand __addPassengerInfocmd;
        public ICommand AddPassengerInfoCmd {
            get { return __addPassengerInfocmd ?? (__addPassengerInfocmd = new RelayCommand(() => AddPassengerInfo())); }
        }

        private ICommand __addVoucherCmd;
        public ICommand AddVoucherCmd {
            get { return __addVoucherCmd ?? (__addVoucherCmd = new RelayCommand(() => AddVoucher())); }
        }

        private ICommand __deletePassengerInfocmd;
        public ICommand DeletePassengerInfoCmd {
            get { return __deletePassengerInfocmd ?? (__deletePassengerInfocmd = new RelayCommand<object>((param) => DeletePassengerInfo(param))); }
        }

        private ICommand __editPassengerInfocmd;
        public ICommand EditPassengerInfoCmd {
            get { return __editPassengerInfocmd ?? (__editPassengerInfocmd = new RelayCommand<object>((param) => EditPassengerInfo(param))); }
        }

        private ICommand __openRelatedCashTransferCommand;
        public ICommand OpenRelatedCashTransferCommand {
            get { return __openRelatedCashTransferCommand ?? (__openRelatedCashTransferCommand = new RelayCommand(() => OpenRelatedCashTransfer())); }
        }

        private ICommand __removeVoucher;
        public ICommand removeVoucher {
            get { return __removeVoucher ?? (__removeVoucher = new RelayCommand<object>((param) => RemoveVoucher(param))); }
        }

        private ICommand _copyOrder;
        public ICommand CopyOrder {
            get { return _copyOrder ?? (_copyOrder = new RelayCommand<object>((param) => CopyOrderData(param))); }
        }
        #endregion

        #region CONSTRUCTOR
        public BookingHeliDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.HELICOPTERTICKETBOOKINGDTL;
            ModuleTitle = "HELICOPTERTICKETBOOKINGDTL";
            TitleName = Lang.typeBOOKINGHELIDTL_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            this.OnLoaded();
        }

        public async void OnLoaded() {
            this.IsBusy = true;

            ActionBookingHelicopterResultData = new ActionBookingHeliRt() { bIp = LoginInfo.wCurrentIp };
            ActionBookingHelicopterResultData.pBookingResult = new SetBookingResult();
            ActionBookingHelicopterResultData.pBookingHeliResult = new GetBookingHeliResult();
            ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter = new AdditionalExpensesServiceCounterRt() { bIp = LoginInfo.wCurrentIp };
            RemoveVoucherLstData = new ObservableCollection<SeteVoucherResult>();
            ChangePassengerActionLst = new List<AirTicketChangeModel>();

            // bind dropdown data
            await this.LoadDropDownData();

            if (ParamIn.bActionType == ActionType.UPDATE) {
                //工作日誌、不達標【相關訂務】、消费券： pBookingRid = ParamIn.bRowID;
                long pBookingRid = pBookingRid = ParamIn.bRowID;

                bool hasError = await this.LoadData(pBookingRid);

                if (hasError) {
                    base.PopupClose();
                    return;
                }
            }


            if (ParamIn?.bPageActionType?.ToString() == "HeliTravelPackage") {
                if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                    OldVoucherLstData = new ObservableCollection<SeteVoucherResult>();
                    EnableHeliFieldsForTravelPkg();
                    StatusName = "P";
                    Quantity = 0;
                    if (ParamIn?.bData != null) {
                        PaymentMethod = "DA";
                        ActionBookingHelicopterResultData.pBookingHeliResult.wCurrCode = "HKD";
                        var pkg = (ParamIn.bData as ActionBookingTravelPackageRt);
                        if (pkg != null) {
                            UcTravelPackageVM.wTravePkgRid = pkg.pBookingTravelPackageResult.RowID.ToString();
                            ActionBookingHelicopterResultData.pBookingResult.wTravePkgRid = pkg.pBookingTravelPackageResult.RowID;
                            await LoadBookingDetailsByTravelPackage(pkg.pBookingResult);
                        }
                    }
                    wDepartDt = ActionBookingHelicopterResultData.pBookingHeliResult.wDepartDt = DateTime.Now;
                } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    EnableHeliFieldsForTravelPkg();

                    ActionBookingHelicopterResultData.pBookingHeliResult = BookingHeliResultData;
                    UcDebitDateVM.Status = BookingHeliResultData.wBookingStatus;
                    ActionBookingHelicopterResultData.pBookingResult.wTravePkgRid = BookingResultData.wTravePkgRid;
                    StatusName = BookingHeliResultData.wBookingStatus;
                    // SMS for checking
                    __originalbookingStatus = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus;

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

                    UcDebitDateVM.UcUpdatedbyVM.wUpdByCName = BookingHeliResultData.wUpdByCName;
                    UcDebitDateVM.UcUpdatedbyVM.wUpdDt = BookingHeliResultData.wUpdDt;
                    UcDebitDateVM.UcUpdatedbyVM.wCreateDate = BookingHeliResultData.wCrtDt;
                    UcDebitDateVM.UcUpdatedbyVM.wCreatedByCName = BookingHeliResultData.wCreatedByCName;
                    UcDebitDateVM.UcUpdatedbyVM.IsShow = true;


                    //如果該條record是昨天createb，按金 = 0 ,訂單 = 處理中，按金日期= 昨天的日期，但今天再開的時候，就要自動update至今天的日期
                    if (BookingResultData?.wDepositAmt == 0 && BookingHeliResultData?.wBookingStatus == "P") {
                        BookingResultData.wDepositDebitDt = DateTime.Now.Date;
                        UcStrCounterAndAccountVM.wDepositDebitDate = DateTime.Now.Date;
                    }

                    await SetBookingDetailData();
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
                    UcDebitDateVM.IsEnable = true;
                    UcDebitDateVM.wExpenseDateTime = DateTime.Now;
                    OldVoucherLstData = new ObservableCollection<SeteVoucherResult>();
                } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    //暂时隐藏
                    if (LoginInfo.RoleFunctionList.Any(item => item.wFunctionCd == FunctionCd && item.wActionType == "COPY")) {
                        IsShowCopy = Visibility.Visible;
                    }

                    if (BookingHeliResultData != null) {
                        UcDebitDateVM.Status = BookingHeliResultData.wBookingStatus;
                        // SMS for checking
                        __originalbookingStatus = BookingHeliResultData.wBookingStatus;
                    }

                    ActionBookingHelicopterResultData.pBookingHeliResult.wPaymentMethod = BookingHeliResultData.wPaymentMethod;
                    PaymentMethod = BookingHeliResultData.wPaymentMethod;

                    //如果該條record是昨天createb，按金 = 0 ,訂單 = 處理中，按金日期= 昨天的日期，但今天再開的時候，就要自動update至今天的日期
                    if (BookingResultData?.wDepositAmt == 0 && BookingHeliResultData?.wBookingStatus == "P") {
                        BookingResultData.wDepositDebitDt = DateTime.Now.Date;
                        UcStrCounterAndAccountVM.wDepositDebitDate = DateTime.Now.Date;
                    }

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

                    if (OldVoucherLstData == null)
                        OldVoucherLstData = new ObservableCollection<SeteVoucherResult>();

                    //UC TaskSheetLst
                    if (BookingResultData.RowID > 0) {
                        IsVisAddMode = Visibility.Visible;
                        TaskSheetLstRt.pRelatedRid = BookingResultData.RowID;
                        TaskSheetLstRt.pRelatedType = "eBooking";
                    }

                    await SetBookingDetailData();
                } else if (ParamIn.bActionType.Equals(ActionType.COPY)) {
                    IsEnable = true;
                    UcStrCounterAndAccountVM.IsEnable = true;
                    UcDebitDateVM.IsEnable = true;
                    UcDebitDateVM.wExpenseDateTime = DateTime.Now;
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

            this.PreCheckUpdateActionBar();

            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
            (string.Equals(this.BookingStatus, "P", StringComparison.OrdinalIgnoreCase) ||
            string.Equals(this.BookingStatus, "A", StringComparison.OrdinalIgnoreCase) ||
            string.Equals(this.BookingStatus, "I", StringComparison.OrdinalIgnoreCase)));

            if (ParamIn != null) {
                this.PageActionType = ParamIn.bActionType;

                if (UcStrCounterAndAccountVM != null)
                    UcStrCounterAndAccountVM.PageActionType = this.PageActionType;
            }
            if (LocationLst?.Count > 0 && ActionBookingHelicopterResultData?.pBookingHeliResult?.wBookingLocation != null)
                SelectedSupplier = LocationLst.FirstOrDefault(item => item.Key == ActionBookingHelicopterResultData.pBookingHeliResult.wBookingLocation);

            if (BookingStatus == "C" && IsCharteredFlight) {
                Set_CommandEnable(CommandLst.Ext4Command, false);
            }

            if (RouteRID >= 0 && RouteLst?.Count > 0)
                SelectedRoute = RouteLst.FirstOrDefault(item => item.Key == RouteRID.ToString());

            if (PaymentMethod == "DC" && UcCashTransferVM?.CashTransferLst_UserControlData?.Count > 0)
                IsPaymentMethod_DC = false;

            SetOldObject();

            base.Preload();

            UcStrCounterAndAccountVM.IsInitState = false;
            this.IsInitState = false;
            this.IsDirty = false;
            this.IsBusy = false;
        }

        protected override void PreCheckUpdateActionBar() {
            base.PreCheckUpdateActionBar();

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
                    UcDebitDateVM.IsEnableCancelDebitDate = false;
                }
            }

            if (BookingStatus == "C" && IsCharteredFlight) {
                Set_CommandEnable(CommandLst.Ext4Command, false);
            }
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
            UcDebitDateVM.Status = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus;
            UcDebitDateVM.wCancelDate = DateTime.Now.Date;
            UcDebitDateVM.IsCancelDebitVisible = false;
            UcDebitDateVM.IsCancelVisible = true;

            base.Run_CancelCommand();
        }

        public override void Run_ChangeOrderCommand() {
            StatusName = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus = "CO";
            BookingStatus = "CO";
            IsRouteAndDateEnabled = true; // If LockUnLockFields("CO"); is uncommented, pls delete this line
            //LockUnLockFields("CO");
            IsChangeOrder = true;
            UcDebitDateVM.IsCancelVisible = false;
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
                UcDebitDateVM.IsCancelVisible = false;
                UcDebitDateVM.IsOtherReasonVisible = false;
                UcDebitDateVM.IsCancelVisible = false;
            }
            base.Run_ConfirmPaymentCommand();
        }

        public override async void Run_DelCommand() {
            try {
                this.IsBusy = true;

                GetBookingHeliResult result = BookingHeliResultData;
                this.LoadVoucherDataCallback(await Task.Factory.StartNew(() => LoadVoucherData(result.wBookingRid)));

                ActionBookingHeliRt _rt = new ActionBookingHeliRt();
                ActionBookingheliResultData = new ActionBookingHeliRt() { bIp = LoginInfo.wCurrentIp };
                ActionBookingheliResultData.pBookingHeliResult = new GetBookingHeliResult();
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();

                SetBookingHeliDetail(result);
                SetBookingFerryActivityLogForDelete(result);
                ActionBookingheliResultData.pVoucherResult = VoucherLstData?.ToArray();
                _rt = ActionBookingheliResultData;
                _rt.bActionType = 'D';
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;

                var _rp = await Task.Factory.StartNew(() => __repository.ActionBookingHeli(_rt, result.wBookingRid, ActionType.DELETE));
                if (_rp?.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Ferry Ticket Allotment Delete", _rp?.msg));
                } else {
                    base.Run_DelCommand();
                    base.Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Ferry Ticket Allotment Delete", ex.Message));
            } finally {
                this.IsBusy = false;
            }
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

        public override void Run_SaveCommand() {
            if (!this.IsBusy)
                this.SaveBookingResults();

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
                    UcDebitDateVM.Status = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus;
                    UcDebitDateVM.IsOtherReasonVisible = false;
                    UcDebitDateVM.IsCancelVisible = false;
                }
            }
        }

        #region Booking Receipt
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
                        DebitDate = this.UcDebitDateVM.wDebitDate,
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
                    DebitDate = this.UcDebitDateVM.wDebitDate,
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
        #endregion
        #endregion OVERRIDE FUNCTIONS

        #region PROPERTY CHANGED EVENTS
        private void UcAdditionalExpensesLstVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("ucAdditionalExpensesLstViewModel" + "_" + e.PropertyName);
        }

        private void UcBookingRelatedExpTranLstVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcBookingRelatedExpTranLstViewModel" + "_" + e.PropertyName);
        }

        private void UcCashTransferVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcCashTransferViewModel" + "_" + e.PropertyName);
        }

        private void UcDocumentLstViewModel_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDocumentLstViewModel" + "_" + e.PropertyName);
        }

        private void UcTaskSheetLstViewModel_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcTaskSheetLstViewModel" + "_" + e.PropertyName);
        }

        private void UcTravelPackageVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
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

        private void UcDebitDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDebitDateViewModel" + "_" + e.PropertyName);
        }

        private void UcStrCounterAndAccountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcStrCounterAndAccountViewModel" + "_" + e.PropertyName);
        }

        private void UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    TaskSheetLstRt.pRelateAgentCodeIn = __ucStrCounterAndAccountVM.UcAgentVM.wAgentCodeIn;
                    break;
            }
        }
        #endregion EVENTS

        #region ASYNC CALLS
        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _currencyLst = null;
                ObservableCollection<Option> _paymentMethodLst = null;
                ObservableCollection<Option> _locationLst = null;
                ObservableCollection<Option> _giftReasonLst = null;
                ObservableCollection<Option> _supplierLst = null;
                ObservableCollection<Option> _heliStatusLst = null;
                ObservableCollection<Option> _routeLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _currencyLst = Utils.GetLookupList("CURRENCY"),
                        () => _paymentMethodLst = Utils.GetLookupList("PAYMENT_TYPE"),
                        () => _locationLst = Utils.GetLookupList("HELICOPTER_BOOKING_LOCATION"),
                        () => _heliStatusLst = Utils.GetLookupList("HELICOPTER_BOOKING_STATUS", true, false),
                        () => _giftReasonLst = Utils.GetLookupList(CRMConstant.GiftReason),
                        () => _supplierLst = Utils.GetLookupList("HELICOPTER_BOOKING_LOCATION"),
                        () => _routeLst = this.LoadRoute());
                });

                CurrencyLst = _currencyLst;
                PaymentMethodLst = _paymentMethodLst;
                LocationLst = _locationLst;
                SupplierLst = _supplierLst;
                HeliStatusLst = _heliStatusLst;
                GiftReasonLst = _giftReasonLst;

                RouteLst = _routeLst;
                if (RouteRID >= 0 && RouteLst?.Count > 0)
                    SelectedRoute = RouteLst.FirstOrDefault(item => item.Key == RouteRID.ToString());
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private ObservableCollection<Option> LoadRoute() {
            var _routeLst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = " " } };
            var _list = Common.GetRouteLst();
            if (_list?.Count > 0) {
                _routeLst.AddRange(_list.Where(route => route.wVehicle == "HELI").Select(route => new Option { Title = route.wRouteFromCode + "->" + route.wRouteToCode + ", " + route.wRouteFrom + "->" + route.wRouteTo, Key = route.RowID.ToString() }));
            }

            return _routeLst;
        }

        private async Task<bool> LoadData(long pBookingRid) {
            bool hasError = false;
            if (pBookingRid > 0) {
                try {
                    GetBookingRp _bookingRp = null;
                    GetBookingHeliRp _heliRp = null;

                    await Task.Factory.StartNew(() => {
                        Parallel.Invoke(
                            () => _bookingRp = LoadBookingData(pBookingRid),
                            () => _heliRp = LoadBookingHeliData(pBookingRid));
                    });

                    if (!hasError)
                        hasError = this.LoadBookingDataCallback(_bookingRp);

                    if (!hasError)
                        hasError = this.LoadBookingHeliDataCallback(_heliRp);

                    if (!hasError)
                        await this.LoadBookingRelatedData(pBookingRid);
                } catch (Exception e) {
                    hasError = true;
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wHeliBooking, ParamIn.bActionType.ToString(), e.Message));
                }
            } else {
                hasError = true;
                ShowMessage(DialogType.Error, string.Format(Lang.txtBookingNoError, pBookingRid));
            }

            return hasError;
        }

        private async Task LoadBookingRelatedData(long pBookingRid) {
            GeteVoucherRp _voucherRp = null;
            GetPassengerDetailsByBookingIdRp _passengerRp = null;
            GetAdditionalExpensesByBookingIdRp _addExpRp = null;

            await Task.Factory.StartNew(() => {
                Parallel.Invoke(
                    () => _voucherRp = this.LoadVoucherData(pBookingRid),
                    () => _passengerRp = this.LoadPassengerData(pBookingRid),
                    () => _addExpRp = this.LoadAdditionalExpenseData(pBookingRid));
            });

            this.LoadVoucherDataCallback(_voucherRp);
            this.LoadPassengerDataCallback(_passengerRp);
            this.LoadAdditionalExpenseDataCallback(_addExpRp);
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
                        BookingResultData = _rp.wLst.First();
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

        private GetBookingHeliRp LoadBookingHeliData(long pBookingRid) {
            var _rt = new GetBookingHeliRt() {
                pBookingRefRid = pBookingRid,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetBookingHeli(_rt);
        }

        private bool LoadBookingHeliDataCallback(GetBookingHeliRp _rp) {
            bool hasError = true;

            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {

                this.BookingHeliResultData = _rp.wLst.FirstOrDefault();

                ActionBookingHelicopterResultData.pBookingHeliResult.wChangeOrderCount = BookingHeliResultData.wChangeOrderCount;
                ActionBookingHelicopterResultData.pBookingHeliResult.RowID = BookingHeliResultData.RowID;
                ActionBookingHelicopterResultData.pBookingHeliResult.wBookingRid = BookingHeliResultData.wBookingRid;

                ActionBookingHelicopterResultData.pBookingHeliResult.wOrderNo = BookingHeliResultData.wOrderNo;
                PaymentMethod = BookingHeliResultData.wPaymentMethod;
                ActionBookingHelicopterResultData.pBookingHeliResult.wUseBlackCardFlag = BookingHeliResultData.wUseBlackCardFlag;
                IsCharteredFlight = BookingHeliResultData.wIsCharteredFlight == 'Y';

                if (BookingHeliResultData.wDepartDt != null && (!BookingHeliResultData.wDepartDt.Equals(DateTime.MinValue))) {
                    ActionBookingHelicopterResultData.pBookingHeliResult.wDepartDt = BookingHeliResultData.wDepartDt;
                    wDepartDt = string.IsNullOrEmpty(BookingHeliResultData.wDepartDateTime) ? BookingHeliResultData.wDepartDt : Convert.ToDateTime(BookingHeliResultData.wDepartDateTime);
                }

                ActionBookingHelicopterResultData.pBookingHeliResult.wRouteRid = RouteRID = BookingHeliResultData.wRouteRid;
                if (RouteRID >= 0 && RouteLst != null && RouteLst.Count > 0) {
                    SelectedRoute = RouteLst.Where(dl => dl.Key == RouteRID.ToString()).FirstOrDefault();
                }

                UnitPrice = BookingHeliResultData.wUnitAmt;
                Quantity = BookingHeliResultData.wQuantity;
                TotalAmount = BookingHeliResultData.wTotalAmt;

                ActionBookingHelicopterResultData.pBookingHeliResult.wHandlingFee = BookingHeliResultData.wHandlingFee;
                ActionBookingHelicopterResultData.pBookingHeliResult.wExpAmt = BookingHeliResultData.wExpAmt;
                ActionBookingHelicopterResultData.pBookingHeliResult.wBookingLocation = BookingHeliResultData.wBookingLocation;
                ActionBookingHelicopterResultData.pBookingHeliResult.wCurrCode = BookingHeliResultData.wCurrCode;
                ActionBookingHelicopterResultData.pBookingHeliResult.wAdditionalExp = BookingHeliResultData.wAdditionalExp;
                ActionBookingHelicopterResultData.pBookingHeliResult.wRemark = BookingHeliResultData.wRemark;
                ActionBookingHelicopterResultData.pBookingHeliResult.wReceiptNo = BookingHeliResultData.wReceiptNo;
                ActionBookingHelicopterResultData.pBookingHeliResult.wSeqNo = BookingHeliResultData.wSeqNo;
                ActionBookingHelicopterResultData.pBookingHeliResult.wTicketId = BookingHeliResultData.wTicketId;
                ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus = BookingHeliResultData.wBookingStatus;

                if (!string.IsNullOrEmpty(BookingHeliResultData.wTicketNo)) {
                    TicketNo = Lang.wBookingRefNo + " " + BookingHeliResultData.wTicketNo;
                }

                HeliCopterBookingStatus = BookingHeliResultData.wBookingStatus;

                UcDebitDateVM.UcUpdatedbyVM.wUpdByCName = BookingHeliResultData.wUpdByCName;
                UcDebitDateVM.UcUpdatedbyVM.wUpdDt = BookingHeliResultData.wUpdDt;
                UcDebitDateVM.UcUpdatedbyVM.wCreateDate = BookingHeliResultData.wCrtDt;
                UcDebitDateVM.UcUpdatedbyVM.wCreatedByCName = BookingHeliResultData.wCreatedByCName;
                UcDebitDateVM.UcUpdatedbyVM.IsShow = true;

                Cost = BookingHeliResultData.wCost;
                IsChangeOrder = BookingHeliResultData.wChangeOrderCount > 0;

                hasError = false;
            }

            return hasError;
        }

        private GetPassengerDetailsByBookingIdRp LoadPassengerData(long wBookingRid) {
            var _rt = new GetPassengerDetailsByBookingIdRt() {
                pBookingRid = wBookingRid,
                pwType = "HELI",
                pwLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return wBookingRid <= 0 ? null : __repository.GetPassengerDetailsId(_rt);
        }

        private void LoadPassengerDataCallback(GetPassengerDetailsByBookingIdRp _rp) {
            var _passengerLst = new List<SetPassengerDetailsResult>();
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                GetPassengerDetailsByBookingIdResult = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>(_rp.wLst);
                OriginalGetPassengerDetailsByBookingIdResult = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>(_rp.wLst);

                //数量只包含状态：处理中（P）、完成（C）、取消（CL）、退款（RF），不包含删除（DL）
                Quantity = GetPassengerDetailsByBookingIdResult.Count(item => new string[] { "C", "CL", "P", "RF" }.Contains(item.wPassengerBookingStatus?.ToUpper()));
                foreach (var item in GetPassengerDetailsByBookingIdResult.Foreach(item => item.wTakeOffDt = item.wTakeOffDtStr.TryParse(item.wTakeOffDt))) {
                    item.wPersonRole = SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType == "PERSON_ROLE" && x.wCode == item.wPersonRole.Trim())?.wTitle;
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
                        wRouteRid = item.wRouteRid,
                        wOrderNo = string.Empty,
                        wAmount = item.wAmount,
                        wChangeOrderCount = item.wChangeOrderCount
                    };

                    _passengerLst.Add(_passenger);
                }
                ActionBookingHelicopterResultData.pPassengerDetailsResult = _passengerLst.ToArray();
            } else {
                OriginalGetPassengerDetailsByBookingIdResult = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>();
            }
        }

        private GeteVoucherRp LoadVoucherData(long pBookingRid) {
            var _rt = new GeteVoucherRt() {
                pwBookingRid = pBookingRid,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GeteVoucher(_rt);
        }

        private void LoadVoucherDataCallback(GeteVoucherRp _rp) {
            if (_rp?.wLst?.Length > 0) {
                VoucherLstData = new ObservableCollection<SeteVoucherResult>(_rp.wLst.Select(item => new SeteVoucherResult {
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
                    wUpdDt = item.wUpdDt,
                }));
            } else {
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();
            }

            OldVoucherLstData = new ObservableCollection<SeteVoucherResult>(VoucherLstData);
        }

        private GetAdditionalExpensesByBookingIdRp LoadAdditionalExpenseData(long pBookingRid) {
            var _rt = new GetAdditionalExpensesByBookingIdRt() {
                pwBookingId = pBookingRid,
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = 1,
                bPageSize = int.MaxValue,
                pLangcd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetAdditionalExpensesByBookingId(_rt);
        }

        private async void LoadAdditionalExpenseDataCallback(GetAdditionalExpensesByBookingIdRp _rp) {
            if (_rp?.msg == "OK" && _rp?.wLst.Length > 0) {
                if (UcAdditionalExpensesLstVM.AdditionalExpensesList == null)
                    UcAdditionalExpensesLstVM.AdditionalExpensesList = new List<AdditionalExpensesDetails>();

                var _addExpLst = new List<AdditionalExpensesDetails>();
                foreach (GetAdditionalExpensesByBookingIdResult result in _rp.wLst) {
                    var _addExp = new AdditionalExpensesDetails();

                    _addExp.RowID = result.RowID;

                    _addExp.wDebitDate = result.wDebitDate; //DateTime.Now;
                    _addExp.wDebitServiceCounter = result.wDebitServiceCounter;
                    _addExp.wDebitAccount = result.wDebitAccount;
                    _addExp.wDebitClient = result.wDebitClient;

                    _addExp.PaymentMethodName = result.PaymentMethodName;
                    _addExp.wExpenseTypeName = result.wExpenseTypeName;
                    _addExp.wExpenseSubtypeName = result.wExpenseSubtypeName;
                    _addExp.wStatusName = result.wStatusName;

                    _addExp.wTotalAmt = result.wTotalAmt;
                    _addExp.wOrderNo = result.wOrderNo;
                    _addExp.wBookingId = result.wBookingRid;
                    _addExp.wIsUseBlackCard = result.wIsUseBlackCard;
                    _addExp.wCost = result.wCost;
                    _addExp.wCrtBy = result.wCrtBy;
                    _addExp.wCrtDt = result.wCrtDt;
                    _addExp.wCurrcode = result.wCurrcode;
                    _addExp.wExpAmt = result.wExpAmt;
                    _addExp.wExpenseSubtype = result.wExpenseSubtype;
                    _addExp.wExpenseType = result.wExpenseType;
                    _addExp.wPaymentMethod = result.wPaymentMethod;
                    _addExp.wReceiptNo = result.wReceiptNo;
                    _addExp.wBookingStatus = result.wBookingStatus;
                    _addExp.wStatusName = result.wStatusName;
                    _addExp.wUpdBy = result.wUpdBy;
                    _addExp.wUpdDt = result.wUpdDt;
                    _addExp.wRemarks = result.wRemark;
                    _addExp.wSeqNo = result.wSeqNo;
                    _addExp.wAgentCode_Display = result.wDebitAccount;

                    _addExp.wCreatedByCName = result.wCreatedByCName;
                    _addExp.wUpdByCName = result.wUpdByCName;
                    _addExp.wSpaRid = Convert.ToInt64(result.wSpaRid);
                    _addExp.wRestaurantRid = Convert.ToInt64(result.wRestaurantRid);
                    _addExp.wOtherReason = (result.wOtherReason == null ? string.Empty : result.wOtherReason);
                    _addExp.wTravelAgencyRid = Convert.ToInt64(result.wTravelAgencyRid);
                    if (result.wBookingStatus == "CL" || result.wBookingStatus == "RF") {
                        _addExp.wCancelReason = result.wCancelReasonCd;
                        _addExp.wCancelDt = result.wCancelDt == null ? DateTime.MinValue : Convert.ToDateTime(result.wCancelDt);
                        _addExp.wCancelDebitDt = result.wCancelDebitDt == null ? DateTime.MinValue : Convert.ToDateTime(result.wCancelDebitDt);
                    }

                    _addExp.wRefNo = result.wRefNo;
                    _addExp.wBookingRefRid = result.wBookingRefRid;
                    if (result.wBookingRefRid > 0) {
                        _addExp.pAdditionalExpensesServiceCounter = await GetAdditionalExpenseServiceCounterDetails(result.wBookingRefRid);
                    }

                    _addExp.wDebitServiceCounter = UcStrCounterAndAccountVM.SelectedDebitStrCounter?.Title;

                    var _voucherRp = await Task.Factory.StartNew(() => LoadVoucherData(_addExp.wBookingRefRid));
                    _addExp.pVoucherList = Utils.GetVoucherLst(_voucherRp);

                    _addExpLst.Add(_addExp);
                }
                if (_addExpLst != null && _addExpLst.Count > 0) {
                    UcAdditionalExpensesLstVM.AdditionalExpensesList = _addExpLst;
                }
            }

            SetAdditionalFee();
            ShowAddionalExpInProgressMsg();
            ShowAddionalExpInProgressMsg(true);
        }

        private async Task<AdditionalExpenseServiceCounter> GetAdditionalExpenseServiceCounterDetails(long pBookingRefRid) {
            var additionalExpenseServiceCounter = new AdditionalExpenseServiceCounter();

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
                        additionalExpenseServiceCounter.wAgentCode1 = _reqAgentRp.wLst[0].wAgentCode;
                        additionalExpenseServiceCounter.wAgentCName1 = _reqAgentRp.wLst[0].ChName;
                    }

                    if (_debitAgentRp?.msg == "OK" && _debitAgentRp.wLst?.Length > 0) {
                        additionalExpenseServiceCounter.wAgentCode2 = _debitAgentRp.wLst[0].wAgentCode;
                        additionalExpenseServiceCounter.wAgentCName2 = _debitAgentRp.wLst[0].ChName;
                        additionalExpenseServiceCounter.wDebitAccountName = _debitAgentRp.wLst[0].wCName;
                    }

                    if (_reqCustomerRp?.msg == "OK" && _reqCustomerRp.wLst?.Length > 0) {
                        additionalExpenseServiceCounter.wClientRequestedName = _reqCustomerRp.wLst[0].wCName;
                    }

                    if (_debitCustomerRp?.msg == "OK" && _debitCustomerRp.wLst?.Length > 0) {
                        additionalExpenseServiceCounter.wDebitClientAccountName = _debitCustomerRp.wLst[0].wCName;
                    }

                    if (_mUsrRp?.msg == "OK" && _mUsrRp.wLst?.Length > 0) {
                        additionalExpenseServiceCounter.wStaffRequestedName = _mUsrRp.wLst[0].wCName;
                    }

                    additionalExpenseServiceCounter.wAccountRequested = bookingResult.wReqAgentCodeIn;
                    additionalExpenseServiceCounter.wDebitStrCounter = bookingResult.wDebitCounterRid.ToString();

                    additionalExpenseServiceCounter.wAssistantBooker = bookingResult.wAsstBooker;
                    additionalExpenseServiceCounter.wAssistantBookerPhn = bookingResult.wAssBookerTel;

                    additionalExpenseServiceCounter.wDebitAccount = bookingResult.wDebitAgentCodeIn;
                    additionalExpenseServiceCounter.wClientRequested = bookingResult.wReqCustomerRid.ToString();
                    additionalExpenseServiceCounter.wDebitClientAccount = bookingResult.wDebitCustomerRid.ToString();
                    additionalExpenseServiceCounter.wDepartmentRequested = bookingResult.wReqDepartment;
                    additionalExpenseServiceCounter.wReqStrCounter = bookingResult.wReqCounterRid.ToString();
                    additionalExpenseServiceCounter.wStaffRequested = bookingResult.wReqUserRid.ToString();
                    additionalExpenseServiceCounter.wDebitDate = DateTime.Now;
                    additionalExpenseServiceCounter.wEventCodeRid = bookingResult.wEventCodeRid;
                    additionalExpenseServiceCounter.wTravePkgRid = bookingResult.wTravePkgRid;

                    additionalExpenseServiceCounter.wDeptFollwedCd = bookingResult.wDeptFollwedCd;
                    additionalExpenseServiceCounter.wStaffTelephone = bookingResult.wStaffTelephone;
                    additionalExpenseServiceCounter.wStaffFollwedRid = bookingResult.wStaffFollwedRid;
                    additionalExpenseServiceCounter.wOwnerAuthTelephone = bookingResult.wOwnerAuthTelephone;
                    additionalExpenseServiceCounter.wAsstBookerEmail = bookingResult.wAsstBookerEmail;
                }
            }

            return additionalExpenseServiceCounter;
        }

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

        private async void GetPriceCostAndHandlingFee() {
            if (wDepartDt != null && wDepartDt != DateTime.MinValue && RouteRID > 0) {
                var _rt = new GetPriceCostAndHandlingFeeRt() {
                    pRouteRid = RouteRID,
                    pDepartureDate = wDepartDt,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = await __repository.GetPriceCostAndHandlingFee(_rt);
                __getPriceCostAndHandlingFeeResult = new GetPriceCostAndHandlingFeeResult();
                if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                    __getPriceCostAndHandlingFeeResult = _rp.wLst[0];
                    if (__getPriceCostAndHandlingFeeResult.wAmount >= 0) {
                        UpdatePriceAndCost(__getPriceCostAndHandlingFeeResult);
                        if (ActionBookingHelicopterResultData?.pBookingHeliResult != null) {
                            ActionBookingHelicopterResultData.pBookingHeliResult.wHandlingFee = IsCharteredFlight ? __getPriceCostAndHandlingFeeResult.wCharteredHandlingFee : (decimal)(__getPriceCostAndHandlingFeeResult.wHandlingFee == null ? 0 : __getPriceCostAndHandlingFeeResult.wHandlingFee);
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

        private async void SaveBookingResults() {
            try {
                this.IsBusy = true;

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

                if (VoucherLstData == null)
                    VoucherLstData = new ObservableCollection<SeteVoucherResult>();

                if (RemoveVoucherLstData?.Count > 0)
                    VoucherLstData.AddRange(RemoveVoucherLstData);

                if (new[] { "CL", "RF", "UQ" }.Contains(ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus))
                    VoucherLstData.Foreach(item => item.wStatus = "T");

                ActionBookingHelicopterResultData.pVoucherResult = VoucherLstData.ToArray();
                ActionBookingHelicopterResultData.pAdditionalExpenses = SetAdditionalExpensesList();

                var _rt = ActionBookingHelicopterResultData;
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
                                item.wCancelDt = this.UcDebitDateVM.wCancelDate;
                                item.wCancelDebitDt = this.UcDebitDateVM.wCancelDebitDate;
                                item.wCancelReasonCd = this.UcDebitDateVM.wCancelReason ?? string.Empty;
                                item.wOtherReason = this.UcDebitDateVM.wOtherReason ?? string.Empty;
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
                _rt.pBookingResult.wCancelDate = _rt.pBookingResult.wCancelDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                _rt.pBookingResult.wDepositDebitDate = _rt.pBookingResult.wDepositDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                _rt.pBookingResult.wCancelDebitDate = _rt.pBookingResult.wCancelDebitDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                _rt.pBookingResult.wDebitDate = _rt.pBookingResult.wDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                _rt.pBookingResult.wExpDateTime = _rt.pBookingResult.wExpDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                _rt.pBookingHeliResult.wDepartDateTime = wDepartDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);

                var _rp = await Task.Factory.StartNew(() => __repository.ActionBookingHeli(_rt, ActionBookingHelicopterResultData.pBookingHeliResult.wBookingRid, ParamIn.bActionType));
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Details", ParamIn.bActionType.ToString(), _rp.msg));
                    if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                        ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus = null;
                        StatusName = string.Empty;
                    }
                } else {
                    if (_rp.wBookingId > 0) {//For Insert case need to update the bookingid values, while updating it is not required
                        this.IsInitState = true;

                        ActionBookingHelicopterResultData.pBookingResult.RowID = _rp.wBookingId;
                        ActionBookingHelicopterResultData.pBookingHeliResult.wBookingRid = _rp.wBookingId;
                        if (this.LoadBookingDataCallback(await Task.Factory.StartNew(() => this.LoadBookingData(_rp.wBookingId)))) {
                            ObjBookingResultData = BookingResultData;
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
                            #endregion

                            UcCashTransferVM.BookingRid = _rp.wBookingId;
                            await UcCashTransferVM.LoadData();
                        }

                        await this.LoadBookingRelatedData(_rp.wBookingId);
                        await SetBookingDetailData();
                        PaymentMethod = ActionBookingHelicopterResultData.pBookingHeliResult.wPaymentMethod;
                        RemoveVoucherLstData.Clear();
                        SetOldObject();
                        this.PreCheckUpdateActionBar();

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

                        this.IsInitState = false;
                        this.IsDirty = false;
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Details", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                this.IsBusy = false;
            }
        }

        private async Task SetAdditionalExpensesServiceCounterAsync(long pExpenseSubType = 0) {
            try {
                GetBookingRp _rp = await Task.Factory.StartNew(() => this.LoadBookingData(ActionBookingHelicopterResultData.pBookingHeliResult.wBookingRid));
                if (!_rp.msg.Equals("OK") || _rp.wRecordCount <= 0) {
                    return;
                } else {
                    var _getBookingResult = _rp.wLst.FirstOrDefault();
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

                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wDebitDate = UcDebitDateVM.wDebitDate;
                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wExpDt = UcDebitDateVM.wExpenseDateTime;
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

        private async void AddAdditionalExpenseDetails(decimal pHandlingFee = 0, bool pisChangeOrder = false) {
            if (ActionBookingHelicopterResultData == null || ActionBookingHelicopterResultData.pBookingHeliResult == null || ActionBookingHelicopterResultData.pBookingHeliResult.wBookingRid <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveHeliBookingFirst);
            } else {
                AdditionalExpensesDetails _additionalExpensesDetails = new AdditionalExpensesDetails();

                if (pHandlingFee > 0 || pisChangeOrder) {
                    _additionalExpensesDetails.wTotalAmt = pHandlingFee;
                    _additionalExpensesDetails.wPaymentMethod = PaymentMethod;
                    _additionalExpensesDetails.wCurrcode = ActionBookingHelicopterResultData.pBookingHeliResult.wCurrCode;
                    _additionalExpensesDetails.wExpenseSubtype = 10000000010012;
                }

                _additionalExpensesDetails.pAdditionalExpensesServiceCounter = Utils.SetAdditionalExpensesServiceCounter(UcStrCounterAndAccountVM, UcDebitDateVM, UcTravelPackageVM.wEventCodeRid);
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

                this.LoadAdditionalExpenseDataCallback(await Task.Factory.StartNew(() => LoadAdditionalExpenseData(BookingResultData.RowID)));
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
            }
        }

        private void AddVoucher() {
            if (ActionBookingHelicopterResultData.pBookingHeliResult.wBookingRid > 0) {
                ModelBase _param = new ModelBase() { bData = Utils.GeTempUsedVoucherNo(VoucherLstData, UcAdditionalExpensesLstVM), bFunctionCd = ViewModelCode.VOUCHERLST };
                CreatePopup(typeof(eVoucherLstView), "", _param, true);
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveHeliBookingFirst);
            }
        }

        private void AddVoucherLstData(ModelBase pRtn) {
            var result = pRtn.bData as List<GetVoucherResult>;

            if (VoucherLstData == null)
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();

            if (result != null && result.Count > 0) {
                foreach (var item in result) {
                    var rt = new SeteVoucherResult();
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
                    rt.wUpdBy = base.UpdateUserRid ?? 0;
                    rt.wUpdDt = RollsMary.Share.Utils.Now;

                    if (BookingHeliResultData != null && BookingHeliResultData.wBookingRid > 0) {
                        rt.wBookingRid = BookingHeliResultData.wBookingRid;
                    } else {
                        rt.wBookingRid = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingRid;
                    }

                    if (VoucherLstData.FirstOrDefault(obj => obj.wVoucherRid == item.RowID) == null)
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
                } else if (OldActionBookingHelicopterResultData.pBookingResult.wDebitDt != UcDebitDateVM.wDebitDate) {
                    return true;
                } else if (OldActionBookingHelicopterResultData.pBookingResult.wExpDt != UcDebitDateVM.wExpenseDateTime) {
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
            if (!this.IsInitState)
                ShowMessage(DialogType.Caution, Lang.msgUpdatePriceCostOnSettingPageFirst);

            __getPriceCostAndHandlingFeeResult = null;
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
            AdditionalExpensesDtl.pUsedVoucherNoLst = Utils.GeTempUsedVoucherNo(VoucherLstData, UcAdditionalExpensesLstVM);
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
                if (UcAdditionalExpensesLstVM.AdditionalExpensesList != null)
                    item.pAdditionalExpensesDetails.wSeqNo = UcAdditionalExpensesLstVM.AdditionalExpensesList.Count + 1;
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
            _ucPassengerInfoModel.wDebitDt = UcDebitDateVM.wDebitDate;
            _ucPassengerInfoModel.wExpDt = UcDebitDateVM.wExpenseDateTime;
            _ucPassengerInfoModel.BookingType = BookingType.HELI;
            _ucPassengerInfoModel.IsCharteredFlight = IsCharteredFlight;
            if (ActionBookingHelicopterResultData != null && ActionBookingHelicopterResultData.pBookingHeliResult != null) {
                _ucPassengerInfoModel.BookingRid = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingRid;
                _ucPassengerInfoModel.BookingStatus = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus.ToString();
            }
            return _ucPassengerInfoModel;
        }

        private async void EditAdditonalExpenseDetails(object pRecord) {
            AdditionalExpensesDetails result = pRecord as AdditionalExpensesDetails;
            ModelBase _param = new ModelBase() { bData = new GetAdditionalExpenseResult(), bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bPageActionType = "AdditionalExpenseDetails";
            _param.bRowID = result.wBookingRefRid;
            _param.bMsg = "Heli";
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.UPDATE, true, false);
            var _repsonse = await Task.Factory.StartNew(() => LoadAdditionalExpenseData(BookingResultData.RowID));
            this.LoadAdditionalExpenseDataCallback(_repsonse);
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
            UcDebitDateVM.IsEnable = true;

            UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
            UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
            UcStrCounterAndAccountVM.IsClientReqEnable = true;
            UcStrCounterAndAccountVM.IsDebitClientEnable = true;

            ActionBookingHelicopterResultData.pBookingHeliResult.wCurrCode = "HKD";
            ActionBookingHelicopterResultData.pBookingHeliResult.wPaymentMethod = PaymentMethod = "DA";
            UcDebitDateVM.wExpenseDateTime = DateTime.Now;
        }

        private string GetStatus(string pStatusCode) {
            if (HeliStatusLst == null) {
                HeliStatusLst = Utils.GetLookupList("HELICOPTER_BOOKING_STATUS", true, false);
            }

            if (!string.IsNullOrEmpty(pStatusCode)) {
                return HeliStatusLst.Where(x => x.Key == pStatusCode).FirstOrDefault().Title;
            }
            return string.Empty;
        }

        private bool IsList(object pObj) {
            return pObj is IList && pObj.GetType().IsGenericType && pObj.GetType().GetGenericTypeDefinition().IsAssignableFrom(typeof(List<>));
        }

        private async Task SetBookingDetailData() {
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
                UcDebitDateVM.wDebitDate = BookingResultData.wDebitDt;
                //UCDebitDateVM.wExpenseDateTime = BookingResultData.wExpDt;
                UcDebitDateVM.wExpenseDateTime = string.IsNullOrEmpty(BookingResultData.wExpDateTime) ? BookingResultData.wExpDt : Convert.ToDateTime(BookingResultData.wExpDateTime);

                UcDebitDateVM.wCancelDate = BookingResultData.wCancelDt;
                UcDebitDateVM.wCancelDebitDate = BookingResultData.wCancelDebitDt;
                UcDebitDateVM.wCancelReason = BookingResultData.wCancelReasonCd;
                UcDebitDateVM.wOtherReason = BookingResultData.wOtherReason;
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

        private async Task LoadBookingDetailsByTravelPackage(SetBookingResult pBookingResult) {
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
                UcDebitDateVM.wOtherReason = pBookingResult.wOtherReason == null ? string.Empty : pBookingResult.wOtherReason;
            }
        }

        private void LoadExpDataFromAdditionalExpPopup(object param) {
            List<AdditionalExpensesDetails> tmpGridList = new List<AdditionalExpensesDetails>();
            if (UcAdditionalExpensesLstVM.AdditionalExpensesList != null) {
                tmpGridList = UcAdditionalExpensesLstVM.AdditionalExpensesList;
            }
            UcAdditionalExpensesLstVM.AdditionalExpensesList = null;

            AdditionalExpensesModel output = param as AdditionalExpensesModel;
            output.pAdditionalExpensesDetails.pVoucherList = output.pVoucherDetails;
            tmpGridList.Add(output.pAdditionalExpensesDetails);
            UcAdditionalExpensesLstVM.AdditionalExpensesList = tmpGridList;
            SetAdditionalFee();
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

        private void LockUnLockFields(string status) {
            /* ----- Grid Visibility Common Code Started ----- */
            UpdateGridVisibilityHandler(status);
            UcAdditionalExpensesLstVM.IsVisibleAddAdditionalExpBtn = AdditionalExpGridStatusHandler.AddVisibility;
            UcAdditionalExpensesLstVM.IsVisibleDeleteAdditionalExpBtn = AdditionalExpGridStatusHandler.DeleteVisibility;
            UcAdditionalExpensesLstVM.IsVisibleEditAdditionalExpBtn = AdditionalExpGridStatusHandler.EditVisibility;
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
                UcDebitDateVM.IsExpenseDateEnable = true;
                UcDebitDateVM.IsDebitDateEnable = true;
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
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;

                //Debit Date Control
                UcDebitDateVM.IsCancelVisible = false;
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
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;

                //Debit Date Control
                UcDebitDateVM.IsCancelVisible = true;
                if (status.ToLower().Equals("rf")) {
                    UcDebitDateVM.IsCancelDebitVisible = true;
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
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;

                //Debit Date Control
                UcDebitDateVM.IsCancelVisible = false;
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
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;
                IsAdditionalEnable = true;
            }
        }

        private async void OnDeleteAdditionalExpenseData(AdditionalExpensesDetails pRecord) {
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

            var _rp = await Task.Factory.StartNew(() => __repository.ActionBookingAdditionalExpenses(_rt, result.wBookingId, ActionType.DELETE));
            if (!_rp.msg.Equals("OK")) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Additional Expenses Booking", ParamIn.bActionType.ToString(), _rp.msg));
            }
            var _repsonse = await Task.Factory.StartNew(() => LoadAdditionalExpenseData(BookingResultData.RowID));
            this.LoadAdditionalExpenseDataCallback(_repsonse);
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
                UcDebitDateVM != null &&
                ActionBookingHelicopterResultData != null &&
                ActionBookingHelicopterResultData.pBookingResult != null &&
                ActionBookingHelicopterResultData.pBookingResult.RowID > 0) {
                GetCashTransferByBookingResult _item = new GetCashTransferByBookingResult() { wOutAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount, wCrtDt = (DateTime)UcDebitDateVM.wDebitDate };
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

        private AdditionalExpensesResult[] SetAdditionalExpensesList() {
            List<AdditionalExpensesResult> additionalExpenseResult = new List<AdditionalExpensesResult>();
            AdditionalExpensesResult objAdditionalExpensesResult;

            if (UcAdditionalExpensesLstVM != null && UcAdditionalExpensesLstVM.AdditionalExpensesList != null && UcAdditionalExpensesLstVM.AdditionalExpensesList.Count > 0) {
                foreach (AdditionalExpensesDetails result in UcAdditionalExpensesLstVM.AdditionalExpensesList) {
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

            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wDebitDate = UcDebitDateVM.wDebitDate;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wExpDt = UcDebitDateVM.wExpenseDateTime;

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
                if (UcAdditionalExpensesLstVM.AdditionalExpensesList != null && UcAdditionalExpensesLstVM.AdditionalExpensesList.Count > 0) {
                    var _additionalExpensesLst = UcAdditionalExpensesLstVM.AdditionalExpensesList.Where(a => a.wBookingStatus.ToUpper().Equals("C") || a.wBookingStatus.ToUpper().Equals("P"));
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

            ActionBookingHelicopterResultData.pBookingResult.wDebitDt = (DateTime)UcDebitDateVM.wDebitDate;
            ActionBookingHelicopterResultData.pBookingResult.wExpDt = (DateTime)UcDebitDateVM.wExpenseDateTime;
            ActionBookingHelicopterResultData.pBookingResult.wOtherReason = string.Empty;
            if (new string[] { "RF", "CL" }.Contains(ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus)) {
                ActionBookingHelicopterResultData.pBookingResult.wCancelDt = UcDebitDateVM.wCancelDate;
                ActionBookingHelicopterResultData.pBookingResult.wCancelBy = LoginInfo.wUserRid;
                ActionBookingHelicopterResultData.pBookingResult.wCancelReasonCd = UcDebitDateVM.wCancelReason;
                ActionBookingHelicopterResultData.pBookingResult.wOtherReason = UcDebitDateVM.wOtherReason == null ? string.Empty : UcDebitDateVM.wOtherReason;
                if (ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus == "RF") {
                    ActionBookingHelicopterResultData.pBookingResult.wCancelDebitDt = UcDebitDateVM.wCancelDebitDate;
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
                    wDebitDt = pAdditionalExpensesServiceCounter.wDebitDate != null ? Convert.ToDateTime(pAdditionalExpensesServiceCounter.wDebitDate) : DateTime.Now.Date,
                    wExpDt = pAdditionalExpensesServiceCounter.wExpDt != null ? Convert.ToDateTime(pAdditionalExpensesServiceCounter.wExpDt) : DateTime.Now,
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

        private void SetBookingHeliDetail(GetBookingHeliResult result) {
            if (result != null) {
                ActionBookingheliResultData.pBookingHeliResult.RowID = result.RowID;
                if (result.wBookingStatus == "C")
                    ActionBookingheliResultData.pBookingHeliResult.wBookingStatus = "RF";
                else
                    ActionBookingheliResultData.pBookingHeliResult.wBookingStatus = "CL";
                ActionBookingheliResultData.pBookingHeliResult.wUseBlackCardFlag = 'F';
                ActionBookingheliResultData.pBookingHeliResult.wStatus = 'A';
                ActionBookingheliResultData.pBookingHeliResult.wIsCharteredFlight = 'N';
                ActionBookingheliResultData.pBookingHeliResult.wUpdBy = base.UpdateUserRid ?? 0;

                ActionBookingheliResultData.pBookingResult = new SetBookingResult();
                ActionBookingheliResultData.pBookingResult.RowID = result.wBookingRid;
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

        private void ShowAddionalExpInProgressMsg(bool pDisplayMsg = false) {
            if (UcAdditionalExpensesLstVM != null && UcAdditionalExpensesLstVM.AdditionalExpensesList != null && UcAdditionalExpensesLstVM.AdditionalExpensesList.Count > 0) {
                List<AdditionalExpensesDetails> _additionalExpensesList = UcAdditionalExpensesLstVM.AdditionalExpensesList.ToList().FindAll(x => x.wBookingStatus == "P");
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
                    UpdateCostAndPrice(__getPriceCostAndHandlingFeeResult);
                    return true;
                } else {
                    return false;
                }
            } else {
                GetPriceCostAndHandlingFee();
                UpdateCostAndPrice(__getPriceCostAndHandlingFeeResult);
            }
            return true;
        }

        private void UpdateCostAndPrice(GetPriceCostAndHandlingFeeResult pPriceCostAndHandlingFeeResult) {
            if (pPriceCostAndHandlingFeeResult != null && pPriceCostAndHandlingFeeResult.wAmount >= 0) {
                UnitPrice = IsCharteredFlight ? pPriceCostAndHandlingFeeResult.wCharteredAmount : pPriceCostAndHandlingFeeResult.wAmount;
                Cost = IsCharteredFlight ? pPriceCostAndHandlingFeeResult.wCharteredCost : pPriceCostAndHandlingFeeResult.wCost * Quantity;
                if (ActionBookingHelicopterResultData != null && ActionBookingHelicopterResultData.pBookingHeliResult != null) {
                    ActionBookingHelicopterResultData.pBookingHeliResult.wHandlingFee = IsCharteredFlight ? pPriceCostAndHandlingFeeResult.wCharteredHandlingFee : pPriceCostAndHandlingFeeResult.wHandlingFee == null ? 0 : (decimal)pPriceCostAndHandlingFeeResult.wHandlingFee;
                }
            }
        }

        private void UpdatePriceAndCost(GetPriceCostAndHandlingFeeResult pPriceCostAndHandlingFeeResult) {
            if (pPriceCostAndHandlingFeeResult != null) {
                if (!IsCharteredFlight) {
                    Cost = (decimal)pPriceCostAndHandlingFeeResult.wCost * Quantity;
                    UnitPrice = (decimal)pPriceCostAndHandlingFeeResult.wAmount;
                } else {
                    Cost = (decimal)pPriceCostAndHandlingFeeResult.wCharteredCost;
                    UnitPrice = (decimal)pPriceCostAndHandlingFeeResult.wCharteredAmount;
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
            if (!isAllPassengerRefundOrCancel && !UcDebitDateVM.ValidateCancelStatus(ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus, Lang.wBookingHelicopter)) {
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
                } else if (UcDebitDateVM.wExpenseDateTime == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingHelicopter, " " + Lang.txtExpenseDateTime)));
                    return false;
                } else if (UcDebitDateVM.wDebitDate == null) {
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
                } else if (__getPriceCostAndHandlingFeeResult == null) {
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
            UcDebitDateVM.Status = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus;
            UcDebitDateVM.wCancelDate = DateTime.Now;
            UcDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
            //if (ActionBookingHelicopterResultData != null && ActionBookingHelicopterResultData.pBookingHeliResult != null)
            //    LockUnLockFields(ActionBookingHelicopterResultData.pBookingHeliResult.wBookingStatus);
            UcDebitDateVM.IsCancelVisible = true;
            UcDebitDateVM.IsCancelDebitVisible = true;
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