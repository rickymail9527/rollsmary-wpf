using CRM.Booking.BookingReceipt;
using CRM.Booking.BookingService;
using CRM.Booking.Helper;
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
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace CRM.Booking.ViewModel {

    public class BookingShowTicketInfoDtlViewModel : BookingBase {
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
                __ucAdditionalExpensesLstVM.Cleanup();
            }
            if (__ucDebitDateVM != null) {
                __ucDebitDateVM.PropertyChanged -= UcDebitDateVM_PropertyChanged;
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
            if (__ucBookingRelatedExpTranLstVM != null) {
                __ucBookingRelatedExpTranLstVM.PropertyChanged -= UcBookingRelatedExpTranLstVM_PropertyChanged;
                __ucBookingRelatedExpTranLstVM.Cleanup();
                __ucBookingRelatedExpTranLstVM = null;
            }
            if (__ucDocumentLstVM != null)
                __ucDocumentLstVM.PropertyChanged -= UcDocumentLstViewModel_PropertyChanged;
            if (__ucCashTransferVM != null) {
                __ucCashTransferVM.PropertyChanged -= UcCashTransferVM_PropertyChanged;
                __ucCashTransferVM.Cleanup();
                __ucCashTransferVM = null;
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BookingShowTicketInfoDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private IBookingRepository __repository;
        private string __nonceGuid = string.Empty;
        private string __originalBookingStatus = string.Empty;
        private SetBookingResult __oldBookingResult;
        private GetBookingShowTicketResult __oldBookingShowTicketResult;
        private GetTicketCollectionResult __oldTicketCollectionResult;
        private ObservableCollection<SeteVoucherResult> __oldVoucherLst;
        private GetShow_BookingResult[] __shows;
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
                    __ucDocumentLstVM.PropertyChanged += UcDocumentLstViewModel_PropertyChanged;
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
                    __ucStrCounterAndAccountVM.PropertyChanged += UcStrCounterAndAccountVM_PropertyChanged;
                    __ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged += UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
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
                    __ucTaskSheetLstVM.PropertyChanged += UcTaskSheetLstViewModel_PropertyChanged;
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

        private ActionBookingShowTicketRt __actionBookingShowTicketResultData;
        public ActionBookingShowTicketRt ActionBookingShowTicketResultData {
            get { return __actionBookingShowTicketResultData; }
            set { Set(() => ActionBookingShowTicketResultData, ref __actionBookingShowTicketResultData, value); }
        }

        private AdditionalExpensesDetails __additionalExpense;
        public AdditionalExpensesDetails AdditionalExpense {
            get { return __additionalExpense; }
            set { Set(() => AdditionalExpense, ref __additionalExpense, value); }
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

        private bool __isEnableCurrency = true;
        public bool IsEnableCurrency {
            get { return __isEnableCurrency; }
            set { Set(() => IsEnableCurrency, ref __isEnableCurrency, value); }
        }

        private bool __isEnableExpAmount = true;
        public bool IsEnableExpAmount {
            get { return __isEnableExpAmount; }
            set { Set(() => IsEnableExpAmount, ref __isEnableExpAmount, value); }
        }

        private bool __isEnableOrderNo = true;
        public bool IsEnableOrderNo {
            get { return __isEnableOrderNo; }
            set { Set(() => IsEnableOrderNo, ref __isEnableOrderNo, value); }
        }

        private bool __isEnablePaymentMethod = true;
        public bool IsEnablePaymentMethod {
            get { return __isEnablePaymentMethod; }
            set { Set(() => IsEnablePaymentMethod, ref __isEnablePaymentMethod, value); }
        }

        private bool __isPaymentMethod_DC = true;
        public bool IsPaymentMethod_DC {
            get { return __isPaymentMethod_DC; }
            set { Set(() => IsPaymentMethod_DC, ref __isPaymentMethod_DC, value); }
        }

        private bool __isEnableShow = true;
        public bool IsEnableShow {
            get { return __isEnableShow; }
            set { Set(() => IsEnableShow, ref __isEnableShow, value); }
        }

        private bool __isEnableShowDateTime = true;
        public bool IsEnableShowDateTime {
            get { return __isEnableShowDateTime; }
            set { Set(() => IsEnableShowDateTime, ref __isEnableShowDateTime, value); }
        }

        private bool __isEnableSupplier = true;
        public bool IsEnableSupplier {
            get { return __isEnableSupplier; }
            set { Set(() => IsEnableSupplier, ref __isEnableSupplier, value); }
        }

        private bool __isEnableTicketCollected = true;
        public bool IsEnableTicketCollected {
            get { return __isEnableTicketCollected; }
            set { Set(() => IsEnableTicketCollected, ref __isEnableTicketCollected, value); }
        }

        private bool __isEnableTicketCollectionDateTime = true;
        public bool IsEnableTicketCollectionDateTime {
            get { return __isEnableTicketCollectionDateTime; }
            set { Set(() => IsEnableTicketCollectionDateTime, ref __isEnableTicketCollectionDateTime, value); }
        }

        private bool __isEnableTicketCollectionPoint = true;
        public bool IsEnableTicketCollectionPoint {
            get { return __isEnableTicketCollectionPoint; }
            set { Set(() => IsEnableTicketCollectionPoint, ref __isEnableTicketCollectionPoint, value); }
        }

        private bool __isEnableTicketCollectionRemark = true;
        public bool IsEnableTicketCollectionRemark {
            get { return __isEnableTicketCollectionRemark; }
            set { Set(() => IsEnableTicketCollectionRemark, ref __isEnableTicketCollectionRemark, value); }
        }

        private bool __isEnableTicketDetailReceiptNo = true;
        public bool IsEnableTicketDetailReceiptNo {
            get { return __isEnableTicketDetailReceiptNo; }
            set { Set(() => IsEnableTicketDetailReceiptNo, ref __isEnableTicketDetailReceiptNo, value); }
        }

        private bool __isEnableTicketDetailsGrid = true;
        public bool IsEnableTicketDetailsGrid {
            get { return __isEnableTicketDetailsGrid; }
            set {
                Set(() => IsEnableTicketDetailsGrid, ref __isEnableTicketDetailsGrid, value);
                BookingShowTicketLstTemp?.Foreach(item => item.IsQuantityEnable = value);
            }
        }

        private bool __isEnableTicketDetailsRemark = true;
        public bool IsEnableTicketDetailsRemark {
            get { return __isEnableTicketDetailsRemark; }
            set { Set(() => IsEnableTicketDetailsRemark, ref __isEnableTicketDetailsRemark, value); }
        }

        private bool __isEnableTotalAmount = true;
        public bool IsEnableTotalAmount {
            get { return __isEnableTotalAmount; }
            set { Set(() => IsEnableTotalAmount, ref __isEnableTotalAmount, value); }
        }

        private bool __isEnableTotalCost = true;
        public bool IsEnableTotalCost {
            get { return __isEnableTotalCost; }
            set { Set(() => IsEnableTotalCost, ref __isEnableTotalCost, value); }
        }

        private bool __isEnableTotalQuantity = true;
        public bool IsEnableTotalQuantity {
            get { return __isEnableTotalQuantity; }
            set { Set(() => IsEnableTotalQuantity, ref __isEnableTotalQuantity, value); }
        }

        private bool __isEnableTravelAgency = true;
        public bool IsEnableTravelAgency {
            get { return __isEnableTravelAgency; }
            set { Set(() => IsEnableTravelAgency, ref __isEnableTravelAgency, value); }
        }

        private bool __isEnableUseBlackCard = true;
        public bool IsEnableUseBlackCard {
            get { return __isEnableUseBlackCard; }
            set { Set(() => IsEnableUseBlackCard, ref __isEnableUseBlackCard, value); }
        }

        private bool __isEnableVoucherAddBtn = true;
        public bool IsEnableVoucherAddBtn {
            get { return __isEnableVoucherAddBtn; }
            set { Set(() => IsEnableVoucherAddBtn, ref __isEnableVoucherAddBtn, value); }
        }

        private bool __isEnableVoucherRemoveBtn = true;
        public bool IsEnableVoucherRemoveBtn {
            get { return __isEnableVoucherRemoveBtn; }
            set { Set(() => IsEnableVoucherRemoveBtn, ref __isEnableVoucherRemoveBtn, value); }
        }

        private bool __isFirstLoad;
        public bool IsFirstLoad {
            get { return __isFirstLoad; }
            set { Set(() => IsFirstLoad, ref __isFirstLoad, value); }
        }

        private bool __isHaveTicketEnabled;
        public bool IsHaveTicketEnabled {
            get { return __isHaveTicketEnabled; }
            set { Set(() => IsHaveTicketEnabled, ref __isHaveTicketEnabled, value); }
        }

        private bool __isInProgress;
        public bool IsInProgress {
            get { return __isInProgress; }
            set {
                Set(() => IsInProgress, ref __isInProgress, value);
                BookingShowTicketLstTemp?.Foreach(item => {
                    item.IsInProgress = value;
                    item.IsCostAndPriceEnable = (value && IsScalpedTicket);
                    item.IsCostEnable = (IsScalpedTicket);
                });

                if (IsFirstLoad) {
                    SetShowTicketValues();
                }
            }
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

        private bool __isScalpedTicket;
        public bool IsScalpedTicket {
            get { return __isScalpedTicket; }
            set {
                Set(() => IsScalpedTicket, ref __isScalpedTicket, value);
                BookingShowTicketLstTemp?.Foreach(item => {
                    item.IsScalpedTicket = value;
                    item.IsCostAndPriceEnable = (item.IsInProgress && item.IsScalpedTicket);
                    item.IsCostEnable = (item.IsScalpedTicket);
                    if (ActionBookingShowTicketResultData != null && ActionBookingShowTicketResultData.pShowTicketPriceLstResult != null && ActionBookingShowTicketResultData.pShowTicketPriceLstResult.Length > 0) {
                        var _item = ActionBookingShowTicketResultData.pShowTicketPriceLstResult.FirstOrDefault(s => s.wShowTicketPriceRid == item.wShowTicketPriceId);
                        if (_item != null) {
                            item.wAmount = item.IsScalpedTicket ? _item.wUpdatedAmount : _item.wAmount;
                            item.wCost = item.IsScalpedTicket ? _item.wUpdatedCost : _item.wCost;
                        }
                    }
                });

                CalculateTicketDetails();
            }
        }

        private bool __isShowExtraName;
        public bool IsShowExtraName {
            get { return __isShowExtraName; }
            set { Set(() => IsShowExtraName, ref __isShowExtraName, value); }
        }

        private bool __isShowFullDay;
        public bool IsShowFullDay {
            get { return __isShowFullDay; }
            set { Set(() => IsShowFullDay, ref __isShowFullDay, value); }
        }

        private bool __isTicketAmountChange;
        public bool IsTicketAmountChange {
            get { return __isTicketAmountChange; }
            set { Set(() => IsTicketAmountChange, ref __isTicketAmountChange, value); }
        }

        private bool __isTicketCollection;
        public bool IsTicketCollection {
            get { return __isTicketCollection; }
            set { Set(() => IsTicketCollection, ref __isTicketCollection, value); }
        }

        private bool __isTicketCollectionEnable = true;
        public bool IsTicketCollectionEnable {
            get { return __isTicketCollectionEnable; }
            set { Set(() => IsTicketCollectionEnable, ref __isTicketCollectionEnable, value); }
        }

        private bool __isTicketDetailEnable = true;
        public bool IsTicketDetailEnable {
            get { return __isTicketDetailEnable; }
            set { Set(() => IsTicketDetailEnable, ref __isTicketDetailEnable, value); }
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

        private char __wHaveTicket = 'N';
        public char wHaveTicket {
            get { return __wHaveTicket; }
            set {
                Set(() => wHaveTicket, ref __wHaveTicket, value);
                if (!this.IsInitState) {
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wGetTicketTime = value == 'Y' ? DateTime.Now : DateTime.MinValue;
                }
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
            set { Set(() => BookingResultData, ref __bookingResultData, value); }
        }

        private GetBookingShowTicketResult __bookingShowTicketResultData;
        public GetBookingShowTicketResult BookingShowTicketResultData {
            get { return __bookingShowTicketResultData; }
            set { Set(() => BookingShowTicketResultData, ref __bookingShowTicketResultData, value); }
        }

        private GetBookingShowTicketResult __getShowTicketBookingDetailsByPkgId;
        public GetBookingShowTicketResult GetShowTicketBookingDetailsByPkgId {
            get { return __getShowTicketBookingDetailsByPkgId ?? (__getShowTicketBookingDetailsByPkgId = new GetBookingShowTicketResult()); }
            set { Set(() => GetShowTicketBookingDetailsByPkgId, ref __getShowTicketBookingDetailsByPkgId, value); }
        }

        private GetDocumentByRefTable_ShareRt __getDocumentByRefTableRt;
        public GetDocumentByRefTable_ShareRt GetDocumentByRefTableRt {
            get { return __getDocumentByRefTableRt ?? (__getDocumentByRefTableRt = UcDocumentLstVM.GetDocumentByRefTableRt); }
        }

        private GetTaskSheetLst_Base_ShareRt __taskSheetLstRt;
        public GetTaskSheetLst_Base_ShareRt TaskSheetLstRt {
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstVM.TaskSheetLstRt); }
        }

        private GetTicketCollectionResult __ticketCollectionResultData;
        public GetTicketCollectionResult TicketCollectionResultData {
            get { return __ticketCollectionResultData; }
            set { Set(() => TicketCollectionResultData, ref __ticketCollectionResultData, value); }
        }

        private List<BookingShowTicketTemp> __BookingShowTicketLstTemp;
        public List<BookingShowTicketTemp> BookingShowTicketLstTemp {
            get { return __BookingShowTicketLstTemp; }
            set { Set(() => BookingShowTicketLstTemp, ref __BookingShowTicketLstTemp, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private long __additionalFee;
        public long AdditionalFee {
            get { return __additionalFee; }
            set { Set(() => AdditionalFee, ref __additionalFee, value); }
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

        private ObservableCollection<Option> __ticketChangeOptionLst;
        public ObservableCollection<Option> TicketChangeOptionLst {
            get { return __ticketChangeOptionLst; }
            set { Set(() => TicketChangeOptionLst, ref __ticketChangeOptionLst, value); }
        }

        private ObservableCollection<Option> __travelClassLst;
        public ObservableCollection<Option> TravelClassLst {
            get { return __travelClassLst; }
            set { Set(() => TravelClassLst, ref __travelClassLst, value); }
        }

        private ShowSuggestionProvider __showProvider;
        public ShowSuggestionProvider ShowProvider {
            get { return __showProvider; }
            set { Set(() => ShowProvider, ref __showProvider, value); }
        }


        private ObservableCollection<Option> __showLst;
        public ObservableCollection<Option> ShowLst {
            get { return __showLst; }
            set {
                Set(() => ShowLst, ref __showLst, value);
                this.ShowProvider = new ShowSuggestionProvider(value);
            }
        }

        private ShowTicketCollPointSuggestionProvider __tCPSuggestionProvider;
        public ShowTicketCollPointSuggestionProvider TCPSuggestionProvider {
            get { return __tCPSuggestionProvider; }
            set { Set(() => TCPSuggestionProvider, ref __tCPSuggestionProvider, value); }
        }

        private ObservableCollection<Option> __ticketCollectionPointLst;
        public ObservableCollection<Option> TicketCollectionPointLst {
            get { return __ticketCollectionPointLst; }
            set {
                Set(() => TicketCollectionPointLst, ref __ticketCollectionPointLst, value);
                this.TCPSuggestionProvider = new ShowTicketCollPointSuggestionProvider(value);
            }
        }

        private ShowTicketSupplierSuggestionProvider __supplierSuggestionProvider;
        public ShowTicketSupplierSuggestionProvider SupplierSuggestionProvider {
            get { return __supplierSuggestionProvider; }
            set { Set(() => SupplierSuggestionProvider, ref __supplierSuggestionProvider, value); }
        }

        private ObservableCollection<Option> __travelAgencyLst;
        public ObservableCollection<Option> TravelAgencyLst {
            get { return __travelAgencyLst; }
            set {
                Set(() => TravelAgencyLst, ref __travelAgencyLst, value);
                this.SupplierSuggestionProvider = new ShowTicketSupplierSuggestionProvider(value);
            }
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

        private Option __selectedCollPoint;
        public Option SelectedCollPoint {
            get { return __selectedCollPoint; }
            set {
                Set(() => SelectedCollPoint, ref __selectedCollPoint, value);
                if (ActionBookingShowTicketResultData != null && ActionBookingShowTicketResultData.pTicketCollectionResult != null) {
                    ActionBookingShowTicketResultData.pTicketCollectionResult.wTicCollPoint = value != null ? value.Key : string.Empty;
                    SelectedCollPointAddress = value != null ? value.wDescr : string.Empty;
                }
            }
        }

        private string __selectedCollPointAddress;
        public string SelectedCollPointAddress {
            get { return __selectedCollPointAddress; }
            set { Set(() => SelectedCollPointAddress, ref __selectedCollPointAddress, value); }
        }

        private Option __selectedShow;
        public Option SelectedShow {
            get { return __selectedShow; }
            set {
                Set(() => SelectedShow, ref __selectedShow, value);
                if (value != null) {
                    var _getShowResult = __shows?.FirstOrDefault(item => item.RowID.ToString() == value.Key);
                    if (_getShowResult != null) {
                        IsShowExtraName = _getShowResult.wIsExtraName == 'Y';
                        wOtherName = string.Empty;
                        if (ActionBookingShowTicketResultData != null && ActionBookingShowTicketResultData.pBookingShowTicketResult != null && _getShowResult.wSupplier > 0) {
                            ActionBookingShowTicketResultData.pBookingShowTicketResult.wTravelAgencyRid = _getShowResult.wSupplier;
                        }

                        if (__oldBookingShowTicketResult.wShowRid != ActionBookingShowTicketResultData.pBookingShowTicketResult.wShowRid || __oldBookingShowTicketResult.wShowRid == 0) {
                            ActionBookingShowTicketResultData.pBookingShowTicketResult.wHaveTicket = _getShowResult.wHaveTicket;
                        }

                        IsShowFullDay = _getShowResult.wIsFullDay == 'Y';
                        wHaveTicket = _getShowResult.wHaveTicket;
                        //預訂該表演時，直接default 該供應商
                        SelectedSupplier = TravelAgencyLst?.FirstOrDefault(item => item.Key == _getShowResult.wSupplier.ToString());
                    }
                }

                if (!IsFirstLoad) {
                    IsScalpedTicket = false;
                }
                SetShowTicketPriceGrid();
                //IsScalpedTicket = false;
                CalculateTicketDetails();
            }
        }

        private Option __selectedSupplier;
        public Option SelectedSupplier {
            get { return __selectedSupplier; }
            set {
                Set(() => SelectedSupplier, ref __selectedSupplier, value);
                if (ActionBookingShowTicketResultData?.pBookingShowTicketResult != null) {
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wTravelAgencyRid = !string.IsNullOrWhiteSpace(value?.Key) ? Convert.ToInt64(value.Key) : 0;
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

        private string __handleBy;
        public string HandleBy {
            get { return __handleBy; }
            set { Set(() => HandleBy, ref __handleBy, value); }
        }

        private string __paymentMethod;
        public string PaymentMethod {
            get { return __paymentMethod; }
            set {
                Set(() => PaymentMethod, ref __paymentMethod, value);
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wPaymentMethod = PaymentMethod;
                CalExpenceAmount();
                SetTotalExpenseAmt();

                if (PaymentMethod == "GC") {
                    IsVisPaymentMethod_GC = Visibility.Visible;
                    IsVisPaymentMethod_DC = Visibility.Collapsed;
                } else if (PaymentMethod == "DC") {
                    IsVisPaymentMethod_DC = Visibility.Visible;
                    IsVisPaymentMethod_GC = Visibility.Collapsed;
                } else {
                    IsVisPaymentMethod_GC = Visibility.Collapsed;
                    IsVisPaymentMethod_DC = Visibility.Collapsed;
                    ActionBookingShowTicketResultData.pBookingResult.wGiftReasonCd = "";
                }
            }
        }

        private string __status;
        public string Status {
            get { return __status; }
            set { Set(() => Status, ref __status, value); }
        }

        private string __statusName;
        public string StatusName {
            get { return __statusName; }
            set { Set(() => StatusName, ref __statusName, value); }
        }

        private string __wOtherName;
        public string wOtherName {
            get { return __wOtherName; }
            set { Set(() => wOtherName, ref __wOtherName, value); }
        }

        private string __supplierName;
        public string SupplierName {
            get { return __supplierName; }
            set { Set(() => SupplierName, ref __supplierName, value); }
        }

        private string __showTextName;
        public string ShowTextName {
            get { return __showTextName; }
            set { Set(() => ShowTextName, ref __showTextName, value); }
        }

        private string __collPointName;
        public string CollPointName {
            get { return __collPointName; }
            set { Set(() => CollPointName, ref __collPointName, value); }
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
        #endregion PROPERTY

        #region ICOMMAND
        private ICommand __addVoucherCmd;
        public ICommand AddVoucherCmd {
            get { return __addVoucherCmd ?? (__addVoucherCmd = new RelayCommand(() => AddVoucher())); }
        }

        private ICommand __openRelatedCashTransferCommand;
        public ICommand OpenRelatedCashTransferCommand {
            get { return __openRelatedCashTransferCommand ?? (__openRelatedCashTransferCommand = new RelayCommand(() => OpenRelatedCashTransfer())); }
        }

        private ICommand __removeVoucherCommand;
        public ICommand RemoveVoucherCommand {
            get { return __removeVoucherCommand ?? (__removeVoucherCommand = new RelayCommand<object>((param) => RemoveVoucher(param))); }
        }

        private ICommand __showTicketPriceQtyChange;
        public ICommand ShowTicketPriceQtyChange {
            get { return __showTicketPriceQtyChange ?? (__showTicketPriceQtyChange = new RelayCommand(() => ShowTicketPriceQtyChangeFn())); }
        }

        private ICommand __totalAmtChange;
        public ICommand TotalAmtChange {
            get { return __totalAmtChange ?? (__totalAmtChange = new RelayCommand(() => TotalAmtChangeFn())); }
        }

        private ICommand __copyOrder;
        public ICommand CopyOrder {
            get { return __copyOrder ?? (__copyOrder = new RelayCommand<object>((param) => CopyOrderData(param))); }
        }
        #endregion

        #region CONSTRUCTOR
        public BookingShowTicketInfoDtlViewModel(IBookingRepository repository) {
            __repository = repository;
            __oldBookingShowTicketResult = new GetBookingShowTicketResult();
            __oldVoucherLst = new ObservableCollection<SeteVoucherResult>();
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.BOOKINGSHOWTICKETDTL;
            ModuleTitle = "BOOKINGSHOWTICKETDTL";
            TitleName = Lang.typeBOOKINGSHOWTICKETDTL_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;
            this.IsFirstLoad = true;

            UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
            UcStrCounterAndAccountVM.IsUpdate = false;
            UcStrCounterAndAccountVM.LoadData(false);
            UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;
            UcStrCounterAndAccountVM.IsUpdate = false;
            UcStrCounterAndAccountVM.IsInitState = true;

            RemoveVoucherLstData = new ObservableCollection<SeteVoucherResult>();
            ActionBookingShowTicketResultData = new ActionBookingShowTicketRt() { bIp = LoginInfo.wCurrentIp };
            ActionBookingShowTicketResultData.pBookingShowTicketResult = new GetBookingShowTicketResult();
            ActionBookingShowTicketResultData.pBookingResult = new SetBookingResult();
            ActionBookingShowTicketResultData.pShowTicketPriceLstResult = new GetShowTicketPriceByBookingShowIdResult[0];
            ActionBookingShowTicketResultData.pTicketCollectionResult = new SetTicketCollectionResult();
            ActionBookingShowTicketResultData.pBookingShowTicketCollectionResult = new GetBookingShowTicketResult[0];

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

            if (ParamIn.bPageActionType?.ToString() == "ShowTicketTravelPackage") {
                if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                    EnableShowTicketsFieldsForTravelPkg();
                    IsInProgress = true;

                    var pkg = (ParamIn?.bData as ActionBookingTravelPackageRt);
                    if (pkg != null) {
                        UcTravelPackageVM.wTravePkgRid = pkg.pBookingTravelPackageResult.RowID.ToString();
                        ActionBookingShowTicketResultData.pBookingResult.wTravePkgRid = pkg.pBookingTravelPackageResult.RowID;
                        await LoadBookingDetailsByTravelPackage(pkg.pBookingResult);
                        BindDefaultData();
                    }

                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wShowDt = DateTime.Now;
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wGetTicketTime = DateTime.Now;
                    KeepOldValues();
                    KeepOldBookingObj();
                    StatusName = StatusLst.FirstOrDefault(x => x.Key == "P")?.Title;
                } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    await LoadShowTicketData();

                    //如果該條record是昨天createb，按金 = 0 ,訂單 = 處理中，按金日期= 昨天的日期，但今天再開的時候，就要自動update至今天的日期
                    if (BookingResultData?.wDepositAmt == 0 && BookingShowTicketResultData?.wBookingStatus == "P") {
                        BookingResultData.wDepositDebitDt = DateTime.Now.Date;
                        UcStrCounterAndAccountVM.wDepositDebitDate = DateTime.Now.Date;
                    }
                }
            } else {
                if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                    IsEnable = true;
                    UcStrCounterAndAccountVM.IsEnable = true;
                    UcDebitDateVM.IsEnable = true;
                    PaymentMethod = "DA";
                    Status = "P";
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wCurrCode = "HKD";
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wStatus = 'A';
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus = "P";
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wUseBlackCard = 'N';
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalQuantity = 0;
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wOrderNo = string.Empty;
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wShowDt = DateTime.Now;
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wGetTicketTime = DateTime.Now;

                    UcDebitDateVM.wExpenseDateTime = DateTime.Now;
                    BookingShowTicketResultData = new GetBookingShowTicketResult();
                    KeepOldBookingObj();
                    KeepOldValues();
                    StatusName = StatusLst.FirstOrDefault(x => x.Key == "P")?.Title;
                } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    //暂时隐藏
                    if (LoginInfo.RoleFunctionList.Any(x => x.wFunctionCd == FunctionCd && x.wActionType == "COPY" && x.wActionType != "MENU")) {
                        IsShowCopy = Visibility.Visible;
                    }

                    #region Booking Related Expenses Transaction
                    UcBookingRelatedExpTranVM.BookingRid = BookingShowTicketResultData.wBookingRid;
                    UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                    UcBookingRelatedExpTranVM.Status = 'A';
                    UcBookingRelatedExpTranVM.LoadData();
                    #endregion

                    UcCashTransferVM.BookingRid = BookingShowTicketResultData.wBookingRid;
                    await UcCashTransferVM.LoadData();

                    IsEnable = false;
                    UcStrCounterAndAccountVM.IsEnable = true;
                    await LoadShowTicketData();

                    //如果該條record是昨天createb，按金 = 0 ,訂單 = 處理中，按金日期= 昨天的日期，但今天再開的時候，就要自動update至今天的日期
                    if (BookingResultData?.wDepositAmt == 0 && BookingShowTicketResultData?.wBookingStatus == "P") {
                        BookingResultData.wDepositDebitDt = DateTime.Now.Date;
                        UcStrCounterAndAccountVM.wDepositDebitDate = DateTime.Now.Date;
                    }

                } else if (ParamIn.bActionType.Equals(ActionType.COPY)) {
                    IsEnable = true;
                    UcStrCounterAndAccountVM.IsEnable = true;
                    UcDebitDateVM.IsEnable = true;
                    Status = "P";
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus = "P";
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wStatus = 'A';
                    UcDebitDateVM.wExpenseDateTime = DateTime.Now;
                    BookingShowTicketResultData = new GetBookingShowTicketResult();
                    BookingResultData = new GetBookingResult();
                    ActionBookingShowTicketRt tempActionBookingShowTicketResultDataCopy = (ParamIn.bData as ActionBookingShowTicketRt);
                    if (tempActionBookingShowTicketResultDataCopy != null) {
                        //Load 场馆及户口
                        await LoadBookingDetailDataCopy(tempActionBookingShowTicketResultDataCopy);
                        //Load 预订资料
                        LoadShowTicketBookingDetailDataCopy(tempActionBookingShowTicketResultDataCopy);
                        //Load 取票地点
                        LoadTicketCollectionDataCopy(tempActionBookingShowTicketResultDataCopy);
                        //Load 旅游套票
                        if (tempActionBookingShowTicketResultDataCopy.pBookingResult != null) {
                            UcTravelPackageVM.wTravePkgRid = tempActionBookingShowTicketResultDataCopy.pBookingResult.wTravePkgRid.ToString();
                            UcTravelPackageVM.wEventCodeRid = tempActionBookingShowTicketResultDataCopy.pBookingResult.wEventCodeRid;
                            if (UcTravelPackageVM.EventCodeLst != null && UcTravelPackageVM.EventCodeLst.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0) {
                                UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.Where(obj => obj.Key == UcTravelPackageVM.wEventCodeRid.ToString()).FirstOrDefault();
                            }
                        }
                        //Load 门票 Grid
                        if (tempActionBookingShowTicketResultDataCopy.pShowTicketPriceLstResult != null) {
                            List<BookingShowTicketTemp> _lstTemp = new List<BookingShowTicketTemp>();
                            foreach (GetShowTicketPriceByBookingShowIdResult item in tempActionBookingShowTicketResultDataCopy.pShowTicketPriceLstResult) {
                                BookingShowTicketTemp _obj = new BookingShowTicketTemp(__repository);
                                _obj.wRowID = 0;
                                _obj.wQuantity = item.wQuantity;
                                _obj.wTicketType = item.wTicketType;
                                _obj.wShowTicketPriceId = item.wShowTicketPriceRid;
                                _obj.wCost = Convert.ToInt64(IsScalpedTicket ? item.wUpdatedCost : item.wCost);
                                _obj.wAmount = Convert.ToInt64(IsScalpedTicket ? item.wUpdatedAmount : item.wAmount);
                                _obj.IsInProgress = IsInProgress;
                                _obj.IsScalpedTicket = IsScalpedTicket;
                                _obj.IsCostAndPriceEnable = IsScalpedTicket && IsInProgress;
                                _obj.IsCostEnable = IsScalpedTicket;
                                _lstTemp.Add(_obj);
                            }
                            foreach (BookingShowTicketTemp item in _lstTemp) {
                                item.TempActionBookingShowTicketResultData = ActionBookingShowTicketResultData;
                                item.ChildBookingShowTicketLstTemp = _lstTemp;
                            }
                            BookingShowTicketLstTemp = _lstTemp;
                        }
                        //Load 票务资料
                        if (tempActionBookingShowTicketResultDataCopy.pBookingShowTicketResult != null) {
                            ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalQuantity = tempActionBookingShowTicketResultDataCopy.pBookingShowTicketResult.wTotalQuantity;
                            ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalAmt = tempActionBookingShowTicketResultDataCopy.pBookingShowTicketResult.wTotalAmt;
                            ActionBookingShowTicketResultData.pBookingShowTicketResult.wRemark = tempActionBookingShowTicketResultDataCopy.pBookingShowTicketResult.wRemark;
                            IsScalpedTicket = tempActionBookingShowTicketResultDataCopy.pBookingShowTicketResult.wScalpedTicket == 'Y' ? true : false;
                            wHaveTicket = tempActionBookingShowTicketResultDataCopy.pBookingShowTicketResult.wHaveTicket;
                            ActionBookingShowTicketResultData.pBookingShowTicketResult.wGetTicketTime = tempActionBookingShowTicketResultDataCopy.pBookingShowTicketResult.wGetTicketTime;
                            ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalCost = tempActionBookingShowTicketResultDataCopy.pBookingShowTicketResult.wTotalCost;
                            ActionBookingShowTicketResultData.pBookingShowTicketResult.wUseBlackCard = tempActionBookingShowTicketResultDataCopy.pBookingShowTicketResult.wUseBlackCard;
                            ActionBookingShowTicketResultData.pBookingShowTicketResult.wExpenseAmt = tempActionBookingShowTicketResultDataCopy.pBookingShowTicketResult.wExpenseAmt;
                        }
                    }
                    KeepOldBookingObj();
                    KeepOldValues();
                    StatusName = StatusLst.FirstOrDefault(x => x.Key == "P")?.Title;
                    ParamIn.bActionType = ActionType.INSERT;
                }
            }

            // SMS keep status for checking
            __originalBookingStatus = ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus;

            LockUnLockFields(ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus);
            if (ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus != null &&
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus.ToLower().Equals("rf")) {
                UcDebitDateVM.IsEnableCancelDebitDate = false;
            }


            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
                (string.Equals(this.BookingStatus, "P", StringComparison.OrdinalIgnoreCase) ||
                string.Equals(this.BookingStatus, "A", StringComparison.OrdinalIgnoreCase) ||
                string.Equals(this.BookingStatus, "I", StringComparison.OrdinalIgnoreCase)));

            if (ParamIn != null) {
                this.PageActionType = ParamIn.bActionType;

                if (UcStrCounterAndAccountVM != null)
                    UcStrCounterAndAccountVM.PageActionType = this.PageActionType;
            }

            if (ActionBookingShowTicketResultData?.pBookingShowTicketResult != null) {
                /*------- Status Management Comman Code Started ----*/
                IsCollected = ActionBookingShowTicketResultData.pTicketCollectionResult?.wIsCollected?.ToLower() == "true";

                TypeOfBooking = BookingType.SHOWTICKET;
                BookingStatus = ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus;
                UpdateActionBarStausButtonHandler();
                /*------- Status Management Comman Code Ended ----*/
            }

            if (TravelAgencyLst?.Count > 0 && ActionBookingShowTicketResultData?.pBookingShowTicketResult?.wTravelAgencyRid > 0)
                SelectedSupplier = TravelAgencyLst.FirstOrDefault(x => x.Key == ActionBookingShowTicketResultData.pBookingShowTicketResult.wTravelAgencyRid.ToString());

            if (PaymentMethod == "DC" && UcCashTransferVM?.CashTransferLst_UserControlData?.Count > 0)
                IsPaymentMethod_DC = false;

            if (!string.IsNullOrEmpty(TicketCollectionResultData?.wTicCollPoint)) {
                var _collPointLst = CRM.Share.Global.OptionLst.TicketCollectionPointLst.GetShowTicTicketCollectionPointLst("All");
                SelectedCollPoint = _collPointLst?.FirstOrDefault(item => item.Key == TicketCollectionResultData.wTicCollPoint);
            }

            base.Preload();

            UcStrCounterAndAccountVM.IsInitState = false;
            this.IsFirstLoad = false;
            this.IsInitState = false;
            this.IsBusy = false;
        }

        protected override void PreCheckUpdateActionBar() {

            if (ActionBookingShowTicketResultData.pTicketCollectionResult != null) {
                /*------- Status Management Comman Code Started ----*/
                if (TicketCollectionResultData?.wIsCollected == null)
                    IsCollected = false;
                else
                    IsCollected = true;

                TypeOfBooking = BookingType.SHOWTICKET;
                BookingStatus = ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus;
                /*------- Status Management Comman Code Ended ----*/
            }

            base.PreCheckUpdateActionBar();
            base.Set_CommandEnable();
            base.Set_CommandVisibilty();
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                if (__oldBookingShowTicketResult != null) {
                    if (__oldBookingShowTicketResult.wReceiptNo != ActionBookingShowTicketResultData.pBookingShowTicketResult.wReceiptNo ||
                        __oldBookingShowTicketResult.wOrderNo != ActionBookingShowTicketResultData.pBookingShowTicketResult.wOrderNo ||
                        __oldBookingShowTicketResult.wShowDt != ActionBookingShowTicketResultData.pBookingShowTicketResult.wShowDt ||
                        __oldBookingShowTicketResult.wTotalQuantity != ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalQuantity ||
                        __oldBookingShowTicketResult.wExpenseAmt != ActionBookingShowTicketResultData.pBookingShowTicketResult.wExpenseAmt ||
                        __oldBookingShowTicketResult.wRemark != ActionBookingShowTicketResultData.pBookingShowTicketResult.wRemark ||
                        __oldBookingShowTicketResult.wGetTicketTime != ActionBookingShowTicketResultData.pBookingShowTicketResult.wGetTicketTime ||
                        __oldBookingShowTicketResult.wCurrCode != ActionBookingShowTicketResultData.pBookingShowTicketResult.wCurrCode ||
                        __oldBookingShowTicketResult.wUseBlackCard != ActionBookingShowTicketResultData.pBookingShowTicketResult.wUseBlackCard)
                        IsDirty = true;
                }
            }
            if (!IsDirty) IsDirty = CompareTicketCollectionChanges();
            if (!IsDirty) IsDirty = CompareVoucherChanges();

            return base.Before_CloseCommand();
        }

        public override bool Before_SaveCommand() {
            // TODO: need to code add code for validation
            if (!ValidateShowBooking()) {
                return false;
            }

            string strStatus = ActionBookingShowTicketResultData?.pBookingShowTicketResult?.wBookingStatus ?? "P";
            if (strStatus == "C" && __originalBookingStatus != "C"
                && BookingResultData?.wDepositAmt > 0
                && Convert.ToDateTime(UcDebitDateVM.wDebitDate).Date != Convert.ToDateTime(UcStrCounterAndAccountVM.wDepositDebitDate).Date) {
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
                if (string.Equals(pFunctionCd, "VOUCHERLST") && ((string.IsNullOrEmpty(pRtn.bFunctionCd)) || (!pRtn.bFunctionCd.ToLower().Equals("additionalexpensedtl")))) {
                    AddVoucherLstData(pRtn);
                    if (VoucherLstData?.Count > 0) {
                        ActionBookingShowTicketResultData.pVoucherResult = VoucherLstData.ToArray();
                    }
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

                case "VOUCHERLST":
                    OnDeleteVoucherData(pParam.bData as SeteVoucherResult);
                    break;
            }
        }

        public override void Run_CancelCommand() {
            Status = "CL";
            BookingShowTicketResultData.wBookingStatus = Status;
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            StatusName = StatusLst.FirstOrDefault(x => x.Key == Status)?.Title;
            UcDebitDateVM.Status = Status;
            UcDebitDateVM.IsDebitDateEnable = false;
            UcDebitDateVM.IsExpenseDateEnable = true;
            UcDebitDateVM.wCancelDate = DateTime.Now.Date;
            UcDebitDateVM.IsCancelReasonEnable = true;

            //LockUnLockFields(Status);
            UcDebitDateVM.IsCancelDebitVisible = false;
            UcDebitDateVM.IsCancelVisible = true;

            base.Run_CancelCommand();
        }

        public override void Run_ConfirmPaymentCommand() {
            string tempStatus = ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus;
            string tempStatus1 = Status;
            Status = ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus = "C";
            if (ValidateCommonBookingObject() && ValidateShowBookingObject()) {
                BookingShowTicketResultData.wBookingStatus = "C";
                //取消按金金額
                UcStrCounterAndAccountVM.wDepositAmt = 0;
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                StatusName = StatusLst.FirstOrDefault(x => x.Key == Status)?.Title;
                //LockUnLockFields(Status);
                UcDebitDateVM.IsOtherReasonVisible = false;
                UcDebitDateVM.IsCancelVisible = false;
                base.Run_ConfirmPaymentCommand();
            } else {
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus = tempStatus;
                Status = tempStatus1;
            }
        }

        public override async void Run_DelCommand() {
            try {
                this.IsBusy = true;

                ActionBookingShowTicketResultData = new ActionBookingShowTicketRt() { bIp = LoginInfo.wCurrentIp };
                GetBookingShowTicketResult result = __oldBookingShowTicketResult;
                ActionBookingShowTicketRt _rt = new ActionBookingShowTicketRt();
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();
                ActionBookingShowTicketResultData.pBookingShowTicketResult = new GetBookingShowTicketResult();
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.RowID = result.RowID;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wUseBlackCard = 'A';
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wStatus = 'A';
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wHaveTicket = 'N';
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wOtherName = string.Empty;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wScalpedTicket = 'N';
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wIsShowFullDay = 'N';

                if (result.wBookingStatus == "C")
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus = "RF";
                else
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus = "CL";

                ActionBookingShowTicketResultData.pBookingShowTicketResult.wUpdBy = base.UpdateUserRid ?? 0;

                ActionBookingShowTicketResultData.pBookingResult = new BookingService.SetBookingResult();
                ActionBookingShowTicketResultData.pBookingResult.RowID = result.wBookingRid;
                ActionBookingShowTicketResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionBookingShowTicketResultData.pBookingResult.wCancelBy = base.UpdateUserRid ?? 0;

                ActionBookingShowTicketResultData.pBookingShowTicketCollectionResult = new List<GetBookingShowTicketResult>().ToArray();
                ActionBookingShowTicketResultData.pAdditionalExpenses = new List<AdditionalExpensesResult>().ToArray();
                ActionBookingShowTicketResultData.pShowTicketBookingInfoResult = new GetShowTicketBookingInfoByBookingIdResult();
                if (ActionBookingShowTicketResultData.pShowTicketBookingInfoResult.wStatus == '\0')
                    ActionBookingShowTicketResultData.pShowTicketBookingInfoResult.wStatus = 'A';
                if (ActionBookingShowTicketResultData.pShowTicketBookingInfoResult.wUseBlackCard == '\0')
                    ActionBookingShowTicketResultData.pShowTicketBookingInfoResult.wUseBlackCard = 'N';
                ActionBookingShowTicketResultData.pTicketCollectionResult = new SetTicketCollectionResult();
                ActionBookingShowTicketResultData.pVoucherResult = new List<SeteVoucherResult>().ToArray();
                this.LoadVoucherDataCallback(await Task.Factory.StartNew(() => LoadVoucherData(result.wBookingRid)));
                if (VoucherLstData != null && VoucherLstData.Count > 0) {
                    ActionBookingShowTicketResultData.pVoucherResult = VoucherLstData.ToArray();
                }
                _rt.pResult = ActionBookingShowTicketResultData;
                _rt.bActionType = 'D';
                ParamIn.bActionType = ActionType.DELETE;
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;

                var _rp = await Task.Factory.StartNew(() => __repository.ActionBookingShowTicket(_rt, ParamIn.bActionType));
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Show Booking Details", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    base.Run_DelCommand();
                    base.Run_CloseCommand();
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Show Ticket Booking", e.Message));
            } finally {
                this.IsBusy = false;
            }
        }

        public override void Run_RefundCommand() {
            Status = "RF";
            UcDebitDateVM.IsDebitDateEnable = false;
            UcDebitDateVM.IsExpenseDateEnable = true;
            UcDebitDateVM.IsCancelVisible = true;
            UcDebitDateVM.IsCancelDebitVisible = true;
            UcDebitDateVM.wCancelDate = DateTime.Now.Date;
            UcDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
            UcDebitDateVM.IsCancelReasonEnable = true;
            UcDebitDateVM.Status = Status;
            BookingShowTicketResultData.wBookingStatus = Status;
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            StatusName = StatusLst.FirstOrDefault(x => x.Key == Status)?.Title;
            //LockUnLockFields(Status);
            UcDebitDateVM.IsCancelVisible = true;
            UcDebitDateVM.IsCancelDebitVisible = true;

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

                ActionBookingShowTicketResultData.pTicketCollectionResult.wIsCollected = TicketCollectionResultData.wIsCollected;
                ActionBookingShowTicketResultData.pTicketCollectionResult.wCollDate = TicketCollectionResultData.wCollDate;
                ActionBookingShowTicketResultData.pTicketCollectionResult.wUpdBy = 0;
                ActionBookingShowTicketResultData.pTicketCollectionResult.wUpdDt = RollsMary.Share.Utils.Now;
                SelectedCollPoint = null;
                HandleBy = "";
            }


            base.Run_RefundCommand();
        }

        public async override void Run_SaveCommand() {
            if (!this.IsBusy) {
                try {
                    this.IsBusy = true;
                    if (await SaveShowBookingResults()) {
                        ResetActionBarStatusButton();
                        RemoveVoucherLstData.Clear();
                        BookingShowTicketResultData.wBookingStatus = Status;
                        IsFirstLoad = true;
                        SetShowTicketPriceGrid();
                        IsFirstLoad = false;
                        this.PreCheckUpdateActionBar();
                        LockUnLockFields(ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus);
                        if (ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus.ToLower().Equals("rf")) {
                            UcDebitDateVM.IsEnableCancelDebitDate = false;
                        }
                        UpdateActionBarStausButtonHandler();

                        base.Run_SaveCommand();
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Details", ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    this.IsBusy = false;
                }
            }
        }

        public override void Run_TicketCollectionCommand() {
            if (string.IsNullOrWhiteSpace(ActionBookingShowTicketResultData.pTicketCollectionResult.wTicCollPoint)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.ShowTicketBookingDetails, " " + Lang.wTicketCollectionPoint)));
            } else {
                UcDebitDateVM.Status = Status = "C";
                StatusName = StatusLst.FirstOrDefault(x => x.Key == Status)?.Title;
                IsTicketCollection = true;
                ActionBookingShowTicketResultData.pTicketCollectionResult.wIsCollected = "true";
                ActionBookingShowTicketResultData.pTicketCollectionResult.wCollDate = DateTime.Now;
                UcDebitDateVM.IsOtherReasonVisible = false;
                UcDebitDateVM.IsCancelDebitVisible = false;
                UcDebitDateVM.IsCancelVisible = false;
            }
            //LockUnLockFields(Status);
            base.Run_TicketCollectionCommand();
        }

        public override void Run_UnqualifiedCommand() {
            if (this.BookingResultData?.RowID > 0) {
                var result = new GetUnqualifiedResult {
                    wAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount,
                    wBookingRid = this.BookingResultData.RowID,
                    wBookingType = "eBooking"
                };
                ModelBase _param = new ModelBase() { bData = result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.BOOKINGSHOWTICKETDTL };
                CreatePopup(typeof(UnqualifiedDtlView), "", _param, true, ActionType.INSERT, true, false);
                if (_param.bRefNo == "UNQUILIFED" && _param.bRowID > 0) {
                    BookingShowTicketResultData.wUnqualifiedRid = _param.bRowID;
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wUnqualifiedRid = _param.bRowID;
                    Set_CommandEnable(CommandLst.Ext1Command, false);
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                    Set_CommandEnable(CommandLst.Ext3Command, false);

                    Status = "UQ";
                    BookingShowTicketResultData.wBookingStatus = Status;
                    UcStrCounterAndAccountVM.wDepositAmt = 0;
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    UcDebitDateVM.Status = Status;
                    StatusName = StatusLst.FirstOrDefault(x => x.Key == Status)?.Title;
                    UcDebitDateVM.IsDebitDateEnable = false;
                    UcDebitDateVM.IsExpenseDateEnable = true;
                    //LockUnLockFields(Status);
                    UcDebitDateVM.IsOtherReasonVisible = false;
                    UcDebitDateVM.IsCancelVisible = false;
                }
            }
        }

        #region Booking Receipt
        protected override long? BookingRefRid => this.BookingShowTicketResultData?.wBookingRid;

        protected override GetBookingReceiptRt GetBookingReceiptRt() {
            //只有第一行數據顯示日期、服務類型、編號
            int i = 0;
            return new GetBookingReceiptRt {
                FunctionCd = this.FunctionCd,
                CustomerName = this.UcStrCounterAndAccountVM.wOwnerName,
                CustomerPhone = this.UcStrCounterAndAccountVM.wOwnerAuthTelephone,
                CreateUsrName = this.BookingShowTicketResultData.wCreatedByCName,
                ReceitNo = this.BookingShowTicketResultData.wRefNo,//發票單號為eBooking.wRefNo
                CurrencyType = this.BookingShowTicketResultData.wCurrCode,
                PayMethod = this.PaymentMethodLst.FirstOrDefault(item => item.Key == this.PaymentMethod)?.Title?.Replace($"{this.PaymentMethod} - ", ""),
                Bookings = this.BookingShowTicketLstTemp?.Where(item => item.wQuantity > 0).Select(item => {
                    i++;
                    return new BookingRt {
                        BookingRid = this.BookingRefRid,
                        BookingRefNo = i == 1 ? this.BookingShowTicketResultData.wRefNo : null,
                        BookingType = i == 1 ? Lang.wShow : null,
                        UnitPrice = item.wAmount,
                        Quantity = item.wQuantity,
                        DebitDate = i == 1 ? this.UcDebitDateVM.wDebitDate : null,
                        Contents = new BookingShowTicketInfo[] {
                            new BookingShowTicketInfo {
                                BookerName = this.UcStrCounterAndAccountVM.wOwnerName,
                                ShowName = this.ShowLst.FirstOrDefault(show => show.Key == this.SelectedShow.Key)?.Title,
                                TicketType = item.wTicketType,
                                ShowTime = ActionBookingShowTicketResultData.pBookingShowTicketResult.wShowDt
                            }
                        }
                    };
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

        private void UcExpenseDateTime_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDateViewModel" + "_" + e.PropertyName);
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

        private void UcTaskSheetLstViewModel_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcTaskSheetLstViewModel" + "_" + e.PropertyName);
        }

        private void UcTravelPackageVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "IsUseTravelPackage":
                    if (ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus == null || ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus == "P") {
                        if (__ucTravelPackageVM.IsUseTravelPackage) {
                            PaymentMethod = "TP";
                            ActionBookingShowTicketResultData.pBookingShowTicketResult.wExpenseAmt = 0;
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
                ObservableCollection<Option> _giftReasonLst = null;
                ObservableCollection<Option> _showList = null;
                ObservableCollection<Option> _travelAgencyList = null;
                ObservableCollection<Option> _ticketCollectionPointList = null;
                ObservableCollection<Option> _statusLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _paymentMethodLst = Utils.GetLookupList("PAYMENT_TYPE"),
                        () => _currencyLst = Utils.GetLookupList("CURRENCY"),
                        () => _giftReasonLst = Utils.GetLookupList(CRMConstant.GiftReason),
                        () => _statusLst = Utils.GetLookupList("PERFORMANCE_TICKET_STATUS", true, false),
                        () => _showList = this.LoadShows(),
                        () => _travelAgencyList = this.LoadTravelAgency(),
                        () => _ticketCollectionPointList = this.LoadTicketCollectionPoint());
                });

                PaymentMethodLst = _paymentMethodLst;
                CurrencyLst = _currencyLst;
                StatusLst = _statusLst;
                GiftReasonLst = _giftReasonLst;
                ShowLst = _showList;
                TravelAgencyLst = _travelAgencyList;
                TicketCollectionPointLst = _ticketCollectionPointList;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Show Ticket Details", ParamIn.bActionType.ToString(), e.Message));
            }
        }

        private ObservableCollection<Option> LoadShows() {
            var _showLst = new ObservableCollection<Option>();

            var _rt = new GetShowRt() {
                pwName = "",
                pwStatus = "",
                bPageNum = 1,
                bPageSize = int.MaxValue,
                pLangcd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetShow(_rt);
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                this.__shows = _rp.wLst;
                _showLst.AddRange(_rp.wLst.Select(item => new Option { Title = item.wName, Key = item.RowID.ToString() }));
            }

            return _showLst;
        }

        private ObservableCollection<Option> LoadTravelAgency() {
            var _travelAgencyLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = " " } };

            var _rt = new GetTravelAgencyListRt() {
                pStatus = 'A',
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetTravelAgencyList(_rt);
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0)
                _travelAgencyLst.AddRange(_rp.wLst.Where(item => item.wIsShowTic == 'Y').Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));

            return _travelAgencyLst;
        }

        private ObservableCollection<Option> LoadTicketCollectionPoint() {
            return CRM.Share.Global.OptionLst.TicketCollectionPointLst.GetShowTicTicketCollectionPointLst("A");
        }

        private async Task<bool> LoadData(long pBookingRid) {
            bool hasError = false;

            if (pBookingRid > 0) {
                try {
                    GetBookingRp _bookingRp = null;
                    GetBookingShowTicketRp _showTicketRp = null;

                    await Task.Factory.StartNew(() => {
                        Parallel.Invoke(
                            () => _bookingRp = LoadBookingData(pBookingRid),
                            () => _showTicketRp = LoadBookingShowTicketData(pBookingRid));
                    });

                    if (!hasError)
                        hasError = this.LoadBookingDataCallback(_bookingRp);

                    if (!hasError)
                        hasError = this.LoadBookingShowTicketDataCallback(_showTicketRp);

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

        private async Task LoadBookingRelatedData(long pBookingRid) {
            GeteVoucherRp _voucherRp = null;
            GetTicketCollectionRp _tcpRp = null;
            GetAdditionalExpenseByBookingRidRp _addExpRp = null;

            await Task.Factory.StartNew(() => {
                Parallel.Invoke(
                    () => _voucherRp = this.LoadVoucherData(pBookingRid),
                    () => _tcpRp = this.LoadTicketCollectionData(pBookingRid),
                    () => _addExpRp = this.LoadAdditionalExpenseData(pBookingRid));
            });

            this.LoadVoucherDataCallback(_voucherRp);
            this.LoadTicketCollectionDataCallback(_tcpRp);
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

        private GetBookingShowTicketRp LoadBookingShowTicketData(long pBookingRid) {
            var _rt = new GetBookingShowTicketRt() {
                pBookingRid = ParamIn.bRowID,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetShowTicketBooking(_rt);
        }

        private bool LoadBookingShowTicketDataCallback(GetBookingShowTicketRp _rp) {
            bool hasError = true;
            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        BookingShowTicketResultData = _rp.wLst.First(); // eBookingFerry Record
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
            var _rt = new GetTicketCollectionRt() {
                pwBookingRid = pBookingRid,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetTicketCollection(_rt);
        }

        private void LoadTicketCollectionDataCallback(GetTicketCollectionRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                TicketCollectionResultData = _rp.wLst.FirstOrDefault();

                ActionBookingShowTicketResultData.pTicketCollectionResult.RowID = TicketCollectionResultData.RowID;
                ActionBookingShowTicketResultData.pTicketCollectionResult.wBookingRid = TicketCollectionResultData.wBookingRid;
                ActionBookingShowTicketResultData.pTicketCollectionResult.wTicCollPoint = TicketCollectionResultData.wTicCollPoint;

                ActionBookingShowTicketResultData.pTicketCollectionResult.wCollDate = TicketCollectionResultData.wCollDate;
                ActionBookingShowTicketResultData.pTicketCollectionResult.wIsCollected = TicketCollectionResultData.wIsCollected;
                ActionBookingShowTicketResultData.pTicketCollectionResult.wCollStaff = TicketCollectionResultData.wCollStaff;
                ActionBookingShowTicketResultData.pTicketCollectionResult.wCollRemark = TicketCollectionResultData.wCollRemark;

                if (!string.IsNullOrEmpty(TicketCollectionResultData.wTicCollPoint) && TicketCollectionPointLst?.Count > 0)
                    SelectedCollPoint = TicketCollectionPointLst.FirstOrDefault(item => item.Key == TicketCollectionResultData.wTicCollPoint);

                HandleBy = TicketCollectionResultData.wCollStaff;
                __oldTicketCollectionResult = (GetTicketCollectionResult)RollsMary.Share.Utils.CloneObject(TicketCollectionResultData);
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
                    wUpdDt = item.wUpdDt
                }));
            } else {
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();
            }

            __oldVoucherLst = new ObservableCollection<SeteVoucherResult>(VoucherLstData);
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
                    addExpInfo.wCurrencyName = item.wCurrencyName;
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
                    addExpInfo.wSpaRid = Convert.ToInt64(item.wSpaRid);
                    addExpInfo.wRestaurantRid = Convert.ToInt64(item.wRestaurantRid);
                    addExpInfo.wOtherReason = (item.wOtherReason == null ? string.Empty : item.wOtherReason);
                    addExpInfo.wTravelAgencyRid = Convert.ToInt64(item.wTravelAgencyRid);
                    if (item.wBookingStatus == "CL" || item.wBookingStatus == "RF") {
                        addExpInfo.wCancelReason = item.wCancelReasonCd;
                        addExpInfo.wCancelDt = item.wCancelDt == null ? DateTime.MinValue : Convert.ToDateTime(item.wCancelDt);
                        addExpInfo.wCancelDebitDt = item.wCancelDebitDt == null ? DateTime.MinValue : Convert.ToDateTime(item.wCancelDebitDt);
                    }

                    addExpInfo.wRefNo = item.wRefNo;
                    addExpInfo.wBookingRefRid = item.wBookingRefRid;
                    addExpInfo.pAdditionalExpensesServiceCounter = await GetAdditionalExpenseServiceCounterDetails(item.wBookingRefRid);
                    addExpInfo.wDebitServiceCounter = UcStrCounterAndAccountVM.wDebitStrCounter;
                    addExpInfo.pVoucherList = Utils.GetVoucherLst(await Task.Factory.StartNew(() => this.LoadVoucherData(addExpInfo.wBookingRefRid)));
                    addExpLst.Add(addExpInfo);
                }

                UcAdditionalExpensesLstVM.AdditionalExpensesList = addExpLst;
            }

            SetAdditionalFee();
            ShowAddionalExpInProgressMsg();
        }

        private async Task<AdditionalExpenseServiceCounter> GetAdditionalExpenseServiceCounterDetails(long pBookingRefRid) {
            var addExpServiceCounter = new AdditionalExpenseServiceCounter();

            if (pBookingRefRid > 0) {
                var _rp = await Task.Factory.StartNew(() => LoadBookingData(pBookingRefRid));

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

        private async Task LoadShowTicketData() {
            GetDocumentByRefTableRt.pRefRID = BookingShowTicketResultData.wBookingRid;
            GetDocumentByRefTableRt.pRefTable = "eBooking";
            UcStrCounterAndAccountVM.IsEditMode = true;
            Status = BookingShowTicketResultData.wBookingStatus;
            TotalAmount = BookingShowTicketResultData.wTotalAmt;
            //// Main Booking
            await LoadBookingDetailData();
            PaymentMethod = BookingShowTicketResultData.wPaymentMethod;
            ActionBookingShowTicketResultData.pBookingResult.wGiftReasonCd = BookingResultData.wGiftReasonCd;

            UpdateShowTicketBookingDetailData(BookingShowTicketResultData);

            //Conditionally lock/unlock controls
            StatusName = StatusLst.FirstOrDefault(x => x.Key == ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus.ToString())?.Title;
            if (BookingResultData.wCancelDt != null || BookingResultData.wCancelReasonCd != null) {
                UcDebitDateVM.wCancelDate = (DateTime)BookingResultData.wCancelDt;
                if (BookingResultData.wCancelDebitDt != null)
                    UcDebitDateVM.wCancelDebitDate = (DateTime)BookingResultData.wCancelDebitDt;
                UcDebitDateVM.wCancelReason = BookingResultData.wCancelReasonCd;
                UcDebitDateVM.wOtherReason = BookingResultData.wOtherReason;
            }

            //UC TaskSheetLst
            if (BookingResultData.RowID > 0) {
                IsVisAddMode = Visibility.Visible;
                TaskSheetLstRt.pRelatedRid = BookingResultData.RowID;
                TaskSheetLstRt.pRelatedType = "eBooking";
            }
            KeepOldValues();
        }

        private async void LoadTicketCollectionDataByPkg(GetBookingShowTicketResult objTravelPackage) {
            try {
                if (objTravelPackage != null && objTravelPackage.wBookingRid > 0) {
                    GetTicketCollectionRp _ticketCollection = await __repository.GetTicketCollectionAsync(new GetTicketCollectionRt() { pwBookingRid = objTravelPackage.wBookingRid, bIp = LoginInfo.wCurrentIp });
                    if (_ticketCollection.wRecordCount > 0) {
                        TicketCollectionResultData = _ticketCollection.wLst.FirstOrDefault();
                        ActionBookingShowTicketResultData.pTicketCollectionResult.wTicCollPoint = TicketCollectionResultData.wTicCollPoint;
                        if (!string.IsNullOrEmpty(TicketCollectionResultData.wTicCollPoint) && TicketCollectionPointLst != null && TicketCollectionPointLst.Count > 0) {
                            SelectedCollPoint = TicketCollectionPointLst.Where(dl => dl.Key == TicketCollectionResultData.wTicCollPoint).FirstOrDefault();
                        }
                        ActionBookingShowTicketResultData.pTicketCollectionResult.wCollDate = TicketCollectionResultData.wCollDate;
                        ActionBookingShowTicketResultData.pTicketCollectionResult.wIsCollected = TicketCollectionResultData.wIsCollected;
                        ActionBookingShowTicketResultData.pTicketCollectionResult.wCollStaff = TicketCollectionResultData.wCollStaff;
                        ActionBookingShowTicketResultData.pTicketCollectionResult.wCollRemark = TicketCollectionResultData.wCollRemark;
                        HandleBy = TicketCollectionResultData.wCollStaff;
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Show Ticket Details", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private async Task<bool> SaveShowBookingResults() {
            this.SetBookingDetailObject();
            //获取扣數櫃台的貨幣
            ActionBookingShowTicketResultData.pBookingShowTicketResult.wCurrCode = this.GetDebitCounterCurrrCode(ActionBookingShowTicketResultData.pBookingResult.wDebitCounterRid);
            ActionBookingShowTicketRt _rt = new ActionBookingShowTicketRt();
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                SetBookingActivityLogForUpdate();
                if (RemoveVoucherLstData?.Count > 0)
                    VoucherLstData.AddRange(RemoveVoucherLstData);

                if (Status != null)
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus = Status;

                if (new[] { "CL", "RF", "UQ" }.Contains(ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus))
                    VoucherLstData.Foreach(c => c.wStatus = "T");

                ActionBookingShowTicketResultData.pVoucherResult = VoucherLstData?.ToArray();
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wShowRid = SelectedShow == null ? -1 : Convert.ToInt64(SelectedShow.Key);//IS NULL  SET DEFAULT VALUE
                ActionBookingShowTicketResultData.pAdditionalExpenseServiceCounter = null;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wUpdDt = RollsMary.Share.Utils.Now;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wCrtDt = UcDebitDateVM.UcUpdatedbyVM.wCreateDate.HasValue ? UcDebitDateVM.UcUpdatedbyVM.wCreateDate.Value : RollsMary.Share.Utils.Now;
                ActionBookingShowTicketResultData.pAdditionalExpenses = null;
            } else {
                // Booking
                ActionBookingShowTicketResultData.pBookingResult.wCrtDt = RollsMary.Share.Utils.Now;
                ActionBookingShowTicketResultData.pBookingResult.wCrtBy = base.UpdateUserRid ?? 0;
                ActionBookingShowTicketResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionBookingShowTicketResultData.pBookingResult.wUpdDt = RollsMary.Share.Utils.Now;

                ActionBookingShowTicketResultData.pBookingShowTicketResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wCrtBy = base.UpdateUserRid ?? 0;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wCrtDt = RollsMary.Share.Utils.Now;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wUpdDt = RollsMary.Share.Utils.Now;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wShowRid = SelectedShow == null ? -1 : Convert.ToInt64(SelectedShow.Key);//IS NULL  SET DEFAULT VALUE
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus = Status = "P";
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wSupplier = string.Empty;
            }

            ActionBookingShowTicketResultData.pBookingShowTicketResult.wRemark = string.IsNullOrWhiteSpace(ActionBookingShowTicketResultData.pBookingShowTicketResult.wRemark) ? string.Empty : ActionBookingShowTicketResultData.pBookingShowTicketResult.wRemark;
            ActionBookingShowTicketResultData.pBookingShowTicketResult.wPaymentMethod = PaymentMethod;
            ActionBookingShowTicketResultData.pBookingShowTicketResult.wScalpedTicket = IsScalpedTicket ? 'Y' : 'N';
            ActionBookingShowTicketResultData.pBookingShowTicketResult.wIsShowFullDay = 'N';
            ActionBookingShowTicketResultData.pBookingShowTicketResult.wHaveTicket = wHaveTicket;

            if (ActionBookingShowTicketResultData.pBookingShowTicketResult.wHaveTicket == '\0')
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wHaveTicket = 'N';
            if (!string.IsNullOrWhiteSpace(ActionBookingShowTicketResultData.pBookingShowTicketResult.wReceiptNo))
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wReceiptNo = ActionBookingShowTicketResultData.pBookingShowTicketResult.wReceiptNo;
            else
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wReceiptNo = string.Empty;
            if (!string.IsNullOrWhiteSpace(wOtherName))
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wOtherName = wOtherName;
            else
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wOtherName = string.Empty;
            ActionBookingShowTicketResultData.pBookingShowTicketResult.wGetTicketTime = (DateTime)(ActionBookingShowTicketResultData.pBookingShowTicketResult.wGetTicketTime == null ? DateTime.MinValue : ActionBookingShowTicketResultData.pBookingShowTicketResult.wGetTicketTime);
            ActionBookingShowTicketResultData.pAdditionalExpenses = SetAdditionalExpensesList();

            // 消費按金, 容許先未有門票明細
            if (BookingShowTicketLstTemp != null) {
                ActionBookingShowTicketResultData.pShowTicketPriceLstResult = (from q in BookingShowTicketLstTemp
                                                                               select new GetShowTicketPriceByBookingShowIdResult() {
                                                                                   wAmount = q.wAmount,
                                                                                   wBookingShowRid = ActionBookingShowTicketResultData.pBookingShowTicketResult.RowID,
                                                                                   wShowTicketPriceRid = q.wShowTicketPriceId,
                                                                                   wCost = q.wCost,
                                                                                   wQuantity = q.wQuantity
                                                                               }).ToArray();
            }

            _rt.pResult = ActionBookingShowTicketResultData;
            _rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
            _rt.bMainCompNo = LoginInfo.wCompMainNo;
            _rt.bNonceToken = Guid.NewGuid().ToString();
            _rt.bIp = LoginInfo.wCurrentIp;

            ActionBookingShowTicketResultData.pTicketCollectionResult.wUpdBy = base.UpdateUserRid ?? 0;

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if (TicketCollectionResultData != null) {
                    ActionBookingShowTicketResultData.pTicketCollectionResult.RowID = TicketCollectionResultData.RowID;
                    ActionBookingShowTicketResultData.pTicketCollectionResult.wBookingRid = TicketCollectionResultData.wBookingRid;
                    ActionBookingShowTicketResultData.pTicketCollectionResult.wSeqNo = TicketCollectionResultData.wSeqNo;
                    ActionBookingShowTicketResultData.pTicketCollectionResult.wCrtBy = TicketCollectionResultData.wCrtBy;
                    ActionBookingShowTicketResultData.pTicketCollectionResult.wUpdDt = RollsMary.Share.Utils.Now;
                }
            }
            SetDefualtValue(_rt);

            //datime 转string 转到WCF 解决时区
            _rt.pResult.pBookingResult.wCancelDate = _rt.pResult.pBookingResult.wCancelDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
            _rt.pResult.pBookingResult.wDepositDebitDate = _rt.pResult.pBookingResult.wDepositDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
            _rt.pResult.pBookingResult.wCancelDebitDate = _rt.pResult.pBookingResult.wCancelDebitDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
            _rt.pResult.pBookingResult.wDebitDate = _rt.pResult.pBookingResult.wDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
            _rt.pResult.pBookingResult.wExpDateTime = _rt.pResult.pBookingResult.wExpDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
            _rt.pResult.pBookingShowTicketResult.wGetTicketDateTime = _rt.pResult.pBookingShowTicketResult.wGetTicketTime.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
            _rt.pResult.pBookingShowTicketResult.wShowDateTime = _rt.pResult.pBookingShowTicketResult.wShowDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
            if (_rt.pResult.pTicketCollectionResult != null)
                _rt.pResult.pTicketCollectionResult.wCollDateTime = _rt.pResult.pTicketCollectionResult.wCollDate?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);

            var _rp = await Task.Factory.StartNew(() => __repository.ActionBookingShowTicket(_rt, ParamIn.bActionType));
            if (!_rp.msg.Equals("OK")) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Details", ParamIn.bActionType.ToString(), _rp.msg));
                return false;
            }

            IsInitState = true;
            if (ActionBookingShowTicketResultData?.pBookingShowTicketResult != null)
                BookingStatus = ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus;

            ShowMessage(DialogType.Information, Lang.booking_Show_Save_Success);
            IsVisAddMode = Visibility.Visible;

            TaskSheetLstRt.pRelatedRid = (long)_rp.wBookingRid;
            TaskSheetLstRt.pRelatedType = "eBooking";

            GetDocumentByRefTableRt.pRefRID = _rp.wBookingRid;
            GetDocumentByRefTableRt.pRefTable = "eBooking";

            #region Booking Related Expenses Transaction
            UcBookingRelatedExpTranVM.BookingRid = _rp.wBookingRid;
            UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
            UcBookingRelatedExpTranVM.Status = 'A';
            UcBookingRelatedExpTranVM.LoadData();
            #endregion

            UcCashTransferVM.BookingRid = _rp.wBookingRid;
            await UcCashTransferVM.LoadData();

            LockUnLockFields(ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus);
            this.LoadBookingDataCallback(await Task.Factory.StartNew(() => this.LoadBookingData(_rp.wBookingRid)));

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {

                await this.LoadBookingRelatedData(_rp.wBookingRid);

                ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingRid = BookingShowTicketResultData.wBookingRid;

                // Send SMS
                //----------------------------------------------------------
                if ((ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus != __originalBookingStatus &&
                    ActionBookingShowTicketResultData.pTicketCollectionResult.wIsCollected != "true" &&
                    (ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus == "C" ||
                     ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus == "RF") ||
                     (IsTicketCollection && ActionBookingShowTicketResultData.pTicketCollectionResult.wIsCollected == "true")
                     )) {
                    string _smsTemplateType = "";
                    if (IsTicketCollection && ActionBookingShowTicketResultData.pTicketCollectionResult.wIsCollected == "true")
                        _smsTemplateType = SMSTemplateType.SMS_CRM_SHOWBOOKING_REMIND;
                    else if (ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus == "C")
                        _smsTemplateType = SMSTemplateType.SMS_CRM_SHOWBOOKING;
                    else if (ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus == "RF")
                        _smsTemplateType = SMSTemplateType.SMS_CRM_SHOWBOOKING_REFUND;

                    try {
                        CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                            bPageActionType = _smsTemplateType,
                            bRowID = BookingShowTicketResultData.wBookingRid,
                            bRefNo = "SMS_CRM_SHOWBOOKING",
                            bGuid = __nonceGuid
                        }, true);

                        __originalBookingStatus = ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus;
                    } catch (Exception ex) {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), ex.Message));
                    }
                }
                KeepOldValues();
                KeepOldBookingObj();
            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                BookingShowTicketResultData.RowID = _rp.wBookingShowRid;
                BookingShowTicketResultData.wBookingRid = _rp.wBookingRid;
                BookingShowTicketResultData.wOrderNo = ActionBookingShowTicketResultData.pBookingShowTicketResult.wOrderNo;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.RowID = _rp.wBookingShowRid;
                StatusName = StatusLst.FirstOrDefault(x => x.Key == ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus.ToString())?.Title;

                //this.LoadBookingDataCallback(await Task.Factory.StartNew(() => this.LoadBookingData(BookingShowTicketResultData.wBookingRid)));
                this.LoadTicketCollectionDataCallback(await Task.Factory.StartNew(() => LoadTicketCollectionData(_rp.wBookingRid)));

                await LoadBookingDetailData();
                PaymentMethod = ActionBookingShowTicketResultData.pBookingShowTicketResult.wPaymentMethod;

                ParamIn.bActionType = ActionType.UPDATE;
                KeepOldValues();
                KeepOldBookingObj();
            }
            IsInitState = false;

            return true;
        }
        #endregion ASYNC CALLS

        #region PRIVATE FUNCTIONS
        private void AddVoucherLstData(ModelBase pRtn) {
            var _voucherLst = pRtn.bData as List<GetVoucherResult>;

            if (VoucherLstData == null)
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();

            if (_voucherLst?.Count > 0) {
                foreach (var item in _voucherLst) {
                    var result = new SeteVoucherResult();
                    result.wVoucherRid = item.RowID;
                    result.wVoucherNo = item.wVoucherRefNo.ToString();
                    result.wVoucherType = item.wVoucherType;
                    result.wAmount = item.wVoucherValue;
                    result.wServiceCounterName = item.wCounterCName;
                    result.wServiceCounterRid = item.wCounterRID;
                    result.wLineGrp = string.IsNullOrWhiteSpace(item.wCorporateCName) ? string.Empty : item.wCorporateCName;//CurrentLineGrp;
                    result.wCurrCode = item.wVoucherCurrCode;
                    result.wRemark = item.wRemark;
                    result.wTicketType = "SHOWTICKET";
                    result.wSeqNo = 1;
                    result.wStatus = "I";
                    result.wCrtDt = RollsMary.Share.Utils.Now;
                    result.wCrtBy = base.UpdateUserRid ?? 0;
                    result.wUpdBy = base.UpdateUserRid ?? 0;
                    result.wUpdDt = RollsMary.Share.Utils.Now;

                    if (BookingShowTicketResultData?.wBookingRid > 0)
                        result.wBookingRid = BookingShowTicketResultData.wBookingRid;

                    if (VoucherLstData.FirstOrDefault(x => x.wVoucherRid == item.RowID) == null)
                        VoucherLstData.Add(result);
                }
            }
        }

        private async void AddCashTransfer() {
            if (__oldBookingShowTicketResult.wPaymentMethod == PaymentMethod &&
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
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wReceiptNo = string.Join(",", UcCashTransferVM.CashTransferLst_UserControlData.Select(obj => obj.wRefNo));
                    IsPaymentMethod_DC = false;
                }

            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveFerryBookingFirst);
            }
        }

        private async void AdditionalDetailsCmd() {
            if (BookingResultData.RowID <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveFerryBookingFirst);
                return;
            } else {
                ModelBase _param = new ModelBase() { bData = Utils.SetAdditionalExpensesServiceCounter(UcStrCounterAndAccountVM, null, UcTravelPackageVM.wEventCodeRid), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "AdditionalExpenseDetails";
                _param.bRowID = BookingResultData.RowID;
                _param.bMsg = "Show Ticket";
                CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.INSERT, true, false);
                this.LoadAdditionalExpenseDataCallback(await Task.Factory.StartNew(() => LoadAdditionalExpenseData(BookingShowTicketResultData.wBookingRid)));
            }
        }

        private void AddVoucher() {
            if (BookingShowTicketResultData.RowID <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingShowFirst);
            } else {
                ModelBase _param = new ModelBase() { bData = Utils.GeTempUsedVoucherNo(VoucherLstData, UcAdditionalExpensesLstVM), bFunctionCd = ViewModelCode.VOUCHERLST };
                CreatePopup(typeof(eVoucherLstView), "", _param, true);
            }
        }

        private void BindDefaultData() {
            ActionBookingShowTicketResultData.pBookingShowTicketResult.wCurrCode = "HKD";
            ActionBookingShowTicketResultData.pBookingShowTicketResult.wStatus = 'A';
            ActionBookingShowTicketResultData.pBookingShowTicketResult.wUseBlackCard = 'N';
            ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalQuantity = 0;
            ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus = "";
            ActionBookingShowTicketResultData.pBookingShowTicketResult.wScalpedTicket = 'N';
            ActionBookingShowTicketResultData.pBookingShowTicketResult.wHaveTicket = 'N';
            ActionBookingShowTicketResultData.pBookingShowTicketResult.wOtherName = string.Empty;
            ActionBookingShowTicketResultData.pBookingShowTicketResult.wGetTicketTime = DateTime.MinValue;

            StatusName = StatusLst.FirstOrDefault(x => x.Key == ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus)?.Title;
            UcDebitDateVM.wExpenseDateTime = DateTime.Now;
            BookingShowTicketResultData = new GetBookingShowTicketResult();
        }

        private void CalculateExpAmt() {
            ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalAmt = TotalAmount == null ? 0 : Convert.ToDecimal(TotalAmount);
            switch (PaymentMethod) {
                case "DC":
                case "CASH":
                case "BT":
                case "AP": //Alipay
                case "OS": //Oversea
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wExpenseAmt = 0;
                    break;

                case "DA":
                case "ST-CASH": //Sun Travel-Cash
                case "ST-AP": //Sun Travel-Alipay
                case "ST-BT": //Sun Travel-Bank Transfer
                case "ST-CC": //Sun Travel-Credit Card
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wExpenseAmt = ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalAmt;
                    break;

                case "GC":
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wExpenseAmt = ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalAmt;
                    break;

                default:
                    break;
            }
        }

        private void CalExpenceAmount() {
            decimal priceSum = 0;
            decimal costSum = 0;
            long quentitySum = 0;

            if (BookingShowTicketLstTemp != null && ActionBookingShowTicketResultData != null) {
                foreach (BookingShowTicketTemp item in BookingShowTicketLstTemp) {
                    costSum += item.wCost;
                    priceSum += item.wAmount;
                    quentitySum += item.wQuantity;
                }
                //ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalAmt = priceSum * quentitySum;
                // ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalCost = costSum * quentitySum;
                //ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalQuentity = quentitySum;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wExpenseAmt = 0;
                if (ActionBookingShowTicketResultData.pBookingShowTicketResult.wPaymentMethod == "DA" ||
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wPaymentMethod == "GC" ||
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wPaymentMethod == "ST-CASH" ||
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wPaymentMethod == "ST-AP" ||
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wPaymentMethod == "ST-BT" ||
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wPaymentMethod == "ST-CC") {
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wExpenseAmt = ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalAmt;
                }
            }
        }

        private bool CompareTicketCollectionChanges() {
            if ((__oldTicketCollectionResult == null || __oldTicketCollectionResult == default(GetTicketCollectionResult)) && ActionBookingShowTicketResultData.pTicketCollectionResult == null)
                return false;
            else if ((__oldTicketCollectionResult != null && __oldTicketCollectionResult.wCollRemark != ActionBookingShowTicketResultData.pTicketCollectionResult.wCollRemark) || (__oldTicketCollectionResult == null && !string.IsNullOrWhiteSpace(ActionBookingShowTicketResultData.pTicketCollectionResult.wCollRemark)))
                return true;
            else if ((__oldTicketCollectionResult != null && __oldTicketCollectionResult.wIsCollected != ActionBookingShowTicketResultData.pTicketCollectionResult.wIsCollected) || (__oldTicketCollectionResult == null && !string.IsNullOrWhiteSpace(ActionBookingShowTicketResultData.pTicketCollectionResult.wIsCollected)))
                return true;
            else if ((__oldTicketCollectionResult != null && __oldTicketCollectionResult.wTicCollPoint != ActionBookingShowTicketResultData.pTicketCollectionResult.wTicCollPoint) || (__oldTicketCollectionResult == null && !string.IsNullOrWhiteSpace(ActionBookingShowTicketResultData.pTicketCollectionResult.wTicCollPoint)))
                return true;

            return false;
        }

        private bool CompareVoucherChanges() {
            // Voucher check
            if (VoucherLstData != null && __oldVoucherLst != null && __oldVoucherLst.Count != VoucherLstData.Count)
                return true;
            else {
                if (RemoveVoucherLstData.Count > 0)
                    return true;
            }
            return false;
        }

        private void CopyOrderData(Object pRecord) {
            if (BookingShowTicketResultData.RowID <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingShowFirst);
                return;
            }
            this.SetBookingDetailObject();
            Before_CloseCommand();
            base.Run_CloseCommand();

            ModelBase _param = new ModelBase() { bData = ActionBookingShowTicketResultData, bActionType = ActionType.COPY, bFunctionCd = ViewModelCode.BOOKINGSHOWTICKETLST, bRowID = ParamIn.bRowID };
            CreatePopup(typeof(BookingShowTicketInfoDtlView), string.Empty, _param, true, _param.bActionType);
        }

        private void DeleteAdditonalExpenseDetails(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "ADDITIONALEXPENSESLST");
            }
        }

        private async void EditAdditonalExpenseDetails(object pRecord) {
            AdditionalExpensesDetails result = pRecord as AdditionalExpensesDetails;

            ModelBase _param = new ModelBase() { bData = new GetAdditionalExpenseResult(), bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bPageActionType = "AdditionalExpenseDetails";
            _param.bRowID = result.wBookingRefRid;
            _param.bMsg = "Show Ticket";
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.UPDATE, true, false);
            this.LoadAdditionalExpenseDataCallback(await Task.Factory.StartNew(() => LoadAdditionalExpenseData(BookingShowTicketResultData.wBookingRid)));
        }

        private async void EditCashTransfer(object pRecord) {
            GetCashTransferLst_UserControlResult _rec = pRecord as GetCashTransferLst_UserControlResult;
            ModelBase _param = new ModelBase() { bRowID = _rec.RowID, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            CreatePopup(typeof(CashTransferDtlView), "", _param, true, ActionType.UPDATE);
            UcCashTransferVM.BookingRid = BookingShowTicketResultData.wBookingRid;
            await UcCashTransferVM.LoadData();
        }

        private void EnableShowTicketsFieldsForTravelPkg() {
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
        }

        private void KeepOldBookingObj() {
            UcStrCounterAndAccountVM.SetOldObject();
            __oldBookingResult = (SetBookingResult)RollsMary.Share.Utils.CloneObject(ActionBookingShowTicketResultData.pBookingResult);
            __oldBookingResult.wTravePkgRid = (string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) || !UcTravelPackageVM.IsUseTravelPackage) ? -1 : Convert.ToInt64(UcTravelPackageVM.wTravePkgRid);
            __oldBookingResult.wDebitDt = (DateTime)UcDebitDateVM.wDebitDate;
            __oldBookingResult.wExpDt = (DateTime)UcDebitDateVM.wExpenseDateTime;
            __oldBookingResult.wEventCodeRid = UcTravelPackageVM.wEventCodeRid;
            //__setBookingResultOldData.wUseTravelPkg = ((UcTravelPackageVM.IsUseTravelPackage)) ? 'Y' : 'N';
            //__setBookingResultOldData.wTravePkgRid = BookingResultData.wTravePkgRid;
        }

        private void KeepOldValues() {
            __oldBookingShowTicketResult = (GetBookingShowTicketResult)RollsMary.Share.Utils.CloneObject(ActionBookingShowTicketResultData.pBookingShowTicketResult);
            __oldBookingShowTicketResult.wCurrCode = ActionBookingShowTicketResultData.pBookingShowTicketResult.wCurrCode;
            __oldBookingShowTicketResult.wPaymentMethod = PaymentMethod;
            __oldBookingShowTicketResult.wShowDt = UcDebitDateVM.wExpenseDateTime == null ? new DateTime() : UcDebitDateVM.wExpenseDateTime.Value;
            __oldBookingShowTicketResult.wBookingStatus = ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus;
            __oldBookingShowTicketResult.wUseBlackCard = ActionBookingShowTicketResultData.pBookingShowTicketResult.wUseBlackCard;
            __oldBookingShowTicketResult.wTotalQuantity = ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalQuantity;
            __oldBookingShowTicketResult.wShowDt = ActionBookingShowTicketResultData.pBookingShowTicketResult.wShowDt;
            if (SelectedShow != null) { __oldBookingShowTicketResult.wShowRid = Convert.ToInt64(SelectedShow.Key); }

            IsTicketAmountChange = false;
        }

        private async Task LoadBookingDetailData() {
            if (BookingResultData != null) {
                UcStrCounterAndAccountVM.IsEditMode = true;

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
                    BookingResultData.wAsstBookerEmail,
                    BookingResultData.wDeptFollwedCd,
                    BookingResultData.wStaffFollwedRid,
                    BookingResultData.wStaffTelephone,
                    BookingResultData.wOwnerAuthTelephone,
                    BookingResultData.wDepositAmt,
                    BookingResultData.wDepositDebitDt);

                UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = string.Empty;
                UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = string.Empty;

                UcDebitDateVM.wDebitDate = BookingResultData.wDebitDt;
                UcDebitDateVM.wExpenseDateTime = BookingResultData.wExpDt;
                UcDebitDateVM.wExpenseDateTime = string.IsNullOrEmpty(BookingResultData.wExpDateTime) ? BookingResultData.wExpDt : Convert.ToDateTime(BookingResultData.wExpDateTime);
                if (ParamIn.bPageActionType != null && ParamIn.bPageActionType.Equals("ShowTicketTravelPackage")) {
                    if (GetShowTicketBookingDetailsByPkgId != null) {
                        UcDebitDateVM.Status = GetShowTicketBookingDetailsByPkgId.wBookingStatus;
                    }
                } else {
                    if (BookingShowTicketResultData != null) {
                        UcDebitDateVM.Status = BookingShowTicketResultData.wBookingStatus;
                    }
                }
                //Assign Travel Package Id
                //UcTravelPackageVM.IsUseTravelPackage = BookingResultData.wUseTravelPkg == 'Y' ? true : false;
                UcTravelPackageVM.wTravePkgRid = BookingResultData.wTravePkgRid.ToString();
                UcTravelPackageVM.wEventCodeRid = BookingResultData.wEventCodeRid;
                if (UcTravelPackageVM.EventCodeLst != null && UcTravelPackageVM.EventCodeLst.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0) {
                    UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.Where(obj => obj.Key == UcTravelPackageVM.wEventCodeRid.ToString()).FirstOrDefault();
                }
                if ((Status == "CL" || Status == "RF")) {
                    UcDebitDateVM.wCancelDate = (DateTime)BookingResultData.wCancelDt;
                    //UCDebitDateVM.wCancelDebitDate = BookingResultData.wCancelDebitDt != null ? (DateTime?)BookingResultData.wCancelDebitDt : null;
                    UcDebitDateVM.wCancelReason = BookingResultData.wCancelReasonCd;
                    UcDebitDateVM.wOtherReason = BookingResultData.wOtherReason;
                }
                if (Status == "RF") {
                    UcDebitDateVM.wCancelDebitDate = BookingResultData.wCancelDebitDt != null ? (DateTime?)BookingResultData.wCancelDebitDt : null;
                }
                KeepOldBookingObj();
            }
        }

        private async Task LoadBookingDetailDataCopy(ActionBookingShowTicketRt tempActionBookingShowTicketResultDataCopy) {
            if (tempActionBookingShowTicketResultDataCopy.pBookingResult != null) {
                UcStrCounterAndAccountVM.IsEditMode = true;
                BookingResultData.wDebitCounterRid = tempActionBookingShowTicketResultDataCopy.pBookingResult.wDebitCounterRid;
                BookingResultData.wReqCounterRid = tempActionBookingShowTicketResultDataCopy.pBookingResult.wReqCounterRid;
                BookingResultData.wReqAgentCodeIn = tempActionBookingShowTicketResultDataCopy.pBookingResult.wReqAgentCodeIn;
                BookingResultData.wDebitAgentCodeIn = tempActionBookingShowTicketResultDataCopy.pBookingResult.wDebitAgentCodeIn;
                BookingResultData.wAsstBooker = tempActionBookingShowTicketResultDataCopy.pBookingResult.wAsstBooker;
                BookingResultData.wAssBookerTel = tempActionBookingShowTicketResultDataCopy.pBookingResult.wAssBookerTel;
                BookingResultData.wReqCustomerRid = tempActionBookingShowTicketResultDataCopy.pBookingResult.wReqCustomerRid;
                BookingResultData.wReqDepartment = tempActionBookingShowTicketResultDataCopy.pBookingResult.wReqDepartment;
                BookingResultData.wReqUserRid = tempActionBookingShowTicketResultDataCopy.pBookingResult.wReqUserRid;
                BookingResultData.wDebitCustomerRid = tempActionBookingShowTicketResultDataCopy.pBookingResult.wDebitCustomerRid;
                BookingResultData.wApprovalAgentCodeIn = tempActionBookingShowTicketResultDataCopy.pBookingResult.wApprovalAgentCodeIn;
                BookingResultData.wAsstBookerEmail = tempActionBookingShowTicketResultDataCopy.pBookingResult.wAsstBookerEmail;
                BookingResultData.wDeptFollwedCd = tempActionBookingShowTicketResultDataCopy.pBookingResult.wDeptFollwedCd;
                BookingResultData.wStaffFollwedRid = tempActionBookingShowTicketResultDataCopy.pBookingResult.wStaffFollwedRid;
                BookingResultData.wStaffTelephone = tempActionBookingShowTicketResultDataCopy.pBookingResult.wStaffTelephone;
                BookingResultData.wOwnerAuthTelephone = tempActionBookingShowTicketResultDataCopy.pBookingResult.wOwnerAuthTelephone;
                BookingResultData.wDepositAmt = tempActionBookingShowTicketResultDataCopy.pBookingResult.wDepositAmt;
                BookingResultData.wEventCodeRid = tempActionBookingShowTicketResultDataCopy.pBookingResult.wEventCodeRid;
                BookingResultData.wTravePkgRid = tempActionBookingShowTicketResultDataCopy.pBookingResult.wTravePkgRid;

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
                    BookingResultData.wAsstBookerEmail,
                    BookingResultData.wDeptFollwedCd,
                    BookingResultData.wStaffFollwedRid,
                    BookingResultData.wStaffTelephone,
                    BookingResultData.wOwnerAuthTelephone,
                    BookingResultData.wDepositAmt);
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
                UcDebitDateVM.wOtherReason = pBookingResult.wOtherReason;
            }
        }

        private void UpdateShowTicketBookingDetailData(GetBookingShowTicketResult pBookingShowTicketResult) {
            if (pBookingShowTicketResult != null && ParamIn != null) {
                ActionBookingShowTicketResultData.pBookingShowTicketResult.RowID = pBookingShowTicketResult.RowID;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingRid = pBookingShowTicketResult.wBookingRid;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wShowRid = pBookingShowTicketResult.wShowRid;
                if (ShowLst != null && ShowLst.Count > 0 && pBookingShowTicketResult.wShowRid > 0) {
                    SelectedShow = ShowLst.Where(obj => obj.Key == pBookingShowTicketResult.wShowRid.ToString()).FirstOrDefault();
                }
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wOrderNo = pBookingShowTicketResult.wOrderNo;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wSupplier = string.IsNullOrWhiteSpace(pBookingShowTicketResult.wSupplier) ? string.Empty : pBookingShowTicketResult.wSupplier;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wShowDt = pBookingShowTicketResult.wShowDt;
                if (!string.IsNullOrEmpty(pBookingShowTicketResult.wShowDateTime))
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wShowDt = Convert.ToDateTime(pBookingShowTicketResult.wShowDateTime);
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wCurrCode = pBookingShowTicketResult.wCurrCode;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wTravelAgencyRid = pBookingShowTicketResult.wTravelAgencyRid;

                ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalQuantity = pBookingShowTicketResult.wTotalQuantity;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalAmt = pBookingShowTicketResult.wTotalAmt;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wExpenseAmt = pBookingShowTicketResult.wExpenseAmt;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalCost = pBookingShowTicketResult.wTotalCost;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wRemark = pBookingShowTicketResult.wRemark;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wPaymentMethod = pBookingShowTicketResult.wPaymentMethod;
                PaymentMethod = pBookingShowTicketResult.wPaymentMethod;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wUseBlackCard = pBookingShowTicketResult.wUseBlackCard;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wCrtBy = pBookingShowTicketResult.wCrtBy;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wStatus = pBookingShowTicketResult.wStatus;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus = pBookingShowTicketResult.wBookingStatus;
                Status = pBookingShowTicketResult.wBookingStatus;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wReceiptNo = pBookingShowTicketResult.wReceiptNo;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wScalpedTicket = pBookingShowTicketResult.wScalpedTicket;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wHaveTicket = pBookingShowTicketResult.wHaveTicket;
                wOtherName = pBookingShowTicketResult.wOtherName;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wOtherName = wOtherName;
                IsScalpedTicket = pBookingShowTicketResult.wScalpedTicket == 'Y';
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wGetTicketTime = pBookingShowTicketResult.wGetTicketTime;
                if (!string.IsNullOrEmpty(pBookingShowTicketResult.wGetTicketDateTime))
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wGetTicketTime = Convert.ToDateTime(pBookingShowTicketResult.wGetTicketDateTime);
                IsShowFullDay = pBookingShowTicketResult.wIsShowFullDay == 'Y' ? true : false;
                wHaveTicket = pBookingShowTicketResult.wHaveTicket;
                if (pBookingShowTicketResult.wIsShowFullDay == 'Y') {
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wShowDt = ActionBookingShowTicketResultData.pBookingShowTicketResult.wShowDt.Date;
                }

                UcDebitDateVM.UcUpdatedbyVM.wUpdByCName = pBookingShowTicketResult.wUpdByCName;
                UcDebitDateVM.UcUpdatedbyVM.wUpdDt = pBookingShowTicketResult.wUpdDt;
                UcDebitDateVM.UcUpdatedbyVM.wCreateDate = pBookingShowTicketResult.wCrtDt;
                UcDebitDateVM.UcUpdatedbyVM.wCreatedByCName = pBookingShowTicketResult.wCreatedByCName;
                UcDebitDateVM.UcUpdatedbyVM.IsShow = true;
            }
        }

        private void LoadShowTicketBookingDetailDataCopy(ActionBookingShowTicketRt tempActionBookingShowTicketResultDataCopy) {
            if (tempActionBookingShowTicketResultDataCopy.pBookingShowTicketResult != null) {
                BookingShowTicketResultData.wShowRid = tempActionBookingShowTicketResultDataCopy.pBookingShowTicketResult.wShowRid;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wShowRid = BookingShowTicketResultData.wShowRid;
                if (ShowLst != null && ShowLst.Count > 0 && tempActionBookingShowTicketResultDataCopy.pBookingShowTicketResult.wShowRid > 0) {
                    SelectedShow = ShowLst.Where(obj => obj.Key == tempActionBookingShowTicketResultDataCopy.pBookingShowTicketResult.wShowRid.ToString()).FirstOrDefault();
                }
                BookingShowTicketResultData.wShowDt = tempActionBookingShowTicketResultDataCopy.pBookingShowTicketResult.wShowDt;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wOrderNo = tempActionBookingShowTicketResultDataCopy.pBookingShowTicketResult.wOrderNo;
                BookingShowTicketResultData.wSupplier = tempActionBookingShowTicketResultDataCopy.pBookingShowTicketResult.wSupplier;
                BookingShowTicketResultData.wCurrCode = tempActionBookingShowTicketResultDataCopy.pBookingShowTicketResult.wCurrCode;
                BookingShowTicketResultData.wTravelAgencyRid = tempActionBookingShowTicketResultDataCopy.pBookingShowTicketResult.wTravelAgencyRid;
                BookingShowTicketResultData.wTotalQuantity = tempActionBookingShowTicketResultDataCopy.pBookingShowTicketResult.wTotalQuantity;
                BookingShowTicketResultData.wTotalAmt = tempActionBookingShowTicketResultDataCopy.pBookingShowTicketResult.wTotalAmt;
                BookingShowTicketResultData.wExpenseAmt = tempActionBookingShowTicketResultDataCopy.pBookingShowTicketResult.wExpenseAmt;
                BookingShowTicketResultData.wTotalCost = tempActionBookingShowTicketResultDataCopy.pBookingShowTicketResult.wTotalCost;
                BookingShowTicketResultData.wRemark = tempActionBookingShowTicketResultDataCopy.pBookingShowTicketResult.wRemark;
                BookingShowTicketResultData.wUseBlackCard = tempActionBookingShowTicketResultDataCopy.pBookingShowTicketResult.wUseBlackCard;
                BookingShowTicketResultData.wReceiptNo = tempActionBookingShowTicketResultDataCopy.pBookingShowTicketResult.wReceiptNo;
                BookingShowTicketResultData.wScalpedTicket = tempActionBookingShowTicketResultDataCopy.pBookingShowTicketResult.wScalpedTicket;
                BookingShowTicketResultData.wHaveTicket = tempActionBookingShowTicketResultDataCopy.pBookingShowTicketResult.wHaveTicket;
                BookingShowTicketResultData.wOtherName = tempActionBookingShowTicketResultDataCopy.pBookingShowTicketResult.wOtherName;
                BookingShowTicketResultData.wScalpedTicket = tempActionBookingShowTicketResultDataCopy.pBookingShowTicketResult.wScalpedTicket;
                BookingShowTicketResultData.wGetTicketTime = tempActionBookingShowTicketResultDataCopy.pBookingShowTicketResult.wGetTicketTime;
                BookingShowTicketResultData.wIsShowFullDay = tempActionBookingShowTicketResultDataCopy.pBookingShowTicketResult.wIsShowFullDay;
                BookingShowTicketResultData.wStatus = 'A';

                ActionBookingShowTicketResultData.pBookingShowTicketResult.wSupplier = string.IsNullOrWhiteSpace(BookingShowTicketResultData.wSupplier) ? string.Empty : BookingShowTicketResultData.wSupplier;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wShowDt = BookingShowTicketResultData.wShowDt;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wCurrCode = BookingShowTicketResultData.wCurrCode;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wTravelAgencyRid = BookingShowTicketResultData.wTravelAgencyRid;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalQuantity = BookingShowTicketResultData.wTotalQuantity;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalAmt = BookingShowTicketResultData.wTotalAmt;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wExpenseAmt = BookingShowTicketResultData.wExpenseAmt;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalCost = BookingShowTicketResultData.wTotalCost;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wRemark = BookingShowTicketResultData.wRemark;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wPaymentMethod = BookingShowTicketResultData.wPaymentMethod;
                PaymentMethod = BookingShowTicketResultData.wPaymentMethod;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wUseBlackCard = BookingShowTicketResultData.wUseBlackCard;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wStatus = BookingShowTicketResultData.wStatus;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wReceiptNo = BookingShowTicketResultData.wReceiptNo;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wScalpedTicket = BookingShowTicketResultData.wScalpedTicket;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wHaveTicket = BookingShowTicketResultData.wHaveTicket;
                wOtherName = BookingShowTicketResultData.wOtherName;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wOtherName = wOtherName;
                IsScalpedTicket = BookingShowTicketResultData.wScalpedTicket == 'Y';
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wGetTicketTime = BookingShowTicketResultData.wGetTicketTime;
                IsShowFullDay = BookingShowTicketResultData.wIsShowFullDay == 'Y' ? true : false;
                if (BookingShowTicketResultData.wIsShowFullDay == 'Y') {
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wShowDt = ActionBookingShowTicketResultData.pBookingShowTicketResult.wShowDt.Date;
                }
            }
        }

        private void LoadTicketCollectionDataCopy(ActionBookingShowTicketRt tempActionBookingShowTicketResultDataCopy) {
            if (tempActionBookingShowTicketResultDataCopy.pTicketCollectionResult != null) {
                TicketCollectionResultData = new GetTicketCollectionResult();
                TicketCollectionResultData.wTicCollPoint = tempActionBookingShowTicketResultDataCopy.pTicketCollectionResult.wTicCollPoint;
                ActionBookingShowTicketResultData.pTicketCollectionResult.wTicCollPoint = TicketCollectionResultData.wTicCollPoint;
                if (!string.IsNullOrEmpty(tempActionBookingShowTicketResultDataCopy.pTicketCollectionResult.wTicCollPoint) && TicketCollectionPointLst != null && TicketCollectionPointLst.Count > 0) {
                    SelectedCollPoint = TicketCollectionPointLst.Where(dl => dl.Key == TicketCollectionResultData.wTicCollPoint).FirstOrDefault();
                }
                //TicketCollectionResultData.wCollDate = tempActionBookingShowTicketResultDataCopy.pTicketCollectionResult.wCollDate;
                //TicketCollectionResultData.wIsCollected = tempActionBookingShowTicketResultDataCopy.pTicketCollectionResult.wIsCollected;
                //TicketCollectionResultData.wCollStaff = tempActionBookingShowTicketResultDataCopy.pTicketCollectionResult.wCollStaff;
                TicketCollectionResultData.wCollRemark = tempActionBookingShowTicketResultDataCopy.pTicketCollectionResult.wCollRemark;
                //ActionBookingShowTicketResultData.pTicketCollectionResult.wCollDate = TicketCollectionResultData.wCollDate;
                //ActionBookingShowTicketResultData.pTicketCollectionResult.wIsCollected = TicketCollectionResultData.wIsCollected;
                //ActionBookingShowTicketResultData.pTicketCollectionResult.wCollStaff = TicketCollectionResultData.wCollStaff;
                ActionBookingShowTicketResultData.pTicketCollectionResult.wCollRemark = TicketCollectionResultData.wCollRemark;
                HandleBy = TicketCollectionResultData.wCollStaff;
                __oldTicketCollectionResult = (GetTicketCollectionResult)RollsMary.Share.Utils.CloneObject(TicketCollectionResultData);
            }
        }

        private void LockUnLockFields(string status) {
            /* ----- Grid Visibility Common Code Started ----- */
            UpdateGridVisibilityHandler(status);
            //ucAdditionalExpensesLstVM.IsVisibleAddAdditionalExpBtn = AdditionalExpGridStatusHandler.AddVisibility;
            //ucAdditionalExpensesLstVM.IsVisibleDeleteAdditionalExpBtn = AdditionalExpGridStatusHandler.DeleteVisibility;
            //ucAdditionalExpensesLstVM.IsVisibleEditAdditionalExpBtn = AdditionalExpGridStatusHandler.EditVisibility;
            /* ----- Grid Visibility Common Code Ended ----- */

            IsInProgress = false;
            IsReceiptShow = false;
            IsHaveTicketEnabled = true;

            #region Booking Related Expenses Transaction
            UcBookingRelatedExpTranVM.IsVisible = true;
            #endregion Booking Related Expenses Transaction

            if (string.IsNullOrWhiteSpace(status)) {
                IsInProgress = true;
                IsReceiptShow = true;
                return;
            }

            if (status.ToLower().Equals("p")) { // PERFORMANCE_TICKET_STATUS
                IsInProgress = true;
                IsReceiptShow = true;
                //Service Counter and Account Fields
                UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = true; //Debit Service Counter
                UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true; //Service Counter Requested
                UcStrCounterAndAccountVM.IsAccReqEnable = true; //Account Requested
                UcStrCounterAndAccountVM.IsClientReqEnable = true; //Requested Agent
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = true; //Debit Account
                UcStrCounterAndAccountVM.IsDebitClientEnable = true; //Debit Agent
                UcStrCounterAndAccountVM.IsEnableDepositAmt = true;

                UcStrCounterAndAccountVM.IsAsstBookerEnable = true; //Assistant Booker
                UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true; //Assistant Booker Phone
                UcStrCounterAndAccountVM.IsDeptReqEnable = true; //Department Requested
                UcStrCounterAndAccountVM.IsStaffReqEnable = true; //Staff Requested
                UcStrCounterAndAccountVM.IsOwnerEnable = true;
                UcTravelPackageVM.IsEnable = true;

                //Booking Date Fields
                UcDebitDateVM.IsExpenseDateEnable = true;
                UcDebitDateVM.IsDebitDateEnable = true;

                //Booking Details Fields
                IsEnableCurrency = false;

                //Ticket Details Fields
                IsEnableTotalQuantity = false;
                IsEnableExpAmount = false;

                //Ticket collection:
                IsEnableTicketCollected = false;
                IsEnableTicketCollectionDateTime = false;
                IsAdditionalEnable = true;
            } else if (status.ToLower().Equals("c")) { // Completed
                                                       //Service Counter and Account Fields
                IsHaveTicketEnabled = true;
                UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false; //Debit Service Counter
                UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true; //Service Counter Requested
                UcStrCounterAndAccountVM.IsAccReqEnable = false; //Account Requested
                UcStrCounterAndAccountVM.IsClientReqEnable = false; //Requested Agent
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false; //Debit Account
                UcStrCounterAndAccountVM.IsDebitClientEnable = false; //Debit Agent
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;

                UcStrCounterAndAccountVM.IsAsstBookerEnable = true; //Assistant Booker
                UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true; //Assistant Booker Phone
                UcStrCounterAndAccountVM.IsDeptReqEnable = true; //Department Requested
                UcStrCounterAndAccountVM.IsStaffReqEnable = true; //Staff Requested
                UcStrCounterAndAccountVM.IsOwnerEnable = true;
                UcTravelPackageVM.IsEnable = true;

                //Booking Date Fields
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;

                //Booking Details Fields
                IsEnableOrderNo = false;
                IsEnableSupplier = false;
                IsEnableCurrency = false;
                IsEnableShow = false;
                IsEnableShowDateTime = false;
                IsEnableTravelAgency = false;

                //Ticket Details Fields
                IsEnableTicketDetailsRemark = true;
                IsEnableUseBlackCard = true;
                IsEnableTicketDetailsGrid = false;
                IsEnableTotalQuantity = false;
                IsEnableTotalAmount = false;
                IsEnableExpAmount = false;
                IsEnableTotalCost = false;
                IsEnablePaymentMethod = false;
                IsPaymentMethod_DC = false;
                IsEnableTicketDetailReceiptNo = false;
                //Ticket collection:
                IsEnableTicketCollected = false;
                IsEnableTicketCollectionDateTime = false;

                //Voucher
                IsEnableVoucherAddBtn = false;
                IsEnableVoucherRemoveBtn = false;

                //Cancel invisible
                UcDebitDateVM.IsCancelVisible = false;
                IsAdditionalEnable = true;
            } else if (status.ToLower().Equals("cl")) { // Cancelled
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
                UcStrCounterAndAccountVM.IsStaffReqEnable = true; //Staff Requested
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                UcTravelPackageVM.IsEnable = true;

                //Booking Date Fields
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;

                //Ticket Details Fields
                IsEnableTicketDetailsRemark = true;
                IsEnableUseBlackCard = true;
                IsEnableTicketDetailsGrid = false;
                IsEnableTotalQuantity = false;
                IsEnableTotalAmount = false;
                IsEnableExpAmount = false;
                IsEnableTotalCost = false;
                IsEnablePaymentMethod = false;
                IsPaymentMethod_DC = false;
                IsEnableTicketDetailReceiptNo = false;
                IsEnableShow = false;
                //Ticket collection:
                IsEnableTicketCollected = false;
                IsEnableTicketCollectionDateTime = false;

                //Voucher
                IsEnableVoucherAddBtn = false;
                IsEnableVoucherRemoveBtn = false;

                //Additional Expenses
                //ucAdditionalExpensesLstVM.IsEnableAddAdditionalExpBtn = true;
                //ucAdditionalExpensesLstVM.IsEnableDeleteAdditionalExpBtn = true;
                //ucAdditionalExpensesLstVM.IsEnableEditAdditionalExpBtn = true;

                //

                //UCDebitDateVM.IsCancelDebitVisible = true;
                UcDebitDateVM.IsDebitDateEnable = false;
                //UCDebitDateVM.IsCancelReasonVisible = true;
                UcDebitDateVM.IsCancelVisible = true;
                IsAdditionalEnable = true;
            } else if (status.ToLower().Equals("rf")) { // Refunded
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
                UcStrCounterAndAccountVM.IsStaffReqEnable = true; //Staff Requested
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                UcTravelPackageVM.IsEnable = true;

                //Booking Date Fields
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;

                //Ticket Details Fields
                IsEnableTicketDetailsRemark = true;
                IsEnableUseBlackCard = true;
                IsEnableTicketDetailsGrid = false;
                IsEnableTotalQuantity = false;
                IsEnableTotalAmount = false;
                IsEnableExpAmount = false;
                IsEnableTotalCost = false;
                IsEnablePaymentMethod = false;
                IsPaymentMethod_DC = false;
                IsEnableTicketDetailReceiptNo = false;
                IsEnableShow = false;
                //Ticket collection:
                IsEnableTicketCollected = false;
                IsEnableTicketCollectionDateTime = false;

                //Voucher
                IsEnableVoucherAddBtn = false;
                IsEnableVoucherRemoveBtn = false;

                //Additional Expenses
                //ucAdditionalExpensesLstVM.IsEnableAddAdditionalExpBtn = true;
                //ucAdditionalExpensesLstVM.IsEnableDeleteAdditionalExpBtn = true;
                //ucAdditionalExpensesLstVM.IsEnableEditAdditionalExpBtn = true;

                UcDebitDateVM.IsCancelVisible = true;
                UcDebitDateVM.IsCancelDebitVisible = true;
                UcDebitDateVM.IsCancelReasonEnable = true;
                IsAdditionalEnable = true;
            } else if (status.ToLower().Equals("uq")) { // Unqualified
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
                UcStrCounterAndAccountVM.IsStaffReqEnable = true; //Staff Requested
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                UcTravelPackageVM.IsEnable = true;

                //Booking Date Fields
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;

                //Ticket Details Fields
                IsEnableTicketDetailsRemark = true;
                IsEnableUseBlackCard = true;
                IsEnableTicketDetailsGrid = false;
                IsEnableTotalQuantity = false;
                IsEnableTotalAmount = false;
                IsEnableExpAmount = false;
                IsEnableTotalCost = false;
                IsEnablePaymentMethod = false;
                IsPaymentMethod_DC = false;
                IsEnableTicketDetailReceiptNo = false;
                IsEnableShow = false;
                //Ticket collection:
                IsEnableTicketCollected = false;
                IsEnableTicketCollectionDateTime = false;

                //Voucher
                IsEnableVoucherAddBtn = false;
                IsEnableVoucherRemoveBtn = false;

                //Additional Expenses
                //ucAdditionalExpensesLstVM.IsEnableAddAdditionalExpBtn = true;
                //ucAdditionalExpensesLstVM.IsEnableDeleteAdditionalExpBtn = true;
                //ucAdditionalExpensesLstVM.IsEnableEditAdditionalExpBtn = true;
                IsAdditionalEnable = true;
            } else if (status.ToLower().Equals("dl")) {//delete
                IsucCounterEnable = false;
                IsBookingEnable = false;
                IsTicketCollectionEnable = false;
                IsTicketDetailEnable = false;
                IsVoucherEnable = false;
                IsAdditionalEnable = false;
                IsRelatedDocumentEnable = false;
                IsShowCopy = Visibility.Hidden;
            }
        }

        private async void OnDeleteAdditionalExpenseData(AdditionalExpensesDetails pRecord) {
            AdditionalExpensesDetails result = pRecord;
            VoucherLstData = new ObservableCollection<SeteVoucherResult>();
            ActionBookingAdditionalExpensesRt _rt = new ActionBookingAdditionalExpensesRt();
            ActionBookingAdditionalExpensesRt ActionAdditionalExpensesResultData = new ActionBookingAdditionalExpensesRt() { bIp = LoginInfo.wCurrentIp };
            ActionAdditionalExpensesResultData.pAdditionalExpenseResult = new GetAdditionalExpenseResult();

            Utils.SetAdditionalExpensesDetailsForDelete(result, ref ActionAdditionalExpensesResultData);
            VoucherLstData = Utils.LoadVoucherForDelete(result.wBookingRefRid, __repository);
            if (VoucherLstData != null && VoucherLstData.Count > 0) {
                ActionAdditionalExpensesResultData.pVoucherLst = VoucherLstData.ToArray();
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
            this.LoadAdditionalExpenseDataCallback(await Task.Factory.StartNew(() => LoadAdditionalExpenseData(result.wBookingRefRid)));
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
            if (BookingResultData != null && BookingResultData.RowID > 0) {
                GetCashTransferByBookingResult _item = new GetCashTransferByBookingResult() { wOutAgentCodeIn = BookingResultData.wDebitAgentCodeIn, wCrtDt = BookingResultData.wDebitDt };
                ModelBase _param = new ModelBase() { bData = _item, bFunctionCd = FunctionCd, bRowID = BookingResultData.RowID, bRefNo = "" };
                CreatePopup(typeof(UcRelatedCashTransferView), "", _param, true);
                if (ActionBookingShowTicketResultData.pBookingShowTicketResult != null && !string.IsNullOrEmpty(_param.bRefNo) && ActionBookingShowTicketResultData.pBookingShowTicketResult.wReceiptNo != _param.bRefNo)
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wReceiptNo = _param.bRefNo;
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

            if (UcAdditionalExpensesLstVM != null && UcAdditionalExpensesLstVM.AdditionalExpensesList != null && UcAdditionalExpensesLstVM.AdditionalExpensesList.Count > 0) {
                foreach (AdditionalExpensesDetails result in UcAdditionalExpensesLstVM.AdditionalExpensesList) {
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
                    objAdditionalExpensesResult.SetAdditionalExpenses.wReceiptNo = result.wReceiptNo == null ? string.Empty : result.wReceiptNo;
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
                            //objVoucher.wBookingRid = result.wBookingRefRid;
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
            AdditionalFee = 0;
            if (UcAdditionalExpensesLstVM.AdditionalExpensesList != null && UcAdditionalExpensesLstVM.AdditionalExpensesList.Count > 0) {
                var _additionalExpensesLst = UcAdditionalExpensesLstVM.AdditionalExpensesList.Where(a => a.wBookingStatus.ToUpper().Equals("C") || a.wBookingStatus.ToUpper().Equals("P"));
                if (_additionalExpensesLst != null) {
                    AdditionalFee = Convert.ToInt64(_additionalExpensesLst.Sum(a => a.wTotalAmt));
                }
            }
        }

        private void SetBookingActivityLogForUpdate() {
            string wCategory = string.Empty;
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel item in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "BOOKING_CATEGORY").ToList()) {
                    if (item.wTitle.ToUpper().Equals("SHOW TICKET")) {
                        wCategory = item.wCode;
                        break;
                    }
                }
            }
            if (string.IsNullOrEmpty(wCategory)) {
                wCategory = "SHOW";
            }
        }

        private SetBookingResult SetBookingDetailObject() {
            ActionBookingShowTicketResultData.pBookingResult.wRefNo = this.BookingResultData?.wRefNo;
            ActionBookingShowTicketResultData.pBookingResult.wGUID = Guid.NewGuid();
            ActionBookingShowTicketResultData.pBookingResult.wBookingType = "SHOWTICKET";
            __nonceGuid = Convert.ToString(ActionBookingShowTicketResultData.pBookingResult.wGUID);

            ActionBookingShowTicketResultData.pBookingResult.wDebitCounterRid = Convert.ToInt64(UcStrCounterAndAccountVM.wDebitStrCounter);
            ActionBookingShowTicketResultData.pBookingResult.wReqCounterRid = !string.IsNullOrEmpty(UcStrCounterAndAccountVM.wReqStrCounter) ? Convert.ToInt64(UcStrCounterAndAccountVM.wReqStrCounter) : 0;
            ActionBookingShowTicketResultData.pBookingResult.wAgentCode = UcStrCounterAndAccountVM.UcAgentVM.wAgentCode;

            ActionBookingShowTicketResultData.pBookingResult.wReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested;
            ActionBookingShowTicketResultData.pBookingResult.wDebitAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount;

            ActionBookingShowTicketResultData.pBookingResult.wReqCustomerRid = !string.IsNullOrEmpty(UcStrCounterAndAccountVM.wClientRequested) ? Convert.ToInt64(UcStrCounterAndAccountVM.wClientRequested) : 0;
            ActionBookingShowTicketResultData.pBookingResult.wDebitCustomerRid = !string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitClientAccount) ? Convert.ToInt64(UcStrCounterAndAccountVM.wDebitClientAccount) : 0;

            ActionBookingShowTicketResultData.pBookingResult.wReqDepartment = UcStrCounterAndAccountVM.wDepartmentRequested;
            ActionBookingShowTicketResultData.pBookingResult.wReqUserRid = !string.IsNullOrEmpty(UcStrCounterAndAccountVM.wStaffRequested) ? Convert.ToInt64(UcStrCounterAndAccountVM.wStaffRequested) : 0;

            ActionBookingShowTicketResultData.pBookingResult.wAsstBooker = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.ComboText) ? string.Empty : UcStrCounterAndAccountVM.ComboText;
            ActionBookingShowTicketResultData.pBookingResult.wAssBookerTel = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wAssistantBookerPhn) ? string.Empty : UcStrCounterAndAccountVM.wAssistantBookerPhn;
            ActionBookingShowTicketResultData.pBookingResult.wApprovalAgentCodeIn = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wOwnerCode) ? string.Empty : UcStrCounterAndAccountVM.wOwnerCode;

            ActionBookingShowTicketResultData.pBookingResult.wCrtDt = RollsMary.Share.Utils.Now;
            ActionBookingShowTicketResultData.pBookingResult.wCrtBy = base.UpdateUserRid ?? 0;
            ActionBookingShowTicketResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
            ActionBookingShowTicketResultData.pBookingResult.wUpdDt = RollsMary.Share.Utils.Now;
            ActionBookingShowTicketResultData.pBookingResult.wDebitDt = (DateTime)UcDebitDateVM.wDebitDate;
            ActionBookingShowTicketResultData.pBookingResult.wExpDt = (DateTime)UcDebitDateVM.wExpenseDateTime;
            ActionBookingShowTicketResultData.pBookingResult.wTravePkgRid = (string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) || !UcTravelPackageVM.IsUseTravelPackage) ? 0 : Convert.ToInt64(UcTravelPackageVM.wTravePkgRid);
            ActionBookingShowTicketResultData.pBookingResult.wEventCodeRid = ((UcTravelPackageVM.wEventCodeRid) == 0) ? 0 : UcTravelPackageVM.wEventCodeRid;
            if (BookingResultData != null && BookingResultData.RowID > 0) {
                ActionBookingShowTicketResultData.pBookingResult.RowID = BookingResultData.RowID;
            }
            if ((Status == "CL" || Status == "RF")) {
                ActionBookingShowTicketResultData.pBookingResult.wCancelDt = (DateTime)UcDebitDateVM.wCancelDate;
                ActionBookingShowTicketResultData.pBookingResult.wCancelBy = LoginInfo.wUserRid.GetValueOrDefault(0);
                ActionBookingShowTicketResultData.pBookingResult.wCancelReasonCd = UcDebitDateVM.wCancelReason;
            }
            if (Status == "RF") {
                ActionBookingShowTicketResultData.pBookingResult.wCancelDebitDt = (DateTime)UcDebitDateVM.wCancelDebitDate;
            }
            ActionBookingShowTicketResultData.pBookingResult.wOtherReason = UcDebitDateVM.wOtherReason == null ? string.Empty : UcDebitDateVM.wOtherReason;
            ActionBookingShowTicketResultData.pBookingResult.wDeptFollwedCd = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDeptFollwedCd) ? string.Empty : UcStrCounterAndAccountVM.wDeptFollwedCd;
            ActionBookingShowTicketResultData.pBookingResult.wStaffTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wStaffTelephone) ? string.Empty : UcStrCounterAndAccountVM.wStaffTelephone;
            ActionBookingShowTicketResultData.pBookingResult.wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? UcStrCounterAndAccountVM.wStaffFollwedRid : -1;
            ActionBookingShowTicketResultData.pBookingResult.wAsstBookerEmail = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wAsstBookerEmail) ? string.Empty : UcStrCounterAndAccountVM.wAsstBookerEmail;
            ActionBookingShowTicketResultData.pBookingResult.wOwnerAuthTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wOwnerAuthTelephone) ? string.Empty : UcStrCounterAndAccountVM.wOwnerAuthTelephone;
            ActionBookingShowTicketResultData.pBookingResult.wDepositAmt = UcStrCounterAndAccountVM.wDepositAmt;
            ActionBookingShowTicketResultData.pBookingResult.wDepositDebitDt = UcStrCounterAndAccountVM.wDepositDebitDate ?? DateTime.Today;
            ActionBookingShowTicketResultData.pBookingResult.wBookingStatus = Status;

            return ActionBookingShowTicketResultData.pBookingResult;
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

        private void SetShowTicketPriceGrid() {
            if (SelectedShow != null) {
                GetShowTicketPriceByBookingShowIdRt pRt = new GetShowTicketPriceByBookingShowIdRt {
                    bIp = LoginInfo.wCurrentIp,
                    ShowId = Convert.ToInt64(SelectedShow.Key),
                    //New --> 加載票務
                    //Edit --> P狀態下加載最新票務
                    //     --> 非P狀態下，加載已確認票務
                    BookingShowId = (IsFirstLoad || (!string.IsNullOrWhiteSpace(__originalBookingStatus) && __originalBookingStatus != "P")) ? ActionBookingShowTicketResultData.pBookingShowTicketResult.RowID : 0
                };

                ActionBookingShowTicketResultData.pBookingShowTicketResult.wShowRid = Convert.ToInt64(SelectedShow.Key);

                GetShowTicketPriceByBookingShowIdRp _result = __repository.GetShowTicketPriceByBookingShowID(pRt);
                if (_result.wLst != null) {
                    ActionBookingShowTicketResultData.pShowTicketPriceLstResult = _result.wLst;
                    if (ActionBookingShowTicketResultData.pBookingShowTicketResult.RowID > 0 && ActionBookingShowTicketResultData.pShowTicketPriceLstResult.Length > 0) {
                        foreach (var item in ActionBookingShowTicketResultData.pShowTicketPriceLstResult) {
                            item.wBookingShowRid = ActionBookingShowTicketResultData.pBookingShowTicketResult.RowID;
                        }
                    }
                }

                if (ActionBookingShowTicketResultData.pShowTicketPriceLstResult != null) {
                    List<BookingShowTicketTemp> _lstTemp = new List<BookingShowTicketTemp>();
                    foreach (GetShowTicketPriceByBookingShowIdResult item in ActionBookingShowTicketResultData.pShowTicketPriceLstResult) {
                        BookingShowTicketTemp _obj = new BookingShowTicketTemp(__repository);

                        _obj.wRowID = item.wBookingShowTicketRid;
                        _obj.wQuantity = item.wQuantity;
                        _obj.wTicketType = item.wTicketType;
                        _obj.wShowTicketPriceId = item.wShowTicketPriceRid;
                        _obj.wCost = IsScalpedTicket ? item.wUpdatedCost : item.wCost;
                        _obj.wAmount = IsScalpedTicket ? item.wUpdatedAmount : item.wAmount;
                        _obj.wBookingShowId = item.wBookingShowRid;
                        _obj.IsInProgress = IsInProgress;
                        _obj.IsScalpedTicket = IsScalpedTicket;
                        _obj.IsCostAndPriceEnable = IsScalpedTicket && IsInProgress;
                        _obj.IsCostEnable = IsScalpedTicket;
                        _lstTemp.Add(_obj);
                    }
                    foreach (BookingShowTicketTemp item in _lstTemp) {
                        item.TempActionBookingShowTicketResultData = ActionBookingShowTicketResultData;
                        item.ChildBookingShowTicketLstTemp = _lstTemp;
                    }
                    BookingShowTicketLstTemp = _lstTemp;
                }
            }
        }

        private void SetShowTicketValues() {
            if (BookingShowTicketLstTemp != null && BookingShowTicketLstTemp.Count > 0) {
                foreach (var item in BookingShowTicketLstTemp) {
                    item.IsCostAndPriceEnable = (item.IsInProgress && item.IsScalpedTicket);
                    item.IsCostEnable = (item.IsScalpedTicket);
                    if (item.IsInProgress) {
                        if (ActionBookingShowTicketResultData != null && ActionBookingShowTicketResultData.pShowTicketPriceLstResult != null && ActionBookingShowTicketResultData.pShowTicketPriceLstResult.Length > 0) {
                            var _item = ActionBookingShowTicketResultData.pShowTicketPriceLstResult.FirstOrDefault(s => s.wShowTicketPriceRid == item.wShowTicketPriceId);
                            if (_item != null) {
                                if (!IsFirstLoad) {
                                    _item.wUpdatedAmount = item.wAmount;
                                    _item.wUpdatedCost = item.wCost;
                                } else {
                                    item.wAmount = item.IsScalpedTicket ? _item.wUpdatedAmount : _item.wAmount;
                                    item.wCost = item.IsScalpedTicket ? _item.wUpdatedCost : _item.wCost;
                                }
                            }
                        }
                    }
                }
                CalculateTicketDetails();
            }
        }

        private void SetTotalExpenseAmt() {
            switch (PaymentMethod) {
                case "DC":
                case "CASH":
                case "BT":
                case "AP": //Alipay
                case "OS": //Oversea
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wExpenseAmt = 0;
                    break;

                case "DA":
                case "ST-CASH": //Sun Travel-Cash
                case "ST-AP": //Sun Travel-Alipay
                case "ST-BT": //Sun Travel-Bank Transfer
                case "ST-CC": //Sun Travel-Credit Card
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wExpenseAmt = ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalAmt;
                    break;

                case "GC":
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wExpenseAmt = ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalAmt;
                    break;

                default:
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wExpenseAmt = 0;
                    break;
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

        private void ShowTicketPriceQtyChangeFn() {
            SetShowTicketValues();
            IsTicketAmountChange = true;
        }

        private void TotalAmtChangeFn() {
            SetTotalExpenseAmt();
        }

        private bool ValidateCommonBookingObject() {
            if (!ValidateAutoComplete()) return false;
            if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDebitStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wShowTicket, " " + Lang.wDebitServiceCounter)));
                return false;
            } else if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wReqStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wShowTicket, " " + Lang.wStrCntRequestedForBooking)));
                return false;
            } else if (UcStrCounterAndAccountVM.UcAgentVM.AgentData == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wShowTicket, " " + Lang.wAccountRequest)));
                return false;
            } else if (UcStrCounterAndAccountVM.UcAgentVM1.AgentData == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wShowTicket, " " + Lang.wDebitAccount)));
                return false;
            }
            //确认消费时要check確認戶主/授權人
            if (ActionBookingShowTicketResultData?.pBookingShowTicketResult?.wBookingStatus == "C" && UcStrCounterAndAccountVM.UcAgentVM.AgentData?.wType == "AGENT" && string.IsNullOrEmpty(UcStrCounterAndAccountVM.cmbOwnerText)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wShowTicket, " " + Lang.wAccOwnerAuthorizer)));
                return false;
            }
            if (ActionBookingShowTicketResultData?.pBookingShowTicketResult?.wBookingStatus == "C" && PaymentMethod == "GC" && UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wShowTicket, " " + Lang.wStaffReqForBooking)));
                return false;
            }
            if (Status != "P" && Status != "CL" && Status != "UQ" && Status != "RF") {
                if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDepartmentRequested))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wShowTicket, " " + Lang.wDepReqForBooking)));
                    return false;
                } else if (UcDebitDateVM.wExpenseDateTime == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wShowTicket, " " + Lang.txtExpenseDateTime)));
                    return false;
                } else if (UcDebitDateVM.wDebitDate == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wShowTicket, " " + Lang.txtDebitDate)));
                    return false;
                }

                //If clicked on ticket collection
                if (IsTicketCollection) {
                    if (string.IsNullOrWhiteSpace(ActionBookingShowTicketResultData.pTicketCollectionResult.wTicCollPoint)) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.ShowTicketBookingDetails, " " + Lang.wTicketCollectionPoint)));
                        return false;
                    }
                    if (string.IsNullOrWhiteSpace(ActionBookingShowTicketResultData.pTicketCollectionResult.wCollRemark)) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketCollection, " " + Lang.wRemarks)));
                        return false;
                    }
                    ActionBookingShowTicketResultData.pTicketCollectionResult.wIsCollected = "true";
                    ActionBookingShowTicketResultData.pTicketCollectionResult.wCollDate = DateTime.Now;
                }
                if (ActionBookingShowTicketResultData.pBookingShowTicketResult.wHaveTicket == 'Y' && (ActionBookingShowTicketResultData.pBookingShowTicketResult.wGetTicketTime == null || ActionBookingShowTicketResultData.pBookingShowTicketResult.wGetTicketTime == DateTime.MinValue)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.ShowTicketBookingDetails, " " + Lang.wGetTicketTime)));
                    return false;
                }
                if (IsShowExtraName && string.IsNullOrWhiteSpace(wOtherName)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.ShowTicketBookingDetails, " " + Lang.wOtherName)));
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
            if (Status != "P") {
                if ((!((!string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) ? Convert.ToInt64(UcTravelPackageVM.wTravePkgRid) : 0) > 0) && UcTravelPackageVM.IsUseTravelPackage)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wShowTicket, " " + Lang.wTravelPackage)));
                    return false;
                }
            }
            if (!UcDebitDateVM.ValidateCancelStatus(Status, Lang.wShowTicket)) {
                return false;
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
            //表演
            if (SelectedShow == null) {
                if (!string.IsNullOrWhiteSpace(ShowTextName) && ShowLst != null && ShowLst.Count > 0) {
                    if (ShowLst.Where(obj => obj.Title == ShowTextName).ToList().Count == 0) {
                        ShowTextName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgShowError);
                        return false;
                    } else {
                        SelectedShow = ShowLst.Where(dl => dl.Title == ShowTextName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(ShowTextName) && (ShowLst == null || ShowLst.Count == 0)) {
                    ShowTextName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgShowError);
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

        private bool ValidateShowBooking() {
            if (!ValidateCommonBookingObject()) {
                return false;
            } else if (!ValidateShowBookingObject()) {
                return false;
            }
            return true;
        }

        private bool ValidateShowBookingObject() {
            if (Status != "P" && Status != "CL" && Status != "UQ" && Status != "RF") {
                if (string.IsNullOrEmpty(ActionBookingShowTicketResultData.pBookingShowTicketResult.wOrderNo) || ActionBookingShowTicketResultData.pBookingShowTicketResult.wOrderNo.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.ShowTicketBookingDetails, " " + Lang.wOrderNo)));
                    return false;
                } else if (string.IsNullOrEmpty(ActionBookingShowTicketResultData.pBookingShowTicketResult.wCurrCode) || ActionBookingShowTicketResultData.pBookingShowTicketResult.wCurrCode.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.ShowTicketBookingDetails, " " + Lang.msgCurrencyError)));
                    return false;
                } else if (ActionBookingShowTicketResultData.pBookingShowTicketResult.wShowRid <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.ShowTicketBookingDetails, " " + Lang.msgShowError)));
                    return false;
                } else if (ActionBookingShowTicketResultData.pBookingShowTicketResult.wShowDt == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.ShowTicketBookingDetails, " " + Lang.txtShowDateTime)));
                    return false;
                } else if (ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalQuantity <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.ShowTicketBookingDetails, " " + Lang.txtTotalQuantity)));
                    return false;
                } else if (ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalAmt < 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.ShowTicketBookingDetails, " " + Lang.txtTotalAmt)));
                    return false;
                } else if (string.IsNullOrEmpty(ActionBookingShowTicketResultData.pBookingShowTicketResult.wPaymentMethod) || ActionBookingShowTicketResultData.pBookingShowTicketResult.wPaymentMethod.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgPaymentMethodError));
                    return false;
                }
            }
            return true;
        }
        #endregion PRIVATE FUNCTIONS

        #region PUBLIC FUNCTIONS
        public void CalculateTicketDetails() {
            int quentitySum = 0;
            decimal totalCost = 0;
            decimal totalAmount = 0;

            if (BookingShowTicketLstTemp != null && BookingShowTicketLstTemp.Count > 0) {
                if (ActionBookingShowTicketResultData == null)
                    ActionBookingShowTicketResultData = BookingShowTicketLstTemp[0].TempActionBookingShowTicketResultData;

                if (ActionBookingShowTicketResultData != null) {
                    foreach (BookingShowTicketTemp item in BookingShowTicketLstTemp) {
                        quentitySum += item.wQuantity;

                        totalCost = totalCost + (item.wCost * item.wQuantity);
                        totalAmount = totalAmount + (item.wAmount * item.wQuantity);
                    }
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalAmt = totalAmount;
                    TotalAmount = totalAmount;
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalCost = totalCost;
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalQuantity = quentitySum;
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wExpenseAmt = 0;
                    if (ActionBookingShowTicketResultData.pBookingShowTicketResult.wPaymentMethod == "DA" ||
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wPaymentMethod == "GC" ||
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wPaymentMethod == "ST-CASH" ||
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wPaymentMethod == "ST-AP" ||
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wPaymentMethod == "ST-BT" ||
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wPaymentMethod == "ST-CC") {
                        ActionBookingShowTicketResultData.pBookingShowTicketResult.wExpenseAmt = ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalAmt;
                    }
                }
            } else {
                TotalAmount = 0;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalCost = 0;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalQuantity = 0;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wExpenseAmt = 0;
            }
        }

        public void SetDefualtValue(ActionBookingShowTicketRt rt) {
            string tempStatus = ActionBookingShowTicketResultData?.pBookingShowTicketResult?.wBookingStatus ?? "P";
            if (tempStatus == "P" || tempStatus == "UQ" || tempStatus == "RF" || tempStatus == "CL") {
                rt.pResult.pBookingResult.wReqDepartment = (rt.pResult.pBookingResult.wReqDepartment ?? "") == "" ? "0" : rt.pResult.pBookingResult.wReqDepartment;
                rt.pResult.pBookingShowTicketResult.wOrderNo = (rt.pResult.pBookingShowTicketResult.wOrderNo = rt.pResult.pBookingShowTicketResult.wOrderNo ?? "0") == "" ? "0" : rt.pResult.pBookingShowTicketResult.wOrderNo;
                rt.pResult.pBookingShowTicketResult.wCurrCode = (rt.pResult.pBookingShowTicketResult.wCurrCode = rt.pResult.pBookingShowTicketResult.wCurrCode ?? "HKD") == "" ? "HKD" : rt.pResult.pBookingShowTicketResult.wCurrCode;
                rt.pResult.pBookingShowTicketResult.wOtherName = (rt.pResult.pBookingShowTicketResult.wOtherName = rt.pResult.pBookingShowTicketResult.wOtherName ?? "0") == "" ? "0" : rt.pResult.pBookingShowTicketResult.wOtherName;
                rt.pResult.pBookingShowTicketResult.wShowRid = rt.pResult.pBookingShowTicketResult.wShowRid <= 0 ? -1 : rt.pResult.pBookingShowTicketResult.wShowRid;
                rt.pResult.pBookingShowTicketResult.wPaymentMethod = (rt.pResult.pBookingShowTicketResult.wPaymentMethod = rt.pResult.pBookingShowTicketResult.wPaymentMethod ?? "DA") == "" ? "DA" : rt.pResult.pBookingShowTicketResult.wPaymentMethod;
            }
        }
        #endregion PUBLIC FUNCTIONS

        #region PUBLIC CLASS
        public class BookingShowTicketTemp : BookingShowTicketInfoDtlViewModel {
            public BookingShowTicketTemp(IBookingRepository pbookingRepository) : base(pbookingRepository) {
            }

            private ActionBookingShowTicketRt __tempActionBookingShowTicketResultData;
            public ActionBookingShowTicketRt TempActionBookingShowTicketResultData {
                get { return __tempActionBookingShowTicketResultData; }
                set { Set(() => TempActionBookingShowTicketResultData, ref __tempActionBookingShowTicketResultData, value); }
            }

            private bool __isCostAndPriceEnable;
            public bool IsCostAndPriceEnable {
                get { return __isCostAndPriceEnable; }
                set { Set(() => IsCostAndPriceEnable, ref __isCostAndPriceEnable, value); }
            }

            private bool __isCostEnable;
            public bool IsCostEnable {
                get { return __isCostEnable; }
                set { Set(() => IsCostEnable, ref __isCostEnable, value); }
            }

            private new bool __isInProgress;
            public new bool IsInProgress {
                get { return __isInProgress; }
                set { Set(() => IsInProgress, ref __isInProgress, value); }
            }

            private bool __isQuantityEnable = true;
            public bool IsQuantityEnable {
                get { return __isQuantityEnable; }
                set { Set(() => IsQuantityEnable, ref __isQuantityEnable, value); }
            }

            private new bool __isScalpedTicket;
            public new bool IsScalpedTicket {
                get { return __isScalpedTicket; }
                set { Set(() => IsScalpedTicket, ref __isScalpedTicket, value); }
            }

            private int __wQuantity;
            public int wQuantity {
                get { return __wQuantity; }
                set {
                    Set(() => wQuantity, ref __wQuantity, value);
                    BookingShowTicketLstTemp = this.ChildBookingShowTicketLstTemp;
                }
            }

            private List<BookingShowTicketTemp> __childBookingShowTicketLstTemp;
            public List<BookingShowTicketTemp> ChildBookingShowTicketLstTemp {
                get { return __childBookingShowTicketLstTemp; }
                set { Set(() => ChildBookingShowTicketLstTemp, ref __childBookingShowTicketLstTemp, value); }
            }

            private long __rowID;
            public long wRowID {
                get { return __rowID; }
                set { Set(() => wRowID, ref __rowID, value); }
            }

            private decimal __wAmount;
            public decimal wAmount {
                get { return __wAmount; }
                set {
                    Set(() => wAmount, ref __wAmount, value);
                    BookingShowTicketLstTemp = this.ChildBookingShowTicketLstTemp;
                }
            }

            private long __wBookingShowId;
            public long wBookingShowId {
                get { return __wBookingShowId; }
                set { Set(() => wBookingShowId, ref __wBookingShowId, value); }
            }

            private decimal __wCost;
            public decimal wCost {
                get { return __wCost; }
                set {
                    Set(() => wCost, ref __wCost, value);
                    BookingShowTicketLstTemp = this.ChildBookingShowTicketLstTemp;
                }
            }

            private long __wShowRId;
            public long wShowRId {
                get { return __wShowRId; }
                set { Set(() => wShowRId, ref __wShowRId, value); }
            }

            private long __wShowTicketPriceId;
            public long wShowTicketPriceId {
                get { return __wShowTicketPriceId; }
                set { Set(() => wShowTicketPriceId, ref __wShowTicketPriceId, value); }
            }

            private string __wTicketType;
            public string wTicketType {
                get { return __wTicketType; }
                set { Set(() => wTicketType, ref __wTicketType, value); }
            }
        }
        #endregion PUBLIC CLASS
    }
}