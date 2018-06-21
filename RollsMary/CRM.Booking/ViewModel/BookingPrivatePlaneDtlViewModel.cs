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

    public class BookingPrivatePlaneDtlViewModel : BookingBase {
        #region CLEANUP
        //Cleanup Action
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
            if (__ucTaskSheetLstVM != null) {
                __ucTaskSheetLstVM.PropertyChanged -= UcTaskSheetLstVM_PropertyChanged;
                __ucTaskSheetLstVM.Cleanup();
                __ucTaskSheetLstVM = null;
            }
            if (__ucTravelPackageVM != null) {
                __ucTravelPackageVM.Cleanup();
            }
            #region Booking Related Expenses Transaction
            if (__ucBookingRelatedExpTranLstVM != null) {
                __ucBookingRelatedExpTranLstVM.PropertyChanged -= UcBookingRelatedExpTranLstVM_PropertyChanged;
                __ucBookingRelatedExpTranLstVM.Cleanup();
                __ucBookingRelatedExpTranLstVM = null;
            }
            #endregion Booking Related Expenses Transaction

            if (__ucAdditionalExpensesLstVM != null)
                __ucAdditionalExpensesLstVM.PropertyChanged -= UcAdditionalExpensesLstVM_PropertyChanged;

            if (__ucDocumentLstVM != null)
                __ucDocumentLstVM.PropertyChanged -= UcDocumentLstVM_PropertyChanged;

            if (__ucCashTransferVM != null) {
                __ucCashTransferVM.PropertyChanged -= UcCashTransferVM_PropertyChanged;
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
        private bool __isUpdate;
        private SetBookingResult __oldBookingResultData;
        private GetBookingPrivatePlaneResult __oldBookingPrivatePlaneData;
        private List<SeteVoucherResult> __oldVoucherLst;
        private List<PrivatePlaneRouteModel> __oldPrivatePlaneRouteLst;
        private IBookingRepository __repository;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __original_Status = string.Empty;
        private bool __isClickChangeOrder = false;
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

        private ActionBookingPrivatePlaneRt __actionBookingPrivatePlaneResultData;
        public ActionBookingPrivatePlaneRt ActionBookingPrivatePlaneResultData {
            get { return __actionBookingPrivatePlaneResultData; }
            set { Set(() => ActionBookingPrivatePlaneResultData, ref __actionBookingPrivatePlaneResultData, value); }
        }

        private AdditionalExpensesModel __additionalExpensesDtl;
        public AdditionalExpensesModel AdditionalExpensesDtl {
            get { return __additionalExpensesDtl; }
            set { Set(() => AdditionalExpensesDtl, ref __additionalExpensesDtl, value); }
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

        private bool __isBookingDetailCurrencyDisable;
        public bool IsBookingDetailCurrencyDisable {
            get { return __isBookingDetailCurrencyDisable; }
            set { Set(() => IsBookingDetailCurrencyDisable, ref __isBookingDetailCurrencyDisable, value); }
        }

        private bool __isBookingEnable = true;
        public bool IsBookingEnable {
            get { return __isBookingEnable; }
            set { Set(() => IsBookingEnable, ref __isBookingEnable, value); }
        }

        private bool __isChangeOrder;
        public bool IsChangeOrder {
            get { return __isChangeOrder; }
            set { Set(() => IsChangeOrder, ref __isChangeOrder, value); }
        }

        private bool __isClientEnable = true;
        public bool IsClientEnable {
            get { return __isClientEnable; }
            set { Set(() => IsClientEnable, ref __isClientEnable, value); }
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

        private bool __isPaymentMethod_DC = true;
        public bool IsPaymentMethod_DC {
            get { return __isPaymentMethod_DC; }
            set { Set(() => IsPaymentMethod_DC, ref __isPaymentMethod_DC, value); }
        }

        private bool __isEnableCancelDate;
        public bool IsEnableCancelDate {
            get { return __isEnableCancelDate; }
            set { Set(() => IsEnableCancelDate, ref __isEnableCancelDate, value); }
        }

        private bool __isEnableDeptArrDateTime;
        public bool IsEnableDeptArrDateTime {
            get { return __isEnableDeptArrDateTime; }
            set { Set(() => IsEnableDeptArrDateTime, ref __isEnableDeptArrDateTime, value); }
        }

        private bool __isEnableFlightDetail;
        public bool IsEnableFlightDetail {
            get { return __isEnableFlightDetail; }
            set { Set(() => IsEnableFlightDetail, ref __isEnableFlightDetail, value); }
        }

        private bool __isEnableTotal;
        public bool IsEnableTotal {
            get { return __isEnableTotal; }
            set { Set(() => IsEnableTotal, ref __isEnableTotal, value); }
        }

        private bool __isFlightEnable = true;
        public bool IsFlightEnable {
            get { return __isFlightEnable; }
            set { Set(() => IsFlightEnable, ref __isFlightEnable, value); }
        }

        private bool __isGridEnable = true;
        public bool IsGridEnable {
            get { return __isGridEnable; }
            set { Set(() => IsGridEnable, ref __isGridEnable, value); }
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

        private bool __isucCounterEnable = true;
        public bool IsucCounterEnable {
            get { return __isucCounterEnable; }
            set { Set(() => IsucCounterEnable, ref __isucCounterEnable, value); }
        }

        private bool __isVisibileAddFlightBtn;
        public bool IsVisibileAddFlightBtn {
            get { return __isVisibileAddFlightBtn; }
            set { Set(() => IsVisibileAddFlightBtn, ref __isVisibileAddFlightBtn, value); }
        }

        private bool __isVisible;
        public bool IsVisible {
            get { return __isVisible; }
            set { Set(() => IsVisible, ref __isVisible, value); }
        }

        private bool __isVoucherEnable = true;
        public bool IsVoucherEnable {
            get { return __isVoucherEnable; }
            set { Set(() => IsVoucherEnable, ref __isVoucherEnable, value); }
        }

        private bool __canShowAgencyList;
        public bool CanShowAgencyList {
            get { return __canShowAgencyList; }
            set { Set(() => CanShowAgencyList, ref __canShowAgencyList, value); }
        }

        private bool __canShowHotelList;
        public bool CanShowHotelList {
            get { return __canShowHotelList; }
            set { Set(() => CanShowHotelList, ref __canShowHotelList, value); }
        }

        private bool __isEnableConfirmQty;
        public bool IsEnableConfirmQty {
            get { return __isEnableConfirmQty; }
            set { Set(() => IsEnableConfirmQty, ref __isEnableConfirmQty, value); }
        }

        private bool __isEnableCurrency;
        public bool IsEnableCurrency {
            get { return __isEnableCurrency; }
            set { Set(() => IsEnableCurrency, ref __isEnableCurrency, value); }
        }

        private bool __isEnableOrderNo;
        public bool IsEnableOrderNo {
            get { return __isEnableOrderNo; }
            set { Set(() => IsEnableOrderNo, ref __isEnableOrderNo, value); }
        }

        private bool __isEnableRemark;
        public bool IsEnableRemark {
            get { return __isEnableRemark; }
            set { Set(() => IsEnableRemark, ref __isEnableRemark, value); }
        }

        private decimal __additionalFee;
        public decimal AdditionalFee {
            get { return __additionalFee; }
            set { Set(() => AdditionalFee, ref __additionalFee, value); }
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
                        ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wExpAmt = TotalAmount;
                        break;

                    default:
                        ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wExpAmt = 0;
                        break;
                }
            }
        }

        private GetBookingResult __bookingResultData;
        public GetBookingResult BookingResultData {
            get { return __bookingResultData; }
            set { Set(() => BookingResultData, ref __bookingResultData, value); }
        }

        private GetBookingPrivatePlaneResult __bookingPrivatePlaneResultData;
        public GetBookingPrivatePlaneResult BookingPrivatePlaneResultData {
            get { return __bookingPrivatePlaneResultData; }
            set { Set(() => BookingPrivatePlaneResultData, ref __bookingPrivatePlaneResultData, value); }
        }

        private GetDocumentByRefTable_ShareRt __getDocumentByRefTableRt;
        public GetDocumentByRefTable_ShareRt GetDocumentByRefTableRt {
            get { return __getDocumentByRefTableRt ?? (__getDocumentByRefTableRt = UcDocumentLstVM.GetDocumentByRefTableRt); }
        }

        private GetTaskSheetLst_Base_ShareRt __taskSheetLstRt;
        public GetTaskSheetLst_Base_ShareRt TaskSheetLstRt {
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstVM.TaskSheetLstRt); }
        }

        private int __quantity;
        public int Quantity {
            get { return __quantity; }
            set {
                Set(() => Quantity, ref __quantity, value);
                //大单的总值跟客户沒有關係，不會因為客户的人數而令總值有任何變動
                //總值是用户自己輸入的
                //CalculateTotalAmt();
            }
        }

        private ObservableCollection<GetPassengerDetailsByBookingId_BookingResult> __passengerLst;
        public ObservableCollection<GetPassengerDetailsByBookingId_BookingResult> PassengerLst {
            get { return __passengerLst ?? (__passengerLst = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>()); }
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

        private ObservableCollection<Option> __bookingFlightTypeList;
        public ObservableCollection<Option> BookingFlightTypeList {
            get { return __bookingFlightTypeList; }
            set { Set(() => BookingFlightTypeList, ref __bookingFlightTypeList, value); }
        }

        private ObservableCollection<Option> __giftReasonLst;
        public ObservableCollection<Option> GiftReasonLst {
            get { return __giftReasonLst; }
            set { Set(() => GiftReasonLst, ref __giftReasonLst, value); }
        }

        private ObservableCollection<Option> __cityLst;
        public ObservableCollection<Option> CityLst {
            get { return __cityLst; }
            set { Set(() => CityLst, ref __cityLst, value); }
        }

        private ObservableCollection<Option> __currencyLst;
        public ObservableCollection<Option> CurrencyLst {
            get { return __currencyLst; }
            set { Set(() => CurrencyLst, ref __currencyLst, value); }
        }

        private PrivatePlaneChangeSupplierSuggestionProvider __hotelSupplier;
        public PrivatePlaneChangeSupplierSuggestionProvider HotelSupplier {
            get { return __hotelSupplier; }
            set { Set(() => HotelSupplier, ref __hotelSupplier, value); }
        }

        private ObservableCollection<Option> __hotelLst;
        public ObservableCollection<Option> HotelList {
            get { return __hotelLst; }
            set {
                Set(() => HotelList, ref __hotelLst, value);
                this.HotelSupplier = new PrivatePlaneChangeSupplierSuggestionProvider(value?.Select(hotelsupplier => new Option { Key = hotelsupplier.Key, Title = hotelsupplier.Title }).ToList());
            }
        }

        private ObservableCollection<Option> __languageLst;
        public ObservableCollection<Option> LanguageLst {
            get { return __languageLst; }
            set { Set(() => LanguageLst, ref __languageLst, value); }
        }

        private ObservableCollection<Option> __paymentMethodLst;
        public ObservableCollection<Option> PaymentMethodLst {
            get { return __paymentMethodLst; }
            set { Set(() => PaymentMethodLst, ref __paymentMethodLst, value); }
        }

        private ObservableCollection<Option> __privatePlaneStatusLst;
        public ObservableCollection<Option> PrivatePlaneStatusLst {
            get { return __privatePlaneStatusLst; }
            set { Set(() => PrivatePlaneStatusLst, ref __privatePlaneStatusLst, value); }
        }

        private ObservableCollection<Option> __smokingNoSmokingLst;
        public ObservableCollection<Option> SmokingNoSmokingLst {
            get { return __smokingNoSmokingLst; }
            set { Set(() => SmokingNoSmokingLst, ref __smokingNoSmokingLst, value); }
        }

        private PrivatePlaneSupplierSuggestionProvider __supplierTypeProvider;
        public PrivatePlaneSupplierSuggestionProvider SupplierTypeProvider {
            get { return __supplierTypeProvider; }
            set { Set(() => SupplierTypeProvider, ref __supplierTypeProvider, value); }
        }

        private ObservableCollection<Option> __supplierTypeLst;
        public ObservableCollection<Option> SupplierTypeLst {
            get { return __supplierTypeLst; }
            set {
                Set(() => SupplierTypeLst, ref __supplierTypeLst, value);
                this.SupplierTypeProvider = new PrivatePlaneSupplierSuggestionProvider(value);
            }
        }

        private PrivatePlaneChangeSupplierSuggestionProvider __travelSupplier;
        public PrivatePlaneChangeSupplierSuggestionProvider TravelSupplier {
            get { return __travelSupplier; }
            set { Set(() => TravelSupplier, ref __travelSupplier, value); }
        }

        private ObservableCollection<Option> __travelAgencyLst;
        public ObservableCollection<Option> TravelAgencyLst {
            get { return __travelAgencyLst; }
            set {
                Set(() => TravelAgencyLst, ref __travelAgencyLst, value);
                this.TravelSupplier = new PrivatePlaneChangeSupplierSuggestionProvider(value?.Select(travelsupplier => new Option { Key = travelsupplier.Key, Title = travelsupplier.Title }).ToList());
            }
        }

        private ObservableCollection<Option> __wifiLst;
        public ObservableCollection<Option> WifiLst {
            get { return __wifiLst; }
            set { Set(() => WifiLst, ref __wifiLst, value); }
        }

        private ObservableCollection<PrivatePlaneRouteModel> __privatePlaneRouteLst;
        public ObservableCollection<PrivatePlaneRouteModel> PrivatePlaneRouteLst {
            get { return __privatePlaneRouteLst; }
            set { Set(() => PrivatePlaneRouteLst, ref __privatePlaneRouteLst, value); }
        }

        private ObservableCollection<SeteVoucherResult> __removeVoucherLst;
        public ObservableCollection<SeteVoucherResult> RemoveVoucherLst {
            get { return __removeVoucherLst; }
            set { Set(() => RemoveVoucherLst, ref __removeVoucherLst, value); }
        }

        // Voucher List
        private ObservableCollection<SeteVoucherResult> __voucherLst;
        public ObservableCollection<SeteVoucherResult> VoucherLst {
            get { return __voucherLst ?? (__voucherLst = new ObservableCollection<SeteVoucherResult>()); }
            set { Set(() => VoucherLst, ref __voucherLst, value); }
        }

        private Option __selectedHotelSupplier;
        public Option SelectedHotelSupplier {
            get { return __selectedHotelSupplier; }
            set {
                Set(() => SelectedHotelSupplier, ref __selectedHotelSupplier, value);
                if (ActionBookingPrivatePlaneResultData?.pBookingPrivatePlaneResult != null)
                    ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wHotelRid = value != null ? Convert.ToInt64(value.Key) : 0;
            }
        }

        private Option __selectedTravelSupplier;
        public Option SelectedTravelSupplier {
            get { return __selectedTravelSupplier; }
            set {
                Set(() => SelectedTravelSupplier, ref __selectedTravelSupplier, value);
                if (ActionBookingPrivatePlaneResultData?.pBookingPrivatePlaneResult != null)
                    ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wTravelAgencyRid = value != null ? Convert.ToInt64(value.Key) : 0;
            }
        }

        private Option __changeStatus;
        public Option ChangeStatus {
            get { return __changeStatus; }
            set {
                Set(() => ChangeStatus, ref __changeStatus, value);
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus = value.Key.ToString();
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

        private string __bookingFlightTypeKey;
        public string BookingFlightTypeKey {
            get { return __bookingFlightTypeKey; }
            set {
                Set(() => BookingFlightTypeKey, ref __bookingFlightTypeKey, value);
                if (__isUpdate) {
                    BookingFlightType _bookingFlightTypeName = BookingFlightType.None;
                    Enum.TryParse(BookingFlightTypeKey, out _bookingFlightTypeName);

                    switch (_bookingFlightTypeName) {
                        case BookingFlightType.ROUND: {
                                IsVisibileAddFlightBtn = false;

                                if (PrivatePlaneRouteLst?.Count > 0) {
                                    var _routeLst = new ObservableCollection<PrivatePlaneRouteModel>();
                                    int _count = 1;
                                    foreach (var item in PrivatePlaneRouteLst) {
                                        var _route = item;
                                        _route.IsVisibleDeleteBtn = false;
                                        _route.IsEnableReturnBtn = false;
                                        if (!string.IsNullOrWhiteSpace(item.ArrivalAirport?.Key))
                                            _route.PrivatePlaneRoute.wArrivalAirportRid = Convert.ToInt64(item.ArrivalAirport.Key);

                                        if (!string.IsNullOrWhiteSpace(item.DepartureAirport?.Key))
                                            _route.PrivatePlaneRoute.wDepartureAirportRid = Convert.ToInt64(item.DepartureAirport.Key);

                                        if (!string.IsNullOrWhiteSpace(item.City?.Key))
                                            _route.PrivatePlaneRoute.wCityCd = item.City.Key;

                                        _route.DepartureAirport = AirportLst.FirstOrDefault(x => x.Key == item.PrivatePlaneRoute.wDepartureAirportRid.ToString());
                                        _route.ArrivalAirport = AirportLst.FirstOrDefault(x => x.Key == item.PrivatePlaneRoute.wArrivalAirportRid.ToString());
                                        _route.City = CityLst.FirstOrDefault(x => x.Key == item.PrivatePlaneRoute.wCityCd);

                                        if (_count == 2) {
                                            _route.PrivatePlaneRoute.wIsReturn = 'Y';
                                            _route.IsEnableReturnBtn = false;
                                            _routeLst.Add(_route);
                                            break;
                                        } else
                                            _route.PrivatePlaneRoute.wIsReturn = 'N';

                                        _routeLst.Add(_route);
                                        _count++;
                                    }

                                    if (_routeLst.Count < 2) {
                                        var _route = new PrivatePlaneRouteModel();
                                        _route.PrivatePlaneRoute = new GetPrivatePlaneRouteDtlLstResult();
                                        _route.PrivatePlaneRoute.wIsReturn = 'Y';
                                        _route.PrivatePlaneRoute.wLine = 2;
                                        _route.IsVisibleDeleteBtn = false;
                                        _route.IsEnableReturnBtn = false;
                                        _routeLst.Add(_route);
                                    }

                                    PrivatePlaneRouteLst = _routeLst;
                                }
                            }
                            break;
                        case BookingFlightType.MULTI: {
                                IsVisibileAddFlightBtn = true;

                                var _routeLst = new ObservableCollection<PrivatePlaneRouteModel>();
                                int _counter = 0;
                                foreach (var item in PrivatePlaneRouteLst) {
                                    _counter++;
                                    var _route = item;
                                    if (!string.IsNullOrWhiteSpace(item.ArrivalAirport?.Key))
                                        _route.PrivatePlaneRoute.wArrivalAirportRid = Convert.ToInt64(item.ArrivalAirport.Key);

                                    if (!string.IsNullOrWhiteSpace(item.DepartureAirport?.Key))
                                        _route.PrivatePlaneRoute.wDepartureAirportRid = Convert.ToInt64(item.DepartureAirport.Key);

                                    if (!string.IsNullOrWhiteSpace(item.City?.Key))
                                        _route.PrivatePlaneRoute.wCityCd = item.City.Key;

                                    _route.IsEnableReturnBtn = _counter > 1;
                                    _route.IsVisibleDeleteBtn = _counter > 2;
                                    _route.DepartureAirport = AirportLst.FirstOrDefault(x => x.Key == item.PrivatePlaneRoute.wDepartureAirportRid.ToString());
                                    _route.ArrivalAirport = AirportLst.FirstOrDefault(x => x.Key == item.PrivatePlaneRoute.wArrivalAirportRid.ToString());
                                    _route.City = CityLst.FirstOrDefault(x => x.Key == item.PrivatePlaneRoute.wCityCd);
                                    _route.PrivatePlaneRoute.wIsReturn = 'N';

                                    _routeLst.Add(_route);
                                }

                                if (PrivatePlaneRouteLst.Count < 2) {
                                    var _route = new PrivatePlaneRouteModel();
                                    _route.PrivatePlaneRoute = new GetPrivatePlaneRouteDtlLstResult();
                                    _route.PrivatePlaneRoute.wIsReturn = 'N';
                                    _route.PrivatePlaneRoute.wLine = 2;
                                    _route.IsVisibleDeleteBtn = false;
                                    _route.IsEnableReturnBtn = true;

                                    _routeLst.Add(_route);
                                }

                                PrivatePlaneRouteLst = _routeLst;
                            }
                            break;
                        case BookingFlightType.ONEWAY: {
                                IsVisibileAddFlightBtn = false;

                                if (PrivatePlaneRouteLst?.Count > 1) {
                                    var _route = PrivatePlaneRouteLst.First();
                                    if (!string.IsNullOrWhiteSpace(_route.ArrivalAirport?.Key))
                                        _route.PrivatePlaneRoute.wArrivalAirportRid = Convert.ToInt64(_route.ArrivalAirport.Key);

                                    if (!string.IsNullOrWhiteSpace(_route.DepartureAirport?.Key))
                                        _route.PrivatePlaneRoute.wDepartureAirportRid = Convert.ToInt64(_route.DepartureAirport.Key);

                                    if (!string.IsNullOrWhiteSpace(_route.City?.Key))
                                        _route.PrivatePlaneRoute.wCityCd = _route.City.Key;

                                    _route.DepartureAirport = AirportLst.FirstOrDefault(x => x.Key == _route.PrivatePlaneRoute.wDepartureAirportRid.ToString());
                                    _route.ArrivalAirport = AirportLst.FirstOrDefault(x => x.Key == _route.PrivatePlaneRoute.wArrivalAirportRid.ToString());
                                    _route.City = CityLst.FirstOrDefault(x => x.Key == _route.PrivatePlaneRoute.wCityCd);
                                    _route.IsVisibleDeleteBtn = false;
                                    _route.PrivatePlaneRoute.wIsReturn = 'N';

                                    PrivatePlaneRouteLst.Clear();
                                    PrivatePlaneRouteLst.Add(_route);
                                }
                            }
                            break;
                    }

                    if (ActionBookingPrivatePlaneResultData?.pBookingPrivatePlaneResult?.RowID > 0) {
                        PrivatePlaneRouteLst.Foreach(item => item.PrivatePlaneRoute.wBookingPrivatePlaneRid = ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.RowID);
                    }
                }
                RaisePropertyChanged("BookingFlightTypeName");
            }
        }

        private string __BookingNumberTitle;
        public string BookingNumberTitle {
            get { return __BookingNumberTitle; }
            set { Set(() => BookingNumberTitle, ref __BookingNumberTitle, value); }
        }

        private string __createdBy = LoginInfo.wUserId;
        public string CreatedBy {
            get { return __createdBy; }
            set { Set(() => CreatedBy, ref __createdBy, value); }
        }

        private string __oldStatus;
        public string OldStatus {
            get { return __oldStatus; }
            set { Set(() => OldStatus, ref __oldStatus, value); }
        }

        private string __paymentMethod;
        public string PaymentMethod {
            get { return __paymentMethod; }
            set {
                Set(() => PaymentMethod, ref __paymentMethod, value);
                switch (value) {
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
                        ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wExpAmt = TotalAmount;
                        break;

                    case "GC": //Gifts from company
                        ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wExpAmt = TotalAmount;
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
            set { Set(() => PrivatePlaneBookingStatus, ref __privatePlaneBookingStatus, value); }
        }

        private string __serviceLangNameText;
        public string ServiceLangNameText {
            get { return __serviceLangNameText; }
            set { Set(() => ServiceLangNameText, ref __serviceLangNameText, value); }
        }

        private string __status;
        public string Status {
            get { return __status; }
            set { Set(() => Status, ref __status, value); }
        }

        private string __statusText;
        public string StatusText {
            get { return __statusText; }
            set { Set(() => StatusText, ref __statusText, value); }
        }

        private string __ticketNo;
        public string TicketNo {
            get { return __ticketNo; }
            set { Set(() => TicketNo, ref __ticketNo, value); }
        }

        private Option __supplierType;
        public Option SupplierType {
            get { return __supplierType; }
            set {
                Set(() => SupplierType, ref __supplierType, value);
                SelectedSupplierTypeCd = value != null ? value.Key : string.Empty;
            }
        }

        private string __selectedSupplierTypeCd;
        public string SelectedSupplierTypeCd {
            get { return __selectedSupplierTypeCd; }
            set {
                Set(() => SelectedSupplierTypeCd, ref __selectedSupplierTypeCd, value);
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wSupplier = value;
                if (value == "HO") {
                    CanShowHotelList = true;
                    CanShowAgencyList = false;
                } else if (value == "TA") {
                    CanShowAgencyList = true;
                    CanShowHotelList = false;
                } else {
                    CanShowAgencyList = false;
                    CanShowHotelList = false;
                }
            }
        }

        private string __supplierName;
        public string SupplierTypeName {
            get { return __supplierName; }
            set { Set(() => SupplierTypeName, ref __supplierName, value); }
        }

        private string __hotelSupplierName;
        public string HotelSupplierName {
            get { return __hotelSupplierName; }
            set { Set(() => HotelSupplierName, ref __hotelSupplierName, value); }
        }

        private string __travelSupplierName;
        public string TravelSupplierName {
            get { return __travelSupplierName; }
            set { Set(() => TravelSupplierName, ref __travelSupplierName, value); }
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

        private Visibility __isShowCopy = Visibility.Hidden;
        public Visibility IsShowCopy {
            get { return __isShowCopy; }
            set { Set(() => IsShowCopy, ref __isShowCopy, value); }
        }

        private UcPassengerInfoModel __ucPassengerInfoModelData;
        public UcPassengerInfoModel UcPassengerInfoModelData {
            get { return __ucPassengerInfoModelData; }
            set { Set(() => UcPassengerInfoModelData, ref __ucPassengerInfoModelData, value); }
        }
        #endregion PROPERTY

        #region ICOMMAND
        private ICommand __addFlightCommand;
        public ICommand AddFlightCommand {
            get { return __addFlightCommand ?? (__addFlightCommand = new RelayCommand(() => AddFlightDetails())); }
        }

        private ICommand __deleteFlightCommand;
        public ICommand DeleteFlightCommand {
            get { return __deleteFlightCommand ?? (__deleteFlightCommand = new RelayCommand<object>((param) => DeleteFlightDetails(param))); }
        }

        private ICommand __addPassengerCommand;
        public ICommand AddPassengerCommand {
            get { return __addPassengerCommand ?? (__addPassengerCommand = new RelayCommand(() => AddPassengerInfo())); }
        }

        private ICommand __editPassengerCommand;
        public ICommand EditPassengerCommand {
            get { return __editPassengerCommand ?? (__editPassengerCommand = new RelayCommand<object>((param) => EditPassengerInfo(param))); }
        }

        private ICommand __deletePassengerCommand;
        public ICommand DeletePassengerCommand {
            get { return __deletePassengerCommand ?? (__deletePassengerCommand = new RelayCommand<object>((param) => DeletePassengerInfo(param))); }
        }

        private ICommand __addVoucherCommand;
        public ICommand AddVoucherCommand {
            get { return __addVoucherCommand ?? (__addVoucherCommand = new RelayCommand(() => AddVoucher())); }
        }

        private ICommand __removeVoucherCommand;
        public ICommand RemoveVoucherCommand {
            get { return __removeVoucherCommand ?? (__removeVoucherCommand = new RelayCommand<object>((param) => RemoveVoucher(param))); }
        }

        private ICommand __openRelatedCashTransferCommand;
        public ICommand OpenRelatedCashTransferCommand {
            get { return __openRelatedCashTransferCommand ?? (__openRelatedCashTransferCommand = new RelayCommand(() => OpenRelatedCashTransfer())); }
        }

        private ICommand __copyBookingCommand;
        public ICommand CopyBookingCommand {
            get { return __copyBookingCommand ?? (__copyBookingCommand = new RelayCommand<object>((param) => CopyOrderData(param))); }
        }
        #endregion

        #region CONSTRUCTOR
        public BookingPrivatePlaneDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.PRIVATEPLANETICKETBOOKINGDTL;
            ModuleTitle = "PRIVATEPLANETICKETBOOKINGDTL";
            TitleName = Lang.typePRIVATEPLANETICKETBOOKINGLST_Core;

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

            UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
            UcStrCounterAndAccountVM.IsUpdate = false;
            UcStrCounterAndAccountVM.LoadData(false);
            UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

            UcStrCounterAndAccountVM.IsUpdate = false;
            BookingPrivatePlaneResultData = new GetBookingPrivatePlaneResult();

            RemoveVoucherLst = new ObservableCollection<SeteVoucherResult>();
            BookingResultData = new GetBookingResult();
            BookingFlightTypeList = Utils.GetLookupList(CRMConstant.AirTicketType);
            BookingFlightTypeKey = BookingFlightType.ONEWAY.ToString();

            UcDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
            ActionBookingPrivatePlaneResultData = new ActionBookingPrivatePlaneRt() { bIp = LoginInfo.wCurrentIp };
            ActionBookingPrivatePlaneResultData.pBookingResult = new SetBookingResult();
            ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult = new GetBookingPrivatePlaneResult();
            ActionBookingPrivatePlaneResultData.pAdditionalExpenseServiceCounter = new AdditionalExpensesServiceCounterRt() { bIp = LoginInfo.wCurrentIp };
            ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wChangeOrderCount = 0;
            ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wConfirmPassengerNo = "0";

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
                UcDebitDateVM.wDebitDate = DateTime.Now.Date;
                UcDebitDateVM.wExpenseDateTime = DateTime.Now;
                IsEnableDeptArrDateTime = true;
                ServiceLangNameText = "";
                StatusText = GetStatusText("P");
            } else {
                UcDebitDateVM.IsEnable = true;
                UcStrCounterAndAccountVM.IsUpdate = false;
            }

            if (ParamIn.bPageActionType?.ToString() == "PrivatePlaneTravelPackage" && ParamIn.bActionType.Equals(ActionType.INSERT)) {
                IsEnable = true;
                IsEnableFlightDetail = true;
                IsReceiptShow = true;
                UcStrCounterAndAccountVM.IsEnable = true;
                UcDebitDateVM.IsEnable = true;
                UcDebitDateVM.wExpenseDateTime = DateTime.Now;
                IsEnableTotal = IsEnableCurrency = IsEnableConfirmQty = IsEnableOrderNo = IsEnableRemark = true;
                PaymentMethod = "DA";
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wCurrCode = "HKD";

                if (ParamIn?.bData != null) {
                    var pkg = (ParamIn.bData as ActionBookingTravelPackageRt);
                    if (pkg != null) {
                        ActionBookingPrivatePlaneResultData.pBookingResult.wTravePkgRid = pkg.pBookingTravelPackageResult.RowID;
                        await LoadBookingDetailsByTravelPackage(pkg.pBookingResult);
                        UcTravelPackageVM.wTravePkgRid = pkg.pBookingTravelPackageResult.RowID.ToString();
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
                    UcDebitDateVM.IsEnable = true;
                    UcDebitDateVM.wExpenseDateTime = DateTime.Now;
                    IsEnableTotal = IsEnableCurrency = IsEnableConfirmQty = IsEnableOrderNo = IsEnableRemark = true;
                    PaymentMethod = "DA";
                    ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wCurrCode = "HKD";
                    CreaNewPrivatePlaneRoutes();
                    KeepOldBookingObj();
                    KeepOldPrivatePlaneBookingValues();
                } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    //// Plane Booking
                    //暂时隐藏
                    if (LoginInfo.RoleFunctionList.Any(q => q.wFunctionCd == FunctionCd && q.wActionType == "COPY"))
                        IsShowCopy = Visibility.Visible;

                    await this.UpdateBookingDetail();
                    this.UpdatePrivatePlaneBookingDetail();

                    PaymentMethod = BookingPrivatePlaneResultData.wPaymentMethod;
                    BookingFlightTypeKey = BookingPrivatePlaneResultData.wBookingType;
                    IsVisibileAddFlightBtn = !string.IsNullOrEmpty(BookingFlightTypeKey) && BookingFlightTypeKey == BookingFlightType.MULTI.ToString();
                    OldStatus = ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus;
                    UpdateStatus(ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus);

                    GetDocumentByRefTableRt.pRefRID = BookingPrivatePlaneResultData.wBookingRid;
                    GetDocumentByRefTableRt.pRefTable = "eBooking";

                    #region Booking Related Expenses Transaction
                    UcBookingRelatedExpTranVM.BookingRid = BookingPrivatePlaneResultData.wBookingRid;
                    UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                    UcBookingRelatedExpTranVM.Status = 'A';
                    UcBookingRelatedExpTranVM.LoadData();
                    #endregion

                    UcCashTransferVM.BookingRid = BookingPrivatePlaneResultData.wBookingRid;
                    await UcCashTransferVM.LoadData();
                    IsChangeOrder = BookingPrivatePlaneResultData.wChangeOrderCount > 0;

                    IsVisAddMode = Visibility.Visible;
                    TaskSheetLstRt.pRelatedRid = BookingPrivatePlaneResultData.wBookingRid;
                    TaskSheetLstRt.pRelatedType = "eBooking";
                    ActionBookingPrivatePlaneResultData.pBookingResult.wGiftReasonCd = BookingResultData.wGiftReasonCd;

                    //如果該條record是昨天createb，按金 = 0 ,訂單 = 處理中，按金日期= 昨天的日期，但今天再開的時候，就要自動update至今天的日期
                    if (BookingResultData?.wDepositAmt == 0 && BookingPrivatePlaneResultData?.wBookingStatus == "P") {
                        BookingResultData.wDepositDebitDt = DateTime.Now.Date;
                        UcStrCounterAndAccountVM.wDepositDebitDate = DateTime.Now.Date;
                    }

                    SetEnablePanel();
                } else if (ParamIn.bActionType.Equals(ActionType.COPY)) {
                    IsEnable = true;
                    IsEnableFlightDetail = true;
                    IsReceiptShow = true;
                    UcStrCounterAndAccountVM.IsEnable = true;
                    UcDebitDateVM.IsEnable = true;
                    UcDebitDateVM.wExpenseDateTime = DateTime.Now;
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
                        await LoadPrivatePlaneRouteViewModelCopy(tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.RowID);
                    }
                    BookingPrivatePlaneResultData.wBookingStatus = "P";
                    StatusText = GetStatusText("P");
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
            if (SupplierTypeLst?.Count > 0 && SelectedSupplierTypeCd != null) {
                SupplierType = SupplierTypeLst.FirstOrDefault(item => item.Key == SelectedSupplierTypeCd);
            }

            if (ActionBookingPrivatePlaneResultData?.pBookingPrivatePlaneResult?.wTravelAgencyRid > 0) {
                var _supplierLst = CRM.Share.Global.OptionLst.TravelAgency.GetPrivatePlaneTicTravelAgencyLst(true);
                SelectedTravelSupplier = _supplierLst.FirstOrDefault(item => item.Key == ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wTravelAgencyRid.ToString());
            }

            if (ActionBookingPrivatePlaneResultData?.pBookingPrivatePlaneResult?.wHotelRid > 0)
                SelectedHotelSupplier = HotelList.FirstOrDefault(item => item.Key == ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wHotelRid.ToString());

            if (PaymentMethod == "DC" && UcCashTransferVM?.CashTransferLst_UserControlData?.Count > 0)
                IsPaymentMethod_DC = false;

            base.Preload();
            UcStrCounterAndAccountVM.IsInitState = false;
            __isUpdate = true;
            this.IsInitState = false;
            this.IsDirty = false;
            this.IsBusy = false;
        }

        protected override void PreCheckUpdateActionBar() {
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
                UpdateStatus(PrivatePlaneBookingStatus);
                LockUnLockFields(PrivatePlaneBookingStatus);
                if (PrivatePlaneBookingStatus != null && (PrivatePlaneBookingStatus.ToUpper() == "REFUNDED" || PrivatePlaneBookingStatus.ToUpper() == "RF")) {
                    UcDebitDateVM.IsEnableCancelDebitDate = false;
                }
            }

            if (BookingPrivatePlaneResultData != null) {
                Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
                (string.Equals(BookingPrivatePlaneResultData.wBookingStatus, "P", StringComparison.OrdinalIgnoreCase) ||
                string.Equals(BookingPrivatePlaneResultData.wBookingStatus, "A", StringComparison.OrdinalIgnoreCase) ||
                string.Equals(BookingPrivatePlaneResultData.wBookingStatus, "I", StringComparison.OrdinalIgnoreCase)));
            }

            base.PreCheckUpdateActionBar();

            if (PrivatePlaneBookingStatus == "C") {
                Set_CommandEnable(CommandLst.Ext4Command, false);
            }
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                if (__oldBookingPrivatePlaneData != null) {
                    if (__oldBookingPrivatePlaneData.wReceiptNo != ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wReceiptNo ||
                       __oldBookingPrivatePlaneData.wOrderNo != ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wOrderNo ||
                       __oldBookingPrivatePlaneData.wPlaneModel != ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wPlaneModel ||
                       __oldBookingPrivatePlaneData.wHasWifi != ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wHasWifi ||
                       __oldBookingPrivatePlaneData.wIsSmoking != ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wIsSmoking ||
                       __oldBookingPrivatePlaneData.wNoOfServiceStaff != ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wNoOfServiceStaff ||
                       __oldBookingPrivatePlaneData.wTotalCost != ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wTotalCost ||
                       __oldBookingPrivatePlaneData.wRemark != ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wRemark ||
                       __oldBookingPrivatePlaneData.wIsUseBlackCard != ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wIsUseBlackCard ||
                       __oldBookingPrivatePlaneData.wBookingNo != ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingNo)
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

            string bookingStatus = ActionBookingPrivatePlaneResultData?.pBookingPrivatePlaneResult?.wBookingStatus ?? "P";
            if (bookingStatus == "C"
                && BookingResultData.wDepositAmt > 0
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
            //if (!pRtnType.Equals(PopupResultType.Cancel)) {
            if (pRtn != null && pRtn.bData != null && string.Equals(pFunctionCd, "UCVOUCHERLST") && ((string.IsNullOrEmpty(pRtn.bFunctionCd)) || (!pRtn.bFunctionCd.ToLower().Equals("additionalexpensedtl")))) {
                AddVoucherLstData(pRtn);
                if (VoucherLst != null && VoucherLst.Count > 0) {
                    ActionBookingPrivatePlaneResultData.pVoucherResult = VoucherLst.ToArray();
                }
            }
            //}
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

                case "PRIVATEPLANETICKETBOOKINGDTL":
                    OnDeletePassengerInfoData(pParam.bData as GetPassengerDetailsByBookingId_BookingResult);
                    break;

                case "VOUCHERLST":
                    OnDeleteVoucherData(pParam.bData as SeteVoucherResult);
                    break;
            }
        }

        public override async void Run_DelCommand() {
            try {
                GetBookingPrivatePlaneResult result = __oldBookingPrivatePlaneData;
                ActionBookingPrivatePlaneRt _rt = new ActionBookingPrivatePlaneRt();
                ActionBookingPrivatePlaneResultData = new ActionBookingPrivatePlaneRt() { bIp = LoginInfo.wCurrentIp };
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult = new GetBookingPrivatePlaneResult();
                VoucherLst = new ObservableCollection<SeteVoucherResult>();

                SetPrivatPlaneBookingDetails(result);
                this.LoadVoucherDataCallback(await Task.Factory.StartNew(() => LoadVoucherData(result.wBookingRid)));
                if (VoucherLst != null && VoucherLst.Count > 0) {
                    ActionBookingPrivatePlaneResultData.pVoucherResult = VoucherLst.ToArray();
                }

                ActionBookingPrivatePlaneResultData.pBookingResult = new SetBookingResult();
                ActionBookingPrivatePlaneResultData.pBookingResult.RowID = result.wBookingRid;
                //ActionBookingPrivatePlaneResultData.pBookingResult.wUpdBy = LoginInfo.wUserRid.GetValueOrDefault();
                ActionBookingPrivatePlaneResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionBookingPrivatePlaneResultData.pBookingResult.wCancelBy = LoginInfo.wUserRid.GetValueOrDefault();
                ActionBookingPrivatePlaneResultData.pBookingResult.wBookingStatus = "DL";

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
                    if (PassengerLst != null) {
                        foreach (var r in PassengerLst.Where(p => p.wPassengerBookingStatus == "P"))
                            r.wPassengerBookingStatus = PRIVATE_PLANE_STATUS.COMPLETED;
                    }
                    StatusText = GetStatusText(PrivatePlaneBookingStatus);
                    //LockUnLockFields(PrivatePlaneBookingStatus);
                    UcDebitDateVM.IsOtherReasonVisible = false;
                    UcDebitDateVM.IsCancelVisible = false;
                    UpdatePassengerStatus("C");
                    break;

                case "REFUND":
                    RefundActions();
                    UpdatePassengerStatus("RF");
                    break;
            }
            SetConfirmedNoOfPeople();
        }

        public override void Run_Ext2Command() {
            switch (Ext2ActionType) {
                case "CANCELLED":
                    ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus = PrivatePlaneBookingStatus = PRIVATE_PLANE_STATUS.CANCELLED;
                    UcDebitDateVM.Status = PrivatePlaneBookingStatus;
                    StatusText = GetStatusText(PrivatePlaneBookingStatus);
                    UcStrCounterAndAccountVM.wDepositAmt = 0;
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    //LockUnLockFields(PrivatePlaneBookingStatus);
                    UcDebitDateVM.wCancelDate = DateTime.Now.Date;
                    UcDebitDateVM.IsCancelDebitVisible = false;
                    UcDebitDateVM.IsCancelVisible = true;
                    SetConfirmedNoOfPeople();
                    UpdatePassengerStatus("CL");
                    break;

                case "CHANGEORDER":
                    IsEnableFlightDetail = true;
                    __isClickChangeOrder = true;
                    if (PrivatePlaneBookingStatus != PRIVATE_PLANE_STATUS.CHANGE_ORDER) {
                        ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus = PrivatePlaneBookingStatus = PRIVATE_PLANE_STATUS.CHANGE_ORDER;
                        StatusText = GetStatusText(PrivatePlaneBookingStatus);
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
                    StatusText = GetStatusText(PrivatePlaneBookingStatus);
                    UcStrCounterAndAccountVM.wDepositAmt = 0;
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    //LockUnLockFields(PrivatePlaneBookingStatus);
                    break;
            }
        }

        public override void Run_Ext3Command() {
            switch (Ext3ActionType) {
                case "UNQUALIFIED":
                    //取消按金的日期 不可早於 確認該筆按金時的日期
                    if (BookingResultData != null && BookingResultData.wDepositAmt > 0 &&
                        (UcDebitDateVM.wDebitDate < BookingResultData.wDepositDebitDt)) {
                        ShowMessage(DialogType.Caution, Lang.msgCancelDepositError);
                        return;
                    }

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
                            UcDebitDateVM.Status = PrivatePlaneBookingStatus;
                            StatusText = GetStatusText(PrivatePlaneBookingStatus);
                            UcStrCounterAndAccountVM.wDepositAmt = 0;
                            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                            //LockUnLockFields(PrivatePlaneBookingStatus);
                            UcDebitDateVM.IsOtherReasonVisible = false;
                            UcDebitDateVM.IsCancelVisible = false;
                            SetConfirmedNoOfPeople();

                            UpdatePassengerStatus("UQ");
                        }
                    }
                    break;
                //#needModify#no more use
                case "COLLECTEDKEY":
                    ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus = PrivatePlaneBookingStatus = "C";
                    StatusText = GetStatusText(PrivatePlaneBookingStatus);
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
                            Set_CommandEnable(CommandLst.SaveCommand, true);
                            if (MessageBox.Show(Lang.Msg_ChangeOrderAddAdditionExpConf, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                                AdditionalDetailsCmd(true);
                            }
                            ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus = PrivatePlaneBookingStatus = PRIVATE_PLANE_STATUS.COMPLETED;
                            StatusText = GetStatusText(PrivatePlaneBookingStatus);
                            UcStrCounterAndAccountVM.wDepositAmt = 0;
                            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                            //LockUnLockFields(PrivatePlaneBookingStatus);
                        }
                    }
                    break;
            }
        }

        public override async void Run_SaveCommand() {
            ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult = GetPassengerLst();
            SetPassengerDefauldValues();
            SetBookingPrivatePlaneDatailObject();
            SetBookingDetailObject();
            SetAdditionalExpenseServiceCounter();
            await SaveBookingResults();
            base.Run_SaveCommand();
        }

        #region Booking Receipt
        protected override long? BookingRefRid => this.BookingPrivatePlaneResultData?.wBookingRid;

        protected override GetBookingReceiptRt GetBookingReceiptRt() {
            var route = this.PrivatePlaneRouteLst.OrderBy(item => item.DepartureDateTime);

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
                        DebitDate = this.UcDebitDateVM.wDebitDate,
                        Contents = new BookingPrivatePlaneInfo[] {
                            new BookingPrivatePlaneInfo {
                                BookerName = string.Join("，", this.PassengerLst?.Select(item => item.wCName)),
                                Route = $"{route.First().DepartureAirport.Title}{(route.Any(item => item.PrivatePlaneRoute?.wIsReturn == 'Y') ? " <-> " : " --> ")}{(route.LastOrDefault(item => item.PrivatePlaneRoute.wIsReturn != 'Y') ?? route.Last()).ArrivalAirport.Title}",
                                DepartureDateTime = this.PrivatePlaneRouteLst.Min(item => item.DepartureDateTime),
                                ReturnDateTime = this.PrivatePlaneRouteLst.Where(item => item.PrivatePlaneRoute?.wIsReturn == 'Y').OrderByDescending(item => item.DepartureDateTime).FirstOrDefault()?.DepartureDateTime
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

        private void UcTaskSheetLstVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcTaskSheetLstViewModel" + "_" + e.PropertyName);
        }

        private void UcTravelPackageVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "IsUseTravelPackage":
                    if (PrivatePlaneBookingStatus == null || PrivatePlaneBookingStatus == "P") {
                        if (UcTravelPackageVM.IsUseTravelPackage) {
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

        private void UcDebitDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDebitDateViewModel" + "_" + e.PropertyName);
        }

        private void UcStrCounterAndAccountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcStrCounterAndAccountViewModel" + "_" + e.PropertyName);
        }

        private void UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    TaskSheetLstRt.pRelateAgentCodeIn = UcStrCounterAndAccountVM.UcAgentVM.wAgentCodeIn;
                    break;
            }
        }
        #endregion EVENTS

        #region ASYNC CALLS
        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _currencyLst = null;
                ObservableCollection<Option> _paymentLst = null;
                ObservableCollection<Option> _privatePlaneStatusLst = null;
                ObservableCollection<Option> _cityLst = null;
                ObservableCollection<Option> _languageLst = null;
                ObservableCollection<Option> _giftReasonLst = null;
                ObservableCollection<Option> _supplierTypeLst = null;
                ObservableCollection<Option> _hotelLst = null;
                ObservableCollection<Option> _travelAgencyLst = null;
                ObservableCollection<Option> _airportLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _currencyLst = Utils.GetLookupList("CURRENCY"),
                        () => _paymentLst = Utils.GetLookupList("PAYMENT_TYPE"),
                        () => _privatePlaneStatusLst = Utils.GetLookupList("PRIVATE_PLANE_BOOKING_STATUS", true, false),
                        () => _cityLst = Utils.GetLookupList("CITY"),
                        () => _languageLst = Utils.GetLookupList("SERVICE_LANG"),
                        () => _supplierTypeLst = Utils.GetLookupList("SUPPLIER", false),
                        () => _giftReasonLst = Utils.GetLookupList(CRMConstant.GiftReason),
                        () => _hotelLst = this.LoadHotel(),
                        () => _travelAgencyLst = this.LoadTravelAgency(),
                        () => _airportLst = this.LoadAirportList());
                });

                CurrencyLst = _currencyLst;
                PaymentMethodLst = _paymentLst;
                PrivatePlaneStatusLst = _privatePlaneStatusLst;
                CityLst = _cityLst;
                LanguageLst = _languageLst;
                GiftReasonLst = _giftReasonLst;
                SupplierTypeLst = _supplierTypeLst;
                AirportLst = _airportLst;
                HotelList = _hotelLst;
                TravelAgencyLst = _travelAgencyLst;

                WifiLst = new ObservableCollection<Option> {
                    new Option { Title = "Yes", Key = "Y" },
                    new Option { Title = "No", Key = "N" }
                };
                SmokingNoSmokingLst = new ObservableCollection<Option> {
                    new Option { Title = "Yes", Key = "Y" },
                    new Option { Title = "No", Key = "N" }
                };
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> LoadHotel() {
            var _hotelLst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = " " } };
            var _rt = new GetHotelRt() {
                pStatus = 'A',
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetHotel(_rt);
            _hotelLst.AddRange(_rp?.wLst?.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }).OrderBy(item => item.Title));

            return _hotelLst;
        }

        private ObservableCollection<Option> LoadTravelAgency() {
            return CRM.Share.Global.OptionLst.TravelAgency.GetPrivatePlaneTicTravelAgencyLst(false);
        }

        private ObservableCollection<Option> LoadAirportList() {
            return CRM.Share.Global.OptionLst.AirportLst.GetAirportLst(isIncludeTerminate: false);
        }

        private async Task<bool> LoadData(long pBookingRid) {
            bool hasError = false;

            if (pBookingRid > 0) {
                try {
                    GetBookingRp _bookingRp = null;
                    GetBookingPrivatePlaneRp _ppRp = null;


                    await Task.Factory.StartNew(() => {
                        Parallel.Invoke(
                            () => _bookingRp = this.LoadBookingData(pBookingRid),
                            () => _ppRp = this.LoadPrivatePlaneData(pBookingRid));
                    });

                    if (!hasError)
                        hasError = this.LoadBookingDataCallback(_bookingRp);

                    if (!hasError)
                        hasError = this.LoadPrivatePlaneDataCallback(_ppRp);

                    if (!hasError)
                        await this.LoadBookingRelatedData(pBookingRid, BookingPrivatePlaneResultData.RowID);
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

        private GetBookingPrivatePlaneRp LoadPrivatePlaneData(long pBookingRid) {
            var _rt = new GetBookingPrivatePlaneRt() {
                pBookingRid = pBookingRid,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetBookingPrivatePlane(_rt);
        }

        private bool LoadPrivatePlaneDataCallback(GetBookingPrivatePlaneRp _rp) {
            bool hasError = true;
            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        BookingPrivatePlaneResultData = _rp.wLst.FirstOrDefault();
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

        private async Task LoadBookingRelatedData(long pBookingRid, long pBookingPrivatePlaneRid) {
            GeteVoucherRp _voucherRp = null;
            GetPassengerDetailsByBookingIdRp _passengerRp = null;
            GetAdditionalExpenseByBookingRidRp _addExpRp = null;
            GetPrivatePlaneRouteDtlLstRp _routeRp = null;

            await Task.Factory.StartNew(() => {
                Parallel.Invoke(
                    () => _voucherRp = this.LoadVoucherData(pBookingRid),
                    () => _passengerRp = this.LoadPassengerData(pBookingRid),
                    () => _addExpRp = this.LoadAdditionalExpensesData(pBookingRid),
                    () => _routeRp = this.LoadPrivatePlaneRouteData(pBookingPrivatePlaneRid));
            });

            this.LoadVoucherDataCallback(_voucherRp);
            this.LoadPassengerDataCallback(_passengerRp);
            this.LoadAdditionalExpensesDataCallback(_addExpRp);
            this.LoadPrivatePlaneRouteDataCallback(_routeRp);
        }

        private GetPassengerDetailsByBookingIdRp LoadPassengerData(long pBookingRid) {
            var _rt = new GetPassengerDetailsByBookingIdRt() {
                pBookingRid = pBookingRid,
                pwType = PASSENGER_TYPE.PRIVATE_PLANE,
                pwLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetPassengerDetailsId(_rt);
        }

        private void LoadPassengerDataCallback(GetPassengerDetailsByBookingIdRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                _rp.wLst.Foreach(item => item.wPersonRole = SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType == "PERSON_ROLE" && x.wCode == item.wPersonRole.Trim())?.wTitle);
                PassengerLst = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>(_rp.wLst);
            }
        }

        private GetPrivatePlaneRouteDtlLstRp LoadPrivatePlaneRouteData(long pBookingPrivatePlaneRid) {
            var _rt = new GetPrivatePlaneRouteDtlLstRt() {
                pStatus = 'A',
                pBookingPrivatePlaneRid = pBookingPrivatePlaneRid,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingPrivatePlaneRid <= 0 ? null : __repository.GetPrivatePlaneRouteDtlLst(_rt);
        }

        private void LoadPrivatePlaneRouteDataCallback(GetPrivatePlaneRouteDtlLstRp _rp) {
            if (_rp.msg == "OK") {
                if (_rp.wLst?.Length > 0)
                    CreateRouteList(_rp.wLst);
            } else
                CreaNewPrivatePlaneRoutes();

            __oldPrivatePlaneRouteLst = PrivatePlaneRouteLst.Select(x => {
                var item = new PrivatePlaneRouteModel();
                RollsMary.Share.Utils.CopyClassProperties(x, ref item);
                return item;
            }).ToList();
        }

        private GeteVoucherRp LoadVoucherData(long pBookingRid) {
            var _rt = new GeteVoucherRt() {
                pwBookingRid = pBookingRid,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GeteVoucher(_rt);
        }

        private void LoadVoucherDataCallback(GeteVoucherRp _rp) {
            VoucherLst = new ObservableCollection<SeteVoucherResult>();
            VoucherLst.AddRange(
                _rp?.wLst?.Select(item => new SeteVoucherResult {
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
                    wUpdDt = item.wUpdDt,
                }));

            __oldVoucherLst = VoucherLst.Select(x => {
                var item = new SeteVoucherResult();
                RollsMary.Share.Utils.CopyClassProperties(x, ref item);
                return item;
            }).ToList();
        }

        private GetAdditionalExpenseByBookingRidRp LoadAdditionalExpensesData(long pBookingRid) {
            var _rt = new GetAdditionalExpenseByBookingRidRt() {
                pBookingRid = pBookingRid,
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetAdditionalExpenseByBookingRid(_rt);
        }

        private async void LoadAdditionalExpensesDataCallback(GetAdditionalExpenseByBookingRidRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                var addExpLst = new List<AdditionalExpensesDetails>();

                foreach (var item in _rp.wLst) {
                    var addExp = new AdditionalExpensesDetails();

                    addExp.RowID = item.RowID;

                    addExp.wDebitDate = item.wDebitDate;

                    addExp.wDebitServiceCounter = item.wDebitServiceCounter;
                    addExp.wDebitAccount = item.wDebitAccount;
                    addExp.wDebitClient = item.wDebitClient;

                    addExp.PaymentMethodName = item.PaymentMethodName;
                    addExp.wExpenseTypeName = item.wExpenseTypeName;
                    addExp.wExpenseSubtypeName = item.wExpenseSubtypeName;
                    addExp.wStatusName = item.wStatusName;

                    addExp.wTotalAmt = item.wTotalAmt;
                    addExp.wOrderNo = item.wOrderNo;
                    addExp.wBookingId = item.wBookingRid;
                    addExp.wIsUseBlackCard = item.wIsUseBlackCard;
                    addExp.wCost = item.wCost;
                    addExp.wCrtBy = item.wCrtBy;
                    addExp.wCrtDt = item.wCrtDt;
                    addExp.wCurrcode = item.wCurrcode;
                    addExp.wCurrencyName = item.wCurrencyName;
                    addExp.wExpAmt = item.wExpAmt;
                    addExp.wExpenseSubtype = item.wExpenseSubtype;
                    addExp.wExpenseType = item.wExpenseType;
                    addExp.wPaymentMethod = item.wPaymentMethod;
                    addExp.wReceiptNo = item.wReceiptNo;
                    addExp.wBookingStatus = item.wBookingStatus;
                    addExp.wStatusName = item.wStatusName;
                    addExp.wUpdBy = item.wUpdBy;
                    addExp.wUpdDt = item.wUpdDt;
                    addExp.wRemarks = item.wRemark;
                    addExp.wSeqNo = item.wSeqNo;
                    addExp.wCreatedByCName = item.wCreatedByCName;
                    addExp.wUpdByCName = item.wUpdByCName;
                    addExp.wAgentCode_Display = item.wDebitAccount;
                    addExp.wSpaRid = item.wSpaRid;
                    addExp.wRestaurantRid = item.wRestaurantRid;
                    addExp.wOtherReason = (item.wOtherReason == null ? string.Empty : item.wOtherReason);
                    addExp.wTravelAgencyRid = item.wTravelAgencyRid;

                    if (item.wBookingStatus == "CL" || item.wBookingStatus == "RF") {
                        addExp.wCancelReason = item.wCancelReasonCd;
                        addExp.wCancelDt = item.wCancelDt == null ? DateTime.MinValue : Convert.ToDateTime(item.wCancelDt);
                        addExp.wCancelDebitDt = item.wCancelDebitDt == null ? DateTime.MinValue : Convert.ToDateTime(item.wCancelDebitDt);
                    }

                    addExp.wRefNo = item.wRefNo;
                    addExp.wBookingRefRid = item.wBookingRefRid;
                    addExp.pAdditionalExpensesServiceCounter = await this.LoadAdditionalExpenseServiceCounterData(item.wBookingRefRid);
                    addExp.wDebitServiceCounter = UcStrCounterAndAccountVM.SelectedDebitStrCounter.Title;
                    addExp.pVoucherList = Utils.GetVoucherLst(await Task.Factory.StartNew(() => this.LoadVoucherData(addExp.wBookingRefRid)));
                    addExpLst.Add(addExp);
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

        private async Task<bool> SaveBookingResults() {
            try {
                this.IsBusy = true;

                if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    VoucherLst.AddRange(RemoveVoucherLst);

                    if (new[] { "CL", "RF", "UQ" }.Contains(ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus)) {
                        VoucherLst.Foreach(x => x.wStatus = "T");

                        if (ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult?.Length > 0) {
                            foreach (var _rec in ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult) {
                                if (_rec.wStatus == "A") {
                                    _rec.wPassengerBookingStatus = "CL";
                                }
                            }
                        }
                    }

                    ActionBookingPrivatePlaneResultData.pVoucherResult = VoucherLst.ToArray();
                    ActionBookingPrivatePlaneResultData.pAdditionalExpenseServiceCounter = null;
                }

                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wIsUseBlackCard = ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wIsUseBlackCard == 'Y' ? 'Y' : 'N';

                SetConfirmedNoOfPeople();
                //获取扣数场馆货币
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wCurrCode = this.GetDebitCounterCurrrCode(ActionBookingPrivatePlaneResultData.pBookingResult.wDebitCounterRid);

                var _rt = ActionBookingPrivatePlaneResultData;
                _rt.bActionType = ParamIn.bActionType.ToString()[0];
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
                if (this.PassengerLst?.Any() == true && travelDoc.Count > 0) {
                    travelDoc.AddRange(this.PassengerLst.Where(item => !travelDoc.Any(doc => doc.wSeqNo == item.wPassengerSeqNo)).Select(item => new SetPassengerTravelDocResult {
                        wPassengerDetailsRid = item.RowID,
                        wPersonTravelDocRid = item.wPersonTravelDocRid,
                        wSeqNo = item.wPassengerSeqNo.Value,
                        wUpdBy = item.wUpdBy.ToString(),
                        wUpdDt = item.wUpdDt
                    }).ToArray());
                }
                //设置更新旅游证件参数
                _rt.pSetPassengerTravelDocResult = travelDoc.ToArray();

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
                _rt.pBookingResult.wCancelDate = _rt.pBookingResult.wCancelDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                _rt.pBookingResult.wDepositDebitDate = _rt.pBookingResult.wDepositDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                _rt.pBookingResult.wCancelDebitDate = _rt.pBookingResult.wCancelDebitDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                _rt.pBookingResult.wDebitDate = _rt.pBookingResult.wDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                _rt.pBookingResult.wExpDateTime = _rt.pBookingResult.wExpDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                if (_rt.pSetPrivatePlaneRouteDtlResult != null) {
                    foreach (var item in _rt.pSetPrivatePlaneRouteDtlResult) {
                        item.DepartureDateTime = item.wTakeOffDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);//DepartureDateTime
                        item.ArrivalDateTime = item.wArrivalDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);//DepartureDateTime
                    }
                }

                var _rp = await Task.Factory.StartNew(() => __repository.ActionBookingPrivatePlane(_rt, ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingRid, ParamIn.bActionType));
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgBookingDetailsCaption, ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    ShowMessage(DialogType.Information, Lang.booking_Show_Save_Success);

                    IsInitState = true;
                    RemoveVoucherLst = new ObservableCollection<SeteVoucherResult>();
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
                    #endregion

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

                    this.LoadBookingDataCallback(await Task.Factory.StartNew(() => this.LoadBookingData(_rp.pBookingRid.GetValueOrDefault())));

                    await this.LoadBookingRelatedData(_rp.pBookingRid.GetValueOrDefault(), _rp.pBookingPrivatePlaneRid.GetValueOrDefault());

                    BookingNumberTitle = BookingResultData.wRefNo;
                    await UpdateBookingDetail();
                    PaymentMethod = ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wPaymentMethod;

                    if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                        // StatusText = GetStatusText(PrivatePlaneBookingStatus);
                        ParamIn.bActionType = ActionType.UPDATE;
                    }

                    KeepOldPrivatePlaneBookingValues();
                    this.PreCheckUpdateActionBar();

                    // Send SMS
                    if (ParamIn.bActionType == ActionType.UPDATE &&
                        (ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult != null
                         // &&
                         // 2017-08-07 唔需要Check 有冇乘客 照出Empty String
                         //ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult.Count() > 0
                         ) &&
                         ((ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus != __original_Status &&
                         (ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus == "C" ||
                         ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus == "RF" ||
                         ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus == "CO")) ||
                        __isClickChangeOrder)
                         ) {
                        string _smsTemplateType = "";
                        if (__isClickChangeOrder && ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus == "C") {
                            _smsTemplateType = SMSTemplateType.SMS_CRM_PRIVATEPLANEBOOKING_UPDATE;//改票
                        } else if (ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus == "C")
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
                    __isClickChangeOrder = false;
                    this.IsInitState = false;
                    this.IsDirty = false;
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgBookingDetailsCaption, ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                this.IsBusy = false;
            }

            return true;
        }
        #endregion ASYNC CALLS

        #region PRIVATE FUNCTIONS

        private async void AddCashTransfer() {
            if (__oldBookingPrivatePlaneData.wPaymentMethod == PaymentMethod &&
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
            _model.PrivatePlaneRoute.wLine = PrivatePlaneRouteLst.Count + 1;
            _model.PrivatePlaneRoute.wIsReturn = 'N';
            _model.PrivatePlaneRoute.wStatus = 'A';
            _model.IsEnableReturnBtn = PrivatePlaneRouteLst.Count > 1;
            _model.IsVisibleDeleteBtn = PrivatePlaneRouteLst.Count > 1;
            PrivatePlaneRouteLst.Add(_model);
        }

        private async void AdditionalDetailsCmd(bool pisChangeOrder = false) {
            if (BookingPrivatePlaneResultData.RowID <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_SaveBookingDetailsFirst, string.Concat(Lang.wBookingPrivatePlane)));
            } else {
                AdditionalExpensesDetails _additionalExpensesDetails = new AdditionalExpensesDetails();

                if (pisChangeOrder) {
                    _additionalExpensesDetails.wExpenseSubtype = 10000000010012;
                }
                _additionalExpensesDetails.pAdditionalExpensesServiceCounter = Utils.SetAdditionalExpensesServiceCounter(UcStrCounterAndAccountVM, UcDebitDateVM, UcTravelPackageVM.wEventCodeRid);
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

                this.LoadAdditionalExpensesDataCallback(await Task.Factory.StartNew(() => LoadAdditionalExpensesData(BookingPrivatePlaneResultData.wBookingRid)));
            }
        }

        private void AddPassengerInfo() {
            if (BookingResultData.RowID > 0 && ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingRid > 0) {
                if (!ValidateBooking()) {
                    return;
                }
                if (PassengerLst == null)
                    PassengerLst = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>();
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
                ModelBase _param = new ModelBase() { bData = Utils.GeTempUsedVoucherNo(VoucherLst, UcAdditionalExpensesLstVM), bFunctionCd = ViewModelCode.VOUCHERLST };
                CreatePopup(typeof(eVoucherLstView), "", _param, true);
            } else {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_SaveBookingDetailsFirst, string.Concat(Lang.wBookingPrivatePlane)));
            }
        }

        private void AddVoucherLstData(ModelBase pRtn) {
            var list = pRtn.bData as List<GetVoucherResult>;

            if (list != null && list.Count > 0) {
                foreach (var item in list) {
                    var voucher = new SeteVoucherResult();
                    voucher.wVoucherRid = item.RowID;
                    voucher.wVoucherNo = item.wVoucherRefNo.ToString();
                    voucher.wVoucherType = item.wVoucherType;
                    voucher.wAmount = item.wVoucherValue;
                    voucher.wServiceCounterName = item.wCounterCName;
                    voucher.wServiceCounterRid = item.wCounterRID;
                    voucher.wLineGrp = string.IsNullOrWhiteSpace(item.wCorporateCName) ? string.Empty : item.wCorporateCName;//CurrentLineGrp;
                    voucher.wCurrCode = item.wVoucherCurrCode;
                    voucher.wRemark = item.wRemark;
                    voucher.wTicketType = "PLANE";
                    voucher.wSeqNo = 1;
                    voucher.wStatus = "I";
                    voucher.wCrtDt = RollsMary.Share.Utils.Now;
                    voucher.wCrtBy = base.UpdateUserRid ?? 0;
                    voucher.wUpdBy = base.UpdateUserRid ?? 0;
                    voucher.wUpdDt = RollsMary.Share.Utils.Now;

                    if (ActionBookingPrivatePlaneResultData != null && ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult != null && ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingRid > 0) {
                        voucher.wBookingRid = ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingRid;
                    }

                    if (VoucherLst.FirstOrDefault(x => x.wVoucherRid == item.RowID) == null)
                        VoucherLst.Add(voucher);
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
                        GetPassengerDetailsByBookingId_BookingResult _item = PassengerLst.FirstOrDefault(r => r.RowID == UcPassengerInfoModelData.GetPassengerDetailsResult.RowID);
                        if (_item != null) {
                            PassengerLst.Remove(_item);
                        }
                        result.Remove(result.FirstOrDefault(r => r.RowID == UcPassengerInfoModelData.GetPassengerDetailsResult.RowID));
                    } else if (result.Count > 0) {
                        GetPassengerDetailsByBookingId_BookingResult _item = PassengerLst.FirstOrDefault(r => r.wPassengerSeqNo == UcPassengerInfoModelData.GetPassengerDetailsResult.wPassengerSeqNo);
                        if (_item != null) {
                            PassengerLst.Remove(_item);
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
                        if (PassengerLst == null)
                            PassengerLst = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>();
                        PassengerLst.Add(UcPassengerInfoModelData.GetPassengerDetailsResult);
                    }
                    result.Add(_setPassengerDetailsResult);
                    ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult = result.ToArray();
                    UpdateBookingByPassengerActions();
                }

                SetConfirmedNoOfPeople();
            }
        }

        private bool ComparePrivatePlaneRouteLstChanges() {
            if (PrivatePlaneRouteLst == null && __oldPrivatePlaneRouteLst != null && __oldPrivatePlaneRouteLst.Count > 0)
                return true;
            if (__oldPrivatePlaneRouteLst == null && PrivatePlaneRouteLst != null && PrivatePlaneRouteLst.Count > 0)
                return true;
            if (PrivatePlaneRouteLst != null && __oldPrivatePlaneRouteLst != null) {
                if (PrivatePlaneRouteLst.Count != __oldPrivatePlaneRouteLst.Count) {
                    return true;
                } else {
                    for (int i = 0; i < __oldPrivatePlaneRouteLst.Count(); i++) {
                        if (__oldPrivatePlaneRouteLst[i].DepartureAirport != PrivatePlaneRouteLst[i].DepartureAirport ||
                            __oldPrivatePlaneRouteLst[i].DepartureDateTime != PrivatePlaneRouteLst[i].DepartureDateTime ||
                            __oldPrivatePlaneRouteLst[i].ArrivalAirport != PrivatePlaneRouteLst[i].ArrivalAirport ||
                            __oldPrivatePlaneRouteLst[i].ArrivalDateTime != PrivatePlaneRouteLst[i].ArrivalDateTime ||
                            __oldPrivatePlaneRouteLst[i].PrivatePlaneRoute.wIsReturn != PrivatePlaneRouteLst[i].PrivatePlaneRoute.wIsReturn)
                            return true;
                    }
                }
            }
            return false;
        }

        private bool CompareVoucherChanges() {
            // Voucher check
            if (VoucherLst != null && __oldVoucherLst != null && __oldVoucherLst.Count != VoucherLst.Count)
                return true;
            else {
                if (RemoveVoucherLst.Count > 0)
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
            base.Run_CloseCommand();
            ModelBase _param = new ModelBase() { bData = ActionBookingPrivatePlaneResultData, bActionType = ActionType.COPY, bFunctionCd = ViewModelCode.PRIVATEPLANETICKETBOOKINGLST, bRowID = ParamIn.bRowID };
            CreatePopup(typeof(BookingPrivatePlaneDtlView), string.Empty, _param, true, _param.bActionType);
        }

        private void CreaNewPrivatePlaneRoutes() {
            var _routeLst = new ObservableCollection<PrivatePlaneRouteModel>();
            var _route = new PrivatePlaneRouteModel {
                PrivatePlaneRoute = new GetPrivatePlaneRouteDtlLstResult() { wLine = 1, wIsReturn = 'N' },
                ArrivalAirport = new Option(),
                DepartureAirport = new Option(),
                City = new Option(),
                DepartureDateTime = DateTime.Now,
                ArrivalDateTime = DateTime.Now
            };

            _routeLst.Add(_route);

            this.PrivatePlaneRouteLst = _routeLst;
        }

        private void CreaNewPrivatePlaneRoutesCopy(IEnumerable<GetPrivatePlaneRouteDtlLstResult> list) {
            List<PrivatePlaneRouteModel> _privatePlaneRouteList = new List<PrivatePlaneRouteModel>();
            int wLineCount = 1;
            foreach (var item in list) {
                PrivatePlaneRouteModel _routeModel = new PrivatePlaneRouteModel();
                _routeModel.PrivatePlaneRoute = new GetPrivatePlaneRouteDtlLstResult();
                _routeModel.PrivatePlaneRoute.wLine = wLineCount;
                _routeModel.ArrivalAirport = AirportLst.Where(x => x.Key == item.wArrivalAirportRid.ToString()).FirstOrDefault(); ;
                _routeModel.DepartureAirport = AirportLst.Where(x => x.Key == item.wDepartureAirportRid.ToString()).FirstOrDefault();
                _routeModel.City = CityLst.Where(x => x.Key == item.wCityCd).FirstOrDefault(); ;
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
                PrivatePlaneRouteLst = new ObservableCollection<PrivatePlaneRouteModel>(_privatePlaneRouteList);
                wLineCount++;
            }
        }

        private UcPassengerInfoModel CreatePassengerInfoDetails(GetPassengerDetailsByBookingId_BookingResult pResult, bool isNew) {
            var _passenger = new UcPassengerInfoModel();
            // #29065	: Pass Account instead of client.

            _passenger.ReqAgentCode = UcStrCounterAndAccountVM.wAccountRequested;

            if (!isNew && ActionBookingPrivatePlaneResultData != null && pResult != null) {
                _passenger.BookingRefNo = pResult.wRefNo;
                _passenger.GetPassengerDetailsResult = pResult;
                _passenger.ReqAgentCodeIn = pResult.wRequesterAcc;
                _passenger.BookingClientStatus = _passenger.GetPassengerDetailsResult.wPassengerBookingStatus;
                if (ActionBookingPrivatePlaneResultData.pSetPassengerTravelDocResult != null) {
                    var _passengerInfoLst = ActionBookingPrivatePlaneResultData.pSetPassengerTravelDocResult.ToList();
                    List<SetPassengerTravelDocResult> _passengerTravelDocLst = new List<SetPassengerTravelDocResult>();
                    foreach (var item in _passengerInfoLst) {
                        if (item.wSeqNo == pResult.wPassengerSeqNo)
                            _passengerTravelDocLst.Add(item);
                    }
                    _passenger.SetPassengerTravelDocResult = _passengerTravelDocLst;
                }
            }

            if (isNew) {
                _passenger.GetPassengerDetailsResult = new GetPassengerDetailsByBookingId_BookingResult();
                _passenger.GetPassengerDetailsResult.wCrtDt = RollsMary.Share.Utils.Now;
                _passenger.GetPassengerDetailsResult.wCrtBy = base.UpdateUserRid ?? 0;
                _passenger.GetPassengerDetailsResult.wStatus = "A";
                _passenger.GetPassengerDetailsResult.RowID = 0;
                _passenger.ReqAgentCodeIn = Convert.ToInt64(UcStrCounterAndAccountVM.wAccountRequested);
                _passenger.GetPassengerDetailsResult.wPassengerSeqNo = (PassengerLst.Max(x => x.wPassengerSeqNo)) == null ? 1 : PassengerLst.Max(x => x.wPassengerSeqNo) + 1;
                _passenger.BookingRefNo = Utils.GetPassengerRefNo(BookingResultData.wRefNo, _passenger.GetPassengerDetailsResult.wPassengerSeqNo);
            }
            _passenger.wDebitDt = UcDebitDateVM.wDebitDate;
            _passenger.wExpDt = UcDebitDateVM.wExpenseDateTime;
            _passenger.BookingStatus = Status;
            _passenger.BookingType = BookingType.PRIVATEPLANE;
            _passenger.BookingRid = ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingRid;

            return _passenger;
        }

        private void CreateRouteList(GetPrivatePlaneRouteDtlLstResult[] _list) {
            PrivatePlaneRouteModel _routeModel = null;
            PrivatePlaneRouteLst = new ObservableCollection<Model.PrivatePlaneRouteModel>();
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

                var _result = CRM.Share.Global.OptionLst.AirportLst.GetAirportLst(isIncludeTerminate: true);
                _routeModel.DepartureAirport = _result?.Where(x => x.Key == _routeModel.PrivatePlaneRoute.wDepartureAirportRid.ToString()).FirstOrDefault();
                _routeModel.ArrivalAirport = _result?.Where(x => x.Key == _routeModel.PrivatePlaneRoute.wArrivalAirportRid.ToString()).FirstOrDefault();
                _routeModel.City = CityLst.Where(x => x.Key == _routeModel.PrivatePlaneRoute.wCityCd).FirstOrDefault();

                if (item.wTakeOffDt > DateTime.MinValue) {
                    //_routeModel.DepartureDateTime = item.wTakeOffDt;
                    _routeModel.DepartureDateTime = string.IsNullOrEmpty(item.DepartureDateTime) ? item.wTakeOffDt : Convert.ToDateTime(item.DepartureDateTime);
                }
                _routeModel.IsVisibleDeleteBtn = PrivatePlaneRouteLst.Count > 1;

                if (BookingFlightTypeKey == BookingFlightType.ROUND.ToString())    //BookingFlightType.RoundTrip
                    _routeModel.IsEnableReturnBtn = false;
                else
                    _routeModel.IsEnableReturnBtn = PrivatePlaneRouteLst.Count >= 1;

                _privatePlaneRouteList.Add(_routeModel);
                _privatePlaneRouteList.OrderBy(x => x.PrivatePlaneRoute.wLine);

                PrivatePlaneRouteLst = new ObservableCollection<PrivatePlaneRouteModel>(_privatePlaneRouteList);
            }
        }

        private void DeleteAdditonalExpenseDetails(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "ADDITIONALEXPENSESLST");
            }
        }

        private void DeleteFlightDetails(object pRecord) {
            PrivatePlaneRouteLst.Remove(pRecord as PrivatePlaneRouteModel);
        }

        private void DeletePassengerInfo(object pRecord) {
            Check_ActionCodeProcess("DELPASSENGER", new ModelBase() { bData = pRecord }, "PRIVATEPLANETICKETBOOKINGDTL");
        }

        private async void EditAdditonalExpenseDetails(object pRecord) {
            AdditionalExpensesDetails result = pRecord as AdditionalExpensesDetails;
            ModelBase _param = new ModelBase() { bData = new GetAdditionalExpenseResult(), bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bPageActionType = "AdditionalExpenseDetails";
            _param.bRowID = result.wBookingRefRid;
            _param.bMsg = "Private Plane";
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.UPDATE, true, false);

            this.LoadAdditionalExpensesDataCallback(await Task.Factory.StartNew(() => LoadAdditionalExpensesData(BookingPrivatePlaneResultData.wBookingRid)));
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

        private string GetStatusText(string pStatusCd) {
            string statusFullText = pStatusCd;
            if (!string.IsNullOrEmpty(pStatusCd)) {
                Option selectedStatus = PrivatePlaneStatusLst.FirstOrDefault(status => string.Compare(status.Key.Trim(), pStatusCd.Trim(), true) == 0);
                if (selectedStatus != null) {
                    statusFullText = selectedStatus.Title;
                }
            }
            return statusFullText;
        }

        private void KeepOldBookingObj() {
            UcStrCounterAndAccountVM.SetOldObject();
            __oldBookingResultData = (SetBookingResult)RollsMary.Share.Utils.CloneObject(ActionBookingPrivatePlaneResultData.pBookingResult);
            __oldBookingResultData.wTravePkgRid = (string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) || !UcTravelPackageVM.IsUseTravelPackage) ? -1 : Convert.ToInt64(UcTravelPackageVM.wTravePkgRid);
        }

        private void KeepOldPrivatePlaneBookingValues() {
            __oldBookingPrivatePlaneData = (GetBookingPrivatePlaneResult)RollsMary.Share.Utils.CloneObject(ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult);
            __oldBookingPrivatePlaneData.wTotalAmt = TotalAmount;
            __oldBookingPrivatePlaneData.wSupplier = SelectedSupplierTypeCd;
            if (SupplierTypeLst != null && SupplierTypeLst.Count > 0 && SelectedSupplierTypeCd != null) {
                SupplierType = SupplierTypeLst.Where(obj => obj.Key == SelectedSupplierTypeCd).FirstOrDefault();
            }
            __oldBookingPrivatePlaneData.wPaymentMethod = PaymentMethod;
            __oldBookingPrivatePlaneData.wHasWifi = ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wHasWifi;
            __oldBookingPrivatePlaneData.wTravelAgencyRid = (__oldBookingPrivatePlaneData.wTravelAgencyRid.HasValue && __oldBookingPrivatePlaneData.wTravelAgencyRid > 0) ? __oldBookingPrivatePlaneData.wTravelAgencyRid : -1;
            __oldBookingResultData = (SetBookingResult)RollsMary.Share.Utils.CloneObject(ActionBookingPrivatePlaneResultData.pBookingResult);
            __oldBookingResultData.wCancelReasonCd = UcDebitDateVM.wCancelReason;
            __oldBookingResultData.wOtherReason = UcDebitDateVM.wOtherReason;
            if (__oldBookingResultData.wTravePkgRid < 1)
                __oldBookingResultData.wTravePkgRid = -1;
        }

        private async Task UpdateBookingDetail() {
            if (BookingResultData != null) {
                // assign values to service counter user control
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
                UcDebitDateVM.wDebitDate = BookingResultData.wDebitDt;
                UcDebitDateVM.wExpenseDateTime = string.IsNullOrEmpty(BookingResultData.wExpDateTime) ? BookingResultData.wExpDt : Convert.ToDateTime(BookingResultData.wExpDateTime);
                UcDebitDateVM.wCancelDate = BookingResultData.wCancelDt;
                UcDebitDateVM.Status = BookingPrivatePlaneResultData.wBookingStatus;
                UcDebitDateVM.wCancelDebitDate = BookingResultData.wCancelDebitDt;
                UcDebitDateVM.wCancelReason = BookingResultData.wCancelReasonCd;
                UcDebitDateVM.wOtherReason = BookingResultData.wOtherReason;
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

        private async Task LoadBookingDetailDataCopy(ActionBookingPrivatePlaneRt actionBookingPrivatePlaneDetail) {
            if (actionBookingPrivatePlaneDetail != null) {
                // assign values to service counter user control
                UcStrCounterAndAccountVM.IsEditMode = true;

                await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(
                    actionBookingPrivatePlaneDetail.pBookingResult.wDebitCounterRid,
                    actionBookingPrivatePlaneDetail.pBookingResult.wReqCounterRid,
                    actionBookingPrivatePlaneDetail.pBookingResult.wReqAgentCodeIn,
                    actionBookingPrivatePlaneDetail.pBookingResult.wDebitAgentCodeIn,
                    actionBookingPrivatePlaneDetail.pBookingResult.wAsstBooker,
                    actionBookingPrivatePlaneDetail.pBookingResult.wAssBookerTel,
                    actionBookingPrivatePlaneDetail.pBookingResult.wReqCustomerRid,
                    actionBookingPrivatePlaneDetail.pBookingResult.wReqDepartment,
                    actionBookingPrivatePlaneDetail.pBookingResult.wReqUserRid,
                    actionBookingPrivatePlaneDetail.pBookingResult.wDebitCustomerRid,
                    actionBookingPrivatePlaneDetail.pBookingResult.wApprovalAgentCodeIn,
                    actionBookingPrivatePlaneDetail.pBookingResult.wCoordinator,
                    actionBookingPrivatePlaneDetail.pBookingResult.wIsUser,
                    actionBookingPrivatePlaneDetail.pBookingResult.wUser,
                    actionBookingPrivatePlaneDetail.pBookingResult.wAsstBookerEmail,
                    actionBookingPrivatePlaneDetail.pBookingResult.wDeptFollwedCd,
                    actionBookingPrivatePlaneDetail.pBookingResult.wStaffFollwedRid,
                    actionBookingPrivatePlaneDetail.pBookingResult.wStaffTelephone,
                    actionBookingPrivatePlaneDetail.pBookingResult.wOwnerAuthTelephone,
                    0);
            }
        }

        private async Task LoadBookingDetailsByTravelPackage(SetBookingResult pBookingResult) {
            UcStrCounterAndAccountVM.IsEditMode = true;
            if (pBookingResult != null) {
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
            }
        }

        private void UpdatePrivatePlaneBookingDetail() {
            if (BookingPrivatePlaneResultData != null) {
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.RowID = BookingPrivatePlaneResultData.RowID;
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingRid = BookingPrivatePlaneResultData.wBookingRid;
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wStatus = BookingPrivatePlaneResultData.wStatus;
                BookingNumberTitle = ActionBookingPrivatePlaneResultData.pBookingResult.wRefNo = BookingPrivatePlaneResultData.wRefNo;

                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wOrderNo = BookingPrivatePlaneResultData.wOrderNo;
                PaymentMethod = BookingPrivatePlaneResultData.wPaymentMethod;
                if (!string.IsNullOrEmpty(BookingPrivatePlaneResultData.wSupplier)) {
                    if (BookingPrivatePlaneResultData.wSupplier.ToUpper().Trim() == "HOTEL" || BookingPrivatePlaneResultData.wSupplier.ToUpper().Trim() == "HO") {
                        SelectedSupplierTypeCd = ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wSupplier = "HO";
                        ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wHotelRid = BookingPrivatePlaneResultData.wHotelRid;
                        ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wTravelAgencyRid = null;
                        CanShowAgencyList = false;
                        CanShowHotelList = true;
                        if (SupplierTypeLst != null && SupplierTypeLst.Count > 0 && SelectedSupplierTypeCd != null) {
                            SupplierType = SupplierTypeLst.Where(obj => obj.Key == SelectedSupplierTypeCd).FirstOrDefault();
                        }
                    } else {
                        SelectedSupplierTypeCd = ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wSupplier = "TA";
                        ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wTravelAgencyRid = BookingPrivatePlaneResultData.wTravelAgencyRid;
                        ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wHotelRid = null;
                        CanShowHotelList = false;
                        CanShowAgencyList = true;
                        if (SupplierTypeLst != null && SupplierTypeLst.Count > 0 && SelectedSupplierTypeCd != null) {
                            SupplierType = SupplierTypeLst.Where(obj => obj.Key == SelectedSupplierTypeCd).FirstOrDefault();
                        }
                    }
                }
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wPlaneModel = BookingPrivatePlaneResultData.wPlaneModel;
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wSeatNo = BookingPrivatePlaneResultData.wSeatNo;

                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wReceiptNo = BookingPrivatePlaneResultData.wReceiptNo;
                if (!string.IsNullOrEmpty(BookingPrivatePlaneResultData.wIsSmoking))
                    ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wIsSmoking = BookingPrivatePlaneResultData.wIsSmoking.Trim();
                else
                    ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wIsSmoking = "N";

                if (!string.IsNullOrEmpty(BookingPrivatePlaneResultData.wHasWifi))
                    ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wHasWifi = BookingPrivatePlaneResultData.wHasWifi.Trim();
                else
                    ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wHasWifi = "N";

                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wServiceLang = BookingPrivatePlaneResultData.wServiceLang;

                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wNoOfServiceStaff = BookingPrivatePlaneResultData.wNoOfServiceStaff;
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wExpAmt = BookingPrivatePlaneResultData.wExpAmt;
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wCurrCode = BookingPrivatePlaneResultData.wCurrCode;

                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wExtraFee = BookingPrivatePlaneResultData.wExtraFee;
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wConfirmPassengerNo = BookingPrivatePlaneResultData.wConfirmPassengerNo;
                Quantity = !string.IsNullOrEmpty(ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wConfirmPassengerNo) ? Convert.ToInt32(ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wConfirmPassengerNo) : 0;
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wRemark = BookingPrivatePlaneResultData.wRemark;
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wChangeOrderCount = BookingPrivatePlaneResultData.wChangeOrderCount;

                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wIsUseBlackCard = BookingPrivatePlaneResultData.wIsUseBlackCard;
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wTotalCost = BookingPrivatePlaneResultData.wTotalCost;

                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingNo = BookingPrivatePlaneResultData.wBookingNo;
                ServiceLangNameText = !string.IsNullOrEmpty(ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wServiceLang) ? ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wServiceLang : string.Empty;
                if (BookingPrivatePlaneResultData.wBookingStatus != null && !string.IsNullOrEmpty(BookingPrivatePlaneResultData.wBookingStatus)) {
                    if (BookingPrivatePlaneResultData.wBookingStatus.ToUpper().Equals("CO")) {
                        ChangeStatus = new Option() { Key = PRIVATE_PLANE_STATUS.CHANGE_ORDER, Title = "Change Order" };
                        ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus = PRIVATE_PLANE_STATUS.CHANGE_ORDER;
                    } else {
                        ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus = BookingPrivatePlaneResultData.wBookingStatus;
                    }
                }

                if (BookingPrivatePlaneResultData.wBookingRid >= 0)
                    TicketNo = "P" + BookingPrivatePlaneResultData.wBookingRid.ToString();
                PrivatePlaneBookingStatus = BookingPrivatePlaneResultData.wBookingStatus;
                TotalAmount = BookingPrivatePlaneResultData.wTotalAmt;

                UcDebitDateVM.UcUpdatedbyVM.wUpdByCName = BookingPrivatePlaneResultData.wUpdByCName;
                UcDebitDateVM.UcUpdatedbyVM.wUpdDt = BookingPrivatePlaneResultData.wUpdDt;
                UcDebitDateVM.UcUpdatedbyVM.wCreateDate = BookingPrivatePlaneResultData.wCrtDt;
                UcDebitDateVM.UcUpdatedbyVM.wCreatedByCName = BookingPrivatePlaneResultData.wCreatedByCName;
                UcDebitDateVM.UcUpdatedbyVM.IsShow = true;
                KeepOldPrivatePlaneBookingValues();
            }
        }

        private void LoadPrivatePlaneBookingDetailDataCopy(ActionBookingPrivatePlaneRt tempActionBookingPrivatePlaneResultDataCopy) {
            ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wOrderNo = tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wOrderNo;
            PaymentMethod = tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wPaymentMethod;
            if (!string.IsNullOrEmpty(tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wSupplier)) {
                if (tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wSupplier.ToUpper().Trim() == "HOTEL" || tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wSupplier.ToUpper().Trim() == "HO") {
                    SelectedSupplierTypeCd = tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wSupplier = "HO";
                    ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wHotelRid = tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wHotelRid;
                    ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wTravelAgencyRid = null;
                    CanShowAgencyList = false;
                    CanShowHotelList = true;
                    if (SupplierTypeLst != null && SupplierTypeLst.Count > 0 && SelectedSupplierTypeCd != null) {
                        SupplierType = SupplierTypeLst.Where(obj => obj.Key == SelectedSupplierTypeCd).FirstOrDefault();
                    }
                } else {
                    SelectedSupplierTypeCd = tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wSupplier = "TA";
                    ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wTravelAgencyRid = tempActionBookingPrivatePlaneResultDataCopy.pBookingPrivatePlaneResult.wTravelAgencyRid;
                    ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wHotelRid = null;
                    CanShowHotelList = false;
                    CanShowAgencyList = true;
                    if (SupplierTypeLst != null && SupplierTypeLst.Count > 0 && SelectedSupplierTypeCd != null) {
                        SupplierType = SupplierTypeLst.Where(obj => obj.Key == SelectedSupplierTypeCd).FirstOrDefault();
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

        private async Task LoadPrivatePlaneRouteViewModelCopy(long pBookingPrivatePlaneRid) {
            if (!string.IsNullOrEmpty(BookingFlightTypeKey) && BookingFlightTypeKey == BookingFlightType.MULTI.ToString())    //BookingFlightType.MultiCity
                IsVisibileAddFlightBtn = true;

            var _rt = new GetPrivatePlaneRouteDtlLstRt() {
                pStatus = 'A',
                pBookingPrivatePlaneRid = pBookingPrivatePlaneRid,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = await Task.Factory.StartNew(() => __repository.GetPrivatePlaneRouteDtlLst(_rt));
            if (_rp.msg == "OK") {
                if (_rp.wLst?.Length > 0)
                    CreaNewPrivatePlaneRoutesCopy(_rp.wLst);
            } else
                CreaNewPrivatePlaneRoutes();
        }

        private void LockUnLockFields(string status) {
            PrivatePlaneBookingStatus = status;
            UpdateUIbyBookingStatus();
            UpdateGridVisibilityHandler(status);
            UcAdditionalExpensesLstVM.IsVisibleAddAdditionalExpBtn = AdditionalExpGridStatusHandler.AddVisibility;
            UcAdditionalExpensesLstVM.IsVisibleDeleteAdditionalExpBtn = AdditionalExpGridStatusHandler.DeleteVisibility;
            UcAdditionalExpensesLstVM.IsVisibleEditAdditionalExpBtn = AdditionalExpGridStatusHandler.EditVisibility;

            #region Booking Related Expenses Transaction
            UcBookingRelatedExpTranVM.IsVisible = true;
            #endregion Booking Related Expenses Transaction
        }

        private async void OnDeleteAdditionalExpenseData(AdditionalExpensesDetails result) {
            var _rt = new ActionBookingAdditionalExpensesRt();

            Utils.SetAdditionalExpensesDetailsForDelete(result, ref _rt);
            _rt.pBookingResult.wBookingStatus = "DL";
            _rt.bActionType = 'D';
            _rt.bMainCompNo = LoginInfo.wCompMainNo;
            _rt.bNonceToken = __nonceGuid;
            _rt.bIp = LoginInfo.wCurrentIp;

            var _rp = await Task.Factory.StartNew(() => __repository.ActionBookingAdditionalExpenses(_rt, result.wBookingRefRid, ActionType.DELETE));
            if (!_rp.msg.Equals("OK")) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Additional Expenses Booking", ParamIn.bActionType.ToString(), _rp.msg));
            } else {
                this.LoadAdditionalExpensesDataCallback(await Task.Factory.StartNew(() => LoadAdditionalExpensesData(BookingPrivatePlaneResultData.wBookingRid)));
            }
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
            int infoIndex = PassengerLst.IndexOf(pRecord);
            if (infoIndex > -1) {
                PassengerLst[infoIndex].wPassengerBookingStatus = "DL";
                PassengerLst[infoIndex].wStatus = "T";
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
            if (VoucherLst != null && pRecord != null) {
                VoucherLst.Remove(pRecord);
                pRecord.wStatus = "T";
                RemoveVoucherLst.Add(pRecord);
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
                UcDebitDateVM.Status = PrivatePlaneBookingStatus;
                UcDebitDateVM.wCancelDate = DateTime.Now.Date;
                UcDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
                UcStrCounterAndAccountVM.wDepositAmt = 0;
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                StatusText = GetStatusText(PrivatePlaneBookingStatus);
                //LockUnLockFields(PrivatePlaneBookingStatus);
                UcDebitDateVM.IsCancelVisible = true;
                UcDebitDateVM.IsCancelDebitVisible = true;
                UcDebitDateVM.IsEnable = true;
            }
        }

        private void RemoveVoucher(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "VOUCHERLST");
            }
        }

        private void SetAdditionalExpenseServiceCounter() {
            ActionBookingPrivatePlaneResultData.pAdditionalExpenses = SetAdditionalExpensesList();
        }

        private AdditionalExpensesResult[] SetAdditionalExpensesList() {
            var addExpLst = new List<AdditionalExpensesResult>();

            if (UcAdditionalExpensesLstVM?.AdditionalExpensesList?.Count > 0) {
                foreach (var item in UcAdditionalExpensesLstVM.AdditionalExpensesList) {
                    var addExp = new AdditionalExpensesResult();
                    addExp.SetAdditionalExpenses = new SetAdditionalExpensesResult();

                    addExp.SetAdditionalExpenses.RowID = item.RowID;
                    addExp.SetAdditionalExpenses.PaymentMethodName = item.PaymentMethodName;
                    addExp.SetAdditionalExpenses.wBookingRid = item.wBookingId;
                    addExp.SetAdditionalExpenses.wBookingRefRid = item.wBookingRefRid;
                    addExp.SetAdditionalExpenses.wCost = item.wCost;
                    addExp.SetAdditionalExpenses.wCrtBy = item.wCrtBy;
                    addExp.SetAdditionalExpenses.wCrtDt = item.wCrtDt;
                    addExp.SetAdditionalExpenses.wCurrcode = item.wCurrcode;
                    addExp.SetAdditionalExpenses.wExpAmt = item.wExpAmt;
                    addExp.SetAdditionalExpenses.wExpenseSubtype = item.wExpenseSubtype;
                    addExp.SetAdditionalExpenses.wExpenseSubtypeName = item.wExpenseSubtypeName;
                    addExp.SetAdditionalExpenses.wExpenseType = item.wExpenseType;
                    addExp.SetAdditionalExpenses.wExpenseTypeName = item.wExpenseTypeName;
                    addExp.SetAdditionalExpenses.wIsUseBlackCard = item.wIsUseBlackCard;
                    addExp.SetAdditionalExpenses.wOrderNo = item.wOrderNo;
                    addExp.SetAdditionalExpenses.wPaymentMethod = item.wPaymentMethod;
                    addExp.SetAdditionalExpenses.wReceiptNo = string.IsNullOrWhiteSpace(item.wReceiptNo) ? string.Empty : item.wReceiptNo;
                    addExp.SetAdditionalExpenses.wRemark = item.wRemarks;
                    addExp.SetAdditionalExpenses.wSeqNo = item.wSeqNo;
                    addExp.SetAdditionalExpenses.wBookingStatus = item.wBookingStatus;
                    addExp.SetAdditionalExpenses.wStatusName = item.wStatusName;
                    addExp.SetAdditionalExpenses.wTotalAmt = item.wTotalAmt;
                    addExp.SetAdditionalExpenses.wUpdBy = item.wUpdBy;
                    addExp.SetAdditionalExpenses.wUpdDt = item.wUpdDt;
                    addExp.SetAdditionalExpenses.wSpaRid = item.wSpaRid;
                    addExp.SetAdditionalExpenses.wRestaurantRid = item.wRestaurantRid;
                    addExp.SetAdditionalExpenses.wTravelAgencyRid = item.wTravelAgencyRid;
                    if (item.pAdditionalExpensesServiceCounter != null) {
                        addExp.wSetBookingResult = SetBookingDetailsFromAdditionalExpensesServiceCounter(item.pAdditionalExpensesServiceCounter);
                        addExp.wSetBookingResult.wOtherReason = string.IsNullOrEmpty(item.wOtherReason) ? string.Empty : item.wOtherReason;

                        if (addExp.wSetBookingResult.RowID == 0) {
                            if (item.wBookingRefRid == 0) {
                                addExp.wSetBookingResult.RowID = item.RowID;
                            } else {
                                addExp.wSetBookingResult.RowID = item.wBookingRefRid;
                            }
                        }
                        // Set cancel reson and date
                        if (item.wBookingStatus == "CL" || item.wBookingStatus == "RF") {
                            addExp.wSetBookingResult.wCancelDt = item.wCancelDt;
                            addExp.wSetBookingResult.wCancelReasonCd = string.IsNullOrWhiteSpace(item.wCancelReason) ? string.Empty : item.wCancelReason;
                            addExp.wSetBookingResult.wOtherReason = (string.IsNullOrWhiteSpace(item.wOtherReason) ? string.Empty : item.wOtherReason);
                        }

                        addExp.wSetBookingResult.wGiftReasonCd = item.wGiftReasonCd;
                    }

                    addExp.wSeteVoucherList = item.pVoucherList?.Select(voucher => new SeteVoucherResult {
                        RowID = voucher.RowID,
                        wVoucherRid = voucher.wVoucherRid,
                        wVoucherNo = voucher.wVoucherNo,
                        wVoucherType = voucher.wVoucherType,
                        wAmount = voucher.wAmount,
                        wServiceCounterName = voucher.wServiceCounterName,
                        wServiceCounterRid = voucher.wServiceCounterRid,
                        wLineGrp = string.IsNullOrWhiteSpace(voucher.wLineGrp) ? string.Empty : voucher.wLineGrp,
                        wCurrCode = voucher.wCurrCode,
                        wRemark = voucher.wRemark,
                        wTicketType = voucher.wVoucherType,
                        wSeqNo = 1,
                        wStatus = voucher.wStatus,
                        wCrtDt = voucher.wCrtDt,
                        wCrtBy = voucher.wCrtBy,
                        wUpdBy = voucher.wUpdBy,
                        wUpdDt = voucher.wUpdDt,
                        wBookingRid = item?.wBookingRefRid ?? 0
                    }).ToArray();

                    addExpLst.Add(addExp);
                }
            }
            return addExpLst.ToArray();
        }

        private void SetAdditionalFee() {
            AdditionalFee = 0;
            if (UcAdditionalExpensesLstVM.AdditionalExpensesList != null && UcAdditionalExpensesLstVM.AdditionalExpensesList.Count > 0) {
                var _additionalExpensesLst = UcAdditionalExpensesLstVM.AdditionalExpensesList.Where(a => a.wBookingStatus.ToUpper().Equals("C") || a.wBookingStatus.ToUpper().Equals("P"));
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
            ActionBookingPrivatePlaneResultData.pBookingResult.wDebitDt = (DateTime)UcDebitDateVM.wDebitDate;
            ActionBookingPrivatePlaneResultData.pBookingResult.wExpDt = (DateTime)UcDebitDateVM.wExpenseDateTime;
            ActionBookingPrivatePlaneResultData.pBookingResult.wOtherReason = string.Empty;
            if (new string[] { "RF", "CL" }.Contains(ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus.ToUpper())) {
                ActionBookingPrivatePlaneResultData.pBookingResult.wCancelDt = UcDebitDateVM.wCancelDate;
                ActionBookingPrivatePlaneResultData.pBookingResult.wCancelBy = LoginInfo.wUserRid;
                ActionBookingPrivatePlaneResultData.pBookingResult.wCancelReasonCd = UcDebitDateVM.wCancelReason;
                ActionBookingPrivatePlaneResultData.pBookingResult.wOtherReason = UcDebitDateVM.wOtherReason == null ? string.Empty : UcDebitDateVM.wOtherReason;
                if (ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus.ToUpper() == "RF") {
                    ActionBookingPrivatePlaneResultData.pBookingResult.wCancelDebitDt = (UcDebitDateVM.wCancelDebitDate).Equals(null) ? DateTime.Now.Date : UcDebitDateVM.wCancelDebitDate;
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
            ActionBookingPrivatePlaneResultData.pBookingResult.wBookingStatus = ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus ?? "P";
            ActionBookingPrivatePlaneResultData.pBookingResult.wCoordinator = UcStrCounterAndAccountVM.wCoordinator;
            ActionBookingPrivatePlaneResultData.pBookingResult.wIsUser = UcStrCounterAndAccountVM.IsUser ? 'Y' : 'N';
            ActionBookingPrivatePlaneResultData.pBookingResult.wUser = UcStrCounterAndAccountVM.wUser;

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

            if (!string.IsNullOrEmpty(UcDebitDateVM.wCancelReason))
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wCancelReason = UcDebitDateVM.wCancelReason;
            else
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wCancelReason = string.Empty;

            if (UcDebitDateVM.wCancelDate != null)
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wCancelDt = UcDebitDateVM.wCancelDate.GetValueOrDefault();
            else
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wCancelDt = DateTime.Now.Date;
            ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wServiceLang = ServiceLangNameText;
        }

        private void SetConfirmedNoOfPeople() {
            if (PassengerLst != null && PassengerLst.Count > 0)
                Quantity = PassengerLst.Where(r => r.wStatus.ToUpper().Equals("A") || r.wPassengerBookingStatus.ToUpper().Equals("C")).Count();
            if (ActionBookingPrivatePlaneResultData != null && ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult != null)
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wConfirmPassengerNo = Quantity.ToString();
        }

        private void SetControlLockForCancelled() {
            //Booking Date
            UcDebitDateVM.IsEnable = true;
            if (BookingResultData != null) {
                UcDebitDateVM.wCancelDebitDate = BookingResultData.wCancelDebitDt.HasValue ? BookingResultData.wCancelDebitDt : DateTime.Now.Date;
                UcDebitDateVM.wCancelDate = BookingResultData.wCancelDt.HasValue ? BookingResultData.wCancelDt : DateTime.Now.Date;
            } else {
                UcDebitDateVM.wCancelDate = DateTime.Now.Date;
                UcDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
            }

            UcDebitDateVM.IsCancelReasonEnable = true;
            UcDebitDateVM.IsCancelVisible = true;
            UcDebitDateVM.IsDebitDateEnable = false;
            UcDebitDateVM.IsExpenseDateEnable = false;
            UcDebitDateVM.IsCancelDebitVisible = false;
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
            UcDebitDateVM.IsCancelDebitVisible = true;
            UcDebitDateVM.IsCancelVisible = true;
            UcDebitDateVM.IsCancelReasonEnable = true;
            UcTravelPackageVM.IsEnable = false;
        }

        private void SetControlLockForUnqualified() {
            SetControlLockForCancelled();
            UcDebitDateVM.IsCancelVisible = false;
            UcDebitDateVM.IsCancelDebitVisible = false;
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
            UcDebitDateVM.IsEnable = false;
            UcDebitDateVM.IsExpenseDateEnable = false;
            UcDebitDateVM.IsDebitDateEnable = false;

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
            UcDebitDateVM.IsEnable = true;
            UcDebitDateVM.IsExpenseDateEnable = true;
            UcDebitDateVM.IsDebitDateEnable = true;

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
            UcDebitDateVM.IsEnable = true;
        }

        private SetPassengerDetailsResult[] GetPassengerLst() {
            return this.PassengerLst.Select(item => new SetPassengerDetailsResult {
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
                wOtherReason = item.wOtherReason == null ? string.Empty : item.wOtherReason,
                wIsWaiting = 'N',
                wRefRid = item.wRefRid,
                wPassengerSeqNo = item.wPassengerSeqNo,
                wPassengerBookingStatus = item.wPassengerBookingStatus,
                wRouteRid = -1,
                wOrderNo = string.Empty
            }).ToArray();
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
                    ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult[i].wTakeOffDt = DateTime.Now;
                    ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult[i].wIsValidDateLessThanSixMnth = 'N';
                    ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult[i].wRouteRid = -1;
                    ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult[i].wIsWaiting = 'N';
                    ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult[i].wOtherReason = string.Empty;
                    ActionBookingPrivatePlaneResultData.pSetPassengerDetailsResult[i].wOrderNo = string.Empty;
                }
            }
        }

        private void UpdatePassengerStatus(string pBookingStatus) {
            var passengerBookingStatus = pBookingStatus == "UQ" || pBookingStatus == "RF" ? "CL" : pBookingStatus;

            PassengerLst.Where(item => item.wPassengerBookingStatus != "DL" && item.wStatus == "A").Foreach(item => item.wPassengerBookingStatus = passengerBookingStatus);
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
            if (UcAdditionalExpensesLstVM != null && UcAdditionalExpensesLstVM.AdditionalExpensesList != null && UcAdditionalExpensesLstVM.AdditionalExpensesList.Count > 0) {
                List<AdditionalExpensesDetails> _additionalExpensesList = UcAdditionalExpensesLstVM.AdditionalExpensesList.ToList().FindAll(x => x.wBookingStatus == "P");
                if (_additionalExpensesList != null && _additionalExpensesList.Count > 0) {
                    if (ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus == "C" && pDisplayMsg)
                        ShowMessage(DialogType.Information, string.Format(Lang.Msg_AdditionalExpensesInInProgress, _additionalExpensesList.Count));
                    else
                        AddionalExpInProgressMsg = string.Format(Lang.Msg_AdditionalExpensesInInProgress, _additionalExpensesList.Count);
                } else
                    AddionalExpInProgressMsg = string.Empty;
            } else
                AddionalExpInProgressMsg = string.Empty;
        }

        private void UpdateStatus(string Status) {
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
                        UcDebitDateVM.IsEnable = false;
                        UcDebitDateVM.IsExpenseDateEnable = false;
                        UcDebitDateVM.IsDebitDateEnable = false;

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
                        UcDebitDateVM.IsEnable = false;
                        UcDebitDateVM.IsExpenseDateEnable = false;
                        UcDebitDateVM.IsDebitDateEnable = false;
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
                StatusText = GetStatusText(Status);
            }
        }

        private void UpdateBookingByPassengerActions() {
            if (PassengerLst != null && PassengerLst.Count > 0) {
                if (PassengerLst.Where(y => y.wStatus == "A") != null && PassengerLst.ToList().FindAll(x => x.wPassengerBookingStatus == "RF" && x.wStatus == "A") != null && PassengerLst.Where(y => y.wStatus == "A").Count() == PassengerLst.Where(x => x.wPassengerBookingStatus == "RF" && x.wStatus == "A").Count()) {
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
            } else if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wCoordinator))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingPrivatePlane, " " + Lang.wCoordinator)));
                return false;
            } else if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wUser))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingPrivatePlane, " " + Lang.wUser)));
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
                } else if (UcDebitDateVM.wExpenseDateTime == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingPrivatePlane, " " + Lang.txtExpenseDateTime)));
                    return false;
                } else if (UcDebitDateVM.wDebitDate == null) {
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
            //供應商种类
            if (SupplierType == null) {
                if (!string.IsNullOrWhiteSpace(SupplierTypeName) && SupplierTypeLst != null && SupplierTypeLst.Count > 0) {
                    if (SupplierTypeLst.Where(obj => obj.Title == SupplierTypeName).ToList().Count == 0) {
                        SupplierTypeName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                        return false;
                    } else {
                        SupplierType = SupplierTypeLst.Where(dl => dl.Title == SupplierTypeName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(SupplierTypeName) && (SupplierTypeLst == null || SupplierTypeLst.Count == 0)) {
                    SupplierTypeName = string.Empty;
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
            for (int i = 0; i < PrivatePlaneRouteLst.Count; i++) {
                //出發機場
                if (PrivatePlaneRouteLst[i].DepartureAirport == null) {
                    if (!string.IsNullOrWhiteSpace(PrivatePlaneRouteLst[i].DepartureAirportName) && AirportLst != null && AirportLst.Count > 0) {
                        if (AirportLst.Where(obj => obj.Title == PrivatePlaneRouteLst[i].DepartureAirportName).ToList().Count == 0) {
                            PrivatePlaneRouteLst[i].DepartureAirportName = string.Empty;
                            ShowMessage(DialogType.Warning, Lang.msgDepartureAirportError);
                            return false;
                        } else {
                            PrivatePlaneRouteLst[i].DepartureAirport = AirportLst.Where(dl => dl.Title == PrivatePlaneRouteLst[i].DepartureAirportName).FirstOrDefault();
                        }
                    } else if (!string.IsNullOrWhiteSpace(PrivatePlaneRouteLst[i].DepartureAirportName) && (AirportLst == null || AirportLst.Count == 0)) {
                        PrivatePlaneRouteLst[i].DepartureAirportName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgDepartureAirportError);
                        return false;
                    }
                }
                //抵達機場
                if (PrivatePlaneRouteLst[i].ArrivalAirport == null) {
                    if (!string.IsNullOrWhiteSpace(PrivatePlaneRouteLst[i].ArrivalAirportName) && AirportLst != null && AirportLst.Count > 0) {
                        if (AirportLst.Where(obj => obj.Title == PrivatePlaneRouteLst[i].ArrivalAirportName).ToList().Count == 0) {
                            PrivatePlaneRouteLst[i].ArrivalAirportName = string.Empty;
                            ShowMessage(DialogType.Warning, Lang.msgArrivalAirportError);
                            return false;
                        } else {
                            PrivatePlaneRouteLst[i].ArrivalAirport = AirportLst.Where(dl => dl.Title == PrivatePlaneRouteLst[i].ArrivalAirportName).FirstOrDefault();
                        }
                    } else if (!string.IsNullOrWhiteSpace(PrivatePlaneRouteLst[i].ArrivalAirportName) && (AirportLst == null || AirportLst.Count == 0)) {
                        PrivatePlaneRouteLst[i].ArrivalAirportName = string.Empty;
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
            if (!UcDebitDateVM.ValidateCancelStatus(ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus, Lang.wBookingPrivatePlane)) {
                return false;
            }

            // SET default values to save the object.
            SetDefaultValuesToSave();
            return true;
        }

        private bool ValidateRoutes() {
            bool _return = true;
            var _routeLst = new List<SetPrivatePlaneRouteDtlResult>();
            foreach (var item in PrivatePlaneRouteLst) {
                item.PrivatePlaneRoute.wDepartureAirportRid = item.DepartureAirport?.Key?.TryParse<long>() ?? 0;
                item.PrivatePlaneRoute.wArrivalAirportRid = item.ArrivalAirport?.Key?.TryParse<long>() ?? 0;

                if (!string.IsNullOrWhiteSpace(item.City?.Key))
                    item.PrivatePlaneRoute.wCityCd = item.City.Key;

                string tempStatus = ActionBookingPrivatePlaneResultData?.pBookingPrivatePlaneResult?.wBookingStatus ?? "P";
                if (tempStatus != "P" && tempStatus != "CL" && tempStatus != "RF" && tempStatus != "UQ") {
                    if (item.PrivatePlaneRoute.wDepartureAirportRid < 1) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingPrivatePlane, " " + Lang.wDepartureAirport)));
                        _return = false;
                        break;
                    }

                    if (item.PrivatePlaneRoute.wArrivalAirportRid < 1) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingPrivatePlane, " " + Lang.wArrivalAirport)));
                        _return = false;
                        break;
                    }
                }

                if (item.PrivatePlaneRoute.wDepartureAirportRid != 0 && item.PrivatePlaneRoute.wArrivalAirportRid != 0 && item.PrivatePlaneRoute.wDepartureAirportRid == item.PrivatePlaneRoute.wArrivalAirportRid) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgFieldACannotMatchFieldB, string.Concat(Lang.wBookingPrivatePlane, Lang.wArrivalAirport), string.Concat(Lang.wDepartureAirport)));
                    _return = false;
                    break;
                }

                if (ServiceLangNameText.Length > 30) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgLanguageLengthError));
                    _return = false;
                    break;
                }

                var route = new SetPrivatePlaneRouteDtlResult();
                route.RowID = item.PrivatePlaneRoute.RowID;
                route.wArrivalAirportRid = item.PrivatePlaneRoute.wArrivalAirportRid;
                route.wArrivalDt = item.ArrivalDateTime;
                route.wDepartureAirportRid = item.PrivatePlaneRoute.wDepartureAirportRid;
                route.wLine = item.PrivatePlaneRoute.wLine;
                route.wStatus = item.PrivatePlaneRoute.wStatus;
                route.wTakeOffDt = item.DepartureDateTime;
                route.wCityCd = item.PrivatePlaneRoute.wCityCd;
                route.wBookingPrivatePlaneRid = BookingPrivatePlaneResultData.RowID;
                route.wCrtBy = LoginInfo.wUserRid.GetValueOrDefault();
                route.wUpdBy = base.UpdateUserRid ?? 0;
                route.wCrtDt = route.wUpdDt = RollsMary.Share.Utils.Now;
                route.wStatus = 'A';
                route.wIsReturn = item.PrivatePlaneRoute.wIsReturn == 'Y' ? 'Y' : 'N';
                route.RecordState = item.PrivatePlaneRoute.RowID > 0 ? "U" : "I";

                _routeLst.Add(route);
            }

            if (_return)
                ActionBookingPrivatePlaneResultData.pSetPrivatePlaneRouteDtlResult = _routeLst.ToArray();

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