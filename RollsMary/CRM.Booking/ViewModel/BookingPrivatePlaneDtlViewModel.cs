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
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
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

    public class BookingPrivatePlaneDtlViewModel : BookingBase {
        #region CLEANUP
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcStrCounterAndAccountVM != null) {
                _UcStrCounterAndAccountVM.PropertyChanged -= _UcStrCounterAndAccountVM_PropertyChanged;
                _UcStrCounterAndAccountVM.UcAgentVM.PropertyChanged -= _UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                _UcStrCounterAndAccountVM.Cleanup();
            }
            if (_UcDateVM != null) {
                _UcDateVM.PropertyChanged -= _UcDateVM_PropertyChanged;
                _UcDateVM.Cleanup();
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
            if (_UcStrAdditionExpensesVM != null) {
                _UcStrAdditionExpensesVM.PropertyChanged -= _UcStrAdditionExpensesVM_PropertyChanged;
                _UcStrAdditionExpensesVM.Cleanup();
            }
            #region Booking Related Expenses Transaction
            if (__ucBookingRelatedExpTranLstVM != null) {
                __ucBookingRelatedExpTranLstVM.PropertyChanged -= __ucBookingRelatedExpTranLstVM_PropertyChanged;
                __ucBookingRelatedExpTranLstVM.Cleanup();
                __ucBookingRelatedExpTranLstVM = null;
            }
            #endregion Booking Related Expenses Transaction

            if (__ucAdditionalExpensesLstVM != null)
                __ucAdditionalExpensesLstVM.PropertyChanged -= __ucAdditionalExpensesLstVM_PropertyChanged;

            if (__ucDocumentLstViewModel != null)
                __ucDocumentLstViewModel.PropertyChanged -= __ucDocumentLstViewModel_PropertyChanged;

            if (__ucCashTransferVM != null) {
                __ucCashTransferVM.PropertyChanged -= __ucCashTransferVM_PropertyChanged;
                __ucCashTransferVM.Cleanup();
                __ucCashTransferVM = null;
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BookingPrivatePlaneDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private ActionBookingPrivatePlaneRt ActionBookingPrivatePlaneResultDataCopy;
        private AdditionalExpensesResult __additionalExpenses;
        private IBookingRepository __repository;
        private Option _oldValue;
        private readonly string __additionalExpEditToken;
        private readonly string __additionalExpToken;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __original_Status = string.Empty;
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        private ActionBookingPrivatePlaneRt __actionBookingPrivatePlaneResultData;
        public ActionBookingPrivatePlaneRt ActionBookingPrivatePlaneResultData {
            get { return __actionBookingPrivatePlaneResultData; }
            set {
                Set(() => ActionBookingPrivatePlaneResultData, ref __actionBookingPrivatePlaneResultData, value);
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

        private AdditionalExpensesDetails __additionalExpense;
        public AdditionalExpensesDetails AdditionalExpense {
            get { return this.__additionalExpense; }
            set {
                Set(() => AdditionalExpense, ref __additionalExpense, value);
            }
        }

        private AdditionalExpensesModel __additionalExpensesDtl;
        public AdditionalExpensesModel AdditionalExpensesDtl {
            get {
                return __additionalExpensesDtl;
            }
            set {
                Set(() => AdditionalExpensesDtl, ref __additionalExpensesDtl, value);
            }
        }

        private AdditionalExpensesModel __additionalExpensesModelData;
        public AdditionalExpensesModel AdditionalExpensesModelData {
            get { return __additionalExpensesModelData; }
            set {
                Set(() => AdditionalExpensesModelData, ref __additionalExpensesModelData, value);
            }
        }

        private bool __bookingDetailDisable;
        public bool BookingDetailDisable {
            get { return __bookingDetailDisable; }
            set {
                Set(() => BookingDetailDisable, ref __bookingDetailDisable, value);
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

        private bool __isBookingDetailCurrencyDisable;
        public bool IsBookingDetailCurrencyDisable {
            get { return __isBookingDetailCurrencyDisable; }
            set {
                Set(() => IsBookingDetailCurrencyDisable, ref __isBookingDetailCurrencyDisable, value);
            }
        }

        private bool __isBookingEnable = true;
        public bool IsBookingEnable {
            get { return this.__isBookingEnable; }
            set {
                Set(() => IsBookingEnable, ref __isBookingEnable, value);
            }
        }

        private bool __isChangeOrder;
        public bool IsChangeOrder {
            get { return this.__isChangeOrder; }
            set {
                Set(() => IsChangeOrder, ref __isChangeOrder, value);
            }
        }

        private bool __isClientEnable = true;
        public bool IsClientEnable {
            get { return this.__isClientEnable; }
            set {
                Set(() => IsClientEnable, ref __isClientEnable, value);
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
        private bool __isPaymentMethod_DC = true;
        public bool IsPaymentMethod_DC {
            get { return this.__isPaymentMethod_DC; }
            set {
                Set(() => IsPaymentMethod_DC, ref __isPaymentMethod_DC, value);
            }
        }
        private bool __isEnableCancelDate;
        public bool IsEnableCancelDate {
            get { return __isEnableCancelDate; }
            set {
                Set(() => IsEnableCancelDate, ref __isEnableCancelDate, value);
            }
        }

        private bool __isEnableDeptArrDateTime;
        public bool IsEnableDeptArrDateTime {
            get { return __isEnableDeptArrDateTime; }
            set {
                Set(() => IsEnableDeptArrDateTime, ref __isEnableDeptArrDateTime, value);
            }
        }

        private bool __isEnableFlightDetail;
        public bool IsEnableFlightDetail {
            get { return __isEnableFlightDetail; }
            set {
                Set(() => IsEnableFlightDetail, ref __isEnableFlightDetail, value);
            }
        }

        private bool __isEnableTotal;
        public bool IsEnableTotal {
            get { return __isEnableTotal; }
            set {
                Set(() => IsEnableTotal, ref __isEnableTotal, value);
            }
        }

        private bool __isFlightEnable = true;
        public bool IsFlightEnable {
            get { return this.__isFlightEnable; }
            set {
                Set(() => IsFlightEnable, ref __isFlightEnable, value);
            }
        }

        private bool __isGridEnable;
        public bool IsGridEnable {
            get { return __isGridEnable; }
            set {
                Set(() => IsGridEnable, ref __isGridEnable, value);
            }
        }

        private bool __isReceiptShow;
        public bool IsReceiptShow {
            get { return this.__isReceiptShow; }
            set { Set(() => IsReceiptShow, ref __isReceiptShow, value); }
        }

        private bool __isRelatedDocumentEnable = true;
        public bool IsRelatedDocumentEnable {
            get { return this.__isRelatedDocumentEnable; }
            set {
                Set(() => IsRelatedDocumentEnable, ref __isRelatedDocumentEnable, value);
            }
        }

        private bool __isucCounterEnable = true;
        public bool IsucCounterEnable {
            get { return this.__isucCounterEnable; }
            set {
                Set(() => IsucCounterEnable, ref __isucCounterEnable, value);
            }
        }

        private bool __isUpdate { get; set; }

        private bool __isVisibileAddFlightBtn;
        public bool IsVisibileAddFlightBtn {
            get { return __isVisibileAddFlightBtn; }
            set {
                Set(() => IsVisibileAddFlightBtn, ref __isVisibileAddFlightBtn, value);
            }
        }

        private bool __isVisible;
        public bool IsVisible {
            get { return __isVisible; }
            set {
                Set(() => IsVisible, ref __isVisible, value);
            }
        }

        private bool __isVoucherEnable = true;
        public bool IsVoucherEnable {
            get { return this.__isVoucherEnable; }
            set {
                Set(() => IsVoucherEnable, ref __isVoucherEnable, value);
            }
        }

        private bool _canShowAgencyList;
        public bool CanShowAgencyList {
            get { return this._canShowAgencyList; }
            set {
                Set(() => CanShowAgencyList, ref _canShowAgencyList, value);
            }
        }

        private bool _canShowHotelList;
        public bool CanShowHotelList {
            get { return this._canShowHotelList; }
            set {
                Set(() => CanShowHotelList, ref _canShowHotelList, value);
            }
        }

        private bool _isEnableConfirmQty;
        public bool IsEnableConfirmQty {
            get { return _isEnableConfirmQty; }
            set {
                Set(() => IsEnableConfirmQty, ref _isEnableConfirmQty, value);
            }
        }

        private bool _isEnableCurrency;
        public bool IsEnableCurrency {
            get { return _isEnableCurrency; }
            set {
                Set(() => IsEnableCurrency, ref _isEnableCurrency, value);
            }
        }

        private bool _isEnableOrderNo;
        public bool IsEnableOrderNo {
            get { return _isEnableOrderNo; }
            set {
                Set(() => IsEnableOrderNo, ref _isEnableOrderNo, value);
            }
        }

        private bool _isEnableRemark;
        public bool IsEnableRemark {
            get { return _isEnableRemark; }
            set {
                Set(() => IsEnableRemark, ref _isEnableRemark, value);
            }
        }

        private DateTime __debitDate;
        public DateTime DebitDate {
            get { return this.__debitDate; }
            set {
                Set(() => DebitDate, ref __debitDate, value);
            }
        }

        private decimal __additionalFee;
        public decimal AdditionalFee {
            get { return this.__additionalFee; }
            set { Set(() => AdditionalFee, ref __additionalFee, value); }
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
                        ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wExpAmt = TotalAmount != 0 ? (decimal)TotalAmount : 0;
                        break;

                    default:
                        ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wExpAmt = 0;
                        break;
                }
            }
        }

        private decimal __unitPrice;
        public decimal UnitPrice {
            get { return this.__unitPrice; }
            set {
                Set(() => UnitPrice, ref __unitPrice, value);
                //大单的总值跟客户沒有關係，不會因為客户的人數而令總值有任何變動
                //總值是用户自己輸入的
                //CalculateTotalAmt();
            }
        }

        private GetBookingPrivatePlaneLstResult __BookingPrivatePlaneResultData;
        public GetBookingPrivatePlaneLstResult BookingPrivatePlaneResultData {
            get { return __BookingPrivatePlaneResultData; }
            set {
                Set(() => BookingPrivatePlaneResultData, ref __BookingPrivatePlaneResultData, value);
            }
        }

        private GetBookingPrivatePlaneResult __privatePlaneDetailsRessultData;
        public GetBookingPrivatePlaneResult PrivatePlaneDetailsResultData {
            get { return __privatePlaneDetailsRessultData; }
            set {
                Set(() => PrivatePlaneDetailsResultData, ref __privatePlaneDetailsRessultData, value);
            }
        }

        private GetBookingPrivatePlaneResult __setBookingPrivatePlaneOldData { get; set; }

        private GetBookingResult __BookingResultData;
        public GetBookingResult BookingResultData {
            get { return __BookingResultData; }
            set {
                Set(() => BookingResultData, ref __BookingResultData, value);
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

        private ICommand __addFlightCmd;
        public ICommand AddFlightCmd {
            get {
                if (__addFlightCmd == null) {
                    __addFlightCmd = new RelayCommand(() => AddFlightDetails());
                }
                return __addFlightCmd;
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

        private ICommand __deleteFlightCmd;
        public ICommand DeleteFlightCmd {
            get {
                if (__deleteFlightCmd == null) {
                    __deleteFlightCmd = new RelayCommand<object>((param) => DeleteFlightDetails(param));
                }
                return __deleteFlightCmd;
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

        private int __quantity;
        public int Quantity {
            get { return this.__quantity; }
            set {
                Set(() => Quantity, ref __quantity, value);
                //大单的总值跟客户沒有關係，不會因為客户的人數而令總值有任何變動
                //總值是用户自己輸入的
                //CalculateTotalAmt();
            }
        }

        private long __routeRID;
        public long RouteRID {
            get { return __routeRID; }
            set {
                Set(() => RouteRID, ref __routeRID, value);
                UpdateUnitPrice();
            }
        }

        private long __wBookingId;
        public long WBookingId {
            get { return __wBookingId; }
            set {
                Set(() => WBookingId, ref __wBookingId, value);
            }
        }

        private ObservableCollection<GetPassengerDetailsByBookingId_BookingResult> __GetPassengerDetailsByBookingIdResult;
        public ObservableCollection<GetPassengerDetailsByBookingId_BookingResult> GetPassengerDetailsByBookingIdResult {
            get { return this.__GetPassengerDetailsByBookingIdResult; }
            set {
                Set(() => GetPassengerDetailsByBookingIdResult, ref __GetPassengerDetailsByBookingIdResult, value);
            }
        }

        private List<PrivatePlaneRouteModel> __oldPrivatePlaneRouteList;
        private ObservableCollection<Option> __airportLst { get; set; }

        private ObservableCollection<Option> __bookingFlightTypeList;
        public ObservableCollection<Option> BookingFlightTypeList {
            get { return __bookingFlightTypeList; }
            set {
                Set(() => BookingFlightTypeList, ref __bookingFlightTypeList, value);
            }
        }

        private ObservableCollection<Option> __giftReasonLst;
        public ObservableCollection<Option> GiftReasonLst {
            get { return this.__giftReasonLst; }
            set {
                Set(() => GiftReasonLst, ref __giftReasonLst, value);
            }
        }

        private ObservableCollection<Option> _cityLst;
        public ObservableCollection<Option> CityList {
            get { return this._cityLst; }
            set {
                Set(() => CityList, ref _cityLst, value);
            }
        }

        private ObservableCollection<Option> _currencyLst;
        public ObservableCollection<Option> CurrencyLst {
            get { return this._currencyLst; }
            set {
                Set(() => CurrencyLst, ref _currencyLst, value);
            }
        }

        private ObservableCollection<Option> _hotelLst;
        public ObservableCollection<Option> HotelList {
            get { return this._hotelLst; }
            set {
                Set(() => HotelList, ref _hotelLst, value);
                this.HotelSupplier = new Provider.PrivatePlaneChangeSupplierSuggestionProvider(value?.Select(hotelsupplier => new Option { Key = hotelsupplier.Key, Title = hotelsupplier.Title }).ToList());
            }
        }

        private ObservableCollection<Option> _languageLst;
        public ObservableCollection<Option> LanguageList {
            get { return this._languageLst; }
            set {
                Set(() => LanguageList, ref _languageLst, value);
            }
        }

        private ObservableCollection<Option> _needWifiLst;
        public ObservableCollection<Option> NeedWifiList {
            get { return this._needWifiLst; }
            set {
                Set(() => NeedWifiList, ref _needWifiLst, value);
            }
        }

        private ObservableCollection<Option> _paymentMethodLst;
        public ObservableCollection<Option> PaymentMethodLst {
            get { return this._paymentMethodLst; }
            set {
                Set(() => PaymentMethodLst, ref _paymentMethodLst, value);
            }
        }

        private ObservableCollection<Option> _privatePlaneStatusLst;
        public ObservableCollection<Option> PrivatePlaneStatusLst {
            get { return this._privatePlaneStatusLst; }
            set {
                Set(() => PrivatePlaneStatusLst, ref _privatePlaneStatusLst, value);
            }
        }

        private ObservableCollection<Option> _smokingNoSmokingLst;
        public ObservableCollection<Option> SmokingNoSmokingList {
            get { return this._smokingNoSmokingLst; }
            set {
                Set(() => SmokingNoSmokingList, ref _smokingNoSmokingLst, value);
            }
        }

        private ObservableCollection<Option> _supplierLst;
        public ObservableCollection<Option> SupplierLst {
            get { return this._supplierLst; }
            set {
                Set(() => SupplierLst, ref _supplierLst, value);
            }
        }

        private ObservableCollection<Option> _travelAgencyLst;
        public ObservableCollection<Option> TravelAgencyLst {
            get { return this._travelAgencyLst; }
            set {
                Set(() => TravelAgencyLst, ref _travelAgencyLst, value);
                this.TravelSupplier = new Provider.PrivatePlaneChangeSupplierSuggestionProvider(value?.Select(travelsupplier => new Option { Key = travelsupplier.Key, Title = travelsupplier.Title }).ToList());
            }
        }

        private ObservableCollection<Option> _wifiLst;
        public ObservableCollection<Option> WifiLst {
            get { return this._wifiLst; }
            set {
                Set(() => WifiLst, ref _wifiLst, value);
            }
        }

        private ObservableCollection<PrivatePlaneRouteModel> __privatePlaneRouteList;
        public ObservableCollection<PrivatePlaneRouteModel> PrivatePlaneRouteList {
            get { return __privatePlaneRouteList; }
            set {
                Set(() => PrivatePlaneRouteList, ref __privatePlaneRouteList, value);
            }
        }

        private List<SeteVoucherResult> __oldVoucherLstData;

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

        private Option __selectedHotelSupplier;
        public Option SelectedHotelSupplier {
            get { return this.__selectedHotelSupplier; }
            set {
                Set(() => SelectedHotelSupplier, ref __selectedHotelSupplier, value);
                if (ActionBookingPrivatePlaneResultData != null && ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult != null)
                    ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wHotelRid = value != null ? Convert.ToInt64(value.Key) : 0;
            }
        }

        private Option __selectedTravelSupplier;
        public Option SelectedTravelSupplier {
            get { return this.__selectedTravelSupplier; }
            set {
                Set(() => SelectedTravelSupplier, ref __selectedTravelSupplier, value);
                if (ActionBookingPrivatePlaneResultData != null && ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult != null)
                    ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wTravelAgencyRid = value != null ? Convert.ToInt64(value.Key) : 0;
            }
        }

        private Option __supplier;
        public Option Supplier {
            get { return this.__supplier; }
            set {
                Set(() => Supplier, ref __supplier, value);
                SelectedSupplier = value != null ? value.Key : string.Empty;
            }
        }

        private Option _changeStatus;
        public Option ChangeStatus {
            get { return this._changeStatus; }
            set {
                Set(() => ChangeStatus, ref _changeStatus, value);
                if (_oldValue == null)
                    _oldValue = value;
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus = value.Key.ToString();
            }
        }

        private Provider.PrivatePlaneChangeSupplierSuggestionProvider __hotelSupplier;
        public Provider.PrivatePlaneChangeSupplierSuggestionProvider HotelSupplier {
            get { return this.__hotelSupplier; }
            set {
                Set(() => HotelSupplier, ref __hotelSupplier, value);
            }
        }

        private Provider.PrivatePlaneChangeSupplierSuggestionProvider __travelSupplier;
        public Provider.PrivatePlaneChangeSupplierSuggestionProvider TravelSupplier {
            get { return this.__travelSupplier; }
            set {
                Set(() => TravelSupplier, ref __travelSupplier, value);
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

        private string __bookingFlightTypeKey;
        public string BookingFlightTypeKey {
            get { return __bookingFlightTypeKey; }
            set {
                Set(() => BookingFlightTypeKey, ref __bookingFlightTypeKey, value);
                if (__isUpdate) {
                    BookingFlightType _bookingFlightTypeName = BookingFlightType.None;
                    Enum.TryParse(BookingFlightTypeKey, out _bookingFlightTypeName);
                    List<PrivatePlaneRouteModel> _privatePlaneRouteList = new List<PrivatePlaneRouteModel>();
                    switch (_bookingFlightTypeName) {
                        case BookingFlightType.ROUND:
                            PrivatePlaneRouteModel _privatePlaneRouteModel = null;
                            if (PrivatePlaneRouteList != null && PrivatePlaneRouteList.Count > 0) {
                                int _count = 1;
                                foreach (PrivatePlaneRouteModel item in PrivatePlaneRouteList) {
                                    _privatePlaneRouteModel = item;
                                    _privatePlaneRouteModel.IsVisibleDeleteBtn = false;
                                    _privatePlaneRouteModel.IsEnableReturnBtn = false;
                                    if (item.ArrivalAirport != null && !string.IsNullOrWhiteSpace(item.ArrivalAirport.Key))
                                        _privatePlaneRouteModel.PrivatePlaneRoute.wArrivalAirportRid = Convert.ToInt64(item.ArrivalAirport.Key);

                                    if (item.DepartureAirport != null && !string.IsNullOrWhiteSpace(item.DepartureAirport.Key))
                                        _privatePlaneRouteModel.PrivatePlaneRoute.wDepartureAirportRid = Convert.ToInt64(item.DepartureAirport.Key);

                                    if (item.City != null && !string.IsNullOrWhiteSpace(item.City.Key))
                                        _privatePlaneRouteModel.PrivatePlaneRoute.wCityCd = item.City.Key;

                                    _privatePlaneRouteModel.DepartureAirport = __airportLst.Where(x => x.Key == item.PrivatePlaneRoute.wDepartureAirportRid.ToString()).FirstOrDefault();
                                    _privatePlaneRouteModel.ArrivalAirport = __airportLst.Where(x => x.Key == item.PrivatePlaneRoute.wArrivalAirportRid.ToString()).FirstOrDefault();
                                    _privatePlaneRouteModel.City = CityList.Where(x => x.Key == item.PrivatePlaneRoute.wCityCd).FirstOrDefault();

                                    if (_count == 2) {
                                        _privatePlaneRouteModel.PrivatePlaneRoute.wIsReturn = 'Y';
                                        _privatePlaneRouteModel.IsEnableReturnBtn = false;
                                        _privatePlaneRouteList.Add(_privatePlaneRouteModel);
                                        break;
                                    } else
                                        _privatePlaneRouteModel.PrivatePlaneRoute.wIsReturn = 'N';

                                    _privatePlaneRouteList.Add(_privatePlaneRouteModel);
                                    _count++;
                                }
                                if (_privatePlaneRouteList.Count < 2) {
                                    _privatePlaneRouteModel = new PrivatePlaneRouteModel();
                                    _privatePlaneRouteModel.PrivatePlaneRoute = new GetPrivatePlaneRouteDtlLstResult();
                                    _privatePlaneRouteModel.PrivatePlaneRoute.wIsReturn = 'Y';
                                    _privatePlaneRouteModel.PrivatePlaneRoute.wLine = 2;
                                    _privatePlaneRouteModel.IsVisibleDeleteBtn = false;
                                    _privatePlaneRouteModel.IsEnableReturnBtn = false;
                                    _privatePlaneRouteList.Add(_privatePlaneRouteModel);
                                }
                                PrivatePlaneRouteList = new ObservableCollection<PrivatePlaneRouteModel>(_privatePlaneRouteList);
                            }
                            IsVisibileAddFlightBtn = false;
                            break;

                        case BookingFlightType.MULTI:  //BookingFlightType.MultiCity
                            IsVisibileAddFlightBtn = true;
                            //                            if (PrivatePlaneRouteList.Count < 2) {
                            //                                _privatePlaneRouteModel = new PrivatePlaneRouteModel();
                            //                                _privatePlaneRouteModel.PrivatePlaneRoute = new GetPrivatePlaneRouteDtlLstResult();
                            //                                _privatePlaneRouteModel.PrivatePlaneRoute.wIsReturn = 'N';
                            //                                _privatePlaneRouteModel.PrivatePlaneRoute.wLine = 2;
                            //                                _privatePlaneRouteModel.IsVisibleDeleteBtn = false;
                            ////                                _privatePlaneRouteModel.IsEnableReturnBtn = _counter > 1;
                            //                                PrivatePlaneRouteList.Add(_privatePlaneRouteModel);
                            //                            } else
                            //                                PrivatePlaneRouteList.ToList().ForEach(x => x.PrivatePlaneRoute.wIsReturn = 'N');
                            //                            break;

                            List<PrivatePlaneRouteModel> _routeModelList = new List<PrivatePlaneRouteModel>();
                            PrivatePlaneRouteModel _pRouteModel = null;
                            int _counter = 0;
                            foreach (PrivatePlaneRouteModel item in PrivatePlaneRouteList) {
                                _counter++;
                                _pRouteModel = item;
                                if (item.ArrivalAirport != null && !string.IsNullOrWhiteSpace(item.ArrivalAirport.Key))
                                    _pRouteModel.PrivatePlaneRoute.wArrivalAirportRid = Convert.ToInt64(item.ArrivalAirport.Key);

                                if (item.DepartureAirport != null && !string.IsNullOrWhiteSpace(item.DepartureAirport.Key))
                                    _pRouteModel.PrivatePlaneRoute.wDepartureAirportRid = Convert.ToInt64(item.DepartureAirport.Key);

                                if (item.City != null && !string.IsNullOrWhiteSpace(item.City.Key))
                                    _pRouteModel.PrivatePlaneRoute.wCityCd = item.City.Key;

                                _pRouteModel.IsEnableReturnBtn = _counter > 1;
                                _pRouteModel.IsVisibleDeleteBtn = _counter > 2;
                                _pRouteModel.DepartureAirport = __airportLst.Where(x => x.Key == item.PrivatePlaneRoute.wDepartureAirportRid.ToString()).FirstOrDefault();
                                _pRouteModel.ArrivalAirport = __airportLst.Where(x => x.Key == item.PrivatePlaneRoute.wArrivalAirportRid.ToString()).FirstOrDefault();
                                _pRouteModel.City = CityList.Where(x => x.Key == item.PrivatePlaneRoute.wCityCd).FirstOrDefault();
                                _pRouteModel.PrivatePlaneRoute.wIsReturn = 'N';
                                _routeModelList.Add(_pRouteModel);
                            }
                            if (PrivatePlaneRouteList.Count < 2) {
                                _pRouteModel = new PrivatePlaneRouteModel();
                                _pRouteModel.PrivatePlaneRoute = new GetPrivatePlaneRouteDtlLstResult();
                                _pRouteModel.PrivatePlaneRoute.wIsReturn = 'N';
                                _pRouteModel.PrivatePlaneRoute.wLine = 2;
                                _pRouteModel.IsVisibleDeleteBtn = false;
                                _pRouteModel.IsEnableReturnBtn = true;
                                _routeModelList.Add(_pRouteModel);
                            }
                            PrivatePlaneRouteList = new ObservableCollection<PrivatePlaneRouteModel>(_routeModelList);
                            break;

                        case BookingFlightType.ONEWAY:  //BookingFlightType.OneWay
                            if (PrivatePlaneRouteList != null && PrivatePlaneRouteList.Count > 1) {
                                PrivatePlaneRouteModel _routeModel = PrivatePlaneRouteList.First();
                                if (_routeModel.ArrivalAirport != null && !string.IsNullOrWhiteSpace(_routeModel.ArrivalAirport.Key))
                                    _routeModel.PrivatePlaneRoute.wArrivalAirportRid = Convert.ToInt64(_routeModel.ArrivalAirport.Key);

                                if (_routeModel.DepartureAirport != null && !string.IsNullOrWhiteSpace(_routeModel.DepartureAirport.Key))
                                    _routeModel.PrivatePlaneRoute.wDepartureAirportRid = Convert.ToInt64(_routeModel.DepartureAirport.Key);

                                if (_routeModel.City != null && !string.IsNullOrWhiteSpace(_routeModel.City.Key))
                                    _routeModel.PrivatePlaneRoute.wCityCd = _routeModel.City.Key;

                                _routeModel.DepartureAirport = __airportLst.Where(x => x.Key == _routeModel.PrivatePlaneRoute.wDepartureAirportRid.ToString()).FirstOrDefault();
                                _routeModel.ArrivalAirport = __airportLst.Where(x => x.Key == _routeModel.PrivatePlaneRoute.wArrivalAirportRid.ToString()).FirstOrDefault();
                                _routeModel.City = CityList.Where(x => x.Key == _routeModel.PrivatePlaneRoute.wCityCd).FirstOrDefault();
                                _routeModel.IsVisibleDeleteBtn = false;
                                _routeModel.PrivatePlaneRoute.wIsReturn = 'N';
                                PrivatePlaneRouteList.Clear();
                                PrivatePlaneRouteList.Add(_routeModel);
                            }
                            IsVisibileAddFlightBtn = false;
                            break;
                    }
                    if (ActionBookingPrivatePlaneResultData != null && ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult != null && ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.RowID > 0) {
                        PrivatePlaneRouteList.ToList().ForEach(x => x.PrivatePlaneRoute.wBookingPrivatePlaneRid = ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.RowID);
                    }
                }
                RaisePropertyChanged("BookingFlightTypeName");
            }
        }

        private string __bookingNo;
        public string BookingNo {
            get { return __bookingNo; }
            set {
                Set(() => BookingNo, ref __bookingNo, value);
            }
        }

        private string __BookingNumberTitle;
        public string BookingNumberTitle {
            get { return __BookingNumberTitle; }
            set { Set(() => BookingNumberTitle, ref __BookingNumberTitle, value); }
        }

        private string __createdBy;
        public string CreatedBy {
            get { return __createdBy; }
            set {
                Set(() => CreatedBy, ref __createdBy, value);
            }
        }

        private string __oldStatus;
        public string OldStatus {
            get { return this.__oldStatus; }
            set {
                Set(() => OldStatus, ref __oldStatus, value);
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
                        ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wExpAmt = 0;
                        break;

                    case "DA": //Debit in account
                    case "ST-CASH": //Sun Travel-Cash
                    case "ST-AP": //Sun Travel-Alipay
                    case "ST-BT": //Sun Travel-Bank Transfer
                    case "ST-CC": //Sun Travel-Credit Card
                        ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wExpAmt = TotalAmount != 0 ? (decimal)TotalAmount : 0;
                        break;

                    case "GC": //Gifts from company
                        ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wExpAmt = TotalAmount != 0 ? (decimal)TotalAmount : 0;
                        break;

                    case "TP":
                        ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wExpAmt = 0;
                        break;

                    default:
                        ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wExpAmt = 0;
                        break;
                }
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wPaymentMethod = value;
                RaisePropertyChanged("PaymentMethod");

                if (PaymentMethod == "GC") {
                    IsVisPaymentMethod_GC = Visibility.Visible;
                    IsVisPaymentMethod_DC = Visibility.Collapsed;
                } else if (PaymentMethod == "DC") {
                    IsVisPaymentMethod_DC = Visibility.Visible;
                    IsVisPaymentMethod_GC = Visibility.Collapsed;
                } else {
                    IsVisPaymentMethod_GC = Visibility.Collapsed;
                    IsVisPaymentMethod_DC = Visibility.Collapsed;
                    ActionBookingPrivatePlaneResultData.pBookingResult.wGiftReasonCd = "";
                }
            }
        }

        private string __privatePlaneBookingStatus;
        public string PrivatePlaneBookingStatus {
            get { return __privatePlaneBookingStatus; }
            set {
                Set(() => PrivatePlaneBookingStatus, ref __privatePlaneBookingStatus, value);
                // Update UI on the basis of Booking Status.
                //UpdateUIbyBookingStatus();
            }
        }

        private string __selectedProduct;
        public string SelectedProduct {
            get {
                return this.__selectedProduct;
            }
            set {
                if (this.__selectedProduct != value) {
                    this.__selectedProduct = value;
                }
            }
        }

        private string __serviceLangNameText;
        public string ServiceLangNameText {
            get {
                return __serviceLangNameText;
            }
            set {
                Set(() => ServiceLangNameText, ref __serviceLangNameText, value);
            }
        }

        private string __status;
        public string Status {
            get { return __status; }
            set {
                Set(() => Status, ref __status, value);
            }
        }

        private string __statusText;
        public string StatusText {
            get { return __statusText; }
            set {
                Set(() => StatusText, ref __statusText, value);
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

                UpdateUnitPrice();
            }
        }

        private string _isVisibleDateCtr;
        public string IsVisibleDateCtr {
            get { return _isVisibleDateCtr; }
            set {
                Set(() => IsVisibleDateCtr, ref _isVisibleDateCtr, value);
            }
        }

        private string _selectedSupplier;
        public string SelectedSupplier {
            get { return this._selectedSupplier; }
            set {
                Set(() => SelectedSupplier, ref _selectedSupplier, value);
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wSupplier = value;
                if (value == "HO") {
                    CanShowHotelList = true;
                    CanShowAgencyList = false;
                } else {
                    CanShowAgencyList = true;
                    CanShowHotelList = false;
                }
            }
        }
        private string _supplierName;
        public string SupplierName {
            get { return _supplierName; }
            set {
                Set(() => SupplierName, ref _supplierName, value);
            }
        }
        private string _hotelSupplierName;
        public string HotelSupplierName {
            get { return _hotelSupplierName; }
            set {
                Set(() => HotelSupplierName, ref _hotelSupplierName, value);
            }
        }
        private string _travelSupplierName;
        public string TravelSupplierName {
            get { return _travelSupplierName; }
            set {
                Set(() => TravelSupplierName, ref _travelSupplierName, value);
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
            }
        }

        private UcAdditionalExpensesLstViewModel _UcStrAdditionExpensesVM;
        public UcAdditionalExpensesLstViewModel UcStrAdditionExpensesVM {
            get {
                //Load when using control
                if (_UcStrCounterAndAccountVM == null) {
                    _UcStrAdditionExpensesVM = new UcAdditionalExpensesLstViewModel();
                    _UcStrAdditionExpensesVM.PropertyChanged += _UcStrAdditionExpensesVM_PropertyChanged;
                }
                return _UcStrAdditionExpensesVM;
            }
            set {
                Set(() => UcStrAdditionExpensesVM, ref _UcStrAdditionExpensesVM, value);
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

        private UcDateViewModel _UcDateVM;
        public UcDateViewModel UcDateVM {
            get {
                //Load when using control
                if (_UcDateVM == null) {
                    _UcDateVM = new UcDateViewModel();
                    _UcDateVM.PropertyChanged += _UcDateVM_PropertyChanged;
                    _UcDateVM.IsShowYear = false;
                    _UcDateVM.IsShowYearMth = false;
                    _UcDateVM.IsShowDateText = false;
                    _UcDateVM.IsShowDate = true;
                    _UcDateVM.IsShowTime = true;
                    // _UcDateVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }
                return _UcDateVM;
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

        private UcPassengerInfoModel _ucPassengerInfoModelData;
        public UcPassengerInfoModel UcPassengerInfoModelData {
            get { return _ucPassengerInfoModelData; }
            set {
                Set(() => UcPassengerInfoModelData, ref _ucPassengerInfoModelData, value);
            }
        }
        #endregion PROPERTY

        #region CONSTRUCTOR
        public BookingPrivatePlaneDtlViewModel(IBookingRepository pRepository) {
            __additionalExpToken = "ADDITIONALEXPENSEDTL";
            __additionalExpEditToken = "ADDITIONALEXPENSEDTLEDIT";
            __repository = pRepository;
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        protected override long? BookingRefRid => this.BookingPrivatePlaneResultData?.wBookingRid;

        protected override GetBookingReceiptRt GetBookingReceiptRt() {
            var route = this.PrivatePlaneRouteList.OrderBy(item => item.DepartureDateTime);

            return new GetBookingReceiptRt {
                FunctionCd = this.FunctionCd,
                CustomerName = this.UcStrCounterAndAccountVM.wOwnerName,
                CustomerPhone = this.UcStrCounterAndAccountVM.wOwnerAuthTelephone,
                CreateUsrName = this.BookingPrivatePlaneResultData.wCreatedByCName,
                ReceitNo = this.BookingPrivatePlaneResultData.wRefNo,//發票單號為eBooking.wRefNo
                CurrencyType = this.BookingPrivatePlaneResultData.wCurrCode,
                PayMethod = this.PaymentMethodLst.FirstOrDefault(item => item.Key == this.PaymentMethod)?.Title?.Replace($"{this.PaymentMethod} - ", ""),
                Bookings = new BookingRt[] {
                    new BookingRt {
                        BookingRid = this.BookingRefRid,
                        BookingRefNo = this.BookingPrivatePlaneResultData.wRefNo,
                        BookingType = Lang.typePRIVATEPLANETICKET_Core,
                        UnitPrice = this.TotalAmount,
                        Quantity = 1,
                        DebitDate = this.UCDebitDateVM.wDebitDate,
                        Contents = new BookingPrivatePlaneInfo[] {
                            new BookingPrivatePlaneInfo {
                                BookerName = string.Join("，", this.GetPassengerDetailsByBookingIdResult?.Select(item => item.wCName)),
                                Route = $"{route.First().DepartureAirport.Title}{(route.Any(item => item.PrivatePlaneRoute?.wIsReturn == 'Y') ? " <-> " : " --> ")}{(route.LastOrDefault(item => item.PrivatePlaneRoute.wIsReturn != 'Y') ?? route.Last()).ArrivalAirport.Title}",
                                DepartureDateTime = this.PrivatePlaneRouteList.Min(item => item.DepartureDateTime),
                                ReturnDateTime = this.PrivatePlaneRouteList.Where(item => item.PrivatePlaneRoute?.wIsReturn == 'Y').OrderByDescending(item => item.DepartureDateTime).FirstOrDefault()?.DepartureDateTime
                            }
                        }
                    }
            }
            };
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                if (__setBookingPrivatePlaneOldData != null) {
                    if (__setBookingPrivatePlaneOldData.wReceiptNo != ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wReceiptNo ||
                       __setBookingPrivatePlaneOldData.wOrderNo != ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wOrderNo ||
                       __setBookingPrivatePlaneOldData.wPlaneModel != ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wPlaneModel ||
                       __setBookingPrivatePlaneOldData.wHasWifi != ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wHasWifi ||
                       __setBookingPrivatePlaneOldData.wIsSmoking != ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wIsSmoking ||
                       __setBookingPrivatePlaneOldData.wNoOfServiceStaff != ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wNoOfServiceStaff ||
                       __setBookingPrivatePlaneOldData.wTotalCost != ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wTotalCost ||
                       __setBookingPrivatePlaneOldData.wRemark != ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wRemark ||
                       __setBookingPrivatePlaneOldData.wIsUseBlackCard != ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wIsUseBlackCard ||
                       __setBookingPrivatePlaneOldData.wBookingNo != ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingNo)
                        IsDirty = true;
                }
            }
            if (!IsDirty) IsDirty = ComparePrivatePlaneRouteLstChanges();
            if (!IsDirty) IsDirty = CompareVoucherChanges();
            if (IsDirty && PrivatePlaneBookingStatus == "CO") {
                Run_Ext4Command();
                if (PrivatePlaneBookingStatus == "C") {
                    return false;
                } else {
                    return true;
                }
            } else {
                return base.Before_CloseCommand();
            }
        }

        public override bool Before_Ext2Command() {
            if (Ext2ActionType == "CHANGEORDER") {
                Run_Ext2Command();
                return false;
            } else {
                return base.Before_Ext2Command();
            }
        }

        public override bool Before_Ext4Command() {
            if (Ext4ActionType == "CONFIRMPAYMENT") {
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
            if (!ValidateRoutes())
                return false;
            ShowAddionalExpInProgressMsg(true);
            return base.Before_SaveCommand();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            IsAdditionalExpCancel = false;
            //if (!pRtnType.Equals(PopupResultType.Cancel)) {
            if (pRtn != null && pRtn.bData != null && string.Equals(pFunctionCd, "VOUCHERLST") && ((string.IsNullOrEmpty(pRtn.bFunctionCd)) || (!pRtn.bFunctionCd.ToLower().Equals("additionalexpensedtl")))) {
                AddVoucherLstData(pRtn);
                if (VoucherLstData != null && VoucherLstData.Count > 0) {
                    ActionBookingPrivatePlaneResultData.pVoucherResult = VoucherLstData.ToArray();
                }
            }
            //}
            if (pRtnType == PopupResultType.Cancel && string.Equals(pFunctionCd, "ADDITIONALEXPENSEDTL")) {
                IsAdditionalExpCancel = true;
            }
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        public async override void Preload() {
            //Convert GetBookingPrivatePlane_MasterResult to GetBookingPrivatePlaneResult, which come from worklog
            if (ParamIn.bActionType == ActionType.UPDATE && ParamIn.bPageActionType?.Equals("WorkLogLst") == true)
                ParamIn.bData = Utils.CopyTo<object, GetBookingPrivatePlaneResult>(ParamIn.bData);

            //工作日誌、不達標【相關訂務】
            if (ParamIn.bActionType == ActionType.UPDATE && new[] { "TaskSheetDtl", "UnqualifiedDtl" }.Contains(ParamIn.bPageActionType?.ToString())) {
                ParamIn.bData = null;
                var result = await Task.Factory.StartNew(() => this.__repository.GetBookingPrivatePlane(new GetBookingPrivatePlaneRt {
                    pBookingRid = ParamIn.bRowID,
                    pLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                }));
                if (result.msg == "OK") {
                    if (result.wLst?.Any() == true) {
                        ParamIn.bData = result.wLst.FirstOrDefault();
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, result.msg);
                }

                //No Record, close the detail window
                if (ParamIn.bData == null) {
                    base.PopupClose();
                    return;
                }
            }

            LoadDropDown();

            UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
            UcStrCounterAndAccountVM.IsUpdate = false;
            UcStrCounterAndAccountVM.LoadData(false);
            UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

            UcStrCounterAndAccountVM.IsUpdate = false;
            BookingPrivatePlaneResultData = new GetBookingPrivatePlaneLstResult();

            RemoveVoucherLstData = new ObservableCollection<SeteVoucherResult>();
            BookingResultData = new GetBookingResult();
            BookingFlightTypeList = Helper.Utils.GetLookupList(CRMConstant.AirTicketType);
            BookingFlightTypeKey = BookingFlightType.ONEWAY.ToString(); //BookingFlightType.OneWay
            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
                UcStrCounterAndAccountVM.IsUpdate = false;
                UcStrCounterAndAccountVM.LoadData(false);
                UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;
                UCDebitDateVM.wDebitDate = DateTime.Now.Date;
                UCDebitDateVM.wExpenseDateTime = RollsMary.Share.Utils.Now;
                IsEnableDeptArrDateTime = true;
                ServiceLangNameText = "";
                StatusText = GetStatusTextFromCode("P");
            } else {
                UCDebitDateVM.IsEnable = true;
                UcStrCounterAndAccountVM.IsUpdate = false;
            }

            // hide agency list
            CanShowAgencyList = false;
            IsGridEnable = true;
            UCDebitDateVM.wCancelDebitDate = DateTime.Now.Date;

            ActionBookingPrivatePlaneResultData = new ActionBookingPrivatePlaneRt() { bIp = LoginInfo.wCurrentIp };
            ActionBookingPrivatePlaneResultData.pBookingResult = new BookingService.SetBookingResult();
            ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult = new GetBookingPrivatePlaneResult();
            ActionBookingPrivatePlaneResultData.pAdditionalExpenseServiceCounter = new AdditionalExpensesServiceCounterRt() { bIp = LoginInfo.wCurrentIp };

            // Default value set.
            ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wChangeOrderCount = 0;

            ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wConfirmPassengerNo = "0";
            CreatedBy = LoginInfo.wUserId;

            IsVisAddMode = Visibility.Collapsed;
            IsShowCopy = Visibility.Hidden;
            if (ParamIn.bPageActionType != null && ParamIn.bPageActionType.Equals("PrivatePlaneTravelPackage") && ParamIn.bActionType.Equals(ActionType.INSERT)) {
                IsEnable = true;
                IsEnableFlightDetail = true;
                IsReceiptShow = true;
                UcStrCounterAndAccountVM.IsEnable = true;
                UCDebitDateVM.IsEnable = true;
                UCDebitDateVM.wExpenseDateTime = RollsMary.Share.Utils.Now;
                IsEnableTotal = IsEnableCurrency = IsEnableConfirmQty = IsEnableOrderNo = IsEnableRemark = true;
                PaymentMethod = "DA";
                //ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wCurrCode = SysInfo.mServiceCounter.Where(x => x.RowID == LoginInfo.wServiceCounterRid).Select(y => y.wCurrCode).FirstOrDefault();
                //if (ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wCurrCode == null) {
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wCurrCode = "HKD";
                //}

                if (ParamIn != null && ParamIn.bData != null) {
                    ActionBookingTravelPkgResultData = (ParamIn.bData as ActionBookingTravelPackageRt);
                    if (ActionBookingTravelPkgResultData != null) {
                        ActionBookingPrivatePlaneResultData.pBookingResult.wTravePkgRid = ActionBookingTravelPkgResultData.pBookingTravelPackageResult.RowID;
                        await LoadBookingDetailsByTravelPackage(ActionBookingTravelPkgResultData);
                        UcTravelPackageVM.wTravePkgRid = ActionBookingTravelPkgResultData.pBookingTravelPackageResult.RowID.ToString();
                        UcTravelPackageVM.IsUseTravelPackage = true;
                    }
                }
                CreaNewPrivatePlaneRoutes();
                KeepOldBookingObj();
                KeepOldPrivatePlaneBookingValues();
            } else {
                if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                    IsEnable = true;
                    IsEnableFlightDetail = true;
                    IsReceiptShow = true;
                    UcStrCounterAndAccountVM.IsEnable = true;
                    UCDebitDateVM.IsEnable = true;
                    UCDebitDateVM.wExpenseDateTime = RollsMary.Share.Utils.Now;
                    IsEnableTotal = IsEnableCurrency = IsEnableConfirmQty = IsEnableOrderNo = IsEnableRemark = true;
                    PaymentMethod = "DA";
                    //ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wCurrCode = SysInfo.mServiceCounter.Where(x => x.RowID == LoginInfo.wServiceCounterRid).Select(y => y.wCurrCode).FirstOrDefault();
                    //if (ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wCurrCode == null) {
                    ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wCurrCode = "HKD";
                    //}
                    CreaNewPrivatePlaneRoutes();
                    KeepOldBookingObj();
                    KeepOldPrivatePlaneBookingValues();
                } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    //// Plane Booking
                    //暂时隐藏
                    if (LoginInfo.RoleFunctionList.Where(q => q.wFunctionCd == FunctionCd && q.wActionType == "COPY" && q.wActionType != "MENU").Any()) {
                        IsShowCopy = Visibility.Visible;
                    }
                    if ((ParamIn.bMsg == null || ParamIn.bMsg.ToLower() != "voucher") && ParamIn.bData is GetBookingPrivatePlaneLstResult) {
                        BookingPrivatePlaneResultData = (ParamIn.bData as GetBookingPrivatePlaneLstResult);
                        GetDocumentByRefTableRt.pRefRID = BookingPrivatePlaneResultData.wBookingRid;
                        GetDocumentByRefTableRt.pRefTable = "eBooking";
                    } else {
                        GetBookingPrivatePlaneRp _rp = __repository.GetBookingPrivatePlane(new GetBookingPrivatePlaneRt() { pBookingRid = ParamIn.bRowID, pLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                        if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {
                            GetBookingPrivatePlaneLstResult _tmpResult = new GetBookingPrivatePlaneLstResult();
                            RollsMary.Share.Utils.CopyClassProperties(_rp.wLst.FirstOrDefault(), ref _tmpResult);
                            BookingPrivatePlaneResultData = _tmpResult;
                            //BookingPrivatePlaneResultData = _rp.wLst.FirstOrDefault();
                            ParamIn.bData = BookingPrivatePlaneResultData;
                            GetDocumentByRefTableRt.pRefRID = BookingPrivatePlaneResultData.wBookingRid;
                            GetDocumentByRefTableRt.pRefTable = "eBooking";
                        }
                    }
                    #region Booking Related Expenses Transaction
                    UcBookingRelatedExpTranVM.BookingRid = BookingPrivatePlaneResultData.wBookingRid;
                    UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                    UcBookingRelatedExpTranVM.Status = 'A';
                    UcBookingRelatedExpTranVM.LoadData();
                    #endregion Booking Related Expenses Transaction

                    UcCashTransferVM.BookingRid = BookingPrivatePlaneResultData.wBookingRid;
                    await UcCashTransferVM.LoadData();
                    IsChangeOrder = BookingPrivatePlaneResultData.wChangeOrderCount > 0 ? true : false;
                    await LoadBookingPrivatePlaneData();

                    //如果該條record是昨天createb，按金 = 0 ,訂單 = 處理中，按金日期= 昨天的日期，但今天再開的時候，就要自動update至今天的日期
                    if (BookingResultData?.wDepositAmt == 0 && BookingPrivatePlaneResultData?.wBookingStatus == "P") {
                        BookingResultData.wDepositDebitDt = DateTime.Now.Date;
                        UcStrCounterAndAccountVM.wDepositDebitDate = DateTime.Now.Date;
                    }

                } else if (ParamIn.bActionType.Equals(ActionType.COPY)) {
                    IsEnable = true;
                    IsEnableFlightDetail = true;
                    IsReceiptShow = true;
                    UcStrCounterAndAccountVM.IsEnable = true;
                    UCDebitDateVM.IsEnable = true;
                    UCDebitDateVM.wExpenseDateTime = RollsMary.Share.Utils.Now;
                    IsEnableTotal = IsEnableCurrency = IsEnableConfirmQty = IsEnableOrderNo = IsEnableRemark = true;
                    ActionBookingPrivatePlaneRt tempActionBookingPrivatePlaneResultDataCopy = (ParamIn.bData as ActionBookingPrivatePlaneRt);
                    if (tempActionBookingPrivatePlaneResultDataCopy != null) {
                        //Load 场馆及户口
                        await LoadBookingDetailDataCopy(tempActionBookingPrivatePlaneResultDataCopy);
                        //Load 旅游套票
                        UcTravelPackageVM.IsUseTravelPackage = tempActionBookingPrivatePlaneResultDataCopy.pBookingResult.wUseTravelPkg == 'Y' ? true : false;
                        UcTravelPackageVM.wTravePkgRid = tempActionBookingPrivatePlaneResultDataCopy.pBookingResult.wTravePkgRid.ToString();
                        UcTravelPackageVM.wEventCodeRid = tempActionBookingPrivatePlaneResultDataCopy.pBookingResult.wEventCodeRid;
                        if (UcTravelPackageVM.EventCodeLst != null && UcTravelPackageVM.EventCodeLst.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0) {
                            UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.Where(obj => obj.Key == UcTravelPackageVM.wEventCodeRid.ToString()).FirstOrDefault();
                        }
                        //Load 预订资料
                        LoadPrivatePlaneBookingDetailDataCopy(tempActionBookingPrivatePlaneResultDataCopy);
                        //Load 航班资料
                        LoadPrivatePlaneRouteViewModelCopy(tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.RowID);
                    }
                    BookingPrivatePlaneResultData.wBookingStatus = "P";
                    StatusText = GetStatusTextFromCode("P");
                    Quantity = 0;
                    ParamIn.bActionType = ActionType.INSERT;
                }
            }
            // SMS keep status for checking
            __original_Status = ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus;
            if (BookingPrivatePlaneResultData != null) {
                Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
                (string.Equals(BookingPrivatePlaneResultData.wBookingStatus, "P", StringComparison.OrdinalIgnoreCase) ||
                string.Equals(BookingPrivatePlaneResultData.wBookingStatus, "A", StringComparison.OrdinalIgnoreCase) ||
                string.Equals(BookingPrivatePlaneResultData.wBookingStatus, "I", StringComparison.OrdinalIgnoreCase)));
            }

            if (ParamIn != null) {
                this.PageActionType = ParamIn.bActionType;

                if (UcStrCounterAndAccountVM != null)
                    UcStrCounterAndAccountVM.PageActionType = this.PageActionType;
            }
            if (SupplierLst != null && SupplierLst.Count > 0 && SelectedSupplier != null) {
                Supplier = SupplierLst.Where(obj => obj.Key == SelectedSupplier).FirstOrDefault();
            }
            if (ActionBookingPrivatePlaneResultData != null && ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult != null && ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wTravelAgencyRid > 0)
                SelectedTravelSupplier = TravelAgencyLst.Where(obj => obj.Key == ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wTravelAgencyRid.ToString()).FirstOrDefault();
            if (ActionBookingPrivatePlaneResultData != null && ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult != null && ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wHotelRid > 0)
                SelectedHotelSupplier = HotelList.Where(obj => obj.Key == ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wHotelRid.ToString()).FirstOrDefault();
            if (PaymentMethod == "DC" && UcCashTransferVM != null && UcCashTransferVM.CashTransferLst_UserControlData != null && UcCashTransferVM.CashTransferLst_UserControlData.Count > 0)
                IsPaymentMethod_DC = false;
            UcStrCounterAndAccountVM.IsInitState = false;
            base.Preload();
            this.Set_ViewModel();
            __isUpdate = true;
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

        public override void Run_DelCommand() {
            try {
                GetBookingPrivatePlaneResult result = __setBookingPrivatePlaneOldData;
                ActionBookingPrivatePlaneRt _rt = new ActionBookingPrivatePlaneRt();
                ActionBookingPrivatePlaneResultData = new ActionBookingPrivatePlaneRt() { bIp = LoginInfo.wCurrentIp };
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult = new GetBookingPrivatePlaneResult();
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();

                SetPrivatPlaneBookingDetails(result);
                SetBookingPrivatePlaneActivityLogForDelete(result);
                LoadVoucher(result.wBookingRid);
                if (VoucherLstData != null && VoucherLstData.Count > 0) {
                    ActionBookingPrivatePlaneResultData.pVoucherResult = VoucherLstData.ToArray();
                }

                ActionBookingPrivatePlaneResultData.pBookingResult = new SetBookingResult();
                ActionBookingPrivatePlaneResultData.pBookingResult.RowID = result.wBookingRid;
                //ActionBookingPrivatePlaneResultData.pBookingResult.wUpdBy = LoginInfo.wUserRid.GetValueOrDefault();
                ActionBookingPrivatePlaneResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionBookingPrivatePlaneResultData.pBookingResult.wCancelBy = LoginInfo.wUserRid.GetValueOrDefault();

                _rt = ActionBookingPrivatePlaneResultData;
                _rt.bActionType = 'D';
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;

                if (_rt.pBookingPrivatePlaneResult.wStatus == '\0') {
                    _rt.pBookingPrivatePlaneResult.wStatus = 'T';
                }
                ActionBookingPrivatePlaneRp _rp = __repository.ActionBookingPrivatePlane(_rt, result.wBookingRid, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Ferry Ticket Allotment Delete", ex.Message));
            }

            base.Run_DelCommand();
            base.Run_CloseCommand();
        }

        public override void Run_Ext1Command() {
            switch (Ext1ActionType) {
                case "CONFIRMPAYMENT":
                    string tempBookingStatus = ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus;
                    UcStrCounterAndAccountVM.wDepositAmt = 0;
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus = PRIVATE_PLANE_STATUS.COMPLETED;
                    if (!ValidateBooking() || !ValidateRoutes()) {
                        ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus = tempBookingStatus;
                        return;
                    }
                    //如果验证通过 还原成原来的状态 以防影响到下面
                    ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus = tempBookingStatus;
                    if (PrivatePlaneBookingStatus == PRIVATE_PLANE_STATUS.CHANGE_ORDER) {
                        if (MessageBox.Show(Lang.Msg_ChangeOrderAddAdditionExpConf, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                            AdditionalDetailsCmd(true);
                        }
                    }
                    ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus = PrivatePlaneBookingStatus = PRIVATE_PLANE_STATUS.COMPLETED;
                    if (GetPassengerDetailsByBookingIdResult != null) {
                        foreach (var r in GetPassengerDetailsByBookingIdResult.Where(p => p.wPassengerBookingStatus == "P"))
                            r.wPassengerBookingStatus = PRIVATE_PLANE_STATUS.COMPLETED;
                    }
                    StatusText = GetStatusTextFromCode(PrivatePlaneBookingStatus);
                    //LockUnLockFields(PrivatePlaneBookingStatus);
                    UCDebitDateVM.IsOtherReasonVisible = false;
                    UCDebitDateVM.IsCancelVisible = false;
                    SetPassengerDetailsStatus(PrivatePlaneBookingStatus);
                    break;

                case "REFUND":
                    RefundActions();
                    break;
            }
            SetConfirmedNoOfPeople();
        }

        public override void Run_Ext2Command() {
            switch (Ext2ActionType) {
                case "CANCELLED":
                    ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus = PrivatePlaneBookingStatus = PRIVATE_PLANE_STATUS.CANCELLED;
                    UCDebitDateVM.Status = PrivatePlaneBookingStatus;
                    StatusText = GetStatusTextFromCode(PrivatePlaneBookingStatus);
                    UcStrCounterAndAccountVM.wDepositAmt = 0;
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    //LockUnLockFields(PrivatePlaneBookingStatus);
                    UCDebitDateVM.wCancelDate = DateTime.Now.Date;
                    UCDebitDateVM.IsCancelDebitVisible = false;
                    UCDebitDateVM.IsCancelVisible = true;
                    SetConfirmedNoOfPeople();
                    SetPassengerDetailsStatus(PrivatePlaneBookingStatus);
                    break;

                case "CHANGEORDER":
                    IsEnableFlightDetail = true;
                    if (PrivatePlaneBookingStatus != PRIVATE_PLANE_STATUS.CHANGE_ORDER) {
                        ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus = PrivatePlaneBookingStatus = PRIVATE_PLANE_STATUS.CHANGE_ORDER;
                        StatusText = GetStatusTextFromCode(PrivatePlaneBookingStatus);
                        UcStrCounterAndAccountVM.wDepositAmt = 0;
                        UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                        //LockUnLockFields(PrivatePlaneBookingStatus);

                        Set_CommandEnable(CommandLst.Ext4Command, true);
                        Set_CommandEnable(CommandLst.SaveCommand, false);
                        //点击了改票不能再點擊退款
                        if (Ext1ActionType == "REFUND") {
                            Set_CommandEnable(CommandLst.Ext1Command, false);
                        }
                        ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wChangeOrderCount++;
                        if (ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wChangeOrderCount > 0) {
                            IsChangeOrder = true;
                        } else {
                            IsChangeOrder = false;
                        }
                    }
                    break;
                //#needModify#no more use
                case "CHECKOUT":
                    ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus = PrivatePlaneBookingStatus = PRIVATE_PLANE_STATUS.CHANGE_ORDER;
                    StatusText = GetStatusTextFromCode(PrivatePlaneBookingStatus);
                    UcStrCounterAndAccountVM.wDepositAmt = 0;
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    //LockUnLockFields(PrivatePlaneBookingStatus);
                    break;
            }
        }

        public override void Run_Ext3Command() {
            switch (Ext3ActionType) {
                case "UNQUALIFIED":
                    if (this.BookingResultData?.RowID > 0) {
                        var result = new GetUnqualifiedResult {
                            wAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount,
                            wBookingRid = this.BookingResultData.RowID,
                            wBookingType = "eBooking"
                        };
                        ModelBase _param = new ModelBase() { bData = result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.PRIVATEPLANETICKETBOOKINGDTL };
                        CreatePopup(typeof(UnqualifiedDtlView), "", _param, true, ActionType.INSERT, true, false);
                        if (_param.bRefNo == "UNQUILIFED" && _param.bRowID > 0) {
                            ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wUnqualifiedRid = _param.bRowID;
                            Set_CommandEnable(CommandLst.Ext1Command, false);
                            Set_CommandEnable(CommandLst.Ext2Command, false);
                            Set_CommandEnable(CommandLst.Ext3Command, false);

                            ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus = PrivatePlaneBookingStatus = "UQ";
                            UCDebitDateVM.Status = PrivatePlaneBookingStatus;
                            StatusText = GetStatusTextFromCode(PrivatePlaneBookingStatus);
                            UcStrCounterAndAccountVM.wDepositAmt = 0;
                            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                            //LockUnLockFields(PrivatePlaneBookingStatus);
                            UCDebitDateVM.IsOtherReasonVisible = false;
                            UCDebitDateVM.IsCancelVisible = false;
                            SetConfirmedNoOfPeople();
                        }
                    }
                    break;
                //#needModify#no more use
                case "COLLECTEDKEY":
                    ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus = PrivatePlaneBookingStatus = "C";
                    StatusText = GetStatusTextFromCode(PrivatePlaneBookingStatus);
                    UcStrCounterAndAccountVM.wDepositAmt = 0;
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    //LockUnLockFields(PrivatePlaneBookingStatus);
                    break;
            }
        }

        public override void Run_Ext4Command() {
            switch (Ext4ActionType) {
                //#needModify#no more use
                case "CLIENTCLTKEY":
                    ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus = PrivatePlaneBookingStatus = PRIVATE_PLANE_STATUS.COMPLETED;
                    UcStrCounterAndAccountVM.wDepositAmt = 0;
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    break;

                case "CONFIRMPAYMENT":
                    if (PrivatePlaneBookingStatus == PRIVATE_PLANE_STATUS.CHANGE_ORDER) {
                        if (MessageBox.Show(Lang.msg_ConfirmChange, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                            if (MessageBox.Show(Lang.Msg_ChangeOrderAddAdditionExpConf, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                                AdditionalDetailsCmd(true);
                            }
                            Set_CommandEnable(CommandLst.SaveCommand, true);
                            ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus = PrivatePlaneBookingStatus = PRIVATE_PLANE_STATUS.COMPLETED;
                            StatusText = GetStatusTextFromCode(PrivatePlaneBookingStatus);
                            UcStrCounterAndAccountVM.wDepositAmt = 0;
                            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                            //LockUnLockFields(PrivatePlaneBookingStatus);
                        }
                    }
                    break;
            }
        }

        public override async void Run_SaveCommand() {
            SetPassengerData();
            SetPassengerDefauldValues();
            SetBookingPrivatePlaneDatailObject();
            SetBookingDetailObject();
            SetAdditionalExpenseServiceCounter();
            await SaveBookingResults();
            base.Run_SaveCommand();
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.PRIVATEPLANETICKETBOOKINGDTL;
            ModuleTitle = "PRIVATEPLANETICKETBOOKINGDTL";
            TitleName = Lang.typePRIVATEPLANETICKETBOOKINGLST_Core;

            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);

            LabelExt1 = LabelExt2 = LabelExt3 = LabelExt4 = LabelExt5 = string.Empty;
            if (!string.IsNullOrEmpty(PrivatePlaneBookingStatus)) {
                switch (PrivatePlaneBookingStatus) {
                    case PRIVATE_PLANE_STATUS.IN_PROGRESS:
                        var uriSourceCP = new Uri(@"/RollsMary.Share;Component/Resources/images/payment_confirmation.png", UriKind.Relative);
                        ImageSourceExt1 = new System.Windows.Media.Imaging.BitmapImage(uriSourceCP);
                        LabelExt1 = Lang.Action_ConfirmPayment;
                        Ext1ActionType = "CONFIRMPAYMENT";
                        Set_CommandVisibilty(CommandLst.Ext1Command);

                        var uriSourceCL = new Uri(@"/RollsMary.Share;Component/Resources/images/cancel_booking.png", UriKind.Relative);
                        ImageSourceExt2 = new System.Windows.Media.Imaging.BitmapImage(uriSourceCL);
                        LabelExt2 = Lang.Action_CancelBooking;
                        Ext2ActionType = "CANCELLED";
                        Set_CommandVisibilty(CommandLst.Ext2Command);

                        var uriSourceUQ = new Uri(@"/RollsMary.Share;Component/Resources/images/Unqualified.png", UriKind.Relative);
                        ImageSourceExt3 = new System.Windows.Media.Imaging.BitmapImage(uriSourceUQ);
                        LabelExt3 = Lang.Action_Unqualified;
                        Ext3ActionType = "UNQUALIFIED";
                        Set_CommandVisibilty(CommandLst.Ext3Command);

                        break;

                    case PRIVATE_PLANE_STATUS.COMPLETED:
                        var uriSourceRF = new Uri(@"/RollsMary.Share;Component/Resources/images/refund.png", UriKind.Relative);
                        ImageSourceExt1 = new System.Windows.Media.Imaging.BitmapImage(uriSourceRF);
                        LabelExt1 = Lang.Action_Refund;
                        Ext1ActionType = "REFUND";
                        Set_CommandVisibilty(CommandLst.Ext1Command);

                        var uriSourceCCDKEY = new Uri(@"/RollsMary.Share;Component/Resources/images/Check-In Date.png", UriKind.Relative);
                        ImageSourceExt2 = new System.Windows.Media.Imaging.BitmapImage(uriSourceCCDKEY);
                        LabelExt2 = Lang.Action_ChangeOrder;
                        Ext2ActionType = "CHANGEORDER";
                        Set_CommandVisibilty(CommandLst.Ext2Command);

                        var uriSourceCP1 = new Uri(@"/RollsMary.Share;Component/Resources/images/payment_confirmation.png", UriKind.Relative);
                        ImageSourceExt4 = new System.Windows.Media.Imaging.BitmapImage(uriSourceCP1);
                        LabelExt4 = Lang.Action_Complete;
                        Ext4ActionType = "CONFIRMPAYMENT";
                        Set_CommandVisibilty(CommandLst.Ext4Command);

                        break;

                    case PRIVATE_PLANE_STATUS.CANCELLED:
                        break;

                    case PRIVATE_PLANE_STATUS.CHANGE_ORDER:
                        var uriSourceCP2 = new Uri(@"/RollsMary.Share;Component/Resources/images/payment_confirmation.png", UriKind.Relative);
                        ImageSourceExt4 = new System.Windows.Media.Imaging.BitmapImage(uriSourceCP2);
                        LabelExt4 = Lang.Action_Complete;
                        Ext4ActionType = "CONFIRMPAYMENT";
                        Set_CommandVisibilty(CommandLst.Ext4Command);
                        break;
                }
            }
            if (ActionBookingPrivatePlaneResultData != null && ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult != null) {
                StatusUpdate(PrivatePlaneBookingStatus);
                LockUnLockFields(PrivatePlaneBookingStatus);
                if (PrivatePlaneBookingStatus != null && (PrivatePlaneBookingStatus.ToUpper() == "REFUNDED" || PrivatePlaneBookingStatus.ToUpper() == "RF")) {
                    UCDebitDateVM.IsEnableCancelDebitDate = false;
                }
            }
            base.Set_ViewModel();
            if (BookingPrivatePlaneResultData != null) {
                Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
                (string.Equals(BookingPrivatePlaneResultData.wBookingStatus, "P", StringComparison.OrdinalIgnoreCase) ||
                string.Equals(BookingPrivatePlaneResultData.wBookingStatus, "A", StringComparison.OrdinalIgnoreCase) ||
                string.Equals(BookingPrivatePlaneResultData.wBookingStatus, "I", StringComparison.OrdinalIgnoreCase)));
            }
            if (PrivatePlaneBookingStatus == "C") {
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
                    if (PrivatePlaneBookingStatus == null || PrivatePlaneBookingStatus == "P") {
                        if (__ucTravelPackageVM.IsUseTravelPackage) {
                            PaymentMethod = "TP";
                            ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wExpAmt = 0;
                        } else {
                            PaymentMethod = "DA";
                        }
                    }
                    break;
            }

            RaisePropertyChanged("UcTravelPackageViewModel" + "_" + e.PropertyName);
        }

        private void _UcStrAdditionExpensesVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("ucAdditionalExpensesLstViewModel" + "_" + e.PropertyName);
        }

        private void _UcDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDateViewModel" + "_" + e.PropertyName);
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
        private async Task<bool> SaveBookingResults() {
            try {
                IsBusy = true;
                ActionBookingPrivatePlaneRt _rt = new ActionBookingPrivatePlaneRt();
                if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    if (RemoveVoucherLstData != null && RemoveVoucherLstData.Count > 0) {
                        foreach (var _rec in RemoveVoucherLstData) {
                            VoucherLstData.Add(_rec);
                        }
                    }
                    if (ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus.Equals("CL") || ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus
                        .Equals("RF") || ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus.Equals("UQ")) {
                        if (VoucherLstData != null && VoucherLstData.Count > 0) {
                            VoucherLstData.Select(c => { c.wStatus = "T"; return c; }).ToList();
                        }
                        if (ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult != null && ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult.Count() > 0) {
                            foreach (SetPassengerDetailsResult _rec in ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult) {
                                if (_rec.wStatus == "A") {
                                    _rec.wPassengerBookingStatus = "CL";
                                }
                            }
                        }
                    }
                    if (VoucherLstData != null && VoucherLstData.Count > 0) {
                        ActionBookingPrivatePlaneResultData.pVoucherResult = VoucherLstData.ToArray();
                    }

                    ActionBookingPrivatePlaneResultData.pAdditionalExpenseServiceCounter = null;
                }

                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wIsUseBlackCard = ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wIsUseBlackCard == 'Y' ? 'Y' : 'N';

                SetConfirmedNoOfPeople();
                //获取扣数场馆货币
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wCurrCode = this.GetDebitCounterCurrrCode(ActionBookingPrivatePlaneResultData.pBookingResult.wDebitCounterRid);
                _rt = ActionBookingPrivatePlaneResultData;
                _rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;

                if (_rt.pBookingPrivatePlaneResult.wStatus == '\0') {
                    _rt.pBookingPrivatePlaneResult.wStatus = 'A';
                }
                SetDefualtValue(_rt);

                //如果是更新操作，在客户资料不为空时没有旅游证件为空会出现Travel Doc Error
                //获取客户使用的旅游证件
                var travelDoc = new List<SetPassengerTravelDocResult>();
                //修改过客户资料的旅游证件（可能会修改过旅游证件）
                if (_rt.pSetPassengerTravelDocResult?.Any() == true)
                    travelDoc.AddRange(_rt.pSetPassengerTravelDocResult);
                //未修改过的旅游证件
                if (this.GetPassengerDetailsByBookingIdResult?.Any() == true) {
                    travelDoc.AddRange(this.GetPassengerDetailsByBookingIdResult.Where(item => !travelDoc.Any(doc => doc.wSeqNo == item.wPassengerSeqNo)).Select(item => new SetPassengerTravelDocResult {
                        wPassengerDetailsRid = item.RowID,
                        wPersonTravelDocRid = item.wPersonTravelDocRid,
                        wSeqNo = item.wPassengerSeqNo.Value,
                        wUpdBy = item.wUpdBy.ToString(),
                        wUpdDt = item.wUpdDt
                    }).ToArray());
                }
                //设置更新旅游证件参数
                _rt.pSetPassengerTravelDocResult = travelDoc.Count == 0 ? null : travelDoc.ToArray();

                //根据大单改变小单的状态，否则会出现大、小单状态不一致的情况
                //e.g. 新建一张单，保存完成后（此时没有客户）， 完成 --> 不保存 --> 添加客户 --> 保存（大单完成，小单处理中）
                if (_rt.pBookingPrivatePlaneResult.wBookingStatus != "P" && _rt.pSetPassengerDetailsResult?.Length > 0) {
                    foreach (var item in _rt.pSetPassengerDetailsResult.Where(item => item.wStatus == "A")) {
                        switch (_rt.pBookingPrivatePlaneResult.wBookingStatus) {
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
                if (_rt.pSetPrivatePlaneRouteDtlResult != null) {
                    foreach (var item in _rt.pSetPrivatePlaneRouteDtlResult) {
                        item.DepartureDateTime = item.wTakeOffDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);//DepartureDateTime
                        item.ArrivalDateTime = item.wArrivalDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);//DepartureDateTime
                    }
                }

                ActionBookingPrivatePlaneRp _rp = await Task.Factory.StartNew(() => __repository.ActionBookingPrivatePlane(_rt, ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingRid, ParamIn.bActionType));
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgBookingDetailsCaption, ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    IsInitState = true;
                    RemoveVoucherLstData = new ObservableCollection<BookingService.SeteVoucherResult>();
                    ShowMessage(DialogType.Information, Lang.booking_Show_Save_Success);
                    IsVisAddMode = Visibility.Visible;
                    TaskSheetLstRt.pRelatedRid = (long)_rp.pBookingRid;
                    TaskSheetLstRt.pRelatedType = "eBooking";
                    GetDocumentByRefTableRt.pRefRID = (long)_rp.pBookingRid;
                    GetDocumentByRefTableRt.pRefTable = "eBooking";
                    #region Booking Related Expenses Transaction
                    UcBookingRelatedExpTranVM.BookingRid = (long)_rp.pBookingRid;
                    UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                    UcBookingRelatedExpTranVM.Status = 'A';
                    UcBookingRelatedExpTranVM.LoadData();
                    #endregion Booking Related Expenses Transaction
                    UcCashTransferVM.BookingRid = (long)_rp.pBookingRid;
                    await UcCashTransferVM.LoadData();
                    BookingPrivatePlaneResultData.wBookingRid = (long)_rp.pBookingRid;
                    BookingPrivatePlaneResultData.RowID = _rp.pBookingPrivatePlaneRid.GetValueOrDefault();
                    BookingPrivatePlaneResultData.wBookingStatus = PrivatePlaneBookingStatus;
                    LockUnLockFields(PrivatePlaneBookingStatus);

                    if (ActionBookingPrivatePlaneResultData.pBookingResult != null)
                        ActionBookingPrivatePlaneResultData.pBookingResult.RowID = _rp.pBookingRid.GetValueOrDefault();

                    if (ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult != null) {
                        ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.RowID = _rp.pBookingPrivatePlaneRid.GetValueOrDefault();
                        ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingRid = _rp.pBookingRid.GetValueOrDefault();
                        LockUnLockFields(ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus);
                        OldStatus = ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus;
                    }

                    List<Task> _taskList = new List<Task>();
                    _taskList.Add(Task.Factory.StartNew(() => LoadAdditionalExpenseDetails(ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingRid)));
                    _taskList.Add(Task.Factory.StartNew(() => LoadVoucher(ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingRid)));
                    _taskList.Add(Task.Factory.StartNew(() => LoadPersonDetails(_rp.pBookingRid.GetValueOrDefault())));
                    _taskList.Add(Task.Factory.StartNew(() => LoadPrivatePlaneRouteViewModel(BookingPrivatePlaneResultData.RowID)));
                    Task.WaitAll(_taskList.ToArray());
                    IsInitState = true;
                    if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                        StatusText = GetStatusTextFromCode(PrivatePlaneBookingStatus);
                        ParamIn.bActionType = ActionType.UPDATE;
                        GetBookingRp _rp1 = await Task.Factory.StartNew(() => __repository.GetBooking(new GetBookingRt() { pBookingId = ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingRid, bIp = LoginInfo.wCurrentIp }));
                        if (_rp1.msg.Equals("OK") && _rp1.wRecordCount > 0) {
                            BookingResultData = _rp1.wLst.FirstOrDefault();
                            BookingNumberTitle = BookingResultData.wRefNo;
                            await LoadBookingDetailData();
                            PaymentMethod = ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wPaymentMethod;
                        }
                    } else {
                        GetBookingRp _rp1 = await Task.Factory.StartNew(() => __repository.GetBooking(new GetBookingRt() { pBookingId = ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingRid, bIp = LoginInfo.wCurrentIp }));
                        if (_rp1.msg.Equals("OK") && _rp1.wRecordCount > 0) {
                            BookingResultData = _rp1.wLst.FirstOrDefault();
                            BookingNumberTitle = BookingResultData.wRefNo;
                            await LoadBookingDetailData();
                            PaymentMethod = ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wPaymentMethod;
                        }
                    }

                    KeepOldPrivatePlaneBookingValues();
                    Set_ViewModel();

                    // Send SMS
                    if (ParamIn.bActionType == ActionType.UPDATE &&
                        (ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult != null
                         // &&
                         // 2017-08-07 唔需要Check 有冇乘客 照出Empty String
                         //ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult.Count() > 0
                         ) &&
                         ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus != __original_Status &&
                         (ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus == "C" ||
                         ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus == "RF" ||
                         ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus == "CO")
                         ) {
                        string _smsTemplateType = "";
                        if (ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus == "C")
                            _smsTemplateType = SMSTemplateType.SMS_CRM_PRIVATEPLANEBOOKING;
                        else if (ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus == "RF") {
                            _smsTemplateType = SMSTemplateType.SMS_CRM_PRIVATEPLANEBOOKING_CANCEL;
                        } else if (ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus == "CO") {
                            _smsTemplateType = SMSTemplateType.SMS_CRM_PRIVATEPLANEBOOKING_UPDATE;
                        }

                        try {
                            CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                                bPageActionType = _smsTemplateType,
                                bRowID = (long)_rp.pBookingRid,
                                bRefNo = "SMS_CRM_PRIVATEPLANEBOOKING",
                                bGuid = __nonceGuid
                            }, true);
                        } catch (Exception ex) {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), ex.Message));
                        }
                        //Run_CloseCommand();   //关闭SMS窗口的时候不需要关闭大单
                    }
                    IsInitState = false;
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgBookingDetailsCaption, ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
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
            if (__setBookingPrivatePlaneOldData.wPaymentMethod == PaymentMethod &&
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
                if (UcCashTransferVM != null && UcCashTransferVM.CashTransferLst_UserControlData != null && UcCashTransferVM.CashTransferLst_UserControlData.Count() > 0) {
                    ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wReceiptNo = string.Join(",", UcCashTransferVM.CashTransferLst_UserControlData.Select(obj => obj.wRefNo));
                    IsPaymentMethod_DC = false;
                }

            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveHeliBookingFirst);
            }
        }

        private void AddFlightDetails() {
            PrivatePlaneRouteModel _model = new PrivatePlaneRouteModel();
            _model.PrivatePlaneRoute = new GetPrivatePlaneRouteDtlLstResult();
            _model.PrivatePlaneRoute.wLine = PrivatePlaneRouteList.Count + 1;
            _model.PrivatePlaneRoute.wIsReturn = 'N';
            _model.PrivatePlaneRoute.wStatus = 'A';
            _model.IsEnableReturnBtn = PrivatePlaneRouteList.Count > 1;
            _model.IsVisibleDeleteBtn = PrivatePlaneRouteList.Count > 1;
            PrivatePlaneRouteList.Add(_model);
        }

        private void AdditionalDetailsCmd(bool pisChangeOrder = false) {
            if (BookingPrivatePlaneResultData.RowID <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_SaveBookingDetailsFirst, string.Concat(Lang.wBookingPrivatePlane)));
            } else {
                AdditionalExpensesDetails _additionalExpensesDetails = new AdditionalExpensesDetails();

                if (pisChangeOrder) {
                    _additionalExpensesDetails.wExpenseSubtype = 10000000010012;
                }
                _additionalExpensesDetails.pAdditionalExpensesServiceCounter = Utils.SetAdditionalExpensesServiceCounter(UcStrCounterAndAccountVM, UCDebitDateVM, UcTravelPackageVM.wEventCodeRid);
                ModelBase _param = new ModelBase() { bData = _additionalExpensesDetails, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bMsg = "Private Plane";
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

        private void AdditionalExpensesDetailsout() {
            // PrivatePlaneAdditionalExpensesDtlView expe = new AdditionalExpensesResult();
            //expe.SetAdditionalExpenses = (ParamOut.bData as GetAdditionalExpensesByBookingIdResult).wOrderNo;
            // ActionBookingPrivatePlaneResultData.pAdditionalExpenses = (ParamOut.bData as GetAdditionalExpensesByBookingIdResult);
        }

        private void AddPassengerInfo() {
            if (BookingResultData.RowID > 0 && ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingRid > 0) {
                if (!ValidateBooking()) {
                    return;
                }
                if (GetPassengerDetailsByBookingIdResult == null)
                    GetPassengerDetailsByBookingIdResult = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>();
                UcPassengerInfoModel _passModel = new UcPassengerInfoModel();
                SetBookingDetailObject();
                SetAdditionalExpenseServiceCounter();
                SetBookingPrivatePlaneDatailObject();
                _passModel.ReqAgentCodeIn = Convert.ToInt64(ActionBookingPrivatePlaneResultData.pBookingResult.wReqAgentCodeIn);
                _passModel.ReqAgentCode = UcStrCounterAndAccountVM.wAccountRequested;
                ModelBase _param = new ModelBase() { bData = new UcPassengerInfoModel(), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "AddPassengerInfoPageGridDetails";
                _param.bData = CreatePassengerInfoDetails(null, true);
                _param.bMsg = BookingType.PRIVATEPLANE.ToString();
                CreatePopup(typeof(UcPassengerInfoView), "", _param, true, ActionType.INSERT, true, false);
                if (_param.bPageActionType.Equals("AddPassengerInfoPageGridDetails") && _param.bData != null) {
                    BindPassengerDetails(_param);
                }
            } else {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_SaveBookingDetailsFirst, string.Concat(Lang.wBookingPrivatePlane)));
            }
        }

        private void AddVoucher() {
            if (BookingResultData.RowID > 0 && ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingRid > 0) {
                if (!ValidateBooking()) {
                    return;
                }
                ModelBase _param = new ModelBase() { bData = Utils.GeTempUsedVoucherNo(VoucherLstData, ucAdditionalExpensesLstVM), bFunctionCd = ViewModelCode.VOUCHERLST };
                CreatePopup(typeof(eVoucherLstView), "", _param, true);
            } else {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_SaveBookingDetailsFirst, string.Concat(Lang.wBookingPrivatePlane)));
            }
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
                    rt.wTicketType = "PLANE";
                    rt.wSeqNo = 1;
                    rt.wStatus = "I";
                    rt.wCrtDt = RollsMary.Share.Utils.Now;
                    rt.wCrtBy = base.UpdateUserRid ?? 0;
                    //rt.wUpdBy = (long)LoginInfo.wUserRid;
                    rt.wUpdBy = base.UpdateUserRid ?? 0;
                    rt.wUpdDt = RollsMary.Share.Utils.Now;

                    if (ActionBookingPrivatePlaneResultData != null && ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult != null && ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingRid > 0) {
                        rt.wBookingRid = ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingRid;
                    }

                    var q = VoucherLstData.ToList().IndexOf(VoucherLstData.Where(obj => obj.wVoucherRid == item.RowID).FirstOrDefault());
                    if (q > -1) {
                    } else
                        VoucherLstData.Add(rt);
                }
            }
        }

        private void BindPassengerDetails(ModelBase pRtn) {
            List<SetPassengerDetailsResult> result = new List<SetPassengerDetailsResult>();

            if (ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult != null && ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult.Length > 0)
                result = ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult.ToList();
            if (pRtn != null && pRtn.bData != null) {
                UcPassengerInfoModelData = pRtn.bData as UcPassengerInfoModel;

                if (UcPassengerInfoModelData != null) {
                    SetPassengerDetailsResult _setPassengerDetailsResult = new SetPassengerDetailsResult();
                    _setPassengerDetailsResult.RowID = UcPassengerInfoModelData.GetPassengerDetailsResult.RowID == -1 ? 0 : UcPassengerInfoModelData.GetPassengerDetailsResult.RowID;
                    if (UcPassengerInfoModelData.GetPassengerDetailsResult.RowID > 0) {
                        GetPassengerDetailsByBookingId_BookingResult _item = GetPassengerDetailsByBookingIdResult.FirstOrDefault(r => r.RowID == UcPassengerInfoModelData.GetPassengerDetailsResult.RowID);
                        if (_item != null) {
                            GetPassengerDetailsByBookingIdResult.Remove(_item);
                        }
                        result.Remove(result.FirstOrDefault(r => r.RowID == UcPassengerInfoModelData.GetPassengerDetailsResult.RowID));
                    } else if (result.Count > 0) {
                        GetPassengerDetailsByBookingId_BookingResult _item = GetPassengerDetailsByBookingIdResult.FirstOrDefault(r => r.wPassengerSeqNo == UcPassengerInfoModelData.GetPassengerDetailsResult.wPassengerSeqNo);
                        if (_item != null) {
                            GetPassengerDetailsByBookingIdResult.Remove(_item);
                            result.Remove(result.FirstOrDefault(r => r.wPassengerSeqNo == UcPassengerInfoModelData.GetPassengerDetailsResult.wPassengerSeqNo));
                        }
                    }
                    //大单是完成状态时 小单新增时 也应该是完成状态
                    if (!string.IsNullOrEmpty(PrivatePlaneBookingStatus) && PrivatePlaneBookingStatus == "C")
                        UcPassengerInfoModelData.GetPassengerDetailsResult.wPassengerBookingStatus = "C";

                    _setPassengerDetailsResult.wBookingRid = UcPassengerInfoModelData.GetPassengerDetailsResult.wBookingRid;
                    _setPassengerDetailsResult.wCheckInServiceBookingRid = UcPassengerInfoModelData.GetPassengerDetailsResult.wCheckInServiceBookingRid;
                    _setPassengerDetailsResult.wPrivatePlaneBookingId = UcPassengerInfoModelData.GetPassengerDetailsResult.wPrivatePlaneBookingId;
                    _setPassengerDetailsResult.wClientBookingId = UcPassengerInfoModelData.GetPassengerDetailsResult.wClientBookingId;
                    _setPassengerDetailsResult.wRequesterAcc = UcPassengerInfoModelData.GetPassengerDetailsResult.wRequesterAcc;
                    _setPassengerDetailsResult.wPersonRid = UcPassengerInfoModelData.GetPassengerDetailsResult.wPersonRid;
                    _setPassengerDetailsResult.wPersonTravelDocRid = UcPassengerInfoModelData.GetPassengerDetailsResult.wPersonTravelDocRid;
                    _setPassengerDetailsResult.wRemark = UcPassengerInfoModelData.GetPassengerDetailsResult.wRemark;
                    _setPassengerDetailsResult.wStatus = UcPassengerInfoModelData.GetPassengerDetailsResult.wStatus;
                    _setPassengerDetailsResult.wCrtBy = UcPassengerInfoModelData.GetPassengerDetailsResult.wCrtBy;
                    _setPassengerDetailsResult.wCrtDt = UcPassengerInfoModelData.GetPassengerDetailsResult.wCrtDt;
                    _setPassengerDetailsResult.wUpdDt = UcPassengerInfoModelData.GetPassengerDetailsResult.wUpdDt;
                    _setPassengerDetailsResult.wUpdBy = UcPassengerInfoModelData.GetPassengerDetailsResult.wUpdBy;
                    _setPassengerDetailsResult.wType = UcPassengerInfoModelData.GetPassengerDetailsResult.wType;
                    _setPassengerDetailsResult.wOtherReason = UcPassengerInfoModelData.GetPassengerDetailsResult.wOtherReason == null ? string.Empty : UcPassengerInfoModelData.GetPassengerDetailsResult.wOtherReason;
                    _setPassengerDetailsResult.wIsValidDateLessThanSixMnth = 'N';
                    _setPassengerDetailsResult.wIsWaiting = 'N';
                    _setPassengerDetailsResult.wRefRid = UcPassengerInfoModelData.GetPassengerDetailsResult.wRefRid;
                    _setPassengerDetailsResult.wPassengerSeqNo = UcPassengerInfoModelData.GetPassengerDetailsResult.wPassengerSeqNo;
                    _setPassengerDetailsResult.wPassengerBookingStatus = UcPassengerInfoModelData.GetPassengerDetailsResult.wPassengerBookingStatus;

                    if (UcPassengerInfoModelData.SetPassengerTravelDocResult != null && UcPassengerInfoModelData.SetPassengerTravelDocResult.Count > 0) {
                        List<SetPassengerTravelDocResult> _passengerTravelDocLst = new List<SetPassengerTravelDocResult>();
                        if (ActionBookingPrivatePlaneResultData.pSetPassengerTravelDocResult != null && ActionBookingPrivatePlaneResultData.pSetPassengerTravelDocResult.Length > 0) {
                            _passengerTravelDocLst = ActionBookingPrivatePlaneResultData.pSetPassengerTravelDocResult.ToList();
                            SetPassengerTravelDocResult _item = _passengerTravelDocLst.FirstOrDefault(p => p.wSeqNo == UcPassengerInfoModelData.SetPassengerTravelDocResult[0].wSeqNo);
                            if (_item != null) {
                                _passengerTravelDocLst.Remove(_item);
                            }
                        }
                        _passengerTravelDocLst.Add(UcPassengerInfoModelData.SetPassengerTravelDocResult[0]);
                        ActionBookingPrivatePlaneResultData.pSetPassengerTravelDocResult = _passengerTravelDocLst.ToArray();
                    }
                    if (UcPassengerInfoModelData != null && UcPassengerInfoModelData.GetPassengerDetailsResult != null) {
                        if (GetPassengerDetailsByBookingIdResult == null)
                            GetPassengerDetailsByBookingIdResult = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>();
                        GetPassengerDetailsByBookingIdResult.Add(UcPassengerInfoModelData.GetPassengerDetailsResult);
                    }
                    result.Add(_setPassengerDetailsResult);
                    ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult = result.ToArray();
                    UpdateBookingByPassengerActions();
                }

                SetConfirmedNoOfPeople();
            }
        }

        private bool CompareBookingChanges() {
            long _travelPckRid = (string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) || !UcTravelPackageVM.IsUseTravelPackage) ? -1 : Convert.ToInt64(UcTravelPackageVM.wTravePkgRid);
            if (__setBookingResultOldData != null) {
                if (__setBookingResultOldData.wTravePkgRid != _travelPckRid)
                    return true;
                else if (!string.IsNullOrWhiteSpace(__setBookingResultOldData.wCancelReasonCd) && !string.IsNullOrWhiteSpace(UCDebitDateVM.wCancelReason) && __setBookingResultOldData.wCancelReasonCd != UCDebitDateVM.wCancelReason)
                    return true;
                else if (!string.IsNullOrWhiteSpace(UCDebitDateVM.wOtherReason) && string.IsNullOrWhiteSpace(__setBookingResultOldData.wOtherReason) && __setBookingResultOldData.wOtherReason != UCDebitDateVM.wOtherReason)
                    return true;
            } else {
                if (_travelPckRid > 0)
                    return false;
            }

            return false;
        }

        private bool ComparePrivatePlaneRouteLstChanges() {
            if (PrivatePlaneRouteList == null && __oldPrivatePlaneRouteList != null && __oldPrivatePlaneRouteList.Count > 0)
                return true;
            if (__oldPrivatePlaneRouteList == null && PrivatePlaneRouteList != null && PrivatePlaneRouteList.Count > 0)
                return true;
            if (PrivatePlaneRouteList != null && __oldPrivatePlaneRouteList != null) {
                if (PrivatePlaneRouteList.Count != __oldPrivatePlaneRouteList.Count) {
                    return true;
                } else {
                    for (int i = 0; i < __oldPrivatePlaneRouteList.Count(); i++) {
                        if (__oldPrivatePlaneRouteList[i].DepartureAirport != PrivatePlaneRouteList[i].DepartureAirport ||
                            __oldPrivatePlaneRouteList[i].DepartureDateTime != PrivatePlaneRouteList[i].DepartureDateTime ||
                            __oldPrivatePlaneRouteList[i].ArrivalAirport != PrivatePlaneRouteList[i].ArrivalAirport ||
                            __oldPrivatePlaneRouteList[i].ArrivalDateTime != PrivatePlaneRouteList[i].ArrivalDateTime ||
                            __oldPrivatePlaneRouteList[i].PrivatePlaneRoute.wIsReturn != PrivatePlaneRouteList[i].PrivatePlaneRoute.wIsReturn)
                            return true;
                    }
                }
            }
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

        private bool ComparePrivatePlaneBookingChanges() {
            ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wTravelAgencyRid = ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wTravelAgencyRid.GetValueOrDefault() < 1 ? -1 : ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wTravelAgencyRid;
            if (__setBookingPrivatePlaneOldData != null) {
                if (__setBookingPrivatePlaneOldData.wBookingNo != ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingNo)
                    return true;
                else if (__setBookingPrivatePlaneOldData.wPlaneModel != ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wPlaneModel)
                    return true;
                else if (__setBookingPrivatePlaneOldData.wOrderNo != ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wOrderNo)
                    return true;
                else if (__setBookingPrivatePlaneOldData.wIsSmoking != ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wIsSmoking)
                    return true;
                else if (__setBookingPrivatePlaneOldData.wTotalAmt != TotalAmount)
                    return true;
                else if (__setBookingPrivatePlaneOldData.wServiceLang != ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wServiceLang)
                    return true;
                else if (__setBookingPrivatePlaneOldData.wExpAmt != ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wExpAmt)
                    return true;
                else if (__setBookingPrivatePlaneOldData.wRemark != ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wRemark)
                    return true;
                else if (__setBookingPrivatePlaneOldData.wSupplier != SelectedSupplier)
                    return true;
                else if (__setBookingPrivatePlaneOldData.wHotelRid != ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wHotelRid)
                    return true;
                else if (__setBookingPrivatePlaneOldData.wTravelAgencyRid != ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wTravelAgencyRid)
                    return true;
                else if (__setBookingPrivatePlaneOldData.wHasWifi != ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wHasWifi)
                    return true;
                else if (__setBookingPrivatePlaneOldData.wNoOfServiceStaff != ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wNoOfServiceStaff)
                    return true;
                else if (__setBookingPrivatePlaneOldData.wPaymentMethod != PaymentMethod)
                    return true;
                else if (__setBookingPrivatePlaneOldData.wReceiptNo != ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wReceiptNo)
                    return true;
                else if (__setBookingPrivatePlaneOldData.wCurrCode != ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wCurrCode)
                    return true;
                else if (__setBookingPrivatePlaneOldData.wConfirmPassengerNo != ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wConfirmPassengerNo)
                    return true;
                else if (__setBookingPrivatePlaneOldData.wBookingStatus != ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus)
                    return true;
                else if (__setBookingResultOldData.wCancelReasonCd != UCDebitDateVM.wCancelReason)
                    return true;
                else if (__setBookingResultOldData.wOtherReason != UCDebitDateVM.wOtherReason)
                    return true;
            }
            return false;
        }

        private void CopyOrderData(Object pRecord) {
            if (BookingResultData.RowID > 0 && ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingRid > 0) {
            } else {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_SaveBookingDetailsFirst, string.Concat(Lang.wBookingPrivatePlane)));
                return;
            }
            SetBookingPrivatePlaneDatailObject();
            SetBookingDetailObject();
            ActionBookingPrivatePlaneResultDataCopy = ActionBookingPrivatePlaneResultData;
            base.Run_CloseCommand();
            ModelBase _param = new ModelBase() { bData = ActionBookingPrivatePlaneResultDataCopy, bActionType = ActionType.COPY, bFunctionCd = ViewModelCode.PRIVATEPLANETICKETBOOKINGLST, bRowID = ParamIn.bRowID };
            CreatePopup(typeof(BookingPrivatePlaneDtlView), string.Empty, _param, true, _param.bActionType);
        }

        private void CreaNewPrivatePlaneRoutes() {
            List<PrivatePlaneRouteModel> _privatePlaneRouteList = new List<PrivatePlaneRouteModel>();
            PrivatePlaneRouteModel _routeModel = new PrivatePlaneRouteModel();
            _routeModel.PrivatePlaneRoute = new GetPrivatePlaneRouteDtlLstResult();
            _routeModel.PrivatePlaneRoute.wLine = 1;
            _routeModel.ArrivalAirport = new Option();
            _routeModel.DepartureAirport = new Option();
            _routeModel.City = new Option();
            _routeModel.PrivatePlaneRoute.wIsReturn = 'N';
            _routeModel.DepartureDateTime = RollsMary.Share.Utils.Now;
            _routeModel.ArrivalDateTime = RollsMary.Share.Utils.Now;
            _privatePlaneRouteList.Add(_routeModel);
            PrivatePlaneRouteList = new ObservableCollection<PrivatePlaneRouteModel>(_privatePlaneRouteList);
        }

        private void CreaNewPrivatePlaneRoutesCopy(List<GetPrivatePlaneRouteDtlLstResult> _list) {
            List<PrivatePlaneRouteModel> _privatePlaneRouteList = new List<PrivatePlaneRouteModel>();
            int wLineCount = 1;
            foreach (GetPrivatePlaneRouteDtlLstResult item in _list) {
                PrivatePlaneRouteModel _routeModel = new PrivatePlaneRouteModel();
                _routeModel.PrivatePlaneRoute = new GetPrivatePlaneRouteDtlLstResult();
                _routeModel.PrivatePlaneRoute.wLine = wLineCount;
                _routeModel.ArrivalAirport = __airportLst.Where(x => x.Key == item.wArrivalAirportRid.ToString()).FirstOrDefault(); ;
                _routeModel.DepartureAirport = __airportLst.Where(x => x.Key == item.wDepartureAirportRid.ToString()).FirstOrDefault();
                _routeModel.City = CityList.Where(x => x.Key == item.wCityCd).FirstOrDefault(); ;
                _routeModel.PrivatePlaneRoute.wIsReturn = item.wIsReturn;
                if (item.wTakeOffDt > DateTime.MinValue) {
                    //_routeModel.DepartureDateTime = item.wTakeOffDt;
                    _routeModel.DepartureDateTime = string.IsNullOrEmpty(item.DepartureDateTime) ? item.wTakeOffDt : Convert.ToDateTime(item.DepartureDateTime);
                }
                if (item.wArrivalDt > DateTime.MinValue) {
                    //_routeModel.ArrivalDateTime = item.wArrivalDt;
                    _routeModel.ArrivalDateTime = string.IsNullOrEmpty(item.ArrivalDateTime) ? item.wArrivalDt : Convert.ToDateTime(item.ArrivalDateTime);
                }
                _privatePlaneRouteList.Add(_routeModel);
                PrivatePlaneRouteList = new ObservableCollection<PrivatePlaneRouteModel>(_privatePlaneRouteList);
                wLineCount++;
            }
        }

        private UcPassengerInfoModel CreatePassengerInfoDetails(GetPassengerDetailsByBookingId_BookingResult pResult, bool isNew) {
            UcPassengerInfoModel _ucPassengerInfoModel = new UcPassengerInfoModel();
            // #29065	: Pass Account instead of client.

            _ucPassengerInfoModel.ReqAgentCode = UcStrCounterAndAccountVM.wAccountRequested;

            if (!isNew && ActionBookingPrivatePlaneResultData != null && pResult != null) {
                _ucPassengerInfoModel.BookingRefNo = pResult.wRefNo;
                _ucPassengerInfoModel.GetPassengerDetailsResult = pResult;
                _ucPassengerInfoModel.ReqAgentCodeIn = pResult.wRequesterAcc;
                _ucPassengerInfoModel.BookingClientStatus = _ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerBookingStatus;
                if (ActionBookingPrivatePlaneResultData.pSetPassengerTravelDocResult != null) {
                    var _passengerInfoLst = ActionBookingPrivatePlaneResultData.pSetPassengerTravelDocResult.ToList();
                    List<SetPassengerTravelDocResult> _passengerTravelDocLst = new List<SetPassengerTravelDocResult>();
                    foreach (var item in _passengerInfoLst) {
                        if (item.wSeqNo == pResult.wPassengerSeqNo)
                            _passengerTravelDocLst.Add(item);
                    }
                    _ucPassengerInfoModel.SetPassengerTravelDocResult = _passengerTravelDocLst;
                }
            }

            if (isNew) {
                _ucPassengerInfoModel.GetPassengerDetailsResult = new GetPassengerDetailsByBookingId_BookingResult();
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCrtDt = RollsMary.Share.Utils.Now;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCrtBy = base.UpdateUserRid ?? 0;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wStatus = "A";
                _ucPassengerInfoModel.GetPassengerDetailsResult.RowID = 0;
                _ucPassengerInfoModel.ReqAgentCodeIn = Convert.ToInt64(UcStrCounterAndAccountVM.wAccountRequested);
                _ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerSeqNo = (GetPassengerDetailsByBookingIdResult.Max(x => x.wPassengerSeqNo)) == null ? 1 : GetPassengerDetailsByBookingIdResult.Max(x => x.wPassengerSeqNo) + 1;
                _ucPassengerInfoModel.BookingRefNo = Utils.GetPassengerRefNo(BookingResultData.wRefNo, _ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerSeqNo);
            }
            _ucPassengerInfoModel.wDebitDt = UCDebitDateVM.wDebitDate;
            _ucPassengerInfoModel.wExpDt = UCDebitDateVM.wExpenseDateTime;
            _ucPassengerInfoModel.BookingStatus = Status; //!string.IsNullOrEmpty(PrivatePlaneBookingStatus) && PrivatePlaneBookingStatus == "C" ? "C" : Status;
            _ucPassengerInfoModel.BookingType = BookingType.PRIVATEPLANE;
            _ucPassengerInfoModel.BookingRid = ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingRid;
            return _ucPassengerInfoModel;
        }

        private void CreateRouteList(List<GetPrivatePlaneRouteDtlLstResult> _list) {
            PrivatePlaneRouteModel _routeModel = null;
            PrivatePlaneRouteList = new ObservableCollection<Model.PrivatePlaneRouteModel>();
            List<PrivatePlaneRouteModel> _privatePlaneRouteList = new List<PrivatePlaneRouteModel>();
            foreach (GetPrivatePlaneRouteDtlLstResult item in _list) {
                _routeModel = new PrivatePlaneRouteModel();
                _routeModel.PrivatePlaneRoute = new GetPrivatePlaneRouteDtlLstResult();
                _routeModel.PrivatePlaneRoute = item;
                if (item.wArrivalDt > DateTime.MinValue) {
                    //_routeModel.ArrivalDateTime = item.wArrivalDt;
                    _routeModel.ArrivalDateTime = string.IsNullOrEmpty(item.ArrivalDateTime) ? item.wArrivalDt : Convert.ToDateTime(item.ArrivalDateTime);
                }
                _routeModel.PrivatePlaneRoute.wDepartureAirportRid = item.wDepartureAirportRid;
                _routeModel.PrivatePlaneRoute.wArrivalAirportRid = item.wArrivalAirportRid;
                _routeModel.PrivatePlaneRoute.wCityCd = item.wCityCd;

                _routeModel.DepartureAirport = __airportLst.Where(x => x.Key == _routeModel.PrivatePlaneRoute.wDepartureAirportRid.ToString()).FirstOrDefault();
                _routeModel.ArrivalAirport = __airportLst.Where(x => x.Key == _routeModel.PrivatePlaneRoute.wArrivalAirportRid.ToString()).FirstOrDefault();
                _routeModel.City = CityList.Where(x => x.Key == _routeModel.PrivatePlaneRoute.wCityCd).FirstOrDefault();

                if (item.wTakeOffDt > DateTime.MinValue) {
                    //_routeModel.DepartureDateTime = item.wTakeOffDt;
                    _routeModel.DepartureDateTime = string.IsNullOrEmpty(item.DepartureDateTime) ? item.wTakeOffDt : Convert.ToDateTime(item.DepartureDateTime);
                }
                _routeModel.IsVisibleDeleteBtn = PrivatePlaneRouteList.Count > 1;

                if (BookingFlightTypeKey == BookingFlightType.ROUND.ToString())    //BookingFlightType.RoundTrip
                    _routeModel.IsEnableReturnBtn = false;
                else
                    _routeModel.IsEnableReturnBtn = PrivatePlaneRouteList.Count >= 1;

                _privatePlaneRouteList.Add(_routeModel);
                _privatePlaneRouteList.OrderBy(x => x.PrivatePlaneRoute.wLine);

                PrivatePlaneRouteList = new ObservableCollection<PrivatePlaneRouteModel>(_privatePlaneRouteList);
            }
        }

        private void DeleteAdditonalExpenseDetails(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "ADDITIONALEXPENSESLST");
            }
        }

        private void DeleteFlightDetails(object pRecord) {
            PrivatePlaneRouteList.Remove(pRecord as PrivatePlaneRouteModel);
        }

        private void DeletePassengerInfo(object pRecord) {
            Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "BOOKINGCHECKINPASSENGERLST");
        }

        private void doRegisterEditMesssage() {
            Messenger.Default.Register<RollsMary.Base.Model.PopupReturnMessage>(this, __additionalExpEditToken, m => {
                Messenger.Default.Unregister<RollsMary.Base.Model.PopupReturnMessage>(this);
                if (m.pResult == PopupResultType.Success) {
                    if (m.pFunctionCd == __additionalExpToken && m.pResult == PopupResultType.Success) {
                        AdditionalExpensesModel addExpModel = m.pResultModel.bData as AdditionalExpensesModel;
                        if (addExpModel != null) {
                            AdditionalExpensesDetails mod = addExpModel.pAdditionalExpensesDetails;
                            if (mod != null) {
                                if (ActionBookingPrivatePlaneResultData.pAdditionalExpenses != null) {
                                    AdditionalExpensesResult additionalExDetail = getAdditionalExpensesResult(mod);
                                    AdditionalExpensesResult[] tempList = new AdditionalExpensesResult[ActionBookingPrivatePlaneResultData.pAdditionalExpenses.Length];
                                    int count = 0;
                                    //ActionBookingPrivatePlaneResultData.pAdditionalExpenses.
                                    foreach (var item in ActionBookingPrivatePlaneResultData.pAdditionalExpenses) {
                                        if (item != null && (item.SetAdditionalExpenses.RowID == mod.RowID && mod.RowID != 0)) {
                                            tempList[count] = additionalExDetail;
                                        } else
                                            tempList[count] = item;

                                        count++;
                                    }

                                    if (tempList.Count() > 0)
                                        ActionBookingPrivatePlaneResultData.pAdditionalExpenses = tempList;
                                }
                            }
                            // Voucher Details.
                            List<VoucherDetails> vDetails = addExpModel.pVoucherDetails;
                            if (vDetails != null && vDetails.Count > 0) {
                                ActionBookingPrivatePlaneResultData.pVoucherResult = new SeteVoucherResult[vDetails.Count];
                                for (int i = 0; i < vDetails.Count; i++) {
                                    ActionBookingPrivatePlaneResultData.pVoucherResult[i] = new SeteVoucherResult();
                                    ActionBookingPrivatePlaneResultData.pVoucherResult[i].wServiceCounterRid = vDetails[i].wServiceCounterRid;
                                    ActionBookingPrivatePlaneResultData.pVoucherResult[i].wServiceCounterName = vDetails[i].wServiceCounterName;
                                    ActionBookingPrivatePlaneResultData.pVoucherResult[i].wVoucherNo = vDetails[i].wVoucherNo;
                                    ActionBookingPrivatePlaneResultData.pVoucherResult[i].wVoucherType = vDetails[i].wVoucherType;
                                    ActionBookingPrivatePlaneResultData.pVoucherResult[i].wAmount = vDetails[i].wAmount;
                                    ActionBookingPrivatePlaneResultData.pVoucherResult[i].wRemark = vDetails[i].wRemark;
                                    ActionBookingPrivatePlaneResultData.pVoucherResult[i].wLineGrp = vDetails[i].wLineGrp;
                                    ActionBookingPrivatePlaneResultData.pVoucherResult[i].wVoucherRid = vDetails[i].wVoucherRid;
                                    ActionBookingPrivatePlaneResultData.pVoucherResult[i].wBookingRid = vDetails[i].wBookingRid;
                                    ActionBookingPrivatePlaneResultData.pVoucherResult[i].wCurrCode = vDetails[i].wCurrCode;
                                    ActionBookingPrivatePlaneResultData.pVoucherResult[i].wTicketType = vDetails[i].wTicketType;
                                    ActionBookingPrivatePlaneResultData.pVoucherResult[i].wSeqNo = vDetails[i].wSeqNo;
                                    ActionBookingPrivatePlaneResultData.pVoucherResult[i].wStatus = vDetails[i].wStatus;
                                    ActionBookingPrivatePlaneResultData.pVoucherResult[i].wCrtDt = vDetails[i].wCrtDt;
                                    ActionBookingPrivatePlaneResultData.pVoucherResult[i].wCrtBy = vDetails[i].wCrtBy;
                                    ActionBookingPrivatePlaneResultData.pVoucherResult[i].wUpdDt = vDetails[i].wUpdDt;
                                    ActionBookingPrivatePlaneResultData.pVoucherResult[i].wUpdBy = vDetails[i].wUpdBy;
                                }
                            }
                        }
                    }
                }
            });
        }

        private void doRegisterMesssage() {
            Messenger.Default.Register<RollsMary.Base.Model.PopupReturnMessage>(this, __additionalExpToken, m => {
                Messenger.Default.Unregister<RollsMary.Base.Model.PopupReturnMessage>(this);
                if (m.pResult == PopupResultType.Success) {
                    if (m.pFunctionCd == __additionalExpToken && m.pResult == PopupResultType.Success) {
                        AdditionalExpensesModel addExpModel = m.pResultModel.bData as AdditionalExpensesModel;
                        if (addExpModel != null) {
                            AdditionalExpensesDetails mod = addExpModel.pAdditionalExpensesDetails as AdditionalExpensesDetails;
                            if (mod != null) {
                                if (ActionBookingPrivatePlaneResultData.pAdditionalExpenses == null) {
                                    ActionBookingPrivatePlaneResultData.pAdditionalExpenses = new AdditionalExpensesResult[1];
                                    ActionBookingPrivatePlaneResultData.pAdditionalExpenses[0] = getAdditionalExpensesResult(mod);
                                } else {
                                    AdditionalExpensesResult[] additionalList = new AdditionalExpensesResult[ActionBookingPrivatePlaneResultData.pAdditionalExpenses.Count() + 1];
                                    for (int index = 0; index < ActionBookingPrivatePlaneResultData.pAdditionalExpenses.Count(); index++) {
                                        additionalList[index] = ActionBookingPrivatePlaneResultData.pAdditionalExpenses[index];
                                    }
                                    additionalList[additionalList.Length - 1] = getAdditionalExpensesResult(mod);
                                    ActionBookingPrivatePlaneResultData.pAdditionalExpenses = additionalList;
                                }
                            }
                            // Voucher Details.
                            List<VoucherDetails> vDetails = addExpModel.pVoucherDetails;
                            if (vDetails != null && vDetails.Count > 0) {
                                ActionBookingPrivatePlaneResultData.pVoucherResult = new SeteVoucherResult[vDetails.Count];
                                for (int i = 0; i < vDetails.Count; i++) {
                                    ActionBookingPrivatePlaneResultData.pVoucherResult[i] = new SeteVoucherResult();
                                    ActionBookingPrivatePlaneResultData.pVoucherResult[i].wServiceCounterRid = vDetails[i].wServiceCounterRid;
                                    ActionBookingPrivatePlaneResultData.pVoucherResult[i].wServiceCounterName = vDetails[i].wServiceCounterName;
                                    ActionBookingPrivatePlaneResultData.pVoucherResult[i].wVoucherNo = vDetails[i].wVoucherNo;
                                    ActionBookingPrivatePlaneResultData.pVoucherResult[i].wVoucherType = vDetails[i].wVoucherType;
                                    ActionBookingPrivatePlaneResultData.pVoucherResult[i].wAmount = vDetails[i].wAmount;
                                    ActionBookingPrivatePlaneResultData.pVoucherResult[i].wRemark = vDetails[i].wRemark;
                                    ActionBookingPrivatePlaneResultData.pVoucherResult[i].wLineGrp = vDetails[i].wLineGrp;
                                    ActionBookingPrivatePlaneResultData.pVoucherResult[i].wVoucherRid = vDetails[i].wVoucherRid;
                                    ActionBookingPrivatePlaneResultData.pVoucherResult[i].wBookingRid = vDetails[i].wBookingRid;
                                    ActionBookingPrivatePlaneResultData.pVoucherResult[i].wCurrCode = vDetails[i].wCurrCode;
                                    ActionBookingPrivatePlaneResultData.pVoucherResult[i].wTicketType = vDetails[i].wTicketType;
                                    ActionBookingPrivatePlaneResultData.pVoucherResult[i].wSeqNo = vDetails[i].wSeqNo;
                                    ActionBookingPrivatePlaneResultData.pVoucherResult[i].wStatus = vDetails[i].wStatus;
                                    ActionBookingPrivatePlaneResultData.pVoucherResult[i].wCrtDt = vDetails[i].wCrtDt;
                                    ActionBookingPrivatePlaneResultData.pVoucherResult[i].wCrtBy = vDetails[i].wCrtBy;
                                    ActionBookingPrivatePlaneResultData.pVoucherResult[i].wUpdDt = vDetails[i].wUpdDt;
                                    ActionBookingPrivatePlaneResultData.pVoucherResult[i].wUpdBy = vDetails[i].wUpdBy;
                                }
                            }
                        }
                    }
                }
            });
        }

        private AdditionalExpensesModel DoSetupAdditionExpenseDetails(AdditionalExpensesResult additionalExpensesResult, bool isNew) {
            AdditionalExpensesModel toReturn = new AdditionalExpensesModel();
            if (toReturn != null) {
                if (toReturn.pAdditionalExpensesServiceCounter == null)
                    toReturn.pAdditionalExpensesServiceCounter = new AdditionalExpenseServiceCounter();

                if (toReturn.pAdditionalExpensesDetails == null)
                    toReturn.pAdditionalExpensesDetails = new AdditionalExpensesDetails();

                if (!isNew && additionalExpensesResult != null) {
                    toReturn.pAdditionalExpensesDetails.RowID = additionalExpensesResult.SetAdditionalExpenses.RowID;
                    toReturn.pAdditionalExpensesDetails.PaymentMethodName = additionalExpensesResult.SetAdditionalExpenses.PaymentMethodName;
                    toReturn.pAdditionalExpensesDetails.wExpenseTypeName = additionalExpensesResult.SetAdditionalExpenses.wExpenseTypeName;
                    toReturn.pAdditionalExpensesDetails.wExpenseSubtypeName = additionalExpensesResult.SetAdditionalExpenses.wExpenseSubtypeName;
                    toReturn.pAdditionalExpensesDetails.wStatusName = additionalExpensesResult.SetAdditionalExpenses.wStatusName;
                    toReturn.pAdditionalExpensesDetails.wTotalAmt = additionalExpensesResult.SetAdditionalExpenses.wTotalAmt;
                    toReturn.pAdditionalExpensesDetails.wOrderNo = ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wOrderNo;
                    toReturn.pAdditionalExpensesDetails.wBookingId = additionalExpensesResult.SetAdditionalExpenses.wBookingRid;
                    toReturn.pAdditionalExpensesDetails.wIsUseBlackCard = additionalExpensesResult.SetAdditionalExpenses.wIsUseBlackCard;
                    toReturn.pAdditionalExpensesDetails.wCost = additionalExpensesResult.SetAdditionalExpenses.wCost;
                    toReturn.pAdditionalExpensesDetails.wCrtBy = additionalExpensesResult.SetAdditionalExpenses.wCrtBy;
                    toReturn.pAdditionalExpensesDetails.wCrtDt = additionalExpensesResult.SetAdditionalExpenses.wCrtDt;
                    toReturn.pAdditionalExpensesDetails.wCurrcode = additionalExpensesResult.SetAdditionalExpenses.wCurrcode;
                    toReturn.pAdditionalExpensesDetails.wExpAmt = additionalExpensesResult.SetAdditionalExpenses.wExpAmt;
                    toReturn.pAdditionalExpensesDetails.wExpenseSubtype = additionalExpensesResult.SetAdditionalExpenses.wExpenseSubtype;
                    toReturn.pAdditionalExpensesDetails.wExpenseType = additionalExpensesResult.SetAdditionalExpenses.wExpenseType;
                    toReturn.pAdditionalExpensesDetails.wPaymentMethod = additionalExpensesResult.SetAdditionalExpenses.wPaymentMethod;
                    toReturn.pAdditionalExpensesDetails.wReceiptNo = additionalExpensesResult.SetAdditionalExpenses.wReceiptNo;
                    toReturn.pAdditionalExpensesDetails.wBookingStatus = additionalExpensesResult.SetAdditionalExpenses.wBookingStatus;
                    toReturn.pAdditionalExpensesDetails.wUpdBy = additionalExpensesResult.SetAdditionalExpenses.wUpdBy;
                    toReturn.pAdditionalExpensesDetails.wUpdDt = additionalExpensesResult.SetAdditionalExpenses.wUpdDt;
                    toReturn.pAdditionalExpensesDetails.wRemarks = additionalExpensesResult.SetAdditionalExpenses.wRemark;
                    toReturn.pAdditionalExpensesDetails.wSeqNo = additionalExpensesResult.SetAdditionalExpenses.wSeqNo;
                    toReturn.pAdditionalExpensesDetails.wSpaRid = additionalExpensesResult.SetAdditionalExpenses.wSpaRid;
                    toReturn.pAdditionalExpensesDetails.wRestaurantRid = additionalExpensesResult.SetAdditionalExpenses.wRestaurantRid;
                    toReturn.pAdditionalExpensesDetails.wRestaurantRid = additionalExpensesResult.SetAdditionalExpenses.wTravelAgencyRid;
                }
                toReturn.pAdditionalExpensesDetails.wSeqNo = additionalExpensesResult.SetAdditionalExpenses.wSeqNo;

                toReturn.pAdditionalExpensesServiceCounter.wAccountRequested = UcStrCounterAndAccountVM.wAccountRequested;
                toReturn.pAdditionalExpensesServiceCounter.wDebitStrCounter = UcStrCounterAndAccountVM.wDebitStrCounter;
                toReturn.pAdditionalExpensesServiceCounter.wAssistantBooker = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.ComboText) ? string.Empty : UcStrCounterAndAccountVM.ComboText;
                toReturn.pAdditionalExpensesServiceCounter.wAssistantBookerPhn = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wAssistantBookerPhn) ? string.Empty : UcStrCounterAndAccountVM.wAssistantBookerPhn;
                toReturn.pAdditionalExpensesDetails.wOrderNo = ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wOrderNo;
                toReturn.pAdditionalExpensesServiceCounter.wDebitAccount = UcStrCounterAndAccountVM.wDebitAccount;
                toReturn.pAdditionalExpensesServiceCounter.wDebitAccountName = UcStrCounterAndAccountVM.wDebitAccountName;
                toReturn.pAdditionalExpensesServiceCounter.wClientRequested = UcStrCounterAndAccountVM.wClientRequested;
                toReturn.pAdditionalExpensesServiceCounter.wClientRequestedName = UcStrCounterAndAccountVM.wClientRequestedName;
                toReturn.pAdditionalExpensesServiceCounter.wDebitClientAccount = UcStrCounterAndAccountVM.wDebitClientAccount;
                toReturn.pAdditionalExpensesServiceCounter.wDebitClientAccountName = UcStrCounterAndAccountVM.wDebitClientAccountName;
                toReturn.pAdditionalExpensesServiceCounter.wDepartmentRequested = UcStrCounterAndAccountVM.wDepartmentRequested;
                toReturn.pAdditionalExpensesServiceCounter.wReqStrCounter = UcStrCounterAndAccountVM.wReqStrCounter;
                toReturn.pAdditionalExpensesServiceCounter.wStaffRequested = UcStrCounterAndAccountVM.wStaffRequested;
                toReturn.pAdditionalExpensesServiceCounter.wStaffRequestedName = UcStrCounterAndAccountVM.wStaffRequestedName;
                toReturn.pAdditionalExpensesServiceCounter.wAgentCode1 = UcStrCounterAndAccountVM.UcAgentVM.wAgentCode;
                toReturn.pAdditionalExpensesServiceCounter.wAgentCode2 = UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode;
                toReturn.pAdditionalExpensesServiceCounter.wAgentCName1 = UcStrCounterAndAccountVM.UcAgentVM.wAgentCName;
                toReturn.pAdditionalExpensesServiceCounter.wAgentCName2 = UcStrCounterAndAccountVM.UcAgentVM1.wAgentCName;
                //toReturn.pAdditionalExpensesServiceCounter.wEventCodeRid = UcStrCounterAndAccountVM.wEventCodeRid;

                if (ActionBookingPrivatePlaneResultData.pVoucherResult != null && ActionBookingPrivatePlaneResultData.pVoucherResult.Length > 0) {
                    toReturn.pVoucherDetails = new List<VoucherDetails>();
                    for (int i = 0; i < ActionBookingPrivatePlaneResultData.pVoucherResult.Length; i++) {
                        VoucherDetails pVoucherDetail = new VoucherDetails();
                        pVoucherDetail.wServiceCounterRid = ActionBookingPrivatePlaneResultData.pVoucherResult[i].wServiceCounterRid;
                        pVoucherDetail.wServiceCounterName = ActionBookingPrivatePlaneResultData.pVoucherResult[i].wServiceCounterName;
                        pVoucherDetail.wVoucherNo = ActionBookingPrivatePlaneResultData.pVoucherResult[i].wVoucherNo;
                        pVoucherDetail.wVoucherType = ActionBookingPrivatePlaneResultData.pVoucherResult[i].wVoucherType;
                        pVoucherDetail.wAmount = ActionBookingPrivatePlaneResultData.pVoucherResult[i].wAmount;
                        pVoucherDetail.wRemark = ActionBookingPrivatePlaneResultData.pVoucherResult[i].wRemark;
                        pVoucherDetail.wLineGrp = ActionBookingPrivatePlaneResultData.pVoucherResult[i].wLineGrp;
                        pVoucherDetail.wVoucherRid = ActionBookingPrivatePlaneResultData.pVoucherResult[i].wVoucherRid;
                        pVoucherDetail.wBookingRid = ActionBookingPrivatePlaneResultData.pVoucherResult[i].wBookingRid;
                        pVoucherDetail.wCurrCode = ActionBookingPrivatePlaneResultData.pVoucherResult[i].wCurrCode;
                        pVoucherDetail.wTicketType = ActionBookingPrivatePlaneResultData.pVoucherResult[i].wTicketType;
                        pVoucherDetail.wSeqNo = ActionBookingPrivatePlaneResultData.pVoucherResult[i].wSeqNo;
                        pVoucherDetail.wStatus = ActionBookingPrivatePlaneResultData.pVoucherResult[i].wStatus;
                        pVoucherDetail.wCrtDt = ActionBookingPrivatePlaneResultData.pVoucherResult[i].wCrtDt;
                        pVoucherDetail.wCrtBy = ActionBookingPrivatePlaneResultData.pVoucherResult[i].wCrtBy;
                        pVoucherDetail.wUpdDt = ActionBookingPrivatePlaneResultData.pVoucherResult[i].wUpdDt;
                        pVoucherDetail.wUpdBy = ActionBookingPrivatePlaneResultData.pVoucherResult[i].wUpdBy;
                        toReturn.pVoucherDetails.Add(pVoucherDetail);
                    }
                }
            }
            // This code is going to use for edit functionality only if records are new.
            // We need to remove all Row Ids before save which are having value < 0 and reest it to 0.
            if (toReturn.pAdditionalExpensesDetails.RowID == 0) {
                toReturn.pAdditionalExpensesDetails.RowID = getNextRowId();
            }
            return toReturn;
        }

        private void EditAdditonalExpenseDetails(object pRecord) {
            AdditionalExpensesDetails result = pRecord as AdditionalExpensesDetails;
            ModelBase _param = new ModelBase() { bData = new GetAdditionalExpenseResult(), bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bPageActionType = "AdditionalExpenseDetails";
            _param.bRowID = result.wBookingRefRid;
            _param.bMsg = "Private Plane";
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.UPDATE, true, false);
            LoadAdditionalExpenseDetails(BookingResultData.RowID);
        }

        private async void EditCashTransfer(object pRecord) {
            GetCashTransferLst_UserControlResult _rec = pRecord as GetCashTransferLst_UserControlResult;
            ModelBase _param = new ModelBase() { bRowID = _rec.RowID, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            CreatePopup(typeof(CashTransferDtlView), "", _param, true, ActionType.UPDATE);
            UcCashTransferVM.BookingRid = BookingResultData.RowID;
            await UcCashTransferVM.LoadData();
        }

        private void EditPassengerInfo(object pRecord) {
            GetPassengerDetailsByBookingId_BookingResult result = pRecord as GetPassengerDetailsByBookingId_BookingResult;
            ModelBase _param = new ModelBase() { bData = new UcPassengerInfoModel(), bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bRowID = result.wPersonRid;
            _param.bPageActionType = "UpdatePassengerInfoPageGridDetails";
            _param.bData = CreatePassengerInfoDetails(result, false);
            _param.bMsg = BookingType.PRIVATEPLANE.ToString();
            CreatePopup(typeof(UcPassengerInfoView), "", _param, true, ActionType.UPDATE);
            if (_param.bPageActionType.Equals("UpdatePassengerInfoPageGridDetails") && _param.bData != null) {
                BindPassengerDetails(_param);
            }
        }

        private void EnablePrivatePlaneFieldsForTravelPkg() {
            UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
            UcStrCounterAndAccountVM.IsUpdate = false;
            UcStrCounterAndAccountVM.LoadData(false);
            UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

            UcStrCounterAndAccountVM.IsUpdate = false;

            UcStrCounterAndAccountVM.IsEnable = true;
            UCDebitDateVM.IsEnable = true;

            UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
            UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
            UcStrCounterAndAccountVM.IsClientReqEnable = true;
            UcStrCounterAndAccountVM.IsDebitClientEnable = true;

            PaymentMethod = "DA";
            UCDebitDateVM.wExpenseDateTime = RollsMary.Share.Utils.Now;
        }

        private AdditionalExpenseServiceCounter GetAdditionalExpenseServiceCounterDetails(long wBookingRefRid) {
            AdditionalExpenseServiceCounter additionalExpenseServiceCounter = new AdditionalExpenseServiceCounter();

            GetBookingResult AdditionalExpBookingResultData = new GetBookingResult();
            GetBookingRp _rp = GetBookingDetails(wBookingRefRid);
            if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {
                AdditionalExpBookingResultData = _rp.wLst.FirstOrDefault();
            } else {
                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
            }

            if (BookingPrivatePlaneResultData != null) {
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
                        additionalExpenseServiceCounter.wClientRequestedName = objDetails.wLst[0].wCName;
                    }
                }

                if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitClientAccount)) {
                    var objDetails = __repository.GetAgentAuthList_ByAgentCodeInForPassenger(new BookingService.GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = AdditionalExpBookingResultData.wDebitCustomerRid.ToString(), pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                    if (objDetails.msg.Equals("OK") && objDetails.wRecordCount > 0 && objDetails.wLst != null && objDetails.wLst.Length > 0) {
                        additionalExpenseServiceCounter.wDebitClientAccountName = objDetails.wLst[0].wCName;
                    }
                }

                if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wStaffRequested)) {
                    var objDetails = __repository.GetMUsr_ById(new BookingService.GetMUsr_ByIdRt() { pRowId = AdditionalExpBookingResultData.wReqUserRid, bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                    if (objDetails.msg.Equals("OK") && objDetails.wRecordCount > 0 && objDetails.wLst != null && objDetails.wLst.Length > 0) {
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

        private AdditionalExpensesResult getAdditionalExpensesResult(AdditionalExpensesDetails mod) {
            AdditionalExpensesResult tmpAdditionalExpenseInfo = new AdditionalExpensesResult();

            if (mod != null) {
                tmpAdditionalExpenseInfo.SetAdditionalExpenses = new SetAdditionalExpensesResult();

                tmpAdditionalExpenseInfo.SetAdditionalExpenses.RowID = mod.RowID;
                tmpAdditionalExpenseInfo.wDebitDate = DateTime.Now.Date;
                tmpAdditionalExpenseInfo.wDebitServiceCounter = UcStrCounterAndAccountVM.wDebitStrCounter;
                tmpAdditionalExpenseInfo.wDebitAccount = UcStrCounterAndAccountVM.wDebitAccountName;
                tmpAdditionalExpenseInfo.wDebitClient = UcStrCounterAndAccountVM.wDebitClientAccountName;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.PaymentMethodName = mod.PaymentMethodName;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wExpenseTypeName = mod.wExpenseTypeName;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wExpenseSubtypeName = mod.wExpenseSubtypeName;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wStatusName = mod.wStatusName;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wTotalAmt = mod.wTotalAmt;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wOrderNo = mod.wOrderNo;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wBookingRid = mod.wBookingId;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wIsUseBlackCard = mod.wIsUseBlackCard;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wCost = mod.wCost;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wCrtBy = mod.wCrtBy;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wCrtDt = mod.wCrtDt;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wCurrcode = mod.wCurrcode;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wExpAmt = mod.wExpAmt;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wExpenseSubtype = mod.wExpenseSubtype;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wExpenseType = mod.wExpenseType;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wPaymentMethod = mod.wPaymentMethod;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wReceiptNo = mod.wReceiptNo;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wBookingStatus = mod.wBookingStatus;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wUpdBy = mod.wUpdBy;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wUpdDt = mod.wUpdDt;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wRemark = mod.wRemarks;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wSeqNo = mod.wSeqNo;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wSpaRid = mod.wSpaRid;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wRestaurantRid = mod.wRestaurantRid;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wTravelAgencyRid = mod.wTravelAgencyRid;
            }
            return tmpAdditionalExpenseInfo;
        }

        private GetBookingRp GetBookingDetails(long wBookingRid) {
            return __repository.GetBooking(new GetBookingRt() { pBookingId = wBookingRid, bIp = LoginInfo.wCurrentIp });
        }

        private long getNextRowId() {
            long nextRowId = -1;
            if (ActionBookingPrivatePlaneResultData != null && ActionBookingPrivatePlaneResultData.pAdditionalExpenses != null && ActionBookingPrivatePlaneResultData.pAdditionalExpenses.Count() > 0)
                nextRowId = -((-ActionBookingPrivatePlaneResultData.pAdditionalExpenses.Min(p => p.SetAdditionalExpenses.RowID)) + 1);
            return (nextRowId);
        }

        private string GetStatusTextFromCode(string pStatusCode) {
            string statusFullText = pStatusCode;
            if (!string.IsNullOrEmpty(pStatusCode)) {
                Option selectedStatus = PrivatePlaneStatusLst.Where(pbs => pbs.Key.Trim().ToLower().Equals(pStatusCode.Trim().ToLower())).FirstOrDefault();
                if (selectedStatus != null) {
                    statusFullText = selectedStatus.Title;
                }
            }
            return statusFullText;
        }

        private void KeepOldBookingObj() {
            UcStrCounterAndAccountVM.SetOldObject();
            __setBookingResultOldData = (SetBookingResult)RollsMary.Share.Utils.CloneObject(ActionBookingPrivatePlaneResultData.pBookingResult);
            __setBookingResultOldData.wTravePkgRid = (string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) || !UcTravelPackageVM.IsUseTravelPackage) ? -1 : Convert.ToInt64(UcTravelPackageVM.wTravePkgRid);
        }

        private void KeepOldPrivatePlaneBookingValues() {
            __setBookingPrivatePlaneOldData = (GetBookingPrivatePlaneResult)RollsMary.Share.Utils.CloneObject(ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult);
            __setBookingPrivatePlaneOldData.wTotalAmt = TotalAmount;
            __setBookingPrivatePlaneOldData.wSupplier = SelectedSupplier;
            if (SupplierLst != null && SupplierLst.Count > 0 && SelectedSupplier != null) {
                Supplier = SupplierLst.Where(obj => obj.Key == SelectedSupplier).FirstOrDefault();
            }
            __setBookingPrivatePlaneOldData.wPaymentMethod = PaymentMethod;
            __setBookingPrivatePlaneOldData.wHasWifi = ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wHasWifi;
            __setBookingPrivatePlaneOldData.wTravelAgencyRid = (__setBookingPrivatePlaneOldData.wTravelAgencyRid.HasValue && __setBookingPrivatePlaneOldData.wTravelAgencyRid > 0) ? __setBookingPrivatePlaneOldData.wTravelAgencyRid : -1;
            __setBookingResultOldData = (SetBookingResult)RollsMary.Share.Utils.CloneObject(ActionBookingPrivatePlaneResultData.pBookingResult);
            __setBookingResultOldData.wCancelReasonCd = UCDebitDateVM.wCancelReason;
            __setBookingResultOldData.wOtherReason = UCDebitDateVM.wOtherReason;
            if (__setBookingResultOldData.wTravePkgRid < 1)
                __setBookingResultOldData.wTravePkgRid = -1;
        }

        private void LoadAdditionalExpenseDetails(long wBookingRid) {
            if (wBookingRid > 0) {
                AdditionalExpensesDetails tmpAdditionalExpenseInfo;
                GetAdditionalExpensesByBookingIdRp _additionalExpenseList = __repository.GetAdditionalExpensesByBookingId(new GetAdditionalExpensesByBookingIdRt() { pwBookingId = wBookingRid, pLangcd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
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
                        tmpAdditionalExpenseInfo.wSpaRid = result.wSpaRid;
                        tmpAdditionalExpenseInfo.wRestaurantRid = result.wRestaurantRid;
                        tmpAdditionalExpenseInfo.wOtherReason = (result.wOtherReason == null ? string.Empty : result.wOtherReason);
                        tmpAdditionalExpenseInfo.wTravelAgencyRid = result.wTravelAgencyRid;
                        if (result.wBookingStatus == "CL" || result.wBookingStatus == "RF") {
                            tmpAdditionalExpenseInfo.wCancelReason = result.wCancelReasonCd;
                            tmpAdditionalExpenseInfo.wCancelDt = result.wCancelDt == null ? DateTime.MinValue : Convert.ToDateTime(result.wCancelDt);
                            tmpAdditionalExpenseInfo.wCancelDebitDt = result.wCancelDebitDt == null ? DateTime.MinValue : Convert.ToDateTime(result.wCancelDebitDt);
                        }

                        tmpAdditionalExpenseInfo.wGiftReasonCd = result.wGiftReasonCd;
                        tmpAdditionalExpenseInfo.wRefNo = result.wRefNo;
                        tmpAdditionalExpenseInfo.wBookingRefRid = result.wBookingRefRid;
                        if (result.wBookingRefRid > 0) {
                            tmpAdditionalExpenseInfo.pAdditionalExpensesServiceCounter = GetAdditionalExpenseServiceCounterDetails(result.wBookingRefRid);
                        }

                        if (UcStrCounterAndAccountVM.ServiceCountLst.FirstOrDefault(obj => obj.Key == UcStrCounterAndAccountVM.wDebitStrCounter) != null) {
                            tmpAdditionalExpenseInfo.wDebitServiceCounter = UcStrCounterAndAccountVM.ServiceCountLst.FirstOrDefault(obj => obj.Key == UcStrCounterAndAccountVM.wDebitStrCounter).Title;
                        }

                        GeteVoucherRp _eVoucherLst = __repository.GeteVoucher(new GeteVoucherRt() { pwBookingRid = tmpAdditionalExpenseInfo.wBookingRefRid, bIp = LoginInfo.wCurrentIp });
                        tmpAdditionalExpenseInfo.pVoucherList = Utils.GetVoucherLst(_eVoucherLst);
                        tmpAdditionalExpenseLst.Add(tmpAdditionalExpenseInfo);
                    }
                    if (tmpAdditionalExpenseLst != null && tmpAdditionalExpenseLst.Count > 0) {
                        ucAdditionalExpensesLstVM.AdditionalExpensesList = tmpAdditionalExpenseLst;
                    }
                }
                SetAdditionalFee();
                ShowAddionalExpInProgressMsg();
            }
        }

        private void LoadAdditionalExpensesDetails(long wBookingRid) {
            if (wBookingRid > 0) {
                AdditionalExpensesDetails tmpAdditionalExpenseInfo;
                GetAdditionalExpensesByBookingIdRp _additionalExpenseList = __repository.GetAdditionalExpensesByBookingId(new GetAdditionalExpensesByBookingIdRt() { pwBookingId = wBookingRid, pLangcd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });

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
                        tmpAdditionalExpenseInfo.wSpaRid = result.wSpaRid;
                        tmpAdditionalExpenseInfo.wRestaurantRid = result.wRestaurantRid;
                        tmpAdditionalExpenseInfo.wOtherReason = (result.wOtherReason == null ? string.Empty : result.wOtherReason);
                        tmpAdditionalExpenseInfo.wTravelAgencyRid = result.wTravelAgencyRid;

                        if (result.wBookingStatus == "CL" || result.wBookingStatus == "RF") {
                            tmpAdditionalExpenseInfo.wCancelReason = result.wCancelReasonCd;
                            tmpAdditionalExpenseInfo.wCancelDt = result.wCancelDt == null ? DateTime.MinValue : Convert.ToDateTime(result.wCancelDt);
                            tmpAdditionalExpenseInfo.wCancelDebitDt = result.wCancelDebitDt == null ? DateTime.MinValue : Convert.ToDateTime(result.wCancelDebitDt);
                        }

                        tmpAdditionalExpenseInfo.wRefNo = result.wRefNo;
                        tmpAdditionalExpenseInfo.wBookingRefRid = result.wBookingRefRid;
                        if (result.wBookingRefRid > 0) {
                            tmpAdditionalExpenseInfo.pAdditionalExpensesServiceCounter = GetAdditionalExpenseServiceCounterDetails(result.wBookingRefRid);
                        }

                        tmpAdditionalExpenseInfo.wDebitServiceCounter = UcStrCounterAndAccountVM.SelectedDebitStrCounter.Title;

                        GeteVoucherRp _eVoucherLst = __repository.GeteVoucher(new GeteVoucherRt() { pwBookingRid = tmpAdditionalExpenseInfo.wBookingRefRid, bIp = LoginInfo.wCurrentIp });
                        if (_eVoucherLst != null && _eVoucherLst.wLst != null) {
                            List<VoucherDetails> additionalExpVoucherLst = new List<VoucherDetails>();
                            VoucherDetails rt;
                            foreach (GeteVoucherResult item in _eVoucherLst.wLst) {
                                rt = new VoucherDetails();
                                rt.RowID = item.RowID;
                                rt.wBookingRid = item.wBookingRid;
                                rt.wVoucherRid = item.wVoucherRid;
                                rt.wVoucherNo = item.wVoucherNo;
                                rt.wVoucherType = item.wVoucherType;
                                rt.wAmount = item.wAmount;
                                rt.wServiceCounterName = item.wServiceCounterName;
                                rt.wServiceCounterRid = item.wServiceCounterRid;
                                rt.wLineGrp = item.wLineGrp;
                                rt.wCurrCode = item.wCurrCode;
                                rt.wRemark = item.wRemark;
                                rt.wTicketType = item.wVoucherType;
                                rt.wSeqNo = item.wSeqNo;
                                rt.wStatus = item.wStatus;
                                rt.wCrtDt = item.wCrtDt;
                                rt.wCrtBy = item.wCrtBy;
                                rt.wUpdBy = item.wUpdBy;
                                rt.wUpdDt = item.wUpdDt;
                                additionalExpVoucherLst.Add(rt);
                            }
                            tmpAdditionalExpenseInfo.pVoucherList = additionalExpVoucherLst;
                        }
                        tmpAdditionalExpenseLst.Add(tmpAdditionalExpenseInfo);
                    }
                    if (tmpAdditionalExpenseLst != null && tmpAdditionalExpenseLst.Count > 0) {
                        ucAdditionalExpensesLstVM.AdditionalExpensesList = tmpAdditionalExpenseLst;
                    }
                }
                SetAdditionalFee();
                ShowAddionalExpInProgressMsg();
            }
        }

        private void LoadAirportList() {
            GetAirportListForBookingRp _u = __repository.GetAirportList(new GetAirportListForBookingRt() { bIp = LoginInfo.wCurrentIp });
            __airportLst = new ObservableCollection<Option>();
            __airportLst.Add(new Option { Title = string.Empty, Key = " " });

            if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                foreach (GetAirportListForBookingResult result in _u.wLst.Where(obj => obj.wLangCd.ToLower() == LoginInfo.wUsrSysLang.ToLower() && obj.wStatus != 'T'))
                    __airportLst.Add(new Option { Title = result.wCode + ", " + (LoginInfo.wUsrSysLang.ToLower().Equals("zh-tw") ? result.wCName : result.wEName) + ", " + result.wCity, Key = result.RowID.ToString() });
            }
        }

        private void LoadAllData() {
            LoadPrivatePlaneBookingDetailData(BookingPrivatePlaneResultData);
            __isUpdate = false;
            BookingFlightTypeKey = BookingPrivatePlaneResultData.wBookingType;
            OldStatus = ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus;
            StatusUpdate(ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus);
            LoadPrivatePlaneRouteViewModel(BookingPrivatePlaneResultData.RowID);
            Set_ViewModel();
            __isUpdate = true;
        }

        private async Task LoadBooking() {
            GetBookingRp _rp = __repository.GetBooking(new GetBookingRt() { pBookingId = (ParamIn.bData as GetBookingPrivatePlaneLstResult).wBookingRid, bIp = LoginInfo.wCurrentIp });
            if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {
                BookingResultData = _rp.wLst.FirstOrDefault();
                await LoadBookingDetailData();
                PaymentMethod = BookingPrivatePlaneResultData.wPaymentMethod;
            }
        }

        private void LoadBookingAndStatus(long bookingid) {
            GetBookingRp _bookingDetails = GetBookingDetails(bookingid);

            if (_bookingDetails.msg.Equals("OK") && _bookingDetails.wRecordCount > 0) {
                BookingResultData = _bookingDetails.wLst.FirstOrDefault();
                BookingNumberTitle = BookingResultData.wRefNo;
            }
        }

        private async Task LoadBookingDetailData() {
            if (BookingResultData == null && ActionBookingPrivatePlaneResultData.pBookingResult.RowID > 0)
                LoadBookingAndStatus(ActionBookingPrivatePlaneResultData.pBookingResult.RowID);

            if (BookingResultData != null) {
                // assign values to service counter user control
                UcStrCounterAndAccountVM.IsEditMode = true;
                UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = "Y";
                UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = "Y";
                await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(BookingResultData.wDebitCounterRid, BookingResultData.wReqCounterRid,
                    BookingResultData.wReqAgentCodeIn, BookingResultData.wDebitAgentCodeIn, BookingResultData.wAsstBooker,
                    BookingResultData.wAssBookerTel, BookingResultData.wReqCustomerRid, BookingResultData.wReqDepartment,
                    BookingResultData.wReqUserRid, BookingResultData.wDebitCustomerRid, BookingResultData.wApprovalAgentCodeIn,
                    BookingResultData.wAsstBookerEmail, BookingResultData.wDeptFollwedCd, BookingResultData.wStaffFollwedRid,
                    BookingResultData.wStaffTelephone, BookingResultData.wOwnerAuthTelephone, BookingResultData.wDepositAmt, BookingResultData.wDepositDebitDt);

                UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = string.Empty;
                UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = string.Empty;
                UcStrCounterAndAccountVM.wAssistantBooker = BookingResultData.wAsstBooker;
                UcStrCounterAndAccountVM.ComboText = BookingResultData.wAsstBooker;
                UcStrCounterAndAccountVM.wAssistantBookerPhn = BookingResultData.wAssBookerTel;
                UCDebitDateVM.wDebitDate = BookingResultData.wDebitDt;
                //UCDebitDateVM.wExpenseDateTime = BookingResultData.wExpDt;
                UCDebitDateVM.wExpenseDateTime = string.IsNullOrEmpty(BookingResultData.wExpDateTime) ? BookingResultData.wExpDt : Convert.ToDateTime(BookingResultData.wExpDateTime);
                UCDebitDateVM.wCancelDate = BookingResultData.wCancelDt;
                UCDebitDateVM.Status = BookingPrivatePlaneResultData.wBookingStatus;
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

                ActionBookingPrivatePlaneResultData.pBookingResult.RowID = BookingResultData.RowID;
                ActionBookingPrivatePlaneResultData.pBookingResult.wApprovalAgentCodeIn = BookingResultData.wApprovalAgentCodeIn;
                ActionBookingPrivatePlaneResultData.pBookingResult.wAssBookerTel = BookingResultData.wAssBookerTel;
                ActionBookingPrivatePlaneResultData.pBookingResult.wAsstBooker = BookingResultData.wAsstBooker;
                ActionBookingPrivatePlaneResultData.pBookingResult.wBookingType = BookingResultData.wBookingType;
                ActionBookingPrivatePlaneResultData.pBookingResult.wCancelBy = BookingResultData.wCancelBy;
                ActionBookingPrivatePlaneResultData.pBookingResult.wCancelDebitDt = BookingResultData.wCancelDebitDt;
                ActionBookingPrivatePlaneResultData.pBookingResult.wCancelDt = BookingResultData.wCancelDt;
                ActionBookingPrivatePlaneResultData.pBookingResult.wCancelReasonCd = BookingResultData.wCancelReasonCd;
                ActionBookingPrivatePlaneResultData.pBookingResult.wOtherReason = BookingResultData.wOtherReason == null ? string.Empty : BookingResultData.wOtherReason;
                //ActionBookingPrivatePlaneResultData.pBookingResult.wCrtBy = BookingResultData.wCancelBy;
                ActionBookingPrivatePlaneResultData.pBookingResult.wCrtDt = BookingResultData.wCrtDt;
                ActionBookingPrivatePlaneResultData.pBookingResult.wDebitAgentCodeIn = BookingResultData.wDebitAgentCodeIn;
                ActionBookingPrivatePlaneResultData.pBookingResult.wDebitCounterRid = BookingResultData.wDebitCounterRid;
                ActionBookingPrivatePlaneResultData.pBookingResult.wDebitCustomerRid = BookingResultData.wDebitCustomerRid;
                ActionBookingPrivatePlaneResultData.pBookingResult.wDebitDt = BookingResultData.wDebitDt;
                ActionBookingPrivatePlaneResultData.pBookingResult.wExpDt = BookingResultData.wExpDt;
                ActionBookingPrivatePlaneResultData.pBookingResult.wGUID = BookingResultData.wGUID;
                ActionBookingPrivatePlaneResultData.pBookingResult.wRefNo = BookingResultData.wRefNo;
                ActionBookingPrivatePlaneResultData.pBookingResult.wReqAgentCodeIn = BookingResultData.wReqAgentCodeIn;
                ActionBookingPrivatePlaneResultData.pBookingResult.wReqCounterRid = BookingResultData.wReqCounterRid;
                ActionBookingPrivatePlaneResultData.pBookingResult.wReqCustomerRid = BookingResultData.wReqCustomerRid;
                ActionBookingPrivatePlaneResultData.pBookingResult.wReqDepartment = BookingResultData.wReqDepartment;
                ActionBookingPrivatePlaneResultData.pBookingResult.wReqUserRid = BookingResultData.wReqUserRid;
                ActionBookingPrivatePlaneResultData.pBookingResult.wTravePkgRid = BookingResultData.wTravePkgRid;
                ActionBookingPrivatePlaneResultData.pBookingResult.wEventCodeRid = BookingResultData.wEventCodeRid;
                ActionBookingPrivatePlaneResultData.pBookingResult.wUpdBy = BookingResultData.wUpdBy;
                ActionBookingPrivatePlaneResultData.pBookingResult.wUpdDt = BookingResultData.wUpdDt;
                KeepOldBookingObj();
            }
        }

        private async Task LoadBookingDetailDataCopy(ActionBookingPrivatePlaneRt tempActionBookingPrivatePlaneResultDataCopy) {
            if (BookingResultData != null) {
                // assign values to service counter user control
                UcStrCounterAndAccountVM.IsEditMode = true;
                await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(tempActionBookingPrivatePlaneResultDataCopy.pBookingResult.wDebitCounterRid, tempActionBookingPrivatePlaneResultDataCopy.pBookingResult.wReqCounterRid,
                    tempActionBookingPrivatePlaneResultDataCopy.pBookingResult.wReqAgentCodeIn, tempActionBookingPrivatePlaneResultDataCopy.pBookingResult.wDebitAgentCodeIn, tempActionBookingPrivatePlaneResultDataCopy.pBookingResult.wAsstBooker,
                    tempActionBookingPrivatePlaneResultDataCopy.pBookingResult.wAssBookerTel, tempActionBookingPrivatePlaneResultDataCopy.pBookingResult.wReqCustomerRid, tempActionBookingPrivatePlaneResultDataCopy.pBookingResult.wReqDepartment,
                    tempActionBookingPrivatePlaneResultDataCopy.pBookingResult.wReqUserRid, tempActionBookingPrivatePlaneResultDataCopy.pBookingResult.wDebitCustomerRid, tempActionBookingPrivatePlaneResultDataCopy.pBookingResult.wApprovalAgentCodeIn,
                    tempActionBookingPrivatePlaneResultDataCopy.pBookingResult.wAsstBookerEmail, tempActionBookingPrivatePlaneResultDataCopy.pBookingResult.wDeptFollwedCd, tempActionBookingPrivatePlaneResultDataCopy.pBookingResult.wStaffFollwedRid,
                    tempActionBookingPrivatePlaneResultDataCopy.pBookingResult.wStaffTelephone, tempActionBookingPrivatePlaneResultDataCopy.pBookingResult.wOwnerAuthTelephone, tempActionBookingPrivatePlaneResultDataCopy.pBookingResult.wDepositAmt);
            }
        }

        private async Task LoadBookingDetailsByTravelPackage(ActionBookingTravelPackageRt objTravelPackage) {
            UcStrCounterAndAccountVM.IsEditMode = true;
            await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(objTravelPackage.pBookingResult.wDebitCounterRid,
                objTravelPackage.pBookingResult.wReqCounterRid,
                objTravelPackage.pBookingResult.wReqAgentCodeIn, objTravelPackage.pBookingResult.wDebitAgentCodeIn,
                objTravelPackage.pBookingResult.wAsstBooker, objTravelPackage.pBookingResult.wAssBookerTel,
                objTravelPackage.pBookingResult.wReqCustomerRid, objTravelPackage.pBookingResult.wReqDepartment,
                objTravelPackage.pBookingResult.wReqUserRid,
                objTravelPackage.pBookingResult.wDebitCustomerRid, objTravelPackage.pBookingResult.wApprovalAgentCodeIn,
                objTravelPackage.pBookingResult.wAsstBookerEmail, objTravelPackage.pBookingResult.wDeptFollwedCd, objTravelPackage.pBookingResult.wStaffFollwedRid, objTravelPackage.pBookingResult.wStaffTelephone, objTravelPackage.pBookingResult.wOwnerAuthTelephone);

            UCDebitDateVM.wDebitDate = objTravelPackage.pBookingResult.wDebitDt;
            UCDebitDateVM.wExpenseDateTime = objTravelPackage.pBookingResult.wExpDt;
        }

        private async Task LoadBookingPrivatePlaneData() {
            try {
                IsBusy = true;

                await LoadBooking();
                List<Task> _taskList = new List<Task>();
                //_taskList.Add(Task.Factory.StartNew(() => LoadBooking()));   -- 加上這句的話，UcAgentVM 會 hang 機，具體原因會由 sum 兄幫忙找, 目前解決辦法為 移走 task..
                _taskList.Add(Task.Factory.StartNew(() => LoadAdditionalExpensesDetails(BookingPrivatePlaneResultData.wBookingRid)));
                _taskList.Add(Task.Factory.StartNew(() => LoadVoucher(BookingPrivatePlaneResultData.wBookingRid)));
                _taskList.Add(Task.Factory.StartNew(() => LoadPersonDetails(BookingPrivatePlaneResultData.wBookingRid)));
                _taskList.Add(Task.Factory.StartNew(() => LoadAllData()));
                Task.WaitAll(_taskList.ToArray());
            } finally {
                IsBusy = false;
            }

            SetEnablePanel();
            if (BookingResultData.RowID > 0) {
                IsVisAddMode = Visibility.Visible;
                TaskSheetLstRt.pRelatedRid = BookingResultData.RowID;
                TaskSheetLstRt.pRelatedType = "eBooking";
                ActionBookingPrivatePlaneResultData.pBookingResult.wGiftReasonCd = BookingResultData.wGiftReasonCd;
            }
        }

        private void LoadDropDown() {
            try {
                IsBusy = true;
                CurrencyLst = Helper.Utils.GetLookupList("CURRENCY");
                PaymentMethodLst = Helper.Utils.GetLookupList("PAYMENT_TYPE");
                PrivatePlaneStatusLst = Helper.Utils.GetLookupList("PRIVATE_PLANE_BOOKING_STATUS", true, false);
                CityList = Helper.Utils.GetLookupList("CITY");
                LanguageList = Helper.Utils.GetLookupList("SERVICE_LANG");
                GiftReasonLst = Helper.Utils.GetLookupList(CRMConstant.GiftReason);

                List<Task> _taskList = new List<Task>();
                _taskList.Add(Task.Factory.StartNew(() => LoadHotelList()));

                ObservableCollection<Option> supplierList = new ObservableCollection<Option>();
                supplierList.Add(new Option { Title = "TA" + " - " + "Travel Agency", Key = "TA" });
                supplierList.Add(new Option { Title = "HO" + " - " + "Hotel", Key = "HO" });
                SupplierLst = supplierList;

                _taskList.Add(Task.Factory.StartNew(() => LoadTravelAgency()));

                ObservableCollection<Option> wifiList = new ObservableCollection<Option>();
                wifiList.Add(new Option { Title = "Yes", Key = "Y" });
                wifiList.Add(new Option { Title = "No", Key = "N" });
                WifiLst = wifiList;

                ObservableCollection<Option> smokingList = new ObservableCollection<Option>();
                smokingList.Add(new Option { Title = "Yes", Key = "Y" });
                smokingList.Add(new Option { Title = "No", Key = "N" });
                SmokingNoSmokingList = smokingList;

                _taskList.Add(Task.Factory.StartNew(() => LoadAirportList()));
                Task.WaitAll(_taskList.ToArray());
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadHotelList() {
            ObservableCollection<Option> _hotelList = new ObservableCollection<Option>();
            var _rt = new BookingService.GetHotelRt() {
                pStatus = 'A',
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = 1,
                bPageSize = 999,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetHotel(_rt);

            _hotelList.Add(new Option { Title = string.Empty, Key = " " });
            if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {
                foreach (var result in _rp.wLst)
                    _hotelList.Add(new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString() });
            }
            HotelList = new ObservableCollection<Option>(from i in _hotelList orderby i.Title select i);
        }

        private void LoadPersonDetails(long wBookingRid) {
            if (wBookingRid > 0) {
                var _clientList = __repository.GetPassengerDetailsId(new BookingService.GetPassengerDetailsByBookingIdRt() { pBookingRid = wBookingRid, pwType = PASSENGER_TYPE.PRIVATE_PLANE, pwLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                if (_clientList.msg.Equals("OK") && _clientList.wRecordCount > 0) {
                    foreach (var p in _clientList.wLst) {
                        p.wPersonRole = SysInfo.mCRMDBLookup.Where(x => x.wType == "PERSON_ROLE" && x.wCode == p.wPersonRole.Trim()).FirstOrDefault()?.wTitle;
                    }
                    GetPassengerDetailsByBookingIdResult = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>(_clientList.wLst);
                }
            }
        }

        private void LoadPrivatePlaneBookingDetailData(GetBookingPrivatePlaneLstResult BookingPrivatePlaneResultData) {
            if (BookingPrivatePlaneResultData != null) {
                GetBookingPrivatePlaneLstResult _tmpResult = (ParamIn.bData as GetBookingPrivatePlaneLstResult);
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.RowID = _tmpResult.RowID;
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingRid = _tmpResult.wBookingRid;
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wStatus = _tmpResult.wStatus;
                BookingNumberTitle = ActionBookingPrivatePlaneResultData.pBookingResult.wRefNo = _tmpResult.wRefNo;

                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wOrderNo = _tmpResult.wOrderNo;
                PaymentMethod = _tmpResult.wPaymentMethod;
                if (!string.IsNullOrEmpty(_tmpResult.wSupplier)) {
                    if (_tmpResult.wSupplier.ToUpper().Trim() == "HOTEL" || _tmpResult.wSupplier.ToUpper().Trim() == "HO") {
                        SelectedSupplier = ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wSupplier = "HO";
                        ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wHotelRid = _tmpResult.wHotelRid;
                        ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wTravelAgencyRid = null;
                        CanShowAgencyList = false;
                        CanShowHotelList = true;
                        if (SupplierLst != null && SupplierLst.Count > 0 && SelectedSupplier != null) {
                            Supplier = SupplierLst.Where(obj => obj.Key == SelectedSupplier).FirstOrDefault();
                        }
                    } else {
                        SelectedSupplier = ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wSupplier = "TA";
                        ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wTravelAgencyRid = _tmpResult.wTravelAgencyRid;
                        ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wHotelRid = null;
                        CanShowHotelList = false;
                        CanShowAgencyList = true;
                        if (SupplierLst != null && SupplierLst.Count > 0 && SelectedSupplier != null) {
                            Supplier = SupplierLst.Where(obj => obj.Key == SelectedSupplier).FirstOrDefault();
                        }
                    }
                }
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wPlaneModel = _tmpResult.wPlaneModel;
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wSeatNo = _tmpResult.wSeatNo;

                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wReceiptNo = _tmpResult.wReceiptNo;
                if (!string.IsNullOrEmpty(_tmpResult.wIsSmoking))
                    ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wIsSmoking = _tmpResult.wIsSmoking.Trim();
                else
                    ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wIsSmoking = "N";

                if (!string.IsNullOrEmpty(_tmpResult.wHasWifi))
                    ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wHasWifi = _tmpResult.wHasWifi.Trim();
                else
                    ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wHasWifi = "N";

                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wServiceLang = _tmpResult.wServiceLang;

                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wNoOfServiceStaff = _tmpResult.wNoOfServiceStaff;
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wExpAmt = _tmpResult.wExpAmt;
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wCurrCode = _tmpResult.wCurrCode;

                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wExtraFee = _tmpResult.wExtraFee;
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wConfirmPassengerNo = _tmpResult.wConfirmPassengerNo;
                Quantity = !string.IsNullOrEmpty(ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wConfirmPassengerNo) ? Convert.ToInt32(ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wConfirmPassengerNo) : 0;
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wRemark = _tmpResult.wRemark;
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wChangeOrderCount = _tmpResult.wChangeOrderCount;

                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wIsUseBlackCard = _tmpResult.wIsUseBlackCard;
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wTotalCost = _tmpResult.wTotalCost;

                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingNo = _tmpResult.wBookingNo;
                ServiceLangNameText = !string.IsNullOrEmpty(ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wServiceLang) ? ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wServiceLang : string.Empty;
                if (_tmpResult.wBookingStatus != null && !string.IsNullOrEmpty(_tmpResult.wBookingStatus)) {
                    if (_tmpResult.wBookingStatus.ToUpper().Equals("C")) {
                        _oldValue = new Option() { Key = PRIVATE_PLANE_STATUS.COMPLETED, Title = "Completed" };
                        ChangeStatus = new Option() { Key = PRIVATE_PLANE_STATUS.CHANGE_ORDER, Title = "Change Order" };
                        ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus = PRIVATE_PLANE_STATUS.CHANGE_ORDER;
                    } else {
                        _oldValue = new Option() { Key = _tmpResult.wBookingStatus };
                        ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus = _tmpResult.wBookingStatus;
                    }
                }

                WBookingId = _tmpResult.wBookingRid;
                if (_tmpResult.wBookingRid >= 0)
                    TicketNo = "P" + _tmpResult.wBookingRid.ToString();
                PrivatePlaneBookingStatus = _tmpResult.wBookingStatus;
                TotalAmount = _tmpResult.wTotalAmt;

                UCDebitDateVM.UcUpdatedbyVM.wUpdByCName = _tmpResult.wUpdByCName;
                UCDebitDateVM.UcUpdatedbyVM.wUpdDt = _tmpResult.wUpdDt;
                UCDebitDateVM.UcUpdatedbyVM.wCreateDate = _tmpResult.wCrtDt;
                UCDebitDateVM.UcUpdatedbyVM.wCreatedByCName = _tmpResult.wCreatedByCName;
                UCDebitDateVM.UcUpdatedbyVM.IsShow = true;
                KeepOldPrivatePlaneBookingValues();
            }
        }

        private void LoadPrivatePlaneBookingDetailDataCopy(ActionBookingPrivatePlaneRt tempActionBookingPrivatePlaneResultDataCopy) {
            ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wOrderNo = tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wOrderNo;
            PaymentMethod = tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wPaymentMethod;
            if (!string.IsNullOrEmpty(tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wSupplier)) {
                if (tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wSupplier.ToUpper().Trim() == "HOTEL" || tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wSupplier.ToUpper().Trim() == "HO") {
                    SelectedSupplier = tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wSupplier = "HO";
                    ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wHotelRid = tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wHotelRid;
                    ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wTravelAgencyRid = null;
                    CanShowAgencyList = false;
                    CanShowHotelList = true;
                    if (SupplierLst != null && SupplierLst.Count > 0 && SelectedSupplier != null) {
                        Supplier = SupplierLst.Where(obj => obj.Key == SelectedSupplier).FirstOrDefault();
                    }
                } else {
                    SelectedSupplier = tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wSupplier = "TA";
                    ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wTravelAgencyRid = tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wTravelAgencyRid;
                    ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wHotelRid = null;
                    CanShowHotelList = false;
                    CanShowAgencyList = true;
                    if (SupplierLst != null && SupplierLst.Count > 0 && SelectedSupplier != null) {
                        Supplier = SupplierLst.Where(obj => obj.Key == SelectedSupplier).FirstOrDefault();
                    }
                }
            }
            TotalAmount = tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wTotalAmt;
            ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wPlaneModel = tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wPlaneModel;
            ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wSeatNo = tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wSeatNo;

            ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wReceiptNo = tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wReceiptNo;
            if (!string.IsNullOrEmpty(tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wIsSmoking))
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wIsSmoking = tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wIsSmoking.Trim();
            else
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wIsSmoking = "N";

            if (!string.IsNullOrEmpty(tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wHasWifi))
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wHasWifi = tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wHasWifi.Trim();
            else
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wHasWifi = "N";

            ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wServiceLang = tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wServiceLang;

            ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wNoOfServiceStaff = tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wNoOfServiceStaff;
            ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wExpAmt = tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wExpAmt;
            ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wCurrCode = tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wCurrCode;

            ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wExtraFee = tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wExtraFee;
            ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wConfirmPassengerNo = tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wConfirmPassengerNo;
            Quantity = !string.IsNullOrEmpty(tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wConfirmPassengerNo) ? Convert.ToInt32(tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wConfirmPassengerNo) : 0;
            ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wRemark = tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wRemark;
            ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wChangeOrderCount = tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wChangeOrderCount;

            ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wIsUseBlackCard = tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wIsUseBlackCard;
            ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wTotalCost = tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wTotalCost;

            ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingNo = tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wBookingNo;
            ServiceLangNameText = !string.IsNullOrEmpty(tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wServiceLang) ? tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wServiceLang : string.Empty;

        }

        private void LoadPrivatePlaneRouteViewModel(long pBookingPrivatePlaneRid) {
            if (!string.IsNullOrEmpty(BookingFlightTypeKey) && BookingFlightTypeKey == BookingFlightType.MULTI.ToString())    //BookingFlightType.MultiCity
                IsVisibileAddFlightBtn = true;
            GetPrivatePlaneRouteDtlLstRt _req = new GetPrivatePlaneRouteDtlLstRt() {
                bLangCd = LoginInfo.wUsrSysLang,
                pStatus = 'A',
                pBookingPrivatePlaneRid = pBookingPrivatePlaneRid,
                bIp = LoginInfo.wCurrentIp
            };
            GetPrivatePlaneRouteDtlLstRp _resp = __repository.GetPrivatePlaneRouteDtlLst(_req);
            if (_resp.msg == "OK") {
                if (_resp.wLst != null && _resp.wLst.Count() > 0)
                    CreateRouteList(_resp.wLst.ToList());
            } else
                CreaNewPrivatePlaneRoutes();

            __oldPrivatePlaneRouteList = PrivatePlaneRouteList.Select(x => {
                var item = new PrivatePlaneRouteModel();
                RollsMary.Share.Utils.CopyClassProperties(x, ref item);
                return item;
            }).ToList();
        }

        private void LoadPrivatePlaneRouteViewModelCopy(long pBookingPrivatePlaneRid) {
            if (!string.IsNullOrEmpty(BookingFlightTypeKey) && BookingFlightTypeKey == BookingFlightType.MULTI.ToString())    //BookingFlightType.MultiCity
                IsVisibileAddFlightBtn = true;
            GetPrivatePlaneRouteDtlLstRt _req = new GetPrivatePlaneRouteDtlLstRt() {
                bLangCd = LoginInfo.wUsrSysLang,
                pStatus = 'A',
                pBookingPrivatePlaneRid = pBookingPrivatePlaneRid,
                bIp = LoginInfo.wCurrentIp
            };
            GetPrivatePlaneRouteDtlLstRp _resp = __repository.GetPrivatePlaneRouteDtlLst(_req);
            if (_resp.msg == "OK") {
                if (_resp.wLst != null && _resp.wLst.Count() > 0)
                    CreaNewPrivatePlaneRoutesCopy(_resp.wLst.ToList());
            } else
                CreaNewPrivatePlaneRoutes();
        }

        private void LoadTravelAgency() {
            ObservableCollection<Option> travelAgencyList = new ObservableCollection<Option>();
            GetTravelAgencyListRp _u = __repository.GetTravelAgencyList(new GetTravelAgencyListRt() { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
            if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                foreach (GetTravelAgencyList_BookingResult result in _u.wLst.Where(obj => obj.wIsAirTic == 'Y'))
                    travelAgencyList.Add(new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString() });

                foreach (GetTravelAgencyList_BookingResult result in _u.wLst.Where(obj => obj.wIsPrivatePlane == 'Y'))
                    SupplierLst.Add(new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString() });
            }
            TravelAgencyLst = travelAgencyList;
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

        private void LoadVoucher(long pBookingRid) {
            GeteVoucherRp _eVoucherLst = __repository.GeteVoucher(new GeteVoucherRt() { pwBookingRid = pBookingRid, bIp = LoginInfo.wCurrentIp });
            if (_eVoucherLst.wRecordCount > 0) {
                LoadVocherLst(_eVoucherLst.wLst.ToList());
            } else {
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();
            }

            __oldVoucherLstData = VoucherLstData.Select(x => {
                var item = new SeteVoucherResult();
                RollsMary.Share.Utils.CopyClassProperties(x, ref item);
                return item;
            }).ToList();
        }

        private void LockUnLockFields(string status) {
            PrivatePlaneBookingStatus = status;
            UpdateUIbyBookingStatus();
            UpdateGridVisibilityHandler(status);
            ucAdditionalExpensesLstVM.IsVisibleAddAdditionalExpBtn = AdditionalExpGridStatusHandler.AddVisibility;
            ucAdditionalExpensesLstVM.IsVisibleDeleteAdditionalExpBtn = AdditionalExpGridStatusHandler.DeleteVisibility;
            ucAdditionalExpensesLstVM.IsVisibleEditAdditionalExpBtn = AdditionalExpGridStatusHandler.EditVisibility;

            #region Booking Related Expenses Transaction
            UcBookingRelatedExpTranVM.IsVisible = true;
            #endregion Booking Related Expenses Transaction
        }

        private void NumberValidationTextBox(object sender, TextCompositionEventArgs e) {
            Regex regex = new Regex("[^0-9]+");
            e.Handled = regex.IsMatch(e.Text);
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
            LoadAdditionalExpenseDetails(BookingResultData.RowID);
            SetAdditionalFee();
        }

        private void OnDeletePassengerInfoData(GetPassengerDetailsByBookingId_BookingResult pRecord) {
            List<SetPassengerDetailsResult> _passengerList = new List<SetPassengerDetailsResult>();
            if (ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult != null)
                _passengerList = ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult.ToList();
            if (ActionBookingPrivatePlaneResultData.pSetPassengerTravelDocResult == null)
                ActionBookingPrivatePlaneResultData.pSetPassengerTravelDocResult = new List<SetPassengerTravelDocResult>().ToArray();
            var _passengerTravelDocList = ActionBookingPrivatePlaneResultData.pSetPassengerTravelDocResult.ToList();
            //_passengerList.Remove(_passengerList.FirstOrDefault(r => r.wPassengerSeqNo == pRecord.wPassengerSeqNo));
            _passengerList.FindAll(r => r.wPassengerSeqNo == pRecord.wPassengerSeqNo).ForEach(x => x.wStatus = "T");
            _passengerList.FindAll(r => r.wPassengerSeqNo == pRecord.wPassengerSeqNo).ForEach(x => x.wPassengerBookingStatus = "DL");
            //GetPassengerDetailsByBookingIdResult.Remove(pRecord);
            int infoIndex = GetPassengerDetailsByBookingIdResult.IndexOf(pRecord);
            if (infoIndex > -1) {
                GetPassengerDetailsByBookingIdResult[infoIndex].wPassengerBookingStatus = "DL";
                GetPassengerDetailsByBookingIdResult[infoIndex].wStatus = "T";
            }
            if (_passengerTravelDocList != null && _passengerTravelDocList.Count > 0) {
                _passengerTravelDocList.Remove(_passengerTravelDocList.FirstOrDefault(r => r.wSeqNo == pRecord.wPassengerSeqNo));
            }
            ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult = _passengerList.ToArray();
            ActionBookingPrivatePlaneResultData.pSetPassengerTravelDocResult = _passengerTravelDocList.ToArray();
            UpdateBookingByPassengerActions();
            SetConfirmedNoOfPeople();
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
                if (ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult != null && !string.IsNullOrEmpty(_param.bRefNo) && ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wReceiptNo != _param.bRefNo)
                    ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wReceiptNo = _param.bRefNo;
                UcCashTransferVM.BookingRid = BookingResultData.RowID;
                await UcCashTransferVM.LoadData();
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveHeliBookingFirst);
            }
        }

        private void RefundActions() {
            if (MessageBox.Show(Lang.msg_ConfirmRefund, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                if (MessageBox.Show(Lang.Msg_RefundOrderAddAdditionExpConf, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                    AdditionalDetailsCmd(true);
                }
                //点击了退款不能再點擊改票
                if (Ext2ActionType == "CHANGEORDER") {
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                }
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus = PrivatePlaneBookingStatus = PRIVATE_PLANE_STATUS.REFUNDED;
                UCDebitDateVM.Status = PrivatePlaneBookingStatus;
                UCDebitDateVM.wCancelDate = RollsMary.Share.Utils.Now;
                UCDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
                UcStrCounterAndAccountVM.wDepositAmt = 0;
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                StatusText = GetStatusTextFromCode(PrivatePlaneBookingStatus);
                //LockUnLockFields(PrivatePlaneBookingStatus);
                UCDebitDateVM.IsCancelVisible = true;
                UCDebitDateVM.IsCancelDebitVisible = true;
                UCDebitDateVM.IsEnable = true;
            }
        }

        private void RemoveVoucher(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "VOUCHERLST");
            }
        }

        private void ResetControls() {
            IsBookingDetailCurrencyDisable = false;
        }

        private void SetAdditionalExpenseServiceCounter() {
            ActionBookingPrivatePlaneResultData.pAdditionalExpenses = SetAdditionalExpensesList();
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
                    objAdditionalExpensesResult.SetAdditionalExpenses.wReceiptNo = string.IsNullOrWhiteSpace(result.wReceiptNo) ? string.Empty : result.wReceiptNo;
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
                        objAdditionalExpensesResult.wSetBookingResult.wOtherReason = string.IsNullOrEmpty(result.wOtherReason) ? string.Empty : result.wOtherReason;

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
                            objAdditionalExpensesResult.wSetBookingResult.wCancelReasonCd = string.IsNullOrWhiteSpace(result.wCancelReason) ? string.Empty : result.wCancelReason;
                            objAdditionalExpensesResult.wSetBookingResult.wOtherReason = (string.IsNullOrWhiteSpace(result.wOtherReason) ? string.Empty : result.wOtherReason);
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
                            objVoucher.wLineGrp = string.IsNullOrWhiteSpace(item.wLineGrp) ? string.Empty : item.wLineGrp;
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
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wOwnerCode = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wOwnerCode) ? string.Empty : UcStrCounterAndAccountVM.wOwnerCode;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wDepartmentRequested = UcStrCounterAndAccountVM.wDepartmentRequested;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wReqStrCounter = UcStrCounterAndAccountVM.wReqStrCounter;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wStaffRequested = UcStrCounterAndAccountVM.wStaffRequested;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wStaffRequestedName = UcStrCounterAndAccountVM.wStaffRequestedName;

            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wAgentCode1 = UcStrCounterAndAccountVM.UcAgentVM.wAgentCode;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wAgentCode2 = UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wAgentCName1 = UcStrCounterAndAccountVM.UcAgentVM.wAgentCName;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wAgentCName2 = UcStrCounterAndAccountVM.UcAgentVM1.wAgentCName;

            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wDebitDate = DateTime.Now.Date;

            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wDeptFollwedCd = UcStrCounterAndAccountVM.wDeptFollwedCd;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wStaffTelephone = UcStrCounterAndAccountVM.wStaffTelephone;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wOwnerAuthTelephone = UcStrCounterAndAccountVM.wOwnerAuthTelephone;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wAsstBookerEmail = UcStrCounterAndAccountVM.wAsstBookerEmail;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wEventCodeRid = UcTravelPackageVM.wEventCodeRid;

            //AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wExpDt = UcExpenseDateTime.wDateTime;
        }

        private void SetAdditionalFee() {
            AdditionalFee = 0;
            if (ucAdditionalExpensesLstVM.AdditionalExpensesList != null && ucAdditionalExpensesLstVM.AdditionalExpensesList.Count > 0) {
                var _additionalExpensesLst = ucAdditionalExpensesLstVM.AdditionalExpensesList.Where(a => a.wBookingStatus.ToUpper().Equals("C") || a.wBookingStatus.ToUpper().Equals("P"));
                if (_additionalExpensesLst != null) {
                    AdditionalFee = _additionalExpensesLst.Sum(a => a.wTotalAmt);
                }
            }
        }

        private BookingService.SetBookingResult SetBookingDetailObject() {
            if (ActionBookingPrivatePlaneResultData.pBookingResult == null) {
                ActionBookingPrivatePlaneResultData.pBookingResult = new BookingService.SetBookingResult();
            }
            if (BookingPrivatePlaneResultData != null) {
                ActionBookingPrivatePlaneResultData.pBookingResult.RowID = BookingPrivatePlaneResultData.wBookingRid;
            }
            ActionBookingPrivatePlaneResultData.pBookingResult.wRefNo = this.BookingResultData?.wRefNo;
            ActionBookingPrivatePlaneResultData.pBookingResult.wGUID = Guid.NewGuid();
            ActionBookingPrivatePlaneResultData.pBookingResult.wBookingType = PASSENGER_TYPE.PRIVATE_PLANE;
            ActionBookingPrivatePlaneResultData.pBookingResult.wDebitCounterRid = Func.ConvertStringToInt64(UcStrCounterAndAccountVM.wDebitStrCounter);
            ActionBookingPrivatePlaneResultData.pBookingResult.wReqCounterRid = Func.ConvertStringToInt64(UcStrCounterAndAccountVM.wReqStrCounter);
            ActionBookingPrivatePlaneResultData.pBookingResult.wAgentCode = UcStrCounterAndAccountVM.UcAgentVM.wAgentCode;
            ActionBookingPrivatePlaneResultData.pBookingResult.wReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested;
            ActionBookingPrivatePlaneResultData.pBookingResult.wDebitAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount;
            ActionBookingPrivatePlaneResultData.pBookingResult.wApprovalAgentCodeIn = UcStrCounterAndAccountVM.wOwnerCode; // need to change Acount Owner/Authorizier - query how to get
            ActionBookingPrivatePlaneResultData.pBookingResult.wReqCustomerRid = Func.ConvertStringToInt64(UcStrCounterAndAccountVM.wClientRequested);
            ActionBookingPrivatePlaneResultData.pBookingResult.wDebitCustomerRid = Func.ConvertStringToInt64(UcStrCounterAndAccountVM.wDebitClientAccount);
            ActionBookingPrivatePlaneResultData.pBookingResult.wReqDepartment = UcStrCounterAndAccountVM.wDepartmentRequested;
            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wStaffRequested))
                ActionBookingPrivatePlaneResultData.pBookingResult.wReqUserRid = Func.ConvertStringToInt64(UcStrCounterAndAccountVM.wStaffRequested);
            else
                ActionBookingPrivatePlaneResultData.pBookingResult.wReqUserRid = 0;
            ActionBookingPrivatePlaneResultData.pBookingResult.wAsstBooker = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.ComboText) ? string.Empty : UcStrCounterAndAccountVM.ComboText; //UcStrCounterAndAccountVM.ComboText;
            ActionBookingPrivatePlaneResultData.pBookingResult.wAssBookerTel = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wAssistantBookerPhn) ? string.Empty : UcStrCounterAndAccountVM.wAssistantBookerPhn; //UcStrCounterAndAccountVM.wAssistantBookerPhn;
            ActionBookingPrivatePlaneResultData.pBookingResult.wCrtDt = RollsMary.Share.Utils.Now;
            ActionBookingPrivatePlaneResultData.pBookingResult.wCrtBy = base.UpdateUserRid ?? 0;
            ActionBookingPrivatePlaneResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
            ActionBookingPrivatePlaneResultData.pBookingResult.wUpdDt = RollsMary.Share.Utils.Now;
            ActionBookingPrivatePlaneResultData.pBookingResult.wDebitDt = (DateTime)UCDebitDateVM.wDebitDate;
            ActionBookingPrivatePlaneResultData.pBookingResult.wExpDt = (DateTime)UCDebitDateVM.wExpenseDateTime;
            ActionBookingPrivatePlaneResultData.pBookingResult.wOtherReason = string.Empty;
            if (new string[] { "RF", "CL" }.Contains(ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus.ToUpper())) {
                ActionBookingPrivatePlaneResultData.pBookingResult.wCancelDt = UCDebitDateVM.wCancelDate;
                ActionBookingPrivatePlaneResultData.pBookingResult.wCancelBy = LoginInfo.wUserRid;
                ActionBookingPrivatePlaneResultData.pBookingResult.wCancelReasonCd = UCDebitDateVM.wCancelReason;
                ActionBookingPrivatePlaneResultData.pBookingResult.wOtherReason = UCDebitDateVM.wOtherReason == null ? string.Empty : UCDebitDateVM.wOtherReason;
                if (ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus.ToUpper() == "RF") {
                    ActionBookingPrivatePlaneResultData.pBookingResult.wCancelDebitDt = (UCDebitDateVM.wCancelDebitDate).Equals(null) ? DateTime.Now.Date : UCDebitDateVM.wCancelDebitDate;
                }
            }
            ActionBookingPrivatePlaneResultData.pBookingResult.wUseTravelPkg = ((UcTravelPackageVM.IsUseTravelPackage)) ? 'Y' : 'N';
            ActionBookingPrivatePlaneResultData.pBookingResult.wTravePkgRid = (string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) || !UcTravelPackageVM.IsUseTravelPackage) ? -1 : Convert.ToInt64(UcTravelPackageVM.wTravePkgRid);
            ActionBookingPrivatePlaneResultData.pBookingResult.wEventCodeRid = ((UcTravelPackageVM.wEventCodeRid) == 0) ? 0 : UcTravelPackageVM.wEventCodeRid;

            ActionBookingPrivatePlaneResultData.pBookingResult.wDeptFollwedCd = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDeptFollwedCd) ? string.Empty : UcStrCounterAndAccountVM.wDeptFollwedCd;
            ActionBookingPrivatePlaneResultData.pBookingResult.wStaffTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wStaffTelephone) ? string.Empty : UcStrCounterAndAccountVM.wStaffTelephone;
            ActionBookingPrivatePlaneResultData.pBookingResult.wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? UcStrCounterAndAccountVM.wStaffFollwedRid : -1;
            ActionBookingPrivatePlaneResultData.pBookingResult.wAsstBookerEmail = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wAsstBookerEmail) ? string.Empty : UcStrCounterAndAccountVM.wAsstBookerEmail;
            ActionBookingPrivatePlaneResultData.pBookingResult.wOwnerAuthTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wOwnerAuthTelephone) ? string.Empty : UcStrCounterAndAccountVM.wOwnerAuthTelephone;
            ActionBookingPrivatePlaneResultData.pBookingResult.wDepositAmt = UcStrCounterAndAccountVM.wDepositAmt;
            ActionBookingPrivatePlaneResultData.pBookingResult.wDepositDebitDt = UcStrCounterAndAccountVM.wDepositDebitDate ?? DateTime.Today;
            ActionBookingPrivatePlaneResultData.pBookingResult.wBookingStatus = ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus;

            return ActionBookingPrivatePlaneResultData.pBookingResult;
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

        private void SetBookingPrivatePlaneActivityLogForDelete(GetBookingPrivatePlaneResult result) {
            if (result == null) {
                return;
            }
            string wCategory = string.Empty;
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel item in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "BOOKING_CATEGORY").ToList()) {
                    if (item.wTitle.ToUpper().Equals("FERRY BOOKING"))
                        wCategory = item.wCode;
                }
            }
            if (string.IsNullOrEmpty(wCategory)) {
                wCategory = "FERRY BOOKING";
            }
        }

        private void SetBookingPrivatePlaneDatailObject() {
            if (ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wRemark == null) {
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wRemark = string.Empty;
            }
            ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wTotalAmt = TotalAmount;

            if (ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wSupplier.ToUpper().Trim() == "HO" || ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wSupplier.ToUpper().Trim() == "HOTEL") {
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wTravelAgencyRid = null;
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wSupplier = "HO";
            } else {
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wSupplier = "TA";
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wHotelRid = null;
            }
            ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wPaymentMethod = PaymentMethod;
            ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wCrtDt = RollsMary.Share.Utils.Now;
            ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wCrtBy = base.UpdateUserRid ?? 0;
            //ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wUpdBy = (long)LoginInfo.wUserRid;
            ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wUpdBy = base.UpdateUserRid ?? 0;
            ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wUpdDt = RollsMary.Share.Utils.Now;

            if (string.IsNullOrEmpty(ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wOrderNo)) {
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wOrderNo = string.Empty;
            }
            if (string.IsNullOrEmpty(ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wPlaneModel)) {
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wPlaneModel = string.Empty;
            }
            if (string.IsNullOrEmpty(ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wSeatNo)) {
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wSeatNo = string.Empty;
            }

            //if (ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wCancelDt == null) {
            //    ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wCancelDt = DateTime.Now;
            //}
            if (ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wCancelReason == null) {
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wCancelReason = string.Empty;
            }
            ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wExtraFee = 0;
            if (ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wReceiptNo == null)
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wReceiptNo = string.Empty;

            if (ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wConfirmPassengerNo == null)
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wConfirmPassengerNo = "0";

            ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingType = BookingFlightTypeKey;

            if (!string.IsNullOrEmpty(UCDebitDateVM.wCancelReason))
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wCancelReason = UCDebitDateVM.wCancelReason;
            else
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wCancelReason = string.Empty;

            if (UCDebitDateVM.wCancelDate != null)
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wCancelDt = UCDebitDateVM.wCancelDate.GetValueOrDefault();
            else
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wCancelDt = RollsMary.Share.Utils.Now;
            ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wServiceLang = ServiceLangNameText;
        }

        private void SetConfirmedNoOfPeople() {
            if (GetPassengerDetailsByBookingIdResult != null && GetPassengerDetailsByBookingIdResult.Count > 0)
                Quantity = GetPassengerDetailsByBookingIdResult.Where(r => r.wStatus.ToUpper().Equals("A") || r.wPassengerBookingStatus.ToUpper().Equals("C")).Count();
            if (ActionBookingPrivatePlaneResultData != null && ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult != null)
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wConfirmPassengerNo = Quantity.ToString();
        }

        private void SetControlLockForCancelled() {
            //Booking Date
            UCDebitDateVM.IsEnable = true;
            if (BookingResultData != null) {
                UCDebitDateVM.wCancelDebitDate = BookingResultData.wCancelDebitDt.HasValue ? BookingResultData.wCancelDebitDt : DateTime.Now.Date;
                UCDebitDateVM.wCancelDate = BookingResultData.wCancelDt.HasValue ? BookingResultData.wCancelDt : DateTime.Now.Date;
            } else {
                UCDebitDateVM.wCancelDate = DateTime.Now.Date;
                UCDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
            }

            UCDebitDateVM.IsCancelReasonEnable = true;
            UCDebitDateVM.IsCancelVisible = true;
            UCDebitDateVM.IsDebitDateEnable = false;
            UCDebitDateVM.IsExpenseDateEnable = false;
            UCDebitDateVM.IsCancelDebitVisible = false;
            IsEnableCancelDate = false;
            UcTravelPackageVM.IsEnable = false;

            // Booking Details
            IsEnable = false;
            IsPaymentMethod_DC = false;
            IsEnableFlightDetail = false;
            IsReceiptShow = false;
            IsEnableOrderNo = false;
            IsEnableRemark = false;
            IsEnableConfirmQty = false;
            IsEnableCurrency = false;
            IsEnableDeptArrDateTime = false;
            IsEnableTotal = false;

            // All Grid
            IsGridEnable = false;
        }

        private void SetControlLockForChangeOrder() {
            IsEnableOrderNo = true;
            IsEnableRemark = true;
            IsEnable = true;
            IsEnableFlightDetail = true;
            IsReceiptShow = true;
            UcStrCounterAndAccountVM.IsEnable = false;
            IsBookingDetailCurrencyDisable = true;
            UcDateVM.IsEnable = false;
            IsEnableCancelDate = false;
            IsEnableConfirmQty = false;
            IsEnableCurrency = false;
            IsEnableDeptArrDateTime = true;
            IsEnableTotal = true;
        }

        private void SetControlLockForCompleted() {
            IsEnableOrderNo = true;
            IsEnableRemark = true;
            IsEnable = false;
            IsPaymentMethod_DC = false;
            IsEnableFlightDetail = false;
            IsReceiptShow = false;
            UcStrCounterAndAccountVM.IsEnable = false;
            UcDateVM.IsEnable = false;
            IsEnableCancelDate = false;
            IsEnableConfirmQty = false;
            IsEnableCurrency = false;
            IsEnableDeptArrDateTime = false;
            IsEnableTotal = false;
            UcTravelPackageVM.IsEnable = true;
        }

        private void SetControlLockForInProgress() {
            IsBookingDetailCurrencyDisable = true;
            IsEnableTotal = true;
        }

        private void SetControlLockForRefunded() {
            SetControlLockForCancelled();
            UCDebitDateVM.IsCancelDebitVisible = true;
            UCDebitDateVM.IsCancelVisible = true;
            UCDebitDateVM.IsCancelReasonEnable = true;
            UcTravelPackageVM.IsEnable = false;
        }

        private void SetControlLockForUnqualified() {
            SetControlLockForCancelled();
            UCDebitDateVM.IsCancelVisible = false;
            UCDebitDateVM.IsCancelDebitVisible = false;
        }

        private void SetDefaultValuesToSave() {
            // SET Default values if null found here to avoid DB execptions.

            if (string.IsNullOrEmpty(ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingNo))
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingNo = string.Empty;

            if (string.IsNullOrEmpty(ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wOrderNo))
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wOrderNo = string.Empty;

            if (string.IsNullOrEmpty(ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wPlaneModel))
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wPlaneModel = string.Empty;

            if (string.IsNullOrEmpty(ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wOrderNo))
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wOrderNo = string.Empty;

            if (string.IsNullOrEmpty(ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wIsSmoking))
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wIsSmoking = "N";

            if (string.IsNullOrEmpty(ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wServiceLang))
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wServiceLang = string.Empty;

            if (string.IsNullOrEmpty(ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wRemark))
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wRemark = string.Empty;

            if (string.IsNullOrEmpty(ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wSupplier))
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wSupplier = string.Empty;

            if (string.IsNullOrEmpty(ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wHasWifi))
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wHasWifi = "N";

            if (string.IsNullOrEmpty(ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wCurrCode))
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wCurrCode = "HKD";

            if (string.IsNullOrEmpty(ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wConfirmPassengerNo))
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wConfirmPassengerNo = "0";

            if (string.IsNullOrEmpty(ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus)) {
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus = PrivatePlaneBookingStatus = PRIVATE_PLANE_STATUS.IN_PROGRESS;
            }
        }

        private void SetEnablePanel() {
            if (!string.IsNullOrEmpty(ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus)) {
                if ((ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus.Equals(PRIVATE_PLANE_STATUS.CANCELLED) || (ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus.Equals(PRIVATE_PLANE_STATUS.UNQUALIFIED) && (ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus.Equals(PRIVATE_PLANE_STATUS.REFUNDED))))) {
                    IsGridEnable = false;
                } else {
                    IsGridEnable = true;
                }
            }
        }

        private void SetLockCommonControls() {
            //Service Counter Fields
            UcStrCounterAndAccountVM.IsEnable = true;
            UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false;
            UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true;
            UcStrCounterAndAccountVM.IsAccReqEnable = false;
            UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false;
            UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
            UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
            UcStrCounterAndAccountVM.IsClientReqEnable = true;
            UcStrCounterAndAccountVM.IsDebitClientEnable = false;
            UcStrCounterAndAccountVM.IsDeptReqEnable = true;
            UcStrCounterAndAccountVM.IsStaffReqEnable = false;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;

            // Booking Date fields
            UCDebitDateVM.IsEnable = false;
            UCDebitDateVM.IsExpenseDateEnable = false;
            UCDebitDateVM.IsDebitDateEnable = false;

            IsVisible = true;

            //Booking Details Fields
            IsEnable = false;
            IsPaymentMethod_DC = false;
            IsEnableFlightDetail = false;
            IsReceiptShow = false;
            IsEnableOrderNo = false;
            IsEnableRemark = false;
            IsEnableTotal = false;
            IsGridEnable = false;
            IsEnableConfirmQty = false;
            IsEnableCurrency = false;
            IsEnableDeptArrDateTime = false;
        }

        private void SetLockUnlockControlsForInProgress() {
            //Service Counter Fields
            UcStrCounterAndAccountVM.IsEnable = true;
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
            UCDebitDateVM.IsEnable = true;
            UCDebitDateVM.IsExpenseDateEnable = true;
            UCDebitDateVM.IsDebitDateEnable = true;

            //Booking Details Fields
            IsEnableCurrency = false;
            IsEnableOrderNo = true;
            IsEnableTotal = false;
            IsEnableRemark = true;
            IsEnableDeptArrDateTime = true;
            IsGridEnable = true;
            IsEnable = true;
            IsEnableFlightDetail = true;
            IsReceiptShow = true;
            UcStrCounterAndAccountVM.IsEnable = true;
            UCDebitDateVM.IsEnable = true;
        }

        private void SetPassengerData() {
            List<SetPassengerDetailsResult> _setPassengerDetailsLst = new List<SetPassengerDetailsResult>();
            if (GetPassengerDetailsByBookingIdResult == null)
                GetPassengerDetailsByBookingIdResult = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>();

            foreach (GetPassengerDetailsByBookingId_BookingResult result in GetPassengerDetailsByBookingIdResult) {
                SetPassengerDetailsResult _setPassengerDetailsResult = new SetPassengerDetailsResult();
                _setPassengerDetailsResult.RowID = result.RowID;
                _setPassengerDetailsResult.wBookingRid = result.wBookingRid;
                _setPassengerDetailsResult.wCheckInServiceBookingRid = result.wCheckInServiceBookingRid;
                _setPassengerDetailsResult.wAirTicketGroupBookingRid = result.wAirTicketGroupBookingRid;
                _setPassengerDetailsResult.wAirTicketBookingRid = result.wAirTicketBookingRid;
                _setPassengerDetailsResult.wClientTicketNo = result.wClientTicketNo;
                _setPassengerDetailsResult.wAirlineId = result.wAirlineId;
                _setPassengerDetailsResult.wDepartFlightNo = result.wDepartFlightNo;
                _setPassengerDetailsResult.wTakeOffDt = result.wTakeOffDt;
                _setPassengerDetailsResult.wDestination = result.wDestination;
                _setPassengerDetailsResult.wPrivatePlaneBookingId = result.wPrivatePlaneBookingId;
                _setPassengerDetailsResult.wClientBookingId = result.wClientBookingId;
                _setPassengerDetailsResult.wRequesterAcc = result.wRequesterAcc;
                _setPassengerDetailsResult.wPersonRid = result.wPersonRid;
                _setPassengerDetailsResult.wPersonTravelDocRid = result.wPersonTravelDocRid;
                _setPassengerDetailsResult.wRemark = result.wRemark;
                _setPassengerDetailsResult.wStatus = result.wStatus;
                _setPassengerDetailsResult.wCrtBy = result.wCrtBy;
                _setPassengerDetailsResult.wCrtDt = result.wCrtDt;
                _setPassengerDetailsResult.wUpdDt = result.wUpdDt;
                _setPassengerDetailsResult.wUpdBy = result.wUpdBy;
                _setPassengerDetailsResult.wType = result.wType;
                _setPassengerDetailsResult.wIsValidDateLessThanSixMnth = result.wIsValidDateLessThanSixMnth;
                _setPassengerDetailsResult.wOtherReason = result.wOtherReason == null ? string.Empty : result.wOtherReason;
                _setPassengerDetailsResult.wIsWaiting = 'N';
                _setPassengerDetailsResult.wRefRid = result.wRefRid;
                _setPassengerDetailsResult.wPassengerSeqNo = result.wPassengerSeqNo;
                _setPassengerDetailsResult.wPassengerBookingStatus = result.wPassengerBookingStatus;
                _setPassengerDetailsResult.wRouteRid = -1;
                _setPassengerDetailsResult.wOrderNo = string.Empty;
                _setPassengerDetailsLst.Add(_setPassengerDetailsResult);
            }
            ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult = _setPassengerDetailsLst.ToArray();
        }

        private void SetPassengerDefauldValues() {
            if (ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult != null && ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult.Count() > 0) {
                for (int i = 0; i < ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult.Length; i++) {
                    ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult[i].wAirlineId = "-1";
                    ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult[i].wAirTicketBookingRid = 0;
                    ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult[i].wAirTicketGroupBookingRid = 0;
                    if (ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult[i].wBookingRid == 0)
                        ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult[i].wBookingRid = 0;
                    ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult[i].wCheckInServiceBookingRid = 0;
                    ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult[i].wClientBookingId = 0;
                    ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult[i].wClientTicketNo = "";
                    ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult[i].wDepartFlightNo = "";
                    ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult[i].wDestination = "";
                    ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult[i].wPrivatePlaneBookingId = -1;
                    if (string.IsNullOrEmpty(ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult[i].wRemark))
                        ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult[i].wRemark = "";
                    //ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult[i].wRequesterAcc = 0;
                    if (string.IsNullOrEmpty(ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult[i].wStatus))
                        ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult[i].wStatus = "";
                    ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult[i].wTakeOffDt = RollsMary.Share.Utils.Now;
                    ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult[i].wIsValidDateLessThanSixMnth = 'N';
                    ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult[i].wRouteRid = -1;
                    ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult[i].wIsWaiting = 'N';
                    ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult[i].wOtherReason = string.Empty;
                    ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult[i].wOrderNo = string.Empty;
                }
            }
        }

        /// <summary>
        /// 設置小單狀態為 p 的情況下跟大單一起完成，或者取消
        /// </summary>
        /// <param name="passengerBookingStatus"></param>
        private void SetPassengerDetailsStatus(string passengerBookingStatus) {
            if (GetPassengerDetailsByBookingIdResult != null)
                GetPassengerDetailsByBookingIdResult.Where(p => p.wPassengerBookingStatus == "P").ToList().ForEach(r => r.wPassengerBookingStatus = passengerBookingStatus);
        }

        private void SetPrivatPlaneBookingDetails(GetBookingPrivatePlaneResult result) {
            if (result != null) {
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.RowID = result.RowID;
                if (result.wBookingStatus == "C")
                    ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus = "RF";
                else
                    ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus = "CL";

                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wIsUseBlackCard = 'N';
                //ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wUpdBy = LoginInfo.wUserRid.GetValueOrDefault();
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wUpdBy = base.UpdateUserRid ?? 0;
            }
        }

        private void ShowAddionalExpInProgressMsg(bool pDisplayMsg = false) {
            if (ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus == "C" && ucAdditionalExpensesLstVM != null && ucAdditionalExpensesLstVM.AdditionalExpensesList != null && ucAdditionalExpensesLstVM.AdditionalExpensesList.Count > 0) {
                List<AdditionalExpensesDetails> _additionalExpensesList = ucAdditionalExpensesLstVM.AdditionalExpensesList.ToList().FindAll(x => x.wBookingStatus == "P");
                if (_additionalExpensesList != null && _additionalExpensesList.Count > 0) {
                    if (pDisplayMsg)
                        ShowMessage(DialogType.Information, string.Format(Lang.Msg_AdditionalExpensesInInProgress, _additionalExpensesList.Count));
                    else
                        AddionalExpInProgressMsg = string.Format(Lang.Msg_AdditionalExpensesInInProgress, _additionalExpensesList.Count);
                } else
                    AddionalExpInProgressMsg = string.Empty;
            } else
                AddionalExpInProgressMsg = string.Empty;
        }

        private void StatusUpdate(string Status) {
            // Grid Visibility Common Code
            UpdateGridVisibilityHandler(Status);

            if (!string.IsNullOrEmpty(Status)) {
                switch (Status.ToUpper()) {
                    case "IN PROGRESS":
                    case "P":
                        SetLockUnlockControlsForInProgress();
                        IsAdditionalEnable = true;
                        break;

                    case "COMPLETED":
                    case "C":
                        //Service Counter Fields
                        UcStrCounterAndAccountVM.IsEnable = true;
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
                        UCDebitDateVM.IsEnable = false;
                        UCDebitDateVM.IsExpenseDateEnable = false;
                        UCDebitDateVM.IsDebitDateEnable = false;

                        //Booking Details Fields
                        IsEnable = false;
                        IsPaymentMethod_DC = false;
                        IsEnableFlightDetail = false;
                        IsReceiptShow = false;
                        IsEnableOrderNo = true;
                        IsEnableRemark = true;
                        IsEnableTotal = false;
                        IsGridEnable = true;
                        IsEnableDeptArrDateTime = false;
                        IsAdditionalEnable = true;
                        break;

                    case "CANCELLED":
                    case "CL":
                        IsVisible = true;
                        SetLockCommonControls();
                        SetControlLockForCancelled();
                        IsAdditionalEnable = true;
                        break;

                    case "REFUNDED":
                    case "RF":
                        SetLockCommonControls();
                        SetControlLockForRefunded();
                        IsAdditionalEnable = true;
                        break;

                    case "UNQUALIFIED":
                    case "UQ":
                        SetLockCommonControls();
                        SetControlLockForUnqualified();
                        IsAdditionalEnable = true;
                        break;

                    case "CHANGE ORDER":
                    case "CO":
                        SetLockUnlockControlsForInProgress();
                        // Booking Date fields
                        UCDebitDateVM.IsEnable = false;
                        UCDebitDateVM.IsExpenseDateEnable = false;
                        UCDebitDateVM.IsDebitDateEnable = false;
                        UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                        IsAdditionalEnable = true;
                        break;

                    case "DELETE":
                    case "DL":
                        IsucCounterEnable = false;
                        IsBookingEnable = false;
                        IsFlightEnable = false;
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
            if (GetPassengerDetailsByBookingIdResult != null && GetPassengerDetailsByBookingIdResult.Count > 0) {
                if (GetPassengerDetailsByBookingIdResult.Where(y => y.wStatus == "A") != null && GetPassengerDetailsByBookingIdResult.ToList().FindAll(x => x.wPassengerBookingStatus == "RF" && x.wStatus == "A") != null && GetPassengerDetailsByBookingIdResult.Where(y => y.wStatus == "A").Count() == GetPassengerDetailsByBookingIdResult.Where(x => x.wPassengerBookingStatus == "RF" && x.wStatus == "A").Count()) {
                    RefundActions();
                }
            }
        }

        private void UpdateUIbyBookingStatus() {
            switch (PrivatePlaneBookingStatus) {
                case PRIVATE_PLANE_STATUS.IN_PROGRESS:
                    SetControlLockForInProgress();
                    break;

                case PRIVATE_PLANE_STATUS.COMPLETED:
                    SetControlLockForCompleted();
                    break;

                case PRIVATE_PLANE_STATUS.CANCELLED:
                    SetControlLockForCancelled();
                    break;

                case PRIVATE_PLANE_STATUS.UNQUALIFIED:
                    SetControlLockForUnqualified();
                    break;

                case PRIVATE_PLANE_STATUS.REFUNDED:
                    SetControlLockForRefunded();
                    break;

                case PRIVATE_PLANE_STATUS.CHANGE_ORDER:
                    SetControlLockForChangeOrder();
                    break;

                default:
                    SetControlLockForInProgress();
                    break;
            }
        }

        private void UpdateUnitPrice() {
            if (this.RouteRID == 0)
                return;
            GetTicketPricingRt _rt = new GetTicketPricingRt() {
                pStatus = 'N',
                pVehicleType = "HELI",
                pRouteId = this.RouteRID,
                bPageNum = 1,
                bPageSize = 999,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            GetTicketPricingRp _u = __repository.GetTicketPricing(_rt);
            GetTicketPricingResult result = null;
            if (UcDateVM != null && UcDateVM.wDate != null) {
                result = _u.wLst.FirstOrDefault(obj => UcDateVM.wDate.Value >= obj.wStartDt && UcDateVM.wDate.Value <= obj.wEndDt);
            }
            if (result != null) {
                this.UnitPrice = result.wAmount;
            } else {
                this.UnitPrice = 0;
            }
        }

        private bool ValidateBooking() {
            // validation for booking and private plane booking details
            if (!ValidateCommonBookingObject()) {
                return false;
            } else if (!ValidatePrivatePlaneBookingObject()) {
                return false;
            }
            return true;
        }

        private bool ValidateCommonBookingObject() {
            if (!ValidateAutoComplete()) return false;
            if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDebitStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingPrivatePlane, " " + Lang.wDebitServiceCounter)));
                return false;
            } else if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wReqStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingPrivatePlane, " " + Lang.wStrCntRequestedForBooking)));
                return false;
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingPrivatePlane, " " + Lang.wAccountRequest)));
                return false;
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingPrivatePlane, " " + Lang.wDebitAccount)));
                return false;
            }
            //确认消费时要check確認戶主/授權人
            if (ActionBookingPrivatePlaneResultData?.pBookingPrivatePlaneResult?.wBookingStatus == "C" && UcStrCounterAndAccountVM.UcAgentVM.AgentData?.wType == "AGENT" && string.IsNullOrEmpty(UcStrCounterAndAccountVM.cmbOwnerText)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingPrivatePlane, " " + Lang.wAccOwnerAuthorizer)));
                return false;
            }
            string tempStatus = ActionBookingPrivatePlaneResultData?.pBookingPrivatePlaneResult?.wBookingStatus ?? "P";
            if (tempStatus != "P" && tempStatus != "RF" && tempStatus != "CL" && tempStatus != "UQ") {
                if (string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDepartmentRequested) || UcStrCounterAndAccountVM.wDepartmentRequested.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingPrivatePlane, " " + Lang.wDepReqForBooking)));
                    return false;
                } else if (UCDebitDateVM.wExpenseDateTime == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingPrivatePlane, " " + Lang.txtExpenseDateTime)));
                    return false;
                } else if (UCDebitDateVM.wDebitDate == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingPrivatePlane, " " + Lang.txtDebitDate)));
                    return false;
                } else if ((!((!string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) ? Convert.ToInt64(UcTravelPackageVM.wTravePkgRid) : 0) > 0) && UcTravelPackageVM.IsUseTravelPackage)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingPrivatePlane, " " + Lang.wTravelPackage)));
                    return false;
                }

                if (PaymentMethod == "GC" && tempStatus != "" && UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingPrivatePlane, " " + Lang.wStaffReqForBooking)));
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
            if (Supplier == null) {
                if (!string.IsNullOrWhiteSpace(SupplierName) && SupplierLst != null && SupplierLst.Count > 0) {
                    if (SupplierLst.Where(obj => obj.Title == SupplierName).ToList().Count == 0) {
                        SupplierName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                        return false;
                    } else {
                        Supplier = SupplierLst.Where(dl => dl.Title == SupplierName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(SupplierName) && (SupplierLst == null || SupplierLst.Count == 0)) {
                    SupplierName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                    return false;
                }
            }
            //酒店供應商
            if (SelectedHotelSupplier == null) {
                if (!string.IsNullOrWhiteSpace(HotelSupplierName) && HotelList != null && HotelList.Count > 0) {
                    if (HotelList.Where(obj => obj.Title == HotelSupplierName).ToList().Count == 0) {
                        HotelSupplierName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                        return false;
                    } else {
                        SelectedHotelSupplier = HotelList.Where(dl => dl.Title == HotelSupplierName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(HotelSupplierName) && (HotelList == null || HotelList.Count == 0)) {
                    HotelSupplierName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                    return false;
                }
            }
            //旅遊供應商
            if (SelectedTravelSupplier == null) {
                if (!string.IsNullOrWhiteSpace(TravelSupplierName) && TravelAgencyLst != null && TravelAgencyLst.Count > 0) {
                    if (TravelAgencyLst.Where(obj => obj.Title == TravelSupplierName).ToList().Count == 0) {
                        TravelSupplierName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                        return false;
                    } else {
                        SelectedTravelSupplier = TravelAgencyLst.Where(dl => dl.Title == TravelSupplierName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(TravelSupplierName) && (TravelAgencyLst == null || TravelAgencyLst.Count == 0)) {
                    TravelSupplierName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                    return false;
                }
            }
            //航程
            for (int i = 0; i < PrivatePlaneRouteList.Count; i++) {
                //出發機場
                if (PrivatePlaneRouteList[i].DepartureAirport == null) {
                    if (!string.IsNullOrWhiteSpace(PrivatePlaneRouteList[i].DepartureAirportName) && __airportLst != null && __airportLst.Count > 0) {
                        if (__airportLst.Where(obj => obj.Title == PrivatePlaneRouteList[i].DepartureAirportName).ToList().Count == 0) {
                            PrivatePlaneRouteList[i].DepartureAirportName = string.Empty;
                            ShowMessage(DialogType.Warning, Lang.msgDepartureAirportError);
                            return false;
                        } else {
                            PrivatePlaneRouteList[i].DepartureAirport = __airportLst.Where(dl => dl.Title == PrivatePlaneRouteList[i].DepartureAirportName).FirstOrDefault();
                        }
                    } else if (!string.IsNullOrWhiteSpace(PrivatePlaneRouteList[i].DepartureAirportName) && (__airportLst == null || __airportLst.Count == 0)) {
                        PrivatePlaneRouteList[i].DepartureAirportName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgDepartureAirportError);
                        return false;
                    }
                }
                //抵達機場
                if (PrivatePlaneRouteList[i].ArrivalAirport == null) {
                    if (!string.IsNullOrWhiteSpace(PrivatePlaneRouteList[i].ArrivalAirportName) && __airportLst != null && __airportLst.Count > 0) {
                        if (__airportLst.Where(obj => obj.Title == PrivatePlaneRouteList[i].ArrivalAirportName).ToList().Count == 0) {
                            PrivatePlaneRouteList[i].ArrivalAirportName = string.Empty;
                            ShowMessage(DialogType.Warning, Lang.msgArrivalAirportError);
                            return false;
                        } else {
                            PrivatePlaneRouteList[i].ArrivalAirport = __airportLst.Where(dl => dl.Title == PrivatePlaneRouteList[i].ArrivalAirportName).FirstOrDefault();
                        }
                    } else if (!string.IsNullOrWhiteSpace(PrivatePlaneRouteList[i].ArrivalAirportName) && (__airportLst == null || __airportLst.Count == 0)) {
                        PrivatePlaneRouteList[i].ArrivalAirportName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgArrivalAirportError);
                        return false;
                    }
                }
            }

            return true;
        }

        private bool ValidatePrivatePlaneBookingObject() {
            //if payment method is "GC": //Gifts from company
            // and "DA": //Debit
            // and "ST-CASH" : //Sun Travel-Cash
            // and "ST-AP": //Sun Travel-Alipay
            // and "ST-BT": //Sun Travel-Bank Transfer
            // and "ST-CC": //Sun Travel-Credit Card in account then it is requried.
            if (ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wPaymentMethod == "GC"
                && ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wPaymentMethod == "DA"
                && ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wPaymentMethod == "ST-CASH"
                && ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wPaymentMethod == "ST-AP"
                && ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wPaymentMethod == "ST-BT"
                && ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wPaymentMethod == "ST-CC"
                && ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wExpAmt <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingPrivatePlane, " " + Lang.wExpAmt)));
                return false;
            }
            string tempStatus = ActionBookingPrivatePlaneResultData?.pBookingPrivatePlaneResult?.wBookingStatus ?? "P";
            if (tempStatus != "P" && tempStatus != "RF" && tempStatus != "CL" && tempStatus != "UQ") {
                if (string.IsNullOrEmpty(ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wPaymentMethod) || ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wPaymentMethod.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgPaymentMethodError));
                    return false;
                } else if (string.IsNullOrWhiteSpace(BookingFlightTypeKey)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgBookingTypeError));
                    return false;
                }
            }
            if (!UCDebitDateVM.ValidateCancelStatus(ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus, Lang.wBookingPrivatePlane)) {
                return false;
            }

            // SET default values to save the object.
            SetDefaultValuesToSave();
            return true;
        }

        private bool ValidateRoutes() {
            bool _return = true;
            SetPrivatePlaneRouteDtlResult _setResult = null;
            List<SetPrivatePlaneRouteDtlResult> _setResultList = new List<SetPrivatePlaneRouteDtlResult>();
            foreach (PrivatePlaneRouteModel item in PrivatePlaneRouteList) {
                if (item.ArrivalAirport != null && !string.IsNullOrWhiteSpace(item.ArrivalAirport.Key)) {
                    item.PrivatePlaneRoute.wArrivalAirportRid = Convert.ToInt64(item.ArrivalAirport.Key);
                } else {
                    item.PrivatePlaneRoute.wArrivalAirportRid = 0;
                }
                if (item.DepartureAirport != null && !string.IsNullOrWhiteSpace(item.DepartureAirport.Key)) {
                    item.PrivatePlaneRoute.wDepartureAirportRid = Convert.ToInt64(item.DepartureAirport.Key);
                } else {
                    item.PrivatePlaneRoute.wDepartureAirportRid = 0;
                }
                if (item.City != null && !string.IsNullOrWhiteSpace(item.City.Key))
                    item.PrivatePlaneRoute.wCityCd = item.City.Key;
                string tempStatus = ActionBookingPrivatePlaneResultData?.pBookingPrivatePlaneResult?.wBookingStatus ?? "P";
                if (tempStatus != "P" && tempStatus != "CL" && tempStatus != "RF" && tempStatus != "UQ") {
                    //if (string.IsNullOrWhiteSpace(item.PrivatePlaneRoute.wCityCd)) {
                    //    ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.wBookingPrivatePlane, " " + Lang.msgDepartureCityError)));
                    //    _return = false;
                    //    break;
                    //} else
                    if (item.PrivatePlaneRoute.wArrivalAirportRid < 1) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingPrivatePlane, " " + Lang.wArrivalAirport)));
                        _return = false;
                        break;
                    } else if (item.PrivatePlaneRoute.wDepartureAirportRid < 1) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingPrivatePlane, " " + Lang.wDepartureAirport)));
                        _return = false;
                        break;
                    }
                }
                if (item.PrivatePlaneRoute.wDepartureAirportRid != 0 && item.PrivatePlaneRoute.wArrivalAirportRid != 0 && item.PrivatePlaneRoute.wDepartureAirportRid == item.PrivatePlaneRoute.wArrivalAirportRid) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgFieldACannotMatchFieldB, string.Concat(Lang.wBookingPrivatePlane, Lang.wArrivalAirport), string.Concat(Lang.wDepartureAirport)));
                    _return = false;
                    break;
                }
                //else if (item.UcDepartureDateTime.wDateTime.HasValue && item.UcArrivalDateTime.wDateTime.HasValue && item.UcDepartureDateTime.wDateTime >= item.UcArrivalDateTime.wDateTime) {
                //    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgFieldATimeLessThanFieldBTime, string.Concat(Lang.wBookingPrivatePlane, Lang.wArrivalTime), string.Concat(Lang.wDepartureDateTime)));
                //    _return = false;
                //    break;
                //}
                if (ServiceLangNameText.Length > 30) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgLanguageLengthError));
                    _return = false;
                    break;
                }
                _setResult = new BookingService.SetPrivatePlaneRouteDtlResult();
                _setResult.RowID = item.PrivatePlaneRoute.RowID;
                _setResult.wArrivalAirportRid = item.PrivatePlaneRoute.wArrivalAirportRid;
                _setResult.wArrivalDt = item.ArrivalDateTime;
                _setResult.wDepartureAirportRid = item.PrivatePlaneRoute.wDepartureAirportRid;
                _setResult.wLine = item.PrivatePlaneRoute.wLine;
                _setResult.wStatus = item.PrivatePlaneRoute.wStatus;
                _setResult.wTakeOffDt = item.DepartureDateTime;
                _setResult.wCityCd = item.PrivatePlaneRoute.wCityCd;
                _setResult.wBookingPrivatePlaneRid = BookingPrivatePlaneResultData.RowID;
                _setResult.wCrtBy = LoginInfo.wUserRid.GetValueOrDefault();
                //_setResult.wUpdBy = LoginInfo.wUserRid.GetValueOrDefault();
                _setResult.wUpdBy = base.UpdateUserRid ?? 0;
                _setResult.wCrtDt = _setResult.wUpdDt = RollsMary.Share.Utils.Now;
                _setResult.wStatus = 'A';
                _setResult.wIsReturn = item.PrivatePlaneRoute.wIsReturn == 'Y' ? 'Y' : 'N';
                _setResult.RecordState = item.PrivatePlaneRoute.RowID > 0 ? "U" : "I";
                _setResultList.Add(_setResult);
            }
            if (_return)
                ActionBookingPrivatePlaneResultData.pSetPrivatePlaneRouteDtlResult = _setResultList.ToArray();
            return _return;
        }
        #endregion PRIVATE FUNCTIONS

        #region PUBLIC FUNCTIONS
        public void SetDefualtValue(ActionBookingPrivatePlaneRt rt) {
            string tempStatus = rt.pBookingPrivatePlaneResult?.wBookingStatus ?? "P";
            if (tempStatus == "P" || tempStatus == "CL" || tempStatus == "RF" || tempStatus == "UQ") {
                rt.pBookingResult.wReqDepartment = (rt.pBookingResult.wReqDepartment = rt.pBookingResult.wReqDepartment ?? "") == "" ? "0" : rt.pBookingResult.wReqDepartment;
                rt.pBookingPrivatePlaneResult.wPaymentMethod = (rt.pBookingPrivatePlaneResult.wPaymentMethod = rt.pBookingPrivatePlaneResult.wPaymentMethod ?? "DA") == "" ? "DA" : rt.pBookingPrivatePlaneResult.wPaymentMethod;
                rt.pBookingPrivatePlaneResult.wBookingType = (rt.pBookingPrivatePlaneResult.wBookingType = rt.pBookingPrivatePlaneResult.wBookingType ?? "ONEWAY") == "" ? "ONEWAY" : rt.pBookingPrivatePlaneResult.wBookingType;
                if (rt.pSetPrivatePlaneRouteDtlResult != null) {
                    for (int i = 0; i < rt.pSetPrivatePlaneRouteDtlResult.Length; i++) {
                        if (string.IsNullOrEmpty(rt.pSetPrivatePlaneRouteDtlResult[i].wCityCd)) {
                            rt.pSetPrivatePlaneRouteDtlResult[i].wCityCd = string.Empty;
                        }
                    }
                }
            }
        }
        #endregion PUBLIC FUNCTIONS
    }
}