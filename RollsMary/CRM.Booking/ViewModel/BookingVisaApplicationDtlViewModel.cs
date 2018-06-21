using CRM.Booking.BookingReceipt;
using CRM.Booking.BookingService;
using CRM.Booking.Helper;
using CRM.Booking.Model;
using CRM.Booking.Provider;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Booking.View.UserControls;
using CRM.Booking.ViewModel.UserControls;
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
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace CRM.Booking.ViewModel {

    public class BookingVisaApplicationDtlViewModel : BookingBase {
        #region CLEANUP
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__UcStrCounterAndAccountVM != null) {
                __UcStrCounterAndAccountVM.UcAgentVM.PropertyChanged -= __UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                __UcStrCounterAndAccountVM.PropertyChanged -= __UcStrCounterAndAccountVM_PropertyChanged;
                __UcStrCounterAndAccountVM.Cleanup();
            }
            if (__ucApplyDate != null) {
                __ucApplyDate.Cleanup();
            }
            if (__ucAdditionalExpensesLstVM != null) {
                __ucAdditionalExpensesLstVM.Cleanup();
            }
            if (__ucBookingDateVM != null) {
                __ucBookingDateVM.PropertyChanged -= __ucBookingDateVM_PropertyChanged;
                __ucBookingDateVM.Cleanup();
            }
            if (__ucTaskSheetLstViewModel != null) {
                __ucTaskSheetLstViewModel.Cleanup();
                __ucTaskSheetLstViewModel = null;
            }
            if (__ucTravelPackageVM != null) {
                __ucTravelPackageVM.Cleanup();
            }
            #region Booking Related Expenses Transaction
            if (__ucBookingRelatedExpTranLstVM != null) {
                __ucBookingRelatedExpTranLstVM.Cleanup();
                __ucBookingRelatedExpTranLstVM = null;
            }
            #endregion Booking Related Expenses Transaction

            if (__ucCashTransferVM != null) {
                __ucCashTransferVM.PropertyChanged -= __ucCashTransferVM_PropertyChanged;
                __ucCashTransferVM.Cleanup();
                __ucCashTransferVM = null;
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BookingVisaApplicationDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private AdditionalExpensesDetails __additionalExpense;
        private IBookingRepository __repository;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __originalbookingStatus = string.Empty;
        #endregion PRIVATE VARIABLES

        #region PROPERTIY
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

        private ActionBookingVisaRt __actionBookingVisaDtlResultData;
        public ActionBookingVisaRt ActionBookingVisaDtlResultData {
            get { return __actionBookingVisaDtlResultData; }
            set {
                Set(() => ActionBookingVisaDtlResultData, ref __actionBookingVisaDtlResultData, value);
            }
        }

        private ActionBookingVisaRt __oldActionBookingVisaDtlResultData;
        public ActionBookingVisaRt OldActionBookingVisaDtlResultData {
            get { return __oldActionBookingVisaDtlResultData; }
            set {
                Set(() => OldActionBookingVisaDtlResultData, ref __oldActionBookingVisaDtlResultData, value);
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

        private bool __isClientEnable = true;
        public bool IsClientEnable {
            get { return this.__isClientEnable; }
            set {
                Set(() => IsClientEnable, ref __isClientEnable, value);
            }
        }

        private bool __isCollectionEnable = true;
        public bool IsCollectionEnable {
            get { return this.__isCollectionEnable; }
            set {
                Set(() => IsCollectionEnable, ref __isCollectionEnable, value);
            }
        }

        private bool __isCollPointEnable;
        public bool IsCollPointEnable {
            get { return this.__isCollPointEnable; }
            set {
                Set(() => IsCollPointEnable, ref __isCollPointEnable, value);
            }
        }

        private bool __isCurrencyEnable = true;
        public bool IsCurrencyEnable {
            get { return this.__isCurrencyEnable; }
            set {
                Set(() => IsCurrencyEnable, ref __isCurrencyEnable, value);
            }
        }

        private bool __isDisplayAddionalExpenseMsg;
        public bool IsDisplayAddionalExpenseMsg {
            get { return __isDisplayAddionalExpenseMsg; }
            set {
                Set(() => IsDisplayAddionalExpenseMsg, ref __isDisplayAddionalExpenseMsg, value);
            }
        }

        private bool __isEnable;
        public bool IsEnable {
            get { return this.__isEnable; }
            set {
                Set(() => IsEnable, ref __isEnable, value);
            }
        }
        private bool __isPaymentMethod_DC = true;
        public bool IsPaymentMethod_DC {
            get { return this.__isPaymentMethod_DC; }
            set {
                Set(() => IsPaymentMethod_DC, ref __isPaymentMethod_DC, value);
            }
        }

        private bool __isEnableTotalAmt;
        public bool IsEnableTotalAmt {
            get { return this.__isEnableTotalAmt; }
            set {
                Set(() => IsEnableTotalAmt, ref __isEnableTotalAmt, value);
            }
        }

        private bool __isGridEnable;
        public bool IsGridEnable {
            get { return this.__isGridEnable; }
            set {
                Set(() => IsGridEnable, ref __isGridEnable, value);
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

        private bool __isRemarkCollEnable;
        public bool IsRemarkCollEnable {
            get { return this.__isRemarkCollEnable; }
            set {
                Set(() => IsRemarkCollEnable, ref __isRemarkCollEnable, value);
            }
        }

        private bool __isTicketCollEnable;
        public bool IsTicketCollEnable {
            get { return this.__isTicketCollEnable; }
            set {
                Set(() => IsTicketCollEnable, ref __isTicketCollEnable, value);
            }
        }

        private bool __isucCounterEnable = true;
        public bool IsucCounterEnable {
            get { return this.__isucCounterEnable; }
            set {
                Set(() => IsucCounterEnable, ref __isucCounterEnable, value);
            }
        }

        private bool __isVisaCollected;
        public bool IsVisaCollected {
            get { return this.__isVisaCollected; }
            set {
                Set(() => IsVisaCollected, ref __isVisaCollected, value);
            }
        }

        private bool __isVisaDetailEnable;
        public bool IsVisaDetailEnable {
            get { return this.__isVisaDetailEnable; }
            set {
                Set(() => IsVisaDetailEnable, ref __isVisaDetailEnable, value);
            }
        }

        private bool __isVoucherEnable = true;
        public bool IsVoucherEnable {
            get { return this.__isVoucherEnable; }
            set {
                Set(() => IsVoucherEnable, ref __isVoucherEnable, value);
            }
        }

        private DateTime? __wCollectDate;
        public DateTime? wCollectDate {
            get { return this.__wCollectDate; }
            set {
                Set(() => wCollectDate, ref __wCollectDate, value);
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

        private GetBookingVisaResult __bookingVisaResultData;
        public GetBookingVisaResult BookingVisaResultData {
            get { return __bookingVisaResultData; }
            set {
                Set(() => BookingVisaResultData, ref __bookingVisaResultData, value);
            }
        }

        private GetDocumentByRefTable_ShareRt __getDocumentByRefTableRt;
        public GetDocumentByRefTable_ShareRt GetDocumentByRefTableRt {
            get { return __getDocumentByRefTableRt ?? (__getDocumentByRefTableRt = UcDocumentLstViewModel.GetDocumentByRefTableRt); }
        }

        private GetPassengerDetailsByBookingId_BookingResult __editPassInfo = null;

        private GetPassengerDetailsByBookingId_BookingResult _passInfo;
        public GetPassengerDetailsByBookingId_BookingResult PassInfo {
            get { return _passInfo; }
            set {
                Set(() => PassInfo, ref _passInfo, value);
            }
        }

        private GetTaskSheetLst_Base_ShareRt __taskSheetLstRt;
        public GetTaskSheetLst_Base_ShareRt TaskSheetLstRt {
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstViewModel.TaskSheetLstRt); }
        }

        private GetVisaCollectionResult __visaCollectionResultData;
        public GetVisaCollectionResult VisaCollectionResultData {
            get { return __visaCollectionResultData; }
            set {
                Set(() => VisaCollectionResultData, ref __visaCollectionResultData, value);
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

        private int __quantity;
        public int Quantity {
            get { return __quantity; }
            set {
                Set(() => Quantity, ref __quantity, value);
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

        private ObservableCollection<Option> __collectionPointList;
        public ObservableCollection<Option> CollectionPointList {
            get { return this.__collectionPointList; }
            set {
                Set(() => CollectionPointList, ref __collectionPointList, value);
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

        private ObservableCollection<Option> __paymentMethodLst;
        public ObservableCollection<Option> PaymentMethodLst {
            get { return this.__paymentMethodLst; }
            set {
                Set(() => PaymentMethodLst, ref __paymentMethodLst, value);
            }
        }

        private ObservableCollection<Option> __placeOfIssueLst;
        public ObservableCollection<Option> PlaceOfIssueLst {
            get { return this.__placeOfIssueLst; }
            set {
                Set(() => PlaceOfIssueLst, ref __placeOfIssueLst, value);
            }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
            }
        }

        private ObservableCollection<Option> __supplierLst;
        public ObservableCollection<Option> SupplierLst {
            get { return this.__supplierLst; }
            set {
                Set(() => SupplierLst, ref __supplierLst, value);
            }
        }

        private ObservableCollection<SeteVoucherResult> __oldVoucherLstData;
        public ObservableCollection<SeteVoucherResult> OldVoucherLstData {
            get { return __oldVoucherLstData; }
            set { Set(() => OldVoucherLstData, ref __oldVoucherLstData, value); }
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

        private Option __selectedCollPoint;
        public Option SelectedCollPoint {
            get {
                return __selectedCollPoint;
            }
            set {
                Set(() => SelectedCollPoint, ref __selectedCollPoint, value);
                if (ActionBookingVisaDtlResultData != null && ActionBookingVisaDtlResultData.pVisaCollectionResult != null) {
                    ActionBookingVisaDtlResultData.pVisaCollectionResult.wTicCollPoint = value != null ? value.Key : string.Empty;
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

        private Option __selectedPlaceOfIssue;
        public Option SelectedPlaceOfIssue {
            get {
                return __selectedPlaceOfIssue;
            }
            set {
                if (Set(() => SelectedPlaceOfIssue, ref __selectedPlaceOfIssue, value)) {
                    this.PlaceOfIssue = value != null ? value.Key : string.Empty;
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
                if (ActionBookingVisaDtlResultData != null && ActionBookingVisaDtlResultData.pBookingVisaResult != null) {
                    if (value != null) { ActionBookingVisaDtlResultData.pBookingVisaResult.wTravelAgencyRid = long.Parse(value.Key); }
                }
            }
        }
        private VisaSupplierSuggestionProvider __supplierSuggestionProvider;
        public VisaSupplierSuggestionProvider SupplierSuggestionProvider {
            get { return __supplierSuggestionProvider ?? (__supplierSuggestionProvider = new VisaSupplierSuggestionProvider()); }
        }
        private PlaceOfIssueLstSuggestionProvider __placeOfIssueSuggestionProvider;
        public PlaceOfIssueLstSuggestionProvider PlaceOfIssueSuggestionProvider {
            get { return __placeOfIssueSuggestionProvider ?? (__placeOfIssueSuggestionProvider = new PlaceOfIssueLstSuggestionProvider()); }
        }
        private VisaTicketCollPointSuggestionProvider __tCPSuggestionProvider;
        public VisaTicketCollPointSuggestionProvider TCPSuggestionProvider {
            get { return __tCPSuggestionProvider ?? (__tCPSuggestionProvider = new VisaTicketCollPointSuggestionProvider()); }
        }
        private string __addionalExpInProgressMsg;
        public string AddionalExpInProgressMsg {
            get { return __addionalExpInProgressMsg; }
            set {
                Set(() => AddionalExpInProgressMsg, ref __addionalExpInProgressMsg, value);
                IsDisplayAddionalExpenseMsg = string.IsNullOrWhiteSpace(value) ? false : true;
            }
        }

        private string __bookingNo;
        public string BookingNo {
            get { return __bookingNo; }
            set {
                Set(() => BookingNo, ref __bookingNo, value);
            }
        }

        private string __createdBy;
        public string CreatedBy {
            get { return __createdBy; }
            set {
                Set(() => CreatedBy, ref __createdBy, value);
            }
        }

        private string __handlerBy;
        public string HandlerBy {
            get { return __handlerBy; }
            set {
                Set(() => HandlerBy, ref __handlerBy, value);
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
                        ActionBookingVisaDtlResultData.pBookingVisaResult.wExpAmt = 0;
                        break;

                    case "DA":
                    case "ST-CASH": //Sun Travel-Cash
                    case "ST-AP": //Sun Travel-Alipay
                    case "ST-BT": //Sun Travel-Bank Transfer
                    case "ST-CC": //Sun Travel-Credit Card
                        ActionBookingVisaDtlResultData.pBookingVisaResult.wExpAmt = TotalAmount.HasValue ? (decimal)TotalAmount : 0;
                        break;

                    case "GC":
                        ActionBookingVisaDtlResultData.pBookingVisaResult.wExpAmt = TotalAmount.HasValue ? (decimal)TotalAmount : 0;
                        break;

                    default:
                        ActionBookingVisaDtlResultData.pBookingVisaResult.wExpAmt = 0;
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
                    ActionBookingVisaDtlResultData.pBookingResult.wGiftReasonCd = "";
                }

                CalculateExpAmt();
            }
        }

        private string __placeOfIssue;
        public string PlaceOfIssue {
            get { return this.__placeOfIssue; }
            set {
                Set(() => PlaceOfIssue, ref __placeOfIssue, value);
            }
        }

        private string __placeOfIssueText;
        public string PlaceOfIssueText {
            get {
                return __placeOfIssueText;
            }
            set {
                Set(() => PlaceOfIssueText, ref __placeOfIssueText, value);
            }
        }

        private string __receiptNo;
        public string ReceiptNo {
            get { return this.__receiptNo; }
            set {
                Set(() => ReceiptNo, ref __receiptNo, value);
            }
        }

        private string __statusText;
        public string StatusText {
            get { return __statusText; }
            set {
                Set(() => StatusText, ref __statusText, value);
            }
        }

        private string __visaBookingStatus;
        public string VisaBookingStatus {
            get { return __visaBookingStatus; }
            set {
                Set(() => VisaBookingStatus, ref __visaBookingStatus, value);
            }
        }
        private string __supplierName;
        public string SupplierName {
            get {
                return __supplierName;
            }
            set {
                Set(() => SupplierName, ref __supplierName, value);
            }
        }
        private string __placeOfIssueName;
        public string PlaceOfIssueName {
            get {
                return __placeOfIssueName;
            }
            set {
                Set(() => PlaceOfIssueName, ref __placeOfIssueName, value);
            }
        }
        private string __collPointName;
        public string CollPointName {
            get {
                return __collPointName;
            }
            set {
                Set(() => CollPointName, ref __collPointName, value);
            }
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

        private UcDateViewModel __ucApplyDate;
        public UcDateViewModel UcApplyDate {
            get {
                //Load when using control
                if (__ucApplyDate == null) {
                    __ucApplyDate = new UcDateViewModel() {
                        IsShowYear = false,
                        IsShowYearMth = false,
                        IsShowDateText = false,
                        IsShowDate = true,
                        IsShowTime = true,
                        CanShowDefaultTime = true
                    };
                }
                return __ucApplyDate;
            }
        }

        private UcDebitDateViewModel __ucBookingDateVM;
        public UcDebitDateViewModel UcBookingDateVM {
            get {
                //Load when using control
                if (__ucBookingDateVM == null) {
                    __ucBookingDateVM = new UcDebitDateViewModel();
                    __ucBookingDateVM.PropertyChanged += __ucBookingDateVM_PropertyChanged;
                }
                return __ucBookingDateVM;
            }
        }

        private UcDocumentLstViewModel __ucDocumentLstViewModel;
        public UcDocumentLstViewModel UcDocumentLstViewModel {
            get {
                return __ucDocumentLstViewModel ?? (__ucDocumentLstViewModel = new UcDocumentLstViewModel());
            }
        }

        private UcStrCounterAndAccountViewModel __UcStrCounterAndAccountVM;
        public UcStrCounterAndAccountViewModel UcStrCounterAndAccountVM {
            get {
                //Load when using control
                if (__UcStrCounterAndAccountVM == null) {
                    __UcStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Visible, false, false);
                    __UcStrCounterAndAccountVM.UcAgentVM.PropertyChanged += __UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                    __UcStrCounterAndAccountVM.PropertyChanged += __UcStrCounterAndAccountVM_PropertyChanged;
                }
                return __UcStrCounterAndAccountVM;
            }
            set {
                if (__UcStrCounterAndAccountVM != null)
                    __UcStrCounterAndAccountVM.UcAgentVM.PropertyChanged -= __UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;

                Set(() => UcStrCounterAndAccountVM, ref __UcStrCounterAndAccountVM, value);

                if (__UcStrCounterAndAccountVM != null)
                    __UcStrCounterAndAccountVM.UcAgentVM.PropertyChanged += __UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
            }
        }

        //UC TaskSheetLst
        private UcTaskSheetLstViewModel __ucTaskSheetLstViewModel;
        public UcTaskSheetLstViewModel UcTaskSheetLstViewModel {
            get {
                return __ucTaskSheetLstViewModel ?? (__ucTaskSheetLstViewModel = new UcTaskSheetLstViewModel());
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

        private Visibility __IsVisAddMode = Visibility.Collapsed;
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

        private Visibility _isShowCopy = Visibility.Hidden;
        public Visibility IsShowCopy {
            get { return _isShowCopy; }
            set { Set(() => IsShowCopy, ref _isShowCopy, value); }
        }

        private Visibility _isVisPaymentMethod_GC = Visibility.Hidden;
        public Visibility IsVisPaymentMethod_GC {
            get { return _isVisPaymentMethod_GC; }
            set { Set(() => IsVisPaymentMethod_GC, ref _isVisPaymentMethod_GC, value); }
        }
        #endregion PROPERTIY

        #region CONSTRUCTOR
        public BookingVisaApplicationDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        protected override long? BookingRefRid => this.BookingVisaResultData?.wBookingRid;

        protected override GetBookingReceiptRt GetBookingReceiptRt() {
            return new GetBookingReceiptRt {
                FunctionCd = this.FunctionCd,
                CustomerName = this.UcStrCounterAndAccountVM.wOwnerName,
                CustomerPhone = this.UcStrCounterAndAccountVM.wOwnerAuthTelephone,
                CreateUsrName = this.BookingVisaResultData.wCreatedByCName,
                ReceitNo = this.BookingVisaResultData.wRefNo,//發票單號為eBooking.wRefNo
                PayMethod = this.PaymentMethodLst.FirstOrDefault(item => item.Key == this.PaymentMethod)?.Title?.Replace($"{this.PaymentMethod} - ", ""),
                Bookings = this.PassengerInfoListData?.Where(item => string.Compare(item.wPassengerBookingStatus, "DL", true) != 0).OrderBy(item => item.wRefNo).Select(item => new BookingRt {
                    BookingRid = this.BookingRefRid,
                    BookingRefNo = item.wRefNo,
                    BookingType = Lang.typeVISA_APPLICATION_Core,
                    UnitPrice = item.wAmount,
                    Quantity = 1,
                    DebitDate = this.UcBookingDateVM.wDebitDate,
                    Contents = new BookingVisaInfo[] {
                            new BookingVisaInfo {
                                BookerName = this.UcStrCounterAndAccountVM.wOwnerName
                            }
                        }
                }).ToArray()
            };
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                if (OldActionBookingVisaDtlResultData != null && OldActionBookingVisaDtlResultData.pBookingVisaResult != null) {
                    if (OldActionBookingVisaDtlResultData.pBookingVisaResult.wOrderNo != ActionBookingVisaDtlResultData.pBookingVisaResult.wOrderNo ||
                       OldActionBookingVisaDtlResultData.pBookingVisaResult.wApplyDt != ActionBookingVisaDtlResultData.pBookingVisaResult.wApplyDt ||
                       OldActionBookingVisaDtlResultData.pBookingVisaResult.wRemark != ActionBookingVisaDtlResultData.pBookingVisaResult.wRemark ||
                       OldActionBookingVisaDtlResultData.pBookingVisaResult.wUseBlackCard != ActionBookingVisaDtlResultData.pBookingVisaResult.wUseBlackCard
                       )
                        IsDirty = true;
                }
            }
            if (!IsDirty) IsDirty = CompareTicketCollectionChanges();
            return base.Before_CloseCommand();
        }

        public override bool Before_SaveCommand() {
            string locationName = LoginInfo.wLocationName;
            string location = LoginInfo.wLocation;
            if (!ValidateBooking()) {
                return false;
            }

            string strStatus = ActionBookingVisaDtlResultData?.pBookingVisaResult?.wBookingStatus ?? "P";
            if (strStatus == "C"
                && BookingResultData?.wDepositAmt > 0
                && Convert.ToDateTime(UcBookingDateVM.wDebitDate).Date != Convert.ToDateTime(UcStrCounterAndAccountVM.wDepositDebitDate).Date) {
                if (MessageBox.Show(Lang.msg_DifferenceDates_IsSave, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                    return false;
                }
            }

            ShowAddionalExpInProgressMsg(true);

            return base.Before_SaveCommand();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            IsAdditionalExpCancel = false;
            if (!pRtnType.Equals(PopupResultType.Cancel)) {
                if (string.Equals(pFunctionCd, "UCVOUCHERLST") && ((string.IsNullOrEmpty(pRtn.bFunctionCd)) || (!pRtn.bFunctionCd.ToLower().Equals("additionalexpensedtl")))) {
                    AddVoucherLstData(pRtn);
                    if (VoucherLstData != null && VoucherLstData.Count > 0) {
                        ActionBookingVisaDtlResultData.pVoucherResult = VoucherLstData.ToArray();
                    }
                }
            }
            if (pRtnType == PopupResultType.Cancel && string.Equals(pFunctionCd, "ADDITIONALEXPENSEDTL")) {
                IsAdditionalExpCancel = true;
            }
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.OnLoaded();
        }
        private async void OnLoaded() {
            this.IsBusy = true;

            this.IsVisaDetailEnable = true;
            this.HandlerBy = string.Empty;
            this.IsVisaCollected = false;
            this.IsRemarkCollEnable = true;
            this.IsCollPointEnable = true;
            this.IsCollected = false;
            this.CreatedBy = LoginInfo.wUserId;
            this.TotalAmount = 0;
            this.ActionBookingVisaDtlResultData = new ActionBookingVisaRt() { bIp = LoginInfo.wCurrentIp };
            this.ActionBookingVisaDtlResultData.pBookingVisaResult = new GetBookingVisaResult();
            this.ActionBookingVisaDtlResultData.pBookingResult = new BookingService.SetBookingResult();
            this.ActionBookingVisaDtlResultData.pAdditionalExpenseServiceCounter = new AdditionalExpensesServiceCounterRt() { bIp = LoginInfo.wCurrentIp };
            this.ActionBookingVisaDtlResultData.pVisaCollectionResult = new SetVisaCollectionResult();
            this.RemoveVoucherLstData = new ObservableCollection<SeteVoucherResult>();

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

            if (ParamIn.bPageActionType?.ToString() == "VisaTravelPackage" && ParamIn.bActionType.Equals(ActionType.INSERT)) {
                EnableVisaFieldsForTravelPkg();
                UcBookingDateVM.UcUpdatedbyVM.IsShow = false;
                PaymentMethod = "DA";
                ActionBookingVisaDtlResultData.pBookingVisaResult.wCurrCode = "HKD";
                EnableAllField();

                if (ParamIn?.bData != null) {
                    ActionBookingTravelPkgResultData = (ParamIn.bData as ActionBookingTravelPackageRt);
                    if (ActionBookingTravelPkgResultData != null) {
                        UcTravelPackageVM.wTravePkgRid = ActionBookingTravelPkgResultData.pBookingTravelPackageResult.RowID.ToString();
                        ActionBookingVisaDtlResultData.pBookingResult.wTravePkgRid = ActionBookingTravelPkgResultData.pBookingTravelPackageResult.RowID;
                        await SetBookingDetailsByTravelPackage(ActionBookingTravelPkgResultData);
                    }
                }
                StatusText = GetStatusTextFromCode("P");
                ActionBookingVisaDtlResultData.pBookingVisaResult.wApplyDt = DateTime.Now;
            } else {
                UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
                UcStrCounterAndAccountVM.IsUpdate = false;
                UcStrCounterAndAccountVM.LoadData(false);
                UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

                if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                    UcStrCounterAndAccountVM.IsEnable = true;
                    PaymentMethod = "DA";
                    ActionBookingVisaDtlResultData.pBookingVisaResult.wCurrCode = "HKD";
                    EnableAllField();
                    StatusText = GetStatusTextFromCode("P");
                    UcBookingDateVM.wExpenseDateTime = DateTime.Now;
                    ActionBookingVisaDtlResultData.pBookingVisaResult.wApplyDt = DateTime.Now;
                } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    //暂时隐藏
                    if (LoginInfo.RoleFunctionList.Where(q => q.wFunctionCd == FunctionCd && q.wActionType == "COPY").Any()) {
                        IsShowCopy = Visibility.Visible;
                    }

                    UcStrCounterAndAccountVM.IsEnable = false;
                    GetDocumentByRefTableRt.pRefRID = BookingVisaResultData.wBookingRid;
                    GetDocumentByRefTableRt.pRefTable = "eBooking";
                    UcBookingDateVM.Status = BookingVisaResultData.wStatusCode;
                    PaymentMethod = BookingVisaResultData.wPaymentMethodCode;

                    //如果該條record是昨天createb，按金 = 0 ,訂單 = 處理中，按金日期= 昨天的日期，但今天再開的時候，就要自動update至今天的日期
                    if (BookingResultData?.wDepositAmt == 0 && BookingVisaResultData?.wBookingStatus == "P") {
                        BookingResultData.wDepositDebitDt = DateTime.Now.Date;
                    }

                    await LoadBookingDetailData();

                    if (BookingVisaResultData != null) {
                        UcBookingDateVM.UcUpdatedbyVM.wUpdByCName = BookingVisaResultData.wUpdByCName;
                        UcBookingDateVM.UcUpdatedbyVM.wUpdDt = BookingVisaResultData.wUpdDt;
                        UcBookingDateVM.UcUpdatedbyVM.wCreateDate = BookingVisaResultData.wCrtDt;
                        UcBookingDateVM.UcUpdatedbyVM.wCreatedByCName = BookingVisaResultData.wCreatedByCName;
                        UcBookingDateVM.UcUpdatedbyVM.IsShow = true;

                        ActionBookingVisaDtlResultData.pBookingResult.wTravePkgRid = BookingVisaResultData.wTravePkgRid;
                    }
                    VisaBookingStatus = ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus;

                    LoadVisaBookingDetailData(BookingVisaResultData);
                    //UC TaskSheetLst
                    if (BookingResultData.RowID > 0) {
                        IsVisAddMode = Visibility.Visible;
                        TaskSheetLstRt.pRelatedRid = BookingResultData.RowID;
                        TaskSheetLstRt.pRelatedType = "eBooking";
                    }
                } else if (ParamIn.bActionType.Equals(ActionType.COPY)) {
                    ActionBookingVisaRt actionBooking = ParamIn.bData as ActionBookingVisaRt;
                    GetBookingResult tempResult = new GetBookingResult();
                    RollsMary.Share.Utils.CopyClassProperties(actionBooking.pBookingResult, ref tempResult);
                    BookingResultData = tempResult;
                    ParamIn.bData = BookingVisaResultData = actionBooking.pBookingVisaResult;

                    await LoadBookingDetailData();
                    LoadVisaBookingDetailData(BookingVisaResultData);
                    UcBookingDateVM.UcUpdatedbyVM.IsShow = false;
                    ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus = "P";
                    VisaBookingStatus = "P";
                    StatusText = GetStatusTextFromCode("P");
                    UcBookingDateVM.wExpenseDateTime = DateTime.Now;
                    UcBookingDateVM.wDebitDate = DateTime.Now.Date;
                    EnableAllField();
                    ParamIn.bActionType = ActionType.INSERT;
                }
            }

            if (ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus != null) {
                if (ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus.ToUpper() == "REFUNDED" ||
                ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus.ToUpper() == "RF") {
                    UcBookingDateVM.IsEnableCancelDebitDate = false;
                }
            }

            //SMS
            __originalbookingStatus = ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus;

            if (ActionBookingVisaDtlResultData != null) {
                SetOldObject();
            }
            Set_ViewModel();
            //這個必須放在Set_ViewModel後面，否則TypeOfBooking沒有值，執行SetGridValues時邏輯會出錯
            StatusUpdate(ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus);

            //set the delete button enable
            //Authorized deletion and not cancel or delete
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
            UcStrCounterAndAccountVM.IsInitState = false;

            if (!string.IsNullOrEmpty(VisaCollectionResultData?.wTicCollPoint)) {
                var _collPoinLst = CRM.Share.Global.OptionLst.TicketCollectionPointLst.GetVisaTicketCollectionPointLst(isIncludeTerminate: true);
                SelectedCollPoint = _collPoinLst.FirstOrDefault(item => item.Key == VisaCollectionResultData.wTicCollPoint);
            }

            if (BookingVisaResultData?.wTravelAgencyRid.ToString() != null) {
                var _supplierLst = CRM.Share.Global.OptionLst.TravelAgency.GetVisaTravelAgencyLst(true);
                SelectedSupplier = _supplierLst.Where(dl => dl.Key == BookingVisaResultData.wTravelAgencyRid.ToString()).FirstOrDefault();
            }

            base.Preload();
            this.IsBusy = false;
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                case "ADDITIONALEXPENSESLST":
                    OnDeleteAdditionalExpenseData(pParam.bData as AdditionalExpensesDetails);
                    break;

                case "VISAAPPLICATIONBOOKINGDTL":
                    OnDeletePassengerInfoData(pParam.bData as GetPassengerDetailsByBookingId_BookingResult);
                    break;

                case "VOUCHERLST":
                    OnDeleteVoucherData(pParam.bData as SeteVoucherResult);
                    break;
            }
        }

        public override void Run_CancelCommand() {
            StatusCoOrdination(ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus, "CL");
            UcBookingDateVM.wCancelDate = DateTime.Now.Date;
            ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus = VisaBookingStatus = "CL";
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            UcBookingDateVM.Status = VisaBookingStatus;
            StatusText = GetStatusTextFromCode(VisaBookingStatus);
            //StatusUpdate(VisaBookingStatus);
            UcBookingDateVM.IsCancelVisible = true;
            UcBookingDateVM.IsCancelDebitVisible = false;
            if (PassengerInfoListData != null && PassengerInfoListData.Count > 0)
                Quantity = PassengerInfoListData.Where(obj => obj.wPassengerBookingStatus == "P" || obj.wPassengerBookingStatus == "C").Count();
            base.Run_CancelCommand();
        }

        public override void Run_ConfirmPaymentCommand() {
            string tempBookingStatus = ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus;
            ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus = "C";
            //取消按金金額
            UcStrCounterAndAccountVM.wDepositAmt = 0;

            if (!ValidateCommonBookingObject()) {
                ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus = tempBookingStatus;
                return;
            } else if (!ValidateVisaBookingObject()) {
                ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus = tempBookingStatus;
                return;
            }
            ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus = tempBookingStatus;
            StatusCoOrdination(ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus, "C");
            StatusCoOrdination("P", "C");
            ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus = VisaBookingStatus = "C";
            //StatusUpdate(VisaBookingStatus);
            UcBookingDateVM.IsOtherReasonVisible = false;
            UcBookingDateVM.IsCancelVisible = false;
            StatusText = GetStatusTextFromCode(VisaBookingStatus);
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            CalculateTotalAmount();
            if (PassengerInfoListData != null && PassengerInfoListData.Count > 0)
                Quantity = PassengerInfoListData.Where(obj => obj.wPassengerBookingStatus == "P" || obj.wPassengerBookingStatus == "C").Count();
            base.Run_ConfirmPaymentCommand();
        }

        public override async void Run_DelCommand() {
            this.IsBusy = true;
            try {
                GetBookingVisaResult result = BookingVisaResultData;
                ActionBookingVisaRt _rt = new ActionBookingVisaRt();
                ActionBookingVisaDtlResultData = new ActionBookingVisaRt() { bIp = LoginInfo.wCurrentIp };
                ActionBookingVisaDtlResultData.pBookingVisaResult = new GetBookingVisaResult();
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();
                SetVisaBookingDetails(result);
                SetBookingActivityLogForDelete(result);
                this.LoadVoucherDataCallback(LoadVoucherData(result.wBookingRid));
                if (VoucherLstData != null && VoucherLstData.Count > 0) {
                    ActionBookingVisaDtlResultData.pVoucherResult = VoucherLstData.ToArray();
                }
                _rt = ActionBookingVisaDtlResultData;
                _rt.bActionType = 'D';
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;

                ActionBookingVisaRp _rp = await Task.Factory.StartNew(() => __repository.ActionBookingVisa(_rt, result.wBookingRid, ActionType.DELETE));
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Visa Application  Delete", ex.Message));
            } finally {
                this.IsBusy = false;
            }

            base.Run_DelCommand();
            base.Run_CloseCommand();
        }

        public override void Run_RefundCommand() {
            UcBookingDateVM.IsDebitDateEnable = false;
            UcBookingDateVM.IsExpenseDateEnable = true;
            UcBookingDateVM.IsCancelVisible = true;
            UcBookingDateVM.IsCancelDebitVisible = true;
            UcBookingDateVM.IsCancelReasonEnable = true;
            UcBookingDateVM.wCancelDebitDate = DateTime.Now.Date;
            UcBookingDateVM.wCancelDate = DateTime.Now.Date;
            StatusCoOrdination(ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus, "RF");
            ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus = VisaBookingStatus = "RF";
            StatusText = GetStatusTextFromCode(VisaBookingStatus);
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            UcBookingDateVM.Status = VisaBookingStatus;
            //ShowMessage(DialogType.Information, Lang.msg_SelectCancelReason);
            //StatusUpdate(VisaBookingStatus);
            UcBookingDateVM.IsCancelVisible = true;
            UcBookingDateVM.IsCancelDebitVisible = true;
            //fixed  bug  --签证 退款 数量为零
            //if (PassengerInfoListData != null && PassengerInfoListData.Count > 0)
            //    Quantity = PassengerInfoListData.Where(obj => obj.wPassengerBookingStatus == "P" || obj.wPassengerBookingStatus == "C").Count();

            //case :先Click取票，未Save，再Click退款，此时应该把取票的相关信息（「已取票」、「取票日期」、「經手人」）都清空，如果已经取票并Save，不清空
            if (!IsCollected && VisaCollectionResultData != null) {
                VisaCollectionResultData.wTicCollPoint = null;
                VisaCollectionResultData.wIsCollected = null;
                VisaCollectionResultData.wCollDate = null;
                VisaCollectionResultData.wCollRemark = null;
                VisaCollectionResultData.wSeqNo = null;
                VisaCollectionResultData.wCrtBy = 0;
                VisaCollectionResultData.wUpdBy = 0;
                VisaCollectionResultData.wUpdDt = RollsMary.Share.Utils.Now;

                ActionBookingVisaDtlResultData.pVisaCollectionResult.wIsCollected = VisaCollectionResultData.wIsCollected;
                ActionBookingVisaDtlResultData.pVisaCollectionResult.wCollDate = VisaCollectionResultData.wCollDate;
                ActionBookingVisaDtlResultData.pVisaCollectionResult.wUpdBy = 0;
                ActionBookingVisaDtlResultData.pVisaCollectionResult.wUpdDt = RollsMary.Share.Utils.Now;

                SelectedCollPoint = null;
                IsVisaCollected = VisaCollectionResultData.wIsCollected == "true" ? true : false;
                wCollectDate = VisaCollectionResultData.wCollDate;
                HandlerBy = "";
            }

            base.Run_RefundCommand();
        }

        public override void Run_ResetCommand() {
            base.Run_ResetCommand();
        }

        public async override void Run_SaveCommand() {
            try {
                //SetPassengerDefauldValues();
                SetBookingVisaDatailObject();
                SetVisaCollectionObject();
                bool isNoError = await SaveBookingResults(base.UpdateUserRid.GetValueOrDefault(0));
                if (isNoError) {
                    ResetActionBarStatusButton();
                    Set_ViewModel();
                    StatusUpdate(ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus);
                    if (ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus.ToUpper() == "REFUNDED" ||
                        ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus.ToUpper() == "RF") {
                        UcBookingDateVM.IsEnableCancelDebitDate = false;
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Visa Application Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }

        public override void Run_TicketCollectionCommand() {
            if (string.IsNullOrWhiteSpace(ActionBookingVisaDtlResultData.pVisaCollectionResult.wTicCollPoint)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketCollection, " " + Lang.wTicketCollectionPoint)));
                return;
            }
            IsVisaDetailEnable = true;
            wCollectDate = DateTime.Now;
            IsVisaCollected = true;
            HandlerBy = CreatedBy;
            IsRemarkCollEnable = true;

            IsCollPointEnable = true;
            ActionBookingVisaDtlResultData.pVisaCollectionResult.wIsCollected = "true";
            ActionBookingVisaDtlResultData.pVisaCollectionResult.wCollDate = DateTime.Now;
            //完成狀態下點擊了退款，沒有進行保存再點取票
            if (VisaBookingStatus != "C") {
                StatusCoOrdination(ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus, "C");
                ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus = VisaBookingStatus = "C";
                StatusText = GetStatusTextFromCode(VisaBookingStatus);
            }
            //StatusUpdate(VisaBookingStatus);
            UcBookingDateVM.IsOtherReasonVisible = false;
            UcBookingDateVM.IsCancelDebitVisible = false;
            UcBookingDateVM.IsCancelVisible = false;
            base.Run_TicketCollectionCommand();
        }

        public async override void Run_UnqualifiedCommand() {
            //取消按金的日期 不可早於 確認該筆按金時的日期
            if (BookingResultData != null && BookingResultData.wDepositAmt > 0 &&
                (UcBookingDateVM.wDebitDate < BookingResultData.wDepositDebitDt)) {
                ShowMessage(DialogType.Caution, Lang.msgCancelDepositError);
                return;
            }

            if (this.BookingResultData?.RowID > 0) {
                var result = new GetUnqualifiedResult {
                    wAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount,
                    wBookingRid = this.BookingResultData.RowID,
                    wBookingType = "eBooking"
                };
                ModelBase _param = new ModelBase() { bData = result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.VISAAPPLICATIONBOOKINGDTL };
                CreatePopup(typeof(UnqualifiedDtlView), "", _param, true, ActionType.INSERT, true, false);

                if (_param.bRefNo == "UNQUILIFED" && _param.bRowID > 0) {
                    ActionBookingVisaDtlResultData.pBookingVisaResult.wUnqualifiedRid = _param.bRowID;
                    Set_CommandEnable(CommandLst.Ext1Command, false);
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                    Set_CommandEnable(CommandLst.Ext3Command, false);
                    StatusCoOrdination(ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus, "UQ");
                    ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus = VisaBookingStatus = "UQ";
                    UcStrCounterAndAccountVM.wDepositAmt = 0;
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    UcBookingDateVM.Status = VisaBookingStatus;
                    StatusText = GetStatusTextFromCode(VisaBookingStatus);
                    //StatusUpdate(VisaBookingStatus);
                    UcBookingDateVM.IsOtherReasonVisible = false;
                    UcBookingDateVM.IsCancelVisible = false;
                    if (PassengerInfoListData != null && PassengerInfoListData.Count > 0)
                        Quantity = PassengerInfoListData.Where(obj => obj.wPassengerBookingStatus == "P" || obj.wPassengerBookingStatus == "C").Count();

                    result = _param.bData as GetUnqualifiedResult;
                    if (result?.wUpdBy > 0) {
                        // Update this.BookingResult
                        this.SetBookingDetailObject();
                        this.SetBookingVisaDatailObject();
                        this.SetVisaCollectionObject();
                        // Save RF Result
                        await this.SaveBookingResults(result.wUpdBy);
                    }

                }
            }
        }

        public override void Set_ViewModel() {
            // TODO
            // THis is dummy value to display on screen. We need to replace with the origina.
            FunctionCd = ViewModelCode.VISAAPPLICATIONBOOKINGDTL;
            ModuleTitle = "VISAAPPLICATIONBOOKINGDTL";
            TitleName = Lang.typeVISAAPPLICATIONBOOKINGDTL_Core;

            if (ActionBookingVisaDtlResultData != null && ActionBookingVisaDtlResultData.pBookingVisaResult != null) {
                /*------- Status Management Comman Code Started ----*/
                if (ActionBookingVisaDtlResultData.pVisaCollectionResult != null && ActionBookingVisaDtlResultData.pVisaCollectionResult.wIsCollected == null)
                    IsCollected = false;
                else
                    IsCollected = true;

                TypeOfBooking = BookingType.VISA;
                BookingStatus = ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus;
                UpdateActionBarStausButtonHandler();
                /*------- Status Management Comman Code Ended ----*/
            }
            base.Set_ViewModel();
        }
        #endregion OVERRIDE FUNCTIONS

        #region ASYNC CALLS
        private async Task<bool> LoadData(long pBookingRid) {
            bool hasError = false;
            if (pBookingRid > 0) {
                try {
                    GetBookingRp _bookingRp = null;
                    GetBookingVisaRp _visaRp = null;

                    await Task.Factory.StartNew(() => {
                        Parallel.Invoke(
                            () => _bookingRp = LoadBookingData(pBookingRid),
                            () => _visaRp = LoadVisaData(pBookingRid));
                    });

                    if (!hasError)
                        hasError = this.LoadBookingDataCallback(_bookingRp);

                    if (!hasError)
                        hasError = this.LoadVisaDataCallback(_visaRp);

                    // load eBooking、eBookingAirTicket失敗，不再load其他數據
                    if (!hasError) {
                        GetVisaCollectionRp _ticketCollectionRp = null;
                        GetAdditionalExpenseByBookingRidRp _addExpRp = null;
                        GeteVoucherRp _voucherRp = null;
                        GetPassengerDetailsByBookingIdRp _passengerRp = null;
                        GetPassengerTravelDocsRp _travelDocRp = null;

                        await Task.Factory.StartNew(() => {
                            Parallel.Invoke(
                                () => _ticketCollectionRp = LoadTicketCollectionData(pBookingRid),
                                () => _addExpRp = LoadAdditionalExpenseData(pBookingRid),
                                () => _voucherRp = LoadVoucherData(pBookingRid),
                                () => _passengerRp = LoadPassengerData(pBookingRid),
                                () => _travelDocRp = LoadPassengerTravelDocData(pBookingRid));
                        });

                        this.LoadTicketCollectionDataCallback(_ticketCollectionRp);
                        this.LoadAdditionalExpenseDataCallback(_addExpRp);
                        this.LoadVoucherDataCallback(_voucherRp);
                        this.LoadPassengerDataCallback(_passengerRp);
                        this.LoadPassengerTravelDocDataCallback(_travelDocRp);

                        this.LoadBookingRelatedExpTran(pBookingRid);
                        this.LoadCashTransfer(pBookingRid);

                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wVisaApplication, ParamIn.bActionType.ToString(), e.Message));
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
        private GetBookingVisaRp LoadVisaData(long pBookingRid) {
            var _rt = new GetBookingVisaRt() {
                pBookingRid = pBookingRid,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetBookingVisa(_rt);
        }
        private bool LoadVisaDataCallback(GetBookingVisaRp _rp) {
            bool hasError = true;
            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        BookingVisaResultData = _rp.wLst.First();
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
        private GetVisaCollectionRp LoadTicketCollectionData(long pBookingRid) {
            var _rt = new GetVisaCollectionRt() { pwBookingRid = pBookingRid, bIp = LoginInfo.wCurrentIp };

            return pBookingRid <= 0 ? null : __repository.GetVisaCollection(_rt);
        }
        private void LoadTicketCollectionDataCallback(GetVisaCollectionRp _rp) {
            if (_rp?.wLst?.Length > 0) {
                VisaCollectionResultData = _rp.wLst.First();
                ActionBookingVisaDtlResultData.pVisaCollectionResult.wBookingRid = VisaCollectionResultData.wBookingRid;
                ActionBookingVisaDtlResultData.pVisaCollectionResult.wTicCollPoint = VisaCollectionResultData.wTicCollPoint;
                if (!string.IsNullOrEmpty(VisaCollectionResultData?.wTicCollPoint) && CollectionPointList?.Count > 0) {
                    SelectedCollPoint = CollectionPointList.FirstOrDefault(item => item.Key == VisaCollectionResultData.wTicCollPoint);
                }
                //ActionBookingVisaDtlResultData.pVisaCollectionResult.wCollDate = VisaCollectionResultData.wCollDate;
                ActionBookingVisaDtlResultData.pVisaCollectionResult.wCollDate = string.IsNullOrEmpty(VisaCollectionResultData.wCollDateTime) ? VisaCollectionResultData.wCollDate : Convert.ToDateTime(VisaCollectionResultData.wCollDateTime);
                ActionBookingVisaDtlResultData.pVisaCollectionResult.wIsCollected = VisaCollectionResultData.wIsCollected;
                IsCollected = VisaCollectionResultData.wIsCollected == "true" ? true : false;
                ActionBookingVisaDtlResultData.pVisaCollectionResult.wCollStaff = VisaCollectionResultData.wCollStaff;
                ActionBookingVisaDtlResultData.pVisaCollectionResult.wCollRemark = VisaCollectionResultData.wCollRemark;
                wCollectDate = ActionBookingVisaDtlResultData.pVisaCollectionResult.wCollDate;

                if (ActionBookingVisaDtlResultData.pVisaCollectionResult.wIsCollected == "true") {
                    IsVisaCollected = true;
                } else {
                    IsVisaCollected = false;
                }
                if (VisaCollectionResultData.wCrtBy != 0) {
                    HandlerBy = CreatedBy;
                }
                //__ticketCollectionResultOldData = (GetTicketCollectionResult)RollsMary.Share.Utils.CloneObject(VisaCollectionResultData);
            } else {
                HandlerBy = string.Empty;
                ActionBookingVisaDtlResultData.pVisaCollectionResult.wCollDate = null;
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
                    addExpInfo.wCurrencyName = result.wCurrencyName;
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

                    addExpInfo.wRefNo = result.wRefNo;
                    addExpInfo.wBookingRefRid = result.wBookingRefRid;
                    addExpInfo.pAdditionalExpensesServiceCounter = await this.LoadAdditionalExpenseServiceCounterData(result.wBookingRefRid);
                    addExpInfo.wDebitServiceCounter = UcStrCounterAndAccountVM.SelectedDebitStrCounter?.Title;
                    addExpInfo.pVoucherList = Utils.GetVoucherLst(await Task.Factory.StartNew(() => this.LoadVoucherData(addExpInfo.wBookingRefRid)));
                    addExpLst.Add(addExpInfo);
                }
                ucAdditionalExpensesLstVM.AdditionalExpensesList = addExpLst;
            }
            SetAdditionalFee();
            ShowAddionalExpInProgressMsg();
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
                    additionalExpenseServiceCounter.wEventCodeRid = bookingResult.wEventCodeRid;
                    additionalExpenseServiceCounter.wTravePkgRid = bookingResult.wTravePkgRid;
                    additionalExpenseServiceCounter.wExpDt = bookingResult.wExpDt;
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

            OldVoucherLstData = new ObservableCollection<SeteVoucherResult>(VoucherLstData);
        }
        private GetPassengerDetailsByBookingIdRp LoadPassengerData(long pBookingRid) {
            var _rt = new GetPassengerDetailsByBookingIdRt() {
                pBookingRid = pBookingRid,
                pwType = BookingType.VISA.ToString(),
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
                PassengerInfoListData = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>(_rp.wLst);
            } else
                PassengerInfoListData = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>();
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
                    wSeqNo = (PassengerInfoListData?.Count > 0 ? PassengerInfoListData.ToList().Find(x => x.RowID == item.wPassengerDetailsRid).wPassengerSeqNo.GetValueOrDefault(0) : 0),
                    wUpdBy = item.wUpdBy,
                    wUpdDt = item.wUpdDt,
                }));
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
        private ObservableCollection<Option> LoadTicketCollectionPoint() {
            return CRM.Share.Global.OptionLst.TicketCollectionPointLst.GetVisaTicketCollectionPointLst(isIncludeTerminate: false);
        }

        private async Task<bool> SaveBookingResults(long pUpdBy) {

            // 如果沒有經手人，拋出異常
            if (pUpdBy <= 0)
                throw new ArgumentException(Lang.global_msgMissActionCode);

            this.IsBusy = true;
            try {
                //获取扣數櫃台的貨幣
                ActionBookingVisaDtlResultData.pBookingVisaResult.wCurrCode = this.GetDebitCounterCurrrCode(ActionBookingVisaDtlResultData.pBookingResult.wDebitCounterRid);
                ActionBookingVisaRt _rt = new ActionBookingVisaRt();
                if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    if (RemoveVoucherLstData?.Count > 0) {
                        foreach (var _rec in RemoveVoucherLstData) {
                            VoucherLstData.Add(_rec);
                        }
                    }
                    if (ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus.Equals("CL") || ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus.Equals("RF") || ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus.Equals("UQ")) {
                        if (VoucherLstData?.Count > 0) {
                            VoucherLstData.Select(c => { c.wStatus = "T"; return c; }).ToList();
                        }
                    }
                    if (VoucherLstData?.Count > 0) {
                        ActionBookingVisaDtlResultData.pVoucherResult = VoucherLstData.Foreach(item => { item.wUpdBy = pUpdBy; item.wUpdDt = RollsMary.Share.Utils.Now; }).ToArray();
                    }

                    ActionBookingVisaDtlResultData.pPassengerDetailsResult = SetPassengerData(pUpdBy);
                    if (ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus.Equals("CL") || ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus.Equals("UQ")) {
                        if (ActionBookingVisaDtlResultData.pPassengerDetailsResult != null && ActionBookingVisaDtlResultData.pPassengerDetailsResult.Count() > 0) {
                            foreach (SetPassengerDetailsResult _rec in ActionBookingVisaDtlResultData.pPassengerDetailsResult) {
                                if (_rec.wStatus == "A") {
                                    _rec.wPassengerBookingStatus = "CL";
                                }
                            }
                        }
                    }
                    if (__setPassengerTravelDocList != null && __setPassengerTravelDocList.Count > 0)
                        ActionBookingVisaDtlResultData.pSetPassengerTravelDocResult = __setPassengerTravelDocList.Foreach(item => { item.wUpdBy = pUpdBy.ToString(); item.wUpdDt = RollsMary.Share.Utils.Now; }).ToArray();

                    ActionBookingVisaDtlResultData.pAdditionalExpenses = SetAdditionalExpensesList(pUpdBy);
                    ActionBookingVisaDtlResultData.pAdditionalExpenseServiceCounter = null;
                }
                _rt = ActionBookingVisaDtlResultData;
                _rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;
                SetDefualtValue(_rt);

                //获取签证的总值、数量，否则退款时会出现“完成状态不能更新总值或数量”
                if (this.VisaBookingStatus?.ToUpper() == "RF") {
                    var _rpVisa = await Task.Factory.StartNew(() => __repository.GetBookingVisa(new GetBookingVisaRt() { pBookingRid = ParamIn.bRowID, bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp }));
                    if (_rpVisa.msg == "OK" && _rpVisa.wLst?.Count() == 1) {
                        var visa = _rpVisa.wLst.First();
                        _rt.pBookingVisaResult.wPaymentMethod = visa.wPaymentMethod;
                        _rt.pBookingVisaResult.wTotalAmt = visa.wTotalAmt;
                        _rt.pBookingVisaResult.wExpAmt = visa.wExpAmt;
                        _rt.pBookingVisaResult.wQuantity = visa.wQuantity;
                        _rt.pBookingVisaResult.wCost = visa.wCost;
                        _rt.pBookingVisaResult.wAdditionalExp = visa.wAdditionalExp;
                    }
                }

                //设置小单取消/退款原因
                if (_rt.pPassengerDetailsResult?.Any() == true) {
                    foreach (var item in _rt.pPassengerDetailsResult) {
                        var passenger = this.PassengerInfoListData?.FirstOrDefault(pas => pas.RowID == item.RowID);
                        if (passenger != null && (passenger.wPassengerBookingStatus == "CL" || passenger.wPassengerBookingStatus == "RF")) {
                            //如果小单没有取消/退款原因，使用大单取消/退款原因
                            if (string.IsNullOrWhiteSpace(passenger.wCancelReasonCd) || passenger.wCancelDt == null) {
                                item.wCancelDt = this.UcBookingDateVM.wCancelDate;
                                item.wCancelDebitDt = this.UcBookingDateVM.wCancelDebitDate;
                                item.wCancelReasonCd = this.UcBookingDateVM.wCancelReason ?? string.Empty;
                                item.wOtherReason = this.UcBookingDateVM.wOtherReason ?? string.Empty;
                            } else {
                                //取消/退款日期
                                item.wCancelDt = passenger.wCancelDt;
                                //取消/退款日期
                                item.wCancelDebitDt = passenger.wCancelDebitDt;
                                //取消/退款原因类型
                                //原因不能为null，当null时，使用string.Empty
                                item.wCancelReasonCd = passenger.wCancelReasonCd;
                                //取消/退款其他原因
                                //原因不能为null，当null时，使用string.Empty
                                item.wOtherReason = passenger.wOtherReason;
                            }
                        }
                    }
                }

                //根据大单改变小单的状态，否则会出现大、小单状态不一致的情况
                //e.g. 新建一张单，保存完成后（此时没有客户）， 完成 --> 不保存 --> 添加客户 --> 保存（大单完成，小单处理中）
                if (_rt.pBookingVisaResult.wBookingStatus != "P" && _rt.pPassengerDetailsResult?.Length > 0) {
                    foreach (var item in _rt.pPassengerDetailsResult.Where(item => item.wStatus == "A")) {
                        switch (_rt.pBookingVisaResult.wBookingStatus) {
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
                ActionBookingVisaDtlResultData.pBookingResult.wExpDateTime = UcBookingDateVM.wExpenseDateTime?.ToString(ConstantString.STR_DATETIME);
                ActionBookingVisaDtlResultData.pBookingVisaResult.wApplyDateTime = ActionBookingVisaDtlResultData.pBookingVisaResult.wApplyDt.ToString(ConstantString.STR_DATETIME);
                ActionBookingVisaDtlResultData.pVisaCollectionResult.wCollDateTime = ActionBookingVisaDtlResultData.pVisaCollectionResult.wCollDate?.ToString(ConstantString.STR_DATETIME);

                _rt.pBookingResult.wUpdBy = pUpdBy;
                _rt.pBookingResult.wUpdDt = RollsMary.Share.Utils.Now;
                _rt.pBookingVisaResult.wUpdBy = pUpdBy;
                _rt.pBookingVisaResult.wUpdDt = RollsMary.Share.Utils.Now;
                _rt.pVisaCollectionResult.wUpdBy = pUpdBy;
                _rt.pVisaCollectionResult.wUpdDt = RollsMary.Share.Utils.Now;

                ActionBookingVisaRp _rp = await Task.Factory.StartNew(() => __repository.ActionBookingVisa(_rt, ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingRid, ParamIn.bActionType));
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    IsInitState = true;
                    ShowMessage(DialogType.Information, Lang.booking_Show_Save_Success);
                    IsVisAddMode = Visibility.Visible;
                    TaskSheetLstRt.pRelatedRid = (long)_rp.pBookingRID;
                    TaskSheetLstRt.pRelatedType = "eBooking";
                    GetDocumentByRefTableRt.pRefRID = (long)_rp.pBookingRID;
                    GetDocumentByRefTableRt.pRefTable = "eBooking";
                    #region Booking Related Expenses Transaction
                    UcBookingRelatedExpTranVM.BookingRid = (long)_rp.pBookingRID;
                    UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                    UcBookingRelatedExpTranVM.Status = 'A';
                    UcBookingRelatedExpTranVM.LoadData();
                    #endregion Booking Related Expenses Transaction
                    UcCashTransferVM.BookingRid = (long)_rp.pBookingRID;
                    await UcCashTransferVM.LoadData();
                    StatusUpdate(ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus);
                    if (ActionBookingVisaDtlResultData != null) {
                        ActionBookingVisaDtlResultData.pBookingResult.RowID = _rp.pBookingRID.GetValueOrDefault();
                        ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingRid = _rp.pBookingRID.GetValueOrDefault();
                        ActionBookingVisaDtlResultData.pBookingVisaResult.RowId = _rp.pVisaInfoRId.GetValueOrDefault();
                        // Get status text
                        if (ActionBookingVisaDtlResultData.pBookingVisaResult != null && ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus != null)
                            StatusText = GetStatusTextFromCode(ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus);
                    }
                    if (_rp.pBookingRID.HasValue) {
                        IsBusy = true;
                        try {
                            GetBookingRp rp = await Task.Factory.StartNew(() => this.LoadBookingData(_rp.pBookingRID.GetValueOrDefault()));
                            //GetBookingRp rp = await Task.Factory.StartNew(() => __repository.GetBooking(new GetBookingRt() { pBookingId = _rp.pBookingRID.GetValueOrDefault(), bIp = LoginInfo.wCurrentIp }));
                            if (rp.msg.Equals("OK") && rp.wRecordCount > 0) {
                                BookingResultData = rp.wLst.FirstOrDefault();
                                BookingNo = BookingResultData.wRefNo;
                                await LoadBookingDetailData();
                                PaymentMethod = ActionBookingVisaDtlResultData.pBookingVisaResult.wPaymentMethod;
                            }
                        } catch (Exception ex) {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Visa Application Detail", ParamIn.bActionType.ToString(), ex.Message));
                        } finally {
                            IsBusy = false;
                        }
                    }

                    this.LoadPassengerDataCallback(LoadPassengerData(ActionBookingVisaDtlResultData.pBookingResult.RowID));
                    this.LoadPassengerTravelDocDataCallback(LoadPassengerTravelDocData(ActionBookingVisaDtlResultData.pBookingResult.RowID));
                    this.LoadVoucherDataCallback(LoadVoucherData(ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingRid));
                    this.LoadVisaDataCallback(LoadVisaData(ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingRid));

                    SetOldObject();
                    // Get refno. from booking

                    //LoadAdditionalExpenseDetails(ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingRid);
                    var _AdditionalExpenseDataRp = await Task.Factory.StartNew(() => LoadAdditionalExpenseData(BookingVisaResultData.wBookingRid));
                    this.LoadAdditionalExpenseDataCallback(_AdditionalExpenseDataRp);
                    RemoveVoucherLstData.Clear();
                    if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                        ParamIn.bActionType = ActionType.UPDATE;
                        VisaBookingStatus = ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus;
                        __originalbookingStatus = ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus;
                    }

                    // Send SMS
                    //----------------------------------------------------------
                    if (ParamIn.bActionType != ActionType.INSERT) {
                        if (__originalbookingStatus != ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus &&
                            (ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus == "C" || ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus == "RF")) {
                            string _smsTemplateType = "";

                            if (ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus == "C")
                                _smsTemplateType = SMSTemplateType.SMS_CRM_VISABOOKING;
                            else if (ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus == "RF")
                                _smsTemplateType = SMSTemplateType.SMS_CRM_VISABOOKING_REFUND;

                            try {
                                CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                                    bPageActionType = _smsTemplateType,
                                    bRowID = (long)_rp.pBookingRID,
                                    bRefNo = "SMS_CRM_VISABOOKING",
                                    bGuid = __nonceGuid
                                }, true);
                                __originalbookingStatus = ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus;
                            } catch (Exception ex) {
                                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), ex.Message));
                            }
                        }
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Details", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                this.IsBusy = false;
                IsInitState = false;
            }
            return true;
        }
        #endregion ASYNC CALLS

        #region EVENTS
        private void __ucBookingDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcTravelPackageViewModel" + "_" + e.PropertyName);
        }

        private void __ucCashTransferVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcCashTransferViewModel" + "_" + e.PropertyName);
        }

        private void __UcStrCounterAndAccountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcStrCounterAndAccountViewModel" + "_" + e.PropertyName);
        }

        private void __UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    TaskSheetLstRt.pRelateAgentCodeIn = __UcStrCounterAndAccountVM.UcAgentVM.wAgentCodeIn;
                    break;
            }
        }

        private void __ucTravelPackageVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "IsUseTravelPackage":
                    if (ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus == null || ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus == "P") {
                        if (__ucTravelPackageVM.IsUseTravelPackage) {
                            PaymentMethod = "TP";
                            ActionBookingVisaDtlResultData.pBookingVisaResult.wExpAmt = 0;
                        } else {
                            PaymentMethod = "DA";
                        }
                    }
                    break;
            }
            RaisePropertyChanged("UcTravelPackageViewModel" + "_" + e.PropertyName);
        }
        #endregion EVENTS

        #region PRIVATE FUNCTIONS
        private async void AdditionalDetailsCmd() {
            if (ActionBookingVisaDtlResultData.pBookingResult.RowID > 0 && ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingRid > 0) {
                ModelBase _param = new ModelBase() { bData = Utils.SetAdditionalExpensesServiceCounter(UcStrCounterAndAccountVM, UcBookingDateVM, UcTravelPackageVM.wEventCodeRid), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "AdditionalExpenseDetails";
                _param.bRowID = BookingResultData.RowID;
                _param.bMsg = "Visa";
                CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.INSERT, true, false);
                this.IsBusy = true;
                var _AdditionalExpenseDataRp = await Task.Factory.StartNew(() => LoadAdditionalExpenseData(BookingVisaResultData.wBookingRid));
                this.LoadAdditionalExpenseDataCallback(_AdditionalExpenseDataRp);
                this.IsBusy = false;
            } else {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_SaveBookingDetailsFirst, string.Concat(Lang.wBookingVisa)));
                return;
            }
        }

        private async void AddCashTransfer() {
            if (OldActionBookingVisaDtlResultData.pBookingVisaResult.wPaymentMethod == PaymentMethod &&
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
                if (UcCashTransferVM != null && UcCashTransferVM.CashTransferLst_UserControlData != null && UcCashTransferVM.CashTransferLst_UserControlData.Count() > 0) {
                    ReceiptNo = string.Join(",", UcCashTransferVM.CashTransferLst_UserControlData.Select(obj => obj.wRefNo));
                    IsPaymentMethod_DC = false;
                }

            } else {
                ShowMessage(DialogType.Information, Lang.global_SaveBookingDetailsFirst);
            }
        }

        private void AddPassengerInfo() {
            if (ActionBookingVisaDtlResultData.pBookingResult.RowID < 1) {
                ShowMessage(DialogType.Information, Lang.Msg_SaveBookingValidationMessage);
                return;
            }
            if (PassengerInfoListData == null)
                PassengerInfoListData = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>();
            __editPassInfo = null;
            UcPassengerInfoModel _passModel = CreatePassengerInfoDetails(null);
            _passModel.wPassengerSeqNo = PassengerInfoListData.Count + 1;
            if (ActionBookingVisaDtlResultData.pBookingResult != null && !string.IsNullOrEmpty(UcStrCounterAndAccountVM.wAccountRequested)) {
                ModelBase _param = new ModelBase() { bData = null, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = ViewModelCode.UCPASSENGERINFO;
                _param.bData = _passModel;
                _passModel.ReqAgentCodeIn = Convert.ToInt64(UcStrCounterAndAccountVM.wAccountRequested);
                CreatePopup(typeof(UcPassengerInfoView), string.Empty, _param, true, ActionType.INSERT);
                if (_param.bPageActionType.Equals(ViewModelCode.UCPASSENGERINFO) && _param.bData != null) {
                    BindPassenger(_param.bData as UcPassengerInfoModel);
                }
            } else {
                ShowMessage(DialogType.Information, Lang.Msg_SaveBookingValidationMessage);
                return;
            }
        }

        private void AddVoucher() {
            if (ActionBookingVisaDtlResultData.pBookingResult.RowID > 0 && ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingRid > 0) {
                if (!ValidateBooking()) {
                    return;
                }
                ModelBase _param = new ModelBase() { bData = Utils.GeTempUsedVoucherNo(VoucherLstData, ucAdditionalExpensesLstVM), bFunctionCd = ViewModelCode.VOUCHERLST };
                CreatePopup(typeof(eVoucherLstView), "", _param, true);
            } else {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_SaveBookingDetailsFirst, string.Concat(Lang.wBookingVisa)));
                return;
            }
        }

        private void AddVoucherLstData(ModelBase pRtn) {
            List<GetVoucherResult> result = pRtn.bData as List<GetVoucherResult>;

            if (VoucherLstData == null)
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();
            SeteVoucherResult _rt;

            if (result != null && result.Count > 0) {
                foreach (GetVoucherResult item in result) {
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
                    _rt.wTicketType = "Visa";
                    _rt.wSeqNo = 1;
                    _rt.wStatus = "I";
                    _rt.wCrtDt = RollsMary.Share.Utils.Now;
                    _rt.wCrtBy = base.UpdateUserRid ?? 0;
                    //_rt.wUpdBy = (long)LoginInfo.wUserRid;
                    _rt.wUpdBy = base.UpdateUserRid ?? 0;
                    _rt.wUpdDt = RollsMary.Share.Utils.Now;

                    if (ActionBookingVisaDtlResultData != null && ActionBookingVisaDtlResultData.pBookingVisaResult != null && ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingRid > 0) {
                        _rt.wBookingRid = ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingRid;
                    }

                    var q = VoucherLstData.ToList().IndexOf(VoucherLstData.Where(obj => obj.wVoucherRid == item.RowID).FirstOrDefault());
                    if (q > -1) {
                    } else
                        VoucherLstData.Add(_rt);
                }
            }
        }

        private void BindPassenger(UcPassengerInfoModel pPassengerInfoModelData) {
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
                PassInfo.wBookingRid = ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingRid;
                PassInfo.wRefNo = BookingNo;
                PassengerInfoListData.Add(PassInfo);

                if (__setPassengerTravelDocList != null && __setPassengerTravelDocList.Count > 0) {
                    __setPassengerTravelDocList.RemoveAll(x => x.wPassengerDetailsRid == PassInfo.wPassengerSeqNo);
                    __setPassengerTravelDocList.RemoveAll(x => x.wPassengerDetailsRid == PassInfo.RowID);
                } else
                    __setPassengerTravelDocList = new List<BookingService.SetPassengerTravelDocResult>();
                if (pPassengerInfoModelData.SetPassengerTravelDocResult != null && pPassengerInfoModelData.SetPassengerTravelDocResult.Count > 0)
                    __setPassengerTravelDocList.AddRange(pPassengerInfoModelData.SetPassengerTravelDocResult);
                Quantity = PassengerInfoListData.Where(obj => obj.wPassengerBookingStatus == "P" || obj.wPassengerBookingStatus == "C").Count();
                CalculateTotalAmount();
                //小单退款不计算总值，因为在此处还没有保存到数据库，只是改变本地缓存
                //if (_passInfo.wPassengerBookingStatus != "RF") {
                //    Quantity = PassengerInfoListData.Where(obj => obj.wPassengerBookingStatus == "P" || obj.wPassengerBookingStatus == "C").Count();
                //    CalculateTotalAmount();
                //}
                UpdateBookingByPassengerActions();
            }
        }

        private void CalculateExpAmt() {
            switch (PaymentMethod) {
                case "DA": //Debit in account
                case "GC": //Gifts from company
                case "ST-CASH": //Sun Travel-Cash
                case "ST-AP": //Sun Travel-Alipay
                case "ST-BT": //Sun Travel-Bank Transfer
                case "ST-CC": //Sun Travel-Credit Card
                    ActionBookingVisaDtlResultData.pBookingVisaResult.wExpAmt = TotalAmount.HasValue ? (decimal)TotalAmount : 0;
                    break;

                default:
                    //ActionBookingVisaDtlResultData.pBookingVisaResult.wExpAmt = 0;
                    break;
            }
        }

        private void CalculateTotalAmount() {
            if (PassengerInfoListData != null) {
                TotalAmount = PassengerInfoListData.ToList().FindAll(y => y.wStatus == "A" && (y.wPassengerBookingStatus == "P" || y.wPassengerBookingStatus == "C" || y.wPassengerBookingStatus == "RF")).Sum(x => x.wAmount.GetValueOrDefault(0));
                ActionBookingVisaDtlResultData.pBookingVisaResult.wCost = PassengerInfoListData.ToList().FindAll(y => y.wStatus == "A" && (y.wPassengerBookingStatus == "P" || y.wPassengerBookingStatus == "C" || y.wPassengerBookingStatus == "RF")).Sum(x => x.wCost);
            }
        }

        private bool CheckVisaApplicationChange() {
            // check change for pBookingVisaResult object
            if (OldActionBookingVisaDtlResultData.pBookingVisaResult.wOrderNo != ActionBookingVisaDtlResultData.pBookingVisaResult.wOrderNo) {
                return true;
            } else if (OldActionBookingVisaDtlResultData.pBookingVisaResult.wOrderNo != ActionBookingVisaDtlResultData.pBookingVisaResult.wOrderNo) {
                return true;
            } else if (OldActionBookingVisaDtlResultData.pBookingVisaResult.wApplyDt != ActionBookingVisaDtlResultData.pBookingVisaResult.wApplyDt) {
                return true;
            } else if (OldActionBookingVisaDtlResultData.pBookingVisaResult.wPlaceOfIssue != ActionBookingVisaDtlResultData.pBookingVisaResult.wPlaceOfIssue) {
                return true;
            } else if (OldActionBookingVisaDtlResultData.pBookingVisaResult.wCurrCode != ActionBookingVisaDtlResultData.pBookingVisaResult.wCurrCode) {
                return true;
            } else if (OldActionBookingVisaDtlResultData.pBookingVisaResult.wPaymentMethod != ActionBookingVisaDtlResultData.pBookingVisaResult.wPaymentMethod) {
                return true;
            } else if (OldActionBookingVisaDtlResultData.pBookingVisaResult.wExpAmt != ActionBookingVisaDtlResultData.pBookingVisaResult.wExpAmt) {
                return true;
            } else if (OldActionBookingVisaDtlResultData.pBookingVisaResult.wTotalAmt != ActionBookingVisaDtlResultData.pBookingVisaResult.wTotalAmt) {
                return true;
            } else if (OldActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus != ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus) {
                return true;
            } else if (OldActionBookingVisaDtlResultData.pBookingVisaResult.wReceiptNo != ActionBookingVisaDtlResultData.pBookingVisaResult.wReceiptNo) {
                return true;
            }

            // check change for pVisaCollectionResult object
            if (OldActionBookingVisaDtlResultData.pVisaCollectionResult.wTicCollPoint != ActionBookingVisaDtlResultData.pVisaCollectionResult.wTicCollPoint) {
                return true;
            } else if (OldActionBookingVisaDtlResultData.pVisaCollectionResult.wCollDate != ActionBookingVisaDtlResultData.pVisaCollectionResult.wCollDate) {
                return true;
            } else if (OldActionBookingVisaDtlResultData.pVisaCollectionResult.wIsCollected != ActionBookingVisaDtlResultData.pVisaCollectionResult.wIsCollected) {
                return true;
            } else if (OldActionBookingVisaDtlResultData.pVisaCollectionResult.wCollStaff != ActionBookingVisaDtlResultData.pVisaCollectionResult.wCollStaff) {
                return true;
            } else if (OldActionBookingVisaDtlResultData.pVisaCollectionResult.wCollRemark != ActionBookingVisaDtlResultData.pVisaCollectionResult.wCollRemark) {
                return true;
            }

            return false;
        }

        private bool CheckVoucherChanges() {
            // Voucher check
            if (OldVoucherLstData != null && VoucherLstData != null && OldVoucherLstData.Count != VoucherLstData.Count)
                return true;
            else {
                if (RemoveVoucherLstData != null && RemoveVoucherLstData.Count > 0)
                    return true;
            }
            return false;
        }

        private bool CompareTicketCollectionChanges() {
            if (ActionBookingVisaDtlResultData.pVisaCollectionResult == null && (OldActionBookingVisaDtlResultData == null || OldActionBookingVisaDtlResultData.pVisaCollectionResult == null))
                return false;
            else if (OldActionBookingVisaDtlResultData.pVisaCollectionResult.wCollRemark != ActionBookingVisaDtlResultData.pVisaCollectionResult.wCollRemark) {
                return true;
            }

            return false;
        }

        private void CopyOrderData(Object pRecord) {
            if (BookingVisaResultData.RowId < 1) {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingLeadingFirst);
            }
            Before_CloseCommand();
            base.Run_CloseCommand();

            ActionBookingVisaRt actionBooking = new ActionBookingVisaRt() { bIp = LoginInfo.wCurrentIp };
            actionBooking.pBookingResult = new SetBookingResult {
                wRefNo = "",
                wBookingType = "Visa",
                wDebitCounterRid = string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitStrCounter) ? 0 : Convert.ToInt64(UcStrCounterAndAccountVM.wDebitStrCounter),
                wReqCounterRid = string.IsNullOrEmpty(UcStrCounterAndAccountVM.wReqStrCounter) ? 0 : Convert.ToInt64(UcStrCounterAndAccountVM.wReqStrCounter),
                wAgentCode = UcStrCounterAndAccountVM.UcAgentVM.wAgentCode,
                wReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested,
                wDebitAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount,
                wApprovalAgentCodeIn = UcStrCounterAndAccountVM.wOwnerCode,
                wReqCustomerRid = string.IsNullOrEmpty(UcStrCounterAndAccountVM.wClientRequested) ? 0 : Convert.ToInt64(UcStrCounterAndAccountVM.wClientRequested),
                wDebitCustomerRid = string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitClientAccount) ? 0 : Convert.ToInt64(UcStrCounterAndAccountVM.wDebitClientAccount),
                wReqDepartment = UcStrCounterAndAccountVM.wDepartmentRequested,
                wReqUserRid = string.IsNullOrEmpty(UcStrCounterAndAccountVM.wStaffRequested) ? 0 : Convert.ToInt64(UcStrCounterAndAccountVM.wStaffRequested),
                wAsstBooker = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.ComboText) ? string.Empty : UcStrCounterAndAccountVM.ComboText,
                wAssBookerTel = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wAssistantBookerPhn) ? string.Empty : UcStrCounterAndAccountVM.wAssistantBookerPhn,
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
                wCoordinator = UcStrCounterAndAccountVM.wCoordinator,
                wIsUser = UcStrCounterAndAccountVM.IsUser ? 'Y' : 'N',
                wUser = UcStrCounterAndAccountVM.wUser
            };

            actionBooking.pBookingVisaResult = new GetBookingVisaResult {
                wPaymentMethod = PaymentMethod,
                wPaymentMethodCode = PaymentMethod,
                wReceiptNo = ReceiptNo,
                wOrderNo = ActionBookingVisaDtlResultData.pBookingVisaResult.wOrderNo,
                wTravelAgencyRid = ActionBookingVisaDtlResultData.pBookingVisaResult.wTravelAgencyRid.Equals(0) ? -1 : ActionBookingVisaDtlResultData.pBookingVisaResult.wTravelAgencyRid,
                wApplyDt = ActionBookingVisaDtlResultData.pBookingVisaResult.wApplyDt,
                wPlaceOfIssue = PlaceOfIssue,
                wRemark = string.IsNullOrEmpty(ActionBookingVisaDtlResultData.pBookingVisaResult.wRemark) ? string.Empty : ActionBookingVisaDtlResultData.pBookingVisaResult.wRemark,
                wAdditionalExp = 0,
                wUseBlackCard = ActionBookingVisaDtlResultData.pBookingVisaResult.wUseBlackCard,
                wBookingRid = -1,
                wBookingStatus = "",
                wRefNo = ""
            };

            ModelBase _param = new ModelBase() { bData = actionBooking, bActionType = ActionType.COPY, bFunctionCd = FunctionCd, bRowID = ParamIn.bRowID };
            CreatePopup(typeof(BookingVisaApplicationDtlView), string.Empty, _param, true, _param.bActionType);
        }

        private UcPassengerInfoModel CreatePassengerInfoDetails(GetPassengerDetailsByBookingId_BookingResult _result) {
            UcPassengerInfoModel _ucPassengerInfoModel = new UcPassengerInfoModel();
            _ucPassengerInfoModel.ReqAgentCode = UcStrCounterAndAccountVM.wAccountRequested;
            _ucPassengerInfoModel.BookingType = BookingType.VISA;
            _ucPassengerInfoModel.ReqAgentCodeIn = Convert.ToInt64(UcStrCounterAndAccountVM.wAccountRequested);
            _ucPassengerInfoModel.wDebitDt = ActionBookingVisaDtlResultData.pBookingResult.wDebitDt;
            _ucPassengerInfoModel.wExpDt = ActionBookingVisaDtlResultData.pBookingResult.wExpDt;
            if (_result != null) {
                _ucPassengerInfoModel.BookingClientStatus = _result.wPassengerBookingStatus;
                _ucPassengerInfoModel.BookingRefNo = Utils.GetPassengerRefNo(BookingNo, _result.wPassengerSeqNo);
                _ucPassengerInfoModel.ReqAgentCodeIn = _result.wRequesterAcc;
                if (ActionBookingVisaDtlResultData.pBookingResult != null && _result != null) {
                    //Opend Passenger Info Page from booking page to update data
                    _ucPassengerInfoModel.GetPassengerDetailsResult = _result;
                    _ucPassengerInfoModel.wPassengerSeqNo = _result.wPassengerSeqNo.GetValueOrDefault(0);

                    if (__setPassengerTravelDocList != null && __setPassengerTravelDocList.Count > 0) {
                        List<SetPassengerTravelDocResult> _list = new List<BookingService.SetPassengerTravelDocResult>();
                        _list.AddRange(__setPassengerTravelDocList.FindAll(x => x.wPassengerDetailsRid == _result.wPassengerSeqNo));
                        _list.AddRange(__setPassengerTravelDocList.FindAll(x => x.wPassengerDetailsRid == _result.RowID));
                        _ucPassengerInfoModel.SetPassengerTravelDocResult = _list;
                    }
                }
            }
            _ucPassengerInfoModel.wDebitDt = UcBookingDateVM.wDebitDate;
            _ucPassengerInfoModel.wExpDt = UcBookingDateVM.wExpenseDateTime;
            _ucPassengerInfoModel.BookingRid = ActionBookingVisaDtlResultData.pBookingResult.RowID;
            _ucPassengerInfoModel.BookingStatus = ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus;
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
                _ucPassengerInfoModel.BookingRefNo = Utils.GetPassengerRefNo(BookingNo, _ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerSeqNo);
            }
            return _ucPassengerInfoModel;
        }

        private void DeleteAdditonalExpenseDetails(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "ADDITIONALEXPENSESLST");
            }
        }

        private void DeletePassengerInfo(object pRecord) {
            Check_ActionCodeProcess("DELPASSENGER", new ModelBase() { bData = pRecord }, "VISAAPPLICATIONBOOKINGDTL");
        }

        private void DisableAllAccountAndServiceCounter() {
            UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = UcStrCounterAndAccountVM.IsReqServiceCounterEnable = UcStrCounterAndAccountVM.IsAccReqEnable = UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false;
            UcStrCounterAndAccountVM.IsAsstBookerEnable = UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = UcStrCounterAndAccountVM.IsClientReqEnable = false;
            UcStrCounterAndAccountVM.IsDebitClientEnable = UcStrCounterAndAccountVM.IsDeptReqEnable = UcStrCounterAndAccountVM.IsStaffReqEnable = false;
        }

        private async void EditAdditonalExpenseDetails(object pRecord) {
            AdditionalExpensesDetails result = pRecord as AdditionalExpensesDetails;

            ModelBase _param = new ModelBase() { bData = new GetAdditionalExpenseResult(), bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bPageActionType = "AdditionalExpenseDetails";
            _param.bRowID = result.wBookingRefRid;
            _param.bMsg = "Visa";
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.UPDATE, true, false);
            this.IsBusy = true;
            var _rp = await Task.Factory.StartNew(() => LoadAdditionalExpenseData(BookingVisaResultData.wBookingRid));
            this.LoadAdditionalExpenseDataCallback(_rp);
            this.IsBusy = false;
        }

        private async void EditCashTransfer(object pRecord) {
            GetCashTransferLst_UserControlResult _rec = pRecord as GetCashTransferLst_UserControlResult;
            ModelBase _param = new ModelBase() { bRowID = _rec.RowID, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            CreatePopup(typeof(CashTransferDtlView), "", _param, true, ActionType.UPDATE);
            UcCashTransferVM.BookingRid = BookingVisaResultData.wBookingRid;
            await UcCashTransferVM.LoadData();
        }

        private void EditPassengerInfo(object pRecord) {
            ModelBase _param = new ModelBase() { bData = null, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            GetPassengerDetailsByBookingId_BookingResult _passengerDetailsByBookingIdResult = pRecord as GetPassengerDetailsByBookingId_BookingResult;
            __editPassInfo = _passengerDetailsByBookingIdResult;
            _param.bData = CreatePassengerInfoDetails(_passengerDetailsByBookingIdResult);
            _param.bRowID = _passengerDetailsByBookingIdResult.wPersonRid;
            _param.bPageActionType = ViewModelCode.UCPASSENGERINFO;
            CreatePopup(typeof(UcPassengerInfoView), string.Empty, _param, true, ActionType.UPDATE);
            if (_param.bPageActionType.Equals(ViewModelCode.UCPASSENGERINFO) && _param.bData != null) {
                BindPassenger(_param.bData as UcPassengerInfoModel);
            }
        }

        private void EnableAllAccountAndServiceCounter() {
            //Service Counter Fields
            UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = true; //Debit Service Counter
            UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true; //Service Counter Requested
            UcStrCounterAndAccountVM.IsAccReqEnable = true; //Account Requested
            UcStrCounterAndAccountVM.IsClientReqEnable = true; //Requested Agent
            UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = true; //Debit Account
            UcStrCounterAndAccountVM.IsDebitClientEnable = true; //Debit Agent
            UcStrCounterAndAccountVM.IsAsstBookerEnable = true; //Assistant Booker
            UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true; //Assistant Booker Phone
            UcStrCounterAndAccountVM.IsDeptReqEnable = true; //Department Requested
            UcStrCounterAndAccountVM.IsStaffReqEnable = true; //Staff Requested
            UcStrCounterAndAccountVM.IsOwnerEnable = true;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = true;
        }

        private void EnableAllField() {
            IsEnable = true;
            IsReceiptShow = true;
            IsCurrencyEnable = true;
            IsTicketCollEnable = true;
            IsGridEnable = true;
        }

        private void EnableVisaFieldsForTravelPkg() {
            UcStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Visible, false, false);
            UcStrCounterAndAccountVM.IsUpdate = false;

            UcStrCounterAndAccountVM.IsEnable = true;
            UcBookingDateVM.IsEnable = true;

            UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
            UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
            UcStrCounterAndAccountVM.IsClientReqEnable = true;
            UcStrCounterAndAccountVM.IsDebitClientEnable = true;

            PaymentMethod = "DA";
            UcBookingDateVM.wExpenseDateTime = DateTime.Now;
        }

        private string GetStatusTextFromCode(string pStatusCode) {
            string statusFullText = pStatusCode;
            if (!string.IsNullOrEmpty(pStatusCode)) {
                Option selectedStatus = StatusLst.Where(pbs => pbs.Key.Trim().ToLower().Equals(pStatusCode.Trim().ToLower())).FirstOrDefault();
                if (selectedStatus != null) {
                    statusFullText = selectedStatus.Title;
                }
            }
            return statusFullText;
        }

        private async Task LoadBookingDetailData() {
            if (BookingResultData != null) {
                UcStrCounterAndAccountVM.IsEditMode = true;
                // assign values to service counter user control
                UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = "Y";
                UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = "Y";
                await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(BookingResultData.wDebitCounterRid, BookingResultData.wReqCounterRid,
                    BookingResultData.wReqAgentCodeIn, BookingResultData.wDebitAgentCodeIn, BookingResultData.wAsstBooker,
                    BookingResultData.wAssBookerTel, BookingResultData.wReqCustomerRid, BookingResultData.wReqDepartment,
                    BookingResultData.wReqUserRid, BookingResultData.wDebitCustomerRid, BookingResultData.wApprovalAgentCodeIn,
                    BookingResultData.wCoordinator, BookingResultData.wIsUser, BookingResultData.wUser,
                    BookingResultData.wAsstBookerEmail, BookingResultData.wDeptFollwedCd, BookingResultData.wStaffFollwedRid,
                    BookingResultData.wStaffTelephone, BookingResultData.wOwnerAuthTelephone, BookingResultData.wDepositAmt, BookingResultData.wDepositDebitDt);
                UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = string.Empty;
                UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = string.Empty;

                ActionBookingVisaDtlResultData.pBookingResult.RowID = BookingResultData.RowID;
                ActionBookingVisaDtlResultData.pBookingResult.wGiftReasonCd = BookingResultData.wGiftReasonCd;
                BookingNo = BookingResultData.wRefNo;
                UcBookingDateVM.wDebitDate = BookingResultData.wDebitDt;
                UcBookingDateVM.wCancelDate = BookingResultData.wCancelDt;
                UcBookingDateVM.wCancelDebitDate = BookingResultData.wCancelDebitDt;
                UcBookingDateVM.wCancelReason = BookingResultData.wCancelReasonCd;
                UcBookingDateVM.wOtherReason = BookingResultData.wOtherReason;
                //UcBookingDateVM.wExpenseDateTime = BookingResultData.wExpDt;
                UcBookingDateVM.wExpenseDateTime = string.IsNullOrEmpty(BookingResultData.wExpDateTime) ? BookingResultData.wExpDt : Convert.ToDateTime(BookingResultData.wExpDateTime);
                //Assign Travel Package Id
                UcTravelPackageVM.IsUseTravelPackage = BookingResultData.wUseTravelPkg == 'Y' ? true : false;
                UcTravelPackageVM.wTravePkgRid = BookingResultData.wTravePkgRid.ToString();
                UcTravelPackageVM.wEventCodeRid = BookingResultData.wEventCodeRid;
                if (UcTravelPackageVM.EventCodeLst != null && UcTravelPackageVM.EventCodeLst.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0) {
                    UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.Where(obj => obj.Key == UcTravelPackageVM.wEventCodeRid.ToString()).FirstOrDefault();
                }
            }
        }

        private async Task SetBookingDetailsByTravelPackage(ActionBookingTravelPackageRt objTravelPackage) {
            UcStrCounterAndAccountVM.IsEditMode = true;
            await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(objTravelPackage.pBookingResult.wDebitCounterRid,
                objTravelPackage.pBookingResult.wReqCounterRid,
                objTravelPackage.pBookingResult.wReqAgentCodeIn, objTravelPackage.pBookingResult.wDebitAgentCodeIn,
                objTravelPackage.pBookingResult.wAsstBooker, objTravelPackage.pBookingResult.wAssBookerTel,
                objTravelPackage.pBookingResult.wReqCustomerRid, objTravelPackage.pBookingResult.wReqDepartment,
                objTravelPackage.pBookingResult.wReqUserRid,
                objTravelPackage.pBookingResult.wDebitCustomerRid, objTravelPackage.pBookingResult.wApprovalAgentCodeIn,
                objTravelPackage.pBookingResult.wCoordinator, objTravelPackage.pBookingResult.wIsUser, objTravelPackage.pBookingResult.wUser,
                objTravelPackage.pBookingResult.wAsstBookerEmail, objTravelPackage.pBookingResult.wDeptFollwedCd, objTravelPackage.pBookingResult.wStaffFollwedRid, objTravelPackage.pBookingResult.wStaffTelephone, objTravelPackage.pBookingResult.wOwnerAuthTelephone);

            UcBookingDateVM.wDebitDate = objTravelPackage.pBookingResult.wDebitDt;
            UcBookingDateVM.wExpenseDateTime = objTravelPackage.pBookingResult.wExpDt;
        }

        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _paymentMethodLst = null;
                ObservableCollection<Option> _statusLst = null;
                ObservableCollection<Option> _placeOfIssueLst = null;
                ObservableCollection<Option> _currencyLst = null;
                ObservableCollection<Option> _giftReasonLst = null;
                ObservableCollection<Option> _supplierLst = null;
                ObservableCollection<Option> _collectionPointList = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _paymentMethodLst = Helper.Utils.GetLookupList("PAYMENT_TYPE"),
                        () => _statusLst = Helper.Utils.GetLookupList("VISA_APPLICATION_STATUS", true, false),
                        () => _placeOfIssueLst = Helper.Utils.GetLookupList("ID_ISSUE_PLACE"),
                        () => _currencyLst = Helper.Utils.GetLookupList("CURRENCY"),
                        () => _giftReasonLst = Helper.Utils.GetLookupList("GIFT_REASON"),
                        () => _supplierLst = LoadSupplier(),
                        () => _collectionPointList = LoadTicketCollectionPoint(),
                        () => this.SupplierSuggestionProvider.LoadData(),
                        () => this.PlaceOfIssueSuggestionProvider.LoadData(),
                        () => this.TCPSuggestionProvider.LoadData());
                });

                PaymentMethodLst = _paymentMethodLst;
                StatusLst = _statusLst;
                PlaceOfIssueLst = _placeOfIssueLst;
                CurrencyLst = _currencyLst;
                GiftReasonLst = _giftReasonLst;
                SupplierLst = _supplierLst;
                CollectionPointList = _collectionPointList;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wVisaApplication, ParamIn.bActionType.ToString(), e.Message));
            }

        }

        private void LoadExpDataFromAdditionalExpPopup(object param) {
            List<AdditionalExpensesDetails> tmpGridList = new List<AdditionalExpensesDetails>();
            if (ucAdditionalExpensesLstVM.AdditionalExpensesList != null) {
                tmpGridList = ucAdditionalExpensesLstVM.AdditionalExpensesList;
            }
            ucAdditionalExpensesLstVM.AdditionalExpensesList = null;

            if (__additionalExpense != null && tmpGridList.Count > 0) {
                tmpGridList.Remove(__additionalExpense);
            }

            AdditionalExpensesModel output = param as AdditionalExpensesModel;
            output.pAdditionalExpensesDetails.pVoucherList = output.pVoucherLst;
            tmpGridList.Add(output.pAdditionalExpensesDetails);
            ucAdditionalExpensesLstVM.AdditionalExpensesList = tmpGridList;
            SetAdditionalFee();
        }

        private ObservableCollection<Option> LoadSupplier() {
            return CRM.Share.Global.OptionLst.TravelAgency.GetVisaTravelAgencyLst(false);
        }

        private void LoadVisaBookingDetailData(GetBookingVisaResult pGeteBookingVisaResult) {
            if (pGeteBookingVisaResult != null) {
                ActionBookingVisaDtlResultData.pBookingVisaResult.RowId = pGeteBookingVisaResult.RowId;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingRid = ParamIn.bRowID;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus = pGeteBookingVisaResult.wStatusCode;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wOrderNo = pGeteBookingVisaResult.wOrderNo;
                //ActionBookingVisaDtlResultData.pBookingVisaResult.wApplyDt = pGeteBookingVisaResult.wApplyDt;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wApplyDt = string.IsNullOrEmpty(pGeteBookingVisaResult.wApplyDateTime) ? pGeteBookingVisaResult.wApplyDt : Convert.ToDateTime(pGeteBookingVisaResult.wApplyDateTime);
                ActionBookingVisaDtlResultData.pBookingVisaResult.wUseBlackCard = pGeteBookingVisaResult.wUseBlackCard;

                ActionBookingVisaDtlResultData.pBookingVisaResult.wPlaceOfIssue = pGeteBookingVisaResult.wPlaceOfIssue;
                PlaceOfIssue = pGeteBookingVisaResult.wPlaceOfIssue;
                PaymentMethod = pGeteBookingVisaResult.wPaymentMethodCode;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wCurrCode = pGeteBookingVisaResult.wCurrCode;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wExpAmt = pGeteBookingVisaResult.wExpAmt;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wTotalAmt = pGeteBookingVisaResult.wTotalAmt;
                TotalAmount = pGeteBookingVisaResult.wTotalAmt;

                //UnitPrice = pGeteBookingVisaResult.wUnitPrice;
                Quantity = pGeteBookingVisaResult.wQuantity;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wTravelAgencyRid = pGeteBookingVisaResult.wTravelAgencyRid;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wAdditionalExp = pGeteBookingVisaResult.wAdditionalExp;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wRemark = pGeteBookingVisaResult.wRemark;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wCost = pGeteBookingVisaResult.wCost;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wReceiptNo = pGeteBookingVisaResult.wReceiptNo;
                ReceiptNo = ActionBookingVisaDtlResultData.pBookingVisaResult.wReceiptNo;
                //UcApplyDate.wDate = pGeteBookingVisaResult.wApplyDt;
                //UcApplyDate.wTime = pGeteBookingVisaResult.wApplyDt;
                if (pGeteBookingVisaResult.wTravelAgencyRid.ToString() != null && SupplierLst != null && SupplierLst.Count > 0) {
                    SelectedSupplier = SupplierLst.Where(dl => dl.Key == pGeteBookingVisaResult.wTravelAgencyRid.ToString()).FirstOrDefault();
                }
                if (pGeteBookingVisaResult.wPlaceOfIssue != null && PlaceOfIssueLst != null && PlaceOfIssueLst.Count > 0) {
                    SelectedPlaceOfIssue = PlaceOfIssueLst.Where(dl => dl.Key == pGeteBookingVisaResult.wPlaceOfIssue).FirstOrDefault();
                }
            }
        }
        private async void OnDeleteAdditionalExpenseData(AdditionalExpensesDetails result) {
            var _rt = new ActionBookingAdditionalExpensesRt();

            Utils.SetAdditionalExpensesDetailsForDelete(result, ref _rt);
            _rt.pBookingResult.wBookingStatus = "DL";
            _rt.bActionType = 'D';
            _rt.bNonceToken = __nonceGuid;
            _rt.bMainCompNo = LoginInfo.wCompMainNo;
            _rt.bIp = LoginInfo.wCurrentIp;

            var _rp = __repository.ActionBookingAdditionalExpenses(_rt, result.wBookingRefRid, ActionType.DELETE);
            if (!_rp.msg.Equals("OK")) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Additional Expenses Booking", ParamIn.bActionType.ToString(), _rp.msg));
            }
            this.IsBusy = true;
            var _addRp = await Task.Factory.StartNew(() => LoadAdditionalExpenseData(BookingVisaResultData.wBookingRid));
            this.LoadAdditionalExpenseDataCallback(_addRp);
            SetAdditionalFee();
            this.IsBusy = false;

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
            if (PassengerInfoListData.Count() > 0)
                Quantity = PassengerInfoListData.Where(obj => obj.wPassengerBookingStatus == "P" || obj.wPassengerBookingStatus == "C").Count();
            else
                Quantity = 0;
            UpdateBookingByPassengerActions();
            CalculateTotalAmount();
        }

        private void OnDeleteVoucherData(SeteVoucherResult pRecord) {
            if (VoucherLstData != null && pRecord != null) {
                VoucherLstData.Remove(pRecord);
                pRecord.wStatus = "T";
                RemoveVoucherLstData.Add(pRecord);
            }
        }

        private async void OpenRelatedCashTransfer() {
            if (BookingResultData != null && BookingResultData.RowID > 0) {
                GetCashTransferByBookingResult _item = new GetCashTransferByBookingResult() { wOutAgentCodeIn = BookingResultData.wDebitAgentCodeIn, wCrtDt = BookingResultData.wDebitDt };
                ModelBase _param = new ModelBase() { bData = _item, bFunctionCd = FunctionCd, bRowID = BookingResultData.RowID, bRefNo = "" };
                CreatePopup(typeof(UcRelatedCashTransferView), "", _param, true);
                if (!string.IsNullOrEmpty(_param.bRefNo) && ReceiptNo != _param.bRefNo)
                    ReceiptNo = _param.bRefNo;
                UcCashTransferVM.BookingRid = ActionBookingVisaDtlResultData.pBookingResult.RowID;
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
                    objAdditionalExpensesResult.SetAdditionalExpenses.wBookingRid = ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingRid;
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
                            objVoucher.wLineGrp = string.IsNullOrWhiteSpace(item.wLineGrp) ? string.Empty : item.wLineGrp;//CurrentLineGrp;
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
            if (ActionBookingVisaDtlResultData?.pBookingVisaResult != null) {
                ActionBookingVisaDtlResultData.pBookingVisaResult.wAdditionalExp = 0;
                if (ucAdditionalExpensesLstVM?.AdditionalExpensesList?.Count > 0) {
                    var _additionalExpensesLst = ucAdditionalExpensesLstVM.AdditionalExpensesList.Where(a => a.wBookingStatus.ToUpper().Equals("C") || a.wBookingStatus.ToUpper().Equals("P"));
                    if (_additionalExpensesLst != null) {
                        ActionBookingVisaDtlResultData.pBookingVisaResult.wAdditionalExp = _additionalExpensesLst.Sum(a => a.wTotalAmt);
                    }
                }
            }
        }

        private void SetBookingActivityLogForDelete(GetBookingVisaResult result) {
            if (result == null) {
                return;
            }
            string wCategory = string.Empty;
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel item in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "BOOKING_CATEGORY").ToList()) {
                    if (item.wTitle.ToUpper().Equals("VISA APPLICATION")) {
                        wCategory = item.wCode;
                        break;
                    }
                }
            }
            if (string.IsNullOrEmpty(wCategory)) {
                wCategory = "Visa";
            }
        }

        private BookingService.SetBookingResult SetBookingDetailObject() {
            ActionBookingVisaDtlResultData.pBookingResult.wRefNo = this.BookingResultData?.wRefNo;
            ActionBookingVisaDtlResultData.pBookingResult.wGUID = Guid.NewGuid();
            ActionBookingVisaDtlResultData.pBookingResult.wBookingType = "Visa";// booking type is Private Plane need to modified with enum or mLookup table
            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitStrCounter))
                ActionBookingVisaDtlResultData.pBookingResult.wDebitCounterRid = Convert.ToInt64(UcStrCounterAndAccountVM.wDebitStrCounter);

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wReqStrCounter))
                ActionBookingVisaDtlResultData.pBookingResult.wReqCounterRid = Convert.ToInt64(UcStrCounterAndAccountVM.wReqStrCounter);

            ActionBookingVisaDtlResultData.pBookingResult.wAgentCode = UcStrCounterAndAccountVM.UcAgentVM.wAgentCode;

            ActionBookingVisaDtlResultData.pBookingResult.wReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested;

            ActionBookingVisaDtlResultData.pBookingResult.wDebitAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount;
            ActionBookingVisaDtlResultData.pBookingResult.wApprovalAgentCodeIn = UcStrCounterAndAccountVM.wOwnerCode; // need to change Acount Owner/Authorizier - query how to get

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wClientRequested))
                ActionBookingVisaDtlResultData.pBookingResult.wReqCustomerRid = Convert.ToInt64(UcStrCounterAndAccountVM.wClientRequested);

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitClientAccount))
                ActionBookingVisaDtlResultData.pBookingResult.wDebitCustomerRid = Convert.ToInt64(UcStrCounterAndAccountVM.wDebitClientAccount);

            ActionBookingVisaDtlResultData.pBookingResult.wReqDepartment = UcStrCounterAndAccountVM.wDepartmentRequested;
            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wStaffRequested))
                ActionBookingVisaDtlResultData.pBookingResult.wReqUserRid = Convert.ToInt64(UcStrCounterAndAccountVM.wStaffRequested);
            else
                ActionBookingVisaDtlResultData.pBookingResult.wReqUserRid = 0;

            ActionBookingVisaDtlResultData.pBookingResult.wAsstBooker = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.ComboText) ? string.Empty : UcStrCounterAndAccountVM.ComboText;
            ActionBookingVisaDtlResultData.pBookingResult.wAssBookerTel = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wAssistantBookerPhn) ? string.Empty : UcStrCounterAndAccountVM.wAssistantBookerPhn;
            ActionBookingVisaDtlResultData.pBookingResult.wOtherReason = string.Empty;

            if (UcBookingDateVM.IsEnable) {
                if ((ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus == "CL" || ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus == "RF")) {
                    ActionBookingVisaDtlResultData.pBookingResult.wCancelDt = (DateTime)(UcBookingDateVM.wCancelDate);
                    ActionBookingVisaDtlResultData.pBookingResult.wCancelDate = UcBookingDateVM.wCancelDate?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                    ActionBookingVisaDtlResultData.pBookingResult.wCancelReasonCd = UcBookingDateVM.wCancelReason;
                    ActionBookingVisaDtlResultData.pBookingResult.wOtherReason = UcBookingDateVM.wOtherReason == null ? string.Empty : UcBookingDateVM.wOtherReason;
                    ActionBookingVisaDtlResultData.pBookingResult.wCancelBy = (long)LoginInfo.wUserRid;
                }
                if (ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus == "RF") {
                    ActionBookingVisaDtlResultData.pBookingResult.wCancelDebitDt = UcBookingDateVM.wCancelDebitDate;
                    ActionBookingVisaDtlResultData.pBookingResult.wCancelDebitDate = UcBookingDateVM.wCancelDebitDate?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                }
            }

            ActionBookingVisaDtlResultData.pBookingResult.wCrtDt = RollsMary.Share.Utils.Now;
            ActionBookingVisaDtlResultData.pBookingResult.wCrtBy = base.UpdateUserRid ?? 0;
            //ActionBookingVisaDtlResultData.pBookingResult.wUpdBy = (long)LoginInfo.wUserRid;
            ActionBookingVisaDtlResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
            ActionBookingVisaDtlResultData.pBookingResult.wUpdDt = RollsMary.Share.Utils.Now;
            if (ReceiptNo == null) {
                ActionBookingVisaDtlResultData.pBookingVisaResult.wReceiptNo = string.Empty;
            } else {
                ActionBookingVisaDtlResultData.pBookingVisaResult.wReceiptNo = ReceiptNo;
            }
            ActionBookingVisaDtlResultData.pBookingResult.wDebitDt = (DateTime)UcBookingDateVM.wDebitDate;
            ActionBookingVisaDtlResultData.pBookingResult.wDebitDate = UcBookingDateVM.wDebitDate?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
            if (UcBookingDateVM.wExpenseDateTime != null)
                ActionBookingVisaDtlResultData.pBookingResult.wExpDt = (DateTime)UcBookingDateVM.wExpenseDateTime;
            else
                ActionBookingVisaDtlResultData.pBookingResult.wExpDt = DateTime.Now;

            ActionBookingVisaDtlResultData.pBookingResult.wUseTravelPkg = ((UcTravelPackageVM.IsUseTravelPackage)) ? 'Y' : 'N';
            ActionBookingVisaDtlResultData.pBookingResult.wTravePkgRid = (string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) || !UcTravelPackageVM.IsUseTravelPackage) ? 0 : Convert.ToInt64(UcTravelPackageVM.wTravePkgRid);
            ActionBookingVisaDtlResultData.pBookingResult.wEventCodeRid = ((UcTravelPackageVM.wEventCodeRid) == 0) ? 0 : UcTravelPackageVM.wEventCodeRid;

            ActionBookingVisaDtlResultData.pBookingResult.wDeptFollwedCd = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDeptFollwedCd) ? string.Empty : UcStrCounterAndAccountVM.wDeptFollwedCd;
            ActionBookingVisaDtlResultData.pBookingResult.wStaffTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wStaffTelephone) ? string.Empty : UcStrCounterAndAccountVM.wStaffTelephone;
            ActionBookingVisaDtlResultData.pBookingResult.wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? UcStrCounterAndAccountVM.wStaffFollwedRid : -1;
            ActionBookingVisaDtlResultData.pBookingResult.wAsstBookerEmail = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wAsstBookerEmail) ? string.Empty : UcStrCounterAndAccountVM.wAsstBookerEmail;
            ActionBookingVisaDtlResultData.pBookingResult.wOwnerAuthTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wOwnerAuthTelephone) ? string.Empty : UcStrCounterAndAccountVM.wOwnerAuthTelephone;
            ActionBookingVisaDtlResultData.pBookingResult.wDepositAmt = UcStrCounterAndAccountVM.wDepositAmt;
            ActionBookingVisaDtlResultData.pBookingResult.wDepositDebitDt = UcStrCounterAndAccountVM.wDepositDebitDate ?? DateTime.Today;
            ActionBookingVisaDtlResultData.pBookingResult.wDepositDebitDate = UcStrCounterAndAccountVM.wDepositDebitDate?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE) ?? DateTime.Today.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
            ActionBookingVisaDtlResultData.pBookingResult.wBookingStatus = ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus ?? "P";
            ActionBookingVisaDtlResultData.pBookingResult.wCoordinator = UcStrCounterAndAccountVM.wCoordinator;
            ActionBookingVisaDtlResultData.pBookingResult.wIsUser = UcStrCounterAndAccountVM.IsUser ? 'Y' : 'N';
            ActionBookingVisaDtlResultData.pBookingResult.wUser = UcStrCounterAndAccountVM.wUser;

            return ActionBookingVisaDtlResultData.pBookingResult;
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
                    wAsstBooker = !string.IsNullOrEmpty(pAdditionalExpensesServiceCounter.wAssistantBooker) ? pAdditionalExpensesServiceCounter.wAssistantBooker : string.Empty,
                    wAssBookerTel = !string.IsNullOrEmpty(pAdditionalExpensesServiceCounter.wAssistantBookerPhn) ? pAdditionalExpensesServiceCounter.wAssistantBookerPhn : string.Empty,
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

        private void SetBookingVisaDatailObject() {
            //ActionBookingVisaDtlResultData.pBookingVisaResult.wApplyDt = UcApplyDate.wDateTime ?? DateTime.Now;

            ActionBookingVisaDtlResultData.pBookingVisaResult.wPaymentMethod = PaymentMethod;

            if (PlaceOfIssue != null) {
                ActionBookingVisaDtlResultData.pBookingVisaResult.wPlaceOfIssue = PlaceOfIssue;
            }

            if (ParamIn.bActionType == ActionType.INSERT && ActionBookingVisaDtlResultData.pBookingResult != null) {
                ActionBookingVisaDtlResultData.pBookingResult.wCrtBy = base.UpdateUserRid ?? 0;
                ActionBookingVisaDtlResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
            } else if (ParamIn.bActionType == ActionType.UPDATE && ActionBookingVisaDtlResultData.pBookingResult != null) {
                ActionBookingVisaDtlResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
            }
            ActionBookingVisaDtlResultData.pBookingVisaResult.wCrtBy = base.UpdateUserRid ?? 0;
            ActionBookingVisaDtlResultData.pBookingVisaResult.wCrtDt = RollsMary.Share.Utils.Now;
            ActionBookingVisaDtlResultData.pBookingVisaResult.wUpdBy = base.UpdateUserRid ?? 0;
            ActionBookingVisaDtlResultData.pBookingVisaResult.wUpdDt = RollsMary.Share.Utils.Now;

            if (ActionBookingVisaDtlResultData.pBookingVisaResult.wApplyDt == null) {
                ActionBookingVisaDtlResultData.pBookingVisaResult.wApplyDt = DateTime.Now;
            }

            if (string.IsNullOrEmpty(ActionBookingVisaDtlResultData.pBookingVisaResult.wOrderNo))
                ActionBookingVisaDtlResultData.pBookingVisaResult.wOrderNo = string.Empty;

            if (string.IsNullOrEmpty(ActionBookingVisaDtlResultData.pBookingVisaResult.wPaymentMethod))
                ActionBookingVisaDtlResultData.pBookingVisaResult.wPaymentMethod = "DA";

            if (string.IsNullOrEmpty(ActionBookingVisaDtlResultData.pBookingVisaResult.wPlaceOfIssue))
                ActionBookingVisaDtlResultData.pBookingVisaResult.wPlaceOfIssue = string.Empty;

            if (string.IsNullOrEmpty(ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus))
                ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus = "P";

            ActionBookingVisaDtlResultData.pBookingVisaResult.wTotalAmt = TotalAmount.GetValueOrDefault();
            //ActionBookingVisaDtlResultData.pBookingVisaResult.wUnitPrice = UnitPrice == null ? 0 : (decimal)UnitPrice;
            ActionBookingVisaDtlResultData.pBookingVisaResult.wQuantity = Quantity;
            ActionBookingVisaDtlResultData.pBookingVisaResult.wCost = ActionBookingVisaDtlResultData.pBookingVisaResult.wCost;
            ActionBookingVisaDtlResultData.pBookingVisaResult.wTravelAgencyRid = ActionBookingVisaDtlResultData.pBookingVisaResult.wTravelAgencyRid.Equals(0) ? -1 : ActionBookingVisaDtlResultData.pBookingVisaResult.wTravelAgencyRid;
            ActionBookingVisaDtlResultData.pBookingVisaResult.wRemark = string.IsNullOrEmpty(ActionBookingVisaDtlResultData.pBookingVisaResult.wRemark) ? string.Empty : ActionBookingVisaDtlResultData.pBookingVisaResult.wRemark;
            ActionBookingVisaDtlResultData.pBookingVisaResult.wAdditionalExp = ActionBookingVisaDtlResultData.pBookingVisaResult.wAdditionalExp;

            if (ActionBookingVisaDtlResultData.pBookingVisaResult.wUseBlackCard == '\0')
                ActionBookingVisaDtlResultData.pBookingVisaResult.wUseBlackCard = 'N';

            if (ActionBookingVisaDtlResultData.pBookingVisaResult.wStatus == '\0')
                ActionBookingVisaDtlResultData.pBookingVisaResult.wStatus = 'A';
        }

        private void SetOldObject() {
            OldActionBookingVisaDtlResultData = new ActionBookingVisaRt() { bIp = LoginInfo.wCurrentIp };
            OldActionBookingVisaDtlResultData.pBookingVisaResult = new GetBookingVisaResult();
            OldActionBookingVisaDtlResultData.pVisaCollectionResult = new SetVisaCollectionResult();

            // Set pBookingVisaResult object
            OldActionBookingVisaDtlResultData.pBookingVisaResult = (GetBookingVisaResult)RollsMary.Share.Utils.CloneObject(ActionBookingVisaDtlResultData.pBookingVisaResult);

            // Set pVisaCollectionResult object
            OldActionBookingVisaDtlResultData.pVisaCollectionResult = (SetVisaCollectionResult)RollsMary.Share.Utils.CloneObject(ActionBookingVisaDtlResultData.pVisaCollectionResult);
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
                    _passengerDetailsResult.wTakeOffDt = DateTime.MinValue;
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
                    _passengerDetailsResult.wUpdBy = pUpdBy;
                    _passengerDetailsResult.wUpdDt = RollsMary.Share.Utils.Now;
                    _passengerDetailsResult.wCrtBy = LoginInfo.wUserRid.GetValueOrDefault(-1);
                    _passengerDetailsResult.wCrtDt = RollsMary.Share.Utils.Now;
                    _passengerDetailsResult.wType = BookingType.VISA.ToString();
                    _passengerDetailsResult.wApplicationType = result.wApplicationType;
                    _passengerDetailsResult.wApplicationStatus = result.wApplicationStatus;
                    _passengerDetailsResult.wAmount = result.wAmount;
                    _passengerDetailsResult.wCost = result.wCost;
                    _passengerDetailsResult.wIsValidDateLessThanSixMnth = result.wIsValidDateLessThanSixMnth == '\0' ? 'N' : 'Y';
                    _passengerDetailsResult.wRefRid = result.wRefRid;
                    _passengerDetailsResult.wPassengerSeqNo = result.wPassengerSeqNo;
                    _passengerDetailsResult.wCancelBy = result.wCancelBy;
                    _passengerDetailsResult.wCancelDebitDt = result.wCancelDebitDt;
                    _passengerDetailsResult.wCancelDt = result.wCancelDt;
                    _passengerDetailsResult.wCancelReasonCd = result.wCancelReasonCd;
                    _passengerDetailsResult.wOtherReason = result.wOtherReason == null ? string.Empty : result.wOtherReason;
                    _passengerDetailsResult.wRouteRid = -1;
                    _passengerDetailsResult.wOrderNo = string.Empty;
                    _passengerDetailsResult.wIsWaiting = 'N';
                    _passengerDetailsList.Add(_passengerDetailsResult);
                }
            }
            return _passengerDetailsList.ToArray();
        }

        private void SetVisaBookingDetails(GetBookingVisaResult pGetBookingVisaResult) {
            if (pGetBookingVisaResult != null) {
                ActionBookingVisaDtlResultData.pBookingVisaResult.RowId = pGetBookingVisaResult.RowId;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingRid = pGetBookingVisaResult.wBookingRid;

                if (pGetBookingVisaResult.wStatusCode == "C")
                    ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus = "RF";
                else
                    ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus = "CL";

                ActionBookingVisaDtlResultData.pBookingVisaResult.wStatus = pGetBookingVisaResult.wStatus;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wOrderNo = pGetBookingVisaResult.wOrderNo;
                //ActionBookingVisaDtlResultData.pBookingVisaResult.wApplyDt = pGetBookingVisaResult.wApplyDt;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wApplyDt = string.IsNullOrEmpty(pGetBookingVisaResult.wApplyDateTime) ? pGetBookingVisaResult.wApplyDt : Convert.ToDateTime(pGetBookingVisaResult.wApplyDateTime);

                ActionBookingVisaDtlResultData.pBookingVisaResult.wPlaceOfIssue = pGetBookingVisaResult.wPlaceOfIssue;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wPaymentMethod = pGetBookingVisaResult.wPaymentMethodCode;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wCurrCode = pGetBookingVisaResult.wCurrCode;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wExpAmt = pGetBookingVisaResult.wExpAmt;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wTotalAmt = pGetBookingVisaResult.wTotalAmt;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wUpdBy = pGetBookingVisaResult.wUpdBy;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wUpdDt = RollsMary.Share.Utils.Now;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wUseBlackCard = 'N';

                ActionBookingVisaDtlResultData.pBookingResult = new SetBookingResult();
                ActionBookingVisaDtlResultData.pBookingResult.RowID = pGetBookingVisaResult.wBookingRid;
                //ActionBookingVisaDtlResultData.pBookingResult.wUpdBy = LoginInfo.wUserRid.GetValueOrDefault();
                ActionBookingVisaDtlResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionBookingVisaDtlResultData.pBookingResult.wCancelBy = LoginInfo.wUserRid.GetValueOrDefault();
                ActionBookingVisaDtlResultData.pBookingResult.wBookingStatus = "DL";
            }
        }

        private void SetVisaCollectionObject() {
            if (IsVisaCollected == true) {
                ActionBookingVisaDtlResultData.pVisaCollectionResult.wIsCollected = "true";
                ActionBookingVisaDtlResultData.pVisaCollectionResult.wCollDate = wCollectDate;
                if (string.IsNullOrEmpty(ActionBookingVisaDtlResultData.pVisaCollectionResult.wCollRemark))
                    ActionBookingVisaDtlResultData.pVisaCollectionResult.wCollRemark = string.Empty;

                if (ActionBookingVisaDtlResultData.pVisaCollectionResult.wCollDate == null)
                    ActionBookingVisaDtlResultData.pVisaCollectionResult.wCollDate = DateTime.Now;

                if (string.IsNullOrEmpty(ActionBookingVisaDtlResultData.pVisaCollectionResult.wTicCollPoint))
                    ActionBookingVisaDtlResultData.pVisaCollectionResult.wTicCollPoint = string.Empty;
            }
            ActionBookingVisaDtlResultData.pVisaCollectionResult.wBookingRid = ActionBookingVisaDtlResultData.pBookingResult.RowID;
            ActionBookingVisaDtlResultData.pVisaCollectionResult.wCrtDt = RollsMary.Share.Utils.Now;
            ActionBookingVisaDtlResultData.pVisaCollectionResult.wCrtBy = base.UpdateUserRid ?? 0;
            //ActionBookingVisaDtlResultData.pVisaCollectionResult.wUpdBy = (long)LoginInfo.wUserRid;
            ActionBookingVisaDtlResultData.pVisaCollectionResult.wUpdBy = base.UpdateUserRid ?? 0;
            ActionBookingVisaDtlResultData.pVisaCollectionResult.wUpdDt = RollsMary.Share.Utils.Now;

            if (ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus == "P") {
                ActionBookingVisaDtlResultData.pVisaCollectionResult.wCollDate = null;
                //ActionBookingVisaDtlResultData.pVisaCollectionResult.wTicCollPoint = string.Empty;
            }
        }

        private void ShowAddionalExpInProgressMsg(bool pDisplayMsg = false) {
            if (ucAdditionalExpensesLstVM?.AdditionalExpensesList?.Count > 0) {
                List<AdditionalExpensesDetails> _additionalExpensesList = ucAdditionalExpensesLstVM.AdditionalExpensesList.ToList().FindAll(x => x.wBookingStatus == "P");
                if (_additionalExpensesList != null && _additionalExpensesList.Count > 0) {
                    if (VisaBookingStatus == "C" && pDisplayMsg)
                        ShowMessage(DialogType.Information, string.Format(Lang.Msg_AdditionalExpensesInInProgress, _additionalExpensesList.Count));
                    else
                        AddionalExpInProgressMsg = string.Format(Lang.Msg_AdditionalExpensesInInProgress, _additionalExpensesList.Count);
                } else
                    AddionalExpInProgressMsg = string.Empty;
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
                List<GetPassengerDetailsByBookingId_BookingResult> _list = PassengerInfoListData.Where(x => x.wPassengerBookingStatus == pPreStatusCode).ToList();
                PassengerInfoListData.ToList().RemoveAll(y => y.wPassengerBookingStatus == pPreStatusCode);
                _list.ForEach(z => z.wPassengerBookingStatus = pStatusCode);
                PassengerInfoListData.ToList().AddRange(_list);
                PassengerInfoListData.OrderBy(x => x.wPassengerSeqNo);
                //退款時候不做任何動作，不用update總額和成本
                if (pStatusCode != "RF")
                    CalculateTotalAmount();
                //大单退款，不计算总值，否则会出现总值为0，sp扣数不 -wTotalAmount为0，退不了款
                //if (pPreStatusCode == "C" && pStatusCode == "RF") {
                //} else {
                //    CalculateTotalAmount();
                //}
            }
        }

        private void StatusUpdate(string Status) {
            /* ----- Grid Visibility Common Code Started ----- */
            UpdateGridVisibilityHandler(Status);
            ucAdditionalExpensesLstVM.IsVisibleAddAdditionalExpBtn = AdditionalExpGridStatusHandler.AddVisibility;
            ucAdditionalExpensesLstVM.IsVisibleDeleteAdditionalExpBtn = AdditionalExpGridStatusHandler.DeleteVisibility;
            ucAdditionalExpensesLstVM.IsVisibleEditAdditionalExpBtn = AdditionalExpGridStatusHandler.EditVisibility;
            /* ----- Grid Visibility Common Code Ended ----- */
            IsReceiptShow = true;

            #region Booking Related Expenses Transaction
            UcBookingRelatedExpTranVM.IsVisible = true;
            #endregion Booking Related Expenses Transaction
            if (!string.IsNullOrEmpty(Status)) {
                UcStrCounterAndAccountVM.IsEnable = true;
                switch (Status.ToUpper()) {
                    case "IN PROGRESS":
                    case "P":
                        //Service Counter and Account Fields
                        EnableAllAccountAndServiceCounter();

                        //Booking Date Fields
                        UcBookingDateVM.IsExpenseDateEnable = true;
                        UcBookingDateVM.IsDebitDateEnable = true;
                        UcTravelPackageVM.IsEnable = true;

                        IsEnable = true;
                        IsEnableTotalAmt = false;
                        IsTicketCollEnable = false;
                        IsGridEnable = true;

                        //Booking Details Fields
                        IsCurrencyEnable = false;

                        //Ticket collection:
                        IsCollected = false;
                        IsAdditionalEnable = true;
                        break;

                    case "COMPLETED":
                    case "C":
                        //Service Counter and Account Fields
                        UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false; //Debit Service Counter
                        UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true; //Service Counter Requested
                        UcStrCounterAndAccountVM.IsAccReqEnable = false; //Account Requested
                        UcStrCounterAndAccountVM.IsClientReqEnable = false; //Requested Agent
                        UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false; //Debit Account
                        UcStrCounterAndAccountVM.IsDebitClientEnable = false; //Debit Agent
                        UcStrCounterAndAccountVM.IsAsstBookerEnable = true; //Assistant Booker
                        UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true; //Assistant Booker Phone
                        UcStrCounterAndAccountVM.IsDeptReqEnable = true; //Department Requested
                        UcStrCounterAndAccountVM.IsStaffReqEnable = true; //Staff Requested
                        UcStrCounterAndAccountVM.IsOwnerEnable = true;
                        UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                        UcTravelPackageVM.IsEnable = true;

                        //Booking Date Fields
                        UcBookingDateVM.IsExpenseDateEnable = false;
                        UcBookingDateVM.IsDebitDateEnable = false;
                        UcBookingDateVM.IsCancelDebitVisible = false;
                        UcBookingDateVM.IsCancelVisible = false;

                        //Booking Details Fields
                        IsEnable = false;
                        IsPaymentMethod_DC = false;
                        IsReceiptShow = false;
                        IsEnableTotalAmt = false;
                        IsCurrencyEnable = false;
                        IsTicketCollEnable = false;
                        IsGridEnable = true;
                        IsVisaDetailEnable = true;
                        UcApplyDate.IsEnable = false;
                        //Voucher
                        IsRemarkCollEnable = true;
                        //IsCollectDateEnable = false;
                        IsCollPointEnable = true;
                        //IsCollected = false;
                        IsAdditionalEnable = true;
                        break;

                    case "CANCELLED":
                    case "CL":
                        //Service Counter and Account Fields
                        UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true; //Service Counter Requested
                        UcStrCounterAndAccountVM.IsDeptReqEnable = true; //Department Requested
                        UcStrCounterAndAccountVM.IsClientReqEnable = true; //Requested Agent
                        UcStrCounterAndAccountVM.IsAsstBookerEnable = true; //Assistant Booker
                        UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true; //Assistant Booker Phone
                        UcStrCounterAndAccountVM.IsOwnerEnable = true;
                        UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false; //Debit Service Counter
                        UcStrCounterAndAccountVM.IsAccReqEnable = false; //Account Requested
                        UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false; //Debit Account
                        UcStrCounterAndAccountVM.IsDebitClientEnable = false; //Debit Agent
                        UcStrCounterAndAccountVM.IsStaffReqEnable = false; //Staff Requested
                        UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                        UcTravelPackageVM.IsEnable = false;
                        //Booking Date Fields
                        UcBookingDateVM.IsCancelVisible = true;
                        UcBookingDateVM.IsExpenseDateEnable = false;
                        UcBookingDateVM.IsDebitDateEnable = false;
                        UcBookingDateVM.IsCancelReasonEnable = true;

                        //Booking Details Fields
                        IsEnable = false;
                        IsPaymentMethod_DC = false;
                        IsReceiptShow = false;
                        IsEnableTotalAmt = false;
                        IsCurrencyEnable = false;
                        IsTicketCollEnable = false;
                        IsGridEnable = false;
                        UcApplyDate.IsEnable = false;

                        //Ticket collection:
                        IsCollected = false;
                        IsAdditionalEnable = true;
                        break;

                    case "REFUNDED":
                    case "RF":
                        //Service Counter and Account Fields
                        UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true; //Service Counter Requested
                        UcStrCounterAndAccountVM.IsDeptReqEnable = true; //Department Requested
                        UcStrCounterAndAccountVM.IsClientReqEnable = true; //Requested Agent
                        UcStrCounterAndAccountVM.IsAsstBookerEnable = true; //Assistant Booker
                        UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true; //Assistant Booker Phone
                        UcStrCounterAndAccountVM.IsOwnerEnable = true;
                        UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false; //Debit Service Counter
                        UcStrCounterAndAccountVM.IsAccReqEnable = false; //Account Requested
                        UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false; //Debit Account
                        UcStrCounterAndAccountVM.IsDebitClientEnable = false; //Debit Agent
                        UcStrCounterAndAccountVM.IsStaffReqEnable = false; //Staff Requested
                        UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                        UcTravelPackageVM.IsEnable = false;
                        //Booking Date Fields
                        UcBookingDateVM.IsCancelVisible = true;
                        UcBookingDateVM.IsCancelDebitVisible = true;
                        UcBookingDateVM.IsCancelReasonEnable = true;
                        UcBookingDateVM.IsDebitDateEnable = false;
                        IsEnable = false;
                        IsPaymentMethod_DC = false;
                        IsReceiptShow = false;
                        IsEnableTotalAmt = false;

                        //Additional Expenses
                        UcBookingDateVM.IsExpenseDateEnable = false;

                        //Booking Details Fields
                        IsCurrencyEnable = false;
                        IsTicketCollEnable = false;
                        IsGridEnable = false;
                        UcApplyDate.IsEnable = false;

                        //Ticket collection:
                        IsCollected = false;
                        IsAdditionalEnable = true;
                        break;

                    case "UNQUALIFIED":
                    case "UQ":
                        //Service Counter and Account Fields
                        UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true; //Service Counter Requested
                        UcStrCounterAndAccountVM.IsDeptReqEnable = true; //Department Requested
                        UcStrCounterAndAccountVM.IsClientReqEnable = true; //Requested Agent
                        UcStrCounterAndAccountVM.IsAsstBookerEnable = true; //Assistant Booker
                        UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true; //Assistant Booker Phone
                        UcStrCounterAndAccountVM.IsOwnerEnable = true;
                        UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false; //Debit Service Counter
                        UcStrCounterAndAccountVM.IsAccReqEnable = false; //Account Requested
                        UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false; //Debit Account
                        UcStrCounterAndAccountVM.IsDebitClientEnable = false; //Debit Agent
                        UcStrCounterAndAccountVM.IsStaffReqEnable = false; //Staff Requested
                        UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                        UcTravelPackageVM.IsEnable = false;
                        //Booking Date Fields
                        UcBookingDateVM.IsCancelDebitVisible = false;
                        UcBookingDateVM.IsCancelReasonEnable = false;
                        UcBookingDateVM.IsExpenseDateEnable = false;
                        UcBookingDateVM.IsDebitDateEnable = false;
                        UcBookingDateVM.IsCancelVisible = false;

                        //Ticket collection:
                        IsCollected = false;

                        //Additional Expenses
                        UcBookingDateVM.IsExpenseDateEnable = false;

                        //Booking Details Fields
                        IsCurrencyEnable = false;
                        IsTicketCollEnable = false;
                        IsGridEnable = false;
                        UcApplyDate.IsEnable = false;
                        IsReceiptShow = false;
                        IsAdditionalEnable = true;
                        break;

                    case "CHANGE ORDER":
                    case "CO":
                        IsEnable = false;
                        IsPaymentMethod_DC = false;
                        IsReceiptShow = false;
                        IsEnableTotalAmt = false;
                        IsCurrencyEnable = true;
                        IsTicketCollEnable = false;
                        IsGridEnable = true;
                        UcStrCounterAndAccountVM.IsAsstBookerEnable = UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = UcStrCounterAndAccountVM.IsClientReqEnable = true;
                        UcStrCounterAndAccountVM.IsDebitClientEnable = UcStrCounterAndAccountVM.IsDeptReqEnable = UcStrCounterAndAccountVM.IsStaffReqEnable = true;
                        UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                        UcTravelPackageVM.IsEnable = false;
                        //Ticket collection:
                        IsCollected = false;
                        UcBookingDateVM.IsDebitDateEnable = false;
                        IsAdditionalEnable = true;
                        break;

                    case "DELETE":
                    case "DL":
                        IsucCounterEnable = false;
                        IsBookingEnable = false;
                        IsCollectionEnable = false;
                        IsClientEnable = false;
                        IsVoucherEnable = false;
                        IsAdditionalEnable = false;
                        IsRelatedDocumentEnable = false;
                        IsShowCopy = Visibility.Hidden;
                        break;

                    default:
                        break;
                }
                StatusText = GetStatusTextFromCode(Status);
            }
        }

        private void UpdateBookingByPassengerActions() {
            if (PassengerInfoListData != null && PassengerInfoListData.Count > 0) {
                if (PassengerInfoListData.Where(y => y.wStatus == "A") != null && PassengerInfoListData.ToList().FindAll(x => x.wPassengerBookingStatus == "RF" && x.wStatus == "A") != null && PassengerInfoListData.Where(y => y.wStatus == "A").Count() == PassengerInfoListData.Where(x => x.wPassengerBookingStatus == "RF" && x.wStatus == "A").Count()) {
                    Run_RefundCommand();
                }
            }
        }

        private bool ValidateBooking() {
            // validation for booking and private plane booking details
            if (!ValidateCommonBookingObject()) {
                return false;
            } else if (!ValidateVisaBookingObject()) {
                return false;
            }
            SetBookingDetailObject();
            return true;
        }

        private bool ValidateCommonBookingObject() {
            if (!ValidateAutoComplete()) return false;

            Int64 debitCounterRid;
            Int64 reqStrCounter;
            Int64 clientRequested;
            Int64 debitClientAccount;
            Int64 staffRequested;

            Int64.TryParse(UcStrCounterAndAccountVM.wDebitStrCounter, out debitCounterRid);
            Int64.TryParse(UcStrCounterAndAccountVM.wReqStrCounter, out reqStrCounter);
            Int64.TryParse(UcStrCounterAndAccountVM.wClientRequested, out clientRequested);
            Int64.TryParse(UcStrCounterAndAccountVM.wDebitClientAccount, out debitClientAccount);
            Int64.TryParse(UcStrCounterAndAccountVM.wStaffRequested, out staffRequested);

            if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDebitStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wVisaApplication, " " + Lang.wDebitServiceCounter)));
                return false;
            } else if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wReqStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wVisaApplication, " " + Lang.wStrCntRequestedForBooking)));
                return false;
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wVisaApplication, " " + Lang.wAccountRequest)));
                return false;
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wVisaApplication, " " + Lang.wDebitAccount)));
                return false;
            } else if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wCoordinator))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wVisaApplication, " " + Lang.wCoordinator)));
                return false;
            } else if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wUser))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wVisaApplication, " " + Lang.wUser)));
                return false;
            }
            //确认消费时要check確認戶主/授權人
            if (ActionBookingVisaDtlResultData?.pBookingVisaResult?.wBookingStatus == "C" && UcStrCounterAndAccountVM.UcAgentVM.AgentData?.wType == "AGENT" && string.IsNullOrEmpty(UcStrCounterAndAccountVM.cmbOwnerText)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wVisaApplication, " " + Lang.wAccOwnerAuthorizer)));
                return false;
            }
            string tempStatus = ActionBookingVisaDtlResultData?.pBookingVisaResult?.wBookingStatus ?? "P";
            if (tempStatus != "P" && tempStatus != "RF" && tempStatus != "UQ" && tempStatus != "CL") {
                if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDepartmentRequested))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wVisaApplication, " " + Lang.wDepReqForBooking)));
                    return false;
                }
                if ((!((!string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) ? Convert.ToInt64(UcTravelPackageVM.wTravePkgRid) : 0) > 0) && UcTravelPackageVM.IsUseTravelPackage)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wVisaApplication, " " + Lang.wTravelPackage)));
                    return false;
                }
                if (PaymentMethod == "GC" && tempStatus != "" && UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wVisaApplication, " " + Lang.wStaffReqForBooking)));
                    return false;
                }
            }

            if (UcTravelPackageVM.SelectedEventCode == null && !string.IsNullOrEmpty(UcTravelPackageVM.EventCodeText)) {
                if (UcTravelPackageVM.EventCodeLst?.Count > 0) {
                    if (UcTravelPackageVM.EventCodeLst.FirstOrDefault(obj => obj.Title == UcTravelPackageVM.EventCodeText) == null) {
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
                if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.StaffFollName) && UcStrCounterAndAccountVM.StaffFollLst?.Count > 0) {
                    if (UcStrCounterAndAccountVM.StaffFollLst.Count(obj => obj.wCName + obj.Ename == UcStrCounterAndAccountVM.StaffFollName) == 0) {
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
            //供應商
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
            //簽發地
            if (SelectedPlaceOfIssue == null) {
                if (!string.IsNullOrWhiteSpace(PlaceOfIssueName) && PlaceOfIssueLst?.Count > 0) {
                    if (PlaceOfIssueLst.Count(obj => obj.Title == PlaceOfIssueName) == 0) {
                        PlaceOfIssueName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgPlaceOfIssueError);
                        return false;
                    } else {
                        SelectedPlaceOfIssue = PlaceOfIssueLst.FirstOrDefault(dl => dl.Title == PlaceOfIssueName);
                    }
                } else if (!string.IsNullOrWhiteSpace(PlaceOfIssueName) && (PlaceOfIssueLst == null || PlaceOfIssueLst.Count == 0)) {
                    PlaceOfIssueName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgPlaceOfIssueError);
                    return false;
                }
            }
            //取票地點
            if (SelectedCollPoint == null) {
                if (!string.IsNullOrWhiteSpace(CollPointName) && CollectionPointList?.Count > 0) {
                    if (CollectionPointList.Count(obj => obj.Title == CollPointName) == 0) {
                        CollPointName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgCollectionPointError);
                        return false;
                    } else {
                        SelectedCollPoint = CollectionPointList.FirstOrDefault(dl => dl.Title == CollPointName);
                    }
                } else if (!string.IsNullOrWhiteSpace(CollPointName) && (CollectionPointList == null || CollectionPointList.Count == 0)) {
                    CollPointName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgCollectionPointError);
                    return false;
                }
            }

            return true;
        }

        private bool ValidateVisaBookingObject() {
            string tempStatus = ActionBookingVisaDtlResultData?.pBookingVisaResult?.wBookingStatus ?? "P";
            if (tempStatus != "P" && tempStatus != "CL" && tempStatus != "UQ" && tempStatus != "RF") {
                if (string.IsNullOrEmpty(PaymentMethod)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgPaymentMethodError));
                    return false;
                } else if (string.IsNullOrEmpty(ActionBookingVisaDtlResultData.pBookingVisaResult.wOrderNo)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingVisa, " " + Lang.wOrderNo)));
                    return false;
                } else if (ActionBookingVisaDtlResultData.pBookingVisaResult.wTravelAgencyRid < 1) {
                    ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.wBookingVisa, " " + Lang.msgSupplierError)));
                    return false;
                } else if (TotalAmount == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingVisa, " " + Lang.wTotalAmount)));
                    return false;
                }
                //If clicked on ticket collection

                if (ActionBookingVisaDtlResultData != null && ActionBookingVisaDtlResultData.pVisaCollectionResult != null && IsVisaCollected && string.IsNullOrWhiteSpace(ActionBookingVisaDtlResultData.pVisaCollectionResult.wCollRemark)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketCollection, " " + Lang.wRemarks)));
                    return false;
                }
                if (IsVisaCollected) {
                    if (string.IsNullOrWhiteSpace(ActionBookingVisaDtlResultData.pVisaCollectionResult.wTicCollPoint)) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingVisa, " " + Lang.wTicketCollectionPoint)));
                        return false;
                    }
                }
            }
            //所有客户都已经取消或退款
            //没有客户资料，set false
            bool isAllPassengerRefundOrCancel = this.PassengerInfoListData?.Any() == true && this.PassengerInfoListData.ToList().TrueForAll(item => (item.wPassengerBookingStatus == "RF" || item.wPassengerBookingStatus == "CL") && !string.IsNullOrWhiteSpace(item.wCancelReasonCd));
            //如果小单没有全部填写取消/退款原因，大单必填原因
            if (!isAllPassengerRefundOrCancel && !UcBookingDateVM.ValidateCancelStatus(ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus, Lang.wBookingVisa)) {
                return false;
            }

            if (!string.IsNullOrEmpty(PlaceOfIssueText)) {
                if (PlaceOfIssueLst?.Count > 0) {
                    if (PlaceOfIssueLst.FirstOrDefault(obj => obj.Title == PlaceOfIssueText) == null) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.msgPlaceOfIssueError));
                        return false;
                    }
                }
            }
            if (UcApplyDate.wDate == null) {
                UcApplyDate.wDate = DateTime.MinValue;
                UcApplyDate.wTime = DateTime.MinValue;
            }
            return true;
        }
        #endregion PRIVATE FUNCTIONS

        #region PUBLIC FUNCTIONS
        public void SetDefualtValue(ActionBookingVisaRt rt) {
            string tempStatus = rt.pBookingVisaResult?.wBookingStatus ?? "P";
            if (tempStatus == "P" || tempStatus == "UQ" || tempStatus == "RF" || tempStatus == "CL") {
                rt.pBookingResult.wReqDepartment = (rt.pBookingResult.wReqDepartment = rt.pBookingResult.wReqDepartment ?? "") == "" ? "0" : rt.pBookingResult.wReqDepartment;
                rt.pBookingVisaResult.wPaymentMethod = (rt.pBookingVisaResult.wPaymentMethod = rt.pBookingVisaResult.wPaymentMethod ?? "DA") == "" ? "DA" : rt.pBookingVisaResult.wPaymentMethod;
                rt.pBookingVisaResult.wOrderNo = (rt.pBookingVisaResult.wOrderNo = rt.pBookingVisaResult.wOrderNo ?? "0") == "" ? "0" : rt.pBookingVisaResult.wOrderNo;
                //rt.pBookingVisaResult.wTravelAgencyRid = rt.pBookingVisaResult.wTravelAgencyRid <= 0 ? 1 : rt.pBookingVisaResult.wTravelAgencyRid;
            }
        }
        #endregion PUBLIC FUNCTIONS
    }
}