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
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace CRM.Booking.ViewModel {

    public class BookingCheckInDtlViewModel : BookingBase {
        #region CLEANUP
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucTravelPackageVM != null) {
                __ucTravelPackageVM.Cleanup();
            }

            if (__ucAdditionalExpensesLstVM != null) {
                __ucAdditionalExpensesLstVM.PropertyChanged -= UcAdditionalExpensesLstVM_PropertyChanged;
                __ucAdditionalExpensesLstVM.Cleanup();
            }

            if (__ucStrCounterAndAccountVM != null) {
                __ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged -= UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                __ucStrCounterAndAccountVM.PropertyChanged -= UcStrCounterAndAccountVM_PropertyChanged;
                __ucStrCounterAndAccountVM.Cleanup();
            }

            if (__ucDebitDateVM != null) {
                __ucDebitDateVM.PropertyChanged -= UcDebitDateVM_PropertyChanged;
                __ucDebitDateVM.Cleanup();
            }

            if (__ucTaskSheetLstVM != null) {
                __ucTaskSheetLstVM.PropertyChanged -= UcTaskSheetLstVM_PropertyChanged;
                __ucTaskSheetLstVM.Cleanup();
                __ucTaskSheetLstVM = null;
            }

            if (__ucBookingRelatedExpTranLstVM != null)
                __ucBookingRelatedExpTranLstVM.PropertyChanged -= UcBookingRelatedExpTranLstVM_PropertyChanged;

            if (__ucDocumentLstVM != null)
                __ucDocumentLstVM.PropertyChanged -= UcDocumentLstVM_PropertyChanged;

            #region Booking Related Expenses Transaction
            if (__ucBookingRelatedExpTranLstVM != null) {
                __ucBookingRelatedExpTranLstVM.Cleanup();
                __ucBookingRelatedExpTranLstVM = null;
            }
            #endregion Booking Related Expenses Transaction

            if (__ucCashTransferVM != null) {
                __ucCashTransferVM.PropertyChanged -= UcCashTransferVM_PropertyChanged;
                __ucCashTransferVM.Cleanup();
                __ucCashTransferVM = null;
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BookingCheckInDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private bool __isFirstLoad = true;
        private IBookingRepository __repository;
        private SetBookingResult __oldBookingResultData;
        private GetCheckInServiceResult __oldCheckInServiceData;
        private SetTicketCollectionResult __oldTicketCollectionResultData;
        private ObservableCollection<SeteVoucherResult> __oldVoucherLst;
        private readonly string __additionalExpEditToken;
        private readonly string __additionalExpToken;
        private string __nonceGuid = Guid.NewGuid().ToString();
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        private UcAdditionalExpensesLstViewModel __ucAdditionalExpensesLstVM;
        public UcAdditionalExpensesLstViewModel UcAdditionalExpensesLstVM {
            get {
                if (__ucAdditionalExpensesLstVM == null) {
                    __ucAdditionalExpensesLstVM = new UcAdditionalExpensesLstViewModel();
                    __ucAdditionalExpensesLstVM.PropertyChanged += UcAdditionalExpensesLstVM_PropertyChanged;
                    __ucAdditionalExpensesLstVM.wOtherExpText = Lang.wAddExp;
                    __ucAdditionalExpensesLstVM.AddAdditonalExpensesCmd = new RelayCommand(() => AdditionalDetailsCmd());
                    __ucAdditionalExpensesLstVM.EditAdditionalExpCmd = new RelayCommand<object>((param) => EditAdditonalExpenseDetails(param));
                    __ucAdditionalExpensesLstVM.DeleteAdditionalExpCmd = new RelayCommand<object>((param) => DeleteAdditonalExpenseDetails(param));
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

        private UcStrCounterAndAccountViewModel __ucStrCounterAndAccountVM;
        public UcStrCounterAndAccountViewModel UcStrCounterAndAccountVM {
            get {
                //Load when using control
                if (__ucStrCounterAndAccountVM == null) {
                    __ucStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Visible, false, false);
                    __ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged += UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                    __ucStrCounterAndAccountVM.PropertyChanged += UcStrCounterAndAccountVM_PropertyChanged;
                }

                return __ucStrCounterAndAccountVM;
            }
        }

        //UC TaskSheetLst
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

        private UcPassengerInfoModel _ucPassengerInfoModelData;
        public UcPassengerInfoModel UcPassengerInfoModelData {
            get { return _ucPassengerInfoModelData; }
            set { Set(() => UcPassengerInfoModelData, ref _ucPassengerInfoModelData, value); }
        }

        private AdditionalExpensesDetails __additionalExpense;
        public AdditionalExpensesDetails AdditionalExpense {
            get { return __additionalExpense; }
            set { Set(() => AdditionalExpense, ref __additionalExpense, value); }
        }

        // Property for get set CheckIn Service Result Data.
        private ActionCheckInServiceRt __actionCheckInServiceDtlResult;
        public ActionCheckInServiceRt ActionCheckInServiceDtlResultData {
            get { return __actionCheckInServiceDtlResult; }
            set { Set(() => ActionCheckInServiceDtlResultData, ref __actionCheckInServiceDtlResult, value); }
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

        private bool __isCurrencyEnable;
        public bool IsCurrencyEnable {
            get { return __isCurrencyEnable; }
            set { Set(() => IsCurrencyEnable, ref __isCurrencyEnable, value); }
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

        //#needModify#no more use
        private bool __isEnableCancelGroup;
        public bool IsEnableCancelGroup {
            get { return __isEnableCancelGroup; }
            set { Set(() => IsEnableCancelGroup, ref __isEnableCancelGroup, value); }
        }

        private bool __isEnableCancelReason;
        public bool IsEnableCancelReason {
            get { return __isEnableCancelReason; }
            set { Set(() => IsEnableCancelReason, ref __isEnableCancelReason, value); }
        }

        private bool __isExpAmtEnable;
        public bool IsExpAmtEnable {
            get { return __isExpAmtEnable; }
            set { Set(() => IsExpAmtEnable, ref __isExpAmtEnable, value); }
        }

        private bool __isGridEnable;
        public bool IsGridEnable {
            get { return __isGridEnable; }
            set { Set(() => IsGridEnable, ref __isGridEnable, value); }
        }

        private bool __isNotCancelled;
        public bool IsNotCancelled {
            get { return __isNotCancelled; }
            set { Set(() => IsNotCancelled, ref __isNotCancelled, value); }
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

        private bool __isRemarkEnable;
        public bool IsRemarkEnable {
            get { return __isRemarkEnable; }
            set { Set(() => IsRemarkEnable, ref __isRemarkEnable, value); }
        }

        private bool __isTicketCollectedEnable;
        public bool IsTicketCollectedEnable {
            get { return __isTicketCollectedEnable; }
            set { Set(() => IsTicketCollectedEnable, ref __isTicketCollectedEnable, value); }
        }

        private bool __isTicketCollectionEnabled;
        public bool IsTicketCollectionEnabled {
            get { return __isTicketCollectionEnabled; }
            set { Set(() => IsTicketCollectionEnabled, ref __isTicketCollectionEnabled, value); }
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

        private bool __isCheckInServiceId;
        private bool IsCheckInServiceId {
            get { return __isCheckInServiceId; }
            set { Set(() => IsCheckInServiceId, ref __isCheckInServiceId, value); }
        }

        private bool __isPaymentMethod_DC = true;
        public bool IsPaymentMethod_DC {
            get { return __isPaymentMethod_DC; }
            set { Set(() => IsPaymentMethod_DC, ref __isPaymentMethod_DC, value); }
        }

        private decimal __unitPrice;
        public decimal UnitPrice {
            get { return __unitPrice; }
            set { Set(() => UnitPrice, ref __unitPrice, value); }
        }

        private decimal? __totalAmount;
        public decimal? TotalAmount {
            get { return __totalAmount; }
            set {
                Set(() => TotalAmount, ref __totalAmount, value);
                SetExpAmt();
            }
        }

        private GetAirticketDetailsByOrderNoResult __getAirticketDetailsResult;
        public GetAirticketDetailsByOrderNoResult GetAirticketDetailsResult {
            get { return __getAirticketDetailsResult; }
            set { Set(() => GetAirticketDetailsResult, ref __getAirticketDetailsResult, value); }
        }

        private GetBookingResult __BookingResultData;
        public GetBookingResult BookingResultData {
            get { return __BookingResultData; }
            set { Set(() => BookingResultData, ref __BookingResultData, value); }
        }

        private GetCheckInServiceResult __checkInServiceResultData;
        public GetCheckInServiceResult CheckInServiceResultData {
            get { return __checkInServiceResultData; }
            set { Set(() => CheckInServiceResultData, ref __checkInServiceResultData, value); }
        }

        private GetDocumentByRefTable_ShareRt __getDocumentByRefTableRt;
        public GetDocumentByRefTable_ShareRt GetDocumentByRefTableRt {
            get { return __getDocumentByRefTableRt ?? (__getDocumentByRefTableRt = UcDocumentLstVM.GetDocumentByRefTableRt); }
        }

        private GetTaskSheetLst_Base_ShareRt __taskSheetLstRt;
        public GetTaskSheetLst_Base_ShareRt TaskSheetLstRt {
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstVM.TaskSheetLstRt); }
        }

        private GetTicketCollectionByBookingRidResult __TicketCollectionResultData;
        public GetTicketCollectionByBookingRidResult TicketCollectionResultData {
            get { return __TicketCollectionResultData; }
            set { Set(() => TicketCollectionResultData, ref __TicketCollectionResultData, value); }
        }

        private int __quantity;
        public int Quantity {
            get { return __quantity; }
            set { Set(() => Quantity, ref __quantity, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private ObservableCollection<GetPassengerByBookingRidResult> __passengerLst;
        public ObservableCollection<GetPassengerByBookingRidResult> PassengerLst {
            get { return __passengerLst ?? (__passengerLst = new ObservableCollection<GetPassengerByBookingRidResult>()); }
            set { Set(() => PassengerLst, ref __passengerLst, value); }
        }

        private AirportSuggestionProvider __airportProvider;
        public AirportSuggestionProvider AirportProvider {
            get { return __airportProvider; }
            private set { Set(() => AirportProvider, ref __airportProvider, value); }
        }

        private ObservableCollection<Option> __airportLst;
        public ObservableCollection<Option> AirportLst {
            get { return __airportLst; }
            set {
                Set(() => AirportLst, ref __airportLst, value);
                this.AirportProvider = new AirportSuggestionProvider(value);
            }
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

        private CheckInSupplierSuggestionProvider __supplierProvider;
        public CheckInSupplierSuggestionProvider SupplierProvider {
            get { return __supplierProvider; }
            private set { Set(() => SupplierProvider, ref __supplierProvider, value); }
        }

        private ObservableCollection<Option> __supplierLst;
        public ObservableCollection<Option> SupplierLst {
            get { return __supplierLst; }
            set {
                Set(() => SupplierLst, ref __supplierLst, value);
                this.SupplierProvider = new CheckInSupplierSuggestionProvider(value);
            }
        }

        private CheckInTicketCollPointSuggestionProvider __tcpProvider;
        public CheckInTicketCollPointSuggestionProvider TCPProvider {
            get { return __tcpProvider; }
            private set { Set(() => TCPProvider, ref __tcpProvider, value); }
        }

        private ObservableCollection<Option> __ticketCollectionPointLst;
        public ObservableCollection<Option> TicketCollectionPointLst {
            get { return __ticketCollectionPointLst; }
            set {
                Set(() => TicketCollectionPointLst, ref __ticketCollectionPointLst, value);
                this.TCPProvider = new CheckInTicketCollPointSuggestionProvider(value);
            }
        }

        private ObservableCollection<SeteVoucherResult> __removeVoucherLst;
        public ObservableCollection<SeteVoucherResult> RemoveVoucherLst {
            get { return __removeVoucherLst; }
            set { Set(() => RemoveVoucherLst, ref __removeVoucherLst, value); }
        }

        // Voucher List
        private ObservableCollection<SeteVoucherResult> __voucherLst;
        public ObservableCollection<SeteVoucherResult> VoucherLst {
            get { return __voucherLst; }
            set { Set(() => VoucherLst, ref __voucherLst, value); }
        }

        private bool __isArrivalTimeToG15nG16Valid = true;
        public bool IsArrivalTimeToG15nG16Valid {
            get { return __isArrivalTimeToG15nG16Valid; }
            set { Set(() => IsArrivalTimeToG15nG16Valid, ref __isArrivalTimeToG15nG16Valid, value); }
        }

        private Option __selectedCollPoint;
        public Option SelectedCollPoint {
            get { return __selectedCollPoint; }
            set {
                Set(() => SelectedCollPoint, ref __selectedCollPoint, value);
                if (ActionCheckInServiceDtlResultData != null && ActionCheckInServiceDtlResultData.pTicketCollectionResult != null) {
                    ActionCheckInServiceDtlResultData.pTicketCollectionResult.wTicCollPoint = value != null ? value.Key : string.Empty;
                    SelectedCollPointAddress = value != null ? value.wDescr : string.Empty;
                }
            }
        }

        private string __selectedCollPointAddress;
        public string SelectedCollPointAddress {
            get { return __selectedCollPointAddress; }
            set { Set(() => SelectedCollPointAddress, ref __selectedCollPointAddress, value); }
        }

        private Option __selectedDepartAirport;
        public Option SelectedDepartAirport {
            get { return __selectedDepartAirport; }
            set {
                Set(() => SelectedDepartAirport, ref __selectedDepartAirport, value);
                DepartAirport = value != null ? value.Key : string.Empty;
            }
        }

        private Option __selectedDestination;
        public Option SelectedDestination {
            get { return __selectedDestination; }
            set {
                Set(() => SelectedDestination, ref __selectedDestination, value);
                Destination = value != null ? value.Key : string.Empty;
            }
        }

        private Option __selectedSupplier;
        public Option SelectedSupplier {
            get { return __selectedSupplier; }
            set {
                Set(() => SelectedSupplier, ref __selectedSupplier, value);
                if (ActionCheckInServiceDtlResultData != null && ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult != null) {
                    if (value != null) { ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wSupplier = long.Parse(value.Key); }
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

        private string __createdBy = LoginInfo.wUserId;
        public string CreatedBy {
            get { return __createdBy; }
            set { Set(() => CreatedBy, ref __createdBy, value); }
        }

        private string __departAirport;
        public string DepartAirport {
            get { return __departAirport; }
            set { Set(() => DepartAirport, ref __departAirport, value); }
        }

        private string __destination;
        public string Destination {
            get { return __destination; }
            set { Set(() => Destination, ref __destination, value); }
        }

        private string __flightNo;
        public string FlightNo {
            get { return __flightNo; }
            set { Set(() => FlightNo, ref __flightNo, value); }
        }

        private string __passangerPhoneNo;
        public string PassangerPhoneNo {
            get { return __passangerPhoneNo; }
            set {
                //string _pattern = @"\+{1}([0-9]{1,3})-[0-9]*$\;?";
                string _pattern1 = "^[0-9]*$";
                //if (string.IsNullOrEmpty(value) || Regex.IsMatch(value, _pattern) && value.TakeWhile(c => c == '+').Count() == 1) {
                //    Set(() => PassangerPhoneNo, ref __passangerPhoneNo, value);
                if (string.IsNullOrEmpty(value) || Regex.IsMatch(value, _pattern1)) {
                    Utils.SetTelCountryCode(ref value);
                }
                Set(() => PassangerPhoneNo, ref __passangerPhoneNo, value);
            }
        }

        private string __paymentMethod;
        public string PaymentMethod {
            get { return __paymentMethod; }
            set {
                Set(() => PaymentMethod, ref __paymentMethod, value);

                if (PaymentMethod == "GC" || PaymentMethod == "GC0") {
                    IsVisPaymentMethod_GC = Visibility.Visible;
                    IsVisPaymentMethod_DC = Visibility.Collapsed;
                } else if (PaymentMethod == "DC") {
                    IsVisPaymentMethod_DC = Visibility.Visible;
                    IsVisPaymentMethod_GC = Visibility.Collapsed;
                } else {
                    IsVisPaymentMethod_GC = Visibility.Collapsed;
                    IsVisPaymentMethod_DC = Visibility.Collapsed;
                    if (!IsInitState)
                        SelectedGiftReasonCd = "";
                }

                SetExpAmt();
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wPaymentMethod = PaymentMethod;
            }
        }

        private string __receiptNo = string.Empty;
        public string ReceiptNo {
            get { return __receiptNo; }
            set { Set(() => ReceiptNo, ref __receiptNo, value); }
        }

        private string __relatedOrderNo = string.Empty;
        public string RelatedOrderNo {
            get { return __relatedOrderNo; }
            set {
                if (__relatedOrderNo != value && !__isFirstLoad) {
                    LoadAirTicketDetails(value);
                }
                Set(() => RelatedOrderNo, ref __relatedOrderNo, value);
            }
        }

        private string __selectedGiftReasonCd = string.Empty;
        public string SelectedGiftReasonCd {
            get { return __selectedGiftReasonCd; }
            set { Set(() => SelectedGiftReasonCd, ref __selectedGiftReasonCd, value); }
        }

        private string __status;
        public string Status {
            get { return __status; }
            set {
                Set(() => Status, ref __status, value);
                if (Status == "CL" || Status == "RF" || Status == "UQ") {
                    if (!ActionCheckInServiceDtlResultData.pBookingResult.wCancelDt.HasValue) {
                        ActionCheckInServiceDtlResultData.pBookingResult.wCancelDt = DateTime.Now.Date;
                        UcDebitDateVM.wCancelDate = DateTime.Now.Date;
                        if (Status == "RF")
                            UcDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
                    }
                    UcDebitDateVM.wCancelReason = ActionCheckInServiceDtlResultData.pBookingResult.wCancelReasonCd;
                    UcDebitDateVM.wOtherReason = ActionCheckInServiceDtlResultData.pBookingResult.wOtherReason;
                    //LockUnlockProperty(Status);
                } else if (Status == "C") {
                    IsEnable = false;
                    IsPaymentMethod_DC = false;
                    IsReceiptShow = false;
                }
            }
        }

        private string __ticketNo;
        public string TicketNo {
            get { return __ticketNo; }
            set { Set(() => TicketNo, ref __ticketNo, value); }
        }

        //#needModify#no more use
        private string __isVisibleDateCtr;
        public string IsVisibleDateCtr {
            get { return __isVisibleDateCtr; }
            set { Set(() => IsVisibleDateCtr, ref __isVisibleDateCtr, value); }
        }

        private string __supplierName;
        public string SupplierName {
            get { return __supplierName; }
            set { Set(() => SupplierName, ref __supplierName, value); }
        }

        private string __destinationName;
        public string DestinationName {
            get { return __destinationName; }
            set { Set(() => DestinationName, ref __destinationName, value); }
        }

        private string __departAirportName;
        public string DepartAirportName {
            get { return __departAirportName; }
            set { Set(() => DepartAirportName, ref __departAirportName, value); }
        }

        private string __collPointName;
        public string CollPointName {
            get { return __collPointName; }
            set { Set(() => CollPointName, ref __collPointName, value); }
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

        private ICommand __copyOrder;
        public ICommand CopyOrder {
            get { return __copyOrder ?? (__copyOrder = new RelayCommand<object>((param) => CopyOrderData(param))); }
        }

        private ICommand __openRelatedCashTransferCommand;
        public ICommand OpenRelatedCashTransferCommand {
            get { return __openRelatedCashTransferCommand ?? (__openRelatedCashTransferCommand = new RelayCommand(() => OpenRelatedCashTransfer())); }
        }
        #endregion

        #region CONSTRUCTOR
        public BookingCheckInDtlViewModel(IBookingRepository pRepository) {
            __additionalExpToken = "ADDITIONALEXPENSEDTL";
            __additionalExpEditToken = "ADDITIONALEXPENSEDTLEDITCHK";
            __repository = pRepository;
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.BOOKINGCHECKINDTLVIEW;
            ModuleTitle = "BOOKINGCHECKINDTLVIEW";
            TitleName = Lang.typeBookingCheckInSvcDtl_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
            UcStrCounterAndAccountVM.IsUpdate = false;
            UcStrCounterAndAccountVM.LoadData(false);
            UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;
            UcStrCounterAndAccountVM.IsUpdate = false;

            RemoveVoucherLst = new ObservableCollection<SeteVoucherResult>();
            ActionCheckInServiceDtlResultData = new ActionCheckInServiceRt() { bIp = LoginInfo.wCurrentIp };
            ActionCheckInServiceDtlResultData.pBookingResult = new SetBookingResult();
            ActionCheckInServiceDtlResultData.pBookingResult.wCrtDt = RollsMary.Share.Utils.Now;
            ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult = new GetCheckInServiceResult();
            ActionCheckInServiceDtlResultData.pTicketCollectionResult = new SetTicketCollectionResult();

            await this.LoadDropDownData();

            if (ParamIn.bActionType == ActionType.UPDATE) {
                //工作日誌、不達標【相關訂務】、消费券： pBookingRid = ParamIn.bRowID;
                long pBookingRid = ParamIn.bRowID;

                bool hasError = await this.LoadData(pBookingRid);

                if (hasError) {
                    base.PopupClose();
                    return;
                }
            }

            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                if (ParamIn.bPageActionType?.ToString() == "CheckInServiceTravelPackage") {
                    var _actionBookingTravelPkgResultData = (ParamIn.bData as ActionBookingTravelPkgRt);
                    if (_actionBookingTravelPkgResultData?.pBookingTravelPkgResult != null) {
                        UcTravelPackageVM.wTravePkgRid = _actionBookingTravelPkgResultData.pBookingTravelPkgResult.RowID.ToString();
                        ActionCheckInServiceDtlResultData.pBookingResult.wTravePkgRid = _actionBookingTravelPkgResultData.pBookingTravelPkgResult.RowID;
                        await UpdateBookingDetailsByTravelPackage(_actionBookingTravelPkgResultData);
                    }
                }
                UcStrCounterAndAccountVM.IsUser = true;
                Status = "P";
                UcStrCounterAndAccountVM.IsEnable = true;
                UcDebitDateVM.IsEnable = true;
                if (string.IsNullOrEmpty(PaymentMethod)) {
                    PaymentMethod = "DA";
                }
                UcDebitDateVM.wDebitDate = DateTime.Now.Date;
                UcDebitDateVM.wExpenseDateTime = DateTime.Now;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wCurrCode = "HKD";
                CheckInServiceResultData = new GetCheckInServiceResult();
                IsCurrencyEnable = true;
                IsEnable = true;
                IsReceiptShow = true;
                UcDebitDateVM.IsEnable = true;
                IsTicketCollectedEnable = true;
                IsGridEnable = false;
                IsExpAmtEnable = true;
                IsRemarkEnable = true;
                IsTicketCollectionEnabled = true;
                CheckInServiceResultData.wDepartDt = DateTime.Now; ;
                CheckInServiceResultData.wArrivalTimeToG15nG16 = DateTime.Now;
                CheckInServiceResultData.wArrivalDt = DateTime.Now;
                TotalAmount = 1000;
            } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                // To get Check-In Service list data.
                //暂时隐藏
                if (LoginInfo.RoleFunctionList.Any(q => q.wFunctionCd == FunctionCd && q.wActionType == "COPY")) {
                    IsShowCopy = Visibility.Visible;
                }

                GetDocumentByRefTableRt.pRefRID = CheckInServiceResultData.wBookingRid;
                GetDocumentByRefTableRt.pRefTable = "eBooking";

                #region Booking Related Expenses Transaction
                UcBookingRelatedExpTranVM.BookingRid = CheckInServiceResultData.wBookingRid;
                UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                UcBookingRelatedExpTranVM.Status = 'A';
                UcBookingRelatedExpTranVM.LoadData();
                #endregion

                UcDebitDateVM.Status = CheckInServiceResultData.wStatusCode;
                UcCashTransferVM.BookingRid = CheckInServiceResultData.wBookingRid;
                await UcCashTransferVM.LoadData();
                // 此句要放在 UcDebitDateVM.Status = CheckInServiceResultData.wStatusCode;后面，否则取消原因会出不来
                await LoadBookingDetailData();

                PaymentMethod = CheckInServiceResultData.wPaymentMethod;
                ReceiptNo = CheckInServiceResultData.wReceiptNo;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.RowID = CheckInServiceResultData.RowID;

                UpdateCheckinServiceBookingDetail(CheckInServiceResultData);
                SetDatePanel();

                //如果該條record是昨天createb，按金 = 0 ,訂單 = 處理中，按金日期= 昨天的日期，但今天再開的時候，就要自動update至今天的日期
                if (BookingResultData?.wDepositAmt == 0 && CheckInServiceResultData?.wBookingStatus == "P") {
                    BookingResultData.wDepositDebitDt = DateTime.Now.Date;
                    UcStrCounterAndAccountVM.wDepositDebitDate = DateTime.Now.Date;
                }
            } else if (ParamIn.bActionType.Equals(ActionType.COPY)) {
                //set control is enable
                UcStrCounterAndAccountVM.IsEnable = true;
                UcDebitDateVM.IsEnable = true;
                PaymentMethod = "DA";
                UcDebitDateVM.wExpenseDateTime = DateTime.Now;
                CheckInServiceResultData = new GetCheckInServiceResult();
                IsCurrencyEnable = true;
                IsEnable = true;
                IsReceiptShow = true;
                UcDebitDateVM.IsEnable = true;
                IsTicketCollectedEnable = true;
                IsGridEnable = true;
                IsExpAmtEnable = true;
                IsRemarkEnable = true;
                IsTicketCollectionEnabled = true;
                BookingResultData = new GetBookingResult();
                var copyActionCheckInServiceDtlResultData = (ParamIn.bData as ActionCheckInServiceRt);
                if (copyActionCheckInServiceDtlResultData != null) {
                    if (copyActionCheckInServiceDtlResultData.pBookingResult != null) {
                        //Load 场馆及户口
                        await LoadBookingDetailDataCopy(copyActionCheckInServiceDtlResultData);
                        //Load 旅游套票
                        UcTravelPackageVM.IsUseTravelPackage = copyActionCheckInServiceDtlResultData.pBookingResult.wUseTravelPkg == 'Y' ? true : false;
                        UcTravelPackageVM.wTravePkgRid = copyActionCheckInServiceDtlResultData.pBookingResult.wTravePkgRid.ToString();
                        UcTravelPackageVM.wEventCodeRid = copyActionCheckInServiceDtlResultData.pBookingResult.wEventCodeRid;
                        if (UcTravelPackageVM.EventCodeLst != null && UcTravelPackageVM.EventCodeLst.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0) {
                            UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.Where(obj => obj.Key == UcTravelPackageVM.wEventCodeRid.ToString()).FirstOrDefault();
                        }
                    }
                    //Load 预定资料
                    LoadAirTicketBookingDetailDataCopy(copyActionCheckInServiceDtlResultData);
                    //Load 取票
                    LoadTicketCollectionDataCopy(copyActionCheckInServiceDtlResultData);
                }
                Status = "P";
                Quantity = 0;
                ParamIn.bActionType = ActionType.INSERT;
            }

            if (string.IsNullOrEmpty(Status))
                Status = ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus;

            if (string.IsNullOrEmpty(ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.RowID.ToString()) || ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.RowID > 0) {
                this.IsCheckInServiceId = true;
            }

            KeepOldValues();

            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
               (string.Equals(this.BookingStatus, "P", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(this.BookingStatus, "A", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(this.BookingStatus, "I", StringComparison.OrdinalIgnoreCase)));

            if (ParamIn != null) {
                this.PageActionType = ParamIn.bActionType;

                if (UcStrCounterAndAccountVM != null)
                    UcStrCounterAndAccountVM.PageActionType = this.PageActionType;
            }

            if (BookingResultData?.RowID > 0) {
                TaskSheetLstRt.pRelatedRid = BookingResultData.RowID;
                TaskSheetLstRt.pRelatedType = "eBooking";
            }

            if (PaymentMethod == "DC" && UcCashTransferVM != null && UcCashTransferVM.CashTransferLst_UserControlData != null && UcCashTransferVM.CashTransferLst_UserControlData.Count > 0)
                IsPaymentMethod_DC = false;

            var _result = CRM.Share.Global.OptionLst.AirportLst.GetAirportLst(isIncludeTerminate: true);
            SelectedDestination = _result?.FirstOrDefault(dl => dl.Key == CheckInServiceResultData?.wDestination);
            SelectedDepartAirport = _result?.FirstOrDefault(dl => dl.Key == CheckInServiceResultData?.wDepartAirport);

            if (!string.IsNullOrWhiteSpace(TicketCollectionResultData?.wTicCollPoint)) {
                var _collPointLst = CRM.Share.Global.OptionLst.TicketCollectionPointLst.GetCheckInTicketCollectionPointLst(isIncludeTerminate: true);
                SelectedCollPoint = _collPointLst?.FirstOrDefault(item => item.Key == TicketCollectionResultData.wTicCollPoint);
            }

            if (CheckInServiceResultData?.wSupplier.ToString() != null) {
                var _supplierLst = CRM.Share.Global.OptionLst.TravelAgencyList.GetCheckInTravelAgencyLst(true);
                SelectedSupplier = _supplierLst.Where(dl => dl.Key == CheckInServiceResultData.wSupplier.ToString()).FirstOrDefault();
            }

            base.Preload();
            UcStrCounterAndAccountVM.IsInitState = false;
            __isFirstLoad = false;
            this.IsInitState = false;
            this.IsDirty = false;
            this.IsBusy = false;

        }

        protected override void PreCheckUpdateActionBar() {
            base.PreCheckUpdateActionBar();
            UpdateActionBarStausButtonHandler();

            if (TicketCollectionResultData?.wIsCollected == null)
                IsCollected = false;
            else
                IsCollected = true;

            TypeOfBooking = BookingType.CHECKINSERVICE;
            if (ActionCheckInServiceDtlResultData != null && ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult != null) {
                BookingStatus = ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus;
                LockUnlockProperty(ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus);
                if (ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus.Equals("RF")) {
                    UcDebitDateVM.IsEnableCancelDebitDate = false;
                }
            }
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                if (__oldCheckInServiceData != null) {
                    if (__oldCheckInServiceData.wOrderNo != ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wOrderNo ||
                        __oldCheckInServiceData.wNoOfBaggage != ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wNoOfBaggage ||
                        __oldCheckInServiceData.wVIPRoomPrice != ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wVIPRoomPrice ||
                        __oldCheckInServiceData.wVIPRoom != ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wVIPRoom ||
                        __oldCheckInServiceData.wCost != ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wCost ||
                        __oldCheckInServiceData.wSeatRequest != ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wSeatRequest ||
                        __oldCheckInServiceData.wPassengerName != ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wPassengerName ||
                        __oldCheckInServiceData.wCheckInRemarks != ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wCheckInRemarks ||
                        __oldCheckInServiceData.wRemark != ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wRemark)
                        IsDirty = true;
                }
            }
            if (!IsDirty) IsDirty = CompareTicketCollectionChanges();
            return base.Before_CloseCommand();
        }

        public override void Run_CancelCommand() {
            UpdatePassangerStatus("CL");
            Status = ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus = "CL";
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            UcDebitDateVM.Status = Status;
            ActionCheckInServiceDtlResultData.pBookingResult.wCancelDebitDt = DateTime.Now.Date;
            ActionCheckInServiceDtlResultData.pBookingResult.wCancelBy = (long)LoginInfo.wUserRid;
            ActionCheckInServiceDtlResultData.pBookingResult.wCancelDt = DateTime.Now.Date;
            UcDebitDateVM.IsCancelDebitVisible = false;
            UcDebitDateVM.IsCancelVisible = true;
            base.Run_CancelCommand();
        }

        public override void Run_ConfirmPaymentCommand() {
            string tempBookingStatus = ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus;
            ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus = "C";
            if (!ValidateCommonBookingObject()) {
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus = tempBookingStatus;
                return;
            } else if (!ValidateAirBookingObject()) {
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus = tempBookingStatus;
                return;
            } else if (!ValidateTicketCollectionObject()) {
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus = tempBookingStatus;
                return;
            }
            //取消按金金額
            ActionCheckInServiceDtlResultData.pBookingResult.wDepositAmt = 0;
            UcStrCounterAndAccountVM.wDepositAmt = 0;

            UpdatePassangerStatus("C");
            Status = ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus = "C";
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            UcDebitDateVM.IsOtherReasonVisible = false;
            UcDebitDateVM.IsCancelVisible = false;
            base.Run_ConfirmPaymentCommand();
        }

        public override async void Run_DelCommand() {
            try {
                GetCheckInServiceResult result = CheckInServiceResultData;
                ActionCheckInServiceDtlResultData = new ActionCheckInServiceRt() { bIp = LoginInfo.wCurrentIp };
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult = new GetCheckInServiceResult();
                SetCheckInServiceDetails(result);
                this.LoadVoucherDataCallback(await Task.Factory.StartNew(() => LoadVoucherData(result.wBookingRid)));
                ActionCheckInServiceDtlResultData.pVoucherLst = VoucherLst?.ToArray();
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wCrtDt = RollsMary.Share.Utils.Now;  //TO DO

                var _rt = ActionCheckInServiceDtlResultData;
                _rt.bActionType = 'D';
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;

                var _rp = await Task.Factory.StartNew(() => __repository.ActionCheckInService(_rt, ActionType.DELETE));
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Check-In Service  Delete", _rp.msg));
                } else {
                    base.Run_DelCommand();
                    base.Run_CloseCommand();
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Check-In Service  Delete", e.Message));
            }
        }

        public override void Run_RefundCommand() {
            UpdatePassangerStatus("RF");
            Status = ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus = "RF";
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            UcDebitDateVM.Status = Status;
            ActionCheckInServiceDtlResultData.pBookingResult.wCancelDebitDt = DateTime.Now.Date;
            UcDebitDateVM.wCancelDate = ActionCheckInServiceDtlResultData.pBookingResult.wCancelDt;
            UcDebitDateVM.wCancelDebitDate = ActionCheckInServiceDtlResultData.pBookingResult.wCancelDebitDt;
            ActionCheckInServiceDtlResultData.pBookingResult.wCancelBy = (long)LoginInfo.wUserRid;
            UcDebitDateVM.IsCancelVisible = true;
            UcDebitDateVM.IsCancelDebitVisible = true;
            UcDebitDateVM.IsEnable = true;

            //case :先Click取票，未Save，再Click退款，此时应该把取票的相关信息（「已取票」、「取票日期」、「經手人」）都清空，如果已经取票并Save，不清空
            if (!IsCollected) {
                TicketCollectionResultData.wTicCollPoint = null;
                TicketCollectionResultData.wIsCollected = null;
                TicketCollectionResultData.wCollDate = null;
                TicketCollectionResultData.wCollRemark = null;
                TicketCollectionResultData.wSeqNo = null;
                TicketCollectionResultData.wCrtBy = 0;
                TicketCollectionResultData.wUpdBy = 0;
                TicketCollectionResultData.wUpdDt = RollsMary.Share.Utils.Now;

                ActionCheckInServiceDtlResultData.pTicketCollectionResult.wIsCollected = TicketCollectionResultData.wIsCollected;
                ActionCheckInServiceDtlResultData.pTicketCollectionResult.wCollDate = TicketCollectionResultData.wCollDate;
                ActionCheckInServiceDtlResultData.pTicketCollectionResult.wUpdBy = 0;
                ActionCheckInServiceDtlResultData.pTicketCollectionResult.wUpdDt = RollsMary.Share.Utils.Now;
                SelectedCollPoint = null;
            }

            base.Run_RefundCommand();
        }

        public override bool Before_SaveCommand() {
            if (!ValidateBooking()) {
                return false;
            }

            string bookingStatus = ActionCheckInServiceDtlResultData?.pBookingCheckInServiceResult?.wBookingStatus ?? "P";
            if (bookingStatus == "C"
                && BookingResultData.wDepositAmt > 0
                && Convert.ToDateTime(UcDebitDateVM.wDebitDate).Date != Convert.ToDateTime(UcStrCounterAndAccountVM.wDepositDebitDate).Date) {
                if (MessageBox.Show(Lang.msg_DifferenceDates_IsSave, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                    return false;
                }
            }

            return base.Before_SaveCommand();
        }

        public async override void Run_SaveCommand() {
            if (!this.IsBusy) {
                try {
                    this.IsBusy = true;

                    if (await SaveBookingResults(base.UpdateUserRid.GetValueOrDefault(0)))
                        this.PreCheckUpdateActionBar();
                } catch (Exception ex) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(ParamIn.bActionType.ToString(), " " + ex.Message)));
                } finally {
                    IsBusy = false;
                }
                base.Run_SaveCommand();
            }
        }

        public override void Run_TicketCollectionCommand() {
            if (string.IsNullOrWhiteSpace(ActionCheckInServiceDtlResultData.pTicketCollectionResult.wTicCollPoint)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketCollection, " " + Lang.wTicketCollectionPoint)));
                return;
            }
            ActionCheckInServiceDtlResultData.pTicketCollectionResult.wIsCollected = "true";
            Status = ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus = "C";
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            IsTicketCollectionEnabled = true;
            IsTicketCollectedEnable = true;
            ActionCheckInServiceDtlResultData.pTicketCollectionResult.wCollDate = DateTime.Now;
            TicketCollectionResultData.wIsCollected = "true";
            ValidateTicketCollectionObject();
            UcDebitDateVM.IsOtherReasonVisible = false;
            UcDebitDateVM.IsCancelDebitVisible = false;
            UcDebitDateVM.IsCancelVisible = false;
        }

        public async override void Run_UnqualifiedCommand() {
            //取消按金的日期 不可早於 確認該筆按金時的日期
            if (BookingResultData != null && BookingResultData.wDepositAmt > 0 &&
                (Convert.ToDateTime(UcDebitDateVM.wDebitDate).Date < BookingResultData.wDepositDebitDt.Date)) {
                ShowMessage(DialogType.Caution, Lang.msgCancelDepositError);
                return;
            }
            if (this.BookingResultData?.RowID > 0) {
                var result = new GetUnqualifiedResult {
                    wAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount,
                    wBookingRid = BookingResultData.RowID,
                    wBookingType = "eBooking"
                };

                ModelBase _param = new ModelBase() { bData = result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.BOOKINGCHECKINDTLVIEW };
                CreatePopup(typeof(UnqualifiedDtlView), "", _param, true, ActionType.INSERT, true, false);
                if (_param.bRefNo == "UNQUILIFED" && _param.bRowID > 0) {
                    ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wUnqualifiedRid = _param.bRowID;
                    Set_CommandEnable(CommandLst.Ext1Command, false);
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                    Set_CommandEnable(CommandLst.Ext3Command, false);

                    UpdatePassangerStatus("CL");
                    ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus = "UQ";
                    UcStrCounterAndAccountVM.wDepositAmt = 0;
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    Status = "UQ";
                    UcDebitDateVM.Status = Status;
                    UcDebitDateVM.IsOtherReasonVisible = false;
                    UcDebitDateVM.IsCancelVisible = false;

                    result = _param.bData as GetUnqualifiedResult;
                    if (result?.wUpdBy > 0) {
                        // Save Result
                        await this.SaveBookingResults(result.wUpdBy);

                    }
                }
            }
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            IsAdditionalExpCancel = false;
            //   if (!pRtnType.Equals(PopupResultType.Cancel)) {
            if (pRtn != null && pRtn.bData != null && string.Equals(pFunctionCd, "UCVOUCHERLST") && ((string.IsNullOrEmpty(pRtn.bFunctionCd)) || (!pRtn.bFunctionCd.ToLower().Equals("additionalexpensedtl")))) {
                AddVoucherLstData(pRtn);
                if (VoucherLst != null && VoucherLst.Count > 0) {
                    ActionCheckInServiceDtlResultData.pVoucherLst = VoucherLst.ToArray();
                }
            }
            //  }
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
                    OnDeletePassengerInfoData(pParam.bData as GetPassengerByBookingRidResult);
                    break;

                case "VOUCHERLST":
                    OnDeleteVoucherData(pParam.bData as SeteVoucherResult);
                    break;
            }
        }

        #region Booking Receipt
        protected override long? BookingRefRid => this.CheckInServiceResultData?.wBookingRid;

        protected override GetBookingReceiptRt GetBookingReceiptRt() {
            return new GetBookingReceiptRt {
                FunctionCd = this.FunctionCd,
                CustomerName = this.UcStrCounterAndAccountVM.wOwnerName,
                CustomerPhone = this.UcStrCounterAndAccountVM.wOwnerAuthTelephone,
                CreateUsrName = this.CheckInServiceResultData.wCreatedByCName,
                ReceitNo = this.CheckInServiceResultData.wReferenceNumber,//發票單號為eBooking.wRefNo
                CurrencyType = this.CheckInServiceResultData.wCurrCode,
                PayMethod = this.PaymentMethodLst.FirstOrDefault(item => item.Key == this.PaymentMethod)?.Title?.Replace($"{this.PaymentMethod} - ", ""),
                Bookings = new BookingRt[] {
                    new BookingRt {
                        BookingRid = this.BookingRefRid,
                        BookingRefNo = this.CheckInServiceResultData.wReferenceNumber,
                        BookingType = Lang.typeCHECK_IN_SERVICE_Core,
                        UnitPrice = this.TotalAmount,
                        Quantity = 1,
                        DebitDate = this.UcDebitDateVM.wDebitDate,
                        Contents = new BookingCheckInInfo[] {
                            new BookingCheckInInfo {
                                BookerName =this.PassengerLst?.Any() == true ? string.Join("，", this.PassengerLst?.Select(item=> item.wCName)) : null,
                                FlightNo = this.FlightNo,
                                DeptName = DepartmentLst.OptionsForRealDept.FirstOrDefault(item => item.Key == this.CheckInServiceResultData.wReqDepartment)?.Title,
                                DateTime = this.CheckInServiceResultData.wDepartDt
                            }
                        }
                    }
                }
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

        private void UcDocumentLstVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDocumentLstViewModel" + "_" + e.PropertyName);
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

        private void UcTaskSheetLstVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcTaskSheetLstViewModel" + "_" + e.PropertyName);
        }

        private void UcTravelPackageVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "IsUseTravelPackage":
                    if (ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus == null || ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus == "P") {
                        if (__ucTravelPackageVM.IsUseTravelPackage) {
                            PaymentMethod = "TP";
                            ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wExpAmt = 0;
                        } else {
                            PaymentMethod = "DA";
                        }
                    }
                    break;
            }

            RaisePropertyChanged("UcTravelPackageViewModel" + "_" + e.PropertyName);
        }

        private void UcDebitDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDebitDateViewModel" + "_" + e.PropertyName);
        }
        #endregion EVENTS

        #region ASYNC CALLS
        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _paymentMethodLst = null;
                ObservableCollection<Option> _currencyLst = null;
                ObservableCollection<Option> _statusLst = null;
                ObservableCollection<Option> _giftReasonLst = null;
                ObservableCollection<Option> _supplierLst = null;
                ObservableCollection<Option> _airportLst = null;
                ObservableCollection<Option> _ticketCollectionPointLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _paymentMethodLst = Utils.GetLookupList("PAYMENT_TYPE"),
                        () => _currencyLst = Utils.GetLookupList("CURRENCY"),
                        () => _statusLst = Utils.GetLookupList("PRIVATE_PLANE_BOOKING_STATUS", true, false),
                        () => _giftReasonLst = Utils.GetLookupList(CRMConstant.GiftReason),
                        () => _supplierLst = this.LoadSupplier(),
                        () => _airportLst = this.LoadAirport(),
                        () => _ticketCollectionPointLst = this.LoadTicketCollectionPoint());
                });

                PaymentMethodLst = _paymentMethodLst;
                CurrencyLst = _currencyLst;
                StatusLst = _statusLst;
                GiftReasonLst = _giftReasonLst;
                SupplierLst = _supplierLst;
                AirportLst = _airportLst;
                TicketCollectionPointLst = _ticketCollectionPointLst;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> LoadSupplier() {
            return CRM.Share.Global.OptionLst.TravelAgencyList.GetCheckInTravelAgencyLst(false);
        }

        private ObservableCollection<Option> LoadAirport() {
            return CRM.Share.Global.OptionLst.AirportLst.GetAirportLst(isIncludeTerminate: false);
        }

        private ObservableCollection<Option> LoadTicketCollectionPoint() {
            return CRM.Share.Global.OptionLst.TicketCollectionPointLst.GetCheckInTicketCollectionPointLst(isIncludeTerminate: false);
        }

        private async Task<bool> LoadData(long pBookingRid) {
            bool hasError = false;

            if (pBookingRid > 0) {
                try {
                    GetBookingRp _bookingRp = null;
                    GetCheckInServiceRp _checkinServiceRp = null;


                    await Task.Factory.StartNew(() => {
                        Parallel.Invoke(
                            () => _bookingRp = this.LoadBookingData(pBookingRid),
                            () => _checkinServiceRp = this.LoadCheckInServiceData(pBookingRid));
                    });

                    if (!hasError)
                        hasError = this.LoadBookingDataCallback(_bookingRp);

                    if (!hasError)
                        hasError = this.LoadCheckInServiceDataCallback(_checkinServiceRp);

                    if (!hasError)
                        await this.LoadBookingRelatedData(pBookingRid);
                } catch (Exception e) {
                    hasError = true;
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wBookingTour, ParamIn.bActionType.ToString(), e.Message));
                }
            } else {
                hasError = true;
                ShowMessage(DialogType.Error, string.Format(Lang.txtBookingNoError, pBookingRid));
            }

            return hasError;
        }

        private async Task LoadBookingRelatedData(long pBookingRid) {
            GetVoucherByBookingRidRp _voucherRp = null;
            GetPassengerByBookingRidRp _passengerRp = null;
            GetAdditionalExpenseByBookingRidRp _addExpRp = null;
            GetTicketCollectionByBookingRidRp _ticketCollectionRp = null;

            await Task.Factory.StartNew(() => {
                Parallel.Invoke(
                    () => _voucherRp = this.LoadVoucherData(pBookingRid),
                    () => _passengerRp = this.LoadPassengerData(pBookingRid),
                    () => _addExpRp = this.LoadAdditionalExpenseData(pBookingRid),
                    () => _ticketCollectionRp = this.LoadTicketCollectionData(pBookingRid));
            });

            this.LoadVoucherDataCallback(_voucherRp);
            this.LoadPassengerDataCallback(_passengerRp);
            this.LoadAdditionalExpenseDataCallback(_addExpRp);
            this.LoadTicketCollectionDataCallback(_ticketCollectionRp);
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

        private GetCheckInServiceRp LoadCheckInServiceData(long pBookingRid) {
            var _rt = new GetCheckInServiceRt() {
                pBookingRid = pBookingRid,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetCheckinService(_rt);
        }

        private bool LoadCheckInServiceDataCallback(GetCheckInServiceRp _rp) {
            bool hasError = true;
            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        CheckInServiceResultData = _rp.wLst.FirstOrDefault();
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

        private GetVoucherByBookingRidRp LoadVoucherData(long pBookingRid) {
            var _rt = new GetVoucherByBookingRidRt() {
                pBookingRid = pBookingRid,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetVoucherByBookingRid(_rt);
        }

        private void LoadVoucherDataCallback(GetVoucherByBookingRidRp _rp) {
            if (_rp?.wLst?.Length > 0) {
                VoucherLst = new ObservableCollection<SeteVoucherResult>(_rp.wLst.Select(item => new SeteVoucherResult {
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
                }));

                __oldVoucherLst = new ObservableCollection<SeteVoucherResult>(VoucherLst);
            } else {
                VoucherLst = new ObservableCollection<SeteVoucherResult>();
                __oldVoucherLst = new ObservableCollection<SeteVoucherResult>();
            }
        }

        private GetTicketCollectionByBookingRidRp LoadTicketCollectionData(long pBookingRid) {
            var _rt = new GetTicketCollectionByBookingRidRt() {
                pBookingRid = pBookingRid,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetTicketCollectionByBookingRid(_rt);
        }

        private void LoadTicketCollectionDataCallback(GetTicketCollectionByBookingRidRp _rp) {
            if (_rp?.wLst?.Length > 0) {
                TicketCollectionResultData = _rp.wLst.FirstOrDefault();

                ActionCheckInServiceDtlResultData.pTicketCollectionResult.RowID = TicketCollectionResultData.RowID;
                ActionCheckInServiceDtlResultData.pTicketCollectionResult.wBookingRid = TicketCollectionResultData.wBookingRid;
                ActionCheckInServiceDtlResultData.pTicketCollectionResult.wTicCollPoint = TicketCollectionResultData.wTicCollPoint;
                ActionCheckInServiceDtlResultData.pTicketCollectionResult.wCollRemark = TicketCollectionResultData?.wCollRemark;

                if (!string.IsNullOrWhiteSpace(TicketCollectionResultData?.wTicCollPoint))
                    SelectedCollPoint = TicketCollectionPointLst?.FirstOrDefault(item => item.Key == TicketCollectionResultData.wTicCollPoint);

                if (string.Compare(TicketCollectionResultData.wIsCollected, "true", true) == 0) {
                    ActionCheckInServiceDtlResultData.pTicketCollectionResult.wCollDate = string.IsNullOrWhiteSpace(TicketCollectionResultData.wCollDateTime) ? TicketCollectionResultData.wCollDate : Convert.ToDateTime(TicketCollectionResultData.wCollDateTime);
                    ActionCheckInServiceDtlResultData.pTicketCollectionResult.wIsCollected = "true";
                    ActionCheckInServiceDtlResultData.pTicketCollectionResult.wCollStaff = TicketCollectionResultData.wCollStaff;
                }
            }
        }

        private GetPassengerByBookingRidRp LoadPassengerData(long pBookingRid) {
            var _rt = new GetPassengerByBookingRidRt() {
                pBookingRid = pBookingRid,
                pType = PASSENGER_TYPE.CHECKIN_SERVICE,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetPassengerByBookingRid(_rt);
        }

        private void LoadPassengerDataCallback(GetPassengerByBookingRidRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                _rp.wLst.Foreach(item => item.wPersonRole = SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType == "PERSON_ROLE" && x.wCode == item.wPersonRole.Trim())?.wTitle);
                PassengerLst = new ObservableCollection<GetPassengerByBookingRidResult>(_rp.wLst.GroupBy(item => item.RowID).SelectMany(group => new[] { group.FirstOrDefault() }, (group, value) => value));
                Quantity = PassengerLst.Count(item => item.wStatus == "A" && item.wPassengerBookingStatus != "DL");
            }
        }

        private GetAdditionalExpenseByBookingRidRp LoadAdditionalExpenseData(long pBookingRid) {
            var _rt = new GetAdditionalExpenseByBookingRidRt() {
                pBookingRid = pBookingRid,
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetAdditionalExpenseByBookingRid(_rt);
        }

        private async void LoadAdditionalExpenseDataCallback(GetAdditionalExpenseByBookingRidRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                var addExpLst = new List<AdditionalExpensesDetails>();

                foreach (var item in _rp.wLst) {
                    var addExpInfo = new AdditionalExpensesDetails();

                    addExpInfo.RowID = item.RowID;

                    addExpInfo.wDebitDate = item.wDebitDate;

                    addExpInfo.wDebitServiceCounter = item.wDebitServiceCounter;
                    addExpInfo.wDebitAccount = item.wDebitAccount;
                    addExpInfo.wDebitClient = item.wDebitClient;

                    addExpInfo.PaymentMethodName = item.PaymentMethodName;
                    addExpInfo.wExpenseTypeName = item.wExpenseTypeName;
                    addExpInfo.wExpenseSubtypeName = item.wExpenseSubtypeName;
                    addExpInfo.wStatusName = item.wStatusName;

                    addExpInfo.wTotalAmt = item.wTotalAmt;
                    addExpInfo.wOrderNo = item.wOrderNo;
                    addExpInfo.wBookingId = item.wBookingRid;
                    addExpInfo.wIsUseBlackCard = item.wIsUseBlackCard;
                    addExpInfo.wCost = item.wCost;
                    addExpInfo.wCrtBy = item.wCrtBy;
                    addExpInfo.wCrtDt = item.wCrtDt;
                    addExpInfo.wCurrcode = item.wCurrcode;
                    addExpInfo.wExpAmt = item.wExpAmt;
                    addExpInfo.wExpenseSubtype = item.wExpenseSubtype;
                    addExpInfo.wExpenseType = item.wExpenseType;
                    addExpInfo.wPaymentMethod = item.wPaymentMethod;
                    addExpInfo.wReceiptNo = item.wReceiptNo;
                    addExpInfo.wBookingStatus = item.wBookingStatus;
                    addExpInfo.wStatusName = item.wStatusName;
                    addExpInfo.wUpdBy = item.wUpdBy;
                    addExpInfo.wUpdDt = item.wUpdDt;
                    addExpInfo.wRemarks = item.wRemark;
                    addExpInfo.wSeqNo = item.wSeqNo;
                    addExpInfo.wCreatedByCName = item.wCreatedByCName;
                    addExpInfo.wUpdByCName = item.wUpdByCName;
                    addExpInfo.wAgentCode_Display = item.wDebitAccount;
                    addExpInfo.wAgentCodeIn = item.wAgentCodeIn;
                    addExpInfo.wSpaRid = item.wSpaRid;
                    addExpInfo.wRestaurantRid = item.wRestaurantRid;
                    addExpInfo.wTravelAgencyRid = item.wTravelAgencyRid;
                    addExpInfo.wOtherReason = (item.wOtherReason == null ? string.Empty : item.wOtherReason);
                    if (item.wBookingStatus == "CL" || item.wBookingStatus == "RF") {
                        addExpInfo.wCancelReason = item.wCancelReasonCd;
                        addExpInfo.wCancelDt = item.wCancelDt == null ? DateTime.MinValue : Convert.ToDateTime(item.wCancelDt);
                        addExpInfo.wCancelDebitDt = item.wCancelDebitDt == null ? DateTime.MinValue : Convert.ToDateTime(item.wCancelDebitDt);
                    }

                    addExpInfo.wRefNo = item.wRefNo;
                    addExpInfo.wBookingRefRid = item.wBookingRefRid;
                    addExpInfo.pAdditionalExpensesServiceCounter = await this.LoadAdditionalExpenseServiceCounterData(item.wBookingRefRid);
                    addExpInfo.wDebitServiceCounter = UcStrCounterAndAccountVM.SelectedDebitStrCounter.Title;
                    addExpInfo.pVoucherList = Utils.GetVoucherLst(await Task.Factory.StartNew(() => this.LoadVoucherData(addExpInfo.wBookingRefRid)));
                    addExpLst.Add(addExpInfo);
                }

                UcAdditionalExpensesLstVM.AdditionalExpensesList = addExpLst;
            }

            SetAdditionalFee();
            ShowAddionalExpInProgressMsg();
        }

        private async Task<AdditionalExpenseServiceCounter> LoadAdditionalExpenseServiceCounterData(long pBookingRefRid) {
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
                            () => _mUsrRp = bookingResult.wReqUserRid <= 0 ? null : __repository.GetMUsr_ById(new GetMUsr_ByIdRt() { pRowId = bookingResult.wReqUserRid, pLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp }));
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
                    additionalExpenseServiceCounter.wDebitDate = DateTime.Now.Date;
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
                pType = string.Empty,
                pStatus = 'A',
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return string.IsNullOrWhiteSpace(pAgentCodeIn) ? null : __repository.GetAgentAuthList_ByAgentCodeInForPassenger(_rt);
        }

        private async Task UpdateBookingDetailsByTravelPackage(ActionBookingTravelPkgRt pkg) {
            if (pkg != null) {
                UcStrCounterAndAccountVM.IsEditMode = true;
                await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(
                    pkg.pBookingResult.wDebitCounterRid,
                    pkg.pBookingResult.wReqCounterRid,
                    pkg.pBookingResult.wReqAgentCodeIn,
                    pkg.pBookingResult.wDebitAgentCodeIn,
                    pkg.pBookingResult.wAsstBooker,
                    pkg.pBookingResult.wAssBookerTel,
                    pkg.pBookingResult.wReqCustomerRid,
                    pkg.pBookingResult.wReqDepartment,
                    pkg.pBookingResult.wReqUserRid,
                    pkg.pBookingResult.wDebitCustomerRid,
                    pkg.pBookingResult.wApprovalAgentCodeIn,
                    pkg.pBookingResult.wCoordinator,
                    pkg.pBookingResult.wIsUser,
                    pkg.pBookingResult.wUser,
                    pkg.pBookingResult.wAsstBookerEmail,
                    pkg.pBookingResult.wDeptFollwedCd,
                    pkg.pBookingResult.wStaffFollwedRid,
                    pkg.pBookingResult.wStaffTelephone,
                    pkg.pBookingResult.wOwnerAuthTelephone);

                UcDebitDateVM.wDebitDate = pkg.pBookingResult.wDebitDt;
                UcDebitDateVM.wExpenseDateTime = pkg.pBookingResult.wExpDt;
                UcDebitDateVM.wCancelDate = pkg.pBookingResult.wCancelDt;
                UcDebitDateVM.wCancelDebitDate = pkg.pBookingResult.wCancelDebitDt;
                UcDebitDateVM.wCancelReason = pkg.pBookingResult.wCancelReasonCd;
                UcDebitDateVM.wOtherReason = pkg.pBookingResult.wOtherReason ?? string.Empty;
            }
        }

        private async Task<bool> SaveBookingResults(long pUpdBy) {

            // 如果沒有經手人，拋出異常
            if (pUpdBy <= 0)
                throw new ArgumentException(Lang.global_msgMissActionCode);

            this.SetBookingDetail();
            this.SetBookingCheckInServiceAirDatail();

            VoucherLst.AddRange(RemoveVoucherLst);

            if (new[] { "CL", "RF", "UQ" }.Contains(ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus))
                VoucherLst.Foreach(item => item.wStatus = "T");

            ActionCheckInServiceDtlResultData.pVoucherLst = VoucherLst?.ToArray();

            if (ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wCrtDt == null || ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wCrtDt == DateTime.MinValue)
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wCrtDt = RollsMary.Share.Utils.Now;

            ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wUpdDt = RollsMary.Share.Utils.Now;

            if (Status == null)
                Status = ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus = "P";

            if (string.IsNullOrEmpty(ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wCurrCode))
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wCurrCode = "HKD";

            if (string.IsNullOrEmpty(ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wOrderNo))
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wOrderNo = string.Empty;

            if (ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookDt == null)
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookDt = DateTime.MinValue;

            ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wReceiptNo = ReceiptNo == null ? string.Empty : ReceiptNo;
            ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wExtraFee = 0;
            //ActionCheckInServiceDtlResultData.pAdditionalExpenses = SetAdditionalExpensesList();
            //获取扣數櫃台的貨幣
            ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wCurrCode = this.GetDebitCounterCurrrCode(ActionCheckInServiceDtlResultData.pBookingResult.wDebitCounterRid);
            var _rt = ActionCheckInServiceDtlResultData;
            _rt.bActionType = ParamIn.bActionType.ToString()[0];
            _rt.bMainCompNo = LoginInfo.wCompMainNo;
            _rt.bNonceToken = __nonceGuid;
            _rt.bIp = LoginInfo.wCurrentIp;

            SetDefualtValue(_rt);
            this.SetPersonDetails(ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus);
            if (ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus.Equals("CL") || ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus.Equals("RF") || ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus.Equals("UQ")) {
                if (ActionCheckInServiceDtlResultData.pPassengerLst != null && ActionCheckInServiceDtlResultData.pPassengerLst.Count() > 0) {
                    foreach (var _rec in ActionCheckInServiceDtlResultData.pPassengerLst) {
                        if (_rec.wStatus == "A") {
                            _rec.wPassengerBookingStatus = "CL";
                        }
                    }
                }
            }

            //根据大单改变小单的状态，否则会出现大、小单状态不一致的情况
            //e.g. 新建一张单，保存完成后（此时没有客户）， 完成 --> 不保存 --> 添加客户 --> 保存（大单完成，小单处理中）
            if (_rt.pBookingCheckInServiceResult.wBookingStatus != "P" && _rt.pPassengerLst?.Length > 0) {
                foreach (var item in _rt.pPassengerLst.Where(item => item.wStatus == "A")) {
                    switch (_rt.pBookingCheckInServiceResult.wBookingStatus) {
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
            _rt.pBookingResult.wExpDateTime = _rt.pBookingResult.wExpDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
            _rt.pBookingCheckInServiceResult.wArrivalDateTime = _rt.pBookingCheckInServiceResult.wArrivalDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
            _rt.pBookingCheckInServiceResult.wDepartDateTime = _rt.pBookingCheckInServiceResult.wDepartDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
            _rt.pBookingCheckInServiceResult.wArrivalDateTimeToG15nG16 = _rt.pBookingCheckInServiceResult.wArrivalTimeToG15nG16.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
            _rt.pTicketCollectionResult.wCollDateTime = _rt.pTicketCollectionResult.wCollDate?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);

            _rt.pBookingResult.wUpdBy = pUpdBy;
            _rt.pBookingResult.wUpdDt = RollsMary.Share.Utils.Now;
            _rt.pBookingCheckInServiceResult.wUpdBy = pUpdBy;
            _rt.pBookingCheckInServiceResult.wUpdDt = RollsMary.Share.Utils.Now;
            _rt.pPassengerLst?.Foreach(item => { item.wUpdBy = pUpdBy; item.wUpdDt = RollsMary.Share.Utils.Now; });
            _rt.pVoucherLst.Foreach(item => { item.wUpdBy = pUpdBy; item.wUpdDt = RollsMary.Share.Utils.Now; });
            _rt.pTicketCollectionResult.wUpdBy = pUpdBy;
            _rt.pTicketCollectionResult.wUpdDt = RollsMary.Share.Utils.Now;
            _rt.pPassengerTravelDocLst.Foreach(item => { item.wUpdBy = pUpdBy.ToString(); item.wUpdDt = RollsMary.Share.Utils.Now; });

            var _rp = await Task.Factory.StartNew(() => __repository.ActionCheckInService(_rt, ParamIn.bActionType));
            if (!_rp.msg.Equals("OK")) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.msgCheckInServiceBookingDetails, ParamIn.bActionType.ToString(), _rp.msg));
                return false;
            } else if (_rp.wBookingRid > 0) {
                ShowMessage(DialogType.Information, Lang.booking_Show_Save_Success);

                long pBookingRid = (long)_rp.wBookingRid;

                TaskSheetLstRt.pRelatedRid = pBookingRid;
                TaskSheetLstRt.pRelatedType = "eBooking";

                if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                    await this.LoadData(pBookingRid);

                    ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingRid = pBookingRid;
                    ActionCheckInServiceDtlResultData.pTicketCollectionResult.wBookingRid = pBookingRid;

                    //related document
                    GetDocumentByRefTableRt.pRefRID = pBookingRid;
                    GetDocumentByRefTableRt.pRefTable = "eBooking";

                    await LoadBookingDetailData();
                    ActionCheckInServiceDtlResultData.pBookingResult.wReqAgentCodeIn = BookingResultData.wReqAgentCodeIn;
                    CheckInServiceResultData.wReferenceNumber = BookingResultData.wRefNo;
                    CheckInServiceResultData.wBookingRid = pBookingRid;

                    SetDatePanel();
                    ParamIn.bActionType = ActionType.UPDATE;
                } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    await this.LoadData(pBookingRid);

                    BookingStatus = ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus;

                    ActionCheckInServiceDtlResultData.pBookingResult.RowID = pBookingRid;
                    ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingRid = pBookingRid;
                    ActionCheckInServiceDtlResultData.pBookingResult.wReqAgentCodeIn = BookingResultData.wReqAgentCodeIn;
                    CheckInServiceResultData.wBookingRid = pBookingRid;
                    RemoveVoucherLst = new ObservableCollection<SeteVoucherResult>();
                    //related Document
                    GetDocumentByRefTableRt.pRefRID = pBookingRid;
                    GetDocumentByRefTableRt.pRefTable = "eBooking";

                    // Send SMS
                    //----------------------------------------------------------
                    if (ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus == "C" ||
                        ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus == "RF") {
                        // Send SMS
                        //----------------------------------------------------------
                        string _smsType = "";

                        if (ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus == "C")
                            _smsType = SMSTemplateType.SMS_CRM_CHECKINBOOKING;
                        else if (ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus == "RF")
                            _smsType = SMSTemplateType.SMS_CRM_CHECKINBOOKING_CANCEL;

                        try {
                            CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                                bPageActionType = _smsType,
                                bRowID = pBookingRid,
                                bRefNo = "SMS_CRM_CHECKINBOOKING",
                                bGuid = __nonceGuid
                            }, true);
                        } catch (Exception ex) {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), ex.Message));
                        }
                    }
                    //------------------------------------
                }

                #region Booking Related Expenses Transaction
                UcBookingRelatedExpTranVM.BookingRid = pBookingRid;
                UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                UcBookingRelatedExpTranVM.Status = 'A';
                UcBookingRelatedExpTranVM.LoadData();
                #endregion

                UcCashTransferVM.BookingRid = pBookingRid;
                await UcCashTransferVM.LoadData();
                IsGridEnable = true;
                KeepOldValues();
            }

            return true;
        }
        #endregion ASYNC CALLS

        #region PRIVATE FUNCTIONS
        private async void AddCashTransfer() {
            if (__oldCheckInServiceData.wPaymentMethod == PaymentMethod &&
                UcStrCounterAndAccountVM != null &&
                BookingResultData != null && BookingResultData.RowID > 0 &&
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
                if (UcCashTransferVM?.CashTransferLst_UserControlData?.Count > 0) {
                    ReceiptNo = string.Join(",", UcCashTransferVM.CashTransferLst_UserControlData.Select(item => item.wRefNo));
                    IsPaymentMethod_DC = false;
                }
            } else {
                ShowMessage(DialogType.Information, Lang.global_SaveBookingDetailsFirst);
            }
        }

        private async void AdditionalDetailsCmd() {
            if (BookingResultData.RowID <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingFirst);
            } else {
                ModelBase _param = new ModelBase() { bData = Utils.SetAdditionalExpensesServiceCounter(UcStrCounterAndAccountVM, UcDebitDateVM, UcTravelPackageVM.wEventCodeRid), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "AdditionalExpenseDetails";
                _param.bRowID = BookingResultData.RowID;
                _param.bMsg = "Check In Services";
                CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.INSERT, true, false);

                this.LoadAdditionalExpenseDataCallback(await Task.Factory.StartNew(() => LoadAdditionalExpenseData(CheckInServiceResultData.wBookingRid)));
            }
        }

        private void AddPassengerInfo() {
            if (!string.IsNullOrEmpty(ActionCheckInServiceDtlResultData.pBookingResult?.wReqAgentCodeIn)) {
                UcPassengerInfoModel _passModel = CreatePassengerInfoDetails(null, true);
                ModelBase _param = new ModelBase() { bData = null, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "AddPassengerInfoPageGridDetails";
                if (_passModel.ReqAgentCodeIn.ToString() != UcStrCounterAndAccountVM.wAccountRequested) {
                    _passModel.ReqAgentCodeIn = !string.IsNullOrEmpty(UcStrCounterAndAccountVM.wAccountRequested) ? Convert.ToInt64(UcStrCounterAndAccountVM.wAccountRequested) : _passModel.ReqAgentCodeIn;
                }
                _param.bData = _passModel;
                _param.bMsg = BookingType.CHECKINSERVICE.ToString();
                CreatePopup(typeof(UcPassengerInfoView), "", _param, true, ActionType.INSERT, true, false);
                if (_param.bPageActionType.Equals("AddPassengerInfoPageGridDetails") && _param.bData != null) {
                    BindPassengerDetails(_param);
                }
                Quantity = PassengerLst.Count(item => item.wStatus == "A" && item.wPassengerBookingStatus != "DL");
            } else {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInService, Lang.msg_saveBookingDetailBeforeAddingPassangerInfo)));
            }
        }

        private void AddVoucher() {
            if (ActionCheckInServiceDtlResultData.pBookingResult.RowID > 0 && ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingRid > 0) {
                if (!ValidateBooking()) {
                    return;
                }
                ModelBase _param = new ModelBase() { bData = Utils.GeTempUsedVoucherNo(VoucherLst, UcAdditionalExpensesLstVM), bFunctionCd = ViewModelCode.VOUCHERLST };
                CreatePopup(typeof(eVoucherLstView), "", _param, true);
            } else {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_SaveBookingDetailsFirst, string.Concat(Lang.wCheckInService)));
            }
        }

        private void AddVoucherLstData(ModelBase pRtn) {
            List<GetVoucherResult> result = pRtn.bData as List<GetVoucherResult>;

            if (VoucherLst == null)
                VoucherLst = new ObservableCollection<SeteVoucherResult>();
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
                    rt.wLineGrp = string.IsNullOrWhiteSpace(item.wCorporateCName) ? string.Empty : item.wCorporateCName; //CurrentLineGrp;
                    rt.wCurrCode = item.wVoucherCurrCode;
                    rt.wRemark = item.wRemark;
                    rt.wTicketType = "HELI";
                    rt.wSeqNo = 1;
                    rt.wStatus = "I";//item.wStatus;
                    rt.wCrtDt = RollsMary.Share.Utils.Now;
                    rt.wCrtBy = base.UpdateUserRid ?? 0;
                    rt.wUpdBy = base.UpdateUserRid ?? 0;
                    rt.wUpdDt = RollsMary.Share.Utils.Now;

                    if (CheckInServiceResultData != null && CheckInServiceResultData.wBookingRid > 0) {
                        rt.wBookingRid = CheckInServiceResultData.wBookingRid;
                    }

                    if (VoucherLst.FirstOrDefault(obj => obj.wVoucherRid == item.RowID) == null)
                        VoucherLst.Add(rt);
                }
            }
        }

        private void BindPassengerDetails(ModelBase pRtn) {
            List<GetPassengerDetailsResult> result = new List<GetPassengerDetailsResult>();

            if (ActionCheckInServiceDtlResultData.pPassengerLst != null && ActionCheckInServiceDtlResultData.pPassengerLst.Length > 0) {
                result = ActionCheckInServiceDtlResultData.pPassengerLst.ToList();
            }

            if (pRtn != null && pRtn.bData != null) {
                UcPassengerInfoModelData = pRtn.bData as UcPassengerInfoModel;
                if (UcPassengerInfoModelData != null) {
                    //SetPassengerDetailsResult _setPassengerDetailsResult = new SetPassengerDetailsResult();
                    //_setPassengerDetailsResult.RowID = UcPassengerInfoModelData.GetPassengerDetailsResult.RowId == -1 ? 0 : UcPassengerInfoModelData.GetPassengerDetailsResult.RowId;
                    if (UcPassengerInfoModelData.GetPassengerDetailsResult.RowID > 0) {
                        GetPassengerByBookingRidResult _item = PassengerLst.FirstOrDefault(r => r.RowID == UcPassengerInfoModelData.GetPassengerDetailsResult.RowID);
                        if (_item != null) {
                            PassengerLst.Remove(_item);
                        }
                        result.Remove(result.FirstOrDefault(r => r.RowID == UcPassengerInfoModelData.GetPassengerDetailsResult.RowID));
                    } else if (result.Count > 0) {
                        GetPassengerByBookingRidResult _item = PassengerLst.FirstOrDefault(r => r.wPassengerSeqNo == UcPassengerInfoModelData.GetPassengerDetailsResult.wPassengerSeqNo);
                        if (_item != null) {
                            PassengerLst.Remove(_item);
                            result.Remove(result.FirstOrDefault(r => r.wPassengerSeqNo == UcPassengerInfoModelData.GetPassengerDetailsResult.wPassengerSeqNo));
                        }
                    }

                    UcPassengerInfoModelData.GetPassengerDetailsResult.wType = PASSENGER_TYPE.CHECKIN_SERVICE.ToString();
                    if (UcPassengerInfoModelData.SetPassengerTravelDocResult != null && UcPassengerInfoModelData.SetPassengerTravelDocResult.Count > 0) {
                        List<SetPassengerTravelDocResult> _passengerTravelDocLst = new List<SetPassengerTravelDocResult>();
                        if (ActionCheckInServiceDtlResultData.pPassengerTravelDocLst != null && ActionCheckInServiceDtlResultData.pPassengerTravelDocLst.Length > 0) {
                            _passengerTravelDocLst = ActionCheckInServiceDtlResultData.pPassengerTravelDocLst.ToList();
                            List<SetPassengerTravelDocResult> _itemLst = _passengerTravelDocLst.Where(p => p.wSeqNo == UcPassengerInfoModelData.SetPassengerTravelDocResult[0].wSeqNo).ToList();
                            if (_itemLst != null) {
                                _passengerTravelDocLst = _passengerTravelDocLst.Except(_itemLst).ToList();
                            }
                        }
                        _passengerTravelDocLst.AddRange(UcPassengerInfoModelData.SetPassengerTravelDocResult);
                        ActionCheckInServiceDtlResultData.pPassengerTravelDocLst = _passengerTravelDocLst.ToArray();
                    }
                    if (UcPassengerInfoModelData != null && UcPassengerInfoModelData.GetPassengerDetailsResult != null) {
                        PassengerLst.Add(UcPassengerInfoModelData.GetPassengerDetailsResult);
                    }
                    result.ForEach(q => q.wType = PASSENGER_TYPE.CHECKIN_SERVICE.ToString());
                    ActionCheckInServiceDtlResultData.pPassengerLst = result.ToArray();
                    UpdateBookingByPassengerActions();
                }
            }
        }

        private void SetExpAmt() {
            switch (PaymentMethod) {
                case "DA": //Debit in account
                case "ST-CASH": //Sun Travel-Cash
                case "ST-AP": //Sun Travel-Alipay
                case "ST-BT": //Sun Travel-Bank Transfer
                case "ST-CC": //Sun Travel-Credit Card
                    ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wExpAmt = TotalAmount.GetValueOrDefault(0);
                    break;
                case "GC": //Gifts from company
                    ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wExpAmt = TotalAmount.GetValueOrDefault(0);
                    break;
                default:
                    ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wExpAmt = 0;
                    break;
            }
        }

        private bool CompareTicketCollectionChanges() {
            if (__oldTicketCollectionResultData != null && __oldTicketCollectionResultData.wCollRemark != ActionCheckInServiceDtlResultData.pTicketCollectionResult.wCollRemark)
                return true;
            else if (__oldTicketCollectionResultData != null && __oldTicketCollectionResultData.wIsCollected != ActionCheckInServiceDtlResultData.pTicketCollectionResult.wIsCollected)
                return true;
            else if (__oldTicketCollectionResultData != null && __oldTicketCollectionResultData.wTicCollPoint != ActionCheckInServiceDtlResultData.pTicketCollectionResult.wTicCollPoint)
                return true;
            return false;
        }

        private void CopyOrderData(Object pRecord) {
            if (ActionCheckInServiceDtlResultData.pBookingResult == null || ActionCheckInServiceDtlResultData.pBookingResult.RowID <= 0 || ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult == null || ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingRid <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_SaveBookingDetailsFirst, string.Concat(Lang.wCheckInService)));
                return;
            }
            SetBookingDetail();
            SetBookingCheckInServiceAirDatail();

            base.Run_CloseCommand();

            ModelBase _param = new ModelBase() { bData = ActionCheckInServiceDtlResultData, bActionType = ActionType.COPY, bFunctionCd = ViewModelCode.BOOKINGCHECKINLST, bRowID = ParamIn.bRowID };
            CreatePopup(typeof(BookingCheckInDtlView), string.Empty, _param, true, _param.bActionType);
        }

        private UcPassengerInfoModel CreatePassengerInfoDetails(GetPassengerByBookingRidResult pResult, bool isNew) {
            UcPassengerInfoModel _ucPassengerInfoModel = new UcPassengerInfoModel();
            _ucPassengerInfoModel.ReqAgentCode = UcStrCounterAndAccountVM.wAccountRequested;
            if (!isNew && ActionCheckInServiceDtlResultData != null && pResult != null) {
                _ucPassengerInfoModel.BookingRefNo = pResult.wRefNo;
                //Open Passenger Info Page from booking page to update data
                _ucPassengerInfoModel.GetPassengerDetailsResult = pResult;
                if (ActionCheckInServiceDtlResultData.pBookingResult.wReqAgentCodeIn != UcStrCounterAndAccountVM.wAccountRequested) {
                    _ucPassengerInfoModel.ReqAgentCodeIn = !string.IsNullOrEmpty(UcStrCounterAndAccountVM.wAccountRequested) ? Convert.ToInt64(UcStrCounterAndAccountVM.wAccountRequested) : _ucPassengerInfoModel.ReqAgentCodeIn;
                } else {
                    _ucPassengerInfoModel.ReqAgentCodeIn = Convert.ToInt64(ActionCheckInServiceDtlResultData.pBookingResult.wReqAgentCodeIn);
                }
                _ucPassengerInfoModel.PassengerBookingStatus = _ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerBookingStatus;
                if (ActionCheckInServiceDtlResultData.pPassengerTravelDocLst != null) {
                    var _passengerInfoLst = ActionCheckInServiceDtlResultData.pPassengerTravelDocLst.ToList();
                    List<SetPassengerTravelDocResult> _passengerTravelDocLst = new List<SetPassengerTravelDocResult>();
                    foreach (var item in _passengerInfoLst) {
                        if (item.wSeqNo == pResult.wPassengerSeqNo)
                            _passengerTravelDocLst.Add(item);
                    }
                    _ucPassengerInfoModel.SetPassengerTravelDocResult = _passengerTravelDocLst;
                }
            }

            if (isNew) {
                _ucPassengerInfoModel.GetPassengerDetailsResult = new GetPassengerByBookingRidResult();
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCrtDt = RollsMary.Share.Utils.Now;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCrtBy = base.UpdateUserRid ?? 0;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wStatus = "A";
                _ucPassengerInfoModel.GetPassengerDetailsResult.RowID = 0;
                if (PassengerLst.Count == 0)
                    _ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerSeqNo = 1;
                else
                    _ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerSeqNo = PassengerLst.Max(x => x.wPassengerSeqNo) + 1;
                _ucPassengerInfoModel.BookingRefNo = Utils.GetPassengerRefNo(BookingResultData.wRefNo, _ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerSeqNo);
            }
            _ucPassengerInfoModel.wDebitDt = UcDebitDateVM.wDebitDate;
            _ucPassengerInfoModel.wExpDt = UcDebitDateVM.wExpenseDateTime;
            _ucPassengerInfoModel.BookingStatus = Status;
            _ucPassengerInfoModel.BookingType = BookingType.CHECKINSERVICE;
            _ucPassengerInfoModel.BookingRid = ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingRid;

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

        private async void EditAdditonalExpenseDetails(object pRecord) {
            AdditionalExpensesDetails result = pRecord as AdditionalExpensesDetails;

            ModelBase _param = new ModelBase() { bData = new GetAdditionalExpenseResult(), bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bPageActionType = "AdditionalExpenseDetails";
            _param.bRowID = result.wBookingRefRid;
            _param.bMsg = "Check In Services";
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.UPDATE, true, false);

            this.LoadAdditionalExpenseDataCallback(await Task.Factory.StartNew(() => LoadAdditionalExpenseData(CheckInServiceResultData.wBookingRid)));
        }

        private async void EditCashTransfer(object pRecord) {
            GetCashTransferLst_UserControlResult _rec = pRecord as GetCashTransferLst_UserControlResult;
            ModelBase _param = new ModelBase() { bRowID = _rec.RowID, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            CreatePopup(typeof(CashTransferDtlView), "", _param, true, ActionType.UPDATE);
            UcCashTransferVM.BookingRid = CheckInServiceResultData.wBookingRid;
            await UcCashTransferVM.LoadData();
        }

        private void EditPassengerInfo(object pRecord) {
            GetPassengerByBookingRidResult result = pRecord as GetPassengerByBookingRidResult;
            ModelBase _param = new ModelBase() { bData = new UcPassengerInfoModel(), bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bRowID = result.wPersonRid;
            _param.bPageActionType = "UpdatePassengerInfoPageGridDetails";
            _param.bData = CreatePassengerInfoDetails(result, false);
            _param.bMsg = BookingType.CHECKINSERVICE.ToString();
            CreatePopup(typeof(View.UserControls.UcPassengerInfoView), "", _param, true, ActionType.UPDATE);
            if (_param.bPageActionType.Equals("UpdatePassengerInfoPageGridDetails") && _param.bData != null) {
                BindPassengerDetails(_param);
            }
            Quantity = PassengerLst.Count(item => item.wStatus == "A" && item.wPassengerBookingStatus != "DL");
        }

        private void KeepOldValues() {
            __oldCheckInServiceData = (GetCheckInServiceResult)RollsMary.Share.Utils.CloneObject(ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult);
            __oldCheckInServiceData.wBookingStatus = ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus;
            __oldCheckInServiceData.wTotalAmt = TotalAmount.GetValueOrDefault();
            __oldCheckInServiceData.wPaymentMethod = PaymentMethod;
            __oldBookingResultData = (SetBookingResult)RollsMary.Share.Utils.CloneObject(ActionCheckInServiceDtlResultData.pBookingResult);
            __oldBookingResultData.wTravePkgRid = (string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) || !UcTravelPackageVM.IsUseTravelPackage) ? -1 : Convert.ToInt64(UcTravelPackageVM.wTravePkgRid);
            __oldTicketCollectionResultData = (SetTicketCollectionResult)RollsMary.Share.Utils.CloneObject(ActionCheckInServiceDtlResultData.pTicketCollectionResult);
            UcStrCounterAndAccountVM.SetOldObject();
        }

        private void UpdateCheckinServiceBookingDetail(GetCheckInServiceResult pBookingCheckInServiceResult) {
            if (pBookingCheckInServiceResult != null) {
                ActionCheckInServiceDtlResultData.pBookingResult.RowID = CheckInServiceResultData.RowID;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingRid = CheckInServiceResultData.wBookingRid;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus = pBookingCheckInServiceResult.wStatusCode;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wReceiptNo = pBookingCheckInServiceResult.wReceiptNo;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wOrderNo = pBookingCheckInServiceResult.wOrderNo;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wCurrCode = pBookingCheckInServiceResult.wCurrCode;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wRemark = pBookingCheckInServiceResult.wRemark;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wRelatedOrderNo = RelatedOrderNo = pBookingCheckInServiceResult.wRelatedOrderNo;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wDepartAirport = DepartAirport = pBookingCheckInServiceResult.wDepartAirport;

                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wFlightNo = FlightNo = pBookingCheckInServiceResult.wFlightNo;
                //UcArrivalDt.wDate = BookingAirTicketResultData.wArrivalDt;
                //UcArrivalDt.wTime = BookingAirTicketResultData.wArrivalDt;
                //UcDepartDt.wDate = BookingAirTicketResultData.wDepartDt;
                //UcDepartDt.wTime = BookingAirTicketResultData.wDepartDt;

                //ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wArrivalDt = UcArrivalDt.wDateTime == null ? DateTime.MinValue : (DateTime)UcArrivalDt.wDateTime;
                //ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wDepartDt = UcDepartDt.wDateTime == null ? DateTime.MinValue : (DateTime)UcDepartDt.wDateTime;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wArrivalDt = CheckInServiceResultData.wArrivalDt;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wDepartDt = CheckInServiceResultData.wDepartDt;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wPassengerName = pBookingCheckInServiceResult.wPassengerName;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wVIPRoom = pBookingCheckInServiceResult.wVIPRoom;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wVIPRoomPrice = pBookingCheckInServiceResult.wVIPRoomPrice;
                UnitPrice = pBookingCheckInServiceResult.wUnitPrice;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wSeatRequest = pBookingCheckInServiceResult.wSeatRequest;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wAdditionalFee = pBookingCheckInServiceResult.wAdditionalFee;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wCheckInRemarks = pBookingCheckInServiceResult.wCheckInRemarks;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wArrivalTimeToG15nG16 = pBookingCheckInServiceResult.wArrivalTimeToG15nG16;
                PassangerPhoneNo = pBookingCheckInServiceResult.wPassengerPhoneTel;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wSupplier = pBookingCheckInServiceResult.wSupplier;

                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wNoOfBaggage = pBookingCheckInServiceResult.wNoOfBaggage;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wCost = pBookingCheckInServiceResult.wCost;

                TotalAmount = pBookingCheckInServiceResult.wTotalAmt;
                TicketNo = "C" + pBookingCheckInServiceResult.wBookingRid.ToString();
                UcDebitDateVM.UcUpdatedbyVM.wUpdByCName = CheckInServiceResultData.wUpdByCName;
                UcDebitDateVM.UcUpdatedbyVM.wUpdDt = CheckInServiceResultData.wUpdDt;
                UcDebitDateVM.UcUpdatedbyVM.wCreateDate = CheckInServiceResultData.wCrtDt;
                UcDebitDateVM.UcUpdatedbyVM.wCreatedByCName = CheckInServiceResultData.wCreatedByCName;
                UcDebitDateVM.UcUpdatedbyVM.IsShow = true;
                UcDebitDateVM.wCancelDate = BookingResultData.wCancelDt == null ? DateTime.Now.Date : BookingResultData.wCancelDt;
                UcDebitDateVM.wCancelDebitDate = BookingResultData.wCancelDebitDt == null ? DateTime.Now.Date : BookingResultData.wCancelDebitDt;
                UcDebitDateVM.wCancelReason = BookingResultData.wCancelReasonCd;
            }
        }

        private void LoadAirTicketBookingDetailDataCopy(ActionCheckInServiceRt tempActionCheckInServiceDtlResultDataCopy) {
            if (tempActionCheckInServiceDtlResultDataCopy.pBookingCheckInServiceResult != null) {
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wReceiptNo = tempActionCheckInServiceDtlResultDataCopy.pBookingCheckInServiceResult.wReceiptNo;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wOrderNo = tempActionCheckInServiceDtlResultDataCopy.pBookingCheckInServiceResult.wOrderNo;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wCurrCode = tempActionCheckInServiceDtlResultDataCopy.pBookingCheckInServiceResult.wCurrCode;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wRemark = tempActionCheckInServiceDtlResultDataCopy.pBookingCheckInServiceResult.wRemark;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wRelatedOrderNo = RelatedOrderNo = tempActionCheckInServiceDtlResultDataCopy.pBookingCheckInServiceResult.wRelatedOrderNo;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wDepartAirport = DepartAirport = tempActionCheckInServiceDtlResultDataCopy.pBookingCheckInServiceResult.wDepartAirport;
                if (DepartAirport != null && AirportLst != null && AirportLst.Count > 0) {
                    SelectedDepartAirport = AirportLst.Where(dl => dl.Key == DepartAirport).FirstOrDefault();
                }
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wDestination = Destination = tempActionCheckInServiceDtlResultDataCopy.pBookingCheckInServiceResult.wDestination;
                if (Destination != null && AirportLst != null && AirportLst.Count > 0) {
                    SelectedDestination = AirportLst.Where(dl => dl.Key == Destination).FirstOrDefault();
                }
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wFlightNo = FlightNo = tempActionCheckInServiceDtlResultDataCopy.pBookingCheckInServiceResult.wFlightNo;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wArrivalDt = tempActionCheckInServiceDtlResultDataCopy.pBookingCheckInServiceResult.wArrivalDt;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wDepartDt = tempActionCheckInServiceDtlResultDataCopy.pBookingCheckInServiceResult.wDepartDt;
                CheckInServiceResultData.wDepartDt = ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wDepartDt;
                CheckInServiceResultData.wArrivalDt = ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wArrivalDt;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wPassengerName = tempActionCheckInServiceDtlResultDataCopy.pBookingCheckInServiceResult.wPassengerName;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wVIPRoom = tempActionCheckInServiceDtlResultDataCopy.pBookingCheckInServiceResult.wVIPRoom;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wVIPRoomPrice = tempActionCheckInServiceDtlResultDataCopy.pBookingCheckInServiceResult.wVIPRoomPrice;
                UnitPrice = tempActionCheckInServiceDtlResultDataCopy.pBookingCheckInServiceResult.wUnitPrice;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wSeatRequest = tempActionCheckInServiceDtlResultDataCopy.pBookingCheckInServiceResult.wSeatRequest;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wCheckInRemarks = tempActionCheckInServiceDtlResultDataCopy.pBookingCheckInServiceResult.wCheckInRemarks;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wArrivalTimeToG15nG16 = tempActionCheckInServiceDtlResultDataCopy.pBookingCheckInServiceResult.wArrivalTimeToG15nG16;
                CheckInServiceResultData.wArrivalTimeToG15nG16 = ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wArrivalTimeToG15nG16;
                PassangerPhoneNo = tempActionCheckInServiceDtlResultDataCopy.pBookingCheckInServiceResult.wPassengerPhoneTel;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wSupplier = tempActionCheckInServiceDtlResultDataCopy.pBookingCheckInServiceResult.wSupplier;
                if (tempActionCheckInServiceDtlResultDataCopy.pBookingCheckInServiceResult.wSupplier.ToString() != null && SupplierLst != null && SupplierLst.Count > 0) {
                    SelectedSupplier = SupplierLst.Where(dl => dl.Key == tempActionCheckInServiceDtlResultDataCopy.pBookingCheckInServiceResult.wSupplier.ToString()).FirstOrDefault();
                }
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wNoOfBaggage = tempActionCheckInServiceDtlResultDataCopy.pBookingCheckInServiceResult.wNoOfBaggage;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wCost = tempActionCheckInServiceDtlResultDataCopy.pBookingCheckInServiceResult.wCost;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wPaymentMethod = tempActionCheckInServiceDtlResultDataCopy.pBookingCheckInServiceResult.wPaymentMethod;
                PaymentMethod = ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wPaymentMethod;
                TotalAmount = tempActionCheckInServiceDtlResultDataCopy.pBookingCheckInServiceResult.wTotalAmt;
            }
        }

        private void LoadAirTicketDetails(string pOrderNo) {
            if (string.IsNullOrWhiteSpace(pOrderNo)) {
                GetAirticketDetailsResult = null;
                DepartAirport = null;
                Destination = null;
                SelectedDepartAirport = null;
                SelectedDestination = null;
                CheckInServiceResultData.wDepartDt = DateTime.Now;
                CheckInServiceResultData.wArrivalDt = DateTime.Now;
                FlightNo = null;
                return;
            }
            GetAirTicketDetailsByOrderNoRt __rt = new GetAirTicketDetailsByOrderNoRt() {
                pOrderNo = pOrderNo,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            GetAirTicketDetailsByOrderNoRp __rp = __repository.GetAirticketDetailsByOrderNo(__rt);
            if (__rp.wLst?.Length > 0) {
                GetAirticketDetailsResult = new GetAirticketDetailsByOrderNoResult();
                GetAirticketDetailsResult = __rp.wLst[0];
                DepartAirport = GetAirticketDetailsResult.wDepartureAirportRid.ToString();
                if (DepartAirport != null && AirportLst != null && AirportLst.Count > 0) {
                    SelectedDepartAirport = AirportLst.Where(dl => dl.Key == DepartAirport).FirstOrDefault();
                }
                Destination = GetAirticketDetailsResult.wArrivalAirportRid.ToString();
                if (Destination != null && AirportLst != null && AirportLst.Count > 0) {
                    SelectedDestination = AirportLst.Where(dl => dl.Key == Destination).FirstOrDefault();
                }

                if (GetAirticketDetailsResult.wDepartureDateTime != null) {
                    //CheckInServiceResult.wDepartDt = (DateTime)GetAirticketDetailsResult.wDepartureDateTime;
                    CheckInServiceResultData.wDepartDt = string.IsNullOrEmpty(GetAirticketDetailsResult.wDepartDt) ? (DateTime)GetAirticketDetailsResult.wDepartureDateTime : Convert.ToDateTime(GetAirticketDetailsResult.wDepartDt);
                }

                if (GetAirticketDetailsResult.wArrivalDateTime != null) {
                    //CheckInServiceResult.wArrivalDt = (DateTime)GetAirticketDetailsResult.wArrivalDateTime;
                    CheckInServiceResultData.wArrivalDt = string.IsNullOrEmpty(GetAirticketDetailsResult.wArrivalDt) ? (DateTime)GetAirticketDetailsResult.wArrivalDateTime : Convert.ToDateTime(GetAirticketDetailsResult.wArrivalDt);
                }
                FlightNo = GetAirticketDetailsResult.wFlightNo;
                //UcArrivalDt.wDate = GetAirticketDetailsResult.wArrivalDateTime;
                //UcArrivalDt.wTime = GetAirticketDetailsResult.wArrivalDateTime;
                //UcDepartDt.wDate = GetAirticketDetailsResult.wDepartureDateTime;
                //UcDepartDt.wTime = GetAirticketDetailsResult.wDepartureDateTime;
            } else {
                GetAirticketDetailsResult = null;
                //UcArrivalDt.wDate = null;
                //UcArrivalDt.wTime = null;
                //UcDepartDt.wDate = null;
                //UcDepartDt.wTime = null;
                DepartAirport = null;
                Destination = null;
                SelectedDepartAirport = null;
                SelectedDestination = null;
                CheckInServiceResultData.wDepartDt = DateTime.Now; ;
                CheckInServiceResultData.wArrivalDt = DateTime.Now;
                FlightNo = null;
            }
        }

        private async Task LoadBookingDetailData() {
            if (BookingResultData != null) {
                // assign values to service counter user control
                UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = "Y";
                UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = "Y";
                await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(
                    BookingResultData.wDebitCounterRid,
                    BookingResultData.wReqCounterRid,
                    BookingResultData.wReqAgentCodeIn,
                    BookingResultData.wDebitAgentCodeIn,
                    BookingResultData.wAsstBooker,
                    BookingResultData.wAssBookerTel,
                    BookingResultData.wReqCustomerRid,
                    BookingResultData.wReqDepartment,
                    BookingResultData.wReqUserRid,
                    BookingResultData.wDebitCustomerRid,
                    BookingResultData.wApprovalAgentCodeIn,
                    BookingResultData.wCoordinator,
                    BookingResultData.wIsUser,
                    BookingResultData.wUser,
                    BookingResultData.wAsstBookerEmail,
                    BookingResultData.wDeptFollwedCd,
                    BookingResultData.wStaffFollwedRid,
                    BookingResultData.wStaffTelephone,
                    BookingResultData.wOwnerAuthTelephone,
                    BookingResultData.wDepositAmt,
                    BookingResultData.wDepositDebitDt);
                UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = string.Empty;
                UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = string.Empty;

                UcStrCounterAndAccountVM.wAssistantBooker = BookingResultData.wAsstBooker;
                UcStrCounterAndAccountVM.ComboText = BookingResultData.wAsstBooker;
                UcStrCounterAndAccountVM.wAssistantBookerPhn = BookingResultData.wAssBookerTel;
                UcStrCounterAndAccountVM.IsEditMode = true;
                UcDebitDateVM.wDebitDate = BookingResultData.wDebitDt;
                //UCDebitDateVM.wExpenseDateTime = BookingResultData.wExpDt;
                UcDebitDateVM.wExpenseDateTime = string.IsNullOrEmpty(BookingResultData.wExpDateTime) ? BookingResultData.wExpDt : Convert.ToDateTime(BookingResultData.wExpDateTime);
                UcDebitDateVM.wCancelDate = BookingResultData.wCancelDt;
                UcDebitDateVM.wCancelDebitDate = BookingResultData.wCancelDebitDt;
                UcDebitDateVM.wCancelReason = BookingResultData.wCancelReasonCd;
                UcDebitDateVM.wOtherReason = BookingResultData.wOtherReason;
                SelectedGiftReasonCd = BookingResultData.wGiftReasonCd;

                //Assign Travel Package Id
                UcTravelPackageVM.IsUseTravelPackage = BookingResultData.wUseTravelPkg == 'Y' ? true : false;
                UcTravelPackageVM.wTravePkgRid = BookingResultData.wTravePkgRid.ToString();
                UcTravelPackageVM.wEventCodeRid = BookingResultData.wEventCodeRid;
                if (UcTravelPackageVM.EventCodeLst != null && UcTravelPackageVM.EventCodeLst.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0) {
                    UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.Where(obj => obj.Key == UcTravelPackageVM.wEventCodeRid.ToString()).FirstOrDefault();
                }

                ActionCheckInServiceDtlResultData.pBookingResult.RowID = BookingResultData.RowID;
                ActionCheckInServiceDtlResultData.pBookingResult.wApprovalAgentCodeIn = BookingResultData.wApprovalAgentCodeIn;
                ActionCheckInServiceDtlResultData.pBookingResult.wAssBookerTel = BookingResultData.wAssBookerTel;
                ActionCheckInServiceDtlResultData.pBookingResult.wAsstBooker = BookingResultData.wAsstBooker;
                ActionCheckInServiceDtlResultData.pBookingResult.wBookingType = BookingResultData.wBookingType;
                ActionCheckInServiceDtlResultData.pBookingResult.wCancelBy = BookingResultData.wCancelBy;
                ActionCheckInServiceDtlResultData.pBookingResult.wCancelDebitDt = BookingResultData.wCancelDebitDt;
                ActionCheckInServiceDtlResultData.pBookingResult.wCancelDt = BookingResultData.wCancelDt;
                ActionCheckInServiceDtlResultData.pBookingResult.wCancelReasonCd = BookingResultData.wCancelReasonCd;
                ActionCheckInServiceDtlResultData.pBookingResult.wOtherReason = BookingResultData.wOtherReason == null ? string.Empty : BookingResultData.wOtherReason;
                ActionCheckInServiceDtlResultData.pBookingResult.wCrtBy = BookingResultData.wCrtBy;
                ActionCheckInServiceDtlResultData.pBookingResult.wCrtDt = BookingResultData.wCrtDt;
                ActionCheckInServiceDtlResultData.pBookingResult.wDebitAgentCodeIn = BookingResultData.wDebitAgentCodeIn;
                ActionCheckInServiceDtlResultData.pBookingResult.wDebitCounterRid = BookingResultData.wDebitCounterRid;
                ActionCheckInServiceDtlResultData.pBookingResult.wDebitCustomerRid = BookingResultData.wDebitCustomerRid;
                ActionCheckInServiceDtlResultData.pBookingResult.wDebitDt = BookingResultData.wDebitDt;
                ActionCheckInServiceDtlResultData.pBookingResult.wExpDt = BookingResultData.wExpDt;
                ActionCheckInServiceDtlResultData.pBookingResult.wGUID = BookingResultData.wGUID;
                ActionCheckInServiceDtlResultData.pBookingResult.wRefNo = BookingResultData.wRefNo;
                ActionCheckInServiceDtlResultData.pBookingResult.wReqAgentCodeIn = BookingResultData.wReqAgentCodeIn;
                ActionCheckInServiceDtlResultData.pBookingResult.wReqCounterRid = BookingResultData.wReqCounterRid;
                ActionCheckInServiceDtlResultData.pBookingResult.wReqCustomerRid = BookingResultData.wReqCustomerRid;
                ActionCheckInServiceDtlResultData.pBookingResult.wReqDepartment = BookingResultData.wReqDepartment;
                ActionCheckInServiceDtlResultData.pBookingResult.wReqUserRid = BookingResultData.wReqUserRid;
                ActionCheckInServiceDtlResultData.pBookingResult.wTravePkgRid = BookingResultData.wTravePkgRid;
                ActionCheckInServiceDtlResultData.pBookingResult.wEventCodeRid = BookingResultData.wEventCodeRid;
                ActionCheckInServiceDtlResultData.pBookingResult.wUpdBy = BookingResultData.wUpdBy;
                ActionCheckInServiceDtlResultData.pBookingResult.wUpdDt = BookingResultData.wUpdDt;
            }
        }

        private async Task LoadBookingDetailDataCopy(ActionCheckInServiceRt tempActionCheckInServiceDtlResultDataCopy) {
            if (tempActionCheckInServiceDtlResultDataCopy.pBookingResult != null) {
                UcStrCounterAndAccountVM.IsEditMode = true;
                BookingResultData.wDebitCounterRid = tempActionCheckInServiceDtlResultDataCopy.pBookingResult.wDebitCounterRid;
                BookingResultData.wReqCounterRid = tempActionCheckInServiceDtlResultDataCopy.pBookingResult.wReqCounterRid;
                BookingResultData.wReqAgentCodeIn = tempActionCheckInServiceDtlResultDataCopy.pBookingResult.wReqAgentCodeIn;
                BookingResultData.wDebitAgentCodeIn = tempActionCheckInServiceDtlResultDataCopy.pBookingResult.wDebitAgentCodeIn;
                BookingResultData.wAsstBooker = tempActionCheckInServiceDtlResultDataCopy.pBookingResult.wAsstBooker;
                BookingResultData.wAssBookerTel = tempActionCheckInServiceDtlResultDataCopy.pBookingResult.wAssBookerTel;
                BookingResultData.wReqCustomerRid = tempActionCheckInServiceDtlResultDataCopy.pBookingResult.wReqCustomerRid;
                BookingResultData.wReqDepartment = tempActionCheckInServiceDtlResultDataCopy.pBookingResult.wReqDepartment;
                BookingResultData.wReqUserRid = tempActionCheckInServiceDtlResultDataCopy.pBookingResult.wReqUserRid;
                BookingResultData.wDebitCustomerRid = tempActionCheckInServiceDtlResultDataCopy.pBookingResult.wDebitCustomerRid;
                BookingResultData.wApprovalAgentCodeIn = tempActionCheckInServiceDtlResultDataCopy.pBookingResult.wApprovalAgentCodeIn;
                BookingResultData.wAsstBookerEmail = tempActionCheckInServiceDtlResultDataCopy.pBookingResult.wAsstBookerEmail;
                BookingResultData.wDeptFollwedCd = tempActionCheckInServiceDtlResultDataCopy.pBookingResult.wDeptFollwedCd;
                BookingResultData.wStaffFollwedRid = tempActionCheckInServiceDtlResultDataCopy.pBookingResult.wStaffFollwedRid;
                BookingResultData.wStaffTelephone = tempActionCheckInServiceDtlResultDataCopy.pBookingResult.wStaffTelephone;
                BookingResultData.wOwnerAuthTelephone = tempActionCheckInServiceDtlResultDataCopy.pBookingResult.wOwnerAuthTelephone;
                BookingResultData.wDepositAmt = 0;
                BookingResultData.wCoordinator = tempActionCheckInServiceDtlResultDataCopy.pBookingResult.wCoordinator;
                BookingResultData.wIsUser = tempActionCheckInServiceDtlResultDataCopy.pBookingResult.wIsUser;
                BookingResultData.wUser = tempActionCheckInServiceDtlResultDataCopy.pBookingResult.wUser;
                // assign values to service counter user control
                await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(BookingResultData.wDebitCounterRid, BookingResultData.wReqCounterRid,
                    BookingResultData.wReqAgentCodeIn, BookingResultData.wDebitAgentCodeIn, BookingResultData.wAsstBooker,
                    BookingResultData.wAssBookerTel, BookingResultData.wReqCustomerRid, BookingResultData.wReqDepartment,
                    BookingResultData.wReqUserRid, BookingResultData.wDebitCustomerRid, BookingResultData.wApprovalAgentCodeIn,
                    BookingResultData.wCoordinator, BookingResultData.wIsUser, BookingResultData.wUser,
                    BookingResultData.wAsstBookerEmail, BookingResultData.wDeptFollwedCd, BookingResultData.wStaffFollwedRid,
                    BookingResultData.wStaffTelephone, BookingResultData.wOwnerAuthTelephone, BookingResultData.wDepositAmt);
            }
        }

        private void LoadTicketCollectionDataCopy(ActionCheckInServiceRt tempActionCheckInServiceDtlResultDataCopy) {
            if (tempActionCheckInServiceDtlResultDataCopy.pTicketCollectionResult != null) {
                ActionCheckInServiceDtlResultData.pTicketCollectionResult.wTicCollPoint = tempActionCheckInServiceDtlResultDataCopy.pTicketCollectionResult.wTicCollPoint;
                if (!string.IsNullOrEmpty(ActionCheckInServiceDtlResultData.pTicketCollectionResult.wTicCollPoint)) {
                    SelectedCollPoint = TicketCollectionPointLst.Where(dl => dl.Key == ActionCheckInServiceDtlResultData.pTicketCollectionResult.wTicCollPoint).FirstOrDefault();
                }
                ActionCheckInServiceDtlResultData.pTicketCollectionResult.wCollRemark = tempActionCheckInServiceDtlResultDataCopy.pTicketCollectionResult.wCollRemark;
            }
        }

        private void LockUnlockProperty(string statusNm) {
            // Grid Visibility Common Code
            UpdateGridVisibilityHandler(statusNm);
            UcAdditionalExpensesLstVM.IsVisibleAddAdditionalExpBtn = AdditionalExpGridStatusHandler.AddVisibility;
            UcAdditionalExpensesLstVM.IsVisibleDeleteAdditionalExpBtn = AdditionalExpGridStatusHandler.DeleteVisibility;
            UcAdditionalExpensesLstVM.IsVisibleEditAdditionalExpBtn = AdditionalExpGridStatusHandler.EditVisibility;

            #region Booking Related Expenses Transaction
            UcBookingRelatedExpTranVM.IsVisible = true;
            #endregion Booking Related Expenses Transaction

            if (statusNm == null) {
                IsNotCancelled = true;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus = "P";
                IsReceiptShow = true;
                statusNm = "P";
                return;
            }

            switch (statusNm) {
                case "P":
                    IsNotCancelled = true;
                    IsEnable = true;
                    IsReceiptShow = true;
                    IsCurrencyEnable = false;
                    IsRemarkEnable = true;
                    IsGridEnable = !ParamIn.bActionType.Equals(ActionType.INSERT);
                    IsExpAmtEnable = false;
                    IsTicketCollectedEnable = true;
                    IsTicketCollectionEnabled = true;
                    IsEnableCancelGroup = false;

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
                    UcDebitDateVM.IsEnable = true;
                    UcDebitDateVM.IsExpenseDateEnable = true;
                    UcDebitDateVM.IsDebitDateEnable = true;
                    IsAdditionalEnable = true;
                    break;

                case "C":

                    IsNotCancelled = true;
                    // This is required if we continuously change the state of booking in single trasaction.
                    // We need to show the Ticket Collection button if Booking Status is complete.
                    if (TicketCollectionResultData == null) {
                        TicketCollectionResultData = new GetTicketCollectionByBookingRidResult() {
                            wIsCollected = "false",
                            wTicCollPoint = ActionCheckInServiceDtlResultData.pTicketCollectionResult.wTicCollPoint,
                            wCollDate = ActionCheckInServiceDtlResultData.pTicketCollectionResult.wCollDate,
                            wCollStaff = ActionCheckInServiceDtlResultData.pTicketCollectionResult.wCollStaff,
                            wCollRemark = ActionCheckInServiceDtlResultData.pTicketCollectionResult.wCollRemark
                        };
                    }

                    //IsCollected = false;
                    IsEnable = false;
                    IsPaymentMethod_DC = false;
                    IsReceiptShow = false;
                    UcDebitDateVM.IsEnable = false;
                    IsCurrencyEnable = false;
                    IsGridEnable = true;
                    IsExpAmtEnable = false;
                    IsRemarkEnable = true;

                    IsTicketCollectedEnable = true;
                    IsTicketCollectionEnabled = true;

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
                    UcTravelPackageVM.IsEnable = true;
                    UcStrCounterAndAccountVM.IsOwnerEnable = true;
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;

                    // Booking Date fields
                    UcDebitDateVM.IsExpenseDateEnable = false;
                    UcDebitDateVM.IsDebitDateEnable = false;
                    UcDebitDateVM.IsCancelDebitVisible = false;
                    UcDebitDateVM.IsCancelVisible = false;
                    IsAdditionalEnable = true;
                    break;

                case "RF":
                    IsNotCancelled = false;
                    IsEnable = false;
                    IsPaymentMethod_DC = false;
                    IsReceiptShow = false;
                    IsTicketCollectedEnable = true;

                    IsCurrencyEnable = false;
                    IsExpAmtEnable = false;
                    IsRemarkEnable = false;
                    UcDebitDateVM.IsEnable = true;
                    IsGridEnable = false;
                    UcDebitDateVM.IsCancelDebitVisible = true;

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
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    UcTravelPackageVM.IsEnable = false;

                    // Booking Date fields
                    UcDebitDateVM.IsExpenseDateEnable = false;
                    UcDebitDateVM.IsDebitDateEnable = false;
                    UcDebitDateVM.IsCancelReasonEnable = true;

                    //Debit Date Control
                    UcDebitDateVM.IsCancelVisible = true;
                    UcDebitDateVM.IsCancelDebitVisible = true;

                    IsCurrencyEnable = false;
                    IsRemarkEnable = false;
                    IsExpAmtEnable = false;
                    IsAdditionalEnable = true;
                    break;

                case "CL":
                    IsNotCancelled = false;
                    IsEnable = false;
                    IsPaymentMethod_DC = false;
                    IsReceiptShow = false;
                    IsTicketCollectedEnable = true;
                    UcDebitDateVM.IsEnable = true;
                    UcDebitDateVM.IsCancelReasonEnable = true;
                    IsCurrencyEnable = false;
                    IsExpAmtEnable = false;
                    IsRemarkEnable = false;
                    IsGridEnable = false;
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
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    UcTravelPackageVM.IsEnable = false;

                    // Booking Date fields
                    UcDebitDateVM.IsExpenseDateEnable = false;
                    UcDebitDateVM.IsDebitDateEnable = false;

                    //Debit Date Control
                    UcDebitDateVM.IsCancelVisible = true;
                    IsAdditionalEnable = true;
                    break;

                case "UQ":
                    IsNotCancelled = false;
                    IsEnable = false;
                    IsPaymentMethod_DC = false;
                    IsReceiptShow = false;
                    IsEnableCancelGroup = false;
                    UcDebitDateVM.IsEnable = false;
                    IsCurrencyEnable = false;
                    IsExpAmtEnable = false;
                    IsGridEnable = false;
                    IsRemarkEnable = false;
                    IsTicketCollectedEnable = true;
                    IsVisibleDateCtr = "Visible";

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
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    UcTravelPackageVM.IsEnable = false;

                    // Booking Date fields
                    UcDebitDateVM.IsExpenseDateEnable = false;
                    UcDebitDateVM.IsDebitDateEnable = false;
                    UcDebitDateVM.IsCancelDebitVisible = false;
                    UcDebitDateVM.IsCancelVisible = false;
                    IsAdditionalEnable = true;
                    break;

                case "DL":
                    IsucCounterEnable = false;
                    IsBookingEnable = false;
                    IsTicketCollectionEnabled = false;
                    IsClientEnable = false;
                    IsVoucherEnable = false;
                    IsAdditionalEnable = false;
                    IsRelatedDocumentEnable = false;
                    IsShowCopy = Visibility.Hidden;
                    break;

                default:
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

                    // Booking Date fields
                    UcDebitDateVM.IsExpenseDateEnable = false;
                    UcDebitDateVM.IsDebitDateEnable = false;

                    IsCurrencyEnable = false;
                    IsRemarkEnable = false;
                    IsExpAmtEnable = false;
                    IsAdditionalEnable = true;
                    break;
            }
        }

        private async void OnDeleteAdditionalExpenseData(AdditionalExpensesDetails result) {
            var _rt = new ActionBookingAdditionalExpensesRt();

            Utils.SetAdditionalExpensesDetailsForDelete(result, ref _rt);
            _rt.pBookingResult.wBookingStatus = "DL";
            _rt.bActionType = 'D';
            _rt.bMainCompNo = LoginInfo.wCompMainNo;
            _rt.bNonceToken = __nonceGuid;
            _rt.bIp = LoginInfo.wCurrentIp;

            var _rp = __repository.ActionBookingAdditionalExpenses(_rt, result.wBookingRefRid, ActionType.DELETE);
            if (!_rp.msg.Equals("OK")) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Additional Expenses Booking", ParamIn.bActionType.ToString(), _rp.msg));
            }
            this.LoadAdditionalExpenseDataCallback(await Task.Factory.StartNew(() => LoadAdditionalExpenseData(CheckInServiceResultData.wBookingRid)));
            SetAdditionalFee();
        }

        private void OnDeletePassengerInfoData(GetPassengerByBookingRidResult result) {
            var _passengerList = ActionCheckInServiceDtlResultData.pPassengerLst?.ToList();
            if (ActionCheckInServiceDtlResultData.pPassengerTravelDocLst == null)
                ActionCheckInServiceDtlResultData.pPassengerTravelDocLst = new List<SetPassengerTravelDocResult>().ToArray();
            var _passengerTravelDocList = ActionCheckInServiceDtlResultData.pPassengerTravelDocLst.ToList();
            if (_passengerList != null && _passengerList.Count > 0) {
                _passengerList.FindAll(x => x.wPassengerSeqNo == result.wPassengerSeqNo).ForEach(y => y.wStatus = "T");
            }
            int infoIndex = PassengerLst.IndexOf(result);
            if (infoIndex > -1) {
                PassengerLst[infoIndex].wPassengerBookingStatus = "DL";
                PassengerLst[infoIndex].wStatus = "T";
            }
            if (_passengerTravelDocList != null && _passengerTravelDocList.Count > 0) {
                _passengerTravelDocList.Remove(_passengerTravelDocList.FirstOrDefault(r => r.wSeqNo == result.wPassengerSeqNo));
            }
            ActionCheckInServiceDtlResultData.pPassengerLst = _passengerList?.ToArray();
            ActionCheckInServiceDtlResultData.pPassengerTravelDocLst = _passengerTravelDocList?.ToArray();
            Quantity = PassengerLst.Count(item => item.wStatus == "A" && item.wPassengerBookingStatus != "DL");
        }

        private void OnDeleteVoucherData(SeteVoucherResult pRecord) {
            SeteVoucherResult _temp = pRecord;
            if (VoucherLst != null && _temp != null) {
                VoucherLst.Remove(_temp);
                _temp.wStatus = "T";
                RemoveVoucherLst.Add(_temp);
            }
        }

        private async void OpenRelatedCashTransfer() {
            if (BookingResultData != null && BookingResultData.RowID > 0) {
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

        //private AdditionalExpensesResult[] SetAdditionalExpensesList() {
        //    var addExpLst = new List<AdditionalExpensesResult>();

        //    if (UcAdditionalExpensesLstVM?.AdditionalExpensesList?.Count > 0) {
        //        foreach (var result in UcAdditionalExpensesLstVM.AdditionalExpensesList) {
        //            var addExp = new AdditionalExpensesResult();
        //            addExp.SetAdditionalExpenses = new SetAdditionalExpensesResult();

        //            addExp.SetAdditionalExpenses.RowID = result.RowID;
        //            addExp.SetAdditionalExpenses.PaymentMethodName = result.PaymentMethodName;
        //            addExp.SetAdditionalExpenses.wBookingRid = result.wBookingId;
        //            addExp.SetAdditionalExpenses.wBookingRefRid = result.wBookingRefRid;
        //            addExp.SetAdditionalExpenses.wCost = result.wCost;
        //            addExp.SetAdditionalExpenses.wCrtBy = result.wCrtBy;
        //            addExp.SetAdditionalExpenses.wCrtDt = result.wCrtDt;
        //            addExp.SetAdditionalExpenses.wCurrcode = result.wCurrcode;
        //            addExp.SetAdditionalExpenses.wExpAmt = result.wExpAmt;
        //            addExp.SetAdditionalExpenses.wExpenseSubtype = result.wExpenseSubtype;
        //            addExp.SetAdditionalExpenses.wExpenseSubtypeName = result.wExpenseSubtypeName;
        //            addExp.SetAdditionalExpenses.wExpenseType = result.wExpenseType;
        //            addExp.SetAdditionalExpenses.wExpenseTypeName = result.wExpenseTypeName;
        //            addExp.SetAdditionalExpenses.wIsUseBlackCard = result.wIsUseBlackCard;
        //            addExp.SetAdditionalExpenses.wOrderNo = result.wOrderNo;
        //            addExp.SetAdditionalExpenses.wPaymentMethod = result.wPaymentMethod;
        //            addExp.SetAdditionalExpenses.wReceiptNo = result.wReceiptNo;
        //            addExp.SetAdditionalExpenses.wRemark = result.wRemarks;
        //            addExp.SetAdditionalExpenses.wSeqNo = result.wSeqNo;
        //            addExp.SetAdditionalExpenses.wBookingStatus = result.wBookingStatus;
        //            addExp.SetAdditionalExpenses.wStatusName = result.wStatusName;
        //            addExp.SetAdditionalExpenses.wTotalAmt = result.wTotalAmt;
        //            addExp.SetAdditionalExpenses.wUpdBy = result.wUpdBy;
        //            addExp.SetAdditionalExpenses.wUpdDt = result.wUpdDt;
        //            addExp.SetAdditionalExpenses.wSpaRid = result.wSpaRid;
        //            addExp.SetAdditionalExpenses.wRestaurantRid = result.wRestaurantRid;
        //            addExp.SetAdditionalExpenses.wTravelAgencyRid = result.wTravelAgencyRid;
        //            if (result.pAdditionalExpensesServiceCounter != null) {
        //                addExp.wSetBookingResult = SetBookingDetailsFromAdditionalExpensesServiceCounter(result.pAdditionalExpensesServiceCounter);
        //                addExp.wSetBookingResult.wOtherReason = (result.wOtherReason == null ? string.Empty : result.wOtherReason);
        //                if (addExp.wSetBookingResult.RowID == 0) {
        //                    if (result.wBookingRefRid == 0) {
        //                        addExp.wSetBookingResult.RowID = result.RowID;
        //                    } else {
        //                        addExp.wSetBookingResult.RowID = result.wBookingRefRid;
        //                    }
        //                }
        //                // Set cancel reson and date
        //                if (result.wBookingStatus == "CL" || result.wBookingStatus == "R" || result.wBookingStatus == "RF") {
        //                    addExp.wSetBookingResult.wCancelDt = result.wCancelDt;
        //                    addExp.wSetBookingResult.wCancelReasonCd = result.wCancelReason;
        //                }
        //            }
        //            List<SeteVoucherResult> setVoucherList = new List<SeteVoucherResult>();
        //            if (result.pVoucherList != null) {
        //                foreach (VoucherDetails item in result.pVoucherList) {
        //                    SeteVoucherResult objVoucher = new SeteVoucherResult();
        //                    objVoucher.RowID = result.RowID;
        //                    objVoucher.wVoucherRid = item.wVoucherRid;
        //                    objVoucher.wVoucherNo = item.wVoucherNo;
        //                    objVoucher.wVoucherType = item.wVoucherType;
        //                    objVoucher.wAmount = item.wAmount;
        //                    objVoucher.wServiceCounterName = item.wServiceCounterName;
        //                    objVoucher.wServiceCounterRid = item.wServiceCounterRid;
        //                    objVoucher.wLineGrp = item.wLineGrp;//CurrentLineGrp;
        //                    objVoucher.wCurrCode = item.wCurrCode;
        //                    objVoucher.wRemark = item.wRemark;
        //                    objVoucher.wTicketType = item.wVoucherType;
        //                    objVoucher.wSeqNo = 1;
        //                    objVoucher.wStatus = item.wStatus;
        //                    objVoucher.wCrtDt = item.wCrtDt;
        //                    objVoucher.wCrtBy = item.wCrtBy;
        //                    objVoucher.wUpdBy = item.wUpdBy;
        //                    objVoucher.wUpdDt = item.wUpdDt;
        //                    if (result != null && result.wBookingRefRid > 0) {
        //                        objVoucher.wBookingRid = result.wBookingRefRid;
        //                    }
        //                    setVoucherList.Add(objVoucher);
        //                }
        //            }
        //            addExp.wSeteVoucherList = setVoucherList.ToArray();
        //            addExpLst.Add(addExp);
        //        }
        //    }
        //    return addExpLst.ToArray();
        //}

        private void SetAdditionalFee() {
            if (ActionCheckInServiceDtlResultData != null && ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult != null) {
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wAdditionalFee = 0;
                if (UcAdditionalExpensesLstVM.AdditionalExpensesList != null && UcAdditionalExpensesLstVM.AdditionalExpensesList.Count > 0) {
                    var _additionalExpensesLst = UcAdditionalExpensesLstVM.AdditionalExpensesList.Where(a => a.wBookingStatus.ToUpper().Equals("C") || a.wBookingStatus.ToUpper().Equals("P"));
                    if (_additionalExpensesLst != null) {
                        ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wAdditionalFee = _additionalExpensesLst.Sum(a => a.wTotalAmt);
                    }
                }
            }
        }

        private void SetBookingCheckInServiceAirDatail() {
            ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.RowID = CheckInServiceResultData.RowID;
            ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wTotalAmt = TotalAmount == null ? 0 : (decimal)TotalAmount;
            ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wPaymentMethod = PaymentMethod;
            //ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wArrivalTimeToG15nG16 = UcArrivalG15G16DtVM.wDateTime != null ? (DateTime)UcArrivalG15G16DtVM.wDateTime : RollsMary.Share.Utils.Now;
            ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wArrivalTimeToG15nG16 = CheckInServiceResultData.wArrivalTimeToG15nG16;

            ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wCrtBy = base.UpdateUserRid ?? 0;
            //ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wUpdBy = (long)LoginInfo.wUserRid;
            ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wUpdBy = base.UpdateUserRid ?? 0;
            ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wUpdDt = RollsMary.Share.Utils.Now;
            ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wRelatedOrderNo = RelatedOrderNo;
            ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wDepartAirport = DepartAirport = string.IsNullOrEmpty(DepartAirport) ? string.Empty : DepartAirport;
            ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wDestination = Destination = string.IsNullOrEmpty(Destination) ? string.Empty : Destination;
            ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wFlightNo = FlightNo = string.IsNullOrEmpty(FlightNo) ? string.Empty : FlightNo;
            //ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wArrivalDt = UcArrivalDt.wDateTime == null ? DateTime.MinValue : (DateTime)UcArrivalDt.wDateTime;
            //ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wDepartDt = UcDepartDt.wDateTime == null ? DateTime.MinValue : (DateTime)UcDepartDt.wDateTime;
            ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wArrivalDt = CheckInServiceResultData.wArrivalDt;
            ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wDepartDt = CheckInServiceResultData.wDepartDt;
            ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wUnitPrice = UnitPrice;
            ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wQuantity = Quantity;
            ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wStatus = 'A';
            if (ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wVIPRoom == '\0')
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wVIPRoom = 'N';
            if (string.IsNullOrWhiteSpace(ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wSeatRequest)) {
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wSeatRequest = string.Empty;
            }
            if (string.IsNullOrWhiteSpace(ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wCheckInRemarks)) {
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wCheckInRemarks = string.Empty;
            }
            if (string.IsNullOrWhiteSpace(PassangerPhoneNo)) {
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wPassengerPhoneTel = string.Empty;
            } else {
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wPassengerPhoneTel = PassangerPhoneNo;
            }
            if (string.IsNullOrWhiteSpace(ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wPassengerName)) {
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wPassengerName = string.Empty;
            }
        }

        private SetBookingResult SetBookingDetail() {
            if (ActionCheckInServiceDtlResultData.pBookingResult != null) {
                ActionCheckInServiceDtlResultData.pBookingResult.wRefNo = this.BookingResultData?.wRefNo;
                ActionCheckInServiceDtlResultData.pBookingResult.wGUID = Guid.NewGuid();
                ActionCheckInServiceDtlResultData.pBookingResult.wBookingType = "CHK_IN_SVC";// booking type is air ticket need to modified with enum or mLookup table

                if (CheckInServiceResultData != null) {
                    ActionCheckInServiceDtlResultData.pBookingResult.RowID = CheckInServiceResultData.wBookingRid;
                }

                ActionCheckInServiceDtlResultData.pBookingResult.wDebitCounterRid = Convert.ToInt64(UcStrCounterAndAccountVM.wDebitStrCounter);
                ActionCheckInServiceDtlResultData.pBookingResult.wReqCounterRid = Convert.ToInt64(UcStrCounterAndAccountVM.wReqStrCounter);
                ActionCheckInServiceDtlResultData.pBookingResult.wAgentCode = UcStrCounterAndAccountVM.UcAgentVM.wAgentCode;
                ActionCheckInServiceDtlResultData.pBookingResult.wReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested;

                ActionCheckInServiceDtlResultData.pBookingResult.wDebitAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount;
                ActionCheckInServiceDtlResultData.pBookingResult.wApprovalAgentCodeIn = UcStrCounterAndAccountVM.wOwnerCode; // need to change Acount Owner/Authorizier - query how to get

                if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wClientRequested))
                    ActionCheckInServiceDtlResultData.pBookingResult.wReqCustomerRid = Convert.ToInt64(UcStrCounterAndAccountVM.wClientRequested);
                if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitClientAccount))
                    ActionCheckInServiceDtlResultData.pBookingResult.wDebitCustomerRid = Convert.ToInt64(UcStrCounterAndAccountVM.wDebitClientAccount);

                ActionCheckInServiceDtlResultData.pBookingResult.wReqDepartment = UcStrCounterAndAccountVM.wDepartmentRequested;

                //if (UcStrCounterAndAccountVM.IsEnable) {
                //    if ((!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wStaffRequested)) && UcStrCounterAndAccountVM.StaffReqLst != null && UcStrCounterAndAccountVM.StaffReqLst.Count > 0) {
                //        string staffSelected = UcStrCounterAndAccountVM.cmbStaffReqText;
                //        GetUsers_ByDeptResult staff = UcStrCounterAndAccountVM.StaffReqLst.FirstOrDefault(obj => obj.wCName == staffSelected);
                //        if (staff != null)
                //            ActionCheckInServiceDtlResultData.pBookingResult.wReqUserRid = Convert.ToInt64(staff.RowID);
                //    }
                //} else {
                //    ActionCheckInServiceDtlResultData.pBookingResult.wReqUserRid = Convert.ToInt64(UcStrCounterAndAccountVM.wStaffRequested);
                //}

                ActionCheckInServiceDtlResultData.pBookingResult.wReqUserRid = UcStrCounterAndAccountVM.wStaffRequested == "" ? 0 : Convert.ToInt64(UcStrCounterAndAccountVM.wStaffRequested);
                ActionCheckInServiceDtlResultData.pBookingResult.wAsstBooker = UcStrCounterAndAccountVM.ComboText == null ? string.Empty : UcStrCounterAndAccountVM.ComboText;
                ActionCheckInServiceDtlResultData.pBookingResult.wAssBookerTel = UcStrCounterAndAccountVM.wAssistantBookerPhn == null ? string.Empty : UcStrCounterAndAccountVM.wAssistantBookerPhn;
                ActionCheckInServiceDtlResultData.pBookingResult.wCrtDt = RollsMary.Share.Utils.Now;
                ActionCheckInServiceDtlResultData.pBookingResult.wCrtBy = base.UpdateUserRid ?? 0;
                //ActionCheckInServiceDtlResultData.pBookingResult.wUpdBy = (long)LoginInfo.wUserRid;
                ActionCheckInServiceDtlResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionCheckInServiceDtlResultData.pBookingResult.wUpdDt = RollsMary.Share.Utils.Now;
                ActionCheckInServiceDtlResultData.pBookingResult.wDebitDt = (DateTime)UcDebitDateVM.wDebitDate;
                ActionCheckInServiceDtlResultData.pBookingResult.wDebitDate = UcDebitDateVM.wDebitDate?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                ActionCheckInServiceDtlResultData.pBookingResult.wExpDt = (DateTime)UcDebitDateVM.wExpenseDateTime;
                ActionCheckInServiceDtlResultData.pBookingResult.wOtherReason = string.Empty;
                ActionCheckInServiceDtlResultData.pBookingResult.wGiftReasonCd = SelectedGiftReasonCd;

                if (Status == "RF" || Status == "UQ" || Status == "CL") {
                    if (Status == "RF" || Status == "CL") {
                        ActionCheckInServiceDtlResultData.pBookingResult.wCancelReasonCd = UcDebitDateVM.wCancelReason;
                    }
                    ActionCheckInServiceDtlResultData.pBookingResult.wOtherReason = UcDebitDateVM.wOtherReason == null ? string.Empty : UcDebitDateVM.wOtherReason;
                    ActionCheckInServiceDtlResultData.pBookingResult.wCancelBy = (long)LoginInfo.wUserRid;
                    ActionCheckInServiceDtlResultData.pBookingResult.wCancelDt = UcDebitDateVM.wCancelDate;
                    ActionCheckInServiceDtlResultData.pBookingResult.wCancelDate = UcDebitDateVM.wCancelDate?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                    ActionCheckInServiceDtlResultData.pBookingResult.wCancelDebitDt = UcDebitDateVM.wCancelDebitDate;
                    ActionCheckInServiceDtlResultData.pBookingResult.wCancelDebitDate = UcDebitDateVM.wCancelDebitDate?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                }
                ActionCheckInServiceDtlResultData.pTicketCollectionResult.wCrtBy = base.UpdateUserRid ?? 0;
                //ActionCheckInServiceDtlResultData.pTicketCollectionResult.wUpdBy = (long)LoginInfo.wUserRid;
                ActionCheckInServiceDtlResultData.pTicketCollectionResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionCheckInServiceDtlResultData.pTicketCollectionResult.wUpdDt = RollsMary.Share.Utils.Now;
                ActionCheckInServiceDtlResultData.pBookingResult.wTravePkgRid = (string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) || !UcTravelPackageVM.IsUseTravelPackage) ? 0 : Convert.ToInt64(UcTravelPackageVM.wTravePkgRid);
                ActionCheckInServiceDtlResultData.pBookingResult.wEventCodeRid = ((UcTravelPackageVM.wEventCodeRid) == 0) ? 0 : UcTravelPackageVM.wEventCodeRid;
                ActionCheckInServiceDtlResultData.pBookingResult.wUseTravelPkg = ((UcTravelPackageVM.IsUseTravelPackage)) ? 'Y' : 'N';

                ActionCheckInServiceDtlResultData.pBookingResult.wDeptFollwedCd = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDeptFollwedCd) ? string.Empty : UcStrCounterAndAccountVM.wDeptFollwedCd;
                ActionCheckInServiceDtlResultData.pBookingResult.wStaffTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wStaffTelephone) ? string.Empty : UcStrCounterAndAccountVM.wStaffTelephone;
                ActionCheckInServiceDtlResultData.pBookingResult.wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? UcStrCounterAndAccountVM.wStaffFollwedRid : -1;
                ActionCheckInServiceDtlResultData.pBookingResult.wAsstBookerEmail = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wAsstBookerEmail) ? string.Empty : UcStrCounterAndAccountVM.wAsstBookerEmail;
                ActionCheckInServiceDtlResultData.pBookingResult.wOwnerAuthTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wOwnerAuthTelephone) ? string.Empty : UcStrCounterAndAccountVM.wOwnerAuthTelephone;
                ActionCheckInServiceDtlResultData.pBookingResult.wDepositAmt = UcStrCounterAndAccountVM.wDepositAmt;
                ActionCheckInServiceDtlResultData.pBookingResult.wDepositDebitDt = UcStrCounterAndAccountVM.wDepositDebitDate ?? DateTime.Today;
                ActionCheckInServiceDtlResultData.pBookingResult.wDepositDebitDate = UcStrCounterAndAccountVM.wDepositDebitDate?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE) ?? DateTime.Today.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                ActionCheckInServiceDtlResultData.pBookingResult.wBookingStatus = Status ?? "P";
                ActionCheckInServiceDtlResultData.pBookingResult.wCoordinator = UcStrCounterAndAccountVM.wCoordinator;
                ActionCheckInServiceDtlResultData.pBookingResult.wIsUser = UcStrCounterAndAccountVM.IsUser ? 'Y' : 'N';
                ActionCheckInServiceDtlResultData.pBookingResult.wUser = UcStrCounterAndAccountVM.wUser;

                return ActionCheckInServiceDtlResultData.pBookingResult;
            } else {
                return ActionCheckInServiceDtlResultData.pBookingResult;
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

        private void SetCheckInServiceDetails(GetCheckInServiceResult result) {
            if (result != null) {
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.RowID = result.RowID;
                if (result.wStatusCode == "C")
                    ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus = "R";
                else
                    ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus = "CL";
                //ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wUpdBy = LoginInfo.wUserRid.GetValueOrDefault();
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wUpdDt = RollsMary.Share.Utils.Now;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wVIPRoom = 'N';
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wStatus = 'T';
                ActionCheckInServiceDtlResultData.pBookingResult = new SetBookingResult();
                ActionCheckInServiceDtlResultData.pBookingResult.RowID = result.wBookingRid;
                //ActionCheckInServiceDtlResultData.pBookingResult.wUpdBy = LoginInfo.wUserRid.GetValueOrDefault();
                ActionCheckInServiceDtlResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionCheckInServiceDtlResultData.pBookingResult.wCancelBy = LoginInfo.wUserRid.GetValueOrDefault();
                ActionCheckInServiceDtlResultData.pBookingResult.wBookingStatus = "DL";
            }
        }

        private void SetDatePanel() {
            if (!string.IsNullOrEmpty(ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus)) {
                if ((ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus.Equals("CL") || (ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus.Equals("UQ") && (ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus.Equals("RF"))))) {
                    IsGridEnable = false;
                } else {
                    IsGridEnable = true;
                }
            }
        }

        private void UpdatePassangerStatus(string pBookingStatus) {
            var passengerBookingStatus = pBookingStatus == "UQ" || pBookingStatus == "RF" ? "CL" : pBookingStatus;

            ActionCheckInServiceDtlResultData.pPassengerLst?.Where(item => item.wPassengerBookingStatus != "DL" && item.wStatus == "A").Foreach(item => item.wPassengerBookingStatus = passengerBookingStatus);
            PassengerLst?.Where(item => item.wPassengerBookingStatus != "DL" && item.wStatus == "A").Foreach(item => item.wPassengerBookingStatus = passengerBookingStatus);

        }

        private void SetPersonDetails(string pBookingStatus) {
            if (PassengerLst?.Count > 0) {
                var _setPassengerLst = new List<GetPassengerDetailsResult>();
                foreach (var item in PassengerLst) {
                    var _setPassenger = new GetPassengerDetailsResult();
                    _setPassenger.wPassengerSeqNo = item.wPassengerSeqNo;
                    _setPassenger.wBookingRid = item.wBookingRid;
                    _setPassenger.RowID = item.RowID;
                    _setPassenger.wPersonRid = item.wPersonRid;
                    _setPassenger.wClientTicketNo = item.wClientTicketNo;
                    _setPassenger.wTakeOffDt = item.wTakeOffDt;
                    _setPassenger.wStatus = item.wStatus;
                    _setPassenger.wRemark = item.wRemark;
                    _setPassenger.wUpdBy = item.wUpdBy;
                    _setPassenger.wUpdDt = item.wUpdDt;
                    _setPassenger.wCrtBy = item.wCrtBy;
                    _setPassenger.wCrtDt = item.wCrtDt;
                    _setPassenger.wType = item.wType;
                    _setPassenger.wRequesterAcc = item.wRequesterAcc;
                    _setPassenger.wPassengerBookingStatus = item.wPassengerBookingStatus;
                    _setPassenger.wOtherReason = item.wOtherReason == null ? string.Empty : item.wOtherReason;
                    _setPassenger.wIsWaiting = 'N';
                    _setPassenger.wRouteRid = -1;
                    //如果大单状态是 完成  小单的状态 也要变为 完成
                    _setPassenger.wPassengerBookingStatus = pBookingStatus == "C" && item.wStatus == "A" ? "C" : item.wPassengerBookingStatus;
                    _setPassengerLst.Add(_setPassenger);
                }

                ActionCheckInServiceDtlResultData.pPassengerLst = _setPassengerLst.ToArray();
            }
        }

        private void ShowAddionalExpInProgressMsg(bool pDisplayMsg = false) {
            if (UcAdditionalExpensesLstVM != null && UcAdditionalExpensesLstVM.AdditionalExpensesList != null && UcAdditionalExpensesLstVM.AdditionalExpensesList.Count > 0) {
                List<AdditionalExpensesDetails> _additionalExpensesList = UcAdditionalExpensesLstVM.AdditionalExpensesList.ToList().FindAll(x => x.wBookingStatus == "P");
                if (_additionalExpensesList != null && _additionalExpensesList.Count > 0) {
                    if (Status == "C" && pDisplayMsg)
                        ShowMessage(DialogType.Information, string.Format(Lang.Msg_AdditionalExpensesInInProgress, _additionalExpensesList.Count));
                    else
                        AddionalExpInProgressMsg = string.Format(Lang.Msg_AdditionalExpensesInInProgress, _additionalExpensesList.Count);
                } else
                    AddionalExpInProgressMsg = string.Empty;
            } else
                AddionalExpInProgressMsg = string.Empty;
        }

        private void UpdateBookingByPassengerActions() {
            if (PassengerLst != null && PassengerLst.Count > 0) {
                if (PassengerLst.Where(y => y.wStatus == "A") != null && PassengerLst.ToList().FindAll(x => x.wPassengerBookingStatus == "RF" && x.wStatus == "A") != null && PassengerLst.Where(y => y.wStatus == "A").Count() == PassengerLst.Where(x => x.wPassengerBookingStatus == "RF" && x.wStatus == "A").Count()) {
                    Run_RefundCommand();
                }
            }
        }

        private bool ValidateAirBookingObject() {
            //ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wStatus = this.StatusName;
            string tempStatus = ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus != null ? ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus : "P";
            if (tempStatus != "P" && tempStatus != "RF" && tempStatus != "CL" && tempStatus != "UQ") {
                if (string.IsNullOrEmpty(ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus) || ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInServiceDtl, " " + Lang.wStatus)));
                    return false;
                } else if (string.IsNullOrEmpty(PaymentMethod) || PaymentMethod.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgPaymentMethodError));
                    return false;
                } else if (ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wExpAmt < 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInServiceDtl, " " + Lang.wExpAmt)));
                    return false;
                } else if (!IsArrivalTimeToG15nG16Valid) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInServiceDtl, " " + Lang.wArrivalTimeToG17G18)));
                    return false;
                } else if (IsVisPaymentMethod_GC == Visibility.Visible && (!(ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wSupplier > 0))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInServiceDtl, " " + Lang.wSupplier)));
                    return false;
                } else if (string.IsNullOrWhiteSpace(ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wOrderNo)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInServiceDtl, " " + Lang.wOrderNo)));
                    return false;
                } else if (string.IsNullOrEmpty(FlightNo) || FlightNo.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInServiceDtl, " " + Lang.wFlightNo)));
                    return false;
                } else if (string.IsNullOrEmpty(Destination) || Destination.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInServiceDtl, " " + Lang.wDestination)));
                    return false;
                } else if (string.IsNullOrEmpty(DepartAirport) || DepartAirport.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInServiceDtl, " " + Lang.wPlaceOfDeparture)));
                    return false;
                }
            }
            if (string.IsNullOrWhiteSpace(ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wRemark)) {
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wRemark = string.Empty;
            }
            return true;
        }

        private bool ValidateBooking() {
            if (!ValidateCommonBookingObject()) {
                return false;
            } else if (!ValidateAirBookingObject()) {
                return false;
            } else if (!ValidateTicketCollectionObject()) {
                return false;
            }
            if (!UcDebitDateVM.ValidateCancelStatus(Status, Lang.wCheckInServiceDtl)) {
                return false;
            }

            ShowAddionalExpInProgressMsg(true);
            return true;
        }

        private bool ValidateCommonBookingObject() {
            if (!ValidateAutoComplete()) return false;

            if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDebitStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInService, " " + Lang.wDebitServiceCounter)));
                return false;
            } else if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wReqStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInService, " " + Lang.wStrCntRequestedForBooking)));
                return false;
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInService, " " + Lang.wAccountRequest)));
                return false;
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInService, " " + Lang.wDebitAccount)));
                return false;
            }
            //确认消费时要check確認戶主/授權人
            if (ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult?.wBookingStatus.Trim() == "C" && UcStrCounterAndAccountVM.UcAgentVM.AgentData?.wType == "AGENT" && string.IsNullOrEmpty(UcStrCounterAndAccountVM.cmbOwnerText)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInService, " " + Lang.wAccOwnerAuthorizer)));
                return false;
            }
            string tempStatus = ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus != null ? ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus.Trim() : "P";
            if (tempStatus != "" && tempStatus != "P" && tempStatus != "RF" && tempStatus != "CL" && tempStatus != "UQ") {
                if (string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDepartmentRequested) || UcStrCounterAndAccountVM.wDepartmentRequested.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInService, " " + Lang.wDepReqForBooking)));
                    return false;
                }
                if ((!((!string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) ? Convert.ToInt64(UcTravelPackageVM.wTravePkgRid) : 0) > 0) && UcTravelPackageVM.IsUseTravelPackage)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInService, " " + Lang.wTravelPackage)));
                    return false;
                }
                if ((PaymentMethod == "GC" || PaymentMethod == "GC0") && UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInService, " " + Lang.wStaffReqForBooking)));
                    return false;
                }
                if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wCoordinator))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInService, " " + Lang.wCoordinator)));
                    return false;
                } else if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wUser))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInService, " " + Lang.wUser)));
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
            //目的地
            if (SelectedDestination == null) {
                if (!string.IsNullOrWhiteSpace(DestinationName) && AirportLst != null && AirportLst.Count > 0) {
                    if (AirportLst.Where(obj => obj.Title == DestinationName).ToList().Count == 0) {
                        DestinationName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgDestinationError);
                        return false;
                    } else {
                        SelectedDestination = AirportLst.Where(dl => dl.Title == DestinationName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(DestinationName) && (AirportLst == null || AirportLst.Count == 0)) {
                    DestinationName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgDestinationError);
                    return false;
                }
            }
            //出發地
            if (SelectedDepartAirport == null) {
                if (!string.IsNullOrWhiteSpace(DepartAirportName) && AirportLst != null && AirportLst.Count > 0) {
                    if (AirportLst.Where(obj => obj.Title == DepartAirportName).ToList().Count == 0) {
                        DepartAirportName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgRouteFromError);
                        return false;
                    } else {
                        SelectedDepartAirport = AirportLst.Where(dl => dl.Title == DepartAirportName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(DepartAirportName) && (AirportLst == null || AirportLst.Count == 0)) {
                    DepartAirportName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgRouteFromError);
                    return false;
                }
            }
            //取票地點
            if (SelectedCollPoint == null) {
                if (!string.IsNullOrWhiteSpace(CollPointName) && TicketCollectionPointLst != null && TicketCollectionPointLst.Count > 0) {
                    if (TicketCollectionPointLst.Where(obj => obj.Title == CollPointName).ToList().Count == 0) {
                        CollPointName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgCollectionPointError);
                        return false;
                    } else {
                        SelectedCollPoint = TicketCollectionPointLst.Where(dl => dl.Title == CollPointName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(CollPointName) && (TicketCollectionPointLst == null || TicketCollectionPointLst.Count == 0)) {
                    CollPointName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgCollectionPointError);
                    return false;
                }
            }

            return true;
        }

        private bool ValidateTicketCollectionObject() {
            // Validate if the Status of the booking is complete
            string tempStatus = ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus != null ? ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus : "P";
            if (tempStatus != "P" && tempStatus != "RF" && tempStatus != "UQ" && tempStatus != "CL") {
                if (ActionCheckInServiceDtlResultData.pTicketCollectionResult.wIsCollected == "true") {
                    if (string.IsNullOrEmpty(ActionCheckInServiceDtlResultData.pTicketCollectionResult.wTicCollPoint) || ActionCheckInServiceDtlResultData.pTicketCollectionResult.wTicCollPoint.Trim() == "") {
                        ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketCollection, " " + Lang.wTicketCollectionPoint)));
                        return false;
                    }
                    if (string.IsNullOrWhiteSpace(ActionCheckInServiceDtlResultData.pTicketCollectionResult.wCollRemark)) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketCollection, " " + Lang.wRemarks)));
                        return false;
                    }
                }
            }
            return true;
        }
        #endregion PRIVATE FUNCTIONS

        #region PUBLIC FUNCTIONS
        public void SetDefualtValue(ActionCheckInServiceRt rt) {
            string tempStatus = rt.pBookingCheckInServiceResult.wBookingStatus;
            if (tempStatus == null || tempStatus == "P" || tempStatus == "RF" || tempStatus == "UQ" || tempStatus == "CL") {
                rt.pBookingResult.wReqDepartment = (rt.pBookingResult.wReqDepartment = rt.pBookingResult.wReqDepartment ?? "") == "" ? "0" : rt.pBookingResult.wReqDepartment;
                rt.pBookingCheckInServiceResult.wPaymentMethod = (rt.pBookingCheckInServiceResult.wPaymentMethod = rt.pBookingCheckInServiceResult.wPaymentMethod ?? "DA") == "" ? "DA" : rt.pBookingCheckInServiceResult.wPaymentMethod;
                rt.pBookingCheckInServiceResult.wArrivalDt = rt.pBookingCheckInServiceResult.wArrivalDt.ToString("yyyy-MM-dd") == "0001-01-01" ? DateTime.Now : rt.pBookingCheckInServiceResult.wArrivalDt;
                //rt.pBookingCheckInServiceResult.wOrderNo = string.IsNullOrEmpty(rt.pBookingCheckInServiceResult.wOrderNo) ? "0" : rt.pBookingCheckInServiceResult.wOrderNo;
                rt.pBookingCheckInServiceResult.wRelatedOrderNo = string.IsNullOrEmpty(rt.pBookingCheckInServiceResult.wRelatedOrderNo) ? "0" : rt.pBookingCheckInServiceResult.wRelatedOrderNo;
            }
        }
        #endregion PUBLIC FUNCTIONS
    }
}