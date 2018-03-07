using AcsFabric.Data.Helper;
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
using RollsMary.Base.ViewModel.UserControls;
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

    internal class BookingAirTicketDtlViewModel : BookingBase {
        #region CLEANUP
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucStrCounterAndAccountVM != null) {
                __ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged -= __ucStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                __ucStrCounterAndAccountVM.PropertyChanged -= __ucStrCounterAndAccountVM_PropertyChanged;
                __ucStrCounterAndAccountVM.Cleanup();
            }
            if (_ucDateVM != null) {
                _ucDateVM.PropertyChanged -= _ucDateVM_PropertyChanged;
                _ucDateVM.Cleanup();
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
                __ucTaskSheetLstViewModel = null;
            }

            if (__ucRouteDetailsVM != null) {
                __ucRouteDetailsVM.PropertyChanged -= __ucRouteDetailsVM_PropertyChanged;
                __ucRouteDetailsVM.Cleanup();
            }

            if (__ucTravelPackageVM != null) {
                __ucTravelPackageVM.Cleanup();
            }

            if (__ucBookingRelatedExpTranLstVM != null)
                __ucBookingRelatedExpTranLstVM.PropertyChanged -= __ucBookingRelatedExpTranLstVM_PropertyChanged;

            if (__ucDocumentLstViewModel != null)
                __ucDocumentLstViewModel.PropertyChanged -= __ucDocumentLstViewModel_PropertyChanged;

            // Booking Related Expenses Transaction
            if (__ucBookingRelatedExpTranLstVM != null) {
                __ucBookingRelatedExpTranLstVM = null;
            }

            if (__ucCashTransferVM != null) {
                __ucCashTransferVM.PropertyChanged -= __ucCashTransferVM_PropertyChanged;
                __ucCashTransferVM = null;
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BookingAirTicketDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        // Old Values
        private SetBookingResult __setBookingResultOldData;
        private GetBookingAirTicketResult __setAirTicketResultOldData;
        private GetTicketCollectionResult __ticketCollectionResultOldData;

        private List<GetAirportListForBookingResult> __airportList;
        //Note : __originalSetPassengerTravelDocList is used to revert change in route when edit passenger info data again
        private List<GetAirTicketRouteLstResult> __originalPassengerRouteList;
        private List<GetAirTicketRouteLstResult> __passengerRouteList;
        private List<SetPassengerTravelDocResult> __setPassengerTravelDocList;
        private ObservableCollection<Option> __airLineList;
        private ObservableCollection<Option> __airportOptionsLst;

        private ActionBookingAirTicketRt ActionBookingAirTicketResultDataCopy;
        private AdditionalExpensesDetails __additionalExpensesDetails;
        // Change Order
        private bool __isPassengerInfoCO = false;
        // Refund
        private bool __isPassengerInfoRF = false;
        // Waiting
        private bool __isPassengerInfoWT = false;
        private bool __isUpdate;
        private DateTime? __expiryDateOrig;
        private GetPassengerDetailsByBookingId_BookingResult __editPassInfo = null;
        private IBookingRepository __repository;
        private int __originalNoOfPassenger = 0;
        private List<GetPassengerDetailsByBookingId_BookingResult> __oldPassengerInfoListData;
        private List<SeteVoucherResult> __oldVoucherLstData;
        private List<UcAirTicketRouteModel> __oldAirRouteLst;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __originalBookingStatus = string.Empty;
        private string __personRid = string.Empty;
        private string __personRidCO = string.Empty;
        private string __personRidRF = string.Empty;
        private string __personRidWT = string.Empty;

        private string __chargeGuid;
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        private UcAdditionalExpensesLstViewModel __ucAdditionalExpensesLstVM;
        public UcAdditionalExpensesLstViewModel UcAdditionalExpensesLstVM {
            get {
                if (__ucAdditionalExpensesLstVM == null) {
                    __ucAdditionalExpensesLstVM = new UcAdditionalExpensesLstViewModel() {
                        wOtherExpText = Lang.wAddExp,
                        AddAdditonalExpensesCmd = new RelayCommand(() => AddAdditionalExpenseDetails()),
                        EditAdditionalExpCmd = new RelayCommand<object>((param) => EditAdditonalExpenseDetails(param)),
                        DeleteAdditionalExpCmd = new RelayCommand<object>((param) => DeleteAdditonalExpenseDetails(param))
                    };
                    __ucAdditionalExpensesLstVM.PropertyChanged += __ucAdditionalExpensesLstVM_PropertyChanged;
                }
                return __ucAdditionalExpensesLstVM;
            }
        }

        private UcAirTicketRouteDtlViewModel __ucRouteDetailsVM;
        public UcAirTicketRouteDtlViewModel UcRouteDetailsVM {
            get {
                //Load when using control
                if (__ucRouteDetailsVM == null) {
                    __ucRouteDetailsVM = new UcAirTicketRouteDtlViewModel();
                    __ucRouteDetailsVM.PropertyChanged += __ucRouteDetailsVM_PropertyChanged;
                }
                return __ucRouteDetailsVM;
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
                    __ucCashTransferVM = new UcCashTransferViewModel {
                        AddCashTransferCmd = new RelayCommand(() => AddCashTransfer()),
                        EditCashTransferCmd = new RelayCommand<object>((param) => EditCashTransfer(param))
                    };
                    __ucCashTransferVM.PropertyChanged += __ucCashTransferVM_PropertyChanged;
                }

                return __ucCashTransferVM;
            }
        }

        private UcDateViewModel _ucDateVM;
        public UcDateViewModel UcDateVM {
            get {
                //Load when using control
                if (_ucDateVM == null) {
                    _ucDateVM = new UcDateViewModel() {
                        IsShowYear = false,
                        IsShowYearMth = false,
                        IsShowDateText = false,
                        IsShowDate = true,
                        IsShowTime = true
                    };
                    _ucDateVM.PropertyChanged += _ucDateVM_PropertyChanged;
                }
                return _ucDateVM;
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
                    __ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged += __ucStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                    __ucStrCounterAndAccountVM.PropertyChanged += __ucStrCounterAndAccountVM_PropertyChanged;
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
            set { Set(() => UcTravelPackageVM, ref __ucTravelPackageVM, value); }
        }

        private ActionBookingAirTicketRt __actionBookingAirTicketResultData;
        public ActionBookingAirTicketRt ActionBookingAirTicketResultData {
            get { return __actionBookingAirTicketResultData; }
            set { Set(() => ActionBookingAirTicketResultData, ref __actionBookingAirTicketResultData, value); }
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

        private bool __isEnable;
        public bool IsEnable {
            get { return __isEnable; }
            set { Set(() => IsEnable, ref __isEnable, value); }
        }

        private bool __isEnableTicketCollection;
        public bool IsEnableTicketCollection {
            get { return __isEnableTicketCollection; }
            set { Set(() => IsEnableTicketCollection, ref __isEnableTicketCollection, value); }
        }

        private bool __isPaymentInProgress;
        public bool IsPaymentInProgress {
            get { return __isPaymentInProgress; }
            set { Set(() => IsPaymentInProgress, ref __isPaymentInProgress, value); }
        }
        private bool __isPaymentMethod_DC = true;
        public bool IsPaymentMethod_DC {
            get { return this.__isPaymentMethod_DC; }
            set {
                Set(() => IsPaymentMethod_DC, ref __isPaymentMethod_DC, value);
            }
        }
        private bool __isPaymentIsCompleted;
        public bool IsPaymentIsCompleted {
            get { return __isPaymentIsCompleted; }
            set { Set(() => IsPaymentIsCompleted, ref __isPaymentIsCompleted, value); }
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

        private DateTime? _expiryDate = DateTime.Now.Date;
        public DateTime? ExpiryDate {
            get { return this._expiryDate; }
            set { Set(() => ExpiryDate, ref _expiryDate, value); }
        }

        private decimal __totalAmount;
        public decimal TotalAmount {
            get { return __totalAmount; }
            set {
                Set(() => TotalAmount, ref __totalAmount, value);
                CalculateExpAmt();
            }
        }

        private decimal __totalCost;
        public decimal TotalCost {
            get { return __totalCost; }
            set { Set(() => TotalCost, ref __totalCost, value); }
        }

        private GetBookingAirTicketResult __bookingAirTicketResultData;
        public GetBookingAirTicketResult BookingAirTicketResultData {
            get { return __bookingAirTicketResultData; }
            set { Set(() => BookingAirTicketResultData, ref __bookingAirTicketResultData, value); }
        }

        private GetBookingResult __bookingResultData;
        public GetBookingResult BookingResultData {
            get { return __bookingResultData; }
            set { Set(() => BookingResultData, ref __bookingResultData, value); }
        }

        private GetDocumentByRefTable_ShareRt __getDocumentByRefTableRt;
        public GetDocumentByRefTable_ShareRt GetDocumentByRefTableRt {
            get { return __getDocumentByRefTableRt ?? (__getDocumentByRefTableRt = UcDocumentLstViewModel.GetDocumentByRefTableRt); }
        }

        private GetTaskSheetLst_Base_ShareRt __taskSheetLstRt;
        public GetTaskSheetLst_Base_ShareRt TaskSheetLstRt {
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstViewModel.TaskSheetLstRt); }
        }

        private GetTicketCollectionResult __ticketCollectionResultData;
        public GetTicketCollectionResult TicketCollectionResultData {
            get { return __ticketCollectionResultData; }
            set { Set(() => TicketCollectionResultData, ref __ticketCollectionResultData, value); }
        }

        private List<AirTicketChangeModel> __ChangePassengerActionLst;
        public List<AirTicketChangeModel> ChangePassengerActionLst {
            get { return __ChangePassengerActionLst; }
            set { Set(() => ChangePassengerActionLst, ref __ChangePassengerActionLst, value); }
        }

        private List<long> __editedPassInfoLst;
        public List<long> EditedPassInfoLst {
            get { return __editedPassInfoLst ?? (__editedPassInfoLst = new List<long>()); }
            set { Set(() => EditedPassInfoLst, ref __editedPassInfoLst, value); }
        }

        //Note : OriginalPassengerInfoListData is used to revert change when edit passenger info data again
        private ObservableCollection<GetPassengerDetailsByBookingId_BookingResult> __originalPassengerInfoListData;
        public ObservableCollection<GetPassengerDetailsByBookingId_BookingResult> OriginalPassengerInfoListData {
            get { return __originalPassengerInfoListData; }
            set { Set(() => OriginalPassengerInfoListData, ref __originalPassengerInfoListData, value); }
        }

        private ObservableCollection<GetPassengerDetailsByBookingId_BookingResult> __passengerInfoListData;
        public ObservableCollection<GetPassengerDetailsByBookingId_BookingResult> PassengerInfoListData {
            get { return __passengerInfoListData; }
            set { Set(() => PassengerInfoListData, ref __passengerInfoListData, value); }
        }

        private ObservableCollection<Option> __bookingFlightTypeList;
        public ObservableCollection<Option> BookingFlightTypeList {
            get { return __bookingFlightTypeList; }
            set { Set(() => BookingFlightTypeList, ref __bookingFlightTypeList, value); }
        }

        private ObservableCollection<Option> __currencyLst;
        public ObservableCollection<Option> CurrencyLst {
            get { return __currencyLst; }
            set { Set(() => CurrencyLst, ref __currencyLst, value); }
        }

        private ObservableCollection<Option> __giftReasonLst;
        public ObservableCollection<Option> GiftReasonLst {
            get { return __giftReasonLst; }
            set { Set(() => GiftReasonLst, ref __giftReasonLst, value); }
        }

        private ObservableCollection<Option> __paymentMethodLst;
        public ObservableCollection<Option> PaymentMethodLst {
            get { return __paymentMethodLst; }
            set { Set(() => PaymentMethodLst, ref __paymentMethodLst, value); }
        }

        private ObservableCollection<Option> __refundLst;
        public ObservableCollection<Option> RefundLst {
            get { return __refundLst; }
            set { Set(() => RefundLst, ref __refundLst, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private ObservableCollection<Option> __ticketChangeOptionLst;
        public ObservableCollection<Option> TicketChangeOptionLst {
            get { return __ticketChangeOptionLst; }
            set { Set(() => TicketChangeOptionLst, ref __ticketChangeOptionLst, value); }
        }

        private ObservableCollection<Option> __ticketCollectionPointLst;
        public ObservableCollection<Option> TicketCollectionPointLst {
            get { return __ticketCollectionPointLst; }
            set { Set(() => TicketCollectionPointLst, ref __ticketCollectionPointLst, value); }
        }

        private ObservableCollection<Option> __travelAgencyLst;
        public ObservableCollection<Option> TravelAgencyLst {
            get { return __travelAgencyLst; }
            set { Set(() => TravelAgencyLst, ref __travelAgencyLst, value); }
        }

        private ObservableCollection<Option> __travelClassLst;
        public ObservableCollection<Option> TravelClassLst {
            get { return __travelClassLst; }
            set { Set(() => TravelClassLst, ref __travelClassLst, value); }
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

        private ObservableCollection<UcAirTicketRouteModel> __airTicketRoutesResultList;
        public ObservableCollection<UcAirTicketRouteModel> AirTicketRoutesResultList {
            get { return __airTicketRoutesResultList; }
            set { Set(() => AirTicketRoutesResultList, ref __airTicketRoutesResultList, value); }
        }

        private AirTicketCollPointSuggestionProvider __tcpSuggestionProvider;
        public AirTicketCollPointSuggestionProvider TCPSuggestionProvider {
            get { return __tcpSuggestionProvider ?? (__tcpSuggestionProvider = new AirTicketCollPointSuggestionProvider()); }
        }

        private Option __selectedCollPoint;
        public Option SelectedCollPoint {
            get { return __selectedCollPoint; }
            set {
                Set(() => SelectedCollPoint, ref __selectedCollPoint, value);
                if (TicketCollectionResultData != null) {
                    TicketCollectionResultData.wTicCollPoint = value != null ? value.Key : string.Empty;
                    SelectedCollPointAddress = value != null ? value.wDescr : string.Empty;
                }
            }
        }

        private string __selectedCollPointAddress;
        public string SelectedCollPointAddress {
            get { return __selectedCollPointAddress; }
            set { Set(() => SelectedCollPointAddress, ref __selectedCollPointAddress, value); }
        }

        private AirTicketSupplierSuggestionProvider __supplierSuggestionProvider;
        public AirTicketSupplierSuggestionProvider SupplierSuggestionProvider {
            get { return __supplierSuggestionProvider ?? (__supplierSuggestionProvider = new AirTicketSupplierSuggestionProvider()); }
        }

        private Option __selectedSupplier;
        public Option SelectedSupplier {
            get { return __selectedSupplier; }
            set {
                Set(() => SelectedSupplier, ref __selectedSupplier, value);
                if (ActionBookingAirTicketResultData?.pBookingAirTicketResult != null) {
                    ActionBookingAirTicketResultData.pBookingAirTicketResult.wTravelAgencyRid = value != null ? Convert.ToInt64(value.Key) : 0;
                }
            }
        }

        private string __addionalExpInProgressMsg;
        public string AddionalExpInProgressMsg {
            get { return __addionalExpInProgressMsg; }
            set {
                Set(() => AddionalExpInProgressMsg, ref __addionalExpInProgressMsg, value);
                this.IsDisplayAddionalExpenseMsg = !string.IsNullOrWhiteSpace(value);
            }
        }

        private string __bookingFlightTypeKey;
        public string BookingFlightTypeKey {
            get { return __bookingFlightTypeKey; }
            set {
                Set(() => BookingFlightTypeKey, ref __bookingFlightTypeKey, value);
                // 更新航線
                this.UpdateAirRoute();
            }
        }

        private string __createdBy;
        public string CreatedBy {
            get { return __createdBy; }
            set { Set(() => CreatedBy, ref __createdBy, value); }
        }

        private string __paymentMethod;
        public string PaymentMethod {
            get { return __paymentMethod; }
            set {
                Set(() => PaymentMethod, ref __paymentMethod, value);

                switch (PaymentMethod) {
                    case "GC":
                        IsVisPaymentMethod_GC = Visibility.Visible;
                        IsVisPaymentMethod_DC = Visibility.Collapsed;
                        break;
                    case "DC":
                        IsVisPaymentMethod_DC = Visibility.Visible;
                        IsVisPaymentMethod_GC = Visibility.Collapsed;
                        break;
                    default:
                        IsVisPaymentMethod_GC = Visibility.Collapsed;
                        IsVisPaymentMethod_DC = Visibility.Collapsed;
                        ActionBookingAirTicketResultData.pBookingResult.wGiftReasonCd = "";
                        break;
                }

                CalculateExpAmt();
            }
        }

        private string __selectedIsRefund;
        public string SelectedIsRefund {
            get { return __selectedIsRefund; }
            set {
                Set(() => SelectedIsRefund, ref __selectedIsRefund, value);

                switch (value) {
                    case "YES":
                        ActionBookingAirTicketResultData.pBookingAirTicketResult.wIsRefund = 'Y';
                        break;
                    case "NO":
                        ActionBookingAirTicketResultData.pBookingAirTicketResult.wIsRefund = 'N';
                        break;
                    default:
                        ActionBookingAirTicketResultData.pBookingAirTicketResult.wIsRefund = ' ';
                        break;
                }
            }
        }

        private string __statusName;
        public string StatusName {
            get { return __statusName; }
            set { Set(() => StatusName, ref __statusName, value); }
        }

        private string __ticketHandleBy;
        public string TicketHandleBy {
            get { return __ticketHandleBy; }
            set { Set(() => TicketHandleBy, ref __ticketHandleBy, value); }
        }

        private string __ticketNo;
        public string TicketNo {
            get { return __ticketNo; }
            set { Set(() => TicketNo, ref __ticketNo, value); }
        }

        private string __supplierName;
        public string SupplierName {
            get { return __supplierName; }
            set { Set(() => SupplierName, ref __supplierName, value); }
        }

        private string __collPointName;
        public string CollPointName {
            get { return __collPointName; }
            set { Set(() => CollPointName, ref __collPointName, value); }
        }

        private Visibility __isVisAddMode;
        public Visibility IsVisAddMode {
            get { return __isVisAddMode; }
            set { Set(() => IsVisAddMode, ref __isVisAddMode, value); }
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

        private GetPassengerDetailsByBookingId_BookingResult _passengerInfoData;
        public GetPassengerDetailsByBookingId_BookingResult PassengerInfoData {
            get { return _passengerInfoData; }
            set { Set(() => PassengerInfoData, ref _passengerInfoData, value); }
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

        private ICommand __deleteAdditionalExpCmd;
        public ICommand DeleteAdditionalExpCmd {
            get { return __deleteAdditionalExpCmd ?? (__deleteAdditionalExpCmd = new RelayCommand<object>((param) => DeleteAdditonalExpenses(param))); }
        }

        private ICommand __deletePassengerInfocmd;
        public ICommand DeletePassengerInfoCmd {
            get { return __deletePassengerInfocmd ?? (__deletePassengerInfocmd = new RelayCommand<object>((param) => DeletePassengerInfo(param))); }
        }

        private ICommand __editPassengerInfocmd;
        public ICommand EditPassengerInfoCmd {
            get { return __editPassengerInfocmd ?? (__editPassengerInfocmd = new RelayCommand<object>((param) => EditPassengerInfo(param))); }
        }

        private ICommand __removeVoucher;
        public ICommand removeVoucher {
            get { return __removeVoucher ?? (__removeVoucher = new RelayCommand<object>((param) => RemoveVoucher(param))); }
        }

        private ICommand __sendSMS;
        public ICommand sendSMS {
            get { return __sendSMS ?? (__sendSMS = new RelayCommand<object>((param) => SendSMS(param))); }
        }

        private ICommand _copyOrder;
        public ICommand CopyOrder {
            get { return _copyOrder ?? (_copyOrder = new RelayCommand<object>((param) => CopyOrderData(param))); }
        }

        private ICommand __openRelatedCashTransferCommand;
        public ICommand OpenRelatedCashTransferCommand {
            get { return __openRelatedCashTransferCommand ?? (__openRelatedCashTransferCommand = new RelayCommand(() => OpenRelatedCashTransfer())); }
        }
        #endregion

        #region CONSTRUCTOR
        public BookingAirTicketDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.BOOKINGAIRTICKETDTL;
            ModuleTitle = ViewModelCode.BOOKINGAIRTICKETDTL;
            TitleName = Lang.typeBOOKINGAIRTICKETDTL_Core;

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

            this.CreatedBy = LoginInfo.wUserId;
            this.IsVisAddMode = Visibility.Collapsed;
            this.IsShowCopy = Visibility.Hidden;
            this.RemoveVoucherLstData = new ObservableCollection<SeteVoucherResult>();
            this.ActionBookingAirTicketResultData = new ActionBookingAirTicketRt() { bIp = LoginInfo.wCurrentIp };
            this.ActionBookingAirTicketResultData.pBookingResult = new SetBookingResult();
            this.ActionBookingAirTicketResultData.pBookingAirTicketResult = new GetBookingAirTicketResult();
            this.ActionBookingAirTicketResultData.pTicketCollectionResult = new SetTicketCollectionResult();
            this.TicketCollectionResultData = new GetTicketCollectionResult();
            this.ChangePassengerActionLst = new List<AirTicketChangeModel>();

            await this.LoadDropDownData();

            if (ParamIn.bActionType == ActionType.UPDATE) {
                long pBookingRid = 0;
                long? pTravelPkgRid = null;

                //工作日誌、不達標【相關訂務】： pBookingRid = ParamIn.bRowID;
                if (ParamIn.bPageActionType?.ToString() == "AirTicketTravelPackage") {
                    var data = ParamIn.bData as GetAirTicketDetailsByPackageIdResult;
                    if (data != null) {
                        pBookingRid = data.wBookingRid;
                        pTravelPkgRid = data.wTravePkgRid;
                    }
                } else {
                    if (ParamIn.bMsg?.ToLower() == "voucher") {
                        BookingAirTicketResultData = (ParamIn.bData as GetBookingAirTicketResult);
                        ParamIn.bRowID = BookingAirTicketResultData.wBookingRid;
                        UCDebitDateVM.Status = BookingAirTicketResultData.wBookingStatus;
                    }

                    pBookingRid = ParamIn.bRowID;
                }

                var hasError = await this.LoadData(pBookingRid, pTravelPkgRid);

                if (hasError) {
                    base.PopupClose();
                    return;
                }
            }

            if (ParamIn.bPageActionType?.ToString() == "AirTicketTravelPackage") {
                if (ParamIn.bActionType == ActionType.INSERT) {
                    EnableAirTicketFieldsForTravelPkg();

                    BookingFlightTypeKey = BookingFlightType.ONEWAY.ToString();
                    if (ParamIn?.bData != null) {
                        var _actionBookingTravelPkgResultData = (ParamIn.bData as ActionBookingTravelPackageRt);
                        if (_actionBookingTravelPkgResultData != null) {
                            PaymentMethod = "DA";
                            ActionBookingAirTicketResultData.pBookingAirTicketResult.wCurrCode = "HKD";
                            UCDebitDateVM.wExpenseDateTime = DateTime.Now;
                            UcTravelPackageVM.IsUseTravelPackage = true;
                            UcTravelPackageVM.wTravePkgRid = _actionBookingTravelPkgResultData.pBookingTravelPackageResult.RowID.ToString();
                            await SetBookingDetailsByTravelPackage(_actionBookingTravelPkgResultData);
                        }
                    }
                    UCDebitDateVM.wExpenseDateTime = DateTime.Now;
                    InitFirstRoute();
                    KeepOldBookingValue();
                    KeepOldBookingAirTicketValues();
                } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    EnableAirTicketFieldsForTravelPkg();

                    if (ParamIn.bRowID > 0) {
                        ActionBookingAirTicketResultData.pBookingAirTicketResult = BookingAirTicketResultData;
                        UCDebitDateVM.Status = BookingAirTicketResultData.wBookingStatus;
                        ParamIn.bData = BookingAirTicketResultData;
                        GetDocumentByRefTableRt.pRefTable = "eBooking";
                        GetDocumentByRefTableRt.pRefRID = BookingAirTicketResultData.wBookingRid;
                        UcTravelPackageVM.wTravePkgRid = ParamIn.bRowID.ToString();

                        // SMS - Keep the original value
                        __expiryDateOrig = ExpiryDate = BookingAirTicketResultData.wExpiryDt;

                        // Convert to Yes / No
                        SelectedIsRefund = ActionBookingAirTicketResultData.pBookingAirTicketResult.wIsRefund == 'Y' ? "YES" : "NO";
                    }
                }
            } else {
                UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
                UcStrCounterAndAccountVM.IsUpdate = false;
                UcStrCounterAndAccountVM.LoadData(false);
                UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

                if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                    StatusName = "P";
                    PaymentMethod = "DA";
                    IsEnable = true;
                    UcStrCounterAndAccountVM.IsEnable = true;
                    UCDebitDateVM.IsEnable = true;
                    UCDebitDateVM.wExpenseDateTime = DateTime.Now;
                    BookingFlightTypeKey = BookingFlightType.ONEWAY.ToString();
                    ActionBookingAirTicketResultData.pBookingAirTicketResult.wCurrCode = "HKD";
                    InitFirstRoute();
                    KeepOldBookingValue();
                    KeepOldBookingAirTicketValues();
                } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    ActionBookingAirTicketResultData.pBookingAirTicketResult = BookingAirTicketResultData;
                    UCDebitDateVM.Status = BookingAirTicketResultData.wBookingStatus;
                    ParamIn.bData = BookingAirTicketResultData;
                    PaymentMethod = BookingAirTicketResultData.wPaymentMethod;
                    GetDocumentByRefTableRt.pRefTable = "eBooking";
                    GetDocumentByRefTableRt.pRefRID = BookingAirTicketResultData.wBookingRid;

                    // Convert to Yes / No
                    SelectedIsRefund = ActionBookingAirTicketResultData.pBookingAirTicketResult.wIsRefund == 'Y' ? "YES" : "NO";
                    KeepOldBookingAirTicketValues();
                } else if (ParamIn.bActionType.Equals(ActionType.COPY)) {
                    IsEnable = true;
                    PaymentMethod = "DA";
                    UcStrCounterAndAccountVM.IsEnable = true;
                    UCDebitDateVM.IsEnable = true;
                    BookingFlightTypeKey = BookingFlightType.ONEWAY.ToString();
                    ActionBookingAirTicketRt tempActionBookingAirTicketResultDataCopy = (ParamIn.bData as ActionBookingAirTicketRt);
                    if (tempActionBookingAirTicketResultDataCopy != null) {
                        //加载户口和场馆数据
                        await LoadUcStrCounterAndAccountCopy(tempActionBookingAirTicketResultDataCopy);
                        //加载取票信息
                        LoadTicketCollectionDataCopy(tempActionBookingAirTicketResultDataCopy);
                        //加载航班资料
                        await LoadAirTicketRouteViewModelCopy(tempActionBookingAirTicketResultDataCopy);
                        //加载旅游套票
                        UcTravelPackageVM.IsUseTravelPackage = tempActionBookingAirTicketResultDataCopy.pBookingResult.wUseTravelPkg == 'Y' ? true : false;
                        UcTravelPackageVM.wTravePkgRid = tempActionBookingAirTicketResultDataCopy.pBookingResult.wTravePkgRid.ToString();
                        UcTravelPackageVM.wEventCodeRid = tempActionBookingAirTicketResultDataCopy.pBookingResult.wEventCodeRid;
                        if (UcTravelPackageVM.EventCodeLst != null && UcTravelPackageVM.EventCodeLst.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0) {
                            UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.Where(obj => obj.Key == UcTravelPackageVM.wEventCodeRid.ToString()).FirstOrDefault();
                        }
                        //预订资料
                        LoadBookingDetailDataCopy(tempActionBookingAirTicketResultDataCopy);
                    }
                    ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus = null;
                    ActionBookingAirTicketResultData.pBookingAirTicketResult.RowID = 0;
                    ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingRid = 0;
                    ActionBookingAirTicketResultData.pBookingResult.RowID = 0;
                    ActionBookingAirTicketResultData.pBookingAirTicketResult.wQuantity = 0;
                    StatusName = "P";
                    PassengerInfoListData = null;
                    UCDebitDateVM.wDebitDate = DateTime.Now.Date;
                    UCDebitDateVM.wExpenseDateTime = DateTime.Now;
                    UCDebitDateVM.wCancelDate = DateTime.Now.Date;
                    //UCDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
                    UCDebitDateVM.wCancelReason = null;
                    UCDebitDateVM.wOtherReason = null;
                    KeepOldBookingAirTicketValues();
                    KeepOldBookingValue();
                    ParamIn.bActionType = ActionType.INSERT;
                }
            }

            if (ParamIn.bActionType == ActionType.UPDATE) {
                //暂时隐藏
                if (LoginInfo.RoleFunctionList.Where(q => q.wFunctionCd == FunctionCd && q.wActionType == "COPY" && q.wActionType != "MENU").Any()) {
                    IsShowCopy = Visibility.Visible;
                }
                PaymentMethod = BookingAirTicketResultData.wPaymentMethod;
                ExpiryDate = BookingAirTicketResultData.wExpiryDt;
                __expiryDateOrig = BookingAirTicketResultData.wExpiryDt;

                //如果該條record是昨天createb，按金 = 0 ,訂單 = 處理中，按金日期= 昨天的日期，但今天再開的時候，就要自動update至今天的日期
                if (BookingResultData?.wDepositAmt == 0 && BookingAirTicketResultData?.wBookingStatus == "P") {
                    BookingResultData.wDepositDebitDt = DateTime.Now.Date;
                }

                await LoadBookingDetailData();
                LoadAirTicketBookingDetailData();

                StatusName = BookingAirTicketResultData.wBookingStatus;
                BookingFlightTypeKey = ActionBookingAirTicketResultData.pBookingAirTicketResult.wFlightType;
                if (BookingAirTicketResultData.wExpiryDt > DateTime.MinValue)
                    ExpiryDate = BookingAirTicketResultData.wExpiryDt;

                KeepOldBookingAirTicketValues();
                //UC TaskSheetLst
                if (BookingResultData?.RowID > 0) {
                    IsVisAddMode = Visibility.Visible;
                    TaskSheetLstRt.pRelatedType = "eBooking";
                    TaskSheetLstRt.pRelatedRid = BookingResultData.RowID;
                }
            }

            //SMS
            __originalBookingStatus = ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus;
            __originalNoOfPassenger = ActionBookingAirTicketResultData.pPassengerDetailsResult?.Length ?? 0;

            __isUpdate = true;
            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
               (string.Equals(this.BookingStatus, "P", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(this.BookingStatus, "A", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(this.BookingStatus, "I", StringComparison.OrdinalIgnoreCase)));

            if (ParamIn != null) {
                this.PageActionType = ParamIn.bActionType;

                if (UcStrCounterAndAccountVM != null)
                    UcStrCounterAndAccountVM.PageActionType = this.PageActionType;
            }

            if (TravelAgencyLst?.Count > 0 && ActionBookingAirTicketResultData?.pBookingAirTicketResult?.wTravelAgencyRid > 0) {
                SelectedSupplier = TravelAgencyLst.FirstOrDefault(item => item.Key == ActionBookingAirTicketResultData.pBookingAirTicketResult.wTravelAgencyRid.ToString());
            }

            if (ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus?.ToUpper() == "RF") {
                UCDebitDateVM.IsEnableCancelDebitDate = false;
            }
            if (PaymentMethod == "DC" && UcCashTransferVM != null && UcCashTransferVM.CashTransferLst_UserControlData != null && UcCashTransferVM.CashTransferLst_UserControlData.Count > 0)
                IsPaymentMethod_DC = false;
            base.Preload();
            UcStrCounterAndAccountVM.IsInitState = false;
            this.IsBusy = false;
        }

        protected override void PreCheckUpdateActionBar() {
            if (ActionBookingAirTicketResultData?.pBookingAirTicketResult != null) {
                /*------- Status Management Comman Code Started ----*/
                if (TicketCollectionResultData?.wIsCollected == null)
                    IsCollected = false;
                else
                    IsCollected = true;

                TypeOfBooking = BookingType.AIRTICKET;
                BookingStatus = ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus;
                /*------- Status Management Comman Code Ended ----*/
            }

            if (ActionBookingAirTicketResultData?.pBookingAirTicketResult != null)
                LockUnLockFields(ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus);
            base.PreCheckUpdateActionBar();
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                if (__setAirTicketResultOldData != null && ActionBookingAirTicketResultData != null && ActionBookingAirTicketResultData.pBookingAirTicketResult != null) {
                    if (__setAirTicketResultOldData.wReceiptNo != ActionBookingAirTicketResultData.pBookingAirTicketResult.wReceiptNo ||
                        __setAirTicketResultOldData.wOrderNo != ActionBookingAirTicketResultData.pBookingAirTicketResult.wOrderNo ||
                        __setAirTicketResultOldData.wChangeTicket != ActionBookingAirTicketResultData.pBookingAirTicketResult.wChangeTicket ||
                        __setAirTicketResultOldData.wRemark != ActionBookingAirTicketResultData.pBookingAirTicketResult.wRemark)
                        IsDirty = true;
                }
            }
            if (!IsDirty) IsDirty = CompareAirRouteLstChanges();
            if (!IsDirty) IsDirty = CompareTicketCollectionChanges();
            if (!IsDirty) IsDirty = CompareVoucherChanges();

            return base.Before_CloseCommand();
        }

        public override bool Before_SaveCommand() {
            if (!ValidateBooking())
                return false;

            // Check for availability of of existing Account Clients
            return base.Before_SaveCommand();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            IsAdditionalExpCancel = false;

            if (!pRtnType.Equals(PopupResultType.Cancel)) {
                switch (pFunctionCd) {
                    case ViewModelCode.VOUCHERLST:
                        if (string.Equals(pFunctionCd, ViewModelCode.VOUCHERLST) && ((string.IsNullOrEmpty(pRtn.bFunctionCd)) || (!pRtn.bFunctionCd.ToLower().Equals("additionalexpensedtl")))) {
                            AddVoucherLstData(pRtn);
                        }
                        break;
                }
            }
            if (pRtnType == PopupResultType.Cancel && string.Equals(pFunctionCd, ViewModelCode.ADDITIONALEXPENESINFODTL)) {
                IsAdditionalExpCancel = true;
                if (UcAdditionalExpensesLstVM?.AdditionalExpensesList?.Count > 0)
                    ActionBookingAirTicketResultData.pBookingAirTicketResult.wAdditionalExp = UcAdditionalExpensesLstVM.AdditionalExpensesList.Sum(x => x.wTotalAmt);
            }
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                case "ADDITIONALEXPENSESLST":
                    OnDeleteAdditionalExpenseData(pParam.bData as AdditionalExpensesDetails);
                    break;
            }
        }

        public override void Run_CancelCommand() {
            StatusCoOrdination(ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus, "CL");
            ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus = "CL";
            UCDebitDateVM.Status = ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus;
            StatusName = ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus;
            UCDebitDateVM.IsCancelDebitVisible = false;
            UCDebitDateVM.wCancelDate = DateTime.Now.Date;
            CalculateTotalAmount();
            ActionBookingAirTicketResultData.pBookingResult.wCancelBy = (long)LoginInfo.wUserRid;
            ActionBookingAirTicketResultData.pBookingResult.wCancelDt = UCDebitDateVM.wCancelDate;
            ActionBookingAirTicketResultData.pBookingResult.wCancelReasonCd = UCDebitDateVM.wCancelReason;
            ActionBookingAirTicketResultData.pBookingResult.wOtherReason = UCDebitDateVM.wOtherReason ?? string.Empty;
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            UCDebitDateVM.IsCancelVisible = true;
            UCDebitDateVM.IsCancelDebitVisible = false;
            base.Run_CancelCommand();
        }

        public override void Run_ConfirmPaymentCommand() {
            if (VerifyClientStatus("C")) {
                string tempStatus = ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus;
                ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus = "C";
                //取消按金金額
                ActionBookingAirTicketResultData.pBookingResult.wDepositAmt = 0;
                UcStrCounterAndAccountVM.wDepositAmt = 0;
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;

                if (ValidateBooking() && UCDebitDateVM.ValidateCancelStatus(ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus, Lang.wBookingAirTicket)) {
                    StatusName = "C";
                    if (ActionBookingAirTicketResultData != null && ActionBookingAirTicketResultData.pBookingAirTicketResult != null
                        && !string.IsNullOrEmpty(ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus)
                        && ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus != "C")
                        StatusCoOrdination(ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus, "C");
                    else
                        StatusCoOrdination("P", "C");
                    UCDebitDateVM.IsOtherReasonVisible = false;
                    UCDebitDateVM.IsCancelVisible = false;
                    CalculateTotalAmount();
                    base.Run_ConfirmPaymentCommand();
                } else {
                    ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus = tempStatus;
                }
            }
        }

        public async override void Run_DelCommand() {
            try {
                ActionBookingAirTicketResultData = new ActionBookingAirTicketRt() { bIp = LoginInfo.wCurrentIp };
                GetBookingAirTicketResult pResult = __setAirTicketResultOldData;
                SetBooking(pResult);
                SetAirBookingDetails(pResult);
                await SetAirTicketRoute(pResult);
                ActionBookingAirTicketResultData.bActionType = 'D';
                ActionBookingAirTicketResultData.bMainCompNo = LoginInfo.wCompMainNo;
                ActionBookingAirTicketResultData.bNonceToken = __nonceGuid;

                this.IsBusy = true;
                var _rp = await Task.Factory.StartNew(() => __repository.ActionBookingAirTicket(ActionBookingAirTicketResultData, ActionType.DELETE));
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Air Booking  Delete", _rp.msg));
                }
                this.IsBusy = false;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Air Booking  Delete", ex.Message));
            }

            base.Run_DelCommand();
            base.Run_CloseCommand();
        }

        public override void Run_RefundCommand() {
            if (VerifyClientStatus("RF")) {
                UcStrCounterAndAccountVM.wDepositAmt = 0;
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                if (MessageBox.Show(Lang.msg_ConfirmRefund, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                    //如果是因為客戶狀態全部變為退款導致的大單退款，則只需要執行這個邏輯
                    Refund();
                }
                base.Run_RefundCommand();
            }
        }

        public override async void Run_SaveCommand() {
            if (await SaveBookingResults()) {
                base.Run_SaveCommand();
            }
        }

        public override void Run_TicketCollectionCommand() {
            if (string.IsNullOrWhiteSpace(TicketCollectionResultData.wTicCollPoint)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketCollection, " " + Lang.wTicketCollectionPoint)));
                return;
            }

            ActionBookingAirTicketResultData.pTicketCollectionResult.wIsCollected = "true";
            ActionBookingAirTicketResultData.pTicketCollectionResult.wCollDate = DateTime.Now.Date;
            ActionBookingAirTicketResultData.pTicketCollectionResult.wUpdBy = base.UpdateUserRid ?? 0;
            ActionBookingAirTicketResultData.pTicketCollectionResult.wUpdDt = RollsMary.Share.Utils.Now;
            TicketCollectionResultData.wIsCollected = "true";
            TicketCollectionResultData.wCollDate = DateTime.Now.Date;
            TicketCollectionResultData.wUpdBy = base.UpdateUserRid ?? 0;
            TicketHandleBy = LoginInfo.wUserId;

            TicketCollectionResultData.wUpdDt = RollsMary.Share.Utils.Now;

            ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus = "C";
            StatusName = ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus;

            UCDebitDateVM.IsOtherReasonVisible = false;
            UCDebitDateVM.IsCancelDebitVisible = false;
            UCDebitDateVM.IsCancelVisible = false;
        }

        public override void Run_UnqualifiedCommand() {
            if (this.BookingResultData?.RowID > 0) {
                UcStrCounterAndAccountVM.wDepositAmt = 0;
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                var _result = new GetUnqualifiedResult {
                    wAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount,
                    wBookingRid = this.BookingResultData.RowID,
                    wBookingType = "eBooking"
                };

                ModelBase _param = new ModelBase() { bData = _result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.BOOKINGAIRTICKETDTL };
                CreatePopup(typeof(UnqualifiedDtlView), "", _param, true, ActionType.INSERT, true, false);

                if (_param.bRefNo == "UNQUILIFED" && _param.bRowID > 0) {
                    ActionBookingAirTicketResultData.pBookingAirTicketResult.wUnqualifiedRid = _param.bRowID;
                    Set_CommandEnable(CommandLst.Ext1Command, false);
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                    Set_CommandEnable(CommandLst.Ext3Command, false);

                    StatusCoOrdination(ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus, "UQ");
                    ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus = "UQ";
                    UCDebitDateVM.Status = ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus;
                    StatusName = ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus;
                    UCDebitDateVM.IsOtherReasonVisible = false;
                    UCDebitDateVM.IsCancelVisible = false;
                }

                CalculateTotalAmount();
            }
        }

        #region Booking Receipt
        protected override long? BookingRefRid => this.BookingAirTicketResultData?.wBookingRid;

        protected override GetBookingReceiptRt GetBookingReceiptRt() {
            return new GetBookingReceiptRt {
                FunctionCd = this.FunctionCd,
                CustomerName = this.UcStrCounterAndAccountVM.wOwnerName,
                CustomerPhone = this.UcStrCounterAndAccountVM.wOwnerAuthTelephone,
                CreateUsrName = this.BookingAirTicketResultData.wCreatedByCName,
                ReceitNo = this.BookingAirTicketResultData.wRefNo, //發票單號為eBooking.wRefNo
                CurrencyType = this.BookingAirTicketResultData.wCurrCode,
                PayMethod = this.PaymentMethodLst.FirstOrDefault(item => item.Key == this.PaymentMethod)?.Title?.Replace($"{this.PaymentMethod} - ", ""),
                Bookings = this.PassengerInfoListData?.Where(item => string.Compare(item.wPassengerBookingStatus, "DL", true) != 0).OrderBy(item => item.wRefNo).Select(item => new BookingRt {
                    BookingRid = this.BookingRefRid,
                    BookingRefNo = item.wRefNo,
                    BookingType = Lang.wAirTicket,
                    UnitPrice = item.wAmount,
                    Quantity = 1,
                    DebitDate = this.UCDebitDateVM.wDebitDate,
                    Contents = new BookingFlightInfo[] {
                        new BookingFlightInfo {
                            BookerName = item.wCName,
                            TravalClass = item.wAirportTravelClass,
                            FlightNo = item.wDepartFlightNo,
                            DepartureDateTime = item.wDepartureTime,
                            ReturnDateTime = item.wReturnDepartureTime,
                            Route = string.IsNullOrWhiteSpace(item.wDepartureAirport) || string.IsNullOrWhiteSpace(item.wArrivalAirport) ? null : $"{item.wDepartureAirport} <-> {item.wArrivalAirport}"
                        }
                    }
                }).ToArray()
            };
        }
        #endregion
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

        private void __ucRouteDetailsVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcAirTicketRouteDtlViewModel" + "_" + e.PropertyName);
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

            RaisePropertyChanged("UcStrCounterAndAccountViewModel" + "_" + e.PropertyName);
        }

        private void __ucTaskSheetLstViewModel_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcTaskSheetLstViewModel" + "_" + e.PropertyName);
        }

        private void __ucTravelPackageVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "IsUseTravelPackage":
                    if (ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus == null || ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus == "P") {
                        if (__ucTravelPackageVM.IsUseTravelPackage) {
                            PaymentMethod = "TP";
                            ActionBookingAirTicketResultData.pBookingAirTicketResult.wExpAmt = 0;
                        } else {
                            PaymentMethod = "DA";
                        }
                    }
                    break;
            }

            RaisePropertyChanged("UcTravelPackageViewModel" + "_" + e.PropertyName);
        }

        private void _ucDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDateViewModel" + "_" + e.PropertyName);
        }

        private void _uCDebitDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDebitDateViewModel" + "_" + e.PropertyName);
        }
        #endregion EVENTS

        #region ASYNC CALLS
        private async Task<bool> LoadData(long pBookingRid, long? pTravelPkgRid) {
            bool hasError = false;
            if (pBookingRid > 0) {
                try {
                    GetBookingRp _bookingRp = null;
                    GetBookingAirTicketRp _airTicketRp = null;

                    await Task.Factory.StartNew(() => {
                        Parallel.Invoke(
                            () => _bookingRp = LoadBookingData(pBookingRid),
                            () => _airTicketRp = LoadAirTicketData(pBookingRid, pTravelPkgRid));
                    });

                    if (!hasError)
                        hasError = this.LoadBookingDataCallback(_bookingRp);

                    if (!hasError)
                        hasError = this.LoadAirTicketDataCallback(_airTicketRp);

                    // load eBooking、eBookingAirTicket失敗，不再load其他數據
                    if (!hasError) {
                        GetTicketCollectionRp _ticketCollectionRp = null;
                        GetAdditionalExpensesByBookingIdRp _addExpRp = null;
                        GeteVoucherRp _voucherRp = null;
                        GetPassengerDetailsByBookingIdRp _passengerRp = null;
                        GetPassengerTravelDocsRp _travelDocRp = null;
                        GetAirTicketRouteLstRp _airRouteRp = null;

                        await Task.Factory.StartNew(() => {
                            Parallel.Invoke(
                                () => _ticketCollectionRp = LoadTicketCollectionData(pBookingRid),
                                () => _addExpRp = LoadAdditionalExpenseData(pBookingRid),
                                () => _voucherRp = LoadVoucherData(pBookingRid),
                                () => _passengerRp = LoadPassengerData(pBookingRid),
                                () => _travelDocRp = LoadPassengerTravelDocData(pBookingRid),
                                () => _airRouteRp = LoadAirTicketRouteData(pBookingRid));
                        });

                        this.LoadTicketCollectionDataCallback(_ticketCollectionRp);
                        this.LoadAdditionalExpenseDataCallback(_addExpRp);
                        this.LoadVoucherDataCallback(_voucherRp);
                        this.LoadPassengerDataCallback(_passengerRp);
                        this.LoadPassengerTravelDocDataCallback(_travelDocRp);
                        this.LoadAirTicketRouteDataCallback(_airRouteRp);

                        this.LoadBookingRelatedExpTran(pBookingRid);
                        this.LoadCashTransfer(pBookingRid);
                    }
                } catch (Exception e) {
                    hasError = true;
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wBookingAirTicket, ParamIn.bActionType.ToString(), e.Message));
                }
            } else {
                hasError = true;
                ShowMessage(DialogType.Error, string.Format(Lang.txtBookingNoError, pBookingRid));
            }

            return hasError;
        }

        private GetBookingRp LoadBookingData(long pBookingRid) {
            var _rt = new GetBookingRt() { pBookingId = pBookingRid, bIp = LoginInfo.wCurrentIp };

            return pBookingRid <= 0 ? null : __repository.GetBooking(_rt);
        }

        private bool LoadBookingDataCallback(GetBookingRp _rp) {
            bool hasError = true;
            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        BookingResultData = _rp.wLst.First(); // eBooking Record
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

        // eBookingAirTicket Record
        private GetBookingAirTicketRp LoadAirTicketData(long pBookingRid, long? pTravelPkgRid) {
            var _rt = new GetBookingAirTicketRt() {
                pBookingRid = pBookingRid,
                pTravePkgRid = pTravelPkgRid,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetBookingAirTicket(_rt);
        }

        private bool LoadAirTicketDataCallback(GetBookingAirTicketRp _rp) {
            bool hasError = true;
            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        BookingAirTicketResultData = _rp.wLst.First(); // eBookingAirTicket Record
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

        private GetTicketCollectionRp LoadTicketCollectionData(long pBookingRid) {
            var _rt = new GetTicketCollectionRt() { pwBookingRid = pBookingRid, bIp = LoginInfo.wCurrentIp };

            return pBookingRid <= 0 ? null : __repository.GetTicketCollection(_rt);
        }

        private void LoadTicketCollectionDataCallback(GetTicketCollectionRp _rp) {
            if (_rp?.wLst?.Length > 0) {
                TicketCollectionResultData = _rp.wLst.First();
                ActionBookingAirTicketResultData.pTicketCollectionResult.wBookingRid = TicketCollectionResultData.wBookingRid;
                ActionBookingAirTicketResultData.pTicketCollectionResult.wTicCollPoint = TicketCollectionResultData.wTicCollPoint;
                if (!string.IsNullOrEmpty(TicketCollectionResultData.wTicCollPoint) && TicketCollectionPointLst?.Count > 0) {
                    SelectedCollPoint = TicketCollectionPointLst.FirstOrDefault(item => item.Key == TicketCollectionResultData.wTicCollPoint);
                }
                ActionBookingAirTicketResultData.pTicketCollectionResult.wCollDate = TicketCollectionResultData.wCollDate;
                ActionBookingAirTicketResultData.pTicketCollectionResult.wIsCollected = TicketCollectionResultData.wIsCollected;
                IsCollected = TicketCollectionResultData.wIsCollected == "true" ? true : false;
                ActionBookingAirTicketResultData.pTicketCollectionResult.wCollStaff = TicketCollectionResultData.wCollStaff;
                TicketHandleBy = TicketCollectionResultData.wCollStaff;
                ActionBookingAirTicketResultData.pTicketCollectionResult.wCollRemark = TicketCollectionResultData.wCollRemark;

                __ticketCollectionResultOldData = (GetTicketCollectionResult)RollsMary.Share.Utils.CloneObject(TicketCollectionResultData);
            }
        }

        private GetAdditionalExpensesByBookingIdRp LoadAdditionalExpenseData(long pBookingRid) {
            var _rt = new GetAdditionalExpensesByBookingIdRt() { pwBookingId = pBookingRid, pLangcd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp };

            return pBookingRid <= 0 ? null : __repository.GetAdditionalExpensesByBookingId(_rt);
        }

        private async void LoadAdditionalExpenseDataCallback(GetAdditionalExpensesByBookingIdRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                var addExpLst = new List<AdditionalExpensesDetails>();
                foreach (var result in _rp.wLst) {
                    var addExpInfo = new AdditionalExpensesDetails();

                    addExpInfo.RowID = result.RowID;
                    addExpInfo.wDebitDate = result.wDebitDate;
                    addExpInfo.wDebitServiceCounter = result.wDebitServiceCounter;
                    addExpInfo.wDebitAccount = result.wDebitAccount;
                    addExpInfo.wDebitClient = result.wDebitClient;

                    addExpInfo.PaymentMethodName = result.PaymentMethodName;
                    addExpInfo.wExpenseTypeName = result.wExpenseTypeName;
                    addExpInfo.wExpenseSubtypeName = result.wExpenseSubtypeName;
                    addExpInfo.wStatusName = result.wStatusName;

                    addExpInfo.wTotalAmt = result.wTotalAmt;
                    addExpInfo.wOrderNo = result.wOrderNo;
                    addExpInfo.wBookingId = result.wBookingRid;
                    addExpInfo.wIsUseBlackCard = result.wIsUseBlackCard;
                    addExpInfo.wCost = result.wCost;
                    addExpInfo.wCrtBy = result.wCrtBy;
                    addExpInfo.wCrtDt = result.wCrtDt;
                    addExpInfo.wCurrcode = result.wCurrcode;
                    addExpInfo.wExpAmt = result.wExpAmt;
                    addExpInfo.wExpenseSubtype = result.wExpenseSubtype;
                    addExpInfo.wExpenseType = result.wExpenseType;
                    addExpInfo.wPaymentMethod = result.wPaymentMethod;
                    addExpInfo.wReceiptNo = result.wReceiptNo;
                    addExpInfo.wBookingStatus = result.wBookingStatus;
                    addExpInfo.wStatusName = result.wStatusName;
                    addExpInfo.wUpdBy = result.wUpdBy;
                    addExpInfo.wUpdDt = result.wUpdDt;
                    addExpInfo.wRemarks = result.wRemark;
                    addExpInfo.wSeqNo = result.wSeqNo;
                    addExpInfo.wAgentCode_Display = result.wDebitAccount;

                    addExpInfo.wCreatedByCName = result.wCreatedByCName;
                    addExpInfo.wUpdByCName = result.wUpdByCName;
                    addExpInfo.wSpaRid = result.wSpaRid;
                    addExpInfo.wRestaurantRid = result.wRestaurantRid;
                    addExpInfo.wTravelAgencyRid = result.wTravelAgencyRid;
                    addExpInfo.wOtherReason = (result.wOtherReason == null ? string.Empty : result.wOtherReason);
                    if (result.wBookingStatus == "CL" || result.wBookingStatus == "RF") {
                        addExpInfo.wCancelReason = result.wCancelReasonCd;
                        addExpInfo.wCancelDt = result.wCancelDt.GetValueOrDefault(DateTime.MinValue);
                        addExpInfo.wCancelDebitDt = result.wCancelDebitDt.GetValueOrDefault(DateTime.MinValue);
                    }

                    addExpInfo.wGiftReasonCd = result.wGiftReasonCd;
                    addExpInfo.wRefNo = result.wRefNo;
                    addExpInfo.wBookingRefRid = result.wBookingRefRid;
                    addExpInfo.pAdditionalExpensesServiceCounter = await this.LoadAdditionalExpenseServiceCounterData(result.wBookingRefRid);
                    addExpInfo.wDebitServiceCounter = UcStrCounterAndAccountVM.SelectedDebitStrCounter.Title;
                    addExpInfo.pVoucherList = Utils.GetVoucherLst(await Task.Factory.StartNew(() => this.LoadVoucherData(addExpInfo.wBookingRefRid)));
                    addExpLst.Add(addExpInfo);
                }
                UcAdditionalExpensesLstVM.AdditionalExpensesList = addExpLst;
            }

            SetAdditionalFee();
            ShowAddionalExpInProgressMsg();
            ShowAddionalExpInProgressMsg(true);
        }

        private async Task<AdditionalExpenseServiceCounter> LoadAdditionalExpenseServiceCounterData(long pBookingRefRid) {
            var additionalExpenseServiceCounter = new AdditionalExpenseServiceCounter();
            if (pBookingRefRid > 0) {
                var _rp = await Task.Factory.StartNew(() => this.LoadBookingData(pBookingRefRid));

                GetBookingResult bookingResult = null;
                if (_rp.msg == "OK" && _rp.wLst?.Length > 0) {
                    bookingResult = _rp.wLst.First();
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
                    additionalExpenseServiceCounter.wDebitDate = bookingResult.wDebitDt;
                    additionalExpenseServiceCounter.wExpDt = bookingResult.wExpDt;
                    additionalExpenseServiceCounter.wDeptFollwedCd = bookingResult.wDeptFollwedCd;
                    additionalExpenseServiceCounter.wStaffTelephone = bookingResult.wStaffTelephone;
                    additionalExpenseServiceCounter.wStaffFollwedRid = bookingResult.wStaffFollwedRid;
                    additionalExpenseServiceCounter.wOwnerAuthTelephone = bookingResult.wOwnerAuthTelephone;
                    additionalExpenseServiceCounter.wAsstBookerEmail = bookingResult.wAsstBookerEmail;
                    additionalExpenseServiceCounter.wEventCodeRid = bookingResult.wEventCodeRid;
                    additionalExpenseServiceCounter.wTravePkgRid = bookingResult.wTravePkgRid;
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

        private GeteVoucherRp LoadVoucherData(long pBookingRid) {
            var _rt = new GeteVoucherRt() { pwBookingRid = pBookingRid, bIp = LoginInfo.wCurrentIp };

            return pBookingRid <= 0 ? null : __repository.GeteVoucher(_rt);
        }

        private void LoadVoucherDataCallback(GeteVoucherRp _rp) {
            if (_rp?.wLst?.Length > 0) {
                VoucherLstData = new ObservableCollection<SeteVoucherResult>(_rp.wLst.Select(item => new SeteVoucherResult {
                    RowID = item.RowID,
                    wBookingRid = item.wBookingRid,
                    wVoucherRid = item.wVoucherRid,
                    wVoucherNo = item.wVoucherNo,
                    wVoucherType = item.wVoucherType,
                    wAmount = item.wAmount,
                    wServiceCounterName = item.wServiceCounterName,
                    wServiceCounterRid = item.wServiceCounterRid,
                    wLineGrp = string.IsNullOrEmpty(item.wLineGrp) ? string.Empty : item.wLineGrp,
                    wCurrCode = item.wCurrCode,
                    wRemark = item.wRemark,
                    wTicketType = item.wVoucherType,
                    wSeqNo = item.wSeqNo,
                    wStatus = item.wStatus,
                    wCrtDt = item.wCrtDt,
                    wCrtBy = item.wCrtBy,
                    wUpdBy = item.wUpdBy,
                    wUpdDt = item.wUpdDt
                }));
            } else {
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();
            }

            __oldVoucherLstData = VoucherLstData.Select(x => {
                var item = new SeteVoucherResult();
                RollsMary.Share.Utils.CopyClassProperties(x, ref item);
                return item;
            }).ToList();
        }

        private GetPassengerDetailsByBookingIdRp LoadPassengerData(long pBookingRid) {
            var _rt = new GetPassengerDetailsByBookingIdRt() {
                pBookingRid = pBookingRid,
                pwType = BookingType.AIRTICKET.ToString(),
                pwLangCd = LoginInfo.wUsrSysLang,
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetPassengerDetailsId(_rt);
        }

        private void LoadPassengerDataCallback(GetPassengerDetailsByBookingIdRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                foreach (var item in _rp.wLst) {
                    item.wPersonRole = SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType == "PERSON_ROLE" && x.wCode == item.wPersonRole.Trim())?.wTitle;
                    item.wAirportTravelClass = SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType == "AIR_CLASS" && x.wCode == item.wAirportTravelClass.Trim() && x.wStatus == 'A')?.wTitle;
                    // 出發地
                    if (!string.IsNullOrWhiteSpace(item.wDepartureAirport)) {
                        string[] s = item.wDepartureAirport.Split(',');
                        string temp = s[2].ToString();
                        s[2] = SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType == "CITY" && x.wCode == temp.Trim() && x.wStatus == 'A')?.wTitle;
                        item.wDepartureAirport = s[0] + "," + s[1] + "," + s[2];
                    }

                    // 目的地
                    if (!string.IsNullOrWhiteSpace(item.wArrivalAirport)) {
                        string[] s = item.wArrivalAirport.Split(',');
                        string temp = s[2].ToString();
                        s[2] = SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType == "CITY" && x.wCode == temp.Trim() && x.wStatus == 'A')?.wTitle;
                        item.wArrivalAirport = s[0] + "," + s[1] + "," + s[2];
                    }
                }

                PassengerInfoListData = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>(_rp.wLst);
                OriginalPassengerInfoListData = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>(_rp.wLst);
            } else {
                PassengerInfoListData = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>();
                OriginalPassengerInfoListData = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>();
            }

            __oldPassengerInfoListData = PassengerInfoListData.Select(x => {
                var item = new GetPassengerDetailsByBookingId_BookingResult();
                RollsMary.Share.Utils.CopyClassProperties(x, ref item);
                return item;
            }).ToList();
        }

        private GetPassengerTravelDocsRp LoadPassengerTravelDocData(long pBookingRid) {
            var _rt = new GetPassengerTravelDocRt() {
                pBookingRid = pBookingRid,
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = 1,
                bPageSize = 9999,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetPassengerTravelDocs(_rt);
        }

        private void LoadPassengerTravelDocDataCallback(GetPassengerTravelDocsRp _rp) {
            __setPassengerTravelDocList = new List<SetPassengerTravelDocResult>();
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                __setPassengerTravelDocList.AddRange(_rp.wLst.Select(item => new SetPassengerTravelDocResult() {
                    RowID = item.RowID,
                    wPassengerDetailsRid = item.wPassengerDetailsRid,
                    wPersonTravelDocRid = item.wPersonTravelDocRid,
                    wUpdBy = item.wUpdBy,
                    wUpdDt = item.wUpdDt,
                }));
            }
        }

        private GetAirTicketRouteLstRp LoadAirTicketRouteData(long pbookingRid) {
            var _rt = new GetAirTicketRouteLstRt() {
                pBookingRid = pbookingRid,
                pType = BookingType.AIRTICKET.ToString(),
                bLangCd = LoginInfo.wUsrSysLang,
                pStatus = 'A',
                bIp = LoginInfo.wCurrentIp
            };

            return pbookingRid <= 0 ? null : __repository.GetAirTicketRouteLst(_rt);
        }

        private void LoadAirTicketRouteDataCallback(GetAirTicketRouteLstRp _rp) {
            UcRouteDetailsVM.IsVisibileAddFlightBtn = !string.IsNullOrEmpty(ActionBookingAirTicketResultData.pBookingAirTicketResult.wFlightType) && ActionBookingAirTicketResultData.pBookingAirTicketResult.wFlightType == BookingFlightType.MULTI.ToString();

            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    __passengerRouteList = new List<GetAirTicketRouteLstResult>();
                    __originalPassengerRouteList = new List<GetAirTicketRouteLstResult>();
                    if (_rp.wLst.Count(x => x.wType == BookingType.PASSENGER.ToString()) > 0) {
                        foreach (var item in PassengerInfoListData) {
                            // 此處要用ToArray，如果用延遲查詢，會導致數據Add不到List，因為wTypeRid已經發生改變，查到的數據為空值
                            var _passengerRoutes = _rp.wLst.Where(x => x.wType == BookingType.PASSENGER.ToString() && x.wTypeRid == item.RowID).ToArray();
                            // 把客戶個人航線的RowId轉為wSeqNo
                            _passengerRoutes.Foreach(x => x.wTypeRid = item.wPassengerSeqNo.GetValueOrDefault());
                            __passengerRouteList.AddRange(_passengerRoutes);
                            __originalPassengerRouteList.AddRange(_passengerRoutes);
                        }
                    }

                    UcRouteDetailsVM.AirRouteLst = CreateRouteList(_rp.wLst.Where(x => x.wType == BookingType.AIRTICKET.ToString()).OrderBy(x => x.wLine));
                } else
                    InitFirstRoute();

                __oldAirRouteLst = UcRouteDetailsVM.AirRouteLst.Select(x => {
                    var item = new UcAirTicketRouteModel();
                    RollsMary.Share.Utils.CopyClassProperties(x, ref item);
                    return item;
                }).ToList();
            }
        }

        // Booking Related Expenses Transaction
        private void LoadBookingRelatedExpTran(long pBookingRid) {
            UcBookingRelatedExpTranVM.BookingRid = pBookingRid;
            UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
            UcBookingRelatedExpTranVM.Status = 'A';
            UcBookingRelatedExpTranVM.LoadData();
        }

        private async void LoadCashTransfer(long pBookingRid) {
            UcCashTransferVM.BookingRid = pBookingRid;
            await UcCashTransferVM.LoadData();
        }

        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _ticketChangeOptionLst = null;
                ObservableCollection<Option> _paymentMethodLst = null;
                ObservableCollection<Option> _currencyLst = null;
                ObservableCollection<Option> _statusLst = null;
                ObservableCollection<Option> _refundLst = null;
                ObservableCollection<Option> _giftReasonLst = null;
                ObservableCollection<Option> _bookingFlightTypeLst = null;
                ObservableCollection<Option> _travelClassLst = null;
                ObservableCollection<Option> _travelAgencyList = null;
                ObservableCollection<Option> _airLineList = null;
                ObservableCollection<Option> _ticketCollectionPointLst = null;
                List<GetAirportListForBookingResult> _airportLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _ticketChangeOptionLst = Utils.GetLookupList("AIR_TICKET_CHANGE_OPTION", false),
                        () => _paymentMethodLst = Utils.GetLookupList("PAYMENT_TYPE", false),
                        () => _currencyLst = Utils.GetLookupList("CURRENCY", false),
                        () => _statusLst = Utils.GetLookupList("AIR_TICKET_BOOKING_STATUS", false, false),
                        () => _refundLst = Utils.GetLookupList("AIR_REFUND_OPTION"),
                        () => _giftReasonLst = Utils.GetLookupList(CRMConstant.GiftReason),
                        () => _bookingFlightTypeLst = Utils.GetLookupList(CRMConstant.AirTicketType),
                        () => _travelClassLst = Utils.GetLookupList("AIR_CLASS"),
                        () => _airLineList = Utils.GetLookupList("AIRLINES"),
                        () => _travelAgencyList = LoadTravelAgency(),
                        () => _airportLst = LoadAirport(),
                        () => _ticketCollectionPointLst = LoadTicketCollectionPoint(),
                        () => this.TCPSuggestionProvider.LoadData(),
                        () => this.SupplierSuggestionProvider.LoadData());
                });

                TicketChangeOptionLst = _ticketChangeOptionLst;
                PaymentMethodLst = _paymentMethodLst;
                CurrencyLst = _currencyLst;
                StatusLst = _statusLst;
                RefundLst = _refundLst;
                GiftReasonLst = _giftReasonLst;
                TravelClassLst = _travelClassLst;
                BookingFlightTypeList = _bookingFlightTypeLst;
                TravelAgencyLst = _travelAgencyList;
                TicketCollectionPointLst = _ticketCollectionPointLst;

                __airLineList = _airLineList;
                __airportList = _airportLst;
                __airportOptionsLst = new ObservableCollection<Option>(_airportLst.Select(item => new Option { Title = item.wCode + ", " + (LoginInfo.wUsrSysLang.ToLower().Equals("zh-tw") ? item.wCName : item.wEName) + ", " + item.wCity, Key = item.RowID.ToString() }));
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wBookingAirTicket, ParamIn.bActionType.ToString(), e.Message));
            }
        }

        private ObservableCollection<Option> LoadTravelAgency() {
            var travelAgencyList = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = " " } };
            var rp = __repository.GetTravelAgencyList(new GetTravelAgencyListRt() { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
            if (rp.msg == "OK" && rp.wLst?.Length > 0) {
                foreach (var result in rp.wLst.Where(item => item.wIsAirTic == 'Y'))
                    travelAgencyList.Add(new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString() });
            }

            return travelAgencyList;
        }

        private List<GetAirportListForBookingResult> LoadAirport() {
            var rp = __repository.GetAirportList(new GetAirportListForBookingRt() { bIp = LoginInfo.wCurrentIp });
            if (rp.msg == "OK" && rp.wLst?.Length > 0) {
                return rp.wLst.Where(item => item.wLangCd.ToLower() == LoginInfo.wUsrSysLang.ToLower() && item.wStatus != 'T').ToList();
            }

            return new List<GetAirportListForBookingResult>();
        }

        private ObservableCollection<Option> LoadTicketCollectionPoint() {
            var ticketCollectionPointLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = string.Empty, wDescr = string.Empty } };
            var lst = Common.GetTicketCollectionPointLst();
            if (lst?.Count > 0) {
                ticketCollectionPointLst.AddRange(lst.Where(item => item.wHasAirTic == 'Y').Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.wCode, wDescr = item.wAddress }));
            }

            return ticketCollectionPointLst;
        }

        private async Task<bool> SaveBookingResults() {
            // 異步不能同時多次保存（異步操作可以多次點擊保存，尤其網絡慢的時候會有問題）
            if (this.IsBusy)
                return false;

            try {
                this.IsBusy = true;
                // 狀態
                if (ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus == null) {
                    ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus = "P";
                    StatusName = "P";
                }
                // 消費券
                ActionBookingAirTicketResultData.pVoucherResult = SetVoucherLst();
                // 其他消費
                ActionBookingAirTicketResultData.pAdditionalExpensesResult = SetAdditionalExpensesList();
                // 取票地點
                if (ActionBookingAirTicketResultData.pTicketCollectionResult.wBookingRid <= 0) {
                    ActionBookingAirTicketResultData.pTicketCollectionResult.wBookingRid = ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingRid;
                    ActionBookingAirTicketResultData.pTicketCollectionResult.wUpdBy = base.UpdateUserRid ?? 0;
                }
                // 客戶資料
                ActionBookingAirTicketResultData.pPassengerDetailsResult = SetPassengerData();
                if (new[] { "CL", "UQ" }.Contains(ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus)) {
                    ActionBookingAirTicketResultData.pPassengerDetailsResult?.Where(item => item.wStatus == "A").Foreach(item => item.wPassengerBookingStatus = "CL");
                }
                // 旅遊旅遊證件
                ActionBookingAirTicketResultData.pSetPassengerTravelDocResult = __setPassengerTravelDocList?.ToArray();

                ActionBookingAirTicketResultData.pBookingAirTicketResult.wExpiryDt = ExpiryDate.GetValueOrDefault(DateTime.MinValue);
                ActionBookingAirTicketResultData.pBookingAirTicketResult.wFlightType = BookingFlightTypeKey;
                ActionBookingAirTicketResultData.pBookingAirTicketResult.wStatus = 'A';
                ActionBookingAirTicketResultData.pBookingAirTicketResult.wUpdBy = base.UpdateUserRid ?? 0;

                // 航線
                ActionBookingAirTicketResultData.pAirTicketRoutessResult = GetAirTicketRouteLst();
                ActionBookingAirTicketResultData.bActionType = ParamIn.bActionType.ToString()[0];
                ActionBookingAirTicketResultData.bMainCompNo = LoginInfo.wCompMainNo;
                ActionBookingAirTicketResultData.bNonceToken = __nonceGuid;
                SetDefualtValue(ActionBookingAirTicketResultData);

                //设置小单取消/退款原因
                if (ActionBookingAirTicketResultData.pPassengerDetailsResult?.Any() == true) {
                    foreach (var item in ActionBookingAirTicketResultData.pPassengerDetailsResult) {
                        var passenger = this.PassengerInfoListData?.FirstOrDefault(pas => pas.RowID == item.RowID);
                        if (passenger != null && (passenger.wPassengerBookingStatus == "CL" || passenger.wPassengerBookingStatus == "RF")) {
                            //如果小单没有取消/退款原因，使用大单取消/退款原因
                            if (string.IsNullOrWhiteSpace(passenger.wCancelReasonCd) || passenger.wCancelDt == null) {
                                item.wCancelDt = this.UCDebitDateVM.wCancelDate;
                                item.wCancelReasonCd = this.UCDebitDateVM.wCancelReason ?? string.Empty;
                                item.wOtherReason = this.UCDebitDateVM.wOtherReason ?? string.Empty;
                                if (passenger.wPassengerBookingStatus == "RF") {
                                    item.wCancelDebitDt = this.UCDebitDateVM.wCancelDebitDate;
                                }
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

                // 修補 eBooking.wCrtBy =0 問題
                if (ParamIn.bActionType == ActionType.INSERT && ActionBookingAirTicketResultData.pBookingResult != null) {
                    ActionBookingAirTicketResultData.pBookingResult.wCrtBy = base.UpdateUserRid ?? 0;
                    ActionBookingAirTicketResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
                }

                //保存修改后的取消扣數日期
                ActionBookingAirTicketResultData.pBookingResult.wCancelDebitDt = UCDebitDateVM.wCancelDebitDate;

                //根據狀態設置eBooking中取消相關的屬性，避免在界面上操作多個按鈕時會把這些保存起來
                //e.g.狀態處理中，點擊取消后不保存再點擊確認消費，會把取消日期原因等保存進去
                if (!new string[] { "RF", "CL", "UQ" }.Contains(ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus)) {
                    ActionBookingAirTicketResultData.pBookingResult.wCancelBy = null;
                    ActionBookingAirTicketResultData.pBookingResult.wOtherReason = string.Empty;
                    ActionBookingAirTicketResultData.pBookingResult.wCancelReasonCd = null;
                    ActionBookingAirTicketResultData.pBookingResult.wCancelDebitDt = null;
                    ActionBookingAirTicketResultData.pBookingResult.wCancelDt = null;
                }

                //根据大单改变小单的状态，否则会出现大、小单状态不一致的情况
                //e.g. 新建一张单，保存完成后（此时没有客户）， 完成 --> 不保存 --> 添加客户 --> 保存（大单完成，小单处理中）
                if (ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus != "P" && ActionBookingAirTicketResultData.pPassengerDetailsResult?.Length > 0) {
                    foreach (var item in ActionBookingAirTicketResultData.pPassengerDetailsResult.Where(item => item.wStatus == "A")) {
                        switch (ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus) {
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

                //获取扣數櫃台的貨幣
                ActionBookingAirTicketResultData.pBookingAirTicketResult.wCurrCode = this.GetDebitCounterCurrrCode(ActionBookingAirTicketResultData.pBookingResult.wDebitCounterRid);

                //datime 转string 转到WCF 解决时区
                ActionBookingAirTicketResultData.pBookingResult.wCancelDate = ActionBookingAirTicketResultData.pBookingResult.wCancelDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                ActionBookingAirTicketResultData.pBookingResult.wDepositDebitDate = ActionBookingAirTicketResultData.pBookingResult.wDepositDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                ActionBookingAirTicketResultData.pBookingResult.wCancelDebitDate = ActionBookingAirTicketResultData.pBookingResult.wCancelDebitDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                ActionBookingAirTicketResultData.pBookingResult.wDebitDate = ActionBookingAirTicketResultData.pBookingResult.wDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                ActionBookingAirTicketResultData.pBookingAirTicketResult.wExpiryDate = ActionBookingAirTicketResultData.pBookingAirTicketResult.wExpiryDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                ActionBookingAirTicketResultData.pBookingResult.wExpDateTime = ActionBookingAirTicketResultData.pBookingResult.wExpDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);

                var _rp = await Task.Factory.StartNew(() => __repository.ActionBookingAirTicket(ActionBookingAirTicketResultData, ParamIn.bActionType));
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wBookingAirTicket, ParamIn.bActionType.ToString(), _rp.msg));
                    if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                        StatusName = string.Empty;
                    }
                    return false;
                } else {
                    await this.ReloadBookingData(_rp.wBookingId);

                    await this.SendSMS(_rp.wBookingId);

                    var _AdditionalExpenseDataRp = await Task.Factory.StartNew(() => LoadAdditionalExpenseData(_rp.wBookingId));
                    this.LoadAdditionalExpenseDataCallback(_AdditionalExpenseDataRp);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wBookingAirTicket, ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                this.IsBusy = false;
            }

            return true;
        }

        private SeteVoucherResult[] SetVoucherLst() {
            // 消費卷
            if (VoucherLstData == null) {
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();
            }

            VoucherLstData.AddRange(RemoveVoucherLstData);

            if (new[] { "CL", "RF", "UQ" }.Contains(ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus)) {
                VoucherLstData.Foreach(item => item.wStatus = "T");
            }

            return VoucherLstData.ToArray();
        }

        private async Task SetAdditionalExpensesServiceCounterAsync(long pExpenseSubType = 0) {
            try {
                GetBookingResult _getBookingResult;
                GetBookingRp _rp = await __repository.GetBookingAsync(new GetBookingRt() { pBookingId = ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingRid, bIp = LoginInfo.wCurrentIp });
                if (!_rp.msg.Equals("OK") || _rp.wRecordCount <= 0) {
                    return;
                } else {
                    _getBookingResult = _rp.wLst.FirstOrDefault();
                    //“其他消费”关联到指定客户
                    if (pExpenseSubType == 10000000010061) __personRid = __personRidCO;
                    if (pExpenseSubType == 10000000010062) __personRid = __personRidRF;
                    if (pExpenseSubType == 10000000010066) __personRid = __personRidWT;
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

                    __additionalExpensesDetails.wOrderNo = ActionBookingAirTicketResultData.pBookingAirTicketResult.wOrderNo;
                    __additionalExpensesDetails.wBookingId = ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingRid;
                    __additionalExpensesDetails.wPaymentMethod = ActionBookingAirTicketResultData.pBookingAirTicketResult.wPaymentMethod;
                    __additionalExpensesDetails.wCurrcode = ActionBookingAirTicketResultData.pBookingAirTicketResult.wCurrCode;
                    __additionalExpensesDetails.wExpenseSubtype = pExpenseSubType;

                    OpenAddionalExpense();
                    __personRid = string.Empty;
                    if (pExpenseSubType == 10000000010061) __personRidCO = string.Empty;
                    if (pExpenseSubType == 10000000010062) __personRidRF = string.Empty;
                    if (pExpenseSubType == 10000000010066) __personRidWT = string.Empty;
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private GetAirTicketRouteLstResult[] GetAirTicketRouteLst() {
            // 設定航線 - 機票
            var _routeLst = new List<GetAirTicketRouteLstResult>();
            foreach (var item in UcRouteDetailsVM.AirRouteLst) {
                var _result = new GetAirTicketRouteLstResult();
                RollsMary.Share.Utils.CopyClassProperties(item, ref _result);
                _result.RowID = item.RowID;
                _result.wFlightType = ActionBookingAirTicketResultData.pBookingAirTicketResult.wFlightType;
                if (_result.RowID <= 0) {
                    _result.wCrtBy = base.UpdateUserRid ?? 0;
                    _result.wCrtDt = _result.wUpdDt = RollsMary.Share.Utils.Now;
                }
                _result.wUpdBy = base.UpdateUserRid ?? 0;
                _result.wUpdDt = RollsMary.Share.Utils.Now;
                _routeLst.Add(_result);
            }

            //設定航線 - 乘客
            if (__passengerRouteList?.Any() == true) {
                foreach (var _routeItem in __passengerRouteList.Where(q => q.RowID < 0 || q.wUpdBy == -1)) {
                    if (_routeItem.RowID < 0) {
                        _routeItem.wCrtBy = base.UpdateUserRid ?? 0;
                        _routeItem.wCrtDt = RollsMary.Share.Utils.Now;
                    }
                    _routeItem.wUpdBy = base.UpdateUserRid ?? 0;
                    _routeItem.wUpdDt = RollsMary.Share.Utils.Now;
                }

                if (__originalBookingStatus == "P") {
                    foreach (var num in __passengerRouteList.GroupBy(x => x.wTypeRid)) {
                        var __passengerRoute = __passengerRouteList.FindAll(x => x.wTypeRid == num.Key);
                        foreach (var item in UcRouteDetailsVM.AirRouteLst) {
                            var result = new GetAirTicketRouteLstResult();
                            RollsMary.Share.Utils.CopyClassProperties(item, ref result);
                            result.RowID = -(__passengerRoute[0].RowID);
                            result.wType = "PASSENGER";
                            result.wTypeRid = __passengerRoute[0].wTypeRid;
                            result.wCrtBy = result.wUpdBy = base.UpdateUserRid ?? 0;
                            result.wExpiryDt = ExpiryDate;
                            foreach (var old in __passengerRoute) {
                                if (result.wLine == old.wLine) {
                                    result.RowID = old.RowID;
                                    result.wClassCd = old.wClassCd;
                                    result.wTypeRid = old.wTypeRid;
                                } else {
                                    result.RowID = -old.RowID;
                                    result.wTypeRid = old.wTypeRid;
                                }
                            }
                            _routeLst.Add(result);
                        }
                    }
                } else {
                    _routeLst.AddRange(__passengerRouteList);
                }
            }

            // 如果小單（乘客）沒有航線，根據大單創建航線
            if (PassengerInfoListData?.Count > 0) {
                foreach (var item in PassengerInfoListData.Where(item => _routeLst.Any(rout => rout.wTypeRid == item.wPassengerSeqNo.GetValueOrDefault(0) && rout.wType == "PASSENGER") == false)) {
                    foreach (var rout in _routeLst.Where(rout => rout.wType == "AIRTICKET").Select(rout => RollsMary.Share.Utils.CloneObject(rout) as GetAirTicketRouteLstResult).ToList()) {
                        rout.RowID = -1;
                        rout.wType = "PASSENGER";
                        rout.wTypeRid = item.wPassengerSeqNo.GetValueOrDefault(0);
                        _routeLst.Add(rout);
                    }
                }
            }
            foreach (var item in _routeLst) {
                item.wTakeOffDateTime = item.wTakeOffDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                item.wArrivalDateTime = item.wArrivalDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
            }
            return _routeLst.ToArray();
        }

        private async Task ReloadBookingData(long pBookingRid) {
            if (pBookingRid > 0) {//For Insert case need to update the bookingid values, while updating it is not required
                ActionBookingAirTicketResultData.pBookingResult.RowID = pBookingRid;
                ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingRid = pBookingRid;
                if (ActionBookingAirTicketResultData.pTicketCollectionResult == null) {
                    ActionBookingAirTicketResultData.pTicketCollectionResult = new SetTicketCollectionResult();
                }

                //状态（如果保存失败，StatusName设置成string.Empty，所以需要在此重新设置）
                this.StatusName = ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus;
                //保存成功后，显示工作日志
                this.IsVisAddMode = Visibility.Visible;
                TaskSheetLstRt.pRelatedType = "eBooking";
                TaskSheetLstRt.pRelatedRid = pBookingRid;
                //related Booking
                GetDocumentByRefTableRt.pRefTable = "eBooking";
                GetDocumentByRefTableRt.pRefRID = pBookingRid;

                #region Booking Related Expenses Transaction
                UcBookingRelatedExpTranVM.BookingRid = pBookingRid;
                UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                UcBookingRelatedExpTranVM.Status = 'A';
                UcBookingRelatedExpTranVM.LoadData();
                #endregion

                UcCashTransferVM.BookingRid = pBookingRid;
                await UcCashTransferVM.LoadData();

                RemoveVoucherLstData?.Clear();

                ActionBookingAirTicketResultData.pTicketCollectionResult.wBookingRid = pBookingRid;
                UCDebitDateVM.Status = ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus;
                BookingStatus = ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus;

                GetBookingRp _rp = await Task.Factory.StartNew(() => this.LoadBookingData(pBookingRid));
                if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                    BookingResultData = _rp.wLst.FirstOrDefault();
                    TicketNo = BookingResultData.wRefNo;
                    ActionBookingAirTicketResultData.pBookingResult.wRefNo = BookingResultData.wRefNo;
                    await LoadBookingDetailData();
                    PaymentMethod = ActionBookingAirTicketResultData.pBookingAirTicketResult.wPaymentMethod;
                }

                this.LoadPassengerDataCallback(LoadPassengerData(pBookingRid));
                this.LoadVoucherDataCallback(LoadVoucherData(pBookingRid));
                this.LoadAirTicketRouteDataCallback(LoadAirTicketRouteData(pBookingRid));

                if (ActionBookingAirTicketResultData.pBookingAirTicketResult.RowID > 0) {
                    UcRouteDetailsVM.AirRouteLst.Foreach(x => x.wType = BookingType.AIRTICKET.ToString());
                    UcRouteDetailsVM.AirRouteLst.Foreach(x => x.wTypeRid = ActionBookingAirTicketResultData.pBookingAirTicketResult.RowID);
                }

                __ticketCollectionResultOldData = (GetTicketCollectionResult)RollsMary.Share.Utils.CloneObject(TicketCollectionResultData);
                if (ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus.ToLower() == "rf") {
                    UCDebitDateVM.IsEnableCancelDebitDate = false;
                }
                Set_ViewModel();
                PreCheckUpdateActionBar();
                ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);

                if (ParamIn.bActionType == ActionType.INSERT) {
                    ParamIn.bActionType = ActionType.UPDATE;
                    __originalBookingStatus = ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus;
                    KeepOldBookingAirTicketValues();
                } else {
                    // Checking in Wait Mode
                    KeepOldBookingAirTicketValues();
                }

                if (__isPassengerInfoCO) {
                    if (MessageBox.Show(Lang.Msg_AddAdditionExpConfForChangeOrder, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK))
                        await SetAdditionalExpensesServiceCounterAsync(10000000010061);
                    __isPassengerInfoCO = false;
                    EditedPassInfoLst = null;//不清空 会出现这种情况 有两个客户 一个可以做退款 大单save 后，没退出大单继续做另一个客户改票动作 在大单save，会弹出退款消费 
                }

                this.LoadAdditionalExpenseDataCallback(LoadAdditionalExpenseData(pBookingRid));
            }
        }

        private async Task SendSMS(long pBookingRid) {
            if (pBookingRid > 0) {
                // Send SMS for Change Order
                if (ChangePassengerActionLst != null && ChangePassengerActionLst.Where(x => x.wChangeActionType == "CO").Any()) {
                    try {
                        CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                            bPageActionType = SMSTemplateType.SMS_CRM_AIRTICKETCLIENT,
                            bType = Transform.ToXML(ChangePassengerActionLst.Where(x => x.wChangeActionType == "CO").ToList()).InnerXml,
                            bRowID = pBookingRid,
                            bRefNo = "SMS_CRM_AIRTICKETCLIENT",
                            bGuid = __nonceGuid,
                            bData = __chargeGuid
                        }, true);

                        // remove
                        __chargeGuid = "";
                        ChangePassengerActionLst.RemoveAll(x => x.wChangeActionType == "CO");
                        __originalBookingStatus = ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus;
                    } catch (Exception ex) {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), ex.Message));
                    }
                }

                if (__isPassengerInfoRF) {
                    if (MessageBox.Show(Lang.Msg_AddAdditionExpConfForRefund, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK))
                        await SetAdditionalExpensesServiceCounterAsync(10000000010062);
                    __isPassengerInfoRF = false;
                    EditedPassInfoLst = null;
                }

                // Send SMS for Refund
                if (ChangePassengerActionLst != null && ChangePassengerActionLst.Where(x => x.wChangeActionType == "RF").Any()) {
                    try {
                        CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                            bPageActionType = SMSTemplateType.SMS_CRM_AIRTICKETCLIENT_REFUND,
                            bType = Transform.ToXML(ChangePassengerActionLst.Where(x => x.wChangeActionType == "RF").ToList()).InnerXml,
                            bRowID = pBookingRid,
                            bRefNo = "SMS_CRM_AIRTICKETCLIENT",
                            bGuid = __nonceGuid,
                            bData = __chargeGuid
                        }, true);

                        // remove
                        __chargeGuid = "";
                        ChangePassengerActionLst.RemoveAll(x => x.wChangeActionType == "RF");
                        __originalBookingStatus = ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus;
                    } catch (Exception ex) {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), ex.Message));
                    }
                }

                if (__isPassengerInfoWT) {
                    if (MessageBox.Show(Lang.Msg_AddAdditionExpConfForWaiting, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK))
                        await SetAdditionalExpensesServiceCounterAsync(10000000010066);
                    __isPassengerInfoWT = false;
                }

                // Send SMS for Wait
                if (ChangePassengerActionLst != null && ChangePassengerActionLst.Where(x => x.wChangeActionType == "WT").Any()) {
                    try {
                        CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                            bPageActionType = SMSTemplateType.SMS_CRM_AIRTICKETCLIENT_WAIT,
                            bType = Transform.ToXML(ChangePassengerActionLst.Where(x => x.wChangeActionType == "WT").ToList()).InnerXml,
                            bRowID = pBookingRid,
                            bRefNo = "SMS_CRM_AIRTICKETCLIENT",
                            bGuid = __nonceGuid,
                            bData = __chargeGuid
                        }, true);

                        // remove
                        __chargeGuid = "";
                        ChangePassengerActionLst.RemoveAll(x => x.wChangeActionType == "WT");
                        __originalBookingStatus = ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus;
                    } catch (Exception ex) {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), ex.Message));
                    }
                }

                // Send SMS 大單
                //----------------------------------------------------------
                if (ParamIn.bActionType != ActionType.INSERT && (ChangePassengerActionLst == null || ChangePassengerActionLst.Count == 0)) {
                    if (__originalBookingStatus != ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus &&
                        ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus != "P" &&
                        ActionBookingAirTicketResultData.pAirTicketRoutessResult != null && ActionBookingAirTicketResultData.pAirTicketRoutessResult.Count() > 0) {
                        string _smsTemplateType = "";
                        if ((__originalBookingStatus != ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus && ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus == "C") ||
                             (__originalNoOfPassenger == 0 && ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus == "C")) {
                            _smsTemplateType = SMSTemplateType.SMS_CRM_AIRTICKETBOOKING;
                        } else if (__originalBookingStatus != ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus && ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus == "RF") {
                            _smsTemplateType = SMSTemplateType.SMS_CRM_AIRTICKETBOOKING_CANCEL;
                        }

                        try {
                            if (ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus == "C" || ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus == "RF")
                                CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                                    bPageActionType = _smsTemplateType,
                                    bRowID = pBookingRid,
                                    bRefNo = "SMS_CRM_AIRTICKETBOOKING",
                                    bGuid = __chargeGuid
                                }, true);

                            __chargeGuid = "";
                            __originalBookingStatus = ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus;
                        } catch (Exception ex) {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), ex.Message));
                        }
                    }
                }
            }
        }
        #endregion ASYNC CALLS

        #region PRIVATE FUNCTIONS
        // 根據機票類型更新航線
        private void UpdateAirRoute() {
            if (!__isUpdate) return;

            // 如果沒有航線，初始化第一條航線
            if (!(UcRouteDetailsVM.AirRouteLst?.Count > 0))
                this.InitFirstRoute(BookingResultData?.RowID ?? 0);

            var _bookingFlightType = BookingFlightType.None;
            Enum.TryParse(BookingFlightTypeKey, out _bookingFlightType);
            switch (_bookingFlightType) {
                case BookingFlightType.ONEWAY: // 單程
                    {
                        // 隱藏添加航線Button
                        UcRouteDetailsVM.IsVisibileAddFlightBtn = false;
                        if (UcRouteDetailsVM.AirRouteLst.Count > 1) {
                            UcAirTicketRouteModel _airTicketRoute = UcRouteDetailsVM.AirRouteLst.First();
                            // 非回程
                            _airTicketRoute.IsEnableReturnBtn = false;
                            // 隱藏刪除航線Button
                            _airTicketRoute.IsVisibleDeleteBtn = false;
                            // 出發機場
                            _airTicketRoute.SelectedDepartureAirport = __airportOptionsLst.FirstOrDefault(x => x.Key == _airTicketRoute.wDepartureAirportRid.ToString());
                            // 抵達機場
                            _airTicketRoute.SelectedArrivalAirport = __airportOptionsLst.FirstOrDefault(x => x.Key == _airTicketRoute.wArrivalAirportRid.ToString());
                            // 航班
                            _airTicketRoute.SelectedAirline = __airLineList.FirstOrDefault(x => x.Key == _airTicketRoute.wAirline);
                            _airTicketRoute.wIsWaiting = 'N';
                            // 清空所有舊航線記錄
                            UcRouteDetailsVM.AirRouteLst.Clear();
                            UcRouteDetailsVM.AirRouteLst.Add(_airTicketRoute);
                        }
                    }
                    break;
                case BookingFlightType.ROUND: // 雙程
                    {
                        // 隱藏添加航線Button
                        UcRouteDetailsVM.IsVisibileAddFlightBtn = false;
                        List<UcAirTicketRouteModel> _ucAirTicketRouteModelList = new List<UcAirTicketRouteModel>();
                        // 只取前兩條航線的數據
                        for (int i = 0; i < UcRouteDetailsVM.AirRouteLst.Take(2).Count(); i++) {
                            var item = UcRouteDetailsVM.AirRouteLst[i];

                            item.IsEnableReturnBtn = i == 1;
                            item.SelectedDepartureAirport = __airportOptionsLst.FirstOrDefault(x => x.Key == item.wDepartureAirportRid.ToString());
                            item.SelectedArrivalAirport = __airportOptionsLst.FirstOrDefault(x => x.Key == item.wArrivalAirportRid.ToString());
                            item.SelectedAirline = __airLineList.FirstOrDefault(x => x.Key == item.wAirline);
                            item.wIsWaiting = 'N';

                            item.wIsReturn = i == 1 ? 'Y' : 'N';
                            _ucAirTicketRouteModelList.Add(item);
                        }

                        // 單程 --> 雙程，增加一條航線
                        if (_ucAirTicketRouteModelList.Count < 2) {
                            var _airTicketRouteModel = new UcAirTicketRouteModel();
                            _airTicketRouteModel.wIsReturn = 'Y';
                            _airTicketRouteModel.wIsWaiting = 'N';
                            _airTicketRouteModel.wLine = 2;
                            _airTicketRouteModel.wTakeOffDt = DateTime.Now;
                            _airTicketRouteModel.wArrivalDt = DateTime.Now;
                            _airTicketRouteModel.wType = BookingType.AIRTICKET.ToString();
                            _airTicketRouteModel.IsVisibleDeleteBtn = false;
                            _airTicketRouteModel.IsEnableReturnBtn = true;
                            _airTicketRouteModel.SelectedArrivalAirport = __airportOptionsLst.FirstOrDefault(x => x.Key == UcRouteDetailsVM.AirRouteLst[0].wDepartureAirportRid.ToString());
                            _airTicketRouteModel.SelectedDepartureAirport = __airportOptionsLst.FirstOrDefault(x => x.Key == UcRouteDetailsVM.AirRouteLst[0].wArrivalAirportRid.ToString());
                            _ucAirTicketRouteModelList.Add(_airTicketRouteModel);
                        }

                        UcRouteDetailsVM.AirRouteLst = new ObservableCollection<UcAirTicketRouteModel>(_ucAirTicketRouteModelList);
                    }
                    break;
                case BookingFlightType.MULTI: // 多程
                    {
                        // 顯示添加航線Button
                        UcRouteDetailsVM.IsVisibileAddFlightBtn = true;

                        List<UcAirTicketRouteModel> _routeModelList = new List<UcAirTicketRouteModel>();
                        for (int i = 0; i < UcRouteDetailsVM.AirRouteLst.Count; i++) {
                            var item = UcRouteDetailsVM.AirRouteLst[i];

                            item.IsEnableReturnBtn = i > 0;
                            item.IsVisibleDeleteBtn = i > 1;
                            item.SelectedDepartureAirport = __airportOptionsLst.FirstOrDefault(x => x.Key == item.wDepartureAirportRid.ToString());
                            item.SelectedArrivalAirport = __airportOptionsLst.FirstOrDefault(x => x.Key == item.wArrivalAirportRid.ToString());
                            item.SelectedAirline = __airLineList.FirstOrDefault(x => x.Key == item.wAirline);
                            item.wIsReturn = 'N';
                            item.wIsWaiting = 'N';
                            _routeModelList.Add(item);
                        }

                        if (UcRouteDetailsVM.AirRouteLst.Count < 2) {
                            var _airTicketRouteModel = new UcAirTicketRouteModel();
                            _airTicketRouteModel.wIsReturn = 'N';
                            _airTicketRouteModel.wIsWaiting = 'N';
                            _airTicketRouteModel.wLine = 2;
                            _airTicketRouteModel.wTakeOffDt = DateTime.Now;
                            _airTicketRouteModel.wArrivalDt = DateTime.Now;
                            _airTicketRouteModel.wType = BookingType.AIRTICKET.ToString();
                            _airTicketRouteModel.IsVisibleDeleteBtn = false;
                            _airTicketRouteModel.IsEnableReturnBtn = true;
                            _routeModelList.Add(_airTicketRouteModel);
                        }
                        UcRouteDetailsVM.AirRouteLst = new ObservableCollection<UcAirTicketRouteModel>(_routeModelList);
                    }
                    break;
            }

            // 大單盤結
            UcRouteDetailsVM.AirRouteLst.Foreach(x => {
                // 航線類型 wType = "AIRTICKET"
                x.wType = BookingType.AIRTICKET.ToString();
                // 關聯訂單 wTypeRid = eBookingAirTicket.RowId
                x.wTypeRid = ActionBookingAirTicketResultData.pBookingAirTicketResult.RowID;
            });
        }

        private async void AddAdditionalExpenseDetails() {
            if (ActionBookingAirTicketResultData?.pBookingAirTicketResult?.wBookingRid > 0) {
                ModelBase _param = new ModelBase() { bData = Utils.SetAdditionalExpensesServiceCounter(UcStrCounterAndAccountVM, UCDebitDateVM, UcTravelPackageVM.wEventCodeRid), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "AdditionalExpenseDetails";
                _param.bRowID = BookingResultData.RowID;
                _param.bMsg = "Air Ticket";
                CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.INSERT, true, false);

                this.IsBusy = true;
                var _rp = await Task.Factory.StartNew(() => LoadAdditionalExpenseData(BookingResultData.RowID));
                this.LoadAdditionalExpenseDataCallback(_rp);
                this.IsBusy = false;
            } else {
                ShowMessage(DialogType.Information, Lang.Msg_SaveBookingValidationMessage);
            }
        }

        private async void AddCashTransfer() {
            if (__setAirTicketResultOldData.wPaymentMethod == PaymentMethod &&
                ActionBookingAirTicketResultData.pBookingResult.RowID > 0 &&
                BookingResultData?.wDebitAgentCodeIn == UcStrCounterAndAccountVM.wDebitAccount &&
                BookingResultData?.wDebitCounterRid == UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>()) {
                GetBookingByCashTransferResult _item = new GetBookingByCashTransferResult() {
                    RowID = ActionBookingAirTicketResultData.pBookingResult.RowID,
                    wDebitAgentCodeIn = ActionBookingAirTicketResultData.pBookingResult.wDebitAgentCodeIn,
                    wDebitCounterRid = UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>()
                };
                ModelBase _param = new ModelBase() { bData = _item, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                CreatePopup(typeof(CashTransferDtlView), "", _param, true, ActionType.UPDATE);

                UcCashTransferVM.BookingRid = ActionBookingAirTicketResultData.pBookingResult.RowID;
                await UcCashTransferVM.LoadData();

                if (UcCashTransferVM?.CashTransferLst_UserControlData?.Count > 0) {
                    ActionBookingAirTicketResultData.pBookingAirTicketResult.wReceiptNo = string.Join(",", UcCashTransferVM.CashTransferLst_UserControlData.Select(obj => obj.wRefNo));
                    IsPaymentMethod_DC = false;
                }

            } else {
                ShowMessage(DialogType.Information, Lang.Msg_SaveBookingValidationMessage);
            }
        }

        private void AddPassengerInfo() {
            if (ActionBookingAirTicketResultData.pBookingResult.RowID < 1) {
                ShowMessage(DialogType.Information, Lang.Msg_SaveBookingValidationMessage);
                return;
            }

            if (string.IsNullOrEmpty(BookingFlightTypeKey)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.msgBookingTypeError));
                return;
            }

            if (PassengerInfoListData == null)
                PassengerInfoListData = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>();

            __editPassInfo = null;
            //Note : This List contains only 2 elements, first, passenger info data,  and second, its copy of original one that can be used to reset data.
            List<UcPassengerInfoModel> _passengerInfoLst = new List<UcPassengerInfoModel>();

            UcPassengerInfoModel _passModel = CreatePassengerInfoDetails(null);
            _passModel.wPassengerSeqNo = PassengerInfoListData.Count + 1;
            _passModel.ReqAgentCodeIn = Convert.ToInt64(UcStrCounterAndAccountVM.wAccountRequested);
            //Actual passenger info data, the first element
            _passengerInfoLst.Add(_passModel);
            //Original passenger info data, the second element
            _passengerInfoLst.Add(_passModel);

            if (!string.IsNullOrEmpty(ActionBookingAirTicketResultData.pBookingResult?.wReqAgentCodeIn)) {
                ModelBase _param = new ModelBase() {
                    bActionType = ActionType.INSERT,
                    bFunctionCd = FunctionCd,
                    bPageActionType = ViewModelCode.UCPASSENGERINFO,
                    bData = _passengerInfoLst,
                    bMsg = BookingType.AIRTICKET.ToString()
                };
                CreatePopup(typeof(UcPassengerInfoView), "", _param, true, ActionType.INSERT);
                if (_param.bPageActionType.Equals(ViewModelCode.UCPASSENGERINFO) && _param.bData != null) {
                    //Get edited data
                    UcPassengerInfoModel _editedPassengerData = null;
                    List<UcPassengerInfoModel> _dataLst = _param.bData as List<UcPassengerInfoModel>;
                    if (_dataLst != null) {
                        _editedPassengerData = _dataLst.FirstOrDefault() ?? new UcPassengerInfoModel();
                    } else {
                        _editedPassengerData = _param.bData as UcPassengerInfoModel;
                    }

                    BindPassengerInfo(_editedPassengerData);
                    //要加番呢條新增既客人航線資料去Load 出來的 __passengerRouteList, 用來一陣 save 的時候放入去的
                    //////List<GetAirTicketRouteLstResult> _tmpRouteLst = new List<GetAirTicketRouteLstResult>();
                    //////int _i = -1;
                    //////foreach (var _routeItem in ((UcPassengerInfoModel)_param.bData).AirTicketRoutesResultList) {
                    //////    GetAirTicketRouteLstResult _rec = new GetAirTicketRouteLstResult();
                    //////    RollsMary.Share.Utils.CopyClassProperties(_routeItem, ref _rec);
                    //////    _rec.RowID = _i;
                    //////    _rec.wType = BookingType.PASSENGER.ToString();
                    //////    _rec.wFlightType = ActionBookingAirTicketResultData.pBookingAirTicketResult.wFlightType;
                    //////    _rec.wUpdDt = RollsMary.Share.Utils.Now;
                    //////    _tmpRouteLst.Add(_rec);
                    //////    _i = _i - 1;
                    //////}
                    //////__passengerRouteList.AddRange(_tmpRouteLst);
                }
            } else {
                ShowMessage(DialogType.Information, Lang.Msg_SaveBookingValidationMessage);
                return;
            }
        }

        private void AddVoucher() {
            if (ActionBookingAirTicketResultData.pBookingResult.RowID > 0) {
                ModelBase _param = new ModelBase() { bData = Utils.GeTempUsedVoucherNo(VoucherLstData, UcAdditionalExpensesLstVM), bFunctionCd = ViewModelCode.VOUCHERLST };
                CreatePopup(typeof(eVoucherLstView), "", _param, true);
            } else {
                ShowMessage(DialogType.Information, Lang.Msg_SaveBookingValidationMessage);
                return;
            }
        }

        private void AddVoucherLstData(ModelBase pRtn) {
            List<GetVoucherResult> result = pRtn.bData as List<GetVoucherResult>;

            if (VoucherLstData == null)
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();

            if (result?.Count > 0) {
                SeteVoucherResult rt;
                foreach (var item in result) {
                    rt = new SeteVoucherResult() {
                        wVoucherRid = item.RowID,
                        wVoucherNo = item.wVoucherRefNo.ToString(),
                        wVoucherType = item.wVoucherType,
                        wAmount = item.wVoucherValue,
                        wServiceCounterName = item.wCounterCName,
                        wServiceCounterRid = item.wCounterRID,
                        wLineGrp = item.wCorporateCName ?? string.Empty,
                        wCurrCode = item.wVoucherCurrCode,
                        wRemark = item.wRemark,
                        wTicketType = "AIRTICKET",
                        wSeqNo = 1,
                        wStatus = "I",
                        wCrtDt = RollsMary.Share.Utils.Now,
                        wCrtBy = base.UpdateUserRid ?? 0,
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wUpdDt = RollsMary.Share.Utils.Now
                    };

                    if (BookingAirTicketResultData?.wBookingRid > 0) {
                        rt.wBookingRid = BookingAirTicketResultData.wBookingRid;
                    } else {
                        rt.wBookingRid = ActionBookingAirTicketResultData.pBookingResult.RowID;
                    }

                    if (!VoucherLstData.Any(obj => obj.wVoucherRid == item.RowID))
                        VoucherLstData.Add(rt);
                }
            }
        }

        private void BindPassengerInfo(UcPassengerInfoModel pPassengerInfoModelData) {
            if (__setPassengerTravelDocList == null)
                __setPassengerTravelDocList = new List<SetPassengerTravelDocResult>();

            if (__editPassInfo != null) {
                var _item = PassengerInfoListData?.FirstOrDefault(obj => obj.RowID == __editPassInfo.RowID);
                if (_item != null)
                    PassengerInfoListData.Remove(_item);

                __editPassInfo = null;
            }

            if (pPassengerInfoModelData != null) {
                PassengerInfoData = new GetPassengerDetailsByBookingId_BookingResult();
                PassengerInfoData = pPassengerInfoModelData.GetPassengerDetailsResult;
                if (PassengerInfoData.wCrtDt == DateTime.MinValue) {
                    PassengerInfoData.wCrtDt = RollsMary.Share.Utils.Now;
                    PassengerInfoData.wCrtBy = LoginInfo.wUserRid.GetValueOrDefault();
                }
                PassengerInfoData.wBookingRid = ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingRid;
                PassengerInfoData.wRefNo = ActionBookingAirTicketResultData.pBookingResult.wRefNo;

                CheckPassengerRouteChanges(pPassengerInfoModelData.AirTicketRoutesResultList, PassengerInfoData.wPassengerSeqNo.GetValueOrDefault(0));

                // add route details
                if (__airportList != null && __airportList.Count > 0) {
                    List<GetAirTicketRouteLstResult> _passRoutes = __passengerRouteList.FindAll(x => x.wTypeRid == PassengerInfoData.wPassengerSeqNo);
                    if (_passRoutes != null && _passRoutes.Count > 0) {
                        GetAirTicketRouteLstResult _departureRoute = _passRoutes.Find(y => y.wLine == 1);
                        GetAirportListForBookingResult _departure = __airportList.Find(x => x.RowID == _departureRoute.wDepartureAirportRid);
                        if (_departure != null) {
                            PassengerInfoData.wDepartureAirport = _departure.wCode + ", " + (LoginInfo.wUsrSysLang.ToLower().Equals("zh-tw") ? _departure.wCName : _departure.wEName) + ", " + _departure.wCity;
                            Option _class = TravelClassLst.Where(x => x.Key == _departureRoute.wClassCd).FirstOrDefault();
                            if (_class != null)
                                PassengerInfoData.wAirportTravelClass = _class.Title;
                        }
                        // last arrival / first return details
                        int _minReturnWline = _passRoutes.Where(y => y.wIsReturn == 'Y').Select(x => x.wLine).DefaultIfEmpty(0).Min();
                        int _maxArrivalWline = _passRoutes.Where(y => y.wIsReturn == 'N').Select(x => x.wLine).DefaultIfEmpty(0).Max();
                        int _wLine = _minReturnWline != 0 ? _minReturnWline : _maxArrivalWline;

                        //Airport
                        long __arrivalRid = _passRoutes.Where(y => y.wLine == _wLine).Select(y => y.wArrivalAirportRid).FirstOrDefault();
                        GetAirportListForBookingResult _arrival = __airportList.Find(x => x.RowID == __arrivalRid);
                        if (_arrival != null)
                            PassengerInfoData.wArrivalAirport = _arrival.wCode + ", " + (LoginInfo.wUsrSysLang.ToLower().Equals("zh-tw") ? _arrival.wCName : _arrival.wEName) + ", " + _arrival.wCity;

                        //Date
                        GetAirTicketRouteLstResult _returnArrival = _passRoutes.Find(y => y.wLine == _wLine);
                        if (_returnArrival != null)
                            PassengerInfoData.wReturnDepartureTime = _returnArrival.wTakeOffDt;
                    } else {
                        UcAirTicketRouteModel _departureRoute = UcRouteDetailsVM.AirRouteLst.ToList().Find(y => y.wLine == 1);
                        long _departureRid = _departureRoute.wDepartureAirportRid;
                        GetAirportListForBookingResult _departure = __airportList.Find(x => x.RowID == _departureRid);
                        if (_departure != null) {
                            PassengerInfoData.wDepartureAirport = _departure.wCode + ", " + _departure.wCName + ", " + _departure.wCity;
                            Option _class = TravelClassLst.Where(x => x.Key == _departureRoute.wClassCd).FirstOrDefault();
                            if (_class != null)
                                PassengerInfoData.wAirportTravelClass = _class.Title;
                        }
                        // last arrival / first return details
                        int _minReturnWline = UcRouteDetailsVM.AirRouteLst.Where(y => y.wIsReturn == 'Y').Select(x => x.wLine).DefaultIfEmpty(0).Min();
                        int _maxArrivalWline = UcRouteDetailsVM.AirRouteLst.Where(y => y.wIsReturn == 'N').Select(x => x.wLine).DefaultIfEmpty(0).Max();
                        int _wLine = _minReturnWline != 0 ? _minReturnWline : _maxArrivalWline;

                        //Airport
                        long __arrivalRid = UcRouteDetailsVM.AirRouteLst.Where(y => y.wLine == _wLine).Select(q => q.wArrivalAirportRid).FirstOrDefault();
                        GetAirportListForBookingResult _arrival = __airportList.Find(x => x.RowID == __arrivalRid);
                        if (_arrival != null)
                            PassengerInfoData.wArrivalAirport = _arrival.wCode + ", " + (LoginInfo.wUsrSysLang.ToLower().Equals("zh-tw") ? _arrival.wCName : _arrival.wEName) + ", " + _arrival.wCity;

                        //Date
                        UcAirTicketRouteModel _returnArrival = UcRouteDetailsVM.AirRouteLst.ToList().Find(y => y.wLine == _wLine);
                        if (_returnArrival != null)
                            PassengerInfoData.wReturnDepartureTime = _returnArrival.wTakeOffDt;
                    }

                    PassengerInfoListData.Add(PassengerInfoData);

                    __isPassengerInfoCO = PassengerInfoListData.Any(q => q.wPassengerBookingStatus == "CO" && EditedPassInfoLst.Contains(q.RowID));
                    __isPassengerInfoRF = PassengerInfoListData.Any(q => q.wPassengerBookingStatus == "RF" && EditedPassInfoLst.Contains(q.RowID));
                    // __isPassengerInfoWT = PassengerInfoListData.Any(q => q.wPassengerBookingStatus == "WT" && EditedPassInfoLst.Contains(q.RowID));

                    //Note : OriginalPassengerInfoListData is used to revert change when edit passenger info data again
                    if (!OriginalPassengerInfoListData?.Any(obj => obj.RowID == PassengerInfoData.RowID) ?? false)
                        OriginalPassengerInfoListData.Add(PassengerInfoData);

                    if (__setPassengerTravelDocList != null && __setPassengerTravelDocList.Count > 0) {
                        __setPassengerTravelDocList.RemoveAll(x => x.wPassengerDetailsRid == PassengerInfoData.wPassengerSeqNo);
                        __setPassengerTravelDocList.RemoveAll(x => x.wPassengerDetailsRid == PassengerInfoData.RowID);
                    } else
                        __setPassengerTravelDocList = new List<BookingService.SetPassengerTravelDocResult>();
                    if (pPassengerInfoModelData.SetPassengerTravelDocResult != null && pPassengerInfoModelData.SetPassengerTravelDocResult.Count > 0)
                        __setPassengerTravelDocList.AddRange(pPassengerInfoModelData.SetPassengerTravelDocResult);

                    CalculateTotalAmount();
                    UpdateBookingByPassengerActions();
                }
            }
        }

        private void BookingAirTicketSetDefault() {
            if (ActionBookingAirTicketResultData.pBookingAirTicketResult.wTravelAgencyRid < 1)
                ActionBookingAirTicketResultData.pBookingAirTicketResult.wTravelAgencyRid = -1;
            if (string.IsNullOrEmpty(ActionBookingAirTicketResultData.pBookingAirTicketResult.wOrderNo))
                ActionBookingAirTicketResultData.pBookingAirTicketResult.wOrderNo = string.Empty;
            if (string.IsNullOrEmpty(ActionBookingAirTicketResultData.pBookingAirTicketResult.wCurrCode))
                ActionBookingAirTicketResultData.pBookingAirTicketResult.wCurrCode = string.Empty;
            if (string.IsNullOrEmpty(ActionBookingAirTicketResultData.pBookingAirTicketResult.wRemark))
                ActionBookingAirTicketResultData.pBookingAirTicketResult.wRemark = string.Empty;
        }

        private void CalculateExpAmt() {
            switch (PaymentMethod) {
                case "DA": //Debit in account
                case "GC": //Gifts from company
                case "ST-CASH": //Sun Travel-Cash
                case "ST-AP": //Sun Travel-Alipay
                case "ST-BT": //Sun Travel-Bank Transfer
                case "ST-CC": //Sun Travel-Credit Card
                    ActionBookingAirTicketResultData.pBookingAirTicketResult.wExpAmt = TotalAmount;
                    break;

                default:
                    ActionBookingAirTicketResultData.pBookingAirTicketResult.wExpAmt = 0;
                    break;
            }
        }

        private void CalculateTotalAmount() {
            if (PassengerInfoListData != null) {
                //只包含状态：处理中（P）、完成（C）、取消（CL）、退款（RF）、改票(CO)、待飛(WT)，不包含删除（DL）
                var passengerLst = PassengerInfoListData.Where(x => x.wStatus == "A" && new string[] { "C", "CL", "CO", "P", "RF", "WT" }.Contains(x.wPassengerBookingStatus));
                TotalAmount = passengerLst.Sum(x => x.wAmount.GetValueOrDefault(0));
                TotalCost = passengerLst.Sum(x => x.wCost);
                ActionBookingAirTicketResultData.pBookingAirTicketResult.wQuantity = passengerLst.Count();
            }
        }

        private void CheckPassengerRouteChanges(List<GetAirTicketRouteLstResult> prouteList, int pseqNo) {
            __isPassengerInfoWT = false;
            if (__passengerRouteList == null)
                __passengerRouteList = new List<GetAirTicketRouteLstResult>();

            // 乘客有自己的航線
            //bool _isChanged = false;
            if (prouteList != null) {
                /*
                if (__passengerRouteList.FindAll(x => x.wTypeRid == pseqNo).Count > 0) {
                    _isChanged = true;
                    __passengerRouteList.RemoveAll(x => x.wTypeRid == pseqNo);
                } else if (prouteList.Count != UcRouteDetailsVM.AirRouteLst.Count) {
                    _isChanged = true;
                    __passengerRouteList.RemoveAll(x => x.wTypeRid == pseqNo);
                } else {
                    foreach (UcAirTicketRouteModel item in UcRouteDetailsVM.AirRouteLst) {
                        GetAirTicketRouteLstResult airTicketRoute = prouteList.Find(x => x.wLine == item.wLine);
                        if (airTicketRoute != null) {
                            if (airTicketRoute.wAirline != item.wAirline) {
                                _isChanged = true;
                                break;
                            } else if (airTicketRoute.wArrivalAirportRid != item.wArrivalAirportRid) {
                                _isChanged = true;
                                break;
                            } else if (airTicketRoute.wArrivalDt != item.wArrivalDt) {
                                _isChanged = true;
                                break;
                            } else if (airTicketRoute.wClassCd != item.wClassCd) {
                                _isChanged = true;
                                break;
                            } else if (airTicketRoute.wDepartFlightNo != item.wDepartFlightNo) {
                                _isChanged = true;
                                break;
                            } else if (airTicketRoute.wDepartureAirportRid != item.wDepartureAirportRid) {
                                _isChanged = true;
                                break;
                            } else if (airTicketRoute.wDepartureTerminal != item.wDepartureTerminal) {
                                _isChanged = true;
                                break;
                            } else if (airTicketRoute.wArrivalTerminal != item.wArrivalTerminal) {
                                _isChanged = true;
                                break;
                            } else if (airTicketRoute.wFlightType != item.wFlightType) {
                                _isChanged = true;
                                break;
                            } else if (airTicketRoute.wIsReturn != item.wIsReturn) {
                                _isChanged = true;
                                break;
                            } else if (airTicketRoute.wPNRNo != item.wPNRNo) {
                                _isChanged = true;
                                break;
                            } else if ((airTicketRoute.wTakeOffDt > DateTime.MinValue || item.wTakeOffDt > DateTime.MinValue) && airTicketRoute.wTakeOffDt != item.wTakeOffDt) {
                                _isChanged = true;
                                break;
                            } else if ((airTicketRoute.wArrivalDt > DateTime.MinValue || item.wArrivalDt > DateTime.MinValue) && airTicketRoute.wArrivalDt != item.wArrivalDt) {
                                _isChanged = true;
                                break;
                            } else if (airTicketRoute.wIsWaiting != item.wIsWaiting) {
                                __isPassengerInfoWT = true;
                                _isChanged = true;
                                break;
                            } else if ((airTicketRoute.wExpiryDt > DateTime.MinValue || item.wTakeOffDt > DateTime.MinValue) && airTicketRoute.wExpiryDt != item.wExpiryDt) {
                                _isChanged = true;
                                break;
                            }
                        }
                    }
                }

                if (_isChanged) {
                    __passengerRouteList.RemoveAll(item => item.wTypeRid == pseqNo && item.wType == BookingType.PASSENGER.ToString());
                    prouteList.ForEach(x => { x.wType = BookingType.PASSENGER.ToString(); x.wTypeRid = pseqNo; }); // Asign wType As Passenger
                    __passengerRouteList.AddRange(prouteList);
                }
                */
                // 刪除舊客戶航線，然後添加新的客戶航線
                __passengerRouteList.RemoveAll(item => item.wTypeRid == pseqNo && item.wType == BookingType.PASSENGER.ToString());
                prouteList.ForEach(x => { x.wType = BookingType.PASSENGER.ToString(); x.wTypeRid = pseqNo; }); // Asign wType As Passenger
                __passengerRouteList.AddRange(prouteList);

                // __isPassengerInfoWT = true 说明已经在前面check过wIsWaiting
                if (!__isPassengerInfoWT)
                    foreach (var item in __passengerRouteList) {
                        GetAirTicketRouteLstResult airTicketRoute = __originalPassengerRouteList?.FirstOrDefault(x => x.RowID == item.RowID);
                        if (airTicketRoute != null && airTicketRoute.wIsWaiting != item.wIsWaiting) {
                            __isPassengerInfoWT = true;
                            break;
                        }
                    }
            }
        }

        private bool CompareAirRouteLstChanges() {
            if (UcRouteDetailsVM.AirRouteLst == null && __oldAirRouteLst != null && __oldAirRouteLst.Count > 0)
                return true;
            if (__oldAirRouteLst == null && UcRouteDetailsVM.AirRouteLst != null && UcRouteDetailsVM.AirRouteLst.Count > 0)
                return true;
            if (UcRouteDetailsVM.AirRouteLst != null && __oldAirRouteLst != null) {
                if (UcRouteDetailsVM.AirRouteLst.Count != __oldAirRouteLst.Count) {
                    return true;
                } else {
                    for (int i = 0; i < __oldAirRouteLst.Count(); i++) {
                        if (__oldAirRouteLst[i].SelectedAirline != UcRouteDetailsVM.AirRouteLst[i].SelectedAirline ||
                            __oldAirRouteLst[i].SelectedArrivalAirport != UcRouteDetailsVM.AirRouteLst[i].SelectedArrivalAirport ||
                            __oldAirRouteLst[i].SelectedDepartureAirport != UcRouteDetailsVM.AirRouteLst[i].SelectedDepartureAirport ||
                            __oldAirRouteLst[i].wAirline != UcRouteDetailsVM.AirRouteLst[i].wAirline ||
                            __oldAirRouteLst[i].wArrivalAirportRid != UcRouteDetailsVM.AirRouteLst[i].wArrivalAirportRid ||
                            __oldAirRouteLst[i].wArrivalDt != UcRouteDetailsVM.AirRouteLst[i].wArrivalDt ||
                            __oldAirRouteLst[i].wArrivalTerminal != UcRouteDetailsVM.AirRouteLst[i].wArrivalTerminal ||
                            __oldAirRouteLst[i].wClassCd != UcRouteDetailsVM.AirRouteLst[i].wClassCd ||
                            __oldAirRouteLst[i].wDepartFlightNo != UcRouteDetailsVM.AirRouteLst[i].wDepartFlightNo ||
                            __oldAirRouteLst[i].wDepartureAirportRid != UcRouteDetailsVM.AirRouteLst[i].wDepartureAirportRid ||
                            __oldAirRouteLst[i].wDepartureTerminal != UcRouteDetailsVM.AirRouteLst[i].wDepartureTerminal ||
                            __oldAirRouteLst[i].wFlightType != UcRouteDetailsVM.AirRouteLst[i].wFlightType ||
                            __oldAirRouteLst[i].wIsReturn != UcRouteDetailsVM.AirRouteLst[i].wIsReturn ||
                            __oldAirRouteLst[i].wLine != UcRouteDetailsVM.AirRouteLst[i].wLine ||
                            __oldAirRouteLst[i].wPNRNo != UcRouteDetailsVM.AirRouteLst[i].wPNRNo ||
                            __oldAirRouteLst[i].wTakeOffDt != UcRouteDetailsVM.AirRouteLst[i].wTakeOffDt ||
                            __oldAirRouteLst[i].wType != UcRouteDetailsVM.AirRouteLst[i].wType)
                            return true;
                    }
                }
            }
            return false;
        }

        private bool CompareAirTicketBookingChanges() {
            //if (__setAirTicketResultOldData.wFlightType != Convert.ToString((BookingFlightType)BookingFlightTypeId))
            if (__setAirTicketResultOldData.wFlightType != BookingFlightTypeKey)
                return true;
            else if ((__setAirTicketResultOldData.wTravelAgencyRid == 0 ? -1 : __setAirTicketResultOldData.wTravelAgencyRid) != ActionBookingAirTicketResultData.pBookingAirTicketResult.wTravelAgencyRid)
                return true;
            else if (__setAirTicketResultOldData.wOrderNo != ActionBookingAirTicketResultData.pBookingAirTicketResult.wOrderNo)
                return true;
            else if (__setAirTicketResultOldData.wIsRefund != ActionBookingAirTicketResultData.pBookingAirTicketResult.wIsRefund)
                return true;
            else if (__setAirTicketResultOldData.wChangeTicket != ActionBookingAirTicketResultData.pBookingAirTicketResult.wChangeTicket)
                return true;
            else if (__setAirTicketResultOldData.wQuantity != ActionBookingAirTicketResultData.pBookingAirTicketResult.wQuantity)
                return true;
            else if (__setAirTicketResultOldData.wPaymentMethod != PaymentMethod)
                return true;
            else if (__setAirTicketResultOldData.wExpAmt != ActionBookingAirTicketResultData.pBookingAirTicketResult.wExpAmt)
                return true;
            else if (__setAirTicketResultOldData.wReceiptNo != ActionBookingAirTicketResultData.pBookingAirTicketResult.wReceiptNo)
                return true;
            else if (__setAirTicketResultOldData.wTotalAmt != TotalAmount)
                return true;
            else if (__setAirTicketResultOldData.wTotalCost != TotalCost)
                return true;
            else if (__setAirTicketResultOldData.wCurrCode != ActionBookingAirTicketResultData.pBookingAirTicketResult.wCurrCode)
                return true;
            else if (__setAirTicketResultOldData.wAdditionalExp != ActionBookingAirTicketResultData.pBookingAirTicketResult.wAdditionalExp)
                return true;
            else if (__setAirTicketResultOldData.wRemark != ActionBookingAirTicketResultData.pBookingAirTicketResult.wRemark)
                return true;
            else if (__setAirTicketResultOldData.wBookingStatus != ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus)
                return true;

            return false;
        }

        private bool CompareBookingChanges() {
            long _travelPckRid = (string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) || !UcTravelPackageVM.IsUseTravelPackage) ? -1 : Convert.ToInt64(UcTravelPackageVM.wTravePkgRid);
            if (__setBookingResultOldData.wTravePkgRid != _travelPckRid)
                return true;
            else if (!string.IsNullOrWhiteSpace(__setBookingResultOldData.wCancelReasonCd) && !string.IsNullOrWhiteSpace(UCDebitDateVM.wCancelReason) && __setBookingResultOldData.wCancelReasonCd != UCDebitDateVM.wCancelReason)
                return true;
            else if (!string.IsNullOrWhiteSpace(UCDebitDateVM.wOtherReason) && string.IsNullOrWhiteSpace(__setBookingResultOldData.wOtherReason) && __setBookingResultOldData.wOtherReason != UCDebitDateVM.wOtherReason)
                return true;

            return false;
        }

        private bool ComparePassengerInfoDataChanges() {
            if (PassengerInfoListData != null && PassengerInfoListData.Count() > 0 && __oldPassengerInfoListData == null)
                return true;
            if (__oldPassengerInfoListData != null && __oldPassengerInfoListData.Count() > 0) {
                if (PassengerInfoListData.Count() != __oldPassengerInfoListData.Count())
                    return true;
                else {
                    for (int i = 0; i < PassengerInfoListData.Count(); i++) {
                        if (__oldPassengerInfoListData[i].wCasinoCardRid != PassengerInfoListData[i].wCasinoCardRid ||
                            __oldPassengerInfoListData[i].wPersonRid != PassengerInfoListData[i].wPersonRid ||
                            __oldPassengerInfoListData[i].wRemark != PassengerInfoListData[i].wRemark ||
                            __oldPassengerInfoListData[i].wRequesterAcc != PassengerInfoListData[i].wRequesterAcc ||
                            __oldPassengerInfoListData[i].wApplicationType != PassengerInfoListData[i].wApplicationType ||
                            __oldPassengerInfoListData[i].wApplicationStatus != PassengerInfoListData[i].wApplicationStatus ||
                            __oldPassengerInfoListData[i].wAmount != PassengerInfoListData[i].wAmount ||
                            __oldPassengerInfoListData[i].wCost != PassengerInfoListData[i].wCost ||
                            __oldPassengerInfoListData[i].wIsValidDateLessThanSixMnth != PassengerInfoListData[i].wIsValidDateLessThanSixMnth ||
                            __oldPassengerInfoListData[i].wRefRid != PassengerInfoListData[i].wRefRid ||
                            __oldPassengerInfoListData[i].wCancelDebitDt != PassengerInfoListData[i].wCancelDebitDt ||
                            __oldPassengerInfoListData[i].wCancelDt != PassengerInfoListData[i].wCancelDt ||
                            __oldPassengerInfoListData[i].wCancelReasonCd != PassengerInfoListData[i].wCancelReasonCd ||
                            __oldPassengerInfoListData[i].wOtherReason != PassengerInfoListData[i].wOtherReason ||
                            __oldPassengerInfoListData[i].wStatus != PassengerInfoListData[i].wStatus ||
                            __oldPassengerInfoListData[i].wPassengerBookingStatus != PassengerInfoListData[i].wPassengerBookingStatus)
                            return true;
                    }
                }
            }

            return false;
        }

        private bool CompareTicketCollectionChanges() {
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

        private bool CompareVoucherChanges() {
            // Voucher check
            if (VoucherLstData != null && __oldVoucherLstData != null && __oldVoucherLstData.Count != VoucherLstData.Count)
                return true;
            else {
                if (RemoveVoucherLstData?.Count > 0)
                    return true;
            }
            return false;
        }

        private void CopyOrderData(Object pRecord) {
            SetBookingDetailObject();
            SetBookingAirDatailObject();
            SetTicketCollectionDetailObject();
            ActionBookingAirTicketResultDataCopy = ActionBookingAirTicketResultData;
            base.Run_CloseCommand();
            ModelBase _param = new ModelBase() { bData = ActionBookingAirTicketResultDataCopy, bActionType = ActionType.COPY, bFunctionCd = ViewModelCode.BOOKINGAIRTICKETDTL, bRowID = ParamIn.bRowID };
            CreatePopup(typeof(BookingAirTicketDtlView), string.Empty, _param, true, _param.bActionType);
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

        private UcPassengerInfoModel CreatePassengerInfoDetails(GetPassengerDetailsByBookingId_BookingResult _result, bool pIsReload = false) {
            UcPassengerInfoModel _ucPassengerInfoModel = new UcPassengerInfoModel();
            _ucPassengerInfoModel.ReqAgentCode = UcStrCounterAndAccountVM.wAccountRequested;
            _ucPassengerInfoModel.UcAirTicketRouteModelList = new List<UcAirTicketRouteModel>();
            _ucPassengerInfoModel.BookingType = BookingType.AIRTICKET;
            _ucPassengerInfoModel.BookingFlightTypeName = BookingFlightTypeList.FirstOrDefault(x => x.Key == BookingFlightTypeKey)?.Title;
            //_ucPassengerInfoModel.ReqAgentCodeIn = Convert.ToInt64(UcStrCounterAndAccountVM.wAccountRequested);
            _ucPassengerInfoModel.Currency = CurrencyLst.FirstOrDefault(x => x.Key == ActionBookingAirTicketResultData.pBookingAirTicketResult.wCurrCode)?.Title;

            List<UcAirTicketRouteModel> _airTicketRouteModelList = new List<UcAirTicketRouteModel>();
            if (_result != null) {
                _ucPassengerInfoModel.ReqAgentCodeIn = _result.wRequesterAcc;
                _ucPassengerInfoModel.BookingClientStatus = _result.wPassengerBookingStatus;
                _ucPassengerInfoModel.BookingRefNo = Utils.GetPassengerRefNo(ActionBookingAirTicketResultData.pBookingResult.wRefNo, _result.wPassengerSeqNo);

                //Opend Passenger Info Page from booking page to update data
                _ucPassengerInfoModel.GetPassengerDetailsResult = (GetPassengerDetailsByBookingId_BookingResult)RollsMary.Share.Utils.CloneObject(_result);
                _ucPassengerInfoModel.wPassengerSeqNo = _result.wPassengerSeqNo.GetValueOrDefault(0);
                if (__setPassengerTravelDocList?.Count > 0) {
                    _ucPassengerInfoModel.SetPassengerTravelDocResult = __setPassengerTravelDocList.FindAll(x => x.wPassengerDetailsRid == _result.wPassengerSeqNo || x.wPassengerDetailsRid == _result.RowID);
                }

                // Note : If reload, original data will be assigned instead of edited data
                List<GetAirTicketRouteLstResult> _tmpPassengerRouteLst = pIsReload ? __originalPassengerRouteList : __passengerRouteList;

                if (_tmpPassengerRouteLst?.Count > 0) {
                    var _list = _tmpPassengerRouteLst.FindAll(x => x.wTypeRid == _result.wPassengerSeqNo.GetValueOrDefault(-1));
                    if (_list.Count > 0) {
                        if (__originalBookingStatus == "P") {
                            _airTicketRouteModelList.AddRange(LoadOriginalRoutes());
                            foreach (var item in _airTicketRouteModelList) {
                                foreach (var old in _list) {
                                    if (item.wLine == old.wLine) {
                                        item.RowID = old.RowID;
                                        item.wClassCd = old.wClassCd;
                                    } else {
                                        item.RowID = -item.RowID;
                                    }
                                }
                            }
                        } else {
                            _airTicketRouteModelList.AddRange(CreateRouteList(_list));
                        }

                    } else {
                        _airTicketRouteModelList.AddRange(LoadOriginalRoutes());
                        _airTicketRouteModelList.ForEach(x => x.RowID = -x.RowID);
                    }
                } else {
                    _airTicketRouteModelList.AddRange(LoadOriginalRoutes());
                    _airTicketRouteModelList.ForEach(x => x.RowID = -x.RowID);
                }
            } else {
                // We need to remove all Row Ids before save which are having value < 0 and reest it to 0.
                _ucPassengerInfoModel.ReqAgentCodeIn = Convert.ToInt64(UcStrCounterAndAccountVM.wAccountRequested);
                _ucPassengerInfoModel.GetPassengerDetailsResult = new GetPassengerDetailsByBookingId_BookingResult() { wCrtDt = RollsMary.Share.Utils.Now, wStatus = "A", wCrtBy = base.UpdateUserRid ?? 0 };
                _ucPassengerInfoModel.BookingClientStatus = string.Empty;
                _ucPassengerInfoModel.GetPassengerDetailsResult.RowID = PassengerInfoListData?.Count > 0 ? -(PassengerInfoListData.Count + 2) : 0;

                _ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerSeqNo = PassengerInfoListData.Count + 1;
                _ucPassengerInfoModel.BookingRefNo = string.Format("{0}-{1}", ActionBookingAirTicketResultData.pBookingResult.wRefNo, _ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerSeqNo.ToString().PadLeft(3, '0'));
                _airTicketRouteModelList.AddRange(LoadOriginalRoutes());
                _airTicketRouteModelList.ForEach(item => { item.RowID = -item.RowID; item.wExpiryDt = (DateTime)ExpiryDate; item.wIsWaiting = 'N'; });//待飛到期日需要default 為大單的到期日
            }

            _ucPassengerInfoModel.UcAirTicketRouteModelList.AddRange(_airTicketRouteModelList);
            _ucPassengerInfoModel.wDebitDt = UCDebitDateVM.wDebitDate;
            _ucPassengerInfoModel.wExpDt = UCDebitDateVM.wExpenseDateTime;
            _ucPassengerInfoModel.BookingRid = ActionBookingAirTicketResultData.pBookingResult.RowID;
            _ucPassengerInfoModel.BookingStatus = ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus;
            if (_result == null)
                _ucPassengerInfoModel.GetPassengerDetailsResult.wExpiryDt = ParamIn.bActionType == ActionType.UPDATE ? _ucPassengerInfoModel.GetPassengerDetailsResult.wExpiryDt : ExpiryDate.GetValueOrDefault();

            if (PassengerInfoListData?.Count(item => item.RowID != _ucPassengerInfoModel.GetPassengerDetailsResult.RowID) > 0) {
                _ucPassengerInfoModel.ClientAirTicketNoList = PassengerInfoListData.Where(item => item.RowID != _ucPassengerInfoModel.GetPassengerDetailsResult.RowID).Select(item => item.wClientTicketNo).ToList();
            }

            return _ucPassengerInfoModel;
        }

        private ObservableCollection<UcAirTicketRouteModel> CreateRouteList(IEnumerable<GetAirTicketRouteLstResult> plist) {
            if (plist != null) {
                var _rtnLst = new List<UcAirTicketRouteModel>();

                foreach (var route in plist) {
                    var _item = new UcAirTicketRouteModel();
                    RollsMary.Share.Utils.CopyClassProperties(route, ref _item);
                    _item.RowID = route.RowID;
                    _item.SelectedAirline = __airLineList.FirstOrDefault(q => q.Key == route.wAirline);
                    _item.SelectedDepartureAirport = __airportOptionsLst.FirstOrDefault(x => x.Key == route.wDepartureAirportRid.ToString());
                    _item.SelectedArrivalAirport = __airportOptionsLst.FirstOrDefault(x => x.Key == route.wArrivalAirportRid.ToString());
                    _item.IsEnableReturnBtn = route.wLine > 1 ? true : false;
                    if (!string.IsNullOrEmpty(route.wArrivalDateTime))
                        _item.wArrivalDt = Convert.ToDateTime(route.wArrivalDateTime);
                    if (!string.IsNullOrEmpty(route.wTakeOffDateTime))
                        _item.wTakeOffDt = Convert.ToDateTime(route.wTakeOffDateTime);

                    _rtnLst.Add(_item);
                }

                return new ObservableCollection<UcAirTicketRouteModel>(_rtnLst);
            } else {
                return null;
            }
        }

        private void DeleteAdditonalExpenseDetails(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "ADDITIONALEXPENSESLST");
            }
        }

        private void DeleteAdditonalExpenses(object pRecord) {
            AdditionalExpensesResult result = pRecord as AdditionalExpensesResult;
            var additionalExpenseList = ActionBookingAirTicketResultData.pAdditionalExpensesResult.ToList();
            additionalExpenseList.Remove(result);
            ActionBookingAirTicketResultData.pAdditionalExpensesResult = additionalExpenseList.ToArray();
        }

        private void DeletePassengerInfo(object pRecord) {
            GetPassengerDetailsByBookingId_BookingResult _passengerDetailsByBookingIdResult = pRecord as GetPassengerDetailsByBookingId_BookingResult;
            //PassengerInfoListData.Remove(_passengerDetailsByBookingIdResult);
            int infoIndex = PassengerInfoListData.IndexOf(_passengerDetailsByBookingIdResult);
            if (infoIndex > -1) {
                PassengerInfoListData[infoIndex].wPassengerBookingStatus = "DL";
                PassengerInfoListData[infoIndex].wStatus = "T";
            }

            if (__passengerRouteList != null && __passengerRouteList.Count > 0) {
                __passengerRouteList.FindAll(x => x.wTypeRid == _passengerDetailsByBookingIdResult.RowID && x.wType == BookingType.PASSENGER.ToString()).ForEach(y => y.wStatus = 'T');
                __passengerRouteList.FindAll(x => x.wTypeRid == _passengerDetailsByBookingIdResult.wPassengerSeqNo && x.wType == BookingType.PASSENGER.ToString()).ForEach(y => y.wStatus = 'T');
                __originalPassengerRouteList.FindAll(x => x.wTypeRid == _passengerDetailsByBookingIdResult.RowID && x.wType == BookingType.PASSENGER.ToString()).ForEach(y => y.wStatus = 'T');
                __originalPassengerRouteList.FindAll(x => x.wTypeRid == _passengerDetailsByBookingIdResult.wPassengerSeqNo && x.wType == BookingType.PASSENGER.ToString()).ForEach(y => y.wStatus = 'T');
            }
            if (__setPassengerTravelDocList != null && __setPassengerTravelDocList.Count > 0) {
                __setPassengerTravelDocList.Remove(__setPassengerTravelDocList.FirstOrDefault(r => r.wSeqNo == _passengerDetailsByBookingIdResult.wPassengerSeqNo));
            }
            CalculateTotalAmount();
            UpdateBookingByPassengerActions();
        }

        private async void EditAdditonalExpenseDetails(object pRecord) {
            AdditionalExpensesDetails result = pRecord as AdditionalExpensesDetails;

            ModelBase _param = new ModelBase() { bData = new GetAdditionalExpenseResult(), bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bPageActionType = "AdditionalExpenseDetails";
            _param.bRowID = result.wBookingRefRid;
            _param.bMsg = "Air Ticket";
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.UPDATE, true, false);
            this.IsBusy = true;
            var _rp = await Task.Factory.StartNew(() => LoadAdditionalExpenseData(BookingResultData.RowID));
            this.LoadAdditionalExpenseDataCallback(_rp);
            this.IsBusy = false;
        }

        private async void EditCashTransfer(object pRecord) {
            GetCashTransferLst_UserControlResult _rec = pRecord as GetCashTransferLst_UserControlResult;
            ModelBase _param = new ModelBase() { bRowID = _rec.RowID, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            CreatePopup(typeof(CashTransferDtlView), "", _param, true, ActionType.UPDATE);
            UcCashTransferVM.BookingRid = BookingResultData.RowID;
            await UcCashTransferVM.LoadData();
        }

        private void EditPassengerInfo(object pRecord) {
            UcPassengerInfoModel _orgData = new UcPassengerInfoModel();
            GetPassengerDetailsByBookingId_BookingResult _orgDtlData = new GetPassengerDetailsByBookingId_BookingResult();
            List<UcAirTicketRouteModel> _orgAirTicketRouteData = new List<UcAirTicketRouteModel>();
            long _rowIDSMS = (pRecord as GetPassengerDetailsByBookingId_BookingResult).RowID;

            if (string.IsNullOrEmpty(BookingFlightTypeKey)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.msgBookingTypeError));
                return;
            }

            ModelBase _param = new ModelBase() { bData = null, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            //Note : This List contains only 2 elements, first, passenger info data,  and second, its copy of original one that can be used to reset data.
            List<UcPassengerInfoModel> _passengerInfoLst = new List<UcPassengerInfoModel>();
            //Get edited data
            UcPassengerInfoModel _editedPassengerData = new UcPassengerInfoModel();

            //Actual passenger info data, the first element
            GetPassengerDetailsByBookingId_BookingResult _passengerDetailsByBookingIdResult = pRecord as GetPassengerDetailsByBookingId_BookingResult;
            __editPassInfo = _passengerDetailsByBookingIdResult;
            _editedPassengerData = CreatePassengerInfoDetails(_passengerDetailsByBookingIdResult);
            _passengerInfoLst.Add(_editedPassengerData);

            //Original passenger info data, the second element 
            _passengerDetailsByBookingIdResult = OriginalPassengerInfoListData.Where(obj => obj.RowID == _passengerDetailsByBookingIdResult.RowID).FirstOrDefault(); //Reload original data
            _passengerInfoLst.Add(CreatePassengerInfoDetails(_passengerDetailsByBookingIdResult, true));

            _param.bData = _passengerInfoLst;

            // Keep for SMS
            _orgData = RollsMary.Share.Utils.CastWithPropertyNames<UcPassengerInfoModel>(_editedPassengerData);
            _orgDtlData = RollsMary.Share.Utils.CastWithPropertyNames<GetPassengerDetailsByBookingId_BookingResult>(_editedPassengerData.GetPassengerDetailsResult);

            if (_editedPassengerData.UcAirTicketRouteModelList != null && _editedPassengerData.UcAirTicketRouteModelList.Any()) {
                foreach (UcAirTicketRouteModel _row in _editedPassengerData.UcAirTicketRouteModelList) {
                    UcAirTicketRouteModel _rec = new UcAirTicketRouteModel();
                    _rec = RollsMary.Share.Utils.CastWithPropertyNames<UcAirTicketRouteModel>(_row);
                    _orgAirTicketRouteData.Add(_rec);
                }
            }
            //-----------------------------------------------------------------------------------------

            _param.bActionType = ActionType.UPDATE;
            _param.bRowID = _passengerDetailsByBookingIdResult.wPersonRid;
            _param.bMsg = BookingType.AIRTICKET.ToString();
            _param.bPageActionType = ViewModelCode.UCPASSENGERINFO;
            CreatePopup(typeof(UcPassengerInfoView), string.Empty, _param, true, ActionType.UPDATE);
            if (_param.bPageActionType.Equals(ViewModelCode.UCPASSENGERINFO) && _param.bData != null) {
                if (!EditedPassInfoLst.Contains(__editPassInfo.RowID))
                    EditedPassInfoLst.Add(__editPassInfo.RowID);

                if (IsList(_param.bData)) {
                    List<UcPassengerInfoModel> _dataLst = _param.bData as List<UcPassengerInfoModel>;
                    _editedPassengerData = _dataLst.FirstOrDefault() ?? new UcPassengerInfoModel();
                } else {
                    _editedPassengerData = _param.bData as UcPassengerInfoModel;
                }

                BindPassengerInfo(_editedPassengerData);

                if (_passengerDetailsByBookingIdResult.wChangeOrderCount != _editedPassengerData.GetPassengerDetailsResult?.wChangeOrderCount) {
                    if (string.IsNullOrEmpty(__personRidCO)) {
                        __personRidCO += _param.bRowID.ToString();
                    } else {
                        if (!__personRidCO.Contains(_param.bRowID.ToString()))
                            __personRidCO += "," + _param.bRowID.ToString();
                    }
                }
                if (_editedPassengerData.GetPassengerDetailsResult?.wPassengerBookingStatus == "RF") {
                    if (_passengerDetailsByBookingIdResult.wPassengerBookingStatus != _editedPassengerData.GetPassengerDetailsResult?.wPassengerBookingStatus) {
                        if (string.IsNullOrEmpty(__personRidRF)) {
                            __personRidRF += _param.bRowID.ToString();
                        } else {
                            if (!__personRidRF.Contains(_param.bRowID.ToString()))
                                __personRidRF += "," + _param.bRowID.ToString();
                        }
                    }
                }
                if (__isPassengerInfoWT) {
                    if (string.IsNullOrEmpty(__personRidWT)) {
                        __personRidWT += _param.bRowID.ToString();
                    } else {
                        if (!__personRidWT.Contains(_param.bRowID.ToString()))
                            __personRidWT += "," + _param.bRowID.ToString();
                    }
                }

                //Set For SMS Info
                if (ParamIn.bActionType != ActionType.INSERT && ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus != "P") {
                    VerifyAndBindSMSActionInfo(_rowIDSMS, _editedPassengerData, _orgData, _orgDtlData, _orgAirTicketRouteData);
                }

                //只有 wClassCd 可以轉
                foreach (var _routeItem in _editedPassengerData.AirTicketRoutesResultList) {
                    var _q = __passengerRouteList.Where(q => q.RowID == _routeItem.RowID && q.wClassCd != _routeItem.wClassCd);
                    if (_q.Any()) {
                        var _rec = _q.FirstOrDefault();
                        _rec.wClassCd = _routeItem.wClassCd;
                        _rec.wUpdBy = -1;
                    }
                }
            }
        }

        private void EnableAirTicketFieldsForTravelPkg() {
            UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
            UcStrCounterAndAccountVM.IsUpdate = false;
            UcStrCounterAndAccountVM.LoadData(false);
            UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

            IsEnable = true;
            UcStrCounterAndAccountVM.IsEnable = true;
            UCDebitDateVM.IsEnable = true;

            UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
            UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
            UcStrCounterAndAccountVM.IsClientReqEnable = true;
            UcStrCounterAndAccountVM.IsDebitClientEnable = true;

            PaymentMethod = "DA";
            ActionBookingAirTicketResultData.pBookingAirTicketResult.wCurrCode = LoginInfo.wCurrCode;
            UCDebitDateVM.wExpenseDateTime = DateTime.Now;
        }

        private void InitFirstRoute(long pBookingRid = 0) {
            UcRouteDetailsVM.AirRouteLst = new ObservableCollection<UcAirTicketRouteModel>() {
                new UcAirTicketRouteModel() {
                    wLine = 1,
                    wTypeRid = pBookingRid,
                    wIsReturn = 'N',
                    wIsWaiting = 'N',
                    wTakeOffDt = DateTime.Now,
                    wArrivalDt = DateTime.Now,
                    wType = BookingType.AIRTICKET.ToString()
                }
            };
        }

        private void InitFirstRouteCopy(List<GetAirTicketRouteLstResult> plist) {
            UcRouteDetailsVM.AirRouteLst = new ObservableCollection<UcAirTicketRouteModel>();
            int pLine = 1;
            foreach (GetAirTicketRouteLstResult _rec in plist) {
                UcAirTicketRouteModel _routeModel = new UcAirTicketRouteModel();
                _routeModel.wLine = pLine;
                _routeModel.wTypeRid = _rec.wTypeRid;
                _routeModel.wIsReturn = _rec.wIsReturn;
                _routeModel.SelectedArrivalAirport = __airportOptionsLst.Where(x => x.Key == _rec.wArrivalAirportRid.ToString()).FirstOrDefault();
                _routeModel.SelectedDepartureAirport = __airportOptionsLst.Where(x => x.Key == _rec.wDepartureAirportRid.ToString()).FirstOrDefault();
                _routeModel.wType = _rec.wType;
                _routeModel.wTakeOffDt = _rec.wTakeOffDt;
                _routeModel.wArrivalDt = _rec.wArrivalDt;
                _routeModel.SelectedAirline = __airLineList.Where(q => q.Key == _rec.wAirline).FirstOrDefault();
                _routeModel.wArrivalTerminal = _rec.wArrivalTerminal;
                _routeModel.wClassCd = _rec.wClassCd;
                _routeModel.wDepartFlightNo = _rec.wDepartFlightNo;
                _routeModel.wDepartureTerminal = _rec.wDepartureTerminal;
                _routeModel.wFlightType = _rec.wFlightType;
                _routeModel.IsEnableReturnBtn = pLine > 1 ? true : false;
                _routeModel.wIsWaiting = 'N';
                UcRouteDetailsVM.AirRouteLst.Add(_routeModel);
                pLine++;
            }
        }

        private bool IsList(object pObj) {
            return pObj is IList && pObj.GetType().IsGenericType && pObj.GetType().GetGenericTypeDefinition().IsAssignableFrom(typeof(List<>));
        }

        private void KeepOldBookingValue() {
            UcStrCounterAndAccountVM.SetOldObject();
            __setBookingResultOldData = (SetBookingResult)RollsMary.Share.Utils.CloneObject(ActionBookingAirTicketResultData.pBookingResult);
            __setBookingResultOldData.wTravePkgRid = (string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) || !UcTravelPackageVM.IsUseTravelPackage) ? -1 : Convert.ToInt64(UcTravelPackageVM.wTravePkgRid);
        }

        private void KeepOldBookingAirTicketValues() {
            __setAirTicketResultOldData = (GetBookingAirTicketResult)RollsMary.Share.Utils.CloneObject(ActionBookingAirTicketResultData.pBookingAirTicketResult);
            __setAirTicketResultOldData.wPaymentMethod = PaymentMethod;
            __setAirTicketResultOldData.wBookingStatus = ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus;
            __setAirTicketResultOldData.wFlightType = BookingFlightTypeKey;
            __setAirTicketResultOldData.wTotalAmt = TotalAmount;
            __setAirTicketResultOldData.wTotalCost = TotalCost;
        }

        private void LoadAirTicketBookingDetailData() {
            TotalAmount = ActionBookingAirTicketResultData.pBookingAirTicketResult.wTotalAmt;
            TotalCost = ActionBookingAirTicketResultData.pBookingAirTicketResult.wTotalCost;

            if (!string.IsNullOrEmpty(ActionBookingAirTicketResultData.pBookingAirTicketResult.wRefNo)) {
                TicketNo = ActionBookingAirTicketResultData.pBookingAirTicketResult.wRefNo;
            }

            UCDebitDateVM.UcUpdatedbyVM.wUpdByCName = ActionBookingAirTicketResultData.pBookingAirTicketResult.wUpdByCName;
            UCDebitDateVM.UcUpdatedbyVM.wUpdDt = ActionBookingAirTicketResultData.pBookingAirTicketResult.wUpdDt;
            UCDebitDateVM.UcUpdatedbyVM.wCreateDate = ActionBookingAirTicketResultData.pBookingAirTicketResult.wCrtDt;
            UCDebitDateVM.UcUpdatedbyVM.wCreatedByCName = ActionBookingAirTicketResultData.pBookingAirTicketResult.wCreatedByCName;
            UCDebitDateVM.UcUpdatedbyVM.IsShow = true;
        }

        private async Task LoadAirTicketRouteViewModelCopy(ActionBookingAirTicketRt tempActionBookingAirTicketResultDataCopy) {
            if (!string.IsNullOrEmpty(tempActionBookingAirTicketResultDataCopy.pBookingAirTicketResult.wFlightType) && tempActionBookingAirTicketResultDataCopy.pBookingAirTicketResult.wFlightType == BookingFlightType.MULTI.ToString())
                UcRouteDetailsVM.IsVisibileAddFlightBtn = true;
            UcRouteDetailsVM.AirRouteLst = new ObservableCollection<UcAirTicketRouteModel>();
            var _rt = new GetAirTicketRouteLstRt() {
                bLangCd = LoginInfo.wUsrSysLang,
                pStatus = 'A',
                pType = BookingType.AIRTICKET.ToString(),
                pBookingRid = tempActionBookingAirTicketResultDataCopy.pBookingAirTicketResult.wBookingRid,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = await Task.Factory.StartNew(() => __repository.GetAirTicketRouteLst(_rt));
            if (_rp.msg == "OK") {
                if (_rp.wLst != null && _rp.wLst.Count() > 0) {
                    InitFirstRouteCopy(_rp.wLst.OrderBy(x => x.wLine).ToList().FindAll(x => x.wType == BookingType.AIRTICKET.ToString()));
                } else
                    InitFirstRoute();
            }
        }

        private async Task LoadBookingDetailData() {
            if (BookingResultData != null) {
                UcStrCounterAndAccountVM.IsEditMode = true;

                // Update允許加載非"Active"的戶口，否則舊數據（戶口已停用），加載后戶口顯示不出來（IncludeTerminate = "Y"）
                // 加載完成后，不可以再修改為已停用的戶口（IncludeTerminate = string.Empty）
                UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = "Y";
                UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = "Y";
                await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(BookingResultData.wDebitCounterRid, BookingResultData.wReqCounterRid,
                    BookingResultData.wReqAgentCodeIn, BookingResultData.wDebitAgentCodeIn, BookingResultData.wAsstBooker, BookingResultData.wAssBookerTel,
                    BookingResultData.wReqCustomerRid, BookingResultData.wReqDepartment, BookingResultData.wReqUserRid,
                    BookingResultData.wDebitCustomerRid, BookingResultData.wApprovalAgentCodeIn, BookingResultData.wAsstBookerEmail, BookingResultData.wDeptFollwedCd,
                    BookingResultData.wStaffFollwedRid, BookingResultData.wStaffTelephone, BookingResultData.wOwnerAuthTelephone, BookingResultData.wDepositAmt, BookingResultData.wDepositDebitDt);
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
                UcTravelPackageVM.IsUseTravelPackage = BookingResultData.wUseTravelPkg == 'Y' ? true : false;
                UcTravelPackageVM.wTravePkgRid = BookingResultData.wTravePkgRid.ToString();
                UcTravelPackageVM.wEventCodeRid = BookingResultData.wEventCodeRid;
                if (UcTravelPackageVM.EventCodeLst != null && UcTravelPackageVM.EventCodeLst.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0) {
                    UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.Where(obj => obj.Key == UcTravelPackageVM.wEventCodeRid.ToString()).FirstOrDefault();
                }

                ActionBookingAirTicketResultData.pBookingResult.RowID = BookingResultData.RowID;
                ActionBookingAirTicketResultData.pBookingResult.wApprovalAgentCodeIn = BookingResultData.wApprovalAgentCodeIn;
                ActionBookingAirTicketResultData.pBookingResult.wAssBookerTel = BookingResultData.wAssBookerTel;
                ActionBookingAirTicketResultData.pBookingResult.wAsstBooker = BookingResultData.wAsstBooker;
                ActionBookingAirTicketResultData.pBookingResult.wBookingType = BookingResultData.wBookingType;
                ActionBookingAirTicketResultData.pBookingResult.wCancelBy = BookingResultData.wCancelBy;
                ActionBookingAirTicketResultData.pBookingResult.wCancelDebitDt = BookingResultData.wCancelDebitDt;
                ActionBookingAirTicketResultData.pBookingResult.wCancelDt = BookingResultData.wCancelDt;
                ActionBookingAirTicketResultData.pBookingResult.wCancelReasonCd = BookingResultData.wCancelReasonCd;
                ActionBookingAirTicketResultData.pBookingResult.wOtherReason = BookingResultData.wOtherReason ?? string.Empty;
                ActionBookingAirTicketResultData.pBookingResult.wCrtDt = BookingResultData.wCrtDt;
                ActionBookingAirTicketResultData.pBookingResult.wDebitAgentCodeIn = BookingResultData.wDebitAgentCodeIn;
                ActionBookingAirTicketResultData.pBookingResult.wDebitCounterRid = BookingResultData.wDebitCounterRid;
                ActionBookingAirTicketResultData.pBookingResult.wDebitCustomerRid = BookingResultData.wDebitCustomerRid;
                ActionBookingAirTicketResultData.pBookingResult.wDebitDt = BookingResultData.wDebitDt;
                ActionBookingAirTicketResultData.pBookingResult.wExpDt = BookingResultData.wExpDt;
                ActionBookingAirTicketResultData.pBookingResult.wGUID = BookingResultData.wGUID;
                ActionBookingAirTicketResultData.pBookingResult.wRefNo = BookingResultData.wRefNo;
                ActionBookingAirTicketResultData.pBookingResult.wReqAgentCodeIn = BookingResultData.wReqAgentCodeIn;
                ActionBookingAirTicketResultData.pBookingResult.wReqCounterRid = BookingResultData.wReqCounterRid;
                ActionBookingAirTicketResultData.pBookingResult.wReqCustomerRid = BookingResultData.wReqCustomerRid;
                ActionBookingAirTicketResultData.pBookingResult.wReqDepartment = BookingResultData.wReqDepartment;
                ActionBookingAirTicketResultData.pBookingResult.wReqUserRid = BookingResultData.wReqUserRid;
                ActionBookingAirTicketResultData.pBookingResult.wTravePkgRid = BookingResultData.wTravePkgRid;
                ActionBookingAirTicketResultData.pBookingResult.wEventCodeRid = BookingResultData.wEventCodeRid;
                ActionBookingAirTicketResultData.pBookingResult.wGiftReasonCd = BookingResultData.wGiftReasonCd;
                ActionBookingAirTicketResultData.pBookingResult.wUpdBy = BookingResultData.wUpdBy;
                ActionBookingAirTicketResultData.pBookingResult.wUpdDt = BookingResultData.wUpdDt;
                KeepOldBookingValue();
            }
        }

        private void LoadBookingDetailDataCopy(ActionBookingAirTicketRt tempActionBookingAirTicketResultDataCopy) {
            PaymentMethod = tempActionBookingAirTicketResultDataCopy.pBookingAirTicketResult.wPaymentMethod;
            ActionBookingAirTicketResultData.pBookingAirTicketResult.wReceiptNo = tempActionBookingAirTicketResultDataCopy.pBookingAirTicketResult.wReceiptNo;
            ActionBookingAirTicketResultData.pBookingAirTicketResult.wOrderNo = tempActionBookingAirTicketResultDataCopy.pBookingAirTicketResult.wOrderNo;
            if (TravelAgencyLst != null && TravelAgencyLst.Count > 0 && tempActionBookingAirTicketResultDataCopy != null
                && tempActionBookingAirTicketResultDataCopy.pBookingAirTicketResult != null && tempActionBookingAirTicketResultDataCopy.pBookingAirTicketResult.wTravelAgencyRid > 0) {
                SelectedSupplier = TravelAgencyLst.Where(obj => obj.Key == tempActionBookingAirTicketResultDataCopy.pBookingAirTicketResult.wTravelAgencyRid.ToString()).FirstOrDefault();
            }
            BookingFlightTypeKey = tempActionBookingAirTicketResultDataCopy.pBookingAirTicketResult.wFlightType;
            SelectedIsRefund = tempActionBookingAirTicketResultDataCopy.pBookingAirTicketResult.wIsRefund == 'Y' ? "YES" : "NO";
            //ActionBookingAirTicketResultData.pBookingAirTicketResult.wQuantity = tempActionBookingAirTicketResultDataCopy.pBookingAirTicketResult.wQuantity;
            ActionBookingAirTicketResultData.pBookingAirTicketResult.wChangeTicket = tempActionBookingAirTicketResultDataCopy.pBookingAirTicketResult.wChangeTicket;
            TotalCost = 0;
            TotalAmount = 0;
            //ActionBookingAirTicketResultData.pBookingAirTicketResult.wAdditionalExp = tempActionBookingAirTicketResultDataCopy.pBookingAirTicketResult.wAdditionalExp;
            ActionBookingAirTicketResultData.pBookingAirTicketResult.wExpAmt = 0;
            ExpiryDate = tempActionBookingAirTicketResultDataCopy.pBookingAirTicketResult.wExpiryDt;
            ActionBookingAirTicketResultData.pBookingAirTicketResult.wRemark = tempActionBookingAirTicketResultDataCopy.pBookingAirTicketResult.wRemark;
        }

        private async Task SetBookingDetailsByTravelPackage(ActionBookingTravelPackageRt pTravelPackageRt) {
            if (pTravelPackageRt != null) {
                UcStrCounterAndAccountVM.IsEditMode = true;
                await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(pTravelPackageRt.pBookingResult.wDebitCounterRid,
                    pTravelPackageRt.pBookingResult.wReqCounterRid, pTravelPackageRt.pBookingResult.wReqAgentCodeIn,
                    pTravelPackageRt.pBookingResult.wDebitAgentCodeIn, pTravelPackageRt.pBookingResult.wAsstBooker,
                    pTravelPackageRt.pBookingResult.wAssBookerTel, pTravelPackageRt.pBookingResult.wReqCustomerRid,
                    pTravelPackageRt.pBookingResult.wReqDepartment, pTravelPackageRt.pBookingResult.wReqUserRid,
                    pTravelPackageRt.pBookingResult.wDebitCustomerRid, pTravelPackageRt.pBookingResult.wApprovalAgentCodeIn,
                    pTravelPackageRt.pBookingResult.wAsstBookerEmail, pTravelPackageRt.pBookingResult.wDeptFollwedCd, pTravelPackageRt.pBookingResult.wStaffFollwedRid, pTravelPackageRt.pBookingResult.wStaffTelephone, pTravelPackageRt.pBookingResult.wOwnerAuthTelephone);

                UCDebitDateVM.wDebitDate = pTravelPackageRt.pBookingResult.wDebitDt;
                UCDebitDateVM.wExpenseDateTime = pTravelPackageRt.pBookingResult.wExpDt;
                UCDebitDateVM.wCancelDate = pTravelPackageRt.pBookingResult.wCancelDt;
                UCDebitDateVM.wCancelDebitDate = pTravelPackageRt.pBookingResult.wCancelDebitDt;
                UCDebitDateVM.wCancelReason = pTravelPackageRt.pBookingResult.wCancelReasonCd;
                UCDebitDateVM.wOtherReason = pTravelPackageRt.pBookingResult.wOtherReason == null ? string.Empty : pTravelPackageRt.pBookingResult.wOtherReason;
            }
        }

        private void LoadExpDataFromAdditionalExpPopup(object pAdditionalExpense) {
            List<AdditionalExpensesDetails> _tmpGridList = new List<AdditionalExpensesDetails>();
            if (UcAdditionalExpensesLstVM.AdditionalExpensesList != null) {
                _tmpGridList = UcAdditionalExpensesLstVM.AdditionalExpensesList;
            }
            UcAdditionalExpensesLstVM.AdditionalExpensesList = null;

            AdditionalExpensesModel output = pAdditionalExpense as AdditionalExpensesModel;
            output.pAdditionalExpensesDetails.pVoucherList = output.pVoucherDetails;
            _tmpGridList.Add(output.pAdditionalExpensesDetails);
            UcAdditionalExpensesLstVM.AdditionalExpensesList = _tmpGridList;
            SetAdditionalFee();
        }

        private List<UcAirTicketRouteModel> LoadOriginalRoutes() {
            return UcRouteDetailsVM.AirRouteLst.Select(s => RollsMary.Share.Utils.CloneObject(s) as UcAirTicketRouteModel).ToList();
        }

        private void LoadTicketCollectionData(GetAirTicketDetailsByPackageIdResult pTravelPackage) {
            try {
                if (pTravelPackage != null && pTravelPackage.wBookingRid > 0) {
                    GetTicketCollectionRp _ticketCollection = __repository.GetTicketCollection(new GetTicketCollectionRt() { pwBookingRid = pTravelPackage.wBookingRid, bIp = LoginInfo.wCurrentIp });
                    if (_ticketCollection.wRecordCount > 0) {
                        TicketCollectionResultData = _ticketCollection.wLst.FirstOrDefault();
                        ActionBookingAirTicketResultData.pTicketCollectionResult.wTicCollPoint = TicketCollectionResultData.wTicCollPoint;
                        if (!string.IsNullOrEmpty(TicketCollectionResultData.wTicCollPoint) && TicketCollectionPointLst != null && TicketCollectionPointLst.Count > 0) {
                            SelectedCollPoint = TicketCollectionPointLst.Where(dl => dl.Key == TicketCollectionResultData.wTicCollPoint).FirstOrDefault();
                        }
                        ActionBookingAirTicketResultData.pTicketCollectionResult.wCollDate = TicketCollectionResultData.wCollDate;
                        ActionBookingAirTicketResultData.pTicketCollectionResult.wIsCollected = TicketCollectionResultData.wIsCollected;
                        IsCollected = TicketCollectionResultData.wIsCollected == "true" ? true : false;
                        ActionBookingAirTicketResultData.pTicketCollectionResult.wCollStaff = TicketCollectionResultData.wCollStaff;
                        ActionBookingAirTicketResultData.pTicketCollectionResult.wCollRemark = TicketCollectionResultData.wCollRemark;
                        TicketHandleBy = TicketCollectionResultData.wCollStaff;
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wBookingAirTicket, ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private void LoadTicketCollectionDataCopy(ActionBookingAirTicketRt tempActionBookingAirTicketResultDataCopy) {
            ActionBookingAirTicketResultData.pTicketCollectionResult.wTicCollPoint = tempActionBookingAirTicketResultDataCopy.pTicketCollectionResult.wTicCollPoint;
            if (!string.IsNullOrEmpty(tempActionBookingAirTicketResultDataCopy.pTicketCollectionResult.wTicCollPoint) && TicketCollectionPointLst != null && TicketCollectionPointLst.Count > 0) {
                SelectedCollPoint = TicketCollectionPointLst.Where(dl => dl.Key == tempActionBookingAirTicketResultDataCopy.pTicketCollectionResult.wTicCollPoint).FirstOrDefault();
            }
            //ActionBookingAirTicketResultData.pTicketCollectionResult.wCollDate = TicketCollectionResultData.wCollDate = tempActionBookingAirTicketResultDataCopy.pTicketCollectionResult.wCollDate;
            //ActionBookingAirTicketResultData.pTicketCollectionResult.wIsCollected = tempActionBookingAirTicketResultDataCopy.pTicketCollectionResult.wIsCollected;
            //TicketCollectionResultData.wIsCollected = tempActionBookingAirTicketResultDataCopy.pTicketCollectionResult.wIsCollected;
            //IsCollected = false;
            //ActionBookingAirTicketResultData.pTicketCollectionResult.wCollStaff = tempActionBookingAirTicketResultDataCopy.pTicketCollectionResult.wCollStaff;
            //TicketHandleBy = tempActionBookingAirTicketResultDataCopy.pTicketCollectionResult.wCollStaff;
            ActionBookingAirTicketResultData.pTicketCollectionResult.wCollRemark = TicketCollectionResultData.wCollRemark = tempActionBookingAirTicketResultDataCopy.pTicketCollectionResult.wCollRemark;
        }

        private async Task LoadUcStrCounterAndAccountCopy(ActionBookingAirTicketRt tempActionBookingAirTicketResultDataCopy) {
            if (tempActionBookingAirTicketResultDataCopy != null) {
                UcStrCounterAndAccountVM.IsEditMode = true;
                await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(tempActionBookingAirTicketResultDataCopy.pBookingResult.wDebitCounterRid,
                    tempActionBookingAirTicketResultDataCopy.pBookingResult.wReqCounterRid, tempActionBookingAirTicketResultDataCopy.pBookingResult.wReqAgentCodeIn,
                    tempActionBookingAirTicketResultDataCopy.pBookingResult.wDebitAgentCodeIn, tempActionBookingAirTicketResultDataCopy.pBookingResult.wAsstBooker,
                    tempActionBookingAirTicketResultDataCopy.pBookingResult.wAssBookerTel, tempActionBookingAirTicketResultDataCopy.pBookingResult.wReqCustomerRid,
                    tempActionBookingAirTicketResultDataCopy.pBookingResult.wReqDepartment, tempActionBookingAirTicketResultDataCopy.pBookingResult.wReqUserRid,
                    tempActionBookingAirTicketResultDataCopy.pBookingResult.wDebitCustomerRid, tempActionBookingAirTicketResultDataCopy.pBookingResult.wApprovalAgentCodeIn,
                    tempActionBookingAirTicketResultDataCopy.pBookingResult.wAsstBookerEmail, tempActionBookingAirTicketResultDataCopy.pBookingResult.wDeptFollwedCd,
                    tempActionBookingAirTicketResultDataCopy.pBookingResult.wStaffFollwedRid, tempActionBookingAirTicketResultDataCopy.pBookingResult.wStaffTelephone,
                    tempActionBookingAirTicketResultDataCopy.pBookingResult.wOwnerAuthTelephone, tempActionBookingAirTicketResultDataCopy.pBookingResult.wDepositAmt);
            }
        }

        private void LoadVoucherDataFromAdditionalExpPopup(object pAdditionalExpense) {
            AdditionalExpensesModel _result = pAdditionalExpense as AdditionalExpensesModel;

            if (VoucherLstData == null)
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();
            SeteVoucherResult rt;

            if (_result != null && _result.pVoucherDetails != null && _result.pVoucherDetails.Count > 0) {
                foreach (VoucherDetails item in _result.pVoucherDetails) {
                    rt = new SeteVoucherResult();
                    rt.RowID = item.RowID;
                    rt.wVoucherRid = item.wVoucherRid;
                    rt.wVoucherNo = item.wVoucherNo.ToString();
                    rt.wVoucherType = item.wVoucherType;
                    rt.wAmount = item.wAmount;
                    rt.wServiceCounterName = item.wServiceCounterName;
                    rt.wServiceCounterRid = item.wServiceCounterRid;
                    rt.wLineGrp = string.IsNullOrEmpty(item.wLineGrp) ? string.Empty : item.wLineGrp;
                    rt.wCurrCode = item.wCurrCode;
                    rt.wRemark = item.wRemark;
                    rt.wTicketType = item.wVoucherType;
                    rt.wSeqNo = 1;
                    rt.wStatus = "I";
                    rt.wCrtDt = RollsMary.Share.Utils.Now;
                    rt.wCrtBy = base.UpdateUserRid ?? 0;
                    rt.wUpdBy = base.UpdateUserRid ?? 0;
                    rt.wUpdDt = RollsMary.Share.Utils.Now;
                    if (ActionBookingAirTicketResultData != null && ActionBookingAirTicketResultData.pBookingAirTicketResult != null && ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingRid > 0) {
                        rt.wBookingRid = ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingRid;
                    }

                    var q = VoucherLstData.ToList().IndexOf(VoucherLstData.Where(obj => obj.wVoucherRid == item.wVoucherRid).FirstOrDefault());
                    if (q > -1) {
                        VoucherLstData[q] = rt;
                    } else
                        VoucherLstData.Add(rt);
                }
            }
        }

        private void LockUnLockFields(string pStatus) {
            /* ----- Grid Visibility Common Code Started ----- */
            UpdateGridVisibilityHandler(pStatus);
            UcAdditionalExpensesLstVM.IsVisibleAddAdditionalExpBtn = AdditionalExpGridStatusHandler.AddVisibility;
            UcAdditionalExpensesLstVM.IsVisibleDeleteAdditionalExpBtn = AdditionalExpGridStatusHandler.DeleteVisibility;
            UcAdditionalExpensesLstVM.IsVisibleEditAdditionalExpBtn = AdditionalExpGridStatusHandler.EditVisibility;
            /* ----- Grid Visibility Common Code Ended ----- */

            IsReceiptShow = true;
            #region Booking Related Expenses Transaction
            UcBookingRelatedExpTranVM.IsVisible = true;
            #endregion Booking Related Expenses Transaction
            if (string.IsNullOrEmpty(pStatus)) {
                IsPaymentInProgress = true;
                IsPaymentIsCompleted = true;
                IsCurrency = true;
                IsShowGrid = true;
                IsReceiptShow = true;
                IsAdditionalEnable = true;
                return;
            }
            if (pStatus.ToLower().Equals("p")) { // In progress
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
                IsPaymentIsCompleted = true;
                IsAdditionalEnable = true;
            } else if (pStatus.ToLower().Equals("c")) { // Completed
                IsCurrency = false;
                UcDateVM.IsEnable = false;
                IsPaymentInProgress = false;
                IsPaymentMethod_DC = false;
                IsPaymentIsCompleted = true;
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
            } else if (pStatus.ToLower().Equals("cl") || pStatus.ToLower().Equals("rf")) { // Cancelled
                IsCurrency = false;
                IsPaymentInProgress = false;
                IsPaymentMethod_DC = false;
                IsPaymentIsCompleted = false;
                UcDateVM.IsEnable = false;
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
                // UcExpireDateVM.wIsEnabled = false;
                UcTravelPackageVM.IsEnable = true;
                // Booking Date fields
                UCDebitDateVM.IsExpenseDateEnable = false;
                UCDebitDateVM.IsDebitDateEnable = false;
                //Debit Date Control
                UCDebitDateVM.IsCancelVisible = true;
                if (pStatus.ToLower().Equals("rf")) {
                    UCDebitDateVM.IsCancelDebitVisible = true;
                }
                IsAdditionalEnable = true;
            } else if (pStatus.ToLower().Equals("uq")) { // unqualified
                IsCurrency = false;
                IsPaymentInProgress = false;
                IsPaymentMethod_DC = false;
                IsPaymentIsCompleted = false;
                UcDateVM.IsEnable = false;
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
                UcTravelPackageVM.IsEnable = true;
                //UcExpireDateVM.wIsEnabled = false;
                // Booking Date fields
                UCDebitDateVM.IsExpenseDateEnable = false;
                UCDebitDateVM.IsDebitDateEnable = false;
                //Debit Date Control
                UCDebitDateVM.IsCancelVisible = false;
                IsAdditionalEnable = true;
            } else if (pStatus.ToLower().Equals("dl")) { //delete
                IsucCounterEnable = false;
                IsBookingEnable = false;
                IsClientEnable = false;

                IsVoucherEnable = false;
                IsAdditionalEnable = false;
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
                IsAdditionalEnable = true;
                IsPaymentInProgress = false;
                IsPaymentMethod_DC = false;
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

            this.LoadAdditionalExpenseDataCallback(LoadAdditionalExpenseData(BookingResultData.RowID));
            SetAdditionalFee();
        }

        private void OpenAddionalExpense() {
            ModelBase _paramAddionalExp = new ModelBase() { bData = new ucAdditionalExpensesDtlView(), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            _paramAddionalExp.bPageActionType = ViewModelCode.ADDITIONALEXPENESINFODTL;
            _paramAddionalExp.bMsg = "Air Ticket";

            ModelBase _param = new ModelBase() { bData = __additionalExpensesDetails, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            _param.bMsg = string.IsNullOrEmpty(_paramAddionalExp.bMsg) ? "Passanger" : _paramAddionalExp.bMsg;
            _param.bPageActionType = "AdditionalExpenseDetails";
            _param.bRowID = ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingRid;
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), "AdditionalExpensesInfoDtlView", _param, true, ActionType.INSERT, true, false);
            if (_param.bPageActionType.Equals("AdditionalExpenseDetails") && !string.IsNullOrEmpty(_param.bGuid)) {
                __chargeGuid = _param.bGuid;
            }
        }

        private async void OpenRelatedCashTransfer() {
            if (ActionBookingAirTicketResultData.pBookingResult.RowID > 0) {
                GetCashTransferByBookingResult _item = new GetCashTransferByBookingResult() { wOutAgentCodeIn = ActionBookingAirTicketResultData.pBookingResult.wDebitAgentCodeIn, wCrtDt = ActionBookingAirTicketResultData.pBookingResult.wDebitDt };
                ModelBase _param = new ModelBase() { bData = _item, bFunctionCd = FunctionCd, bRowID = ActionBookingAirTicketResultData.pBookingResult.RowID, bRefNo = "" };
                CreatePopup(typeof(UcRelatedCashTransferView), "", _param, true);
                if (ActionBookingAirTicketResultData.pBookingAirTicketResult != null && !string.IsNullOrEmpty(_param.bRefNo) && ActionBookingAirTicketResultData.pBookingAirTicketResult.wReceiptNo != _param.bRefNo)
                    ActionBookingAirTicketResultData.pBookingAirTicketResult.wReceiptNo = _param.bRefNo;
                UcCashTransferVM.BookingRid = ActionBookingAirTicketResultData.pBookingResult.RowID;
                await UcCashTransferVM.LoadData();
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveHeliBookingFirst);
            }
        }

        private void RemoveVoucher(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                SeteVoucherResult _temp = pRecord as SeteVoucherResult;
                if (VoucherLstData != null && _temp != null) {
                    VoucherLstData.Remove(_temp);
                    _temp.wStatus = "T";
                    RemoveVoucherLstData.Add(_temp);
                }
            }
        }

        private void SendSMS(object pRecord) {
            try {
                GetPassengerDetailsByBookingId_BookingResult _rec = pRecord as GetPassengerDetailsByBookingId_BookingResult;
                // Send SMS
                CreatePopup(typeof(Share.View.Popup.PopupCRMSMSPreviewView), "", new ModelBase() {
                    bPageActionType = SMSTemplateType.SMS_CRM_AIRTICKETSTANDBY,
                    bRowID = _rec.RowID,
                    bRefNo = "SMS_CRM_AIRTICKETSTANDBY"
                }, true);
                //-----------------------------------------------------------------
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Send SMS - Air Ticket - Standby", ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private void SetAdditionalExpenseServiceCounter() {
            ActionBookingAirTicketResultData.pAdditionalExpenseServiceCounterResult = new AdditionalExpensesServiceCounterRt() { bIp = LoginInfo.wCurrentIp };
            ActionBookingAirTicketResultData.pAdditionalExpenseServiceCounterResult.wAccountRequested = UcStrCounterAndAccountVM.wAccountRequested;
            ActionBookingAirTicketResultData.pAdditionalExpenseServiceCounterResult.wAssistantBooker = UcStrCounterAndAccountVM.ComboText;
            ActionBookingAirTicketResultData.pAdditionalExpenseServiceCounterResult.wAssistantBookerPhn = UcStrCounterAndAccountVM.wAssistantBookerPhn;
            ActionBookingAirTicketResultData.pAdditionalExpenseServiceCounterResult.wClientRequested = UcStrCounterAndAccountVM.wClientRequested;
            ActionBookingAirTicketResultData.pAdditionalExpenseServiceCounterResult.wClientRequestedName = UcStrCounterAndAccountVM.wClientRequestedName;
            ActionBookingAirTicketResultData.pAdditionalExpenseServiceCounterResult.wDebitAccount = UcStrCounterAndAccountVM.wDebitAccount;
            ActionBookingAirTicketResultData.pAdditionalExpenseServiceCounterResult.wDebitAccountName = UcStrCounterAndAccountVM.wDebitAccountName;
            ActionBookingAirTicketResultData.pAdditionalExpenseServiceCounterResult.wDebitClientAccount = UcStrCounterAndAccountVM.wDebitClientAccount;
            ActionBookingAirTicketResultData.pAdditionalExpenseServiceCounterResult.wDebitClientAccountName = UcStrCounterAndAccountVM.wDebitClientAccountName;
            ActionBookingAirTicketResultData.pAdditionalExpenseServiceCounterResult.wDebitStrCounter = UcStrCounterAndAccountVM.wDebitStrCounter;
            ActionBookingAirTicketResultData.pAdditionalExpenseServiceCounterResult.wDepartmentRequested = UcStrCounterAndAccountVM.wDepartmentRequested;
            ActionBookingAirTicketResultData.pAdditionalExpenseServiceCounterResult.wReqStrCounter = UcStrCounterAndAccountVM.wReqStrCounter;
            ActionBookingAirTicketResultData.pAdditionalExpenseServiceCounterResult.wStaffRequested = UcStrCounterAndAccountVM.wStaffRequested;
            ActionBookingAirTicketResultData.pAdditionalExpenseServiceCounterResult.wStaffRequestedName = UcStrCounterAndAccountVM.wStaffRequestedName;

            ActionBookingAirTicketResultData.pAdditionalExpenseServiceCounterResult.wAgentCode1 = UcStrCounterAndAccountVM.UcAgentVM.wAgentCode;
            ActionBookingAirTicketResultData.pAdditionalExpenseServiceCounterResult.wAgentCode2 = UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode;
            ActionBookingAirTicketResultData.pAdditionalExpenseServiceCounterResult.wAgentCName1 = UcStrCounterAndAccountVM.UcAgentVM.wAgentCName;
            ActionBookingAirTicketResultData.pAdditionalExpenseServiceCounterResult.wAgentCName2 = UcStrCounterAndAccountVM.UcAgentVM1.wAgentCName;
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
                    objAdditionalExpensesResult.SetAdditionalExpenses.wBookingRid = ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingRid;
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
                            objAdditionalExpensesResult.wSetBookingResult.wCancelDebitDt = result.wCancelDebitDt;
                            objAdditionalExpensesResult.wSetBookingResult.wCancelReasonCd = result.wCancelReason;
                            objAdditionalExpensesResult.wSetBookingResult.wOtherReason = (result.wOtherReason == null ? string.Empty : result.wOtherReason);
                        }

                        objAdditionalExpensesResult.wSetBookingResult.wGiftReasonCd = result.wGiftReasonCd;
                    }

                    List<SeteVoucherResult> setVoucherList = new List<SeteVoucherResult>();
                    if (result.pVoucherList != null) {
                        foreach (VoucherDetails item in result.pVoucherList) {
                            SeteVoucherResult objVoucher = new SeteVoucherResult();
                            objVoucher.RowID = result.RowID;
                            objVoucher.wVoucherRid = item.wVoucherRid;
                            objVoucher.wVoucherNo = item.wVoucherNo;
                            //objVoucher.wBookingRid = result.wBookingRefRid;
                            objVoucher.wVoucherType = item.wVoucherType;
                            objVoucher.wAmount = item.wAmount;
                            objVoucher.wServiceCounterName = item.wServiceCounterName;
                            objVoucher.wServiceCounterRid = item.wServiceCounterRid;
                            objVoucher.wLineGrp = string.IsNullOrEmpty(item.wLineGrp) ? string.Empty : item.wLineGrp;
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
            if (ActionBookingAirTicketResultData?.pBookingAirTicketResult != null) {
                ActionBookingAirTicketResultData.pBookingAirTicketResult.wAdditionalExp = 0;
                if (UcAdditionalExpensesLstVM?.AdditionalExpensesList?.Count > 0) {
                    var _additionalExpensesLst = UcAdditionalExpensesLstVM.AdditionalExpensesList.Where(a => a.wBookingStatus.ToUpper().Equals("C") || a.wBookingStatus.ToUpper().Equals("P"));
                    ActionBookingAirTicketResultData.pBookingAirTicketResult.wAdditionalExp = _additionalExpensesLst.Sum(a => a.wTotalAmt);
                }
            }
        }

        private void SetAirBookingDetails(GetBookingAirTicketResult _result) {
            if (_result != null) {
                ActionBookingAirTicketResultData.pBookingAirTicketResult = new GetBookingAirTicketResult();
                ActionBookingAirTicketResultData.pBookingAirTicketResult.wStatus = 'A';
                ActionBookingAirTicketResultData.pBookingAirTicketResult.RowID = _result.RowID;
                ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingRid = _result.wBookingRid;
                ActionBookingAirTicketResultData.pBookingAirTicketResult.wIsRefund = _result.wIsRefund;
                ActionBookingAirTicketResultData.pBookingAirTicketResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionBookingAirTicketResultData.pBookingAirTicketResult.wUpdDt = RollsMary.Share.Utils.Now;
                ActionBookingAirTicketResultData.pBookingAirTicketResult.wExpiryDt = _result.wExpiryDt;
                ActionBookingAirTicketResultData.pBookingAirTicketResult.wFlightType = _result.wFlightType;
            }
        }

        private void SetBooking(GetBookingAirTicketResult _result) {
            ActionBookingAirTicketResultData.pBookingResult = new SetBookingResult();
            ActionBookingAirTicketResultData.pBookingResult.RowID = _result.wBookingRid;
            ActionBookingAirTicketResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
            ActionBookingAirTicketResultData.pBookingResult.wCancelBy = LoginInfo.wUserRid.GetValueOrDefault();
        }

        private void SetBookingActivityLog() {
            string wCategory = string.Empty;
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel item in SysInfo.mCRMDBLookup.Where(x => x.wType == "BOOKING_CATEGORY" && x.wStatus == 'A').ToList()) {
                    if (item.wTitle.ToUpper().Equals("AIR TICKET")) {
                        wCategory = item.wCode;
                        break;
                    }
                }
            }
        }

        private void SetBookingActivityLogForUpdate() {
            string wCategory = string.Empty;
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel item in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "BOOKING_CATEGORY").ToList()) {
                    if (item.wTitle.ToUpper().Equals("AIR TICKET")) {
                        wCategory = item.wCode;
                        break;
                    }
                }
            }
            if (string.IsNullOrEmpty(wCategory)) {
                wCategory = "Air";
            }
        }

        private void SetBookingAirDatailObject() {
            if (UcAdditionalExpensesLstVM != null && UcAdditionalExpensesLstVM.AdditionalExpensesList != null && UcAdditionalExpensesLstVM.AdditionalExpensesList.Count > 0)
                ActionBookingAirTicketResultData.pBookingAirTicketResult.wAdditionalExp = UcAdditionalExpensesLstVM.AdditionalExpensesList.Sum(x => x.wTotalAmt);

            ActionBookingAirTicketResultData.pBookingAirTicketResult.wTotalAmt = TotalAmount;
            ActionBookingAirTicketResultData.pBookingAirTicketResult.wPaymentMethod = PaymentMethod;
            ActionBookingAirTicketResultData.pBookingAirTicketResult.wTotalCost = TotalCost;

            if (ActionBookingAirTicketResultData.pBookingAirTicketResult.wIsRefund == '\0') {
                ActionBookingAirTicketResultData.pBookingAirTicketResult.wIsRefund = 'N';
            }
            ActionBookingAirTicketResultData.pBookingAirTicketResult.wUpdBy = base.UpdateUserRid ?? 0;
            ActionBookingAirTicketResultData.pBookingAirTicketResult.wUpdDt = RollsMary.Share.Utils.Now;

            BookingAirTicketSetDefault();
        }

        private SetBookingResult SetBookingDetailObject() {
            //ActionBookingAirTicketResultData.pBookingResult.wRefNo = "A";
            ActionBookingAirTicketResultData.pBookingResult.wGUID = Guid.NewGuid();
            ActionBookingAirTicketResultData.pBookingResult.wBookingType = BookingType.AIRTICKET.ToString();// booking type is air ticket need to modified with enum or mLookup table

            ActionBookingAirTicketResultData.pBookingResult.wDebitCounterRid = Convert.ToInt64(UcStrCounterAndAccountVM.wDebitStrCounter);
            ActionBookingAirTicketResultData.pBookingResult.wReqCounterRid = UcStrCounterAndAccountVM.wReqStrCounter == string.Empty ? -1 : Convert.ToInt64(UcStrCounterAndAccountVM.wReqStrCounter);
            ActionBookingAirTicketResultData.pBookingResult.wAgentCode = UcStrCounterAndAccountVM.UcAgentVM.wAgentCode;

            ActionBookingAirTicketResultData.pBookingResult.wReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested;

            ActionBookingAirTicketResultData.pBookingResult.wDebitAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount;
            ActionBookingAirTicketResultData.pBookingResult.wApprovalAgentCodeIn = UcStrCounterAndAccountVM.wOwnerCode; // need to change Acount Owner/Authorizier - query how to get

            ActionBookingAirTicketResultData.pBookingResult.wReqCustomerRid = UcStrCounterAndAccountVM.wClientRequested == string.Empty ? -1 : Convert.ToInt64(UcStrCounterAndAccountVM.wClientRequested);
            ActionBookingAirTicketResultData.pBookingResult.wDebitCustomerRid = UcStrCounterAndAccountVM.wDebitClientAccount == string.Empty ? -1 : Convert.ToInt64(UcStrCounterAndAccountVM.wDebitClientAccount);

            ActionBookingAirTicketResultData.pBookingResult.wReqDepartment = UcStrCounterAndAccountVM.wDepartmentRequested;
            ActionBookingAirTicketResultData.pBookingResult.wReqUserRid = -1;

            //if (UcStrCounterAndAccountVM.IsEnable) {
            //    if ((!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wStaffRequested)) && UcStrCounterAndAccountVM.StaffReqLst != null && UcStrCounterAndAccountVM.StaffReqLst.Count > 0) {
            //        string staffSelected = UcStrCounterAndAccountVM.cmbStaffReqText;
            //        GetUsers_ByDeptResult staff = UcStrCounterAndAccountVM.StaffReqLst.FirstOrDefault(obj => obj.wCName == staffSelected);
            //        if (staff != null)
            //            ActionBookingAirTicketResultData.pBookingResult.wReqUserRid = Convert.ToInt64(staff.RowID);
            //    }
            //} else {
            //    ActionBookingAirTicketResultData.pBookingResult.wReqUserRid = UcStrCounterAndAccountVM.wStaffRequested == string.Empty ? -1 : Convert.ToInt64(UcStrCounterAndAccountVM.wStaffRequested);
            //}

            ActionBookingAirTicketResultData.pBookingResult.wReqUserRid = UcStrCounterAndAccountVM.wStaffRequested == string.Empty ? -1 : Convert.ToInt64(UcStrCounterAndAccountVM.wStaffRequested);
            ActionBookingAirTicketResultData.pBookingResult.wAsstBooker = UcStrCounterAndAccountVM.ComboText == null ? string.Empty : UcStrCounterAndAccountVM.ComboText;
            ActionBookingAirTicketResultData.pBookingResult.wAssBookerTel = UcStrCounterAndAccountVM.wAssistantBookerPhn == null ? string.Empty : UcStrCounterAndAccountVM.wAssistantBookerPhn;

            ActionBookingAirTicketResultData.pBookingResult.wCrtDt = RollsMary.Share.Utils.Now;
            ActionBookingAirTicketResultData.pBookingResult.wCrtBy = base.UpdateUserRid ?? 0;
            ActionBookingAirTicketResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
            ActionBookingAirTicketResultData.pBookingResult.wUpdDt = RollsMary.Share.Utils.Now;
            ActionBookingAirTicketResultData.pBookingResult.wDebitDt = (DateTime)UCDebitDateVM.wDebitDate;
            ActionBookingAirTicketResultData.pBookingResult.wExpDt = (DateTime)UCDebitDateVM.wExpenseDateTime;
            ActionBookingAirTicketResultData.pBookingResult.wCancelReasonCd = UCDebitDateVM.wCancelReason;
            ActionBookingAirTicketResultData.pBookingResult.wOtherReason = UCDebitDateVM.wOtherReason == null ? string.Empty : UCDebitDateVM.wOtherReason;
            ActionBookingAirTicketResultData.pBookingResult.wTravePkgRid = (string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) || !UcTravelPackageVM.IsUseTravelPackage) ? -1 : Convert.ToInt64(UcTravelPackageVM.wTravePkgRid);
            ActionBookingAirTicketResultData.pBookingResult.wEventCodeRid = ((UcTravelPackageVM.wEventCodeRid) == 0) ? 0 : UcTravelPackageVM.wEventCodeRid;
            ActionBookingAirTicketResultData.pBookingResult.wUseTravelPkg = ((UcTravelPackageVM.IsUseTravelPackage)) ? 'Y' : 'N';

            ActionBookingAirTicketResultData.pBookingResult.wDeptFollwedCd = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDeptFollwedCd) ? string.Empty : UcStrCounterAndAccountVM.wDeptFollwedCd;
            ActionBookingAirTicketResultData.pBookingResult.wStaffTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wStaffTelephone) ? string.Empty : UcStrCounterAndAccountVM.wStaffTelephone;
            ActionBookingAirTicketResultData.pBookingResult.wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? UcStrCounterAndAccountVM.wStaffFollwedRid : -1;
            ActionBookingAirTicketResultData.pBookingResult.wAsstBookerEmail = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wAsstBookerEmail) ? string.Empty : UcStrCounterAndAccountVM.wAsstBookerEmail;
            ActionBookingAirTicketResultData.pBookingResult.wOwnerAuthTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wOwnerAuthTelephone) ? string.Empty : UcStrCounterAndAccountVM.wOwnerAuthTelephone;
            ActionBookingAirTicketResultData.pBookingResult.wDepositAmt = UcStrCounterAndAccountVM.wDepositAmt;
            ActionBookingAirTicketResultData.pBookingResult.wDepositDebitDt = UcStrCounterAndAccountVM.wDepositDebitDate ?? DateTime.Today;
            ActionBookingAirTicketResultData.pBookingResult.wBookingStatus = ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus;

            return ActionBookingAirTicketResultData.pBookingResult;
        }

        private SetBookingResult SetBookingDetailsFromAdditionalExpensesServiceCounter(AdditionalExpenseServiceCounter pAdditionalExpensesServiceCounter) {
            SetBookingResult wSetBookingResult = new SetBookingResult();
            if (pAdditionalExpensesServiceCounter != null) {
                wSetBookingResult = new SetBookingResult {
                    wAgentCode = pAdditionalExpensesServiceCounter.wAgentCode1,
                    wBookingType = "ADDITIONALEXPENSES",
                    wDebitCounterRid = !string.IsNullOrEmpty(pAdditionalExpensesServiceCounter.wDebitStrCounter) ? Convert.ToInt64(pAdditionalExpensesServiceCounter.wDebitStrCounter) : -1,
                    wReqCounterRid = !string.IsNullOrEmpty(pAdditionalExpensesServiceCounter.wReqStrCounter) ? Convert.ToInt64(pAdditionalExpensesServiceCounter.wReqStrCounter) : -1,
                    wReqAgentCodeIn = pAdditionalExpensesServiceCounter.wAccountRequested,
                    wDebitAgentCodeIn = pAdditionalExpensesServiceCounter.wDebitAccount,
                    wApprovalAgentCodeIn = pAdditionalExpensesServiceCounter.wDebitAccount,
                    wReqCustomerRid = !string.IsNullOrEmpty(pAdditionalExpensesServiceCounter.wClientRequested) ? Convert.ToInt64(pAdditionalExpensesServiceCounter.wClientRequested) : -1,
                    wDebitCustomerRid = !string.IsNullOrEmpty(pAdditionalExpensesServiceCounter.wDebitClientAccount) ? Convert.ToInt64(pAdditionalExpensesServiceCounter.wDebitClientAccount) : -1,
                    wReqDepartment = pAdditionalExpensesServiceCounter.wDepartmentRequested,
                    wReqUserRid = !string.IsNullOrEmpty(pAdditionalExpensesServiceCounter.wStaffRequested) ? Convert.ToInt64(pAdditionalExpensesServiceCounter.wStaffRequested) : -1,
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

        private SetPassengerDetailsResult[] SetPassengerData() {
            List<SetPassengerDetailsResult> _passengerDetailsList = new List<SetPassengerDetailsResult>();
            if (PassengerInfoListData != null && PassengerInfoListData.Count > 0) {
                foreach (var result in PassengerInfoListData) {
                    SetPassengerDetailsResult _passengerDetailsResult = new SetPassengerDetailsResult();
                    _passengerDetailsResult.wBookingRid = result.wBookingRid;
                    _passengerDetailsResult.wRoomBookingRid = -1;
                    _passengerDetailsResult.wCasinoCardRid = -1;
                    _passengerDetailsResult.RowID = result.RowID;
                    _passengerDetailsResult.wPersonRid = result.wPersonRid;
                    _passengerDetailsResult.wPersonTravelDocRid = -1;
                    _passengerDetailsResult.wTakeOffDt = DateTime.MinValue;
                    _passengerDetailsResult.wClientTicketNo = result.wClientTicketNo;
                    _passengerDetailsResult.wStatus = string.IsNullOrEmpty(result.wStatus) ? "A" : result.wStatus;

                    //Note : Revert back to orginal status
                    if (result.wPassengerBookingStatus == "CO" || result.wPassengerBookingStatus == "WT")
                        _passengerDetailsResult.wPassengerBookingStatus = "C";
                    else
                        _passengerDetailsResult.wPassengerBookingStatus = result.wPassengerBookingStatus;
                    _passengerDetailsResult.wAirTicketBookingRid = ActionBookingAirTicketResultData.pBookingAirTicketResult.RowID;
                    _passengerDetailsResult.wAirTicketGroupBookingRid = -1;
                    _passengerDetailsResult.wDestination = string.Empty;
                    _passengerDetailsResult.wRemark = (string.IsNullOrEmpty(result.wRemark) ? string.Empty : result.wRemark);
                    _passengerDetailsResult.wCheckInServiceBookingRid = -1;
                    _passengerDetailsResult.wDepartFlightNo = string.Empty;
                    _passengerDetailsResult.wAirlineId = string.Empty;
                    _passengerDetailsResult.wPrivatePlaneBookingId = -1;
                    _passengerDetailsResult.wRequesterAcc = result.wRequesterAcc > 0 ? result.wRequesterAcc : -1;
                    _passengerDetailsResult.wClientBookingId = -1;
                    _passengerDetailsResult.wUpdBy = base.UpdateUserRid ?? 0;
                    _passengerDetailsResult.wUpdDt = RollsMary.Share.Utils.Now;
                    _passengerDetailsResult.wCrtBy = LoginInfo.wUserRid.GetValueOrDefault(-1);
                    _passengerDetailsResult.wCrtDt = RollsMary.Share.Utils.Now;
                    _passengerDetailsResult.wType = BookingType.AIRTICKET.ToString();
                    _passengerDetailsResult.wAmount = result.wAmount;
                    _passengerDetailsResult.wCost = result.wCost;
                    _passengerDetailsResult.wIsValidDateLessThanSixMnth = result.wIsValidDateLessThanSixMnth == '\0' ? 'N' : 'Y';
                    _passengerDetailsResult.wRefRid = result.wRefRid;
                    _passengerDetailsResult.wPassengerSeqNo = result.wPassengerSeqNo;
                    _passengerDetailsResult.wCancelBy = result.wCancelBy;
                    _passengerDetailsResult.wCancelDebitDt = result.wCancelDebitDt;
                    _passengerDetailsResult.wCancelDt = result.wCancelDt;
                    _passengerDetailsResult.wChangeOrderCount = result.wChangeOrderCount;
                    _passengerDetailsResult.wCancelReasonCd = result.wCancelReasonCd;
                    _passengerDetailsResult.wOtherReason = result.wOtherReason == null ? string.Empty : result.wOtherReason;
                    _passengerDetailsResult.wIsWaiting = result.wIsWaiting;
                    _passengerDetailsResult.wRouteRid = -1;
                    _passengerDetailsResult.wExpiryDt = result.wExpiryDt;
                    _passengerDetailsResult.wOrderNo = string.Empty;
                    _passengerDetailsList.Add(_passengerDetailsResult);
                }
            }
            return _passengerDetailsList.ToArray();
        }

        private void SetTicketCollectionDetailObject() {
            if (ActionBookingAirTicketResultData.pTicketCollectionResult != null) {
                ActionBookingAirTicketResultData.pTicketCollectionResult.wTicCollPoint = TicketCollectionResultData.wTicCollPoint;
                if (!string.IsNullOrEmpty(TicketCollectionResultData.wTicCollPoint) && TicketCollectionPointLst != null && TicketCollectionPointLst.Count > 0) {
                    SelectedCollPoint = TicketCollectionPointLst.Where(dl => dl.Key == TicketCollectionResultData.wTicCollPoint).FirstOrDefault();
                }
                ActionBookingAirTicketResultData.pTicketCollectionResult.wCollRemark = TicketCollectionResultData.wCollRemark;
            }
        }

        private List<VoucherDetails> SetVoucherListForPopUp() {
            if (VoucherLstData == null || VoucherLstData.Count == 0) {
                return null;
            }
            List<VoucherDetails> _tmpVoucherList = new List<VoucherDetails>();
            VoucherDetails _tmpVoucherDetails = new VoucherDetails();
            foreach (SeteVoucherResult result in VoucherLstData) {
                _tmpVoucherDetails = new VoucherDetails();
                _tmpVoucherDetails.RowID = result.RowID;
                _tmpVoucherDetails.wAmount = result.wAmount;
                _tmpVoucherDetails.wBookingRid = result.wBookingRid;
                _tmpVoucherDetails.wCrtBy = result.wCrtBy;
                _tmpVoucherDetails.wCrtDt = result.wCrtDt;
                _tmpVoucherDetails.wCurrCode = result.wCurrCode;
                _tmpVoucherDetails.wLineGrp = string.IsNullOrEmpty(result.wLineGrp) ? string.Empty : result.wLineGrp;
                _tmpVoucherDetails.wRemark = result.wRemark;
                _tmpVoucherDetails.wSeqNo = result.wSeqNo;
                _tmpVoucherDetails.wServiceCounterName = result.wServiceCounterName;
                _tmpVoucherDetails.wServiceCounterRid = result.wServiceCounterRid;
                _tmpVoucherDetails.wStatus = result.wStatus;
                _tmpVoucherDetails.wTicketType = result.wTicketType;
                _tmpVoucherDetails.wUpdBy = result.wUpdBy;
                _tmpVoucherDetails.wUpdDt = result.wUpdDt;
                _tmpVoucherDetails.wVoucherNo = result.wVoucherNo;
                _tmpVoucherDetails.wVoucherRid = result.wVoucherRid;
                _tmpVoucherDetails.wVoucherType = result.wVoucherType;
                _tmpVoucherList.Add(_tmpVoucherDetails);
            }
            return _tmpVoucherList;
        }

        private void ShowAddionalExpInProgressMsg(bool pDisplayMsg = false) {
            if (UcAdditionalExpensesLstVM != null && UcAdditionalExpensesLstVM.AdditionalExpensesList != null && UcAdditionalExpensesLstVM.AdditionalExpensesList.Count > 0) {
                List<AdditionalExpensesDetails> _additionalExpensesList = UcAdditionalExpensesLstVM.AdditionalExpensesList.ToList().FindAll(x => x.wBookingStatus == "P");
                if (_additionalExpensesList != null && _additionalExpensesList.Count > 0) {
                    if (ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus == "C" && pDisplayMsg)
                        ShowMessage(DialogType.Information, string.Format(Lang.Msg_AdditionalExpensesInInProgress, _additionalExpensesList.Count));
                    else
                        AddionalExpInProgressMsg = string.Format(Lang.Msg_AdditionalExpensesInInProgress, _additionalExpensesList.Count);
                } else
                    AddionalExpInProgressMsg = string.Empty;
            } else
                AddionalExpInProgressMsg = string.Empty;
        }

        private void StatusCoOrdination(string pPreStatusCode, string pStatusCode) {
            if (PassengerInfoListData?.Count > 0) {
                if (pPreStatusCode == "UQ") {
                    pPreStatusCode = "CL";
                }
                if (pStatusCode == "UQ")
                    pStatusCode = "CL";

                var _list = PassengerInfoListData.Where(x => x.wPassengerBookingStatus == pPreStatusCode && x.wStatus == "A").ToList();
                PassengerInfoListData.ToList().RemoveAll(y => y.wPassengerBookingStatus == pPreStatusCode);
                _list.ForEach(z => z.wPassengerBookingStatus = pStatusCode);
                PassengerInfoListData.ToList().AddRange(_list);
                PassengerInfoListData.OrderBy(x => x.wPassengerSeqNo);
            }
        }

        private void UpdateBookingByPassengerActions() {
            if (PassengerInfoListData != null && PassengerInfoListData.Count > 0) {
                if (PassengerInfoListData.Where(y => y.wStatus == "A") != null && PassengerInfoListData.Where(y => y.wStatus == "A").Count() != 0 && PassengerInfoListData.ToList().FindAll(x => x.wPassengerBookingStatus == "RF" && x.wStatus == "A") != null && PassengerInfoListData.Where(y => y.wStatus == "A").Count() == PassengerInfoListData.Where(x => x.wPassengerBookingStatus == "RF" && x.wStatus == "A").Count()) {
                    Refund();
                }
                if (ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus == "P" && PassengerInfoListData.Count == 1 && PassengerInfoListData.Where(y => y.wStatus == "T") != null && PassengerInfoListData.Where(y => y.wStatus == "T").Count() != 0) {
                    Run_CancelCommand();
                }
            }
        }

        private bool ValidateAirBookingObject() {
            if (string.IsNullOrEmpty(BookingFlightTypeKey)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingAirTicket, " " + Lang.wFlightType)));
                return false;
            } else if (string.IsNullOrEmpty(ActionBookingAirTicketResultData.pBookingAirTicketResult.wOrderNo)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingAirTicket, " " + Lang.wOrderNoOrConfirmationNo)));
                return false;
            } else if (ActionBookingAirTicketResultData.pBookingAirTicketResult.wIsRefund == '\0' || ActionBookingAirTicketResultData.pBookingAirTicketResult.wIsRefund == ' ') {
                ShowMessage(DialogType.Caution, string.Format(Lang.msgIsRefundError));
                return false;
            } else if (string.IsNullOrEmpty(PaymentMethod) || PaymentMethod.Trim() == string.Empty) {
                ShowMessage(DialogType.Caution, string.Format(Lang.msgPaymentMethodError));
                return false;
            } else if (string.IsNullOrEmpty(ActionBookingAirTicketResultData.pBookingAirTicketResult.wChangeTicket) || ActionBookingAirTicketResultData.pBookingAirTicketResult.wChangeTicket.Trim() == string.Empty) {
                ShowMessage(DialogType.Caution, string.Format(Lang.msgTicketChangePolicyError));
                return false;
            }
            return true;
        }

        private bool ValidateBooking() {
            if (!ValidateCommonBookingObject())
                return false;
            if (!new[] { "P", "CL", "UQ", "RF" }.Contains(ActionBookingAirTicketResultData?.pBookingAirTicketResult?.wBookingStatus ?? "P")) {
                if (!ValidateAirBookingObject())
                    return false;
                else if (!ValidateRoutes())
                    return false;
            }

            //所有客户都已经取消或退款
            //没有客户资料，set false
            bool isAllPassengerRefundOrCancel = this.PassengerInfoListData?.Any() == true && this.PassengerInfoListData.ToList().TrueForAll(item => (item.wPassengerBookingStatus == "RF" || item.wPassengerBookingStatus == "CL") && !string.IsNullOrWhiteSpace(item.wCancelReasonCd));
            //如果小单没有全部填写取消/退款原因，大单必填原因
            if (!isAllPassengerRefundOrCancel && !(UCDebitDateVM.ValidateCancelStatus(ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus, Lang.wBookingAirTicket))) {
                return false;
            }

            SetBookingDetailObject();
            SetBookingAirDatailObject();
            SetTicketCollectionDetailObject();
            return true;
        }

        private bool ValidateCommonBookingObject() {
            if (!ValidateAutoComplete()) return false;

            if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDebitStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingAirTicket, " " + Lang.wDebitServiceCounter)));
                return false;
            } else if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wReqStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingAirTicket, " " + Lang.wStrCntRequestedForBooking)));
                return false;
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingAirTicket, " " + Lang.wAccountRequest)));
                return false;
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingAirTicket, " " + Lang.wDebitAccount)));
                return false;
            }

            string tempStatus = ActionBookingAirTicketResultData.pBookingAirTicketResult?.wBookingStatus;
            if (tempStatus != "" && tempStatus != "P" && tempStatus != "RF" && tempStatus != "UQ" && tempStatus != "CL") {
                //确认消费时要check確認戶主/授權人
                if (ActionBookingAirTicketResultData.pBookingAirTicketResult?.wBookingStatus == "C" && UcStrCounterAndAccountVM.UcAgentVM.AgentData?.wType == "AGENT" && string.IsNullOrEmpty(UcStrCounterAndAccountVM.cmbOwnerText)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingAirTicket, " " + Lang.wAccOwnerAuthorizer)));
                    return false;
                }
                if (PaymentMethod == "GC" && UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingAirTicket, " " + Lang.wStaffReqForBooking)));
                    return false;
                }

                if (string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDepartmentRequested) || UcStrCounterAndAccountVM.wDepartmentRequested.Trim() == string.Empty) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingAirTicket, " " + Lang.wDepReqForBooking)));
                    return false;
                } else if (UCDebitDateVM.wExpenseDateTime == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingAirTicket, " " + Lang.txtExpenseDateTime)));
                    return false;
                } else if (UCDebitDateVM.wDebitDate == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingAirTicket, " " + Lang.txtDebitDate)));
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
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingAirTicket, " " + Lang.wTravelPackage)));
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
            //活動代碼
            if (UcTravelPackageVM.SelectedEventCode == null && !string.IsNullOrEmpty(UcTravelPackageVM.EventCodeText)) {
                if (UcTravelPackageVM.EventCodeLst?.Count > 0) {
                    if (UcTravelPackageVM.EventCodeLst.Where(obj => obj.Title.ToString() == UcTravelPackageVM.EventCodeText.ToString()).FirstOrDefault() == null) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.msgEventCodeError));
                        return false;
                    }
                }
            }
            //航程
            if (UcRouteDetailsVM != null && UcRouteDetailsVM.AirRouteLst != null && UcRouteDetailsVM.AirRouteLst.Count > 0) {
                for (int i = 0; i < UcRouteDetailsVM.AirRouteLst.Count; i++) {
                    //出發機場
                    if (UcRouteDetailsVM.AirRouteLst[i].SelectedDepartureAirport == null) {
                        if (!string.IsNullOrWhiteSpace(UcRouteDetailsVM.AirRouteLst[i].DepartureAirportName) && __airportOptionsLst != null && __airportOptionsLst.Count > 0) {
                            if (__airportOptionsLst.Where(obj => obj.Title == UcRouteDetailsVM.AirRouteLst[i].DepartureAirportName).ToList().Count == 0) {
                                UcRouteDetailsVM.AirRouteLst[i].DepartureAirportName = string.Empty;
                                ShowMessage(DialogType.Warning, Lang.msgDepartureAirportError);
                                return false;
                            } else {
                                UcRouteDetailsVM.AirRouteLst[i].SelectedDepartureAirport = __airportOptionsLst.Where(dl => dl.Title == UcRouteDetailsVM.AirRouteLst[i].DepartureAirportName).FirstOrDefault();
                            }
                        } else if (!string.IsNullOrWhiteSpace(UcRouteDetailsVM.AirRouteLst[i].DepartureAirportName) && (__airportOptionsLst == null || __airportOptionsLst.Count == 0)) {
                            UcRouteDetailsVM.AirRouteLst[i].DepartureAirportName = string.Empty;
                            ShowMessage(DialogType.Warning, Lang.msgDepartureAirportError);
                            return false;
                        }
                    }
                    //抵達機場
                    if (UcRouteDetailsVM.AirRouteLst[i].SelectedArrivalAirport == null) {
                        if (!string.IsNullOrWhiteSpace(UcRouteDetailsVM.AirRouteLst[i].ArrivalAirportName) && __airportOptionsLst != null && __airportOptionsLst.Count > 0) {
                            if (__airportOptionsLst.Where(obj => obj.Title == UcRouteDetailsVM.AirRouteLst[i].ArrivalAirportName).ToList().Count == 0) {
                                UcRouteDetailsVM.AirRouteLst[i].ArrivalAirportName = string.Empty;
                                ShowMessage(DialogType.Warning, Lang.msgArrivalAirportError);
                                return false;
                            } else {
                                UcRouteDetailsVM.AirRouteLst[i].SelectedArrivalAirport = __airportOptionsLst.Where(dl => dl.Title == UcRouteDetailsVM.AirRouteLst[i].ArrivalAirportName).FirstOrDefault();
                            }
                        } else if (!string.IsNullOrWhiteSpace(UcRouteDetailsVM.AirRouteLst[i].ArrivalAirportName) && (__airportOptionsLst == null || __airportOptionsLst.Count == 0)) {
                            UcRouteDetailsVM.AirRouteLst[i].ArrivalAirportName = string.Empty;
                            ShowMessage(DialogType.Warning, Lang.msgArrivalAirportError);
                            return false;
                        }
                    }
                    //航機
                    if (UcRouteDetailsVM.AirRouteLst[i].SelectedAirline == null) {
                        if (!string.IsNullOrWhiteSpace(UcRouteDetailsVM.AirRouteLst[i].AirlineName) && __airLineList != null && __airLineList.Count > 0) {
                            if (__airLineList.Where(obj => obj.Title == UcRouteDetailsVM.AirRouteLst[i].AirlineName).ToList().Count == 0) {
                                UcRouteDetailsVM.AirRouteLst[i].AirlineName = string.Empty;
                                ShowMessage(DialogType.Warning, Lang.msgAirlineError);
                                return false;
                            } else {
                                UcRouteDetailsVM.AirRouteLst[i].SelectedAirline = __airLineList.Where(dl => dl.Title == UcRouteDetailsVM.AirRouteLst[i].AirlineName).FirstOrDefault();
                            }
                        } else if (!string.IsNullOrWhiteSpace(UcRouteDetailsVM.AirRouteLst[i].AirlineName) && (__airLineList == null || __airLineList.Count == 0)) {
                            UcRouteDetailsVM.AirRouteLst[i].AirlineName = string.Empty;
                            ShowMessage(DialogType.Warning, Lang.msgAirlineError);
                            return false;
                        }
                    }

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
            if (SelectedCollPoint == null) {
                if (!string.IsNullOrWhiteSpace(CollPointName) && TicketCollectionPointLst != null && TicketCollectionPointLst.Count > 0) {
                    if (TicketCollectionPointLst.Count(obj => obj.Title == CollPointName) == 0) {
                        CollPointName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgCollectionPointError);
                        return false;
                    } else {
                        SelectedCollPoint = TicketCollectionPointLst.FirstOrDefault(dl => dl.Title == CollPointName);
                    }
                } else if (!string.IsNullOrWhiteSpace(CollPointName) && (TicketCollectionPointLst == null || TicketCollectionPointLst.Count == 0)) {
                    CollPointName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgCollectionPointError);
                    return false;
                }
            }

            return true;
        }

        private bool ValidateRoutes() {
            bool _isValid = true;
            foreach (var item in UcRouteDetailsVM.AirRouteLst) {
                if (item.wDepartureAirportRid < 1) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingAirTicket, " " + Lang.wDepartureAirport)));
                    _isValid = false;
                } else if (item.wArrivalAirportRid < 1) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingAirTicket, " " + Lang.wArrivalAirport)));
                    _isValid = false;
                } else if (item.wDepartureAirportRid == item.wArrivalAirportRid) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgFieldACannotMatchFieldB, string.Concat(Lang.wBookingAirTicket, Lang.wArrivalAirport), string.Concat(Lang.wDepartureAirport)));
                    _isValid = false;
                }
                //} else if (item.wTakeOffDt >= item.wArrivalDt) {
                //    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgFieldATimeLessThanFieldBTime, string.Concat(Lang.wBookingAirTicket, Lang.wArrivalTime), string.Concat(Lang.wDepartureDateTime)));
                //    _isValid = false;
                //}
            }

            return _isValid;
        }

        private void VerifyAndBindSMSActionInfo(long pRowID, UcPassengerInfoModel pChangeData, UcPassengerInfoModel pOrgData, GetPassengerDetailsByBookingId_BookingResult pOrgDtlData, List<UcAirTicketRouteModel> pOrgAirTicketRouteData) {
            string _action = "";
            bool _isChange = false;

            if (__isPassengerInfoCO) {
                _action = "CO";
            } else if (__isPassengerInfoRF) {
                _action = "RF";
            } else if (__isPassengerInfoWT) {
                _action = "WT";
            } else {
                foreach (var rout in pChangeData.AirTicketRoutesResultList.OrderBy(x => x.wLine)) {
                    UcAirTicketRouteModel _orgRoute = pOrgAirTicketRouteData.FirstOrDefault(item => item.wLine == rout.wLine);
                    if (_orgRoute != null) {
                        if (_orgRoute.wDepartureAirportRid != rout.wDepartureAirportRid || _orgRoute.wArrivalAirportRid != rout.wArrivalAirportRid ||
                            _orgRoute.wTakeOffDt != rout.wTakeOffDt || _orgRoute.wClassCd != rout.wClassCd ||
                            _orgRoute.wFlightType != rout.wFlightType || _orgRoute.wDepartFlightNo != rout.wDepartFlightNo ||
                            _orgRoute.wDepartureTerminal != rout.wDepartureTerminal || _orgRoute.wAirline != rout.wAirline ||
                            _orgRoute.wPNRNo != rout.wPNRNo) {
                            _isChange = true;
                            break;
                        }
                    } else {
                        _isChange = false;
                        break;
                    }
                }
                if (_isChange)
                    _action = "CO";
            }
            if (!string.IsNullOrEmpty(_action)) {
                if (ChangePassengerActionLst == null || !ChangePassengerActionLst.Any(q => q.RowID == pRowID)) {
                    // Add
                    ChangePassengerActionLst.Add(new AirTicketChangeModel { wChangeActionType = _action, RowID = pRowID });
                } else {
                    // update
                    ChangePassengerActionLst.Where(q => q.RowID == pRowID).Foreach(r => r.wChangeActionType = _action);
                }
            }
        }

        private bool VerifyClientStatus(string pStatusCode) {
            if (PassengerInfoListData?.FirstOrDefault(x => x.wPassengerBookingStatus == "CO") != null) {
                ShowMessage(DialogType.Information, Lang.msgPassChangeOrderValidation);
                return false;
            }

            return true;
        }

        private void SetDefualtValue(ActionBookingAirTicketRt rt) {
            if (new[] { "P", "CL", "UQ", "RF" }.Contains(rt.pBookingAirTicketResult.wBookingStatus ?? "P")) {
                rt.pBookingResult.wReqDepartment = rt.pBookingResult.wReqDepartment ?? "0";
                rt.pBookingAirTicketResult.wPaymentMethod = rt.pBookingAirTicketResult.wPaymentMethod ?? "DA";
                rt.pBookingAirTicketResult.wFlightType = rt.pBookingAirTicketResult.wFlightType ?? "ONEWAY";

                rt.pBookingAirTicketResult.wChangeTicket = rt.pBookingAirTicketResult.wChangeTicket ?? "H";
                rt.pBookingAirTicketResult.wIsRefund = rt.pBookingAirTicketResult.wIsRefund == ' ' ? 'N' : rt.pBookingAirTicketResult.wIsRefund;
            }
        }

        private void Refund() {
            StatusCoOrdination(ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus, "RF");
            ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus = "RF";
            StatusName = "RF";
            UCDebitDateVM.Status = "RF";

            ActionBookingAirTicketResultData.pBookingResult.wCancelDt = DateTime.Now.Date;
            ActionBookingAirTicketResultData.pBookingResult.wCancelDebitDt = DateTime.Now.Date;
            UCDebitDateVM.wCancelDate = ActionBookingAirTicketResultData.pBookingResult.wCancelDt;
            UCDebitDateVM.wCancelDebitDate = ActionBookingAirTicketResultData.pBookingResult.wCancelDebitDt.GetValueOrDefault(DateTime.Now.Date);
            ActionBookingAirTicketResultData.pBookingResult.wCancelBy = LoginInfo.wUserRid.GetValueOrDefault(0);
            ActionBookingAirTicketResultData.pBookingResult.wCancelReasonCd = UCDebitDateVM.wCancelReason;
            ActionBookingAirTicketResultData.pBookingResult.wOtherReason = UCDebitDateVM.wOtherReason ?? string.Empty;
            UCDebitDateVM.IsCancelVisible = true;
            UCDebitDateVM.IsCancelDebitVisible = true;
            __isPassengerInfoRF = true;
        }

        private async Task SetAirTicketRoute(GetBookingAirTicketResult _result) {
            var _rt = new GetAirTicketRouteLstRt() {
                pType = "AIRTICKET",
                pBookingRid = _result.wBookingRid,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = await Task.Factory.StartNew(() => __repository.GetAirTicketRouteLst(_rt));
            if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                ActionBookingAirTicketResultData.pAirTicketRoutessResult = _rp.wLst;
            }
        }
        #endregion PRIVATE FUNCTIONS
    }
}