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
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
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

    internal class PickupServiceDtlViewModel : BookingBase {
        #region CLEANUP
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucStrCounterAndAccountVM != null) {
                __ucStrCounterAndAccountVM.PropertyChanged += __ucStrCounterAndAccountVM_PropertyChanged;
                __ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged -= __ucStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                __ucStrCounterAndAccountVM.Cleanup();
            }

            if (__ucDepartDateVM != null) {
                __ucDepartDateVM.PropertyChanged -= __ucDepartDateVM_PropertyChanged;
                __ucDepartDateVM.Cleanup();
            }

            if (__ucArrivalDateVM != null) {
                __ucArrivalDateVM.PropertyChanged -= __ucArrivalDateVM_PropertyChanged;
                __ucArrivalDateVM.Cleanup();
            }

            if (__ucAdditionalExpensesLstVM != null) {
                __ucAdditionalExpensesLstVM.PropertyChanged -= __ucAdditionalExpensesLstVM_PropertyChanged;
                __ucAdditionalExpensesLstVM.Cleanup();
            }

            if (__uCDebitDateVM != null) {
                __uCDebitDateVM.PropertyChanged -= __uCDebitDateVM_PropertyChanged;
                __uCDebitDateVM.Cleanup();
            }

            if (__ucTaskSheetLstViewModel != null) {
                __ucTaskSheetLstViewModel.PropertyChanged += __ucTaskSheetLstViewModel_PropertyChanged;
                __ucTaskSheetLstViewModel.Cleanup();
                __ucTaskSheetLstViewModel = null;
            }

            if (__ucApplyDateVM != null) {
                __ucApplyDateVM.PropertyChanged += __ucApplyDateVM_PropertyChanged;
                __ucApplyDateVM.Cleanup();
            }

            if (__ucTravelPackageVM != null) {
                __ucTravelPackageVM.Cleanup();
            }

            if (__ucBookingRelatedExpTranLstVM != null) {
                __ucBookingRelatedExpTranLstVM.PropertyChanged += __ucBookingRelatedExpTranLstVM_PropertyChanged;
                __ucBookingRelatedExpTranLstVM.Cleanup();
                __ucBookingRelatedExpTranLstVM = null;
            }

            if (__ucDocumentLstViewModel != null)
                __ucDocumentLstViewModel.PropertyChanged += __ucDocumentLstViewModel_PropertyChanged;

            if (__ucCashTransferVM != null) {
                __ucCashTransferVM.PropertyChanged -= __ucCashTransferVM_PropertyChanged;
                __ucCashTransferVM.Cleanup();
                __ucCashTransferVM = null;
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PickupServiceDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private bool __isFirstLoad = true;
        private GetBookingPickUpResult __oldPickUpResult;
        private GetBookingResult __oldBookingResult;
        private GetPassengerDetailsByBookingId_BookingResult __editPassInfo = null;
        private IBookingRepository __repository;
        private ObservableCollection<SeteVoucherResult> __oldVoucherLstData;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __original_Status = string.Empty;
        private decimal? __oldDepositAmt;
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        private ActionBookingPickUpRt __actionPickUpBookingResultData;
        public ActionBookingPickUpRt ActionPickUpBookingResultData {
            get { return __actionPickUpBookingResultData; }
            set { Set(() => ActionPickUpBookingResultData, ref __actionPickUpBookingResultData, value); }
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
            set { Set(() => AdditionalExpense, ref __additionalExpense, value); }
        }

        private bool __isAdditionalEnable = false;
        public bool IsAdditionalEnable {
            get { return this.__isAdditionalEnable; }
            set { Set(() => IsAdditionalEnable, ref __isAdditionalEnable, value); }
        }

        private bool __isAdditionalExpCancel = false;
        public bool IsAdditionalExpCancel {
            get { return this.__isAdditionalExpCancel; }
            set { Set(() => IsAdditionalExpCancel, ref __isAdditionalExpCancel, value); }
        }

        private bool __isBookingEnable = true;
        public bool IsBookingEnable {
            get { return this.__isBookingEnable; }
            set { Set(() => IsBookingEnable, ref __isBookingEnable, value); }
        }

        private bool __isClientEnable = true;
        public bool IsClientEnable {
            get { return this.__isClientEnable; }
            set { Set(() => IsClientEnable, ref __isClientEnable, value); }
        }

        private bool __isDisplayAddionalExpenseMsg;
        public bool IsDisplayAddionalExpenseMsg {
            get { return __isDisplayAddionalExpenseMsg; }
            set { Set(() => IsDisplayAddionalExpenseMsg, ref __isDisplayAddionalExpenseMsg, value); }
        }

        private bool __isEnableCurrency = true;
        public bool IsEnableCurrency {
            get { return this.__isEnableCurrency; }
            set { Set(() => IsEnableCurrency, ref __isEnableCurrency, value); }
        }

        private bool __isEnableExpenseGrid;
        public bool IsEnableExpenseGrid {
            get { return this.__isEnableExpenseGrid; }
            set { Set(() => IsEnableExpenseGrid, ref __isEnableExpenseGrid, value); }
        }

        private bool __isEnableVoucherGrid;
        public bool IsEnableVoucherGrid {
            get { return this.__isEnableVoucherGrid; }
            set { Set(() => IsEnableVoucherGrid, ref __isEnableVoucherGrid, value); }
        }

        private bool __isFieldDisable;
        public bool IsFieldDisable {
            get { return this.__isFieldDisable; }
            set { Set(() => IsFieldDisable, ref __isFieldDisable, value); }
        }
        private bool __isPaymentMethod_DC = true;
        public bool IsPaymentMethod_DC {
            get { return this.__isPaymentMethod_DC; }
            set { Set(() => IsPaymentMethod_DC, ref __isPaymentMethod_DC, value); }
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
            get { return this.__isReceiptShow; }
            set { Set(() => IsReceiptShow, ref __isReceiptShow, value); }
        }

        private bool __isRelatedDocumentEnable = true;
        public bool IsRelatedDocumentEnable {
            get { return this.__isRelatedDocumentEnable; }
            set { Set(() => IsRelatedDocumentEnable, ref __isRelatedDocumentEnable, value); }
        }

        private bool __isucCounterEnable = true;
        public bool IsucCounterEnable {
            get { return this.__isucCounterEnable; }
            set { Set(() => IsucCounterEnable, ref __isucCounterEnable, value); }
        }

        private bool __isVoucherEnable = true;
        public bool IsVoucherEnable {
            get { return this.__isVoucherEnable; }
            set { Set(() => IsVoucherEnable, ref __isVoucherEnable, value); }
        }

        private bool _isBookingCompleted = true;
        public bool IsBookingCompleted {
            get { return this._isBookingCompleted; }
            set { Set(() => IsBookingCompleted, ref _isBookingCompleted, value); }
        }

        private decimal __unitPrice;
        public decimal UnitPrice {
            get { return __unitPrice; }
            set { Set(() => UnitPrice, ref __unitPrice, value); }
        }

        private decimal? __totalAmount = 0;
        public decimal? TotalAmount {
            get { return __totalAmount; }
            set {
                Set(() => TotalAmount, ref __totalAmount, value);
                switch (PaymentMethod) {
                    case "DC":
                    case "CASH":
                    case "BT":
                    case "AP": //Alipay
                    case "OS": //Oversea
                        BookingPickUpResultData.wExpenseAmt = 0;
                        break;

                    case "DA":
                    case "ST-CASH": //Sun Travel-Cash
                    case "ST-AP": //Sun Travel-Alipay
                    case "ST-BT": //Sun Travel-Bank Transfer
                    case "ST-CC": //Sun Travel-Credit Card
                        BookingPickUpResultData.wExpenseAmt = (long)__totalAmount;
                        break;

                    case "GC":
                        BookingPickUpResultData.wExpenseAmt = (long)__totalAmount;
                        break;
                }
            }
        }

        private GetAirticketDetailsByOrderNoResult __getAirticketDetailsResult;
        public GetAirticketDetailsByOrderNoResult GetAirticketDetailsResult {
            get { return __getAirticketDetailsResult; }
            set { Set(() => GetAirticketDetailsResult, ref __getAirticketDetailsResult, value); }
        }

        private GetBookingPickUpResult __bookingPickUpResultData;
        public GetBookingPickUpResult BookingPickUpResultData {
            get { return __bookingPickUpResultData; }
            set { Set(() => BookingPickUpResultData, ref __bookingPickUpResultData, value); }
        }

        private GetBookingResult __BookingResultData;
        public GetBookingResult BookingResultData {
            get { return __BookingResultData; }
            set { Set(() => BookingResultData, ref __BookingResultData, value); }
        }

        private GetDocumentByRefTable_ShareRt __getDocumentByRefTableRt;
        public GetDocumentByRefTable_ShareRt GetDocumentByRefTableRt {
            get { return __getDocumentByRefTableRt ?? (__getDocumentByRefTableRt = UcDocumentLstViewModel.GetDocumentByRefTableRt); }
        }

        private GetPassengerDetailsByBookingId_BookingResult _passInfo;
        public GetPassengerDetailsByBookingId_BookingResult PassInfo {
            get { return _passInfo; }
            set { Set(() => PassInfo, ref _passInfo, value); }
        }

        private GetTaskSheetLst_Base_ShareRt __taskSheetLstRt;
        public GetTaskSheetLst_Base_ShareRt TaskSheetLstRt {
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstViewModel.TaskSheetLstRt); }
        }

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

        private ICommand __removeVoucher;
        public ICommand removeVoucher {
            get { return __removeVoucher ?? (__removeVoucher = new RelayCommand<object>((param) => RemoveVoucher(param))); }
        }

        private ICommand _copyOrder;
        public ICommand CopyOrder {
            get { return _copyOrder ?? (_copyOrder = new RelayCommand<object>((param) => CopyOrderData(param))); }
        }

        private ICommand __openRelatedCashTransferCommand;
        public ICommand OpenRelatedCashTransferCommand {
            get { return __openRelatedCashTransferCommand ?? (__openRelatedCashTransferCommand = new RelayCommand(() => OpenRelatedCashTransfer())); }
        }

        private int __quantity;
        public int Quantity {
            get { return __quantity; }
            set { Set(() => Quantity, ref __quantity, value); }
        }

        private List<Option> __pickUpLst;
        public List<Option> PickUpLst {
            get { return this.__pickUpLst; }
            set { Set(() => PickUpLst, ref __pickUpLst, value); }
        }

        private List<Option> __statusLst;
        public List<Option> StatusLst {
            get { return this.__statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private List<SetPassengerTravelDocResult> __setPassengerTravelDocList { get; set; }
        private ObservableCollection<GetPassengerDetailsByBookingId_BookingResult> __passengerInfoListData;
        public ObservableCollection<GetPassengerDetailsByBookingId_BookingResult> PassengerInfoListData {
            get { return __passengerInfoListData; }
            set { Set(() => PassengerInfoListData, ref __passengerInfoListData, value); }
        }

        private ObservableCollection<Option> __airportLst;
        public ObservableCollection<Option> AirportLst {
            get { return __airportLst; }
            set { Set(() => AirportLst, ref __airportLst, value); }
        }

        private ObservableCollection<Option> __currencyLst;
        public ObservableCollection<Option> CurrencyLst {
            get { return this.__currencyLst; }
            set { Set(() => CurrencyLst, ref __currencyLst, value); }
        }

        private ObservableCollection<Option> __giftReasonLst;
        public ObservableCollection<Option> GiftReasonLst {
            get { return this.__giftReasonLst; }
            set { Set(() => GiftReasonLst, ref __giftReasonLst, value); }
        }

        private ObservableCollection<Option> __languageLst;
        public ObservableCollection<Option> LanguageLst {
            get { return this.__languageLst; }
            set { Set(() => LanguageLst, ref __languageLst, value); }
        }

        private ObservableCollection<Option> __paymentMethodLst;
        public ObservableCollection<Option> PaymentMethodLst {
            get { return this.__paymentMethodLst; }
            set { Set(() => PaymentMethodLst, ref __paymentMethodLst, value); }
        }

        private ObservableCollection<Option> __supplierLst;
        public ObservableCollection<Option> SupplierLst {
            get { return this.__supplierLst; }
            set { Set(() => SupplierLst, ref __supplierLst, value); }
        }

        private ObservableCollection<SeteVoucherResult> __RemoveVoucherLstData;
        public ObservableCollection<SeteVoucherResult> RemoveVoucherLstData {
            get { return __RemoveVoucherLstData; }
            set { Set(() => RemoveVoucherLstData, ref __RemoveVoucherLstData, value); }
        }

        // Voucher List
        private ObservableCollection<SeteVoucherResult> __voucherLstData;

        public ObservableCollection<SeteVoucherResult> VoucherLstData {
            get { return __voucherLstData; }
            set { Set(() => VoucherLstData, ref __voucherLstData, value); }
        }

        private Option __selectedDepartAirport;
        public Option SelectedDepartAirport {
            get { return this.__selectedDepartAirport; }
            set {
                Set(() => SelectedDepartAirport, ref __selectedDepartAirport, value);
                DepartAirport = value != null ? value.Key : string.Empty;
            }
        }

        private Option __selectedDestination;
        public Option SelectedDestination {
            get { return this.__selectedDestination; }
            set {
                Set(() => SelectedDestination, ref __selectedDestination, value);
                Destination = value != null ? value.Key : string.Empty;
            }
        }
        private Provider.PickupServiceSupplierSuggestionProvider __supplierSuggestionProvider;
        public Provider.PickupServiceSupplierSuggestionProvider SupplierSuggestionProvider {
            get { return __supplierSuggestionProvider ?? (__supplierSuggestionProvider = new Provider.PickupServiceSupplierSuggestionProvider()); }
        }

        private Option __selectedSupplier;
        public Option SelectedSupplier {
            get { return this.__selectedSupplier; }
            set {
                Set(() => SelectedSupplier, ref __selectedSupplier, value);
                if (BookingPickUpResultData != null) {
                    if (value != null) { BookingPickUpResultData.wTravelAgencyRid = long.Parse(value.Key); }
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

        private string __passengerStatus;
        public string PassengerStatus {
            get { return __passengerStatus; }
            set { Set(() => PassengerStatus, ref __passengerStatus, value); }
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
                        BookingPickUpResultData.wExpenseAmt = 0;
                        break;

                    case "DA": //Debit in account
                    case "ST-CASH": //Sun Travel-Cash
                    case "ST-AP": //Sun Travel-Alipay
                    case "ST-BT": //Sun Travel-Bank Transfer
                    case "ST-CC": //Sun Travel-Credit Card
                        BookingPickUpResultData.wExpenseAmt = TotalAmount != null ? (decimal)TotalAmount : 0;
                        break;

                    case "GC": //Gifts from company
                        BookingPickUpResultData.wExpenseAmt = TotalAmount != null ? (decimal)TotalAmount : 0;
                        break;

                    default:
                        BookingPickUpResultData.wExpenseAmt = 0;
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

        private string __pickUpServicestatus;
        public string PickUpServicestatus {
            get { return this.__pickUpServicestatus; }
            set { Set(() => PickUpServicestatus, ref __pickUpServicestatus, value); }
        }

        private string __receiptNo;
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

        private string __selectedGiftReasonCd = "";
        public string SelectedGiftReasonCd {
            get { return this.__selectedGiftReasonCd; }
            set { Set(() => SelectedGiftReasonCd, ref __selectedGiftReasonCd, value); }
        }

        private string __statusName;
        public string StatusName {
            get { return this.__statusName; }
            set { Set(() => StatusName, ref __statusName, value); }
        }
        private string __supplierName;
        public string SupplierName {
            get { return this.__supplierName; }
            set { Set(() => SupplierName, ref __supplierName, value); }
        }
        private string __destinationName;
        public string DestinationName {
            get { return this.__destinationName; }
            set { Set(() => DestinationName, ref __destinationName, value); }
        }
        private string __departAirportName;
        public string DepartAirportName {
            get { return this.__departAirportName; }
            set { Set(() => DepartAirportName, ref __departAirportName, value); }
        }

        private UcAdditionalExpensesLstViewModel __ucAdditionalExpensesLstVM;
        public UcAdditionalExpensesLstViewModel ucAdditionalExpensesLstVM {
            get {
                if (__ucAdditionalExpensesLstVM == null) {
                    __ucAdditionalExpensesLstVM = new UcAdditionalExpensesLstViewModel() {
                        wOtherExpText = Lang.wAddExp,
                        AddAdditonalExpensesCmd = new RelayCommand(() => AdditionalDetailsCmd()),
                        EditAdditionalExpCmd = new RelayCommand<object>((param) => EditAdditonalExpenseDetails(param)),
                        DeleteAdditionalExpCmd = new RelayCommand<object>((param) => DeleteAdditonalExpenseDetails(param))
                    };
                    __ucAdditionalExpensesLstVM.PropertyChanged += __ucAdditionalExpensesLstVM_PropertyChanged;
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
                    __ucCashTransferVM = new UcCashTransferViewModel {
                        AddCashTransferCmd = new RelayCommand(() => AddCashTransfer()),
                        EditCashTransferCmd = new RelayCommand<object>((param) => EditCashTransfer(param))
                    };
                    __ucCashTransferVM.PropertyChanged += __ucCashTransferVM_PropertyChanged;
                }

                return __ucCashTransferVM;
            }
        }

        private UcDateViewModel __ucApplyDateVM;
        public UcDateViewModel UcApplyDt {
            get {
                //Load when using control
                if (__ucApplyDateVM == null) {
                    __ucApplyDateVM = new UcDateViewModel() {
                        wDate = DateTime.Now,
                        IsShowYear = false,
                        IsShowYearMth = false,
                        IsShowDateText = false,
                        IsShowDate = true,
                        IsShowTime = true
                    };
                    __ucApplyDateVM.PropertyChanged += __ucApplyDateVM_PropertyChanged;
                }
                return __ucApplyDateVM;
            }
        }

        private UcDateViewModel __ucArrivalDateVM;
        public UcDateViewModel UcArrivalDt {
            get {
                //Load when using control
                if (__ucArrivalDateVM == null) {
                    __ucArrivalDateVM = new UcDateViewModel() {
                        IsShowYear = false,
                        IsShowYearMth = false,
                        IsShowDateText = false,
                        IsShowDate = true,
                        IsShowTime = true
                    };
                    __ucArrivalDateVM.PropertyChanged += __ucArrivalDateVM_PropertyChanged;
                }
                return __ucArrivalDateVM;
            }
        }

        private UcDateViewModel __ucDepartDateVM;
        public UcDateViewModel UcDepartDt {
            get {
                //Load when using control
                if (__ucDepartDateVM == null) {
                    __ucDepartDateVM = new UcDateViewModel() {
                        IsShowYear = false,
                        IsShowYearMth = false,
                        IsShowDateText = false,
                        IsShowDate = true,
                        IsShowTime = true
                    };
                    __ucDepartDateVM.PropertyChanged += __ucDepartDateVM_PropertyChanged1;
                }
                return __ucDepartDateVM;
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

        public UcDebitDateViewModel __uCDebitDateVM;
        public UcDebitDateViewModel UCDebitDateVM {
            get {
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
        public PickupServiceDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
            __oldPickUpResult = new GetBookingPickUpResult();
            __oldVoucherLstData = new ObservableCollection<SeteVoucherResult>();
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        protected override long? BookingRefRid => this.BookingPickUpResultData?.wBookingRid;

        protected override GetBookingReceiptRt GetBookingReceiptRt() {
            return new GetBookingReceiptRt {
                FunctionCd = this.FunctionCd,
                CustomerName = this.UcStrCounterAndAccountVM.wOwnerName,
                CustomerPhone = this.UcStrCounterAndAccountVM.wOwnerAuthTelephone,
                CreateUsrName = this.BookingPickUpResultData.wCreatedByCName,
                ReceitNo = this.BookingPickUpResultData.wRefNo,//發票單號為eBooking.wRefNo
                CurrencyType = this.BookingPickUpResultData.wCurrCode,
                PayMethod = this.PaymentMethodLst.FirstOrDefault(item => item.Key == this.PaymentMethod)?.Title?.Replace($"{this.PaymentMethod} - ", ""),
                Bookings = new BookingRt[] {
                    new BookingRt {
                        BookingRid = this.BookingRefRid,
                        BookingRefNo = this.BookingPickUpResultData.wRefNo,
                        BookingType = Lang.wPickupService,
                        UnitPrice = this.TotalAmount,
                        Quantity = 1,
                        DebitDate = this.UCDebitDateVM.wDebitDate,
                        Contents = new BookingPickupInfo[] {
                            new BookingPickupInfo {
                                ServiceType =  this.PickUpLst.FirstOrDefault(item => item.Key == this.BookingPickUpResultData.wServiceType)?.Title.Replace($"{this.BookingPickUpResultData.wServiceType} - ", ""),
                                DateTime = this.BookingPickUpResultData.wApplyDt
                            }
                        }
                    }
                }
            };
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                if (__oldPickUpResult != null) {
                    if (__oldPickUpResult.wOrderNo != BookingPickUpResultData.wOrderNo ||
                       __oldPickUpResult.wArrivalDt != BookingPickUpResultData.wArrivalDt ||
                       __oldPickUpResult.wDepartDt != BookingPickUpResultData.wDepartDt ||
                       __oldPickUpResult.wApplyDt != BookingPickUpResultData.wApplyDt ||
                       __oldPickUpResult.wServiceType != BookingPickUpResultData.wServiceType ||
                       __oldPickUpResult.wDisplayName != BookingPickUpResultData.wDisplayName ||
                       __oldPickUpResult.wTotalCost != BookingPickUpResultData.wTotalCost ||
                       __oldPickUpResult.wUseBlackCard != BookingPickUpResultData.wUseBlackCard ||
                       __oldPickUpResult.wRemark != BookingPickUpResultData.wRemark ||
                       __oldPickUpResult.wBookingStatus != BookingPickUpResultData.wBookingStatus)
                        IsDirty = true;
                }
            }

            return base.Before_CloseCommand();
        }

        public override bool Before_SaveCommand() {
            if (!BeforeSaveBookingResult()) {
                return false;
            } else if (!BeforeSaveBookingPickUpResult()) {
                return false;
            }

            string strStatus = BookingPickUpResultData?.wBookingStatus ?? "P";
            if (strStatus == "C"
                && __oldDepositAmt > 0
                && Convert.ToDateTime(UCDebitDateVM.wDebitDate).Date != Convert.ToDateTime(UcStrCounterAndAccountVM.wDepositDebitDate).Date) {
                if (MessageBox.Show(Lang.msg_DifferenceDates_IsSave, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                    return false;
                }
            }

            ShowAddionalExpInProgressMsg(true);

            return base.Before_SaveCommand();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            IsAdditionalExpCancel = false;
            if (pRtn != null) {
                if (string.Equals(pFunctionCd, "UCVOUCHERLST") && ((string.IsNullOrEmpty(pRtn.bFunctionCd)) || (!pRtn.bFunctionCd.ToLower().Equals("additionalexpensedtl")))) {
                    AddVoucherLstData(pRtn);
                }
                if (pRtnType == PopupResultType.Cancel && string.Equals(pFunctionCd, "ADDITIONALEXPENSEDTL")) {
                    IsAdditionalExpCancel = true;
                }
            }

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }
        public override void Preload() {
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.PrintCommand, false);
            Set_CommandEnable(CommandLst.SMSCommand, false);
            Set_CommandEnable(CommandLst.PreviewCommand, false);
            Set_CommandEnable(CommandLst.SpecialCommand, false);
            Set_CommandEnable(CommandLst.ExportCommand, false);
            Set_CommandEnable(CommandLst.ApproveCommand, false);
            Set_CommandEnable(CommandLst.SavePrintCommand, false);

            this.OnLoaded();
        }
        private async void OnLoaded() {
            this.IsBusy = true;

            this.IsVisAddMode = Visibility.Collapsed;
            this.IsShowCopy = Visibility.Hidden;
            this.BookingResultData = new GetBookingResult();
            this.BookingPickUpResultData = new GetBookingPickUpResult();
            this.RemoveVoucherLstData = new ObservableCollection<SeteVoucherResult>();
            this.__oldBookingResult = new GetBookingResult();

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
            if (ParamIn.bPageActionType != null && ParamIn.bPageActionType.Equals("PickupServiceTravelPackage")) {
                if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                    BookingPickUpResultData.wApplyDt = DateTime.Now;
                    BookingPickUpResultData.wArrivalDt = DateTime.Now;
                    BookingPickUpResultData.wDepartDt = DateTime.Now;
                    EnablePickUpServiceFieldsForTravelPkg();
                    IsFieldDisable = true;
                    IsReceiptShow = true;
                    UCDebitDateVM.UcUpdatedbyVM.IsShow = false;
                    IsEnableExpenseGrid = true;
                    IsEnableVoucherGrid = true;
                    if (ParamIn != null && ParamIn.bData != null) {
                        PaymentMethod = "DA";
                        BookingPickUpResultData.wCurrCode = "HKD";
                        ActionBookingTravelPkgResultData = (ParamIn.bData as ActionBookingTravelPackageRt);
                        if (ActionBookingTravelPkgResultData != null) {
                            UcTravelPackageVM.wTravePkgRid = ActionBookingTravelPkgResultData.pBookingTravelPackageResult.RowID.ToString();
                            BookingResultData.wTravePkgRid = ActionBookingTravelPkgResultData.pBookingTravelPackageResult.RowID;
                            await SetBookingDetailsByTravelPackage(ActionBookingTravelPkgResultData);
                        }
                        KeepPickUpOldValues();
                    }
                    __oldBookingResult.wTravePkgRid = ActionBookingTravelPkgResultData.pBookingTravelPackageResult.RowID;
                } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    EnablePickUpServiceFieldsForTravelPkg();

                    if (BookingPickUpResultData != null) {
                        LoadBookingDetails(BookingPickUpResultData);
                        await LoadBookingDetailData();
                        BookingResultData.wTravePkgRid = BookingPickUpResultData.wTravePkgRid;//測試是否可刪
                        //如果該條record是昨天createb，按金 = 0 ,訂單 = 處理中，按金日期= 昨天的日期，但今天再開的時候，就要自動update至今天的日期
                        if (BookingResultData?.wDepositAmt == 0 && BookingPickUpResultData?.wBookingStatus == "P") {
                            BookingResultData.wDepositDebitDt = DateTime.Now.Date;
                            UcStrCounterAndAccountVM.wDepositDebitDate = DateTime.Now.Date;
                        }

                        KeepPickUpOldValues();
                    }
                }
            } else {
                UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
                UcStrCounterAndAccountVM.IsUpdate = false;
                UcStrCounterAndAccountVM.LoadData(false);
                UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

                if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                    BookingPickUpResultData.wApplyDt = DateTime.Now;
                    BookingPickUpResultData.wArrivalDt = DateTime.Now;
                    BookingPickUpResultData.wDepartDt = DateTime.Now;
                    IsFieldDisable = true;
                    IsReceiptShow = true;
                    UCDebitDateVM.UcUpdatedbyVM.IsShow = false;
                    IsEnableExpenseGrid = true;
                    IsEnableVoucherGrid = true;
                    UcStrCounterAndAccountVM.IsEnable = true;
                    UCDebitDateVM.IsEnable = true;
                    BookingPickUpResultData.wCurrCode = "HKD";
                    BookingPickUpResultData.wOrderNo = string.Empty;
                    RelatedOrderNo = BookingPickUpResultData.wRelatedOrderNo = string.Empty;

                    BookingPickUpResultData.wPaymentMethod = PaymentMethod = "DA";
                    BookingPickUpResultData.wBookingStatus = "";
                    UCDebitDateVM.wExpenseDateTime = DateTime.Now;
                    KeepPickUpOldValues();
                } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    if (LoginInfo.RoleFunctionList.Where(q => q.wFunctionCd == FunctionCd && q.wActionType == "COPY").Any()) {
                        IsShowCopy = Visibility.Visible;
                    }
                    GetDocumentByRefTableRt.pRefRID = BookingPickUpResultData.wBookingRid;
                    GetDocumentByRefTableRt.pRefTable = "eBooking";
                    PickUpServicestatus = BookingPickUpResultData.wBookingStatus;
                    LoadBookingDetails(BookingPickUpResultData);
                    await LoadBookingDetailData();
                    //UC TaskSheetLst
                    if (BookingPickUpResultData.wBookingRid > 0) {
                        IsVisAddMode = Visibility.Visible;
                        TaskSheetLstRt.pRelatedRid = BookingPickUpResultData.wBookingRid;
                        TaskSheetLstRt.pRelatedType = "eBooking";
                    }
                    PaymentMethod = BookingPickUpResultData.wPaymentMethod;

                    //如果該條record是昨天createb，按金 = 0 ,訂單 = 處理中，按金日期= 昨天的日期，但今天再開的時候，就要自動update至今天的日期
                    if (BookingResultData?.wDepositAmt == 0 && BookingPickUpResultData?.wBookingStatus == "P") {
                        BookingResultData.wDepositDebitDt = DateTime.Now.Date;
                        UcStrCounterAndAccountVM.wDepositDebitDate = DateTime.Now.Date;
                    }

                    KeepPickUpOldValues();
                } else if (ParamIn.bActionType.Equals(ActionType.COPY)) {
                    IsFieldDisable = true;
                    IsReceiptShow = true;
                    UCDebitDateVM.UcUpdatedbyVM.IsShow = false;
                    IsEnableExpenseGrid = true;
                    IsEnableVoucherGrid = true;
                    UcStrCounterAndAccountVM.IsEnable = true;
                    UCDebitDateVM.IsEnable = true;

                    ActionBookingPickUpRt actionBooking = ParamIn.bData as ActionBookingPickUpRt;
                    GetBookingResult tempResult = new GetBookingResult();
                    RollsMary.Share.Utils.CopyClassProperties(actionBooking.pBookingResult, ref tempResult);
                    BookingResultData = tempResult;
                    ParamIn.bData = BookingPickUpResultData = actionBooking.pBookingPickUpResult;

                    await LoadBookingDetailData();
                    LoadBookingDetails(BookingPickUpResultData);
                    UCDebitDateVM.wDebitDate = DateTime.Now.Date;
                    UCDebitDateVM.wExpenseDateTime = DateTime.Now;
                    UCDebitDateVM.UcUpdatedbyVM.IsShow = false;
                    PickUpServicestatus = BookingPickUpResultData.wBookingStatus;
                    KeepPickUpOldValues();
                    ParamIn.bActionType = ActionType.INSERT;
                }
            }

            __original_Status = BookingPickUpResultData != null ? BookingPickUpResultData.wBookingStatus : "";
            __oldDepositAmt = BookingResultData?.wDepositAmt;
            string tempStatus = string.IsNullOrEmpty(BookingPickUpResultData.wBookingStatus) ? "P" : BookingPickUpResultData.wBookingStatus;
            StatusName = StatusLst.Find(x => x.Key == tempStatus).Title;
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

            if (PaymentMethod == "DC" && UcCashTransferVM != null && UcCashTransferVM.CashTransferLst_UserControlData != null && UcCashTransferVM.CashTransferLst_UserControlData.Count > 0)
                IsPaymentMethod_DC = false;

            var _result = CRM.Share.Global.OptionLst.AirportLst.GetAirportLst(isIncludeTerminate: true);
            SelectedDestination = _result?.Where(dl => dl.Key == BookingPickUpResultData?.wDestination).FirstOrDefault();
            SelectedDepartAirport = _result?.Where(dl => dl.Key == BookingPickUpResultData?.wDepartAirport).FirstOrDefault();

            var _supplierLst = CRM.Share.Global.OptionLst.TravelAgency.GetPickupTravelAgencyLst(true);
            SelectedSupplier = _supplierLst.Where(dl => dl.Key == BookingPickUpResultData.wTravelAgencyRid.ToString()).FirstOrDefault();

            UcStrCounterAndAccountVM.IsInitState = false;
            __isFirstLoad = false;
            base.Preload();
            this.IsBusy = false;
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                case "ADDITIONALEXPENSESLST":
                    OnDeleteAdditionalExpenseData(pParam.bData as AdditionalExpensesDetails);
                    break;

                case "PICKUPSERVICEDTL":
                    OnDeletePassengerInfoData(pParam.bData as GetPassengerDetailsByBookingId_BookingResult);
                    break;

                case "VOUCHERLST":
                    OnDeleteVoucherData(pParam.bData as SeteVoucherResult);
                    break;
            }
        }

        public override void Run_CancelCommand() {
            StatusCoOrdination(PickUpServicestatus, "CL");
            PickUpServicestatus = "CL";
            UCDebitDateVM.Status = PickUpServicestatus;
            UCDebitDateVM.IsDebitDateEnable = false;
            UCDebitDateVM.IsExpenseDateEnable = true;
            UCDebitDateVM.wCancelDate = DateTime.Now.Date;
            UCDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
            UCDebitDateVM.IsCancelReasonEnable = true;
            BookingPickUpResultData.wBookingStatus = PickUpServicestatus;
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            StatusName = StatusLst.Find(x => x.Key == PickUpServicestatus).Title;

            //if (BookingPickUpResultData != null)
            //    LockUnLockFields(BookingPickUpResultData.wBookingStatus);
            UCDebitDateVM.IsCancelDebitVisible = false;
            UCDebitDateVM.IsCancelVisible = true;

            base.Run_CancelCommand();
        }

        public override void Run_ConfirmPaymentCommand() {
            string tempBookingStatus = BookingPickUpResultData.wBookingStatus;
            BookingPickUpResultData.wBookingStatus = "C";

            //取消按金金額
            UcStrCounterAndAccountVM.wDepositAmt = 0;

            if (!BeforeSaveBookingResult()) {
                BookingPickUpResultData.wBookingStatus = tempBookingStatus;
                return;
            } else if (!BeforeSaveBookingPickUpResult()) {
                BookingPickUpResultData.wBookingStatus = tempBookingStatus;
                return;
            }
            //验证通过还原成原来的状态 以防 影响下面
            BookingPickUpResultData.wBookingStatus = tempBookingStatus;
            if (!string.IsNullOrEmpty(PickUpServicestatus))
                StatusCoOrdination(PickUpServicestatus, "C");
            else
                StatusCoOrdination("P", "C");

            PickUpServicestatus = "C";
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            BookingPickUpResultData.wBookingStatus = PickUpServicestatus;
            StatusName = StatusLst.Find(x => x.Key == PickUpServicestatus).Title;

            //if (BookingPickUpResultData != null)
            //    LockUnLockFields(BookingPickUpResultData.wBookingStatus);
            UCDebitDateVM.IsOtherReasonVisible = false;
            UCDebitDateVM.IsCancelVisible = false;

            base.Run_ConfirmPaymentCommand();
        }

        public override async void Run_DelCommand() {
            this.IsBusy = true;
            try {
                ActionPickUpBookingResultData = new ActionBookingPickUpRt() { bIp = LoginInfo.wCurrentIp };
                GetBookingPickUpResult result = BookingPickUpResultData;
                ActionBookingPickUpRt _rt = new ActionBookingPickUpRt();
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();
                ActionPickUpBookingResultData.pBookingPickUpResult = new GetBookingPickUpResult();
                ActionPickUpBookingResultData.pBookingPickUpResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionPickUpBookingResultData.pBookingPickUpResult.RowID = result.RowID;

                if (result.wBookingStatus == "C")
                    ActionPickUpBookingResultData.pBookingPickUpResult.wBookingStatus = "RF";
                else
                    ActionPickUpBookingResultData.pBookingPickUpResult.wBookingStatus = "CL";

                ActionPickUpBookingResultData.pBookingPickUpResult.wStatus = 'A';
                ActionPickUpBookingResultData.pBookingPickUpResult.wUseBlackCard = 'N';
                ActionPickUpBookingResultData.pBookingPickUpResult.wUpdDt = RollsMary.Share.Utils.Now;
                ActionPickUpBookingResultData.pBookingPickUpResult.wCrtDt = RollsMary.Share.Utils.Now;

                ActionPickUpBookingResultData.pAdditionalExpenses = new List<AdditionalExpensesResult>().ToArray();

                ActionPickUpBookingResultData.pVoucherResult = new List<SeteVoucherResult>().ToArray();
                this.LoadVoucherDataCallback(LoadVoucherData(result.wBookingRid));
                if (VoucherLstData != null && VoucherLstData.Count > 0) {
                    ActionPickUpBookingResultData.pVoucherResult = VoucherLstData.ToArray();
                }

                ActionPickUpBookingResultData.pBookingResult = new SetBookingResult();
                ActionPickUpBookingResultData.pBookingResult.RowID = result.wBookingRid;
                ActionPickUpBookingResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionPickUpBookingResultData.pBookingResult.wCancelBy = LoginInfo.wUserRid.GetValueOrDefault();
                ActionPickUpBookingResultData.pBookingResult.wBookingStatus = "DL";

                _rt = ActionPickUpBookingResultData;
                _rt.bActionType = 'D';
                ParamIn.bActionType = ActionType.DELETE;
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;

                ActionBookingPickUpRp _rp = await Task.Factory.StartNew(() => __repository.ActionBookingPickUp(_rt, ParamIn.bActionType));
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "PickUp Booking Details", ParamIn.bActionType.ToString(), _rp.msg));
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "PickUp Booking", ex.Message));
            } finally {
                this.IsBusy = false;
            }

            base.Run_DelCommand();
            base.Run_CloseCommand();
        }

        public override void Run_RefundCommand() {
            StatusCoOrdination(PickUpServicestatus, "RF");
            PickUpServicestatus = "RF";
            UCDebitDateVM.Status = PickUpServicestatus;
            UCDebitDateVM.IsDebitDateEnable = false;
            UCDebitDateVM.IsExpenseDateEnable = true;
            UCDebitDateVM.IsCancelVisible = true;
            UCDebitDateVM.IsCancelDebitVisible = true;
            UCDebitDateVM.wCancelDate = DateTime.Now.Date;
            UCDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
            UCDebitDateVM.IsCancelReasonEnable = true;
            BookingPickUpResultData.wBookingStatus = PickUpServicestatus;
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            StatusName = StatusLst.Find(x => x.Key == PickUpServicestatus).Title;

            //if (BookingPickUpResultData != null)
            //    LockUnLockFields(BookingPickUpResultData.wBookingStatus);

            base.Run_RefundCommand();
        }

        public override void Run_ResetCommand() {
            base.Run_ResetCommand();
        }

        public override void Run_SaveCommand() {
            try {
                SaveBookingResults(base.UpdateUserRid.GetValueOrDefault(0));
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Leading Detail", ParamIn.bActionType.ToString(), ex.Message));
            }
            base.Run_SaveCommand();
        }

        public override void Run_UnqualifiedCommand() {
            //取消按金的日期 不可早於 確認該筆按金時的日期
            if (BookingResultData != null && BookingResultData.wDepositAmt > 0 &&
                (UCDebitDateVM.wDebitDate < BookingResultData.wDepositDebitDt)) {
                ShowMessage(DialogType.Caution, Lang.msgCancelDepositError);
                return;
            }

            if (this.BookingPickUpResultData?.wBookingRid > 0) {
                var result = new GetUnqualifiedResult {
                    wAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount,
                    wBookingRid = this.BookingPickUpResultData.wBookingRid,
                    wBookingType = "eBooking"
                };
                ModelBase _param = new ModelBase() { bData = result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.PICKUPSERVICEDTL };
                CreatePopup(typeof(UnqualifiedDtlView), "", _param, true, ActionType.INSERT, true, false);

                if (_param.bRefNo == "UNQUILIFED" && _param.bRowID > 0) {
                    BookingPickUpResultData.wUnqualifiedRid = _param.bRowID;
                    Set_CommandEnable(CommandLst.Ext1Command, false);
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                    Set_CommandEnable(CommandLst.Ext3Command, false);
                    StatusCoOrdination(PickUpServicestatus, "UQ");
                    PickUpServicestatus = "UQ";
                    UCDebitDateVM.Status = PickUpServicestatus;
                    UCDebitDateVM.IsDebitDateEnable = false;
                    UCDebitDateVM.IsExpenseDateEnable = true;
                    BookingPickUpResultData.wBookingStatus = PickUpServicestatus;
                    UcStrCounterAndAccountVM.wDepositAmt = 0;
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    StatusName = StatusLst.Find(x => x.Key == PickUpServicestatus).Title;

                    //if (BookingPickUpResultData != null)
                    //    LockUnLockFields(BookingPickUpResultData.wBookingStatus);
                    UCDebitDateVM.IsOtherReasonVisible = false;
                    UCDebitDateVM.IsCancelVisible = false;

                    result = _param.bData as GetUnqualifiedResult;
                    if (result?.wUpdBy > 0) {
                        // Update this.BookingResult
                        this.SetBookingDetailObject();

                        // Save RF Result
                        this.SaveBookingResults(result.wUpdBy);
                    }

                }
            }
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.PICKUPSERVICEDTL;
            ModuleTitle = "PICKUPSERVICEDTL";
            TitleName = Lang.type_PICKUPSERVICEDETAILS_Core;

            if (BookingPickUpResultData != null) {
                /*------- Status Management Comman Code Started ----*/
                TypeOfBooking = BookingType.PICKUPSERVICE;
                BookingStatus = BookingPickUpResultData.wBookingStatus;
                UpdateActionBarStausButtonHandler();
                /*------- Status Management Comman Code Ended ----*/
            }

            if (BookingPickUpResultData != null)
                LockUnLockFields(BookingPickUpResultData.wBookingStatus);
            if (BookingPickUpResultData != null && BookingPickUpResultData.wBookingStatus != null
                && BookingPickUpResultData.wBookingStatus.ToLower().Equals("rf")) {
                UCDebitDateVM.IsEnableCancelDebitDate = false;
            }
            base.Set_ViewModel();
        }
        #endregion OVERRIDE FUNCTIONS

        #region EVENTS
        private void __ucAdditionalExpensesLstVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("ucAdditionalExpensesLstViewModel" + "_" + e.PropertyName);
        }

        private void __ucApplyDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDateViewModel" + "_" + e.PropertyName);
        }

        private void __ucArrivalDateVM_PropertyChanged(object pSender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wDate") {
                if (UcArrivalDt.wDate < UcDepartDt.wDate) {
                    UcArrivalDt.wDate = UcDepartDt.wDate;
                    UcArrivalDt.wDateTextChanges = UcDepartDt.wDate.ToString();
                }
            }

            RaisePropertyChanged("UcDateViewModel" + "_" + e.PropertyName);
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

        private void __ucDepartDateVM_PropertyChanged(object pSender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wDate") {
                UcArrivalDt.wDisplayStartDate = UcDepartDt.wDate;
                if (UcArrivalDt.wDate < UcDepartDt.wDate) {
                    UcArrivalDt.wDate = UcDepartDt.wDate;
                }
            }
        }

        private void __ucDepartDateVM_PropertyChanged1(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDateViewModel" + "_" + e.PropertyName);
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
                    if (string.IsNullOrEmpty(BookingPickUpResultData.wBookingStatus) || BookingPickUpResultData.wBookingStatus == "P") {
                        if (__ucTravelPackageVM.IsUseTravelPackage) {
                            PaymentMethod = "TP";
                            BookingPickUpResultData.wExpenseAmt = 0;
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
        #endregion EVENTS

        #region ASYNC CALLS
        private async Task<bool> LoadData(long pBookingRid) {
            bool hasError = false;
            if (pBookingRid > 0) {
                try {
                    GetBookingRp _bookingRp = null;
                    GetBookingPickUpRp _pickUpRp = null;

                    await Task.Factory.StartNew(() => {
                        Parallel.Invoke(
                            () => _bookingRp = LoadBookingData(pBookingRid),
                            () => _pickUpRp = LoadPickUpData(pBookingRid));
                    });

                    if (!hasError)
                        hasError = this.LoadBookingDataCallback(_bookingRp);

                    if (!hasError)
                        hasError = this.LoadPickUpDataCallback(_pickUpRp);

                    if (!hasError) {
                        GeteVoucherRp _voucherRp = null;
                        GetAdditionalExpenseByBookingRidRp _addExpRp = null;
                        GetPassengerDetailsByBookingIdRp _passengerRp = null;

                        await Task.Factory.StartNew(() => {
                            Parallel.Invoke(
                                 () => _voucherRp = LoadVoucherData(pBookingRid),
                                 () => _addExpRp = LoadAdditionalExpenseData(pBookingRid),
                                 () => _passengerRp = LoadPassengerData(pBookingRid)
                                );
                        });

                        this.LoadVoucherDataCallback(_voucherRp);
                        this.LoadAdditionalExpenseDataCallback(_addExpRp);
                        this.LoadPassengerDataCallback(_passengerRp);

                        this.LoadBookingRelatedExpTran(pBookingRid);
                        this.LoadCashTransfer(pBookingRid);
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wPickUpBookingNo, ParamIn.bActionType.ToString(), e.Message));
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
                        __oldBookingResult = (GetBookingResult)RollsMary.Share.Utils.CloneObject(BookingResultData);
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
        private GetBookingPickUpRp LoadPickUpData(long pBookingRid) {
            var _rt = new GetBookingPickUpRt() {
                pBookingRid = pBookingRid,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetBookingPickUp(_rt);
        }
        private bool LoadPickUpDataCallback(GetBookingPickUpRp _rp) {
            bool hasError = true;
            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        BookingPickUpResultData = _rp.wLst.First();
                        if (!string.IsNullOrEmpty(BookingPickUpResultData.wArrivalDateTime))
                            BookingPickUpResultData.wArrivalDt = Convert.ToDateTime(BookingPickUpResultData.wArrivalDateTime);
                        if (!string.IsNullOrEmpty(BookingPickUpResultData.wApplyDateTime))
                            BookingPickUpResultData.wApplyDt = Convert.ToDateTime(BookingPickUpResultData.wApplyDateTime);
                        if (!string.IsNullOrEmpty(BookingPickUpResultData.wDepartDateTime))
                            BookingPickUpResultData.wDepartDt = Convert.ToDateTime(BookingPickUpResultData.wDepartDateTime);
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

            __oldVoucherLstData = new ObservableCollection<SeteVoucherResult>(VoucherLstData);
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
                    addExpInfo.wCreatedByCName = result.wCreatedByCName;
                    addExpInfo.wUpdByCName = result.wUpdByCName;
                    addExpInfo.wAgentCode_Display = result.wDebitAccount;
                    addExpInfo.wSpaRid = result.wSpaRid;
                    addExpInfo.wRestaurantRid = result.wRestaurantRid;
                    addExpInfo.wOtherReason = (result.wOtherReason == null ? string.Empty : result.wOtherReason);
                    addExpInfo.wTravelAgencyRid = result.wTravelAgencyRid;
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
                ucAdditionalExpensesLstVM.AdditionalExpensesList = addExpLst;
            }
            SetAdditionalFee();
            ShowAddionalExpInProgressMsg();
        }
        private GetPassengerDetailsByBookingIdRp LoadPassengerData(long pBookingRid) {
            var _rt = new GetPassengerDetailsByBookingIdRt() {
                pBookingRid = pBookingRid,
                pwType = BookingType.PICKUPSERVICE.ToString(),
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
                }
                //PassengerInfoListData = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>(response.wLst);
                PassengerInfoListData = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>(_rp.wLst.GroupBy(item => item.RowID).SelectMany(group => new[] { group.FirstOrDefault() }, (group, value) => value));
            } else
                PassengerInfoListData = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>();
        }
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
        private async Task<AdditionalExpenseServiceCounter> LoadAdditionalExpenseServiceCounterData(long pBookingRefRid) {
            var additionalExpenseServiceCounter = new AdditionalExpenseServiceCounter();

            if (pBookingRefRid > 0) {
                var _rp = await Task.Factory.StartNew(() => this.LoadBookingData(pBookingRefRid));

                GetBookingResult bookingResult = null;
                if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {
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
                pwType = string.Empty,
                pwStatus = 'A',
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return string.IsNullOrWhiteSpace(pAgentCodeIn) ? null : __repository.GetAgentAuthList_ByAgentCodeInForPassenger(_rt);
        }

        private async void SaveBookingResults(long pUpdBy) {

            // 如果沒有經手人，拋出異常
            if (pUpdBy <= 0)
                throw new ArgumentException(Lang.global_msgMissActionCode);

            this.IsBusy = true;
            try {
                if (BookingResultData == null)
                    return;
                if (string.IsNullOrEmpty(BookingPickUpResultData.wBookingStatus)) {
                    BookingPickUpResultData.wBookingStatus = "P";
                    //BookingPickUpResultData.wPickupStatusTitle = "In Progress";
                }
                //获取扣數櫃台的貨幣
                BookingPickUpResultData.wCurrCode = this.GetDebitCounterCurrrCode(BookingResultData.wDebitCounterRid);
                ActionBookingPickUpRt actionBooking = new ActionBookingPickUpRt();
                actionBooking.pBookingResult = new SetBookingResult() {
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
                    wUpdBy = pUpdBy,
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
                    wBookingStatus = BookingPickUpResultData.wBookingStatus,
                    wCoordinator = UcStrCounterAndAccountVM.wCoordinator,
                    wIsUser = UcStrCounterAndAccountVM.IsUser ? 'Y' : 'N',
                    wUser = UcStrCounterAndAccountVM.wUser
                };

                actionBooking.pBookingPickUpResult = LoadBookingPickUpResult(pUpdBy);
                // set Voucher Lst Data

                if (RemoveVoucherLstData?.Count > 0) {
                    foreach (var _rec in RemoveVoucherLstData) {
                        VoucherLstData.Add(_rec);
                    }
                }
                if (actionBooking.pBookingPickUpResult.wBookingStatus.Equals("CL") || actionBooking.pBookingPickUpResult.wBookingStatus.Equals("RF") || actionBooking.pBookingPickUpResult.wBookingStatus.Equals("UQ")) {
                    if (VoucherLstData != null && VoucherLstData.Count > 0) {
                        VoucherLstData.Select(c => { c.wStatus = "T"; return c; }).ToList();
                    }
                }
                if (VoucherLstData != null)
                    actionBooking.pVoucherResult = VoucherLstData.Foreach(item => { item.wUpdBy = pUpdBy; item.wUpdDt = RollsMary.Share.Utils.Now; }).ToArray();

                // set Additional Expenses Lst Data
                if (ucAdditionalExpensesLstVM != null)
                    actionBooking.pAdditionalExpenses = SetAdditionalExpensesList(pUpdBy);

                // Set Passengers
                actionBooking.pPassengerDetailsResult = SetPassengerData(pUpdBy);
                if (actionBooking.pBookingPickUpResult.wBookingStatus.Equals("CL") || actionBooking.pBookingPickUpResult.wBookingStatus.Equals("RF") || actionBooking.pBookingPickUpResult.wBookingStatus.Equals("UQ")) {
                    if (actionBooking.pPassengerDetailsResult != null && actionBooking.pPassengerDetailsResult.Count() > 0) {
                        foreach (SetPassengerDetailsResult _rec in actionBooking.pPassengerDetailsResult) {
                            if (_rec.wStatus == "A") {
                                _rec.wPassengerBookingStatus = "CL";
                            }
                        }
                    }
                }
                if (__setPassengerTravelDocList != null && __setPassengerTravelDocList.Count > 0)
                    actionBooking.pSetPassengerTravelDocResult = __setPassengerTravelDocList.Foreach(item => { item.wUpdBy = pUpdBy.ToString(); item.wUpdDt = RollsMary.Share.Utils.Now; }).ToArray();

                //根据大单改变小单的状态，否则会出现大、小单状态不一致的情况
                //e.g. 新建一张单，保存完成后（此时没有客户）， 完成 --> 不保存 --> 添加客户 --> 保存（大单完成，小单处理中）
                if (actionBooking.pBookingPickUpResult.wBookingStatus != "P" && actionBooking.pPassengerDetailsResult?.Length > 0) {
                    foreach (var item in actionBooking.pPassengerDetailsResult.Where(item => item.wStatus == "A")) {
                        switch (actionBooking.pBookingPickUpResult.wBookingStatus) {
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

                ActionBookingPickUpRt _rt = new ActionBookingPickUpRt();
                _rt = actionBooking;
                _rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;

                SetDefualtValue(_rt);
                _rt.pBookingResult.wExpDateTime = _rt.pBookingResult.wExpDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                _rt.pBookingPickUpResult.wApplyDateTime = _rt.pBookingPickUpResult.wApplyDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                _rt.pBookingPickUpResult.wDepartDateTime = _rt.pBookingPickUpResult.wDepartDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                _rt.pBookingPickUpResult.wArrivalDateTime = _rt.pBookingPickUpResult.wArrivalDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);

                ActionBookingPickUpRp _rp = await Task.Factory.StartNew(() => __repository.ActionBookingPickUp(_rt, ParamIn.bActionType));

                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wBookingDetails, ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    IsInitState = true;
                    if (_rp.wBookingRid > 0) {//For Insert case need to update the bookingid values, while updating it is not required
                        BookingResultData.RowID = _rp.wBookingRid;
                        BookingPickUpResultData.wBookingRid = _rp.wBookingRid;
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
                        BookingPickUpResultData.RowID = _rp.wBookingPickUpRid;
                        StatusName = StatusLst.Find(x => x.Key == BookingPickUpResultData.wBookingStatus).Title;
                        //BookingPickUpResultData.wPickupStatusTitle = StatusName;
                        //await LoadBookingResult();
                        this.LoadBookingDataCallback(LoadBookingData(BookingPickUpResultData.wBookingRid));
                        if (BookingResultData != null) {
                            BookingPickUpResultData.wRefNo = BookingResultData.wRefNo;
                            __oldDepositAmt = BookingResultData.wDepositAmt;
                        }
                    }
                    RemoveVoucherLstData.Clear();
                    this.LoadAdditionalExpenseDataCallback(LoadAdditionalExpenseData(BookingPickUpResultData.wBookingRid));
                    this.LoadVoucherDataCallback(LoadVoucherData(BookingPickUpResultData.wBookingRid));
                    KeepPickUpOldValues();
                    await LoadBookingDetailData();
                    PaymentMethod = actionBooking.pBookingPickUpResult.wPaymentMethod;
                    this.LoadPassengerDataCallback(LoadPassengerData(BookingPickUpResultData.wBookingRid));
                    if (ParamIn.bActionType == ActionType.INSERT) {
                        ParamIn.bActionType = ActionType.UPDATE;
                        __original_Status = BookingPickUpResultData.wBookingStatus;
                    }
                    ResetActionBarStatusButton();
                    Set_ViewModel();
                    Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
               (string.Equals(this.BookingStatus, "P", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(this.BookingStatus, "A", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(this.BookingStatus, "I", StringComparison.OrdinalIgnoreCase)));
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                    IsVisAddMode = Visibility.Visible;
                    TaskSheetLstRt.pRelatedRid = (long)_rp.wBookingRid;
                    TaskSheetLstRt.pRelatedType = "eBooking";

                    // Send SMS
                    //----------------------------------------------------------
                    if (ParamIn.bActionType != ActionType.INSERT) {
                        if (_rp.wBookingRid > 0) {
                            if (BookingPickUpResultData.wBookingStatus != __original_Status &&
                                (BookingPickUpResultData.wBookingStatus == "C" || BookingPickUpResultData.wBookingStatus == "RF")) {
                                string _smsTemplateType = "";

                                if (BookingPickUpResultData.wBookingStatus == "C")
                                    _smsTemplateType = SMSTemplateType.SMS_CRM_PICKUPDROPOFFBOOKING;
                                else if (BookingPickUpResultData.wBookingStatus == "RF")
                                    _smsTemplateType = SMSTemplateType.SMS_CRM_PICKUPDROPOFFBOOKING_REFUND;

                                try {
                                    CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                                        bPageActionType = _smsTemplateType,
                                        bRowID = _rp.wBookingRid,
                                        bRefNo = "SMS_CRM_PICKUPDROPOFFBOOKING",
                                        bGuid = __nonceGuid
                                    }, true);
                                    __original_Status = BookingPickUpResultData.wBookingStatus;
                                } catch (Exception ex) {
                                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), ex.Message));
                                }
                            }
                        }
                    }
                    IsInitState = false;
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wBookingDetails, ParamIn.bActionType.ToString(), ex.Message));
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
            output.pAdditionalExpensesDetails.pVoucherList = output.pVoucherLst;
            tmpGridList.Add(output.pAdditionalExpensesDetails);
            ucAdditionalExpensesLstVM.AdditionalExpensesList = tmpGridList;
            SetAdditionalFee();
        }

        private void AdditionalDetailsCmd() {
            if (BookingPickUpResultData.RowID <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingPickUpFirst);
                return;
            } else {
                ModelBase _param = new ModelBase() { bData = Utils.SetAdditionalExpensesServiceCounter(UcStrCounterAndAccountVM, null, UcTravelPackageVM.wEventCodeRid), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "AdditionalExpenseDetails";
                _param.bRowID = BookingResultData.RowID;
                _param.bMsg = "Pick Up";
                CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.INSERT, true, false);

                this.LoadAdditionalExpenseDataCallback(LoadAdditionalExpenseData(BookingPickUpResultData.wBookingRid));
            }
        }

        private async void AddCashTransfer() {
            if (__oldPickUpResult.wPaymentMethod == PaymentMethod &&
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
                if (UcCashTransferVM?.CashTransferLst_UserControlData?.Count() > 0) {
                    ReceiptNo = string.Join(",", UcCashTransferVM.CashTransferLst_UserControlData.Select(obj => obj.wRefNo));
                    IsPaymentMethod_DC = false;
                }

            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingPickUpFirst);
            }
        }

        private void AddPassengerInfo() {
            if (BookingPickUpResultData.RowID < 1) {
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
            _param.bMsg = BookingType.PICKUPSERVICE.ToString();
            _param.bActionType = ActionType.INSERT;
            CreatePopup(typeof(UcPassengerInfoView), string.Empty, _param, true, ActionType.INSERT, true, false);
            if (_param.bPageActionType.Equals(ViewModelCode.UCPASSENGERINFO) && _param.bData != null) {
                BindPassengerInfo(_param.bData as UcPassengerInfoModel);
            }
        }

        private void AddVoucher() {
            if (BookingResultData.RowID > 0) {
                ModelBase _param = new ModelBase() { bData = Utils.GeTempUsedVoucherNo(VoucherLstData, ucAdditionalExpensesLstVM), bFunctionCd = ViewModelCode.VOUCHERLST };
                CreatePopup(typeof(eVoucherLstView), "", _param, true);
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingPickUpFirst);
            }
        }

        private void AddVoucherLstData(ModelBase pRtn) {
            List<GetVoucher_BookingResult> result = pRtn.bData as List<GetVoucher_BookingResult>;

            if (VoucherLstData == null)
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();
            SeteVoucherResult _rt;

            if (result != null) {
                foreach (GetVoucher_BookingResult item in result) {
                    _rt = new SeteVoucherResult();
                    _rt.wVoucherRid = item.RowID;
                    _rt.wVoucherNo = item.wVoucherRefNo.ToString();
                    _rt.wVoucherType = item.wVoucherType;
                    _rt.wAmount = item.wVoucherValue;
                    _rt.wServiceCounterName = item.wCounterCName;
                    _rt.wServiceCounterRid = item.wCounterRID;
                    _rt.wLineGrp = string.IsNullOrWhiteSpace(item.wCorporateCName) ? string.Empty : item.wCorporateCName;
                    _rt.wCurrCode = item.wVoucherCurrCode;
                    _rt.wRemark = item.wRemark;
                    _rt.wTicketType = item.wVoucherType;
                    _rt.wSeqNo = 1;
                    _rt.wStatus = "P";
                    _rt.wCrtDt = RollsMary.Share.Utils.Now;
                    _rt.wCrtBy = base.UpdateUserRid ?? 0;
                    _rt.wUpdBy = base.UpdateUserRid ?? 0;
                    _rt.wUpdDt = RollsMary.Share.Utils.Now;
                    if (BookingPickUpResultData != null && BookingPickUpResultData.wBookingRid > 0) {
                        _rt.wBookingRid = BookingPickUpResultData.wBookingRid;
                    }

                    var q = VoucherLstData.ToList().IndexOf(VoucherLstData.Where(obj => obj.wVoucherRid == item.RowID).FirstOrDefault());
                    if (q > -1) {
                    } else
                        VoucherLstData.Add(_rt);
                }
            }
        }

        private bool BeforeSaveBookingPickUpResult() {
            string tempStatus = BookingPickUpResultData?.wBookingStatus ?? "P";
            if (tempStatus != "" && tempStatus != "P" && tempStatus != "CL" && tempStatus != "UQ" && tempStatus != "RF") {
                if (string.IsNullOrWhiteSpace(PaymentMethod)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgPaymentMethodError));
                    return false;
                } else if (string.IsNullOrWhiteSpace(BookingPickUpResultData.wOrderNo)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typePICKUPSERVICE_Core, " " + Lang.wOrderNo)));
                    return false;
                } else if (!(BookingPickUpResultData.wTravelAgencyRid > 0)) {
                    ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.typePICKUPSERVICE_Core, " " + Lang.msgSupplierError)));
                    return false;
                } else if (BookingPickUpResultData.wApplyDt == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typePICKUPSERVICE_Core, " " + Lang.wApplyDateTime)));
                    return false;
                } else if (string.IsNullOrEmpty(BookingPickUpResultData.wServiceType)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgPickupDropOffError));
                    return false;
                } else if (UnitPrice < 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typePICKUPSERVICE_Core, " " + Lang.wUnitPrice)));
                    return false;
                } else if (TotalAmount == null || TotalAmount < 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typePICKUPSERVICE_Core, " " + Lang.wTotalAmount)));
                    return false;
                } else if (BookingPickUpResultData.wExpenseAmt < 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typePICKUPSERVICE_Core, " " + Lang.wExpAmount)));
                    return false;
                }
            }
            if (!UCDebitDateVM.ValidateCancelStatus(BookingPickUpResultData.wBookingStatus, Lang.typePICKUPSERVICE_Core)) {
                return false;
            }

            // 接機時間可以小於到達時間（時差）
            //if (BookingPickUpResultData.wDepartDt != null && BookingPickUpResultData.wArrivalDt != null && BookingPickUpResultData.wDepartDt > BookingPickUpResultData.wArrivalDt) {
            //    BookingPickUpResultData.wArrivalDt = BookingPickUpResultData.wDepartDt;
            //}
            if (string.IsNullOrEmpty(BookingPickUpResultData.wServiceType)) {
                BookingPickUpResultData.wServiceType = string.Empty;
            }
            return true;
        }

        private bool BeforeSaveBookingResult() {
            if (!ValidateAutoComplete()) return false;
            SetBookingDetailObject();

            if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDebitStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typePICKUPSERVICE_Core, " " + Lang.wDebitServiceCounter)));
                return false;
            } else if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wReqStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typePICKUPSERVICE_Core, " " + Lang.wStrCntRequestedForBooking)));
                return false;
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typePICKUPSERVICE_Core, " " + Lang.wAccountRequest)));
                return false;
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typePICKUPSERVICE_Core, " " + Lang.wDebitAccount)));
                return false;
            } else if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wCoordinator))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typePICKUPSERVICE_Core, " " + Lang.wCoordinator)));
                return false;
            } else if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wUser))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typePICKUPSERVICE_Core, " " + Lang.wUser)));
                return false;
            }
            //确认消费时要check確認戶主/授權人
            if (BookingPickUpResultData?.wBookingStatus == "C" && UcStrCounterAndAccountVM.UcAgentVM.AgentData?.wType == "AGENT" && string.IsNullOrEmpty(UcStrCounterAndAccountVM.cmbOwnerText)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wVisaApplication, " " + Lang.wAccOwnerAuthorizer)));
                return false;
            }
            string tempStatus = BookingPickUpResultData?.wBookingStatus ?? "P";
            if (tempStatus != "" && tempStatus != "P" && tempStatus != "UQ" && tempStatus != "CL" && tempStatus != "RF") {
                if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDepartmentRequested))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typePICKUPSERVICE_Core, " " + Lang.wDepReqForBooking)));
                    return false;
                }
                if ((!((!string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) ? Convert.ToInt64(UcTravelPackageVM.wTravePkgRid) : 0) > 0) && UcTravelPackageVM.IsUseTravelPackage)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typePICKUPSERVICE_Core, " " + Lang.wTravelPackage)));
                    return false;
                }
                if (PaymentMethod == "GC" && UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typePICKUPSERVICE_Core, " " + Lang.wStaffReqForBooking)));
                    return false;
                }
            }
            if (UcTravelPackageVM.SelectedEventCode == null && !string.IsNullOrEmpty(UcTravelPackageVM.EventCodeText)) {
                if (UcTravelPackageVM.EventCodeLst?.Count > 0) {
                    if (UcTravelPackageVM.EventCodeLst.FirstOrDefault(obj => obj.Title.ToString() == UcTravelPackageVM.EventCodeText.ToString()) == null) {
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
                if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.StaffReqName) && UcStrCounterAndAccountVM.StaffReqLst?.Count > 0) {
                    if (UcStrCounterAndAccountVM.StaffReqLst.Count(obj => obj.wCName + obj.Ename == UcStrCounterAndAccountVM.StaffReqName) == 0) {
                        UcStrCounterAndAccountVM.StaffReqName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wStaffRequestedNotExists);
                        return false;
                    } else {
                        UcStrCounterAndAccountVM.SelectedStaffReq = UcStrCounterAndAccountVM.StaffReqLst.Select(lst => new Option { Key = lst.wCName, Title = lst.wCName + lst.Ename, KeyID = lst.RowID }).ToList().FirstOrDefault(obj => obj.Title == UcStrCounterAndAccountVM.StaffReqName);
                    }
                } else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.StaffReqName) && (UcStrCounterAndAccountVM.StaffReqLst == null || UcStrCounterAndAccountVM.StaffReqLst.Count == 0)) {
                    UcStrCounterAndAccountVM.StaffReqName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wStaffRequestedNotExists);
                    return false;
                }
            }
            //跟進同事
            if (UcStrCounterAndAccountVM.SelectStaffFoll == null) {
                if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.StaffFollName) && UcStrCounterAndAccountVM.StaffFollLst?.Count > 0) {
                    if (UcStrCounterAndAccountVM.StaffFollLst.Count(obj => obj.wCName + obj.Ename == UcStrCounterAndAccountVM.StaffFollName) == 0) {
                        UcStrCounterAndAccountVM.StaffFollName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wStaffFollwedNotExists);
                        return false;
                    } else {
                        UcStrCounterAndAccountVM.SelectStaffFoll = UcStrCounterAndAccountVM.StaffFollLst.Select(lst => new Option { Key = lst.wCName, Title = lst.wCName + lst.Ename, KeyID = lst.RowID }).ToList().FirstOrDefault(obj => obj.Title == UcStrCounterAndAccountVM.StaffFollName);
                    }
                } else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.StaffFollName) && (UcStrCounterAndAccountVM.StaffFollLst == null || UcStrCounterAndAccountVM.StaffFollLst.Count == 0)) {
                    UcStrCounterAndAccountVM.StaffFollName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wStaffFollwedNotExists);
                    return false;
                }
            }
            //要求部門
            if (UcStrCounterAndAccountVM.SelectedDepartment == null) {
                if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.DepartmentName) && UcStrCounterAndAccountVM.DepartmentLst?.Count > 0) {
                    if (UcStrCounterAndAccountVM.DepartmentLst.Count(obj => obj.Title == UcStrCounterAndAccountVM.DepartmentName) == 0) {
                        UcStrCounterAndAccountVM.DepartmentName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wDepNotExists);
                        return false;
                    } else {
                        UcStrCounterAndAccountVM.SelectedDepartment = UcStrCounterAndAccountVM.DepartmentLst.FirstOrDefault(w => w.Title == UcStrCounterAndAccountVM.DepartmentName);
                    }
                } else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.DepartmentName) && UcStrCounterAndAccountVM.DepartmentLst == null) {
                    UcStrCounterAndAccountVM.DepartmentName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wDepNotExists);
                    return false;
                }
            }
            //跟進部門
            if (UcStrCounterAndAccountVM.FollowUpDeptCd == null) {
                if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.FollowUpDeptName) && UcStrCounterAndAccountVM.DepartmentLst?.Count > 0) {
                    if (UcStrCounterAndAccountVM.DepartmentLst.Count(obj => obj.Title == UcStrCounterAndAccountVM.FollowUpDeptName) == 0) {
                        UcStrCounterAndAccountVM.FollowUpDeptName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wDeptFollowedNotExists);
                        return false;
                    } else {
                        UcStrCounterAndAccountVM.FollowUpDeptCd = UcStrCounterAndAccountVM.DepartmentLst.FirstOrDefault(w => w.Title == UcStrCounterAndAccountVM.FollowUpDeptName);
                    }
                } else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.FollowUpDeptName) && UcStrCounterAndAccountVM.DepartmentLst == null) {
                    UcStrCounterAndAccountVM.FollowUpDeptName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wDeptFollowedNotExists);
                    return false;
                }
            }
            //扣數服務櫃檯
            if (UcStrCounterAndAccountVM.SelectedDebitStrCounter == null) {
                if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.DebitStrCounterName) && UcStrCounterAndAccountVM.ServiceCountLst?.Count > 0) {
                    if (UcStrCounterAndAccountVM.ServiceCountLst.Count(obj => obj.Title == UcStrCounterAndAccountVM.DebitStrCounterName) == 0) {
                        UcStrCounterAndAccountVM.DebitStrCounterName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wDebitServiceCounterNotExists);
                        return false;
                    } else {
                        UcStrCounterAndAccountVM.SelectedDebitStrCounter = UcStrCounterAndAccountVM.ServiceCountLst.FirstOrDefault(dl => dl.Title == UcStrCounterAndAccountVM.DebitStrCounterName);
                    }
                } else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.DebitStrCounterName) && (UcStrCounterAndAccountVM.ServiceCountLst == null || UcStrCounterAndAccountVM.ServiceCountLst.Count == 0)) {
                    UcStrCounterAndAccountVM.DebitStrCounterName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wDebitServiceCounterNotExists);
                    return false;
                }
            }
            //使用服務櫃檯
            if (UcStrCounterAndAccountVM.SelectedRequestedStrCounter == null) {
                if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.RequestedStrCounterName) && UcStrCounterAndAccountVM.ServiceCountLst?.Count > 0) {
                    if (UcStrCounterAndAccountVM.ServiceCountLst.Count(obj => obj.Title == UcStrCounterAndAccountVM.RequestedStrCounterName) == 0) {
                        UcStrCounterAndAccountVM.RequestedStrCounterName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wStrCntRequestedForBookingNotExists);
                        return false;
                    } else {
                        UcStrCounterAndAccountVM.SelectedRequestedStrCounter = UcStrCounterAndAccountVM.ServiceCountLst.FirstOrDefault(dl => dl.Title == UcStrCounterAndAccountVM.RequestedStrCounterName);
                    }
                } else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.RequestedStrCounterName) && (UcStrCounterAndAccountVM.ServiceCountLst == null || UcStrCounterAndAccountVM.ServiceCountLst.Count == 0)) {
                    UcStrCounterAndAccountVM.RequestedStrCounterName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wStrCntRequestedForBookingNotExists);
                    return false;
                }
            }
            // 供應商
            if (SelectedSupplier == null) {
                if (!string.IsNullOrWhiteSpace(SupplierName) && SupplierLst?.Count > 0) {
                    if (SupplierLst.Count(obj => obj.Title == SupplierName) == 0) {
                        SupplierName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                        return false;
                    } else {
                        SelectedSupplier = SupplierLst.FirstOrDefault(dl => dl.Title == SupplierName);
                    }
                } else if (!string.IsNullOrWhiteSpace(SupplierName) && (SupplierLst == null || SupplierLst.Count == 0)) {
                    SupplierName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                    return false;
                }
            }
            // 目的地
            if (SelectedDestination == null) {
                if (!string.IsNullOrWhiteSpace(DestinationName) && AirportLst?.Count > 0) {
                    if (AirportLst.Count(obj => obj.Title == DestinationName) == 0) {
                        DestinationName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgDestinationError);
                        return false;
                    } else {
                        SelectedDestination = AirportLst.FirstOrDefault(dl => dl.Title == DestinationName);
                    }
                } else if (!string.IsNullOrWhiteSpace(DestinationName) && (AirportLst == null || AirportLst.Count == 0)) {
                    DestinationName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgDestinationError);
                    return false;
                }
            }
            // 出發地
            if (SelectedDepartAirport == null) {
                if (!string.IsNullOrWhiteSpace(DepartAirportName) && AirportLst?.Count > 0) {
                    if (AirportLst.Count(obj => obj.Title == DepartAirportName) == 0) {
                        DepartAirportName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgRouteFromError);
                        return false;
                    } else {
                        SelectedDepartAirport = AirportLst.FirstOrDefault(dl => dl.Title == DepartAirportName);
                    }
                } else if (!string.IsNullOrWhiteSpace(DepartAirportName) && (AirportLst == null || AirportLst.Count == 0)) {
                    DepartAirportName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgRouteFromError);
                    return false;
                }
            }
            return true;
        }

        private void BindPassengerInfo(UcPassengerInfoModel pPassengerInfoModelData) {
            if (__setPassengerTravelDocList == null)
                __setPassengerTravelDocList = new List<SetPassengerTravelDocResult>();
            if (__editPassInfo != null && PassengerInfoListData.Count > 0)
                PassengerInfoListData.Remove(__editPassInfo);
            __editPassInfo = null;
            if (pPassengerInfoModelData != null) {
                PassInfo = new GetPassengerDetailsByBookingId_BookingResult();
                PassInfo = pPassengerInfoModelData.GetPassengerDetailsResult;
                if (PassInfo.wCrtDt == DateTime.MinValue) {
                    PassInfo.wCrtDt = RollsMary.Share.Utils.Now;
                    PassInfo.wCrtBy = LoginInfo.wUserRid.GetValueOrDefault();
                }
                PassInfo.wBookingRid = BookingPickUpResultData.wBookingRid;
                PassInfo.wRefNo = Utils.GetPassengerRefNo(BookingResultData.wRefNo, PassInfo.wPassengerSeqNo);

                PassengerInfoListData.Add(PassInfo);

                if (__setPassengerTravelDocList != null && __setPassengerTravelDocList.Count > 0) {
                    __setPassengerTravelDocList.RemoveAll(x => x.wPassengerDetailsRid == PassInfo.wPassengerSeqNo);
                    __setPassengerTravelDocList.RemoveAll(x => x.wPassengerDetailsRid == PassInfo.RowID);
                } else
                    __setPassengerTravelDocList = new List<BookingService.SetPassengerTravelDocResult>();
                if (pPassengerInfoModelData.SetPassengerTravelDocResult != null && pPassengerInfoModelData.SetPassengerTravelDocResult.Count > 0)
                    __setPassengerTravelDocList.AddRange(pPassengerInfoModelData.SetPassengerTravelDocResult);
                UpdateBookingByPassengerActions();
                Quantity = PassengerInfoListData.Count;
            }
        }

        private bool CheckBookingDetailChanges() {
            if (__oldPickUpResult.wServiceType != BookingPickUpResultData.wServiceType)
                return true;
            if (__oldPickUpResult.wRelatedOrderNo != RelatedOrderNo)
                return true;
            if (__oldPickUpResult.wTravelAgencyRid != BookingPickUpResultData.wTravelAgencyRid)
                return true;
            if (__oldPickUpResult.wOrderNo != BookingPickUpResultData.wOrderNo)
                return true;
            if (__oldPickUpResult.wPaymentMethod != PaymentMethod)
                return true;
            if (ReceiptNo != null && __oldPickUpResult.wReceiptNo != ReceiptNo)
                return true;
            if (__oldPickUpResult.wExpenseAmt != BookingPickUpResultData.wExpenseAmt)
                return true;
            if (TotalAmount != null && __oldPickUpResult.wTotalAmt != TotalAmount)
                return true;
            if (__oldPickUpResult.wRemark != BookingPickUpResultData.wRemark)
                return true;
            if (__oldPickUpResult.wUnitPrice != UnitPrice)
                return true;
            if (__oldPickUpResult.wApplyDt != BookingPickUpResultData.wApplyDt)
                return true;
            if (__oldPickUpResult.wQuantity != Quantity)
                return true;
            if (__oldPickUpResult.wDriverPhone != BookingPickUpResultData.wDriverPhone)
                return true;
            if (__oldPickUpResult.wDriverName != BookingPickUpResultData.wDriverName)
                return true;
            if (__oldPickUpResult.wCarNo != BookingPickUpResultData.wCarNo)
                return true;
            if (__oldPickUpResult.wTotalCost != BookingPickUpResultData.wTotalCost)
                return true;
            if (__oldPickUpResult.wCurrCode != BookingPickUpResultData.wCurrCode)
                return true;
            if (__oldPickUpResult.wBookingStatus != PickUpServicestatus)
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
            if (BookingPickUpResultData.RowID < 1) {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingLeadingFirst);
            }
            Before_CloseCommand();
            base.Run_CloseCommand();

            ActionBookingPickUpRt actionBooking = new ActionBookingPickUpRt() { bIp = LoginInfo.wCurrentIp };
            actionBooking.pBookingResult = new CRM.Booking.BookingService.SetBookingResult() {
                wBookingType = BookingResultData.wBookingType,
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
                wDepositAmt = 0,
                wDepositDebitDt = DateTime.Now.Date,
                wRefNo = "",
                wCoordinator = UcStrCounterAndAccountVM.wCoordinator,
                wIsUser = UcStrCounterAndAccountVM.IsUser ? 'Y' : 'N',
                wUser = UcStrCounterAndAccountVM.wUser
            };

            actionBooking.pBookingPickUpResult = new GetBookingPickUpResult() {
                RowID = -1,
                wBookingRid = -1,
                wTravelAgencyRid = BookingPickUpResultData.wTravelAgencyRid.Equals(0) ? -1 : BookingPickUpResultData.wTravelAgencyRid,
                wOrderNo = string.IsNullOrEmpty(BookingPickUpResultData.wOrderNo) ? " " : BookingPickUpResultData.wOrderNo,
                wRelatedOrderNo = BookingPickUpResultData.wRelatedOrderNo = string.IsNullOrEmpty(RelatedOrderNo) ? string.Empty : RelatedOrderNo,
                wDepartAirport = DepartAirport = string.IsNullOrEmpty(DepartAirport) ? string.Empty : DepartAirport,
                wDestination = Destination = string.IsNullOrEmpty(Destination) ? string.Empty : Destination,
                wFlightNo = FlightNo = string.IsNullOrEmpty(FlightNo) ? string.Empty : FlightNo,
                wArrivalDt = BookingPickUpResultData.wArrivalDt == null ? DateTime.Now : BookingPickUpResultData.wArrivalDt,
                wDepartDt = BookingPickUpResultData.wDepartDt == null ? DateTime.Now : BookingPickUpResultData.wDepartDt,
                wDisplayName = string.IsNullOrEmpty(BookingPickUpResultData.wDisplayName) ? string.Empty : BookingPickUpResultData.wDisplayName,
                wApplyDt = BookingPickUpResultData.wApplyDt,
                wCarNo = String.IsNullOrEmpty(BookingPickUpResultData.wCarNo) ? " " : BookingPickUpResultData.wCarNo,
                wDriverName = String.IsNullOrEmpty(BookingPickUpResultData.wDriverName) ? " " : BookingPickUpResultData.wDriverName,
                wDriverPhone = String.IsNullOrEmpty(BookingPickUpResultData.wDriverPhone) ? " " : BookingPickUpResultData.wDriverPhone,
                wServiceType = BookingPickUpResultData.wServiceType,
                wCurrCode = BookingPickUpResultData.wCurrCode,
                wPaymentMethod = BookingPickUpResultData.wPaymentMethod = PaymentMethod,
                wReceiptNo = BookingPickUpResultData.wReceiptNo = (ReceiptNo == null ? string.Empty : ReceiptNo),
                wExpenseAmt = BookingPickUpResultData.wExpenseAmt.Equals(0) ? 0 : BookingPickUpResultData.wExpenseAmt,
                wTotalAmt = BookingPickUpResultData.wTotalAmt = (Decimal)TotalAmount,
                wTotalCost = BookingPickUpResultData.wTotalCost.Equals(0) ? 0 : BookingPickUpResultData.wTotalCost,
                wUnitPrice = BookingPickUpResultData.wUnitPrice = UnitPrice.Equals(0) ? 0 : UnitPrice,
                wAdditionalExp = 0,
                wQuantity = BookingPickUpResultData.wQuantity = Quantity.Equals(0) ? 0 : Quantity,
                wRemark = String.IsNullOrEmpty(BookingPickUpResultData.wRemark) ? " " : BookingPickUpResultData.wRemark,
                wUseBlackCard = BookingPickUpResultData.wUseBlackCard == 'Y' ? 'Y' : 'N',
                wStatus = 'A',
                wBookingStatus = "",
                wUnqualifiedRid = BookingPickUpResultData.wUnqualifiedRid,
                wRefNo = ""
            };

            ModelBase _param = new ModelBase() { bData = actionBooking, bActionType = ActionType.COPY, bFunctionCd = FunctionCd, bRowID = ParamIn.bRowID };
            CreatePopup(typeof(PickupServiceDtlView), string.Empty, _param, true, _param.bActionType);
        }

        private UcPassengerInfoModel CreatePassengerInfoDetails(GetPassengerDetailsByBookingId_BookingResult _result) {
            UcPassengerInfoModel _ucPassengerInfoModel = new UcPassengerInfoModel();
            _ucPassengerInfoModel.UcAirTicketRouteModelList = new List<Model.UcAirTicketRouteModel>();
            _ucPassengerInfoModel.BookingType = BookingType.PICKUPSERVICE;
            _ucPassengerInfoModel.wExpDt = UCDebitDateVM.wExpenseDateTime;
            _ucPassengerInfoModel.wDebitDt = UCDebitDateVM.wDebitDate;
            _ucPassengerInfoModel.ReqAgentCodeIn = Convert.ToInt64(UcStrCounterAndAccountVM.wAccountRequested);
            _ucPassengerInfoModel.ReqAgentCode = UcStrCounterAndAccountVM.wAccountRequested;
            if (_result != null) {
                _ucPassengerInfoModel.BookingClientStatus = _result.wPassengerBookingStatus;
                _ucPassengerInfoModel.BookingRefNo = Utils.GetPassengerRefNo(BookingResultData.wRefNo, _result.wPassengerSeqNo);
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
            _ucPassengerInfoModel.BookingRid = BookingPickUpResultData.wBookingRid;
            _ucPassengerInfoModel.BookingStatus = BookingPickUpResultData.wBookingStatus;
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
            Check_ActionCodeProcess("DELPASSENGER", new ModelBase() { bData = pRecord }, "PICKUPSERVICEDTL");
            PassengerStatus = "T";
        }

        private void EditAdditonalExpenseDetails(object pRecord) {
            AdditionalExpensesDetails result = pRecord as AdditionalExpensesDetails;

            ModelBase _param = new ModelBase() { bData = new GetAdditionalExpenseResult(), bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bPageActionType = "AdditionalExpenseDetails";
            _param.bRowID = result.wBookingRefRid;
            _param.bMsg = "Pick Up";
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.UPDATE, true, false);
            this.LoadAdditionalExpenseDataCallback(LoadAdditionalExpenseData(BookingPickUpResultData.wBookingRid));
        }

        private async void EditCashTransfer(object pRecord) {
            GetCashTransferLst_UserControlResult _rec = pRecord as GetCashTransferLst_UserControlResult;
            ModelBase _param = new ModelBase() { bRowID = _rec.RowID, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            CreatePopup(typeof(CashTransferDtlView), "", _param, true, ActionType.UPDATE);
            UcCashTransferVM.BookingRid = BookingPickUpResultData.wBookingRid;
            await UcCashTransferVM.LoadData();
        }

        private void EditPassengerInfo(object pRecord) {
            if (BookingPickUpResultData != null && BookingPickUpResultData.RowID < 1) {
                ShowMessage(DialogType.Caution, Lang.Msg_SaveBookingValidationMessage);
                return;
            }
            ModelBase _param = new ModelBase() { bData = null, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            GetPassengerDetailsByBookingId_BookingResult _passengerDetailsByBookingIdResult = pRecord as GetPassengerDetailsByBookingId_BookingResult;
            __editPassInfo = _passengerDetailsByBookingIdResult;
            _param.bData = CreatePassengerInfoDetails(_passengerDetailsByBookingIdResult);
            _param.bActionType = ActionType.UPDATE;
            _param.bRowID = _passengerDetailsByBookingIdResult.wPersonRid;
            _param.bMsg = BookingType.PICKUPSERVICE.ToString();
            _param.bPageActionType = ViewModelCode.UCPASSENGERINFO;
            CreatePopup(typeof(UcPassengerInfoView), string.Empty, _param, true, ActionType.UPDATE);
            if (_param.bPageActionType.Equals(ViewModelCode.UCPASSENGERINFO) && _param.bData != null) {
                BindPassengerInfo(_param.bData as UcPassengerInfoModel);
            }
        }

        private void EnablePickUpServiceFieldsForTravelPkg() {
            UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
            UcStrCounterAndAccountVM.IsUpdate = false;
            UcStrCounterAndAccountVM.LoadData(false);
            UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

            UcStrCounterAndAccountVM.IsEnable = true;
            UCDebitDateVM.IsEnable = true;

            UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
            UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
            UcStrCounterAndAccountVM.IsClientReqEnable = true;
            UcStrCounterAndAccountVM.IsDebitClientEnable = true;

            PaymentMethod = "DA";
            UCDebitDateVM.wExpenseDateTime = DateTime.Now;
        }

        private void KeepPickUpOldValues() {
            __oldPickUpResult = (GetBookingPickUpResult)RollsMary.Share.Utils.CloneObject(BookingPickUpResultData);
            __oldPickUpResult.wCurrCode = BookingPickUpResultData.wCurrCode;
            __oldPickUpResult.wApplyDt = BookingPickUpResultData.wApplyDt;
            __oldPickUpResult.wTotalAmt = TotalAmount.GetValueOrDefault(0);
            __oldPickUpResult.wUnitPrice = UnitPrice;
            __oldPickUpResult.wRelatedOrderNo = RelatedOrderNo;
            __oldPickUpResult.wDepartAirport = DepartAirport;
            __oldPickUpResult.wDestination = Destination;
            __oldPickUpResult.wFlightNo = FlightNo;
            __oldPickUpResult.wArrivalDt = BookingPickUpResultData.wArrivalDt;
            __oldPickUpResult.wQuantity = Quantity;
            __oldPickUpResult.wReceiptNo = ReceiptNo;
            __oldPickUpResult.wPaymentMethod = PaymentMethod;
            __oldPickUpResult.wBookingStatus = BookingPickUpResultData.wBookingStatus;
            __oldPickUpResult.wServiceType = BookingPickUpResultData.wServiceType;
        }

        private void LoadAirTicketDetails(string pOrderNo) {
            if (string.IsNullOrWhiteSpace(pOrderNo)) {
                GetAirticketDetailsResult = null;
                DepartAirport = null;
                Destination = null;
                SelectedDepartAirport = null;
                SelectedDestination = null;
                BookingPickUpResultData.wArrivalDt = DateTime.Now;
                BookingPickUpResultData.wDepartDt = DateTime.Now;
                FlightNo = null;
                return;
            }
            GetAirTicketDetailsByOrderNoRt __rt = new GetAirTicketDetailsByOrderNoRt() {
                pOrderNo = pOrderNo,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            GetAirTicketDetailsByOrderNoRp __rp = __repository.GetAirticketDetailsByOrderNo(__rt);
            if (__rp.wRecordCount > 0) {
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
                if (GetAirticketDetailsResult.wArrivalDateTime != null) {
                    BookingPickUpResultData.wArrivalDt = (DateTime)GetAirticketDetailsResult.wArrivalDateTime;
                }
                if (GetAirticketDetailsResult.wDepartureDateTime != null) {
                    BookingPickUpResultData.wDepartDt = (DateTime)GetAirticketDetailsResult.wDepartureDateTime;
                }

                FlightNo = GetAirticketDetailsResult.wFlightNo;
            } else {
                GetAirticketDetailsResult = null;
                DepartAirport = null;
                Destination = null;
                SelectedDepartAirport = null;
                SelectedDestination = null;
                BookingPickUpResultData.wArrivalDt = DateTime.Now;
                BookingPickUpResultData.wDepartDt = DateTime.Now;
                FlightNo = null;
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
                    BookingResultData.wCoordinator, BookingResultData.wIsUser, BookingResultData.wUser,
                    BookingResultData.wAsstBookerEmail, BookingResultData.wDeptFollwedCd, BookingResultData.wStaffFollwedRid,
                    BookingResultData.wStaffTelephone, BookingResultData.wOwnerAuthTelephone, BookingResultData.wDepositAmt, BookingResultData.wDepositDebitDt);

                UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = string.Empty;
                UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = string.Empty;
                UCDebitDateVM.wDebitDate = BookingResultData.wDebitDt;
                //UCDebitDateVM.wExpenseDateTime = BookingResultData.wExpDt;
                UCDebitDateVM.wExpenseDateTime = string.IsNullOrEmpty(BookingResultData.wExpDateTime) ? BookingResultData.wExpDt : Convert.ToDateTime(BookingResultData.wExpDateTime);
                UCDebitDateVM.wCancelDate = BookingResultData.wCancelDt;
                UCDebitDateVM.Status = BookingPickUpResultData.wBookingStatus;
                UCDebitDateVM.wCancelDebitDate = BookingResultData.wCancelDebitDt;
                UCDebitDateVM.wCancelReason = BookingResultData.wCancelReasonCd;
                UCDebitDateVM.wOtherReason = BookingResultData.wOtherReason;
                SelectedGiftReasonCd = BookingResultData.wGiftReasonCd;

                //Assign Travel Package Id
                UcTravelPackageVM.IsUseTravelPackage = BookingResultData.wUseTravelPkg == 'Y' ? true : false;
                UcTravelPackageVM.wTravePkgRid = BookingResultData.wTravePkgRid.ToString();
                UcTravelPackageVM.wEventCodeRid = BookingResultData.wEventCodeRid;
                if (UcTravelPackageVM?.EventCodeLst?.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0) {
                    UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.FirstOrDefault(obj => obj.Key == UcTravelPackageVM.wEventCodeRid.ToString());
                }
            }
        }

        private void LoadBookingDetails(GetBookingPickUpResult pBookingPickUpResultData) {
            UnitPrice = pBookingPickUpResultData.wUnitPrice;
            Quantity = pBookingPickUpResultData.wQuantity;
            RelatedOrderNo = pBookingPickUpResultData.wRelatedOrderNo;
            DepartAirport = pBookingPickUpResultData.wDepartAirport;
            if (DepartAirport != null && AirportLst?.Count > 0) {
                SelectedDepartAirport = AirportLst.Where(dl => dl.Key == DepartAirport).FirstOrDefault();
            }
            Destination = pBookingPickUpResultData.wDestination;
            if (Destination != null && AirportLst?.Count > 0) {
                SelectedDestination = AirportLst.Where(dl => dl.Key == Destination).FirstOrDefault();
            }
            FlightNo = pBookingPickUpResultData.wFlightNo;

            UCDebitDateVM.UcUpdatedbyVM.wUpdByCName = pBookingPickUpResultData.wUpdByCName;
            UCDebitDateVM.UcUpdatedbyVM.wUpdDt = pBookingPickUpResultData.wUpdDt;
            UCDebitDateVM.UcUpdatedbyVM.wCreateDate = pBookingPickUpResultData.wCrtDt;
            UCDebitDateVM.UcUpdatedbyVM.wCreatedByCName = pBookingPickUpResultData.wCreatedByCName;
            UCDebitDateVM.UcUpdatedbyVM.IsShow = true;
            ReceiptNo = pBookingPickUpResultData.wReceiptNo;
            PaymentMethod = BookingPickUpResultData.wPaymentMethod;
            TotalAmount = pBookingPickUpResultData.wTotalAmt;
            if (pBookingPickUpResultData.wTravelAgencyRid.ToString() != null && SupplierLst != null && SupplierLst.Count > 0) {
                SelectedSupplier = SupplierLst.Where(dl => dl.Key == pBookingPickUpResultData.wTravelAgencyRid.ToString()).FirstOrDefault();
            }
        }

        private async Task SetBookingDetailsByTravelPackage(ActionBookingTravelPackageRt pObjTravelPackage) {
            UcStrCounterAndAccountVM.IsEditMode = true;
            await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(pObjTravelPackage.pBookingResult.wDebitCounterRid,
                pObjTravelPackage.pBookingResult.wReqCounterRid,
                pObjTravelPackage.pBookingResult.wReqAgentCodeIn, pObjTravelPackage.pBookingResult.wDebitAgentCodeIn,
                pObjTravelPackage.pBookingResult.wAsstBooker, pObjTravelPackage.pBookingResult.wAssBookerTel,
                pObjTravelPackage.pBookingResult.wReqCustomerRid, pObjTravelPackage.pBookingResult.wReqDepartment,
                pObjTravelPackage.pBookingResult.wReqUserRid,
                pObjTravelPackage.pBookingResult.wDebitCustomerRid, pObjTravelPackage.pBookingResult.wApprovalAgentCodeIn,
                pObjTravelPackage.pBookingResult.wCoordinator, pObjTravelPackage.pBookingResult.wIsUser, pObjTravelPackage.pBookingResult.wUser,
                pObjTravelPackage.pBookingResult.wAsstBookerEmail, pObjTravelPackage.pBookingResult.wDeptFollwedCd, pObjTravelPackage.pBookingResult.wStaffFollwedRid, pObjTravelPackage.pBookingResult.wStaffTelephone, pObjTravelPackage.pBookingResult.wOwnerAuthTelephone);

            UCDebitDateVM.wDebitDate = pObjTravelPackage.pBookingResult.wDebitDt;
            UCDebitDateVM.wExpenseDateTime = pObjTravelPackage.pBookingResult.wExpDt;
        }

        private GetBookingPickUpResult LoadBookingPickUpResult(long pUpdBy) {
            GetBookingPickUpResult result = new GetBookingPickUpResult();
            result.RowID = BookingPickUpResultData.RowID;
            result.wBookingRid = BookingPickUpResultData.wBookingRid;
            result.wTravelAgencyRid = BookingPickUpResultData.wTravelAgencyRid.Equals(0) ? -1 : BookingPickUpResultData.wTravelAgencyRid;
            result.wOrderNo = string.IsNullOrEmpty(BookingPickUpResultData.wOrderNo) ? " " : BookingPickUpResultData.wOrderNo;
            result.wRelatedOrderNo = BookingPickUpResultData.wRelatedOrderNo = string.IsNullOrEmpty(RelatedOrderNo) ? string.Empty : RelatedOrderNo;
            result.wDepartAirport = DepartAirport = string.IsNullOrEmpty(DepartAirport) ? string.Empty : DepartAirport;
            result.wDestination = Destination = string.IsNullOrEmpty(Destination) ? string.Empty : Destination;
            result.wFlightNo = FlightNo = string.IsNullOrEmpty(FlightNo) ? string.Empty : FlightNo;
            result.wArrivalDt = BookingPickUpResultData.wArrivalDt == null ? DateTime.Now : BookingPickUpResultData.wArrivalDt;
            result.wDepartDt = BookingPickUpResultData.wDepartDt == null ? DateTime.Now : BookingPickUpResultData.wDepartDt;
            result.wDisplayName = string.IsNullOrEmpty(BookingPickUpResultData.wDisplayName) ? string.Empty : BookingPickUpResultData.wDisplayName;
            result.wApplyDt = BookingPickUpResultData.wApplyDt;
            result.wCarNo = String.IsNullOrEmpty(BookingPickUpResultData.wCarNo) ? " " : BookingPickUpResultData.wCarNo;
            result.wDriverName = String.IsNullOrEmpty(BookingPickUpResultData.wDriverName) ? " " : BookingPickUpResultData.wDriverName;
            result.wDriverPhone = String.IsNullOrEmpty(BookingPickUpResultData.wDriverPhone) ? " " : BookingPickUpResultData.wDriverPhone;
            result.wServiceType = BookingPickUpResultData.wServiceType;
            result.wCurrCode = BookingPickUpResultData.wCurrCode;
            result.wPaymentMethod = BookingPickUpResultData.wPaymentMethod = PaymentMethod;
            result.wReceiptNo = BookingPickUpResultData.wReceiptNo = (ReceiptNo == null ? string.Empty : ReceiptNo);
            result.wExpenseAmt = BookingPickUpResultData.wExpenseAmt.Equals(0) ? 0 : BookingPickUpResultData.wExpenseAmt;
            result.wTotalAmt = BookingPickUpResultData.wTotalAmt = (Decimal)TotalAmount;
            result.wTotalCost = BookingPickUpResultData.wTotalCost.Equals(0) ? 0 : BookingPickUpResultData.wTotalCost;
            result.wUnitPrice = BookingPickUpResultData.wUnitPrice = UnitPrice.Equals(0) ? 0 : UnitPrice;
            result.wAdditionalExp = BookingPickUpResultData.wAdditionalExp.Equals(0) ? 0 : BookingPickUpResultData.wAdditionalExp;
            result.wQuantity = BookingPickUpResultData.wQuantity = Quantity.Equals(0) ? 0 : Quantity;
            result.wRemark = String.IsNullOrEmpty(BookingPickUpResultData.wRemark) ? " " : BookingPickUpResultData.wRemark;
            result.wUseBlackCard = BookingPickUpResultData.wUseBlackCard == 'Y' ? 'Y' : 'N';
            result.wStatus = 'A';
            result.wBookingStatus = BookingPickUpResultData.wBookingStatus;
            result.wUnqualifiedRid = BookingPickUpResultData.wUnqualifiedRid;
            result.wCrtDt = RollsMary.Share.Utils.Now;
            result.wCrtBy = BookingPickUpResultData.wCrtBy == 0 ? pUpdBy : BookingPickUpResultData.wCrtBy;
            result.wUpdBy = pUpdBy;
            result.wUpdDt = RollsMary.Share.Utils.Now;

            return result;
        }

        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _paymentMethodLst = null;
                ObservableCollection<Option> _currencyLst = null;
                List<Option> _statusLst = null;
                ObservableCollection<Option> _giftReasonLst = null;
                List<Option> _pickUpLst = null;
                ObservableCollection<Option> _airportLst = null;
                ObservableCollection<Option> _supplierLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                         () => _paymentMethodLst = Utils.GetLookupList("PAYMENT_TYPE"),
                         () => _currencyLst = Utils.GetLookupList("CURRENCY"),
                         () => _statusLst = Utils.GetLookupList("PICK_UP_SERVICE_STATUS", true, false).ToList(),
                         () => _giftReasonLst = Utils.GetLookupList(CRMConstant.GiftReason),
                         () => _pickUpLst = CRMPickupDropOffLst.Options,
                         () => _airportLst = LoadAirport(),
                         () => _supplierLst = LoadSupplier(),
                         () => this.SupplierSuggestionProvider.LoadData());
                });

                PaymentMethodLst = _paymentMethodLst;
                CurrencyLst = _currencyLst;
                StatusLst = _statusLst;
                GiftReasonLst = _giftReasonLst;
                PickUpLst = _pickUpLst;
                AirportLst = _airportLst;
                SupplierLst = _supplierLst;

            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wPickUpBookingNo, ParamIn.bActionType.ToString(), e.Message));
            }
        }
        private ObservableCollection<Option> LoadAirport() {
            return CRM.Share.Global.OptionLst.AirportLst.GetAirportLst(isIncludeTerminate: false);
        }
        private ObservableCollection<Option> LoadSupplier() {
            return CRM.Share.Global.OptionLst.TravelAgency.GetPickupTravelAgencyLst(false);
        }

        private void LockUnLockFields(string pStatus) {
            /* ----- Grid Visibility Common Code Started ----- */
            UpdateGridVisibilityHandler(pStatus);
            ucAdditionalExpensesLstVM.IsVisibleAddAdditionalExpBtn = AdditionalExpGridStatusHandler.AddVisibility;
            ucAdditionalExpensesLstVM.IsVisibleDeleteAdditionalExpBtn = AdditionalExpGridStatusHandler.DeleteVisibility;
            ucAdditionalExpensesLstVM.IsVisibleEditAdditionalExpBtn = AdditionalExpGridStatusHandler.EditVisibility;
            /* ----- Grid Visibility Common Code Ended ----- */
            IsReceiptShow = true;
            IsNotCancelled = true;

            #region Booking Related Expenses Transaction
            UcBookingRelatedExpTranVM.IsVisible = true;
            #endregion Booking Related Expenses Transaction
            if (string.IsNullOrEmpty(pStatus)) {
                IsAdditionalEnable = true;
                IsPaymentInProgress = true;
                return;
            }
            // In progress
            if (pStatus.ToLower().Equals("p")) {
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

                //Common Details
                IsFieldDisable = true;

                IsBookingCompleted = true;
                IsEnableExpenseGrid = true;
                IsEnableVoucherGrid = true;
                IsEnableCurrency = false;

                // Booking Date fields
                UCDebitDateVM.IsExpenseDateEnable = true;
                UCDebitDateVM.IsDebitDateEnable = true;
                IsPaymentInProgress = true;
                IsAdditionalEnable = true;
            } else if (pStatus.ToLower().Equals("c")) { // Completed
                IsPaymentInProgress = false;
                //Common Fields
                IsFieldDisable = false;
                IsPaymentMethod_DC = false;
                IsReceiptShow = false;
                IsBookingCompleted = true;
                IsEnableExpenseGrid = true;
                IsEnableVoucherGrid = false;
                IsEnableCurrency = false;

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
                // Cancel control visible
                UCDebitDateVM.IsCancelVisible = false;
                IsAdditionalEnable = true;
            } else if (pStatus.ToLower().Equals("cl") || pStatus.ToLower().Equals("rf")) { // Cancelled or Refunded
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
                //Common Details
                IsFieldDisable = false;
                IsPaymentMethod_DC = false;
                IsReceiptShow = false;
                IsBookingCompleted = false;
                IsEnableExpenseGrid = false;
                IsEnableVoucherGrid = false;
                IsEnableCurrency = false;

                // Booking Date fields
                UCDebitDateVM.IsExpenseDateEnable = false;
                UCDebitDateVM.IsDebitDateEnable = false;

                //Debit Date Control
                UCDebitDateVM.IsCancelReasonEnable = true;
                UCDebitDateVM.IsCancelVisible = true;

                if (pStatus.ToLower().Equals("rf")) {
                    UCDebitDateVM.IsCancelDebitVisible = true;
                }
                IsAdditionalEnable = true;
            } else if (pStatus.ToLower().Equals("uq")) { // unqualified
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
                // common Details
                IsFieldDisable = false;
                IsPaymentMethod_DC = false;
                IsReceiptShow = false;
                IsBookingCompleted = false;
                IsEnableExpenseGrid = false;
                IsEnableVoucherGrid = false;
                IsEnableCurrency = false;

                // Booking Date fields
                UCDebitDateVM.IsExpenseDateEnable = false;
                UCDebitDateVM.IsDebitDateEnable = false;

                //Debit Date Control
                UCDebitDateVM.IsCancelReasonEnable = false;
                UCDebitDateVM.IsCancelVisible = false;
                IsAdditionalEnable = true;
            } else if (pStatus.ToLower().Equals("dl")) {//delete
                IsucCounterEnable = false;
                IsBookingEnable = false;
                IsClientEnable = false;
                IsAdditionalEnable = false;
                IsVoucherEnable = false;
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
                //Common Fields
                IsEnableCurrency = true;

                // Booking Date fields
                UCDebitDateVM.IsExpenseDateEnable = false;
                UCDebitDateVM.IsDebitDateEnable = false;
                IsAdditionalEnable = true;
            }
            /*BookingPickUpResultData.wPickupStatusTitle*/
            StatusName = StatusLst.Find(x => x.Key == BookingPickUpResultData.wBookingStatus).Title;
        }

        private void OnDeleteAdditionalExpenseData(AdditionalExpensesDetails result) {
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
            this.LoadAdditionalExpenseDataCallback(LoadAdditionalExpenseData(BookingPickUpResultData.wBookingRid));
        }

        private void OnDeletePassengerInfoData(GetPassengerDetailsByBookingId_BookingResult pRecord) {
            PassengerInfoListData.Remove(pRecord);

            if (__setPassengerTravelDocList != null && __setPassengerTravelDocList.Count > 0)
                __setPassengerTravelDocList.Remove(__setPassengerTravelDocList.FirstOrDefault(r => r.wSeqNo == pRecord.wPassengerSeqNo));
            UpdateBookingByPassengerActions();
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

        private AdditionalExpensesResult[] SetAdditionalExpensesList(long pUpdBy) {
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
                    objAdditionalExpensesResult.SetAdditionalExpenses.wUpdBy = pUpdBy;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wUpdDt = RollsMary.Share.Utils.Now;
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

                        objAdditionalExpensesResult.wSetBookingResult.wGiftReasonCd = result.wGiftReasonCd;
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
                            objVoucher.wUpdBy = pUpdBy;
                            objVoucher.wUpdDt = RollsMary.Share.Utils.Now;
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
            if (BookingPickUpResultData != null) {
                BookingPickUpResultData.wAdditionalExp = 0;
                if (ucAdditionalExpensesLstVM?.AdditionalExpensesList?.Count > 0) {
                    var _additionalExpensesLst = ucAdditionalExpensesLstVM.AdditionalExpensesList.Where(a => a.wBookingStatus.ToUpper().Equals("C") || a.wBookingStatus.ToUpper().Equals("P"));
                    if (_additionalExpensesLst != null) {
                        BookingPickUpResultData.wAdditionalExp = _additionalExpensesLst.Sum(a => a.wTotalAmt);
                    }
                }
            }
        }

        private void SetBookingDetailObject() {
            long _rowId = BookingResultData.RowID;
            string _refno = BookingResultData.wRefNo;
            long _travelPackageId = BookingResultData.wTravePkgRid;
            BookingResultData = new GetBookingResult();
            BookingResultData.RowID = _rowId;
            BookingResultData.wRefNo = _refno;
            BookingResultData.wTravePkgRid = _travelPackageId;
            BookingResultData.wGUID = Guid.NewGuid();
            BookingResultData.wBookingType = "PickUp_SERVICE";

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitStrCounter))
                BookingResultData.wDebitCounterRid = Convert.ToInt64(UcStrCounterAndAccountVM.wDebitStrCounter);

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wReqStrCounter))
                BookingResultData.wReqCounterRid = Convert.ToInt64(UcStrCounterAndAccountVM.wReqStrCounter);

            BookingResultData.wReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested;

            BookingResultData.wDebitAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount;
            BookingResultData.wApprovalAgentCodeIn = UcStrCounterAndAccountVM.wOwnerCode;

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wClientRequested))
                BookingResultData.wReqCustomerRid = Convert.ToInt64(UcStrCounterAndAccountVM.wClientRequested);

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitClientAccount))
                BookingResultData.wDebitCustomerRid = Convert.ToInt64(UcStrCounterAndAccountVM.wDebitClientAccount);

            BookingResultData.wReqDepartment = UcStrCounterAndAccountVM.wDepartmentRequested;

            //if (UcStrCounterAndAccountVM.IsEnable) {
            //    if ((!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wStaffRequested)) && UcStrCounterAndAccountVM.StaffReqLst != null
            //        && UcStrCounterAndAccountVM.StaffReqLst.Count > 0) {
            //        string staffSelected = UcStrCounterAndAccountVM.cmbStaffReqText;
            //        var staff = UcStrCounterAndAccountVM.StaffReqLst.FirstOrDefault(obj => obj.wCName == staffSelected);
            //        if (staff != null)
            //            BookingResultData.wReqUserRid = Convert.ToInt64(staff.RowID);
            //    }
            //} else {
            //    BookingResultData.wReqUserRid = Convert.ToInt64(UcStrCounterAndAccountVM.wStaffRequested);
            //}

            BookingResultData.wReqUserRid = UcStrCounterAndAccountVM.wStaffRequested == "" ? 0 : Convert.ToInt64(UcStrCounterAndAccountVM.wStaffRequested);
            BookingResultData.wAsstBooker = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.ComboText) ? string.Empty : UcStrCounterAndAccountVM.ComboText;
            BookingResultData.wAssBookerTel = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wAssistantBookerPhn) ? string.Empty : UcStrCounterAndAccountVM.wAssistantBookerPhn;
            BookingResultData.wOtherReason = string.Empty;
            if (UCDebitDateVM.IsEnable) {
                BookingResultData.wDebitDt = (DateTime)UCDebitDateVM.wDebitDate;
                BookingResultData.wExpDt = (DateTime)UCDebitDateVM.wExpenseDateTime;

                if ((BookingPickUpResultData.wBookingStatus == "CL" || BookingPickUpResultData.wBookingStatus == "RF")) {
                    BookingResultData.wCancelDt = (DateTime)(UCDebitDateVM.wCancelDate);
                    BookingResultData.wCancelReasonCd = UCDebitDateVM.wCancelReason;
                    BookingResultData.wCancelBy = LoginInfo.wUserRid;
                    BookingResultData.wOtherReason = UCDebitDateVM.wOtherReason == null ? string.Empty : UCDebitDateVM.wOtherReason;
                }
                if (BookingPickUpResultData.wBookingStatus == "RF") {
                    BookingResultData.wCancelDebitDt = UCDebitDateVM.wCancelDebitDate;
                }
            }
            //BookingResultData.wEventCodeRid = UcStrCounterAndAccountVM.wEventCodeRid;

            BookingResultData.wDeptFollwedCd = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDeptFollwedCd) ? string.Empty : UcStrCounterAndAccountVM.wDeptFollwedCd;
            BookingResultData.wStaffTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wStaffTelephone) ? string.Empty : UcStrCounterAndAccountVM.wStaffTelephone;
            BookingResultData.wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? UcStrCounterAndAccountVM.wStaffFollwedRid : -1;
            BookingResultData.wAsstBookerEmail = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wAsstBookerEmail) ? string.Empty : UcStrCounterAndAccountVM.wAsstBookerEmail;
            BookingResultData.wOwnerAuthTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wOwnerAuthTelephone) ? string.Empty : UcStrCounterAndAccountVM.wOwnerAuthTelephone;
            BookingResultData.wDepositAmt = UcStrCounterAndAccountVM.wDepositAmt;
            BookingResultData.wDepositDebitDt = (DateTime)UcStrCounterAndAccountVM.wDepositDebitDate;
            BookingResultData.wCoordinator = UcStrCounterAndAccountVM.wCoordinator;
            BookingResultData.wIsUser = UcStrCounterAndAccountVM.IsUser ? 'Y' : 'N';
            BookingResultData.wUser = UcStrCounterAndAccountVM.wUser;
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

        private SetPassengerDetailsResult[] SetPassengerData(long pUpdBy) {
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
                    _passengerDetailsResult.wClientTicketNo = result.wClientTicketNo;
                    _passengerDetailsResult.wStatus = string.IsNullOrEmpty(result.wStatus) ? "A" : result.wStatus;
                    _passengerDetailsResult.wPassengerBookingStatus = result.wPassengerBookingStatus;
                    _passengerDetailsResult.wAirTicketBookingRid = -1;
                    _passengerDetailsResult.wAirTicketGroupBookingRid = -1;
                    _passengerDetailsResult.wDestination = result.wDestination;
                    _passengerDetailsResult.wRemark = (string.IsNullOrEmpty(result.wRemark) ? string.Empty : result.wRemark);
                    _passengerDetailsResult.wCheckInServiceBookingRid = -1;
                    _passengerDetailsResult.wDepartFlightNo = result.wDepartFlightNo;
                    _passengerDetailsResult.wAirlineId = result.wAirlineId;
                    _passengerDetailsResult.wPrivatePlaneBookingId = -1;
                    _passengerDetailsResult.wRequesterAcc = result.wRequesterAcc > 0 ? result.wRequesterAcc : -1;
                    _passengerDetailsResult.wClientBookingId = -1;
                    _passengerDetailsResult.wUpdBy = pUpdBy;
                    _passengerDetailsResult.wUpdDt = RollsMary.Share.Utils.Now;
                    _passengerDetailsResult.wCrtBy = LoginInfo.wUserRid.GetValueOrDefault(-1);
                    _passengerDetailsResult.wCrtDt = RollsMary.Share.Utils.Now;
                    _passengerDetailsResult.wType = PASSENGER_TYPE.PICKUPSERVICE;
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
                    _passengerDetailsResult.wIsWaiting = 'N';
                    _passengerDetailsResult.wRouteRid = -1;
                    _passengerDetailsResult.wOrderNo = result.wCheckInServiceOrderNo ?? string.Empty;
                    ///如果大单状态是 完成  小单的状态 也要变为 完成
                    _passengerDetailsResult.wPassengerBookingStatus = BookingPickUpResultData.wBookingStatus == "C" ? "C" : result.wPassengerBookingStatus;
                    _passengerDetailsList.Add(_passengerDetailsResult);
                }
            }
            return _passengerDetailsList.ToArray();
        }

        private void ShowAddionalExpInProgressMsg(bool pDisplayMsg = false) {
            if (ucAdditionalExpensesLstVM?.AdditionalExpensesList?.Count > 0) {
                List<AdditionalExpensesDetails> _additionalExpensesList = ucAdditionalExpensesLstVM.AdditionalExpensesList.ToList().FindAll(x => x.wBookingStatus == "P");
                if (_additionalExpensesList != null && _additionalExpensesList.Count > 0) {
                    if (BookingPickUpResultData.wBookingStatus == "C" && pDisplayMsg)
                        ShowMessage(DialogType.Information, string.Format(Lang.Msg_AdditionalExpensesInInProgress, _additionalExpensesList.Count));
                    else
                        AddionalExpInProgressMsg = string.Format(Lang.Msg_AdditionalExpensesInInProgress, _additionalExpensesList.Count);
                } else
                    AddionalExpInProgressMsg = string.Empty;
                _additionalExpensesList = null;
            } else
                AddionalExpInProgressMsg = string.Empty;
        }

        private void StatusCoOrdination(string pPreStatusCode, string pStatusCode) {
            if (PassengerInfoListData != null && PassengerInfoListData.Count > 0) {
                if (pPreStatusCode == "UQ") {
                    pPreStatusCode = "CL";
                }
                if (pStatusCode == "UQ")
                    pStatusCode = "CL";
                List<GetPassengerDetailsByBookingId_BookingResult> _list = PassengerInfoListData.Where(x => x.wPassengerBookingStatus == pPreStatusCode && x.wStatus == "A").ToList();
                PassengerInfoListData.ToList().RemoveAll(y => y.wPassengerBookingStatus == pPreStatusCode);
                _list.ForEach(z => z.wPassengerBookingStatus = pStatusCode);
                PassengerInfoListData.ToList().AddRange(_list);
                PassengerInfoListData.OrderBy(x => x.wPassengerSeqNo);
            }
        }

        private void UpdateBookingByPassengerActions() {
            if (PassengerInfoListData?.Count > 0) {
                if (PassengerInfoListData.Where(y => y.wStatus == "A") != null && PassengerInfoListData.ToList().FindAll(x => x.wPassengerBookingStatus == "RF" && x.wStatus == "A") != null && PassengerInfoListData.Where(y => y.wStatus == "A").Count() == PassengerInfoListData.Where(x => x.wPassengerBookingStatus == "RF" && x.wStatus == "A").Count()) {
                    Run_RefundCommand();
                }
            }
        }
        #endregion PRIVATE FUNCTIONS

        #region PUBLIC FUNCTIONS
        public void SetDefualtValue(ActionBookingPickUpRt rt) {
            string tempStatus = BookingPickUpResultData?.wBookingStatus ?? "P";
            if (tempStatus == "P" || tempStatus == "UQ" || tempStatus == "CL" || tempStatus == "RF") {
                rt.pBookingResult.wReqDepartment = (rt.pBookingResult.wReqDepartment = rt.pBookingResult.wReqDepartment ?? "") == "" ? "0" : rt.pBookingResult.wReqDepartment;
                rt.pBookingPickUpResult.wPaymentMethod = (rt.pBookingPickUpResult.wPaymentMethod = rt.pBookingPickUpResult.wPaymentMethod ?? "DA") == "" ? "DA" : rt.pBookingPickUpResult.wPaymentMethod;
                rt.pBookingPickUpResult.wOrderNo = string.IsNullOrEmpty(rt.pBookingPickUpResult.wOrderNo.Trim()) ? "0" : rt.pBookingPickUpResult.wOrderNo;
                //rt.pBookingPickUpResult.wTravelAgencyRid = rt.pBookingPickUpResult.wTravelAgencyRid <= 0 ? 1 : rt.pBookingPickUpResult.wTravelAgencyRid;
                rt.pBookingPickUpResult.wServiceType = (rt.pBookingPickUpResult.wServiceType = rt.pBookingPickUpResult.wServiceType ?? "PU") == "" ? "PU" : rt.pBookingPickUpResult.wServiceType;
                rt.pBookingPickUpResult.wApplyDt = rt.pBookingPickUpResult.wApplyDt.ToString("yyyy-MM-dd") == "0001-01-01" ? DateTime.Now : rt.pBookingPickUpResult.wApplyDt;
                //UcApplyDt.wDate = UcApplyDt.wDate == null ? (DateTime)DateTime.Now.Date : (DateTime)UcApplyDt.wDate;
                //UcApplyDt.wTime = UcApplyDt.wTime == null ? Convert.ToDateTime("09:00") : UcApplyDt.wTime;
            }
        }
        #endregion PUBLIC FUNCTIONS
    }
}