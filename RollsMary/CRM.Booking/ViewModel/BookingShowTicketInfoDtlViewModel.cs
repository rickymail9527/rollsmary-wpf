using CRM.Booking.BookingReceipt;
using CRM.Booking.BookingService;
using CRM.Booking.Helper;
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
            if (__UcStrCounterAndAccountVM != null) {
                __UcStrCounterAndAccountVM.PropertyChanged -= __UcStrCounterAndAccountVM_PropertyChanged;
                __UcStrCounterAndAccountVM.UcAgentVM.PropertyChanged -= __UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                __UcStrCounterAndAccountVM.Cleanup();
            }

            if (__ucAdditionalExpensesLstVM != null) {
                __ucAdditionalExpensesLstVM.Cleanup();
            }
            if (_UCDebitDateVM != null) {
                _UCDebitDateVM.PropertyChanged -= _UCDebitDateVM_PropertyChanged;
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
            if (__ucExpenseDateTime != null) {
                __ucExpenseDateTime.PropertyChanged -= __ucExpenseDateTime_PropertyChanged;
                __ucExpenseDateTime.Cleanup();
            }
            if (__ucBookingRelatedExpTranLstVM != null) {
                __ucBookingRelatedExpTranLstVM.PropertyChanged -= __ucBookingRelatedExpTranLstVM_PropertyChanged;
                __ucBookingRelatedExpTranLstVM.Cleanup();
                __ucBookingRelatedExpTranLstVM = null;
            }
            if (__ucDocumentLstViewModel != null)
                __ucDocumentLstViewModel.PropertyChanged -= __ucDocumentLstViewModel_PropertyChanged;
            if (__ucCashTransferVM != null) {
                __ucCashTransferVM.PropertyChanged -= __ucCashTransferVM_PropertyChanged;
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
        private bool __isInitState = false;
        private long RowID;
        private GetBookingShowTicketResult __oldShowTicketResult;
        private IBookingRepository __repository;
        private List<GetShow_BookingResult> __Show = new List<GetShow_BookingResult>();
        private ObservableCollection<SeteVoucherResult> __oldVoucherLstData;
        private string __nonceGuid = string.Empty;
        private string __original_Status = string.Empty;
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        private ActionBookingShowTicketRt __actionBookingShowTicketResultData;
        public ActionBookingShowTicketRt ActionBookingShowTicketResultData {
            get { return __actionBookingShowTicketResultData; }
            set {
                Set(() => ActionBookingShowTicketResultData, ref __actionBookingShowTicketResultData, value);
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
                RaisePropertyChanged("ActionBookingTravelPkgResultData");
            }
        }

        private AdditionalExpensesDetails __additionalExpense;
        public AdditionalExpensesDetails AdditionalExpense {
            get { return this.__additionalExpense; }
            set {
                Set(() => AdditionalExpense, ref __additionalExpense, value);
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

        private bool __isDisplayAddionalExpenseMsg;
        public bool IsDisplayAddionalExpenseMsg {
            get { return __isDisplayAddionalExpenseMsg; }
            set {
                Set(() => IsDisplayAddionalExpenseMsg, ref __isDisplayAddionalExpenseMsg, value);
            }
        }

        private bool __isEnable;
        public bool IsEnable {
            get { return __isEnable; }
            set {
                Set(() => IsEnable, ref __isEnable, value);
            }
        }

        private bool __isEnableCurrency = true;
        public bool IsEnableCurrency {
            get { return this.__isEnableCurrency; }
            set {
                Set(() => IsEnableCurrency, ref __isEnableCurrency, value);
            }
        }

        private bool __isEnableExpAmount = true;
        public bool IsEnableExpAmount {
            get { return this.__isEnableExpAmount; }
            set {
                Set(() => IsEnableExpAmount, ref __isEnableExpAmount, value);
            }
        }

        private bool __isEnableOrderNo = true;
        public bool IsEnableOrderNo {
            get { return this.__isEnableOrderNo; }
            set {
                Set(() => IsEnableOrderNo, ref __isEnableOrderNo, value);
            }
        }

        private bool __isEnablePaymentMethod = true;
        public bool IsEnablePaymentMethod {
            get { return this.__isEnablePaymentMethod; }
            set {
                Set(() => IsEnablePaymentMethod, ref __isEnablePaymentMethod, value);
            }
        }
        private bool __isPaymentMethod_DC = true;
        public bool IsPaymentMethod_DC {
            get { return this.__isPaymentMethod_DC; }
            set {
                Set(() => IsPaymentMethod_DC, ref __isPaymentMethod_DC, value);
            }
        }
        private bool __isEnableShow = true;
        public bool IsEnableShow {
            get { return this.__isEnableShow; }
            set {
                Set(() => IsEnableShow, ref __isEnableShow, value);
            }
        }

        //專俾全日既Show用的, 用戶堅持要只顯示日
        private bool __isEnableShowDateOnly = true;
        public bool IsEnableShowDateOnly {
            get { return __isEnableShowDateOnly; }
            set {
                Set(() => IsEnableShowDateOnly, ref __isEnableShowDateOnly, value);
            }
        }

        private bool __isEnableShowDateTime = true;
        public bool IsEnableShowDateTime {
            get { return this.__isEnableShowDateTime; }
            set {
                Set(() => IsEnableShowDateTime, ref __isEnableShowDateTime, value);
            }
        }

        private bool __isEnableSupplier = true;
        public bool IsEnableSupplier {
            get { return this.__isEnableSupplier; }
            set {
                Set(() => IsEnableSupplier, ref __isEnableSupplier, value);
            }
        }

        private bool __isEnableTicketCollected = true;
        public bool IsEnableTicketCollected {
            get { return this.__isEnableTicketCollected; }
            set {
                Set(() => IsEnableTicketCollected, ref __isEnableTicketCollected, value);
            }
        }

        private bool __isEnableTicketCollectionDateTime = true;
        public bool IsEnableTicketCollectionDateTime {
            get { return this.__isEnableTicketCollectionDateTime; }
            set {
                Set(() => IsEnableTicketCollectionDateTime, ref __isEnableTicketCollectionDateTime, value);
            }
        }

        private bool __isEnableTicketCollectionPoint = true;
        public bool IsEnableTicketCollectionPoint {
            get { return this.__isEnableTicketCollectionPoint; }
            set {
                Set(() => IsEnableTicketCollectionPoint, ref __isEnableTicketCollectionPoint, value);
            }
        }

        private bool __isEnableTicketCollectionRemark = true;
        public bool IsEnableTicketCollectionRemark {
            get { return this.__isEnableTicketCollectionRemark; }
            set {
                Set(() => IsEnableTicketCollectionRemark, ref __isEnableTicketCollectionRemark, value);
            }
        }

        private bool __isEnableTicketDetailReceiptNo = true;
        public bool IsEnableTicketDetailReceiptNo {
            get { return this.__isEnableTicketDetailReceiptNo; }
            set {
                Set(() => IsEnableTicketDetailReceiptNo, ref __isEnableTicketDetailReceiptNo, value);
            }
        }

        private bool __isEnableTicketDetailsGrid = true;
        public bool IsEnableTicketDetailsGrid {
            get { return this.__isEnableTicketDetailsGrid; }
            set {
                Set(() => IsEnableTicketDetailsGrid, ref __isEnableTicketDetailsGrid, value);
                if (BookingShowTicketLstTemp != null && BookingShowTicketLstTemp.Count > 0) {
                    foreach (var item in BookingShowTicketLstTemp) {
                        item.IsQuantityEnable = value;
                    }
                }
            }
        }

        private bool __isEnableTicketDetailsRemark = true;
        public bool IsEnableTicketDetailsRemark {
            get { return this.__isEnableTicketDetailsRemark; }
            set {
                Set(() => IsEnableTicketDetailsRemark, ref __isEnableTicketDetailsRemark, value);
            }
        }

        private bool __isEnableTotalAmount = true;
        public bool IsEnableTotalAmount {
            get { return this.__isEnableTotalAmount; }
            set {
                Set(() => IsEnableTotalAmount, ref __isEnableTotalAmount, value);
            }
        }

        private bool __isEnableTotalCost = true;
        public bool IsEnableTotalCost {
            get { return this.__isEnableTotalCost; }
            set {
                Set(() => IsEnableTotalCost, ref __isEnableTotalCost, value);
            }
        }

        private bool __isEnableTotalQuantity = true;
        public bool IsEnableTotalQuantity {
            get { return this.__isEnableTotalQuantity; }
            set {
                Set(() => IsEnableTotalQuantity, ref __isEnableTotalQuantity, value);
            }
        }

        private bool __isEnableTravelAgency = true;
        public bool IsEnableTravelAgency {
            get { return this.__isEnableTravelAgency; }
            set {
                Set(() => IsEnableTravelAgency, ref __isEnableTravelAgency, value);
            }
        }

        private bool __isEnableUseBlackCard = true;
        public bool IsEnableUseBlackCard {
            get { return this.__isEnableUseBlackCard; }
            set {
                Set(() => IsEnableUseBlackCard, ref __isEnableUseBlackCard, value);
            }
        }

        private bool __isEnableVoucherAddBtn = true;
        public bool IsEnableVoucherAddBtn {
            get { return this.__isEnableVoucherAddBtn; }
            set {
                Set(() => IsEnableVoucherAddBtn, ref __isEnableVoucherAddBtn, value);
            }
        }

        private bool __isEnableVoucherRemoveBtn = true;
        public bool IsEnableVoucherRemoveBtn {
            get { return this.__isEnableVoucherRemoveBtn; }
            set {
                Set(() => IsEnableVoucherRemoveBtn, ref __isEnableVoucherRemoveBtn, value);
            }
        }

        private bool __isFirstLoad;
        public bool IsFirstLoad {
            get { return __isFirstLoad; }
            set {
                Set(() => IsFirstLoad, ref __isFirstLoad, value);
            }
        }

        private bool __isHaveTicketEnabled;
        public bool IsHaveTicketEnabled {
            get { return __isHaveTicketEnabled; }
            set {
                Set(() => IsHaveTicketEnabled, ref __isHaveTicketEnabled, value);
            }
        }

        private bool __isInProgress;
        public bool IsInProgress {
            get { return __isInProgress; }
            set {
                Set(() => IsInProgress, ref __isInProgress, value);
                if (BookingShowTicketLstTemp != null && BookingShowTicketLstTemp.Count > 0) {
                    foreach (var item in BookingShowTicketLstTemp) {
                        item.IsInProgress = value;
                        item.IsCostAndPriceEnable = (value && IsScalpedTicket);
                        item.IsCostEnable = (IsScalpedTicket);
                    }
                }
                if (IsFirstLoad) {
                    SetShowTicketValues();
                }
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

        private bool __isScalpedTicket;
        public bool IsScalpedTicket {
            get { return __isScalpedTicket; }
            set {
                Set(() => IsScalpedTicket, ref __isScalpedTicket, value);
                if (BookingShowTicketLstTemp != null && BookingShowTicketLstTemp.Count > 0) {
                    foreach (var item in BookingShowTicketLstTemp) {
                        item.IsScalpedTicket = value;
                        item.IsCostAndPriceEnable = (item.IsInProgress && item.IsScalpedTicket);
                        item.IsCostEnable = (item.IsScalpedTicket);
                        if (ActionBookingShowTicketResultData != null && ActionBookingShowTicketResultData.pShowTicketPriceLstResult != null && ActionBookingShowTicketResultData.pShowTicketPriceLstResult.Length > 0) {
                            var _item = ActionBookingShowTicketResultData.pShowTicketPriceLstResult.FirstOrDefault(s => s.wShowTicketPriceRid == item.wShowTicketPriceId);
                            if (_item != null) {
                                item.wAmount = (long)(item.IsScalpedTicket ? _item.wUpdatedAmount : _item.wAmount);
                                item.wCost = (long)(item.IsScalpedTicket ? _item.wUpdatedCost : _item.wCost);
                            }
                        }
                    }
                }
                CalculateTicketDetails();
            }
        }

        private bool __isShowExtraName;
        public bool IsShowExtraName {
            get { return this.__isShowExtraName; }
            set {
                Set(() => IsShowExtraName, ref __isShowExtraName, value);
            }
        }

        private bool __isShowFullDay;
        public bool IsShowFullDay {
            get { return this.__isShowFullDay; }
            set {
                Set(() => IsShowFullDay, ref __isShowFullDay, value);
            }
        }

        private bool __isTicketAmountChange = false;
        public bool IsTicketAmountChange {
            get { return this.__isTicketAmountChange; }
            set {
                Set(() => IsTicketAmountChange, ref __isTicketAmountChange, value);
            }
        }

        private bool __isTicketCollection = false;
        public bool IsTicketCollection {
            get { return this.__isTicketCollection; }
            set {
                Set(() => IsTicketCollection, ref __isTicketCollection, value);
            }
        }

        private bool __isTicketCollectionEnable = true;
        public bool IsTicketCollectionEnable {
            get { return this.__isTicketCollectionEnable; }
            set {
                Set(() => IsTicketCollectionEnable, ref __isTicketCollectionEnable, value);
            }
        }

        private bool __isTicketDetailEnable = true;
        public bool IsTicketDetailEnable {
            get { return this.__isTicketDetailEnable; }
            set {
                Set(() => IsTicketDetailEnable, ref __isTicketDetailEnable, value);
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

        private char __wHaveTicket = 'N';
        public char wHaveTicket {
            get { return __wHaveTicket; }
            set {
                Set(() => wHaveTicket, ref __wHaveTicket, value);
                if (!__isInitState) {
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

        private GetBookingResult __BookingResultData;
        public GetBookingResult BookingResultData {
            get { return __BookingResultData; }
            set {
                Set(() => BookingResultData, ref __BookingResultData, value);
            }
        }

        //BookingAirTicketResultData
        private GetBookingShowTicketResult __BookingShowTicketResultData;

        public GetBookingShowTicketResult BookingShowTicketResultData {
            get { return __BookingShowTicketResultData; }
            set {
                Set(() => BookingShowTicketResultData, ref __BookingShowTicketResultData, value);
            }
        }

        private GetBookingShowTicketResult __getShowTicketBookingDetailsByPkgId;
        public GetBookingShowTicketResult GetShowTicketBookingDetailsByPkgId {
            get {
                if (__getShowTicketBookingDetailsByPkgId == null) {
                    __getShowTicketBookingDetailsByPkgId = new GetBookingShowTicketResult();
                }
                return __getShowTicketBookingDetailsByPkgId;
            }
            set {
                Set(() => GetShowTicketBookingDetailsByPkgId, ref __getShowTicketBookingDetailsByPkgId, value);
                RaisePropertyChanged("GetShowTicketBookingDetailsByPkgId");
            }
        }

        private GetDocumentByRefTable_ShareRt __getDocumentByRefTableRt;
        public GetDocumentByRefTable_ShareRt GetDocumentByRefTableRt {
            get { return __getDocumentByRefTableRt ?? (__getDocumentByRefTableRt = UcDocumentLstViewModel.GetDocumentByRefTableRt); }
        }

        private GetTaskSheetLst_Base_ShareRt __taskSheetLstRt;
        public GetTaskSheetLst_Base_ShareRt TaskSheetLstRt {
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstViewModel.TaskSheetLstRt); }
        }

        private GetTicketCollectionResult __TicketCollectionResultData;
        public GetTicketCollectionResult TicketCollectionResultData {
            get { return __TicketCollectionResultData; }
            set {
                Set(() => TicketCollectionResultData, ref __TicketCollectionResultData, value);
            }
        }

        private GetTicketCollectionResult __ticketCollectionResultOldData { get; set; }
        private ICommand __addVoucherCmd;
        public ICommand AddVoucherCmd {
            get {
                if (__addVoucherCmd == null) {
                    __addVoucherCmd = new RelayCommand(() => AddVoucher());
                }
                return __addVoucherCmd;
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

        private ICommand __showTicketPriceQtyChange;
        public ICommand ShowTicketPriceQtyChange {
            get {
                if (__showTicketPriceQtyChange == null) {
                    __showTicketPriceQtyChange = new RelayCommand(() => ShowTicketPriceQtyChangeFn());
                }
                return __showTicketPriceQtyChange;
            }
        }

        private ICommand __totalAmtChange;
        public ICommand TotalAmtChange {
            get {
                if (__totalAmtChange == null) {
                    __totalAmtChange = new RelayCommand(() => TotalAmtChangeFn());
                }
                return __totalAmtChange;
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

        private List<BookingShowTicketTemp> __BookingShowTicketLstTemp;
        public List<BookingShowTicketTemp> BookingShowTicketLstTemp {
            get { return __BookingShowTicketLstTemp; }
            set {
                Set(() => BookingShowTicketLstTemp, ref __BookingShowTicketLstTemp, value);
                // CalculateTicketDetails();
            }
        }

        private List<Option> __statusLst;
        public List<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
            }
        }

        private long __additionalFee;
        public long AdditionalFee {
            get { return this.__additionalFee; }
            set {
                Set(() => AdditionalFee, ref __additionalFee, value);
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

        private ShowSuggestionProvider __showProvider;
        public ShowSuggestionProvider ShowProvider {
            get { return this.__showProvider; }
            set { Set(() => ShowProvider, ref __showProvider, value); }
        }


        private ObservableCollection<Option> __showLst;
        public ObservableCollection<Option> ShowLst {
            get { return this.__showLst; }
            set {
                Set(() => ShowLst, ref __showLst, value);
            }
        }

        private ObservableCollection<Option> __ticketChangeOptionLst;
        public ObservableCollection<Option> TicketChangeOptionLst {
            get { return this.__ticketChangeOptionLst; }
            set {
                Set(() => TicketChangeOptionLst, ref __ticketChangeOptionLst, value);
            }
        }

        private ObservableCollection<Option> __travelAgencyLst;
        public ObservableCollection<Option> TravelAgencyLst {
            get { return this.__travelAgencyLst; }
            set {
                Set(() => TravelAgencyLst, ref __travelAgencyLst, value);
            }
        }

        private ObservableCollection<Option> __travelClassLst;
        public ObservableCollection<Option> TravelClassLst {
            get { return this.__travelClassLst; }
            set {
                Set(() => TravelClassLst, ref __travelClassLst, value);
            }
        }

        private ShowTicketCollPointSuggestionProvider __tCPSuggestionProvider;
        public ShowTicketCollPointSuggestionProvider TCPSuggestionProvider {
            get { return __tCPSuggestionProvider; }
            set { Set(() => TCPSuggestionProvider, ref __tCPSuggestionProvider, value); }
        }

        private ObservableCollection<Option> _ticketCollectionPointLst;
        public ObservableCollection<Option> TicketCollectionPointLst {
            get { return this._ticketCollectionPointLst; }
            set {
                Set(() => TicketCollectionPointLst, ref _ticketCollectionPointLst, value);
            }
        }

        private ShowTicketSupplierSuggestionProvider __supplierSuggestionProvider;
        public ShowTicketSupplierSuggestionProvider SupplierSuggestionProvider {
            get { return __supplierSuggestionProvider; }
            set { Set(() => SupplierSuggestionProvider, ref __supplierSuggestionProvider, value); }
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
                if (ActionBookingShowTicketResultData != null && ActionBookingShowTicketResultData.pTicketCollectionResult != null) {
                    ActionBookingShowTicketResultData.pTicketCollectionResult.wTicCollPoint = value != null ? value.Key : string.Empty;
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

        private Option __selectedShow;
        public Option SelectedShow {
            get { return this.__selectedShow; }
            set {
                Set(() => SelectedShow, ref __selectedShow, value);
                if (value != null) {
                    var _getShowResult = __Show.Where(x => x.RowID.ToString() == value.Key).FirstOrDefault();
                    if (_getShowResult != null) {
                        IsShowExtraName = _getShowResult.wIsExtraName == 'Y';
                        wOtherName = string.Empty;
                        if (ActionBookingShowTicketResultData != null && ActionBookingShowTicketResultData.pBookingShowTicketResult != null && _getShowResult.wSupplier > 0) {
                            ActionBookingShowTicketResultData.pBookingShowTicketResult.wTravelAgencyRid = _getShowResult.wSupplier;
                        }

                        if (__oldShowTicketResult.wShowRid != ActionBookingShowTicketResultData.pBookingShowTicketResult.wShowRid || __oldShowTicketResult.wShowRid == 0) {
                            ActionBookingShowTicketResultData.pBookingShowTicketResult.wHaveTicket = _getShowResult.wHaveTicket;
                        }

                        IsShowFullDay = _getShowResult.wIsFullDay == 'Y';
                        wHaveTicket = _getShowResult.wHaveTicket;
                        //預訂該表演時，直接default 該供應商
                        SelectedSupplier = TravelAgencyLst.Where(obj => obj.Key == _getShowResult.wSupplier.ToString()).FirstOrDefault();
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
            get { return this.__selectedSupplier; }
            set {
                Set(() => SelectedSupplier, ref __selectedSupplier, value);
                if (ActionBookingShowTicketResultData != null && ActionBookingShowTicketResultData.pBookingShowTicketResult != null) {
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wTravelAgencyRid = value != null ? Convert.ToInt64(value.Key) : 0;
                }
            }
        }

        private SetBookingResult __setBookingResultOldData { get; set; }
        private string __addionalExpInProgressMsg;
        public string AddionalExpInProgressMsg {
            get { return __addionalExpInProgressMsg; }
            set {
                Set(() => AddionalExpInProgressMsg, ref __addionalExpInProgressMsg, value);
                IsDisplayAddionalExpenseMsg = string.IsNullOrWhiteSpace(value) ? false : true;
            }
        }

        private string __createdBy;
        public string CreatedBy {
            get { return __createdBy; }
            set {
                Set(() => CreatedBy, ref __createdBy, value);
            }
        }

        private string __handleBy;
        public string HandleBy {
            get { return this.__handleBy; }
            set {
                Set(() => HandleBy, ref __handleBy, value);
            }
        }

        private string __paymentMethod;
        public string PaymentMethod {
            get { return __paymentMethod; }
            set {
                Set(() => PaymentMethod, ref __paymentMethod, value);
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wPaymentMethod = PaymentMethod;
                calExpenceAmount();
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
            get { return this.__status; }
            set {
                Set(() => Status, ref __status, value);
            }
        }

        private string __statusName;
        public string StatusName {
            get { return this.__statusName; }
            set {
                Set(() => StatusName, ref __statusName, value);
            }
        }

        private string __wOtherName;
        public string wOtherName {
            get { return __wOtherName; }
            set {
                Set(() => wOtherName, ref __wOtherName, value);
            }
        }
        private string __supplierName;
        public string SupplierName {
            get { return __supplierName; }
            set {
                Set(() => SupplierName, ref __supplierName, value);
            }
        }
        private string __showTextName;
        public string ShowTextName {
            get { return __showTextName; }
            set {
                Set(() => ShowTextName, ref __showTextName, value);
            }
        }
        private string __collPointName;
        public string CollPointName {
            get { return __collPointName; }
            set {
                Set(() => CollPointName, ref __collPointName, value);
            }
        }

        private string CurrentLineGrp {
            get { return string.IsNullOrEmpty(LoginInfo.wLineGrp) ? " " : LoginInfo.wLineGrp; }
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

        private UcDateViewModel __ucExpenseDateTime;
        public UcDateViewModel UcExpenseDateTime {
            get {
                //Load when using control
                if (__ucExpenseDateTime == null) {
                    __ucExpenseDateTime = new UcDateViewModel();
                    __ucExpenseDateTime.PropertyChanged += __ucExpenseDateTime_PropertyChanged;
                    __ucExpenseDateTime.IsShowYear = false;
                    __ucExpenseDateTime.IsShowYearMth = false;
                    __ucExpenseDateTime.IsShowDateText = false;
                    __ucExpenseDateTime.IsShowDate = true;
                    __ucExpenseDateTime.IsShowTime = true;
                }
                return __ucExpenseDateTime;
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

        private UcStrCounterAndAccountViewModel __UcStrCounterAndAccountVM;
        public UcStrCounterAndAccountViewModel UcStrCounterAndAccountVM {
            get {
                //Load when using control
                if (__UcStrCounterAndAccountVM == null) {
                    __UcStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Visible, false, false);
                    __UcStrCounterAndAccountVM.PropertyChanged += __UcStrCounterAndAccountVM_PropertyChanged;
                    __UcStrCounterAndAccountVM.UcAgentVM.PropertyChanged += __UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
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
        #endregion PROPERTY

        #region CONSTRUCTOR
        public BookingShowTicketInfoDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
            __oldShowTicketResult = new GetBookingShowTicketResult();
            __oldVoucherLstData = new ObservableCollection<SeteVoucherResult>();
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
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
                        DebitDate = i == 1 ? this.UCDebitDateVM.wDebitDate : null,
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

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                if (__oldShowTicketResult != null) {
                    if (__oldShowTicketResult.wReceiptNo != ActionBookingShowTicketResultData.pBookingShowTicketResult.wReceiptNo ||
                        __oldShowTicketResult.wOrderNo != ActionBookingShowTicketResultData.pBookingShowTicketResult.wOrderNo ||
                        __oldShowTicketResult.wShowDt != ActionBookingShowTicketResultData.pBookingShowTicketResult.wShowDt ||
                        __oldShowTicketResult.wTotalQuantity != ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalQuantity ||
                        __oldShowTicketResult.wExpenseAmt != ActionBookingShowTicketResultData.pBookingShowTicketResult.wExpenseAmt ||
                        __oldShowTicketResult.wRemark != ActionBookingShowTicketResultData.pBookingShowTicketResult.wRemark ||
                        __oldShowTicketResult.wGetTicketTime != ActionBookingShowTicketResultData.pBookingShowTicketResult.wGetTicketTime ||
                        __oldShowTicketResult.wCurrCode != ActionBookingShowTicketResultData.pBookingShowTicketResult.wCurrCode ||
                        __oldShowTicketResult.wUseBlackCard != ActionBookingShowTicketResultData.pBookingShowTicketResult.wUseBlackCard)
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
            ShowAddionalExpInProgressMsg(true);

            return base.Before_SaveCommand();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            IsAdditionalExpCancel = false;
            if (!pRtnType.Equals(PopupResultType.Cancel)) {
                if (string.Equals(pFunctionCd, "VOUCHERLST") && ((string.IsNullOrEmpty(pRtn.bFunctionCd)) || (!pRtn.bFunctionCd.ToLower().Equals("additionalexpensedtl")))) {
                    AddVoucherLstData(pRtn);
                    if (VoucherLstData != null && VoucherLstData.Count > 0) {
                        ActionBookingShowTicketResultData.pVoucherResult = VoucherLstData.ToArray();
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
            Set_CommandEnable(CommandLst.DelCommand, false);
            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;
            //Convert GetBookingShowTicket_MasterResult to GetBookingShowTicketResult, which come from worklog
            if (ParamIn.bActionType == ActionType.UPDATE && ParamIn.bPageActionType?.Equals("WorkLogLst") == true)
                ParamIn.bData = Utils.CopyTo<object, GetBookingShowTicketResult>(ParamIn.bData);

            ////工作日誌、不達標【相關訂務】
            //if (ParamIn.bActionType == ActionType.UPDATE && new[] { "TaskSheet", "UnqualifiedDtl" }.Contains(ParamIn.bPageActionType?.ToString())) {
            //    ParamIn.bData = null;
            //    var result = await Task.Factory.StartNew(() => this.__repository.GetShowTicketBooking(new GetShowTicketBookingLstRt {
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

            __isInitState = true;
            UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
            UcStrCounterAndAccountVM.IsUpdate = false;
            UcStrCounterAndAccountVM.LoadData(false);
            UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

            UcStrCounterAndAccountVM.IsUpdate = false;
            UcStrCounterAndAccountVM.IsInitState = true;

            IsFirstLoad = true;

            RemoveVoucherLstData = new ObservableCollection<SeteVoucherResult>();
            ActionBookingShowTicketResultData = new ActionBookingShowTicketRt() { bIp = LoginInfo.wCurrentIp };
            ActionBookingShowTicketResultData.pBookingShowTicketResult = new GetBookingShowTicketResult();
            ActionBookingShowTicketResultData.pBookingResult = new BookingService.SetBookingResult();
            ActionBookingShowTicketResultData.pShowTicketPriceLstResult = new List<GetShowTicketPriceByBookingShowIdResult>().ToArray();
            ActionBookingShowTicketResultData.pTicketCollectionResult = new SetTicketCollectionResult();
            ActionBookingShowTicketResultData.pBookingShowTicketCollectionResult = new List<GetBookingShowTicketResult>().ToArray();

            //List<Task> _taskList = new List<Task>();
            //_taskList.Add(Task.Factory.StartNew(() => LoadDropDownData()));
            //_taskList.Add(Task.Factory.StartNew(() => LoadTicketCollectionPoint()));
            //Task.WaitAll(_taskList.ToArray());

            await this.LoadDropDownData();

            IsVisAddMode = Visibility.Collapsed;
            IsShowCopy = Visibility.Hidden;

            if (ParamIn.bPageActionType != null && ParamIn.bPageActionType.Equals("ShowTicketTravelPackage")) {
                if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                    EnableShowTicketsFieldsForTravelPkg();
                    IsInProgress = true;
                    if (ParamIn != null && ParamIn.bData != null) {
                        ActionBookingTravelPkgResultData = (ParamIn.bData as ActionBookingTravelPackageRt);
                        if (ActionBookingTravelPkgResultData != null) {
                            UcTravelPackageVM.wTravePkgRid = ActionBookingTravelPkgResultData.pBookingTravelPackageResult.RowID.ToString();
                            ActionBookingShowTicketResultData.pBookingResult.wTravePkgRid = ActionBookingTravelPkgResultData.pBookingTravelPackageResult.RowID;
                            await LoadBookingDetailsByTravelPackage(ActionBookingTravelPkgResultData);
                            BindDefaultData();
                        }
                    }
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wShowDt = DateTime.Now;
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wGetTicketTime = DateTime.Now;
                    KeepOldValues();
                    KeepOldBookingObj();
                    StatusName = StatusLst.Find(x => x.Key == "P").Title;
                } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    BookingShowTicketResultData = (ParamIn.bData as GetBookingShowTicketResult);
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
                    UCDebitDateVM.IsEnable = true;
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

                    UCDebitDateVM.wExpenseDateTime = DateTime.Now;
                    BookingShowTicketResultData = new GetBookingShowTicketResult();
                    KeepOldBookingObj();
                    KeepOldValues();
                    StatusName = StatusLst.Find(x => x.Key == "P").Title;
                } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    //暂时隐藏
                    if (LoginInfo.RoleFunctionList.Where(q => q.wFunctionCd == FunctionCd && q.wActionType == "COPY" && q.wActionType != "MENU").Any()) {
                        IsShowCopy = Visibility.Visible;
                    }
                    BookingShowTicketResultData = (ParamIn.bData as GetBookingShowTicketResult);
                    GetShowTicketBookingInfoRp _rp = __repository.GetShowTicketBooking(new GetShowTicketBookingLstRt() {
                        bLangCd = LoginInfo.wUsrSysLang,
                        pBookingRefRid = ParamIn.bRowID,
                        bIp = LoginInfo.wCurrentIp
                    });
                    if (_rp.msg.Equals("OK")) {
                        BookingShowTicketResultData = _rp.wLst.FirstOrDefault();
                        ParamIn.bData = BookingShowTicketResultData;

                        if (BookingShowTicketResultData.wBookingRid > 0) {
                            #region Booking Related Expenses Transaction
                            UcBookingRelatedExpTranVM.BookingRid = BookingShowTicketResultData.wBookingRid;
                            UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                            UcBookingRelatedExpTranVM.Status = 'A';
                            UcBookingRelatedExpTranVM.LoadData();
                            #endregion Booking Related Expenses Transaction

                            UcCashTransferVM.BookingRid = BookingShowTicketResultData.wBookingRid;
                            await UcCashTransferVM.LoadData();
                        }
                    } else {
                        //No Record, close the detail window
                        if (new[] { "TaskSheet", "UnqualifiedDtl" }.Contains(ParamIn.bPageActionType?.ToString())) {
                            base.PopupClose();
                            return;
                        }
                    }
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
                    UCDebitDateVM.IsEnable = true;
                    Status = "P";
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus = "P";
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wStatus = 'A';
                    UCDebitDateVM.wExpenseDateTime = DateTime.Now;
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
                    StatusName = StatusLst.Find(x => x.Key == "P").Title;
                    ParamIn.bActionType = ActionType.INSERT;
                }
            }

            // SMS keep status for checking
            __original_Status = ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus;

            LockUnLockFields(ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus);
            if (ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus != null &&
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus.ToLower().Equals("rf")) {
                UCDebitDateVM.IsEnableCancelDebitDate = false;
            }
            IsFirstLoad = false;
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

            if (ActionBookingShowTicketResultData != null && ActionBookingShowTicketResultData.pBookingShowTicketResult != null) {
                /*------- Status Management Comman Code Started ----*/
                if (ActionBookingShowTicketResultData.pTicketCollectionResult != null && ActionBookingShowTicketResultData.pTicketCollectionResult.wIsCollected == null)
                    IsCollected = ActionBookingShowTicketResultData.pTicketCollectionResult.wIsCollected != null && ActionBookingShowTicketResultData.pTicketCollectionResult.wIsCollected.ToLower() == "true";

                TypeOfBooking = BookingType.SHOWTICKET;
                BookingStatus = ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus;
                UpdateActionBarStausButtonHandler();
                /*------- Status Management Comman Code Ended ----*/
            }

            UcStrCounterAndAccountVM.IsInitState = false;
            __isInitState = false;
            if (TravelAgencyLst != null && TravelAgencyLst.Count > 0 && ActionBookingShowTicketResultData != null && ActionBookingShowTicketResultData.pBookingShowTicketResult != null && ActionBookingShowTicketResultData.pBookingShowTicketResult.wTravelAgencyRid > 0) {
                SelectedSupplier = TravelAgencyLst.Where(obj => obj.Key == ActionBookingShowTicketResultData.pBookingShowTicketResult.wTravelAgencyRid.ToString()).FirstOrDefault();
            }
            if (PaymentMethod == "DC" && UcCashTransferVM != null && UcCashTransferVM.CashTransferLst_UserControlData != null && UcCashTransferVM.CashTransferLst_UserControlData.Count > 0)
                IsPaymentMethod_DC = false;
            UcStrCounterAndAccountVM.IsInitState = false;
            this.IsBusy = false;
            base.Preload();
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
            StatusName = StatusLst.Find(x => x.Key == Status).Title;
            UCDebitDateVM.Status = Status;
            UCDebitDateVM.IsDebitDateEnable = false;
            UCDebitDateVM.IsExpenseDateEnable = true;
            UCDebitDateVM.wCancelDate = DateTime.Now.Date;
            //UCDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
            UCDebitDateVM.IsCancelReasonEnable = true;

            //LockUnLockFields(Status);
            UCDebitDateVM.IsCancelDebitVisible = false;
            UCDebitDateVM.IsCancelVisible = true;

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
                StatusName = StatusLst.Find(x => x.Key == Status).Title;
                //LockUnLockFields(Status);
                UCDebitDateVM.IsOtherReasonVisible = false;
                UCDebitDateVM.IsCancelVisible = false;
                base.Run_ConfirmPaymentCommand();
            } else {
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus = tempStatus;
                Status = tempStatus1;
            }
        }

        public override void Run_DelCommand() {
            try {
                ActionBookingShowTicketResultData = new ActionBookingShowTicketRt() { bIp = LoginInfo.wCurrentIp };
                GetBookingShowTicketResult result = __oldShowTicketResult;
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

                //ActionBookingShowTicketResultData.pBookingShowTicketResult.wUpdDt = DateTime.Now;
                //ActionBookingShowTicketResultData.pBookingShowTicketResult.wCrtDt = DateTime.Now;
                //ActionBookingShowTicketResultData.pBookingShowTicketResult.wShowDt = DateTime.Now;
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
                LoadVoucher(result.wBookingRid);
                if (VoucherLstData != null && VoucherLstData.Count > 0) {
                    ActionBookingShowTicketResultData.pVoucherResult = VoucherLstData.ToArray();
                }
                _rt.pResult = ActionBookingShowTicketResultData;
                _rt.bActionType = 'D';
                ParamIn.bActionType = ActionType.DELETE;
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;

                ActionBookingShowTicketRp _rp = __repository.ActionBookingShowTicket(_rt, ParamIn.bActionType);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Show Booking Details", ParamIn.bActionType.ToString(), _rp.msg));
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Show Ticket Booking", ex.Message));
            }
            base.Run_DelCommand();
            base.Run_CloseCommand();
        }

        public override void Run_RefundCommand() {
            Status = "RF";
            UCDebitDateVM.IsDebitDateEnable = false;
            UCDebitDateVM.IsExpenseDateEnable = true;
            UCDebitDateVM.IsCancelVisible = true;
            UCDebitDateVM.IsCancelDebitVisible = true;
            UCDebitDateVM.wCancelDate = DateTime.Now.Date;
            UCDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
            UCDebitDateVM.IsCancelReasonEnable = true;
            UCDebitDateVM.Status = Status;
            BookingShowTicketResultData.wBookingStatus = Status;
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            StatusName = StatusLst.Find(x => x.Key == Status).Title;
            //LockUnLockFields(Status);
            UCDebitDateVM.IsCancelVisible = true;
            UCDebitDateVM.IsCancelDebitVisible = true;

            base.Run_RefundCommand();
        }

        public override void Run_ResetCommand() {
            base.Run_ResetCommand();
        }

        public async override void Run_SaveCommand() {
            IsBusy = true;
            bool isNoError = await SaveShowBookingResults();
            if (isNoError) {
                ResetActionBarStatusButton();
                RemoveVoucherLstData.Clear();
                BookingShowTicketResultData.wBookingStatus = Status;
                IsFirstLoad = true;
                SetShowTicketPriceGrid();
                IsFirstLoad = false;
                Set_ViewModel();
                LockUnLockFields(ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus);
                if (ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus.ToLower().Equals("rf")) {
                    UCDebitDateVM.IsEnableCancelDebitDate = false;
                }
                UpdateActionBarStausButtonHandler();
            }

            IsBusy = false;

            base.Run_SaveCommand();
        }

        public override void Run_TicketCollectionCommand() {
            if (string.IsNullOrWhiteSpace(ActionBookingShowTicketResultData.pTicketCollectionResult.wTicCollPoint)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.ShowTicketBookingDetails, " " + Lang.wTicketCollectionPoint)));
            } else {
                UCDebitDateVM.Status = Status = "C";
                StatusName = StatusLst.Find(x => x.Key == Status).Title;
                IsTicketCollection = true;
                ActionBookingShowTicketResultData.pTicketCollectionResult.wIsCollected = "true";
                ActionBookingShowTicketResultData.pTicketCollectionResult.wCollDate = DateTime.Now;
                //HandleBy = LoginInfo.wUserId;
                UCDebitDateVM.IsOtherReasonVisible = false;
                UCDebitDateVM.IsCancelDebitVisible = false;
                UCDebitDateVM.IsCancelVisible = false;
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
                    UCDebitDateVM.Status = Status;
                    StatusName = StatusLst.Find(x => x.Key == Status).Title;
                    UCDebitDateVM.IsDebitDateEnable = false;
                    UCDebitDateVM.IsExpenseDateEnable = true;
                    //LockUnLockFields(Status);
                    UCDebitDateVM.IsOtherReasonVisible = false;
                    UCDebitDateVM.IsCancelVisible = false;
                }
            }
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.BOOKINGSHOWTICKETDTL;
            ModuleTitle = "BOOKINGSHOWTICKETDTL";
            TitleName = Lang.typeBOOKINGSHOWTICKETDTL_Core;

            base.Set_ViewModel();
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

        private void __ucExpenseDateTime_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDateViewModel" + "_" + e.PropertyName);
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

        private void __ucTaskSheetLstViewModel_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcTaskSheetLstViewModel" + "_" + e.PropertyName);
        }

        private void __ucTravelPackageVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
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

        private void _UCDebitDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDebitDateViewModel" + "_" + e.PropertyName);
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
                    rt.wTicketType = "SHOWTICKET";
                    rt.wSeqNo = 1;
                    rt.wStatus = "I";//item.wStatus;
                    rt.wCrtDt = RollsMary.Share.Utils.Now;
                    rt.wCrtBy = base.UpdateUserRid ?? 0;
                    //rt.wUpdBy = (long)LoginInfo.wUserRid;
                    rt.wUpdBy = base.UpdateUserRid ?? 0;
                    rt.wUpdDt = RollsMary.Share.Utils.Now;

                    if (BookingShowTicketResultData != null && BookingShowTicketResultData.wBookingRid > 0) {
                        rt.wBookingRid = BookingShowTicketResultData.wBookingRid;
                    }

                    var q = VoucherLstData.ToList().IndexOf(VoucherLstData.Where(obj => obj.wVoucherRid == item.RowID).FirstOrDefault());
                    if (q > -1) {
                    } else
                        VoucherLstData.Add(rt);
                }
            }
        }

        private async Task<AdditionalExpenseServiceCounter> GetAdditionalExpenseServiceCounterDetails(long wBookingRefRid) {
            AdditionalExpenseServiceCounter additionalExpenseServiceCounter = new AdditionalExpenseServiceCounter();

            GetBookingResult AdditionalExpBookingResultData = new GetBookingResult();
            GetBookingRp _rp = await GetBookingDetails(wBookingRefRid);
            if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {
                AdditionalExpBookingResultData = _rp.wLst.FirstOrDefault();
            } else {
                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
            }

            if (BookingShowTicketResultData != null) {
                if (!string.IsNullOrEmpty(BookingResultData.wReqAgentCodeIn)) {
                    var objDetails = __repository.GetAgentAuthList_ByAgentCodeInForPassenger(new BookingService.GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = AdditionalExpBookingResultData.wReqAgentCodeIn, pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                    if (objDetails.msg.Equals("OK") && objDetails.wRecordCount > 0 && objDetails.wLst != null && objDetails.wLst.Length > 0) {
                        additionalExpenseServiceCounter.wAgentCode1 = objDetails.wLst[0].wAgentCode;
                        additionalExpenseServiceCounter.wAgentCName1 = objDetails.wLst[0].ChName;
                    }
                }

                if (!string.IsNullOrEmpty(BookingResultData.wDebitAgentCodeIn)) {
                    var objDetails = __repository.GetAgentAuthList_ByAgentCodeInForPassenger(new BookingService.GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = AdditionalExpBookingResultData.wDebitAgentCodeIn, pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                    if (objDetails.msg.Equals("OK") && objDetails.wRecordCount > 0 && objDetails.wLst != null && objDetails.wLst.Length > 0) {
                        additionalExpenseServiceCounter.wAgentCode2 = objDetails.wLst[0].wAgentCode;
                        additionalExpenseServiceCounter.wAgentCName2 = objDetails.wLst[0].ChName;
                        additionalExpenseServiceCounter.wDebitAccountName = objDetails.wLst[0].wCName;
                    }
                }

                if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wClientRequested)) {
                    var objDetails = __repository.GetAgentAuthList_ByAgentCodeInForPassenger(new BookingService.GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = AdditionalExpBookingResultData.wReqCustomerRid.ToString(), pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                    if (objDetails.msg.Equals("OK") && objDetails.wRecordCount > 0 && objDetails.wLst != null && objDetails.wLst.Length > 0) {
                        //UcStrCounterAndAccountVM2.cmbClientText = objDetails.wLst[0].wCName;
                        additionalExpenseServiceCounter.wClientRequestedName = objDetails.wLst[0].wCName;
                    }
                }

                if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitClientAccount)) {
                    var objDetails = __repository.GetAgentAuthList_ByAgentCodeInForPassenger(new BookingService.GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = AdditionalExpBookingResultData.wDebitCustomerRid.ToString(), pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                    if (objDetails.msg.Equals("OK") && objDetails.wRecordCount > 0 && objDetails.wLst != null && objDetails.wLst.Length > 0) {
                        //UcStrCounterAndAccountVM2.cmbDebitClientText = objDetails.wLst[0].wCName;
                        additionalExpenseServiceCounter.wDebitClientAccountName = objDetails.wLst[0].wCName;
                    }
                }

                if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wStaffRequested)) {
                    var objDetails = __repository.GetMUsr_ById(new BookingService.GetMUsr_ByIdRt() { pRowId = AdditionalExpBookingResultData.wReqUserRid, bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                    if (objDetails.msg.Equals("OK") && objDetails.wRecordCount > 0 && objDetails.wLst != null && objDetails.wLst.Length > 0) {
                        //UcStrCounterAndAccountVM2.cmbStaffReqText = objDetails.wLst[0].wCName;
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
                additionalExpenseServiceCounter.wDebitDate = DateTime.Now.Date;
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

        private async void LoadAdditionalExpenseDetails(long wBookingRid) {
            IsBusy = true;
            if (wBookingRid > 0) {
                AdditionalExpensesDetails tmpAdditionalExpenseInfo;

                GetAdditionalExpensesByBookingIdRp _additionalExpenseList = await __repository.GetAdditionalExpensesByBookingIdAsync(new GetAdditionalExpensesByBookingIdRt() { pwBookingId = wBookingRid, pLangcd = LoginInfo.wUsrSysLang });

                if (_additionalExpenseList.msg.Equals("OK") && _additionalExpenseList.wRecordCount > 0) {
                    List<AdditionalExpensesDetails> tmpAdditionalExpenseLst = new List<AdditionalExpensesDetails>();
                    if (ucAdditionalExpensesLstVM.AdditionalExpensesList == null) {
                        ucAdditionalExpensesLstVM.AdditionalExpensesList = new List<AdditionalExpensesDetails>();
                    }
                    foreach (GetAdditionalExpensesByBookingIdResult result in _additionalExpenseList.wLst) {
                        tmpAdditionalExpenseInfo = new AdditionalExpensesDetails();

                        tmpAdditionalExpenseInfo.RowID = result.RowID;

                        tmpAdditionalExpenseInfo.wDebitDate = result.wDebitDate; //DateTime.Now;
                        //tmpAdditionalExpenseInfo.wDebitServiceCounter = UcStrCounterAndAccountVM.wDebitStrCounter;
                        //tmpAdditionalExpenseInfo.wDebitAccount = UcStrCounterAndAccountVM.wDebitAccountName;
                        //tmpAdditionalExpenseInfo.wDebitClient = UcStrCounterAndAccountVM.wDebitClientAccountName;

                        tmpAdditionalExpenseInfo.wDebitServiceCounter = result.wDebitServiceCounter;
                        tmpAdditionalExpenseInfo.wDebitAccount = result.wDebitAccount;
                        tmpAdditionalExpenseInfo.wDebitClient = result.wDebitClient;

                        tmpAdditionalExpenseInfo.PaymentMethodName = result.PaymentMethodName;
                        tmpAdditionalExpenseInfo.wExpenseTypeName = result.wExpenseTypeName;
                        tmpAdditionalExpenseInfo.wExpenseSubtypeName = result.wExpenseSubtypeName;
                        tmpAdditionalExpenseInfo.wStatusName = result.wStatusName;

                        tmpAdditionalExpenseInfo.wTotalAmt = result.wTotalAmt;
                        //tmpAdditionalExpenseInfo.wOrderNo = result.OrderNo;
                        tmpAdditionalExpenseInfo.wOrderNo = result.wOrderNo;
                        tmpAdditionalExpenseInfo.wBookingId = result.wBookingRid;
                        tmpAdditionalExpenseInfo.wIsUseBlackCard = result.wIsUseBlackCard;
                        tmpAdditionalExpenseInfo.wCost = result.wCost;
                        tmpAdditionalExpenseInfo.wCrtBy = result.wCrtBy;
                        tmpAdditionalExpenseInfo.wCrtDt = result.wCrtDt;
                        tmpAdditionalExpenseInfo.wCurrcode = result.wCurrcode;
                        tmpAdditionalExpenseInfo.wCurrencyName = result.wCurrencyName;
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
                        tmpAdditionalExpenseInfo.wCreatedByCName = result.wCreatedByCName;
                        tmpAdditionalExpenseInfo.wUpdByCName = result.wUpdByCName;
                        tmpAdditionalExpenseInfo.wAgentCode_Display = result.wDebitAccount;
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

                        tmpAdditionalExpenseInfo.wDebitServiceCounter = UcStrCounterAndAccountVM.wDebitStrCounter;

                        GeteVoucherRp _eVoucherLst = await __repository.GeteVoucherAsync(new GeteVoucherRt() { pwBookingRid = tmpAdditionalExpenseInfo.wBookingRefRid, bIp = LoginInfo.wCurrentIp });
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
                IsInitState = false;
            }
            IsBusy = false;
        }
        #endregion EVENTS

        #region ASYNC CALLS
        private async void LoadBookingDetailsByTravelPackage(GetBookingShowTicketResult objTravelPackage) {
            IsBusy = true;

            GetBookingRp _rp = await __repository.GetBookingAsync(new GetBookingRt() { pBookingId = objTravelPackage.wBookingRid, bIp = LoginInfo.wCurrentIp });
            if (!_rp.msg.Equals("OK") || _rp.wRecordCount <= 0) {
                return;
            }
            BookingResultData = _rp.wLst.FirstOrDefault();
            await LoadBookingDetailData();
            IsBusy = false;
        }

        private ObservableCollection<Option> LoadShows() {
            ObservableCollection<Option> showList = new ObservableCollection<Option>();
            var _rt = new BookingService.GetShowRt() {
                pwName = "",
                pwStatus = "",
                bPageNum = 1,
                bPageSize = 99,
                pLangcd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            var _u = __repository.GetShow(_rt);
            if (_u.msg == "OK") {
                if (_u.wRecordCount > 0) {
                    __Show = new List<GetShow_BookingResult>(_u.wLst);
                    foreach (var item in _u.wLst) {
                        showList.Add(new Option { Title = item.wName, Key = item.RowID.ToString() });
                    }
                }
            }
            return showList;
        }

        private async Task LoadShowTicketData() {
            GetDocumentByRefTableRt.pRefRID = BookingShowTicketResultData.wBookingRid;
            GetDocumentByRefTableRt.pRefTable = "eBooking";
            RowID = ParamIn.bRowID;
            UcStrCounterAndAccountVM.IsEditMode = true;
            Status = BookingShowTicketResultData.wBookingStatus;
            TotalAmount = BookingShowTicketResultData.wTotalAmt;
            //// Main Booking
            IsBusy = true;
            try {
                GetBookingRp _rp = await __repository.GetBookingAsync(new GetBookingRt() { pBookingId = BookingShowTicketResultData.wBookingRid, bIp = LoginInfo.wCurrentIp });
                if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {
                    BookingResultData = _rp.wLst.FirstOrDefault();
                    await LoadBookingDetailData();
                    PaymentMethod = BookingShowTicketResultData.wPaymentMethod;
                    ActionBookingShowTicketResultData.pBookingResult.wGiftReasonCd = BookingResultData.wGiftReasonCd;
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            } finally {
                IsBusy = false;
            }

            // Load Additional Expenses.
            if ((ParamIn.bData as GetBookingShowTicketResult) != null && (ParamIn.bData as GetBookingShowTicketResult).RowID > 0) {
                LoadAdditionalExpenseDetails((ParamIn.bData as GetBookingShowTicketResult).wBookingRid);
                // Set Client Data
            }

            LoadShowTicketBookingDetailData(BookingShowTicketResultData);
            LoadTicketCollectionData(BookingShowTicketResultData);
            LoadVoucher(BookingShowTicketResultData.wBookingRid);
            //Conditionally lock/unlock controls
            StatusName = StatusLst.Find(x => x.Key == ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus.ToString()).Title;
            if (BookingResultData.wCancelDt != null || BookingResultData.wCancelReasonCd != null) {
                UCDebitDateVM.wCancelDate = (DateTime)BookingResultData.wCancelDt;
                if (BookingResultData.wCancelDebitDt != null)
                    UCDebitDateVM.wCancelDebitDate = (DateTime)BookingResultData.wCancelDebitDt;
                UCDebitDateVM.wCancelReason = BookingResultData.wCancelReasonCd;
                UCDebitDateVM.wOtherReason = BookingResultData.wOtherReason;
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

        private ObservableCollection<Option> LoadTicketCollectionPoint() {
            ObservableCollection<Option> ticketCollectionPointList = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = " ", wDescr = string.Empty } };
            var lst = Common.GetTicketCollectionPointLst();
            if (lst?.Count > 0) {
                foreach (var result in lst.Where(result => result.wHasShowTic == 'Y')) {
                    ticketCollectionPointList.Add(new Option { Title = result.wCode + " - " + result.wName, Key = result.wCode, wDescr = result.wAddress });
                }
            }

            return ticketCollectionPointList;
        }

        private async void LoadVoucher(long pBookingRid) {
            IsBusy = true;
            try {
                GeteVoucherRp _eVoucherLst = await __repository.GeteVoucherAsync(new GeteVoucherRt() { pwBookingRid = pBookingRid, bIp = LoginInfo.wCurrentIp });
                IsInitState = true;
                if (_eVoucherLst.wRecordCount > 0) {
                    LoadVocherLst(_eVoucherLst.wLst.ToList());
                } else {
                    VoucherLstData = new ObservableCollection<SeteVoucherResult>();
                }
                __oldVoucherLstData = new ObservableCollection<SeteVoucherResult>(VoucherLstData);
                IsInitState = false;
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
                if (RemoveVoucherLstData != null && RemoveVoucherLstData.Count > 0) {
                    foreach (var _rec in RemoveVoucherLstData) {
                        VoucherLstData.Add(_rec);
                    }
                }
                if (Status != null) {
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus = Status;
                }
                if (ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus.Equals("CL") || ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus.Equals("RF") || ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus.Equals("UQ")) {
                    if (VoucherLstData != null && VoucherLstData.Count > 0) {
                        VoucherLstData.Select(c => { c.wStatus = "T"; return c; }).ToList();
                    }
                }
                if (VoucherLstData != null && VoucherLstData.Count > 0) {
                    ActionBookingShowTicketResultData.pVoucherResult = VoucherLstData.ToArray();
                }
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wShowRid = SelectedShow == null ? -1 : Convert.ToInt64(SelectedShow.Key);//IS NULL  SET DEFAULT VALUE
                ActionBookingShowTicketResultData.pAdditionalExpenseServiceCounter = null;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wUpdDt = RollsMary.Share.Utils.Now;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wCrtDt = UCDebitDateVM.UcUpdatedbyVM.wCreateDate.HasValue ? UCDebitDateVM.UcUpdatedbyVM.wCreateDate.Value : RollsMary.Share.Utils.Now;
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

            ActionBookingShowTicketRp _rp = new ActionBookingShowTicketRp();
            try {
                _rp = await Task.Factory.StartNew(() => __repository.ActionBookingShowTicket(_rt, ParamIn.bActionType));
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Details", ParamIn.bActionType.ToString(), ex.Message));
                return false;
            }
            IsInitState = true;
            if (ActionBookingShowTicketResultData != null
                        && ActionBookingShowTicketResultData.pBookingShowTicketResult != null)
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
            #endregion Booking Related Expenses Transaction
            UcCashTransferVM.BookingRid = _rp.wBookingRid;
            await UcCashTransferVM.LoadData();
            LockUnLockFields(ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus);
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                //Run_CloseCommand();
                LoadAdditionalExpenseDetails(BookingShowTicketResultData.wBookingRid);
                LoadVoucher(BookingShowTicketResultData.wBookingRid);
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingRid = BookingShowTicketResultData.wBookingRid;
                IsInitState = true;
                LoadTicketCollectionData(BookingShowTicketResultData);
                // Send SMS
                //----------------------------------------------------------
                if ((ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus != __original_Status &&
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

                        __original_Status = ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus;
                    } catch (Exception ex) {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), ex.Message));
                    }
                }
                KeepOldValues();
                KeepOldBookingObj();
                IsInitState = false;
            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                IsInitState = true;
                BookingShowTicketResultData.RowID = _rp.wBookingShowRid;
                BookingShowTicketResultData.wBookingRid = _rp.wBookingRid;
                BookingShowTicketResultData.wOrderNo = ActionBookingShowTicketResultData.pBookingShowTicketResult.wOrderNo;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.RowID = _rp.wBookingShowRid;
                StatusName = StatusLst.Find(x => x.Key == ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus.ToString()).Title;

                IsBusy = true;

                GetBookingRp _bookingDetails = await Task.Factory.StartNew(() => __repository.GetBooking(new GetBookingRt() { pBookingId = BookingShowTicketResultData.wBookingRid, bIp = LoginInfo.wCurrentIp }));
                if (_bookingDetails.msg.Equals("OK") && _bookingDetails.wRecordCount > 0) {
                    BookingResultData = _bookingDetails.wLst.FirstOrDefault();
                    await LoadBookingDetailData();
                    PaymentMethod = ActionBookingShowTicketResultData.pBookingShowTicketResult.wPaymentMethod;
                }

                LoadTicketCollectionData(BookingShowTicketResultData);

                IsBusy = false;

                ParamIn.bActionType = ActionType.UPDATE;
                KeepOldValues();
                KeepOldBookingObj();
                IsInitState = false;
                // Send SMS
                //----------------------------------------------------------
                //CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                //    // bData = _smsList,
                //    bPageActionType = SMSTemplateType.SMS_CRM_SHOWBOOKING,
                //    bRowID = (long)_rp.wBookingRid,
                //    bRefNo = "SMS_CRM_SHOWBOOKING",
                //    bGuid = base.UpdateUserRid.ToString()
                //});
                //Run_CloseCommand();
                //}
                //------------------------------------
            }

            return true;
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
            output.pAdditionalExpensesDetails.pVoucherList = output.pVoucherDetails;
            tmpGridList.Add(output.pAdditionalExpensesDetails);
            ucAdditionalExpensesLstVM.AdditionalExpensesList = tmpGridList;
            SetAdditionalFee();
        }

        private async void AddCashTransfer() {
            if (__oldShowTicketResult.wPaymentMethod == PaymentMethod &&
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

        private void AdditionalDetailsCmd() {
            if (BookingResultData.RowID <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveFerryBookingFirst);
                return;
            } else {
                ModelBase _param = new ModelBase() { bData = Utils.SetAdditionalExpensesServiceCounter(UcStrCounterAndAccountVM, null, UcTravelPackageVM.wEventCodeRid), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "AdditionalExpenseDetails";
                _param.bRowID = BookingResultData.RowID;
                _param.bMsg = "Show Ticket";
                CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.INSERT, true, false);
                LoadAdditionalExpenseDetails(BookingShowTicketResultData.wBookingRid);
            }
        }

        private void AddVoucher() {
            if (BookingShowTicketResultData.RowID <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingShowFirst);
            } else {
                ModelBase _param = new ModelBase() { bData = Utils.GeTempUsedVoucherNo(VoucherLstData, ucAdditionalExpensesLstVM), bFunctionCd = ViewModelCode.VOUCHERLST };
                CreatePopup(typeof(eVoucherLstView), "", _param, true);
            }
        }

        private void BindDefaultData() {
            ActionBookingShowTicketResultData.pBookingShowTicketResult.wCurrCode = "HKD";
            //ActionBookingShowTicketResultData.pBookingShowTicketResult.wCurrCode = SysInfo.mServiceCounter.Where(x => x.RowID == LoginInfo.wServiceCounterRid).Select(y => y.wCurrCode).FirstOrDefault();
            ActionBookingShowTicketResultData.pBookingShowTicketResult.wStatus = 'A';
            ActionBookingShowTicketResultData.pBookingShowTicketResult.wUseBlackCard = 'N';
            ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalQuantity = 0;
            ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus = "";
            ActionBookingShowTicketResultData.pBookingShowTicketResult.wScalpedTicket = 'N';
            ActionBookingShowTicketResultData.pBookingShowTicketResult.wHaveTicket = 'N';
            ActionBookingShowTicketResultData.pBookingShowTicketResult.wOtherName = string.Empty;
            ActionBookingShowTicketResultData.pBookingShowTicketResult.wGetTicketTime = DateTime.MinValue;

            StatusName = StatusLst.Find(x => x.Key == ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus.ToString()).Title;
            UCDebitDateVM.wExpenseDateTime = DateTime.Now;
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

        private void calExpenceAmount() {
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

        private void CalulateAdjustmentAmount() {
            //if (ucAdditionalExpensesLstVM != null && ucAdditionalExpensesLstVM.AdditionalExpensesList != null && ucAdditionalExpensesLstVM.AdditionalExpensesList.Count > 0)
            //    RoomBookingDetailsResultData.wAdjustment = ucAdditionalExpensesLstVM.AdditionalExpensesList.Sum(x => x.wTotalAmt);
            //else
            //    RoomBookingDetailsResultData.wAdjustment = 0;
        }

        private bool CheckBookingDetailChanges() {
            if (__oldShowTicketResult.wOrderNo != ActionBookingShowTicketResultData.pBookingShowTicketResult.wOrderNo)
                return true;
            if (__oldShowTicketResult.wSupplier != ActionBookingShowTicketResultData.pBookingShowTicketResult.wSupplier)
                return true;
            if (__oldShowTicketResult.wCurrCode != ActionBookingShowTicketResultData.pBookingShowTicketResult.wCurrCode)
                return true;
            if (SelectedShow != null && __oldShowTicketResult.wShowRid.ToString() != SelectedShow.Key)
                return true;
            if (__oldShowTicketResult.wTravelAgencyRid != ActionBookingShowTicketResultData.pBookingShowTicketResult.wTravelAgencyRid)
                return true;
            if (IsTicketAmountChange)
                return true;
            if (__oldShowTicketResult.wTotalQuantity != ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalQuantity)
                return true;
            if (__oldShowTicketResult.wTotalAmt != ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalAmt)
                return true;
            if (__oldShowTicketResult.wExpenseAmt != ActionBookingShowTicketResultData.pBookingShowTicketResult.wExpenseAmt)
                return true;
            if (__oldShowTicketResult.wTotalCost != ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalCost)
                return true;
            if (__oldShowTicketResult.wRemark != ActionBookingShowTicketResultData.pBookingShowTicketResult.wRemark)
                return true;
            if (__oldShowTicketResult.wPaymentMethod != PaymentMethod)
                return true;
            if (__oldShowTicketResult.wReceiptNo != null && __oldShowTicketResult.wReceiptNo != ActionBookingShowTicketResultData.pBookingShowTicketResult.wReceiptNo)
                return true;
            if (__oldShowTicketResult.wUseBlackCard != ActionBookingShowTicketResultData.pBookingShowTicketResult.wUseBlackCard)
                return true;
            if (__oldShowTicketResult.wBookingStatus != ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus)
                return true;
            if (__oldShowTicketResult.wGetTicketTime != ActionBookingShowTicketResultData.pBookingShowTicketResult.wGetTicketTime)
                return true;
            if ((__oldShowTicketResult.wScalpedTicket == 'Y' ? true : false) != IsScalpedTicket)
                return true;

            return false;
        }

        private bool CompareBookingChanges() {
            long _travelPckRid = (string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) || !UcTravelPackageVM.IsUseTravelPackage) ? -1 : Convert.ToInt64(UcTravelPackageVM.wTravePkgRid);
            if (__setBookingResultOldData != null) {
                if ((__setBookingResultOldData.wTravePkgRid == 0 ? -1 : __setBookingResultOldData.wTravePkgRid) != _travelPckRid)
                    return true;
                else if (!string.IsNullOrWhiteSpace(__setBookingResultOldData.wCancelReasonCd) && !string.IsNullOrWhiteSpace(UCDebitDateVM.wCancelReason) && __setBookingResultOldData.wCancelReasonCd != UCDebitDateVM.wCancelReason)
                    return true;
                else if (!string.IsNullOrWhiteSpace(UCDebitDateVM.wOtherReason) && string.IsNullOrWhiteSpace(__setBookingResultOldData.wOtherReason) && __setBookingResultOldData.wOtherReason != UCDebitDateVM.wOtherReason)
                    return true;
            }
            return false;
        }

        private bool CompareTicketCollectionChanges() {
            if ((__ticketCollectionResultOldData == null || __ticketCollectionResultOldData == default(GetTicketCollectionResult)) && ActionBookingShowTicketResultData.pTicketCollectionResult == null)
                return false;
            else if ((__ticketCollectionResultOldData != null && __ticketCollectionResultOldData.wCollRemark != ActionBookingShowTicketResultData.pTicketCollectionResult.wCollRemark) || (__ticketCollectionResultOldData == null && !string.IsNullOrWhiteSpace(ActionBookingShowTicketResultData.pTicketCollectionResult.wCollRemark)))
                return true;
            else if ((__ticketCollectionResultOldData != null && __ticketCollectionResultOldData.wIsCollected != ActionBookingShowTicketResultData.pTicketCollectionResult.wIsCollected) || (__ticketCollectionResultOldData == null && !string.IsNullOrWhiteSpace(ActionBookingShowTicketResultData.pTicketCollectionResult.wIsCollected)))
                return true;
            else if ((__ticketCollectionResultOldData != null && __ticketCollectionResultOldData.wTicCollPoint != ActionBookingShowTicketResultData.pTicketCollectionResult.wTicCollPoint) || (__ticketCollectionResultOldData == null && !string.IsNullOrWhiteSpace(ActionBookingShowTicketResultData.pTicketCollectionResult.wTicCollPoint)))
                return true;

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

        private void EditAdditonalExpenseDetails(object pRecord) {
            AdditionalExpensesDetails result = pRecord as AdditionalExpensesDetails;

            ModelBase _param = new ModelBase() { bData = new GetAdditionalExpenseResult(), bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bPageActionType = "AdditionalExpenseDetails";
            _param.bRowID = result.wBookingRefRid;
            _param.bMsg = "Show Ticket";
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.UPDATE, true, false);
            LoadAdditionalExpenseDetails(BookingShowTicketResultData.wBookingRid);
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
            UCDebitDateVM.IsEnable = true;

            UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
            UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
            UcStrCounterAndAccountVM.IsClientReqEnable = true;
            UcStrCounterAndAccountVM.IsDebitClientEnable = true;
        }

        private void KeepOldBookingObj() {
            UcStrCounterAndAccountVM.SetOldObject();
            __setBookingResultOldData = (SetBookingResult)RollsMary.Share.Utils.CloneObject(ActionBookingShowTicketResultData.pBookingResult);
            __setBookingResultOldData.wTravePkgRid = (string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) || !UcTravelPackageVM.IsUseTravelPackage) ? -1 : Convert.ToInt64(UcTravelPackageVM.wTravePkgRid);
            __setBookingResultOldData.wDebitDt = (DateTime)UCDebitDateVM.wDebitDate;
            __setBookingResultOldData.wExpDt = (DateTime)UCDebitDateVM.wExpenseDateTime;
            __setBookingResultOldData.wEventCodeRid = UcTravelPackageVM.wEventCodeRid;
            //__setBookingResultOldData.wUseTravelPkg = ((UcTravelPackageVM.IsUseTravelPackage)) ? 'Y' : 'N';
            //__setBookingResultOldData.wTravePkgRid = BookingResultData.wTravePkgRid;
        }

        private void KeepOldValues() {
            __oldShowTicketResult = (GetBookingShowTicketResult)RollsMary.Share.Utils.CloneObject(ActionBookingShowTicketResultData.pBookingShowTicketResult);
            __oldShowTicketResult.wCurrCode = ActionBookingShowTicketResultData.pBookingShowTicketResult.wCurrCode;
            __oldShowTicketResult.wPaymentMethod = PaymentMethod;
            __oldShowTicketResult.wShowDt = UCDebitDateVM.wExpenseDateTime == null ? new DateTime() : UCDebitDateVM.wExpenseDateTime.Value;
            __oldShowTicketResult.wBookingStatus = ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus;
            __oldShowTicketResult.wUseBlackCard = ActionBookingShowTicketResultData.pBookingShowTicketResult.wUseBlackCard;
            __oldShowTicketResult.wTotalQuantity = ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalQuantity;
            __oldShowTicketResult.wShowDt = ActionBookingShowTicketResultData.pBookingShowTicketResult.wShowDt;
            if (SelectedShow != null) { __oldShowTicketResult.wShowRid = Convert.ToInt64(SelectedShow.Key); }

            IsTicketAmountChange = false;
        }

        private async Task LoadBookingDetailData() {
            if (BookingResultData != null) {
                UcStrCounterAndAccountVM.IsEditMode = true;
                UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = "Y";
                UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = "Y";
                await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(BookingResultData.wDebitCounterRid, BookingResultData.wReqCounterRid, BookingResultData.wReqAgentCodeIn,
                    BookingResultData.wDebitAgentCodeIn, BookingResultData.wAsstBooker, BookingResultData.wAssBookerTel,
                    BookingResultData.wReqCustomerRid, BookingResultData.wReqDepartment, BookingResultData.wReqUserRid,
                    BookingResultData.wDebitCustomerRid, BookingResultData.wApprovalAgentCodeIn,
                    BookingResultData.wAsstBookerEmail, BookingResultData.wDeptFollwedCd, BookingResultData.wStaffFollwedRid,
                    BookingResultData.wStaffTelephone, BookingResultData.wOwnerAuthTelephone, BookingResultData.wDepositAmt, BookingResultData.wDepositDebitDt);

                UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = string.Empty;
                UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = string.Empty;
                UCDebitDateVM.wDebitDate = BookingResultData.wDebitDt;
                UCDebitDateVM.wExpenseDateTime = BookingResultData.wExpDt;
                UCDebitDateVM.wExpenseDateTime = string.IsNullOrEmpty(BookingResultData.wExpDateTime) ? BookingResultData.wExpDt : Convert.ToDateTime(BookingResultData.wExpDateTime);
                if (ParamIn.bPageActionType != null && ParamIn.bPageActionType.Equals("ShowTicketTravelPackage")) {
                    if (GetShowTicketBookingDetailsByPkgId != null) {
                        UCDebitDateVM.Status = GetShowTicketBookingDetailsByPkgId.wBookingStatus;
                    }
                } else {
                    if (BookingShowTicketResultData != null) {
                        UCDebitDateVM.Status = BookingShowTicketResultData.wBookingStatus;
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
                    UCDebitDateVM.wCancelDate = (DateTime)BookingResultData.wCancelDt;
                    //UCDebitDateVM.wCancelDebitDate = BookingResultData.wCancelDebitDt != null ? (DateTime?)BookingResultData.wCancelDebitDt : null;
                    UCDebitDateVM.wCancelReason = BookingResultData.wCancelReasonCd;
                    UCDebitDateVM.wOtherReason = BookingResultData.wOtherReason;
                }
                if (Status == "RF") {
                    UCDebitDateVM.wCancelDebitDate = BookingResultData.wCancelDebitDt != null ? (DateTime?)BookingResultData.wCancelDebitDt : null;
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
                await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(BookingResultData.wDebitCounterRid, BookingResultData.wReqCounterRid, BookingResultData.wReqAgentCodeIn,
                    BookingResultData.wDebitAgentCodeIn, BookingResultData.wAsstBooker, BookingResultData.wAssBookerTel,
                    BookingResultData.wReqCustomerRid, BookingResultData.wReqDepartment, BookingResultData.wReqUserRid,
                    BookingResultData.wDebitCustomerRid, BookingResultData.wApprovalAgentCodeIn,
                    BookingResultData.wAsstBookerEmail, BookingResultData.wDeptFollwedCd, BookingResultData.wStaffFollwedRid,
                    BookingResultData.wStaffTelephone, BookingResultData.wOwnerAuthTelephone, BookingResultData.wDepositAmt);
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
                UCDebitDateVM.wOtherReason = objTravelPackage.pBookingResult.wOtherReason;
            }
        }

        private async Task LoadDropDownData() {
            try {

                ObservableCollection<Option> _paymentMethodLst = null;
                ObservableCollection<Option> _currencyLst = null;
                ObservableCollection<Option> _giftReasonLst = null;
                ObservableCollection<Option> _showList = null;
                ObservableCollection<Option> _travelAgencyList = null;
                ObservableCollection<Option> _ticketCollectionPointList = null;
                ShowSuggestionProvider _showProvider = null;
                ShowTicketCollPointSuggestionProvider _tCPSuggestionProvider = null;
                ShowTicketSupplierSuggestionProvider _supplierSuggestionProvider = null;
                List<Option> _statusLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _paymentMethodLst = Helper.Utils.GetLookupList("PAYMENT_TYPE"),
                        () => _currencyLst = Helper.Utils.GetLookupList("CURRENCY"),
                        () => _giftReasonLst = Helper.Utils.GetLookupList(CRMConstant.GiftReason),
                        () => _statusLst = Helper.Utils.GetLookupList("PERFORMANCE_TICKET_STATUS", true, false).ToList(),
                        () => _showList = LoadShows(),
                        () => _travelAgencyList = LoadTravelAgency(),
                        () => _ticketCollectionPointList = LoadTicketCollectionPoint(),
                        () => _showProvider = new ShowSuggestionProvider(),
                        () => _tCPSuggestionProvider = new ShowTicketCollPointSuggestionProvider(),
                        () => _supplierSuggestionProvider = new ShowTicketSupplierSuggestionProvider());
                });

                PaymentMethodLst = _paymentMethodLst;
                CurrencyLst = _currencyLst;
                StatusLst = _statusLst;
                GiftReasonLst = _giftReasonLst;
                ShowLst = _showList;
                TravelAgencyLst = _travelAgencyList;
                TicketCollectionPointLst = _ticketCollectionPointList;
                ShowProvider = _showProvider;
                TCPSuggestionProvider = _tCPSuggestionProvider;
                SupplierSuggestionProvider = _supplierSuggestionProvider;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Show Ticket Details", ParamIn.bActionType.ToString(), ex.Message));
            }
        }

        private void LoadOtherDataByTravelPkg(GetBookingShowTicketResult objTravelPackage) {
            if (objTravelPackage != null) {
                UCDebitDateVM.UcUpdatedbyVM.wUpdByCName = objTravelPackage.wUpdByCName;
                UCDebitDateVM.UcUpdatedbyVM.wUpdDt = objTravelPackage.wUpdDt;
                UCDebitDateVM.UcUpdatedbyVM.wCreateDate = objTravelPackage.wCrtDt;
                UCDebitDateVM.UcUpdatedbyVM.wCreatedByCName = objTravelPackage.wCreatedByCName;
                UCDebitDateVM.UcUpdatedbyVM.IsShow = true;

                // Load Additional Expenses.
                if (objTravelPackage.wBookingRid > 0) {
                    LoadAdditionalExpenseDetails(objTravelPackage.wBookingRid);
                    // Set Client Data
                }

                LoadTicketCollectionDataByPkg(objTravelPackage);
                LoadVoucher(objTravelPackage.wBookingRid);
                //Conditionally lock/unlock controls
                StatusName = StatusLst.Find(x => x.Key == ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus.ToString()).Title;
                if (BookingResultData != null && (BookingResultData.wCancelDt != null || BookingResultData.wCancelReasonCd != null)) {
                    UCDebitDateVM.wCancelDate = (DateTime)BookingResultData.wCancelDt;
                    UCDebitDateVM.wCancelDebitDate = (DateTime)BookingResultData.wCancelDebitDt;
                    UCDebitDateVM.wCancelReason = BookingResultData.wCancelReasonCd;
                    UCDebitDateVM.wOtherReason = BookingResultData.wOtherReason;
                }
            }
        }

        private void LoadShowTicketBookingDetailData(GetBookingShowTicketResult BookingShowTicketResultData) {
            if (BookingShowTicketResultData != null && ParamIn != null) {
                ActionBookingShowTicketResultData.pBookingShowTicketResult.RowID = (ParamIn.bData as GetBookingShowTicketResult).RowID;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingRid = (ParamIn.bData as GetBookingShowTicketResult).wBookingRid;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wShowRid = (ParamIn.bData as GetBookingShowTicketResult).wShowRid;
                //SelectedShow = (ParamIn.bData as GetBookingShowTicketResult).wShowRid;
                if (ShowLst != null && ShowLst.Count > 0 && (ParamIn.bData as GetBookingShowTicketResult).wShowRid > 0) {
                    SelectedShow = ShowLst.Where(obj => obj.Key == (ParamIn.bData as GetBookingShowTicketResult).wShowRid.ToString()).FirstOrDefault();
                }
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wOrderNo = BookingShowTicketResultData.wOrderNo;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wSupplier = string.IsNullOrWhiteSpace(BookingShowTicketResultData.wSupplier) ? string.Empty : BookingShowTicketResultData.wSupplier;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wShowDt = BookingShowTicketResultData.wShowDt;
                if (!string.IsNullOrEmpty(BookingShowTicketResultData.wShowDateTime))
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wShowDt = Convert.ToDateTime(BookingShowTicketResultData.wShowDateTime);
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
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wCrtBy = BookingShowTicketResultData.wCrtBy;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wStatus = BookingShowTicketResultData.wStatus;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus = BookingShowTicketResultData.wBookingStatus;
                Status = BookingShowTicketResultData.wBookingStatus;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wReceiptNo = BookingShowTicketResultData.wReceiptNo;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wScalpedTicket = BookingShowTicketResultData.wScalpedTicket;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wHaveTicket = BookingShowTicketResultData.wHaveTicket;
                wOtherName = BookingShowTicketResultData.wOtherName;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wOtherName = wOtherName;
                IsScalpedTicket = BookingShowTicketResultData.wScalpedTicket == 'Y';
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wGetTicketTime = BookingShowTicketResultData.wGetTicketTime;
                if (!string.IsNullOrEmpty(BookingShowTicketResultData.wGetTicketDateTime))
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wGetTicketTime = Convert.ToDateTime(BookingShowTicketResultData.wGetTicketDateTime);
                IsShowFullDay = BookingShowTicketResultData.wIsShowFullDay == 'Y' ? true : false;
                wHaveTicket = BookingShowTicketResultData.wHaveTicket;
                if (BookingShowTicketResultData.wIsShowFullDay == 'Y') {
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wShowDt = ActionBookingShowTicketResultData.pBookingShowTicketResult.wShowDt.Date;
                }

                UCDebitDateVM.UcUpdatedbyVM.wUpdByCName = (ParamIn.bData as GetBookingShowTicketResult).wUpdByCName;
                UCDebitDateVM.UcUpdatedbyVM.wUpdDt = (ParamIn.bData as GetBookingShowTicketResult).wUpdDt;
                UCDebitDateVM.UcUpdatedbyVM.wCreateDate = (ParamIn.bData as GetBookingShowTicketResult).wCrtDt;
                UCDebitDateVM.UcUpdatedbyVM.wCreatedByCName = (ParamIn.bData as GetBookingShowTicketResult).wCreatedByCName;
                UCDebitDateVM.UcUpdatedbyVM.IsShow = true;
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

        private void LoadShowTikcetBookingDetailsByTravelPkg(GetBookingShowTicketResult objTravelPackage) {
            if (objTravelPackage != null) {
                ActionBookingShowTicketResultData.pBookingShowTicketResult.RowID = objTravelPackage.RowID;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingRid = objTravelPackage.wBookingRid;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wShowRid = objTravelPackage.wShowRid;
                //SelectedShow = objTravelPackage.wShowRid;
                if (ShowLst != null && ShowLst.Count > 0 && objTravelPackage.wShowRid > 0) {
                    SelectedShow = ShowLst.Where(obj => obj.Key == objTravelPackage.wShowRid.ToString()).FirstOrDefault();
                }
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wOrderNo = objTravelPackage.wOrderNo;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wSupplier = objTravelPackage.wSupplier;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wShowDt = objTravelPackage.wShowDt;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wCurrCode = objTravelPackage.wCurrCode;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wTravelAgencyRid = objTravelPackage.wTravelAgencyRid;

                ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalQuantity = objTravelPackage.wTotalQuantity;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalAmt = objTravelPackage.wTotalAmt;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wExpenseAmt = objTravelPackage.wExpenseAmt;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wTotalCost = objTravelPackage.wTotalCost;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wRemark = objTravelPackage.wRemark;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wPaymentMethod = objTravelPackage.wPaymentMethod;
                PaymentMethod = objTravelPackage.wPaymentMethod;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wUseBlackCard = objTravelPackage.wUseBlackCard;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wCrtBy = objTravelPackage.wCrtBy;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wStatus = objTravelPackage.wStatus;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus = objTravelPackage.wBookingStatus;
                Status = objTravelPackage.wBookingStatus;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wReceiptNo = objTravelPackage.wReceiptNo;
                IsShowFullDay = objTravelPackage.wIsShowFullDay == 'Y' ? true : false;
                if (objTravelPackage.wIsShowFullDay == 'Y') {
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wShowDt = ActionBookingShowTicketResultData.pBookingShowTicketResult.wShowDt.Date;
                }
                UCDebitDateVM.UcUpdatedbyVM.wUpdByCName = objTravelPackage.wUpdByCName;
                UCDebitDateVM.UcUpdatedbyVM.wUpdDt = objTravelPackage.wUpdDt;
                UCDebitDateVM.UcUpdatedbyVM.wCreateDate = objTravelPackage.wCrtDt;
                UCDebitDateVM.UcUpdatedbyVM.wCreatedByCName = objTravelPackage.wCreatedByCName;
                UCDebitDateVM.UcUpdatedbyVM.IsShow = true;
            }
        }

        private void LoadTicketCollectionData(GetBookingShowTicketResult tempBookingShowTicketResultData) {
            if (BookingShowTicketResultData != null && BookingShowTicketResultData.wBookingRid > 0) {
                GetTicketCollectionRp _ticketCollection = __repository.GetTicketCollection(new GetTicketCollectionRt() { pwBookingRid = BookingShowTicketResultData.wBookingRid, bIp = LoginInfo.wCurrentIp });
                if (_ticketCollection.wRecordCount > 0) {
                    TicketCollectionResultData = _ticketCollection.wLst.FirstOrDefault();
                    ActionBookingShowTicketResultData.pTicketCollectionResult.RowID = TicketCollectionResultData.RowID;
                    ActionBookingShowTicketResultData.pTicketCollectionResult.wBookingRid = TicketCollectionResultData.wBookingRid;
                    ActionBookingShowTicketResultData.pTicketCollectionResult.wTicCollPoint = TicketCollectionResultData.wTicCollPoint;
                    if (!string.IsNullOrEmpty(TicketCollectionResultData.wTicCollPoint) && TicketCollectionPointLst != null && TicketCollectionPointLst.Count > 0) {
                        SelectedCollPoint = TicketCollectionPointLst.Where(dl => dl.Key == TicketCollectionResultData.wTicCollPoint).FirstOrDefault();
                    }
                    ActionBookingShowTicketResultData.pTicketCollectionResult.wCollDate = TicketCollectionResultData.wCollDate;
                    ActionBookingShowTicketResultData.pTicketCollectionResult.wIsCollected = TicketCollectionResultData.wIsCollected;
                    ActionBookingShowTicketResultData.pTicketCollectionResult.wCollStaff = TicketCollectionResultData.wCollStaff;
                    ActionBookingShowTicketResultData.pTicketCollectionResult.wCollRemark = TicketCollectionResultData.wCollRemark;
                    HandleBy = TicketCollectionResultData.wCollStaff;
                    __ticketCollectionResultOldData = (GetTicketCollectionResult)RollsMary.Share.Utils.CloneObject(TicketCollectionResultData);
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
                __ticketCollectionResultOldData = (GetTicketCollectionResult)RollsMary.Share.Utils.CloneObject(TicketCollectionResultData);
            }
        }

        private ObservableCollection<Option> LoadTravelAgency() {
            ObservableCollection<Option> travelAgencyList = new ObservableCollection<Option>();
            GetTravelAgencyListRp _u = __repository.GetTravelAgencyList(new GetTravelAgencyListRt() { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
            travelAgencyList.Add(new Option { Title = string.Empty, Key = " " });

            if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                foreach (GetTravelAgencyList_BookingResult result in _u.wLst.Where(obj => obj.wIsShowTic == 'Y'))
                    travelAgencyList.Add(new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString() });
            }

            return travelAgencyList;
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
                    rt.wLineGrp = string.IsNullOrWhiteSpace(item.wLineGrp) ? string.Empty : item.wLineGrp;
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
                UCDebitDateVM.IsExpenseDateEnable = true;
                UCDebitDateVM.IsDebitDateEnable = true;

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
                UCDebitDateVM.IsExpenseDateEnable = false;
                UCDebitDateVM.IsDebitDateEnable = false;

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
                UCDebitDateVM.IsCancelVisible = false;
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
                UCDebitDateVM.IsExpenseDateEnable = false;
                UCDebitDateVM.IsDebitDateEnable = false;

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
                UCDebitDateVM.IsDebitDateEnable = false;
                //UCDebitDateVM.IsCancelReasonVisible = true;
                UCDebitDateVM.IsCancelVisible = true;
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
                UCDebitDateVM.IsExpenseDateEnable = false;
                UCDebitDateVM.IsDebitDateEnable = false;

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

                UCDebitDateVM.IsCancelVisible = true;
                UCDebitDateVM.IsCancelDebitVisible = true;
                UCDebitDateVM.IsCancelReasonEnable = true;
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
                UCDebitDateVM.IsExpenseDateEnable = false;
                UCDebitDateVM.IsDebitDateEnable = false;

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
            LoadAdditionalExpenseDetails(result.wBookingRefRid);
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
            if (ucAdditionalExpensesLstVM.AdditionalExpensesList != null && ucAdditionalExpensesLstVM.AdditionalExpensesList.Count > 0) {
                var _additionalExpensesLst = ucAdditionalExpensesLstVM.AdditionalExpensesList.Where(a => a.wBookingStatus.ToUpper().Equals("C") || a.wBookingStatus.ToUpper().Equals("P"));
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

        private BookingService.SetBookingResult SetBookingDetailObject() {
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
            //ActionBookingShowTicketResultData.pBookingResult.wUpdBy = (long)LoginInfo.wUserRid;
            ActionBookingShowTicketResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
            ActionBookingShowTicketResultData.pBookingResult.wUpdDt = RollsMary.Share.Utils.Now;
            ActionBookingShowTicketResultData.pBookingResult.wDebitDt = (DateTime)UCDebitDateVM.wDebitDate;
            ActionBookingShowTicketResultData.pBookingResult.wExpDt = (DateTime)UCDebitDateVM.wExpenseDateTime;
            ActionBookingShowTicketResultData.pBookingResult.wTravePkgRid = (string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) || !UcTravelPackageVM.IsUseTravelPackage) ? 0 : Convert.ToInt64(UcTravelPackageVM.wTravePkgRid);
            ActionBookingShowTicketResultData.pBookingResult.wEventCodeRid = ((UcTravelPackageVM.wEventCodeRid) == 0) ? 0 : UcTravelPackageVM.wEventCodeRid;
            //ActionBookingShowTicketResultData.pBookingResult.wUseTravelPkg = ((UcTravelPackageVM.IsUseTravelPackage)) ? 'Y' : 'N';
            if (BookingResultData != null && BookingResultData.RowID > 0) {
                ActionBookingShowTicketResultData.pBookingResult.RowID = BookingResultData.RowID;
            }
            if ((Status == "CL" || Status == "RF")) {
                ActionBookingShowTicketResultData.pBookingResult.wCancelDt = (DateTime)UCDebitDateVM.wCancelDate;
                ActionBookingShowTicketResultData.pBookingResult.wCancelBy = LoginInfo.wUserRid.GetValueOrDefault(0);
                ActionBookingShowTicketResultData.pBookingResult.wCancelReasonCd = UCDebitDateVM.wCancelReason;
                //ActionBookingShowTicketResultData.pBookingResult.wCancelDebitDt = (DateTime)UCDebitDateVM.wCancelDebitDate;
            }
            if (Status == "RF") {
                ActionBookingShowTicketResultData.pBookingResult.wCancelDebitDt = (DateTime)UCDebitDateVM.wCancelDebitDate;
            }
            ActionBookingShowTicketResultData.pBookingResult.wOtherReason = UCDebitDateVM.wOtherReason == null ? string.Empty : UCDebitDateVM.wOtherReason;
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
                    BookingShowId = (IsFirstLoad || (!string.IsNullOrWhiteSpace(__original_Status) && __original_Status != "P")) ? ActionBookingShowTicketResultData.pBookingShowTicketResult.RowID : 0
                };

                ActionBookingShowTicketResultData.pBookingShowTicketResult.wShowRid = Convert.ToInt64(SelectedShow.Key);
                IsBusy = true;

                GetShowTicketPriceByBookingShowIdRp _result = __repository.GetShowTicketPriceByBookingShowID(pRt);
                if (_result.wLst != null) {
                    ActionBookingShowTicketResultData.pShowTicketPriceLstResult = _result.wLst;
                    if (ActionBookingShowTicketResultData.pBookingShowTicketResult.RowID > 0 && ActionBookingShowTicketResultData.pShowTicketPriceLstResult.Length > 0) {
                        foreach (var item in ActionBookingShowTicketResultData.pShowTicketPriceLstResult) {
                            item.wBookingShowRid = ActionBookingShowTicketResultData.pBookingShowTicketResult.RowID;
                        }
                    }
                }

                IsBusy = false;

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
            if (ucAdditionalExpensesLstVM != null && ucAdditionalExpensesLstVM.AdditionalExpensesList != null && ucAdditionalExpensesLstVM.AdditionalExpensesList.Count > 0) {
                List<AdditionalExpensesDetails> _additionalExpensesList = ucAdditionalExpensesLstVM.AdditionalExpensesList.ToList().FindAll(x => x.wBookingStatus == "P");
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
                } else if (UCDebitDateVM.wExpenseDateTime == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wShowTicket, " " + Lang.txtExpenseDateTime)));
                    return false;
                } else if (UCDebitDateVM.wDebitDate == null) {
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
            if (!UCDebitDateVM.ValidateCancelStatus(Status, Lang.wShowTicket)) {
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
            public BookingShowTicketTemp(IBookingRepository pbookingRepository)
                : base(pbookingRepository) {
            }

            // private IBookingRepository __bookingRepository = new BookingRepository();
            //BookingShowTicketInfoDtlViewModel obj = new BookingShowTicketInfoDtlViewModel();

            //public List<BookingShowTicketTemp> childBookingShowTicketLstTemp = new List<BookingShowTicketTemp>();

            #region getter and setter
            private ActionBookingShowTicketRt __tempActionBookingShowTicketResultData;
            public ActionBookingShowTicketRt TempActionBookingShowTicketResultData {
                get { return __tempActionBookingShowTicketResultData; }
                set {
                    Set(() => TempActionBookingShowTicketResultData, ref __tempActionBookingShowTicketResultData, value);
                }
            }

            private bool __isCostAndPriceEnable;
            public bool IsCostAndPriceEnable {
                get { return __isCostAndPriceEnable; }
                set {
                    Set(() => IsCostAndPriceEnable, ref __isCostAndPriceEnable, value);
                }
            }

            private bool __isCostEnable;
            public bool IsCostEnable {
                get { return __isCostEnable; }
                set {
                    Set(() => IsCostEnable, ref __isCostEnable, value);
                }
            }

            private new bool __isInProgress;
            public new bool IsInProgress {
                get { return __isInProgress; }
                set {
                    Set(() => IsInProgress, ref __isInProgress, value);
                }
            }

            private bool __isQuantityEnable = true;
            public bool IsQuantityEnable {
                get { return __isQuantityEnable; }
                set {
                    Set(() => IsQuantityEnable, ref __isQuantityEnable, value);
                }
            }

            private new bool __isScalpedTicket;
            public new bool IsScalpedTicket {
                get { return __isScalpedTicket; }
                set {
                    Set(() => IsScalpedTicket, ref __isScalpedTicket, value);
                }
            }

            private int __wQuantity;
            public int wQuantity {
                get { return this.__wQuantity; }
                set {
                    Set(() => wQuantity, ref __wQuantity, value);
                    BookingShowTicketLstTemp = this.ChildBookingShowTicketLstTemp;
                    //base.CalculateTicketDetails();
                }
            }

            private List<BookingShowTicketTemp> __childBookingShowTicketLstTemp;
            public List<BookingShowTicketTemp> ChildBookingShowTicketLstTemp {
                get { return this.__childBookingShowTicketLstTemp; }
                set {
                    Set(() => ChildBookingShowTicketLstTemp, ref __childBookingShowTicketLstTemp, value);
                }
            }

            private long __rowID;
            public long wRowID {
                get { return this.__rowID; }
                set {
                    Set(() => wRowID, ref __rowID, value);
                }
            }

            private decimal __wAmount;
            public decimal wAmount {
                get { return this.__wAmount; }
                set {
                    Set(() => wAmount, ref __wAmount, value);
                    BookingShowTicketLstTemp = this.ChildBookingShowTicketLstTemp;
                }
            }

            private long __wBookingShowId;
            public long wBookingShowId {
                get { return this.__wBookingShowId; }
                set {
                    Set(() => wBookingShowId, ref __wBookingShowId, value);
                }
            }

            private decimal __wCost;
            public decimal wCost {
                get { return this.__wCost; }
                set {
                    Set(() => wCost, ref __wCost, value);
                    BookingShowTicketLstTemp = this.ChildBookingShowTicketLstTemp;
                }
            }

            private long __wShowRId;
            public long wShowRId {
                get { return this.__wShowRId; }
                set {
                    Set(() => wShowRId, ref __wShowRId, value);
                }
            }

            private long __wShowTicketPriceId;
            public long wShowTicketPriceId {
                get { return this.__wShowTicketPriceId; }
                set {
                    Set(() => wShowTicketPriceId, ref __wShowTicketPriceId, value);
                }
            }

            private string __wTicketType;
            public string wTicketType {
                get { return this.__wTicketType; }
                set {
                    Set(() => wTicketType, ref __wTicketType, value);
                }
            }
            #endregion getter and setter
        }
        #endregion PUBLIC CLASS
    }
}