using CRM.Booking.BookingService;
using CRM.Booking.Provider;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Share.Global.Constants;
using CRM.Share.Model;
using CRM.Share.ShareService;
using CRM.Share.View;
using CRM.Share.ViewModel.UserControls;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace CRM.Booking.ViewModel.UserControls {

    /// <summary>
    /// CRM > ucAdditionalExpensesLstViewModel
    /// </summary>
    public class ucAdditionalExpensesDtlViewModel : ViewModelBase {
        #region CLEANUP
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucStrCounterAndAccountVM != null) {
                __ucStrCounterAndAccountVM.PropertyChanged -= __ucStrCounterAndAccountVM_PropertyChanged;
                __ucStrCounterAndAccountVM.Cleanup();
            }
            if (__UcDebitDateVM != null) {
                __UcDebitDateVM.PropertyChanged -= __UcDebitDateVM_PropertyChanged;
                __UcDebitDateVM.Cleanup();
            }
            if (__ucTaskSheetLstViewModel != null) {
                __ucTaskSheetLstViewModel.PropertyChanged -= __ucTaskSheetLstViewModel_PropertyChanged;
                __ucTaskSheetLstViewModel = null;
            }
            if (__ucTravelPackageVM != null) {
                __ucTravelPackageVM.PropertyChanged -= __ucTravelPackageVM_PropertyChanged;
                __ucTravelPackageVM.Cleanup();
            }

            if (__ucBookingRelatedExpTranLstVM != null)
                __ucBookingRelatedExpTranLstVM.PropertyChanged -= __ucBookingRelatedExpTranLstVM_PropertyChanged;

            if (__ucCashTransferVM != null) {
                __ucCashTransferVM.PropertyChanged -= __ucCashTransferVM_PropertyChanged;
                __ucCashTransferVM = null;
            }

            #region Booking Related Expenses Transaction

            if (__ucBookingRelatedExpTranLstVM != null) {
                __ucBookingRelatedExpTranLstVM = null;
            }

            #endregion Booking Related Expenses Transaction

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ucAdditionalExpensesDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private AdditionalExpensesModel __oldAdditionalExpensesData;
        private IBookingRepository __bookingRepository;
        private ObservableCollection<VoucherDetails> __oldVoucherLstData;
        private ObservableCollection<Option> __currencyList;
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        private AdditionalExpensesModel __additionalExpensesModel;
        public AdditionalExpensesModel AdditionalExpensesModel {
            get {
                if (__additionalExpensesModel == null) {
                    __additionalExpensesModel = new AdditionalExpensesModel();
                    __additionalExpensesModel.pAdditionalExpensesDetails = new AdditionalExpensesDetails();
                    __additionalExpensesModel.pAdditionalExpensesServiceCounter = new AdditionalExpenseServiceCounter();
                }
                return __additionalExpensesModel;
            }
            set { Set(() => AdditionalExpensesModel, ref __additionalExpensesModel, value); }
        }

        private bool __isBookingDetailsEnable = true;
        public bool IsBookingDetailsEnable {
            get { return __isBookingDetailsEnable; }
            set { Set(() => IsBookingDetailsEnable, ref __isBookingDetailsEnable, value); }
        }

        private bool __isBookingEnable = true;
        public bool IsBookingEnable {
            get { return __isBookingEnable; }
            set { Set(() => IsBookingEnable, ref __isBookingEnable, value); }
        }

        private bool __isBookingRelatedExpTranEnable = true;
        public bool IsBookingRelatedExpTranEnable {
            get { return __isBookingRelatedExpTranEnable; }
            set { Set(() => IsBookingRelatedExpTranEnable, ref __isBookingRelatedExpTranEnable, value); }
        }

        private bool __isCashTransferEnable = true;
        public bool IsCashTransferEnable {
            get { return __isCashTransferEnable; }
            set { Set(() => IsCashTransferEnable, ref __isCashTransferEnable, value); }
        }

        private bool __isEnable;
        public bool IsEnable {
            get { return __isEnable; }
            set { Set(() => IsEnable, ref __isEnable, value); }
        }

        private bool __isEnableCostField = true;
        public bool IsEnableCostField {
            get { return __isEnableCostField; }
            set { Set(() => IsEnableCostField, ref __isEnableCostField, value); }
        }

        private bool __isEnableCurrency = true;
        public bool IsEnableCurrency {
            get { return __isEnableCurrency; }
            set { Set(() => IsEnableCurrency, ref __isEnableCurrency, value); }
        }

        private bool __isEnableVoucherGrid = true;
        public bool IsEnableVoucherGrid {
            get { return __isEnableVoucherGrid; }
            set { Set(() => IsEnableVoucherGrid, ref __isEnableVoucherGrid, value); }
        }

        private bool __isExpenseTypeRestaurant;
        public bool IsExpenseTypeRestaurant {
            get { return __isExpenseTypeRestaurant; }
            set { Set(() => IsExpenseTypeRestaurant, ref __isExpenseTypeRestaurant, value); }
        }

        private bool __isExpenseTypeSpa;
        public bool IsExpenseTypeSpa {
            get { return __isExpenseTypeSpa; }
            set { Set(() => IsExpenseTypeSpa, ref __isExpenseTypeSpa, value); }
        }

        private bool __isNotCancelled;
        public bool IsNotCancelled {
            get { return __isNotCancelled; }
            set { Set(() => IsNotCancelled, ref __isNotCancelled, value); }
        }

        private bool __isOrderEnable;
        public bool IsOrderEnable {
            get { return __isOrderEnable; }
            set { Set(() => IsOrderEnable, ref __isOrderEnable, value); }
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

        private bool __isRelatedBookingEnable = true;
        public bool IsRelatedBookingEnable {
            get { return __isRelatedBookingEnable; }
            set { Set(() => IsRelatedBookingEnable, ref __isRelatedBookingEnable, value); }
        }

        private bool __isRelatedBookingVisible;
        public bool IsRelatedBookingVisible {
            get { return __isRelatedBookingVisible; }
            set { Set(() => IsRelatedBookingVisible, ref __isRelatedBookingVisible, value); }
        }

        private bool __isRelatedDocumentEnable = true;
        public bool IsRelatedDocumentEnable {
            get { return __isRelatedDocumentEnable; }
            set { Set(() => IsRelatedDocumentEnable, ref __isRelatedDocumentEnable, value); }
        }

        private bool __isShowExpenseTypeSetting;
        public bool IsShowExpenseTypeSetting {
            get { return __isShowExpenseTypeSetting; }
            set { Set(() => IsShowExpenseTypeSetting, ref __isShowExpenseTypeSetting, value); }
        }

        private bool __isShowRoomBookingRelatedSection;
        public bool IsShowRoomBookingRelatedSection {
            get { return __isShowRoomBookingRelatedSection; }
            set { Set(() => IsShowRoomBookingRelatedSection, ref __isShowRoomBookingRelatedSection, value); }
        }

        private bool __isucCounterEnable = true;
        public bool IsucCounterEnable {
            get { return __isucCounterEnable; }
            set { Set(() => IsucCounterEnable, ref __isucCounterEnable, value); }
        }

        private bool __isVoucherAddVisibility = true;
        public bool IsVoucherAddVisibility {
            get { return __isVoucherAddVisibility; }
            set { Set(() => IsVoucherAddVisibility, ref __isVoucherAddVisibility, value); }
        }

        private bool __isVoucherDeleteVisibility = true;
        public bool IsVoucherDeleteVisibility {
            get { return __isVoucherDeleteVisibility; }
            set { Set(() => IsVoucherDeleteVisibility, ref __isVoucherDeleteVisibility, value); }
        }

        private bool __isVoucherEditVisibility = true;
        public bool IsVoucherEditVisibility {
            get { return __isVoucherEditVisibility; }
            set { Set(() => IsVoucherEditVisibility, ref __isVoucherEditVisibility, value); }
        }

        private bool __isVoucherEnable;
        public bool IsVoucherEnable {
            get { return __isVoucherEnable; }
            set { Set(() => IsVoucherEnable, ref __isVoucherEnable, value); }
        }

        private bool __isVoucherInfoEnable = true;
        public bool IsVoucherInfoEnable {
            get { return __isVoucherInfoEnable; }
            set { Set(() => IsVoucherInfoEnable, ref __isVoucherInfoEnable, value); }
        }

        private char __isUseBlackCard;
        public char IsUseBlackCard {
            get { return __isUseBlackCard; }
            set { Set(() => IsUseBlackCard, ref __isUseBlackCard, value); }
        }

        private decimal __cost;
        public decimal Cost {
            get { return __cost; }
            set { Set(() => Cost, ref __cost, value); }
        }

        private decimal __expAmount;
        public decimal ExpAmount {
            get { return __expAmount; }
            set { Set(() => ExpAmount, ref __expAmount, value); }
        }

        private decimal _totalAmoumt;
        public decimal TotalAmoumt {
            get { return _totalAmoumt; }
            set {
                Set(() => TotalAmoumt, ref _totalAmoumt, value);
                PaymentMethodAction();
            }
        }

        private GetDocumentByRefTable_ShareRt __getDocumentByRefTableRt;
        public GetDocumentByRefTable_ShareRt GetDocumentByRefTableRt {
            get { return __getDocumentByRefTableRt ?? (__getDocumentByRefTableRt = UcDocumentLstViewModel.GetDocumentByRefTableRt); }
        }

        private GetPassengerDetailsByBookingId_BookingResult[] __relatedPassengerBookingTicketNo;
        public GetPassengerDetailsByBookingId_BookingResult[] RelatedPassengerBookingTicketNo {
            get { return __relatedPassengerBookingTicketNo; }
            set {
                Set(() => RelatedPassengerBookingTicketNo, ref __relatedPassengerBookingTicketNo, value);
            }
        }

        private GetTaskSheetLst_Base_ShareRt __taskSheetLstRt;
        public GetTaskSheetLst_Base_ShareRt TaskSheetLstRt {
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstViewModel.TaskSheetLstRt); }
        }

        private Int64 __bookingId;
        public Int64 BookingId {
            get { return __bookingId; }
            set { Set(() => BookingId, ref __bookingId, value); }
        }

        private Int64 __expenseSubTypeId;
        public Int64 ExpenseSubTypeId {
            get { return __expenseSubTypeId; }
            set {
                Set(() => ExpenseSubTypeId, ref __expenseSubTypeId, value);
                if (__expenseSubTypeId > 0 && ExpenseSubTypeLst != null && ExpenseSubTypeLst.Count > 0) {
                    if (ExpenseSubTypeLst.Where(objExpenseSubType => objExpenseSubType.Key.Equals(__expenseSubTypeId.ToString())).FirstOrDefault() != null) {
                        ExpenseSubTypeName = ExpenseSubTypeLst.Where(objExpenseSubType => objExpenseSubType.Key.Equals(__expenseSubTypeId.ToString())).FirstOrDefault().Title;
                    } else {
                        ExpenseSubTypeName = string.Empty;
                    }
                }
            }
        }

        private Int64 __expenseTypeId;
        public Int64 ExpenseTypeId {
            get { return __expenseTypeId; }
            set {
                if (__expenseTypeId == value)
                    return;

                Set(() => ExpenseTypeId, ref __expenseTypeId, value);

                if (__expenseTypeId > 0 && ExpenseTypeLst != null && ExpenseTypeLst.Count > 0) {
                    if (ExpenseTypeLst.Where(w => w.Key.Equals(__expenseTypeId.ToString())).FirstOrDefault() != null) {
                        Option _etOpt = ExpenseTypeLst.Where(w => w.Key.Equals(__expenseTypeId.ToString())).FirstOrDefault();

                        if (_etOpt != null) {
                            ExpenseTypeName = _etOpt.Title;

                            if (ExpenseTypeOption == null || ExpenseTypeOption.Key != _etOpt.Key) {
                                ExpenseTypeOption = _etOpt;
                            }
                        }
                    } else {
                        ExpenseTypeName = string.Empty;
                    }
                }

                LoadSubExpenseType(__expenseTypeId);
            }
        }

        private Int64 __travelAgencyRid;
        public Int64 TravelAgencyRid {
            get { return __travelAgencyRid; }
            set { Set(() => TravelAgencyRid, ref __travelAgencyRid, value); }
        }

        private ExpenseTypeProvider __expenseTypeProvider;
        public ExpenseTypeProvider ExpenseTypeProvider {
            get { return __expenseTypeProvider; }
            set { Set(() => ExpenseTypeProvider, ref __expenseTypeProvider, value); }
        }

        private List<GetExpenseSubtype_BookingResult> __expenseSubTypeResultLst;
        public List<GetExpenseSubtype_BookingResult> ExpenseSubTypeResultLst {
            get { return __expenseSubTypeResultLst; }
            set { Set(() => ExpenseSubTypeResultLst, ref __expenseSubTypeResultLst, value); }
        }

        private List<GetExpenseType_BookingResult> __expenseTypeResultLst;
        public List<GetExpenseType_BookingResult> ExpenseTypeResultLst {
            get { return __expenseTypeResultLst; }
            set {
                Set(() => ExpenseTypeResultLst, ref __expenseTypeResultLst, value);
                this.ExpenseTypeProvider = new ExpenseTypeProvider(value);
            }
        }

        private long __expenseTypeSettingId;
        public long ExpenseTypeSettingId {
            get { return __expenseTypeSettingId; }
            set {
                if (__expenseTypeSettingId == value)
                    return;

                Set(() => ExpenseTypeSettingId, ref __expenseTypeSettingId, value);

                if (IsExpenseTypeRestaurant && this.RestaurantOptionProvider.RestaurantTypeList.Where(w => w.Key == value.ToString()).Any())
                    RestaurantOption = this.RestaurantOptionProvider.RestaurantTypeList.Where(w => w.Key == value.ToString()).FirstOrDefault();
                else if (!IsExpenseTypeRestaurant && SpaOptionProvider.SpaTypeList.Where(w => w.Key == value.ToString()).Any())
                    SpaOption = SpaOptionProvider.SpaTypeList.Where(w => w.Key == value.ToString()).FirstOrDefault();
            }
        }

        private RestaurantOptionProvider __restaurantOptionProvider;
        public RestaurantOptionProvider RestaurantOptionProvider {
            get { return __restaurantOptionProvider; }
            set { Set(() => RestaurantOptionProvider, ref __restaurantOptionProvider, value); }
        }

        private ObservableCollection<GetRestaurantSettings_BookingResult> __restaurantSettingsData;
        public ObservableCollection<GetRestaurantSettings_BookingResult> RestaurantSettingsData {
            get { return __restaurantSettingsData; }
            set {
                Set(() => RestaurantSettingsData, ref __restaurantSettingsData, value);
                this.RestaurantOptionProvider = new RestaurantOptionProvider(value);
            }
        }

        private SpaOptionProvider __spaOptionProvider;
        public SpaOptionProvider SpaOptionProvider {
            get { return __spaOptionProvider; }
            set { Set(() => SpaOptionProvider, ref __spaOptionProvider, value); }
        }

        private ObservableCollection<GetSpaListResult> __spaListResult;
        public ObservableCollection<GetSpaListResult> SpaListResult {
            get { return __spaListResult; }
            set {
                Set(() => SpaListResult, ref __spaListResult, value);
                this.SpaOptionProvider = new SpaOptionProvider(value);
            }
        }

        private ObservableCollection<Option> __currencyLst;
        public ObservableCollection<Option> CurrencyLst {
            get { return __currencyLst; }
            set { Set(() => CurrencyLst, ref __currencyLst, value); }
        }

        private ObservableCollection<Option> __expenseSubTypeLst;
        public ObservableCollection<Option> ExpenseSubTypeLst {
            get { return __expenseSubTypeLst; }
            set { Set(() => ExpenseSubTypeLst, ref __expenseSubTypeLst, value); }
        }

        private ObservableCollection<Option> __expenseTypeLst;
        public ObservableCollection<Option> ExpenseTypeLst {
            get { return __expenseTypeLst; }
            set { Set(() => ExpenseTypeLst, ref __expenseTypeLst, value); }
        }

        private ObservableCollection<Option> __expenseTypeSettingList;
        public ObservableCollection<Option> ExpenseTypeSettingList {
            get { return __expenseTypeSettingList; }
            set { Set(() => ExpenseTypeSettingList, ref __expenseTypeSettingList, value); }
        }

        private ObservableCollection<Option> __expenseTypeSettingLst;
        public ObservableCollection<Option> ExpenseTypeSettingLst {
            get { return __expenseTypeSettingLst; }
            set { Set(() => ExpenseTypeSettingLst, ref __expenseTypeSettingLst, value); }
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

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private SupplierSuggestionProvider __supplierSuggestionProvider;
        public SupplierSuggestionProvider SupplierSuggestionProvider {
            get { return __supplierSuggestionProvider; }
            set { Set(() => SupplierSuggestionProvider, ref __supplierSuggestionProvider, value); }
        }

        private ObservableCollection<Option> __supplierLst;
        public ObservableCollection<Option> SupplierLst {
            get { return __supplierLst; }
            set {
                Set(() => SupplierLst, ref __supplierLst, value);
                this.SupplierSuggestionProvider = new SupplierSuggestionProvider(value);
            }
        }

        // Voucher List
        private ObservableCollection<VoucherDetails> __VoucherLstData;
        public ObservableCollection<VoucherDetails> VoucherLstData {
            get { return __VoucherLstData; }
            set { Set(() => VoucherLstData, ref __VoucherLstData, value); }
        }

        private Option __expenseTypeOption;
        public Option ExpenseTypeOption {
            get { return __expenseTypeOption; }
            set {
                if (__expenseTypeOption == value)
                    return;

                Set(() => ExpenseTypeOption, ref __expenseTypeOption, value);

                if (ExpenseTypeResultLst != null && value != null) {
                    if (ExpenseTypeResultLst.Where(w => w.wCode == value.Key).Any()) {
                        ExpenseTypeId = ExpenseTypeResultLst.Where(w => w.wCode == value.Key).Select(s => s.RowID).FirstOrDefault();
                        ExpenseSubTypeId = 0;
                    }
                } else {
                    ExpenseTypeId = 0;
                    ExpenseSubTypeId = 0;
                }
            }
        }

        private Option __restuarantOption;
        public Option RestaurantOption {
            get { return __restuarantOption; }
            set {
                if (__restuarantOption == value)
                    return;

                Set(() => RestaurantOption, ref __restuarantOption, value);

                if (value != null) {
                    long _id = 0;
                    if (long.TryParse(value.Key, out _id))
                        ExpenseTypeSettingId = _id;
                }
            }
        }

        private Option __selectedSupplier;
        public Option SelectedSupplier {
            get { return __selectedSupplier; }
            set {
                Set(() => SelectedSupplier, ref __selectedSupplier, value);
                TravelAgencyRid = value != null ? Convert.ToInt64(value.Key) : 0;
            }
        }

        private Option __spaOption;
        public Option SpaOption {
            get { return __spaOption; }
            set {
                if (__spaOption == value)
                    return;

                Set(() => SpaOption, ref __spaOption, value);

                if (value != null) {
                    long _id = 0;
                    if (long.TryParse(value.Key, out _id))
                        ExpenseTypeSettingId = _id;
                }
            }
        }

        private string __bookingRefNo;
        public string BookingRefNo {
            get { return __bookingRefNo; }
            set { Set(() => BookingRefNo, ref __bookingRefNo, value); }
        }

        private string __bookingType;
        public string BookingType {
            get { return __bookingType; }
            set { Set(() => BookingType, ref __bookingType, value); }
        }

        private string __checkInDate;
        public string CheckInDate {
            get { return __checkInDate; }
            set { Set(() => CheckInDate, ref __checkInDate, value); }
        }

        private string __checkOutDate;
        public string CheckOutDate {
            get { return __checkOutDate; }
            set { Set(() => CheckOutDate, ref __checkOutDate, value); }
        }

        private string __currency;
        public string Currency {
            get { return __currency; }
            set { Set(() => Currency, ref __currency, value); }
        }

        private string __expenseStatusId;
        public string ExpenseStatusId {
            get { return __expenseStatusId; }
            set { Set(() => ExpenseStatusId, ref __expenseStatusId, value); }
        }

        private string __expenseSubTypeName;
        public string ExpenseSubTypeName {
            get { return __expenseSubTypeName; }
            set { Set(() => ExpenseSubTypeName, ref __expenseSubTypeName, value); }
        }

        private string __expenseTypeName;
        public string ExpenseTypeName {
            get { return __expenseTypeName; }
            set { Set(() => ExpenseTypeName, ref __expenseTypeName, value); }
        }

        private string __orderNo;
        public string OrderNo {
            get { return __orderNo; }
            set { Set(() => OrderNo, ref __orderNo, value); }
        }

        private string __paymentMethod;
        public string PaymentMethod {
            get { return __paymentMethod; }
            set {
                Set(() => PaymentMethod, ref __paymentMethod, value);
                if (!string.IsNullOrEmpty(__paymentMethod) && !string.IsNullOrEmpty(__paymentMethod.Trim()) && PaymentMethodLst != null && PaymentMethodLst.Count > 0) {
                    if (PaymentMethodLst.Where(objPaymentMethod => objPaymentMethod.Key.Equals(__paymentMethod)).FirstOrDefault() != null) {
                        PaymentMethodName = PaymentMethodLst.Where(objPaymentMethod => objPaymentMethod.Key.Equals(__paymentMethod)).FirstOrDefault().Title;
                    }
                }
                PaymentMethodAction();
            }
        }

        private string __oldPaymentMethod;
        public string OldPaymentMethod {
            get { return __oldPaymentMethod; }
            set { Set(() => OldPaymentMethod, ref __oldPaymentMethod, value); }
        }

        private string __paymentMethodName;
        public string PaymentMethodName {
            get { return __paymentMethodName; }
            set { Set(() => PaymentMethodName, ref __paymentMethodName, value); }
        }

        private string __receiptNo;
        public string ReceiptNo {
            get { return __receiptNo; }
            set { Set(() => ReceiptNo, ref __receiptNo, value); }
        }

        private string __relatedBookingTicketNo;
        public string RelatedBookingTicketNo {
            get { return __relatedBookingTicketNo; }
            set { Set(() => RelatedBookingTicketNo, ref __relatedBookingTicketNo, value); }
        }

        private string __remarks;
        public string Remarks {
            get { return __remarks; }
            set { Set(() => Remarks, ref __remarks, value); }
        }

        private string __roomNo;
        public string RoomNo {
            get { return __roomNo; }
            set { Set(() => RoomNo, ref __roomNo, value); }
        }

        private string __selectedGiftReasonCd = "";
        public string SelectedGiftReasonCd {
            get { return __selectedGiftReasonCd; }
            set { Set(() => SelectedGiftReasonCd, ref __selectedGiftReasonCd, value); }
        }

        private string __ticketPassengerNo;
        public string TicketPassengerNo {
            get { return __ticketPassengerNo; }
            set { Set(() => TicketPassengerNo, ref __ticketPassengerNo, value); }
        }

        private string __supplierName;
        public string SupplierName {
            get { return __supplierName; }
            set { Set(() => SupplierName, ref __supplierName, value); }
        }
        private string __expenseTypeTextName;
        public string ExpenseTypeTextName {
            get { return __expenseTypeTextName; }
            set { Set(() => ExpenseTypeTextName, ref __expenseTypeTextName, value); }
        }
        private string __restaurantName;
        public string RestaurantName {
            get { return __restaurantName; }
            set { Set(() => RestaurantName, ref __restaurantName, value); }
        }
        private string __spaName;
        public string SpaName {
            get { return __spaName; }
            set { Set(() => SpaName, ref __spaName, value); }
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

        private UcDebitDateViewModel __UcDebitDateVM;
        public UcDebitDateViewModel UcDebitDateVM {
            get {
                //Load when using control
                if (__UcDebitDateVM == null) {
                    __UcDebitDateVM = new UcDebitDateViewModel();
                    __UcDebitDateVM.PropertyChanged += __UcDebitDateVM_PropertyChanged;
                }
                return __UcDebitDateVM;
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
                }
                return __ucStrCounterAndAccountVM;
            }
            set { Set(() => UcStrCounterAndAccountVM, ref __ucStrCounterAndAccountVM, value); }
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

        private Visibility __IsVisAddMode;
        public Visibility IsVisAddMode {
            get { return __IsVisAddMode; }
            set { Set(() => IsVisAddMode, ref __IsVisAddMode, value); }
        }

        private Visibility __isVisPaymentMethod_DC = Visibility.Collapsed;
        public Visibility IsVisPaymentMethod_DC {
            get { return __isVisPaymentMethod_DC; }
            set { Set(() => IsVisPaymentMethod_DC, ref __isVisPaymentMethod_DC, value); }
        }

        // Not finished, Pls don't delete, by Alfred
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

        #region ICOMMAND
        private ICommand __addVoucherCmd;
        public ICommand AddVoucherCmd {
            get { return __addVoucherCmd ?? (__addVoucherCmd = new RelayCommand(() => AddVoucher())); }
        }

        private ICommand __copyOrder;
        public ICommand CopyOrder {
            get { return __copyOrder; }
            set { Set(() => CopyOrder, ref __copyOrder, value); }
        }

        private ICommand __openBookingCmd;
        public ICommand OpenBookingCmd {
            get { return __openBookingCmd; }
            set { Set(() => OpenBookingCmd, ref __openBookingCmd, value); }
        }

        private ICommand __openPassengerBookingCmd;
        public ICommand OpenPassengerBookingCmd {
            get { return __openPassengerBookingCmd; }
            set { Set(() => OpenPassengerBookingCmd, ref __openPassengerBookingCmd, value); }
        }

        private ICommand __openRelatedCashTransferCommand;
        public ICommand OpenRelatedCashTransferCommand {
            get { return __openRelatedCashTransferCommand; }
            set { Set(() => OpenRelatedCashTransferCommand, ref __openRelatedCashTransferCommand, value); }
        }

        private ICommand __removeVoucher;
        public ICommand removeVoucher {
            get { return __removeVoucher ?? (__removeVoucher = new RelayCommand<object>((param) => RemoveVoucher(param))); }
        }
        #endregion

        #region CONSTRUCTOR
        public ucAdditionalExpensesDtlViewModel() {
            __bookingRepository = new BookingRepository();
            __oldAdditionalExpensesData = new AdditionalExpensesModel();
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        public override bool Before_CloseCommand() {
            IsDirty = UcStrCounterAndAccountVM.CheckChange();
            if (IsDirty)
                return base.Before_CloseCommand();

            // check booking Details
            IsDirty = CheckBookingDetailChanges();
            if (IsDirty)
                return base.Before_CloseCommand();

            // check Voucher Details
            IsDirty = CheckVoucherChanges();
            if (IsDirty)
                return base.Before_CloseCommand();

            return base.Before_CloseCommand();
        }

        public override bool Before_SaveCommand() {
            if (!ValidateAdditionalExpenses()) {
                return false;
            }
            if (!ValidateServiceCounterAndAccountObject()) {
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (!pRtnType.Equals(PopupResultType.Cancel)) {
                if (pFunctionCd.ToUpper().Equals("VOUCHERLST")) {
                    AddVoucherLstData(pRtn);

                    if (VoucherLstData != null && VoucherLstData.Count > 0) {
                        AdditionalExpensesModel.pVoucherDetails = VoucherLstData.ToList();
                    }
                }
            }
        }

        // 此Preload貌似沒有什麽用，Debug沒有運行到此處
        //public async override void Preload() {
        //    Set_CommandEnable(CommandLst.SaveCommand, true);

        //    AdditionalExpensesModel = new AdditionalExpensesModel();
        //    UcDebitDateVM.wDebitDate = DateTime.Now;
        //    UcDebitDateVM.wExpenseDateTime = DateTime.Now;

        //    LoadData();
        //    IsOrderEnable = true;
        //    UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
        //    UcStrCounterAndAccountVM.IsUpdate = false;
        //    UcStrCounterAndAccountVM.LoadData(false);
        //    UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

        //    UcStrCounterAndAccountVM.IsUpdate = true;
        //    UcStrCounterAndAccountVM.IsEnable = false;
        //    IsEnable = false;
        //    IsVoucherEnable = true;
        //    IsVisAddMode = Visibility.Collapsed;
        //    if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
        //        //Set_CommandEnable(CommandLst.ResetCommand, true);

        //        if (ParamIn.bData as AdditionalExpensesModel != null) {
        //            AdditionalExpensesModel = (ParamIn.bData as AdditionalExpensesModel);
        //            ExpenseStatusId = AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus = "P";

        //            SetExpenseTypeValue(ParamIn.bMsg);
        //            //Bind Service counter and Debit Date
        //            await BindServiceCounterAndDebiDate(AdditionalExpensesModel);
        //            UcDebitDateVM.IsEnable = true;
        //            UcDebitDateVM.wDebitDate = DateTime.Now;
        //            UcDebitDateVM.wExpenseDateTime = DateTime.Now;
        //            BookingRefNo = Lang.wBookingRefNo;
        //            LoadVoucherList(AdditionalExpensesModel);
        //            if (AdditionalExpensesModel != null && AdditionalExpensesModel.pAdditionalExpensesDetails != null) {
        //                TotalAmoumt = AdditionalExpensesModel.pAdditionalExpensesDetails.wTotalAmt;
        //                var _expenseType = ExpenseTypeResultLst.FirstOrDefault(e => e.wCode == "003");
        //                if (_expenseType != null) {
        //                    if (ExpenseTypeId == _expenseType.RowID) {
        //                        if (ExpenseSubTypeLst.Count > 0) {
        //                            var _expenseSubTypeId = ExpenseSubTypeResultLst.FirstOrDefault(e => e.wCode == "071");
        //                            if (_expenseSubTypeId != null) {
        //                                ExpenseSubTypeId = _expenseSubTypeId.RowID;
        //                            }
        //                        }
        //                    }
        //                }
        //            }
        //            __oldAdditionalExpensesData = (AdditionalExpensesModel)RollsMary.Share.Utils.CloneObject(AdditionalExpensesModel);
        //        }
        //        BindDefaultData();

        //        IsVisAddMode = Visibility.Collapsed;
        //    } else {
        //        Set_CommandEnable(CommandLst.ResetCommand, false);
        //        AdditionalExpensesModel = (ParamIn.bData as AdditionalExpensesModel);
        //        __oldAdditionalExpensesData = new AdditionalExpensesModel();
        //        __oldAdditionalExpensesData.pAdditionalExpensesDetails = (AdditionalExpensesDetails)RollsMary.Share.Utils.CloneObject(AdditionalExpensesModel.pAdditionalExpensesDetails);
        //        UcDebitDateVM.Status = AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus;
        //        UcDebitDateVM.UcUpdatedbyVM.wUpdByCName = AdditionalExpensesModel.pAdditionalExpensesDetails.wUpdByCName;
        //        UcDebitDateVM.UcUpdatedbyVM.wUpdDt = AdditionalExpensesModel.pAdditionalExpensesDetails.wUpdDt;
        //        UcDebitDateVM.UcUpdatedbyVM.wCreateDate = AdditionalExpensesModel.pAdditionalExpensesDetails.wCrtDt;
        //        UcDebitDateVM.UcUpdatedbyVM.wCreatedByCName = AdditionalExpensesModel.pAdditionalExpensesDetails.wCreatedByCName;
        //        UcDebitDateVM.UcUpdatedbyVM.IsShow = true;
        //        LoadAdditionalExpenseDetails(AdditionalExpensesModel);
        //        await BindServiceCounterAndDebiDate(AdditionalExpensesModel);
        //        OldPaymentMethod = PaymentMethod = AdditionalExpensesModel.pAdditionalExpensesDetails.wPaymentMethod;

        //        // Get eBooking
        //        GetBookingRp _rp = __bookingRepository.GetBooking(new GetBookingRt() { pBookingId = AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingId, bIp = LoginInfo.wCurrentIp });
        //        if (_rp != null && _rp.wLst.Count() > 0) {
        //            SelectedGiftReasonCd = _rp.wLst.Select(s => s.wGiftReasonCd).FirstOrDefault();
        //        }

        //        LoadVoucherList(AdditionalExpensesModel);
        //        BookingRefNo = Lang.wBookingRefNo + " " + AdditionalExpensesModel.pAdditionalExpensesDetails.wRefNo;
        //        Set_ViewModel();
        //        IsVisAddMode = Visibility.Visible;
        //        TaskSheetLstRt.pRelatedRid = 0;
        //        TaskSheetLstRt.pRelatedRid = AdditionalExpensesModel.pAdditionalExpensesDetails.RowID;
        //        TaskSheetLstRt.pRelatedType = "eBookingAdditionExpense";

        //        #region Booking Related Expenses Transaction

        //        UcBookingRelatedExpTranVM.BookingRid = AdditionalExpensesModel.pAdditionalExpensesDetails.RowID;
        //        UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
        //        UcBookingRelatedExpTranVM.Status = 'A';
        //        UcBookingRelatedExpTranVM.LoadData();
        //        #endregion Booking Related Expenses Transaction

        //        UcCashTransferVM.BookingRid = AdditionalExpensesModel.pAdditionalExpensesDetails.RowID;
        //        await UcCashTransferVM.LoadData();
        //    }
        //if (PaymentMethod == "DC" && UcCashTransferVM != null && UcCashTransferVM.CashTransferLst_UserControlData != null && UcCashTransferVM.CashTransferLst_UserControlData.Count > 0)
        //        IsPaymentMethod_DC = false;
        //    base.Preload();
        //}

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as VoucherDetails);
        }

        public override void Run_Ext1Command() {
            switch (Ext1ActionType) {
                case "CONFIRMPAYMENT":
                    ExpenseStatusId = "C";
                    break;

                case "REFUND":
                    ExpenseStatusId = "RF";
                    UcDebitDateVM.Status = ExpenseStatusId;
                    UcDebitDateVM.wCancelDate = DateTime.Now.Date;
                    UcDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
                    break;
            }

            if (AdditionalExpensesModel != null)
                LockUnLockFields(ExpenseStatusId);

            base.Run_Ext1Command();
        }

        public override void Run_Ext2Command() {
            ExpenseStatusId = "CL";
            UcDebitDateVM.Status = ExpenseStatusId;
            UcDebitDateVM.wCancelDate = DateTime.Now.Date;

            if (AdditionalExpensesModel != null)
                LockUnLockFields(ExpenseStatusId);

            base.Run_Ext2Command();
        }

        public override void Run_Ext3Command() {
            ExpenseStatusId = "UQ";
            UcDebitDateVM.Status = ExpenseStatusId;

            if (AdditionalExpensesModel != null)
                LockUnLockFields(ExpenseStatusId);

            base.Run_Ext3Command();
        }

        public async override void Run_SaveCommand() {
            SetExpenseDetails();

            try {
                ParamIn.bData = null;
                PaymentMethodAction();
                ParamIn.bPageActionType = "AdditionalExpense";
                SetAdditionalExpensesServiceCounter();
                AdditionalExpensesModel.pAdditionalExpensesDetails.pAdditionalExpensesServiceCounter = AdditionalExpensesModel.pAdditionalExpensesServiceCounter;
                ParamIn.bData = AdditionalExpensesModel;
                if (!ParamIn.IsDirty)
                    ParamIn.IsDirty = CheckChanges();
                ParamOut = ParamIn;
                __oldAdditionalExpensesData = (AdditionalExpensesModel)RollsMary.Share.Utils.CloneObject(AdditionalExpensesModel);
                await BindServiceCounterAndDebiDate(AdditionalExpensesModel);
                LoadVoucherList(AdditionalExpensesModel);
                Set_ViewModel();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typeADDITIONALEXPENSESDTL_Core, ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }

            UcBookingRelatedExpTranVM.Preload();
            base.Run_SaveCommand();
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ADDITIONALEXPENSEDTL;
            ModuleTitle = Lang.typeADDITIONALEXPENSESDTL_Core;
            TitleName = Lang.typeADDITIONALEXPENSESDTL_Core;

            if (AdditionalExpensesModel != null && AdditionalExpensesModel.pAdditionalExpensesDetails != null && !string.IsNullOrEmpty(AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus)) {
                LabelExt1 = LabelExt2 = LabelExt3 = LabelExt4 = LabelExt5 = string.Empty;

                //Set Voucher Add/Delete Command Visibility
                SetVoucherCommandVisibility(AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus);

                if (AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus.ToLower().Equals("p")) { // In progress
                    var uriSourceCP = new Uri(@"/RollsMary.Share;Component/Resources/images/payment_confirmation.png", UriKind.Relative);
                    ImageSourceExt1 = new System.Windows.Media.Imaging.BitmapImage(uriSourceCP);
                    LabelExt1 = Lang.Action_ConfirmPayment;
                    Ext1ActionType = "CONFIRMPAYMENT";
                    Set_CommandVisibilty(CommandLst.Ext1Command);

                    var uriSourceCL = new Uri(@"/RollsMary.Share;Component/Resources/images/cancel_booking.png", UriKind.Relative);
                    ImageSourceExt2 = new System.Windows.Media.Imaging.BitmapImage(uriSourceCL);
                    LabelExt2 = Lang.Action_CancelBooking;
                    Ext2ActionType = "CANCELBOOKING";
                    Set_CommandVisibilty(CommandLst.Ext2Command);

                    var uriSourceUQ = new Uri(@"/RollsMary.Share;Component/Resources/images/Unqualified.png", UriKind.Relative);
                    ImageSourceExt3 = new System.Windows.Media.Imaging.BitmapImage(uriSourceUQ);
                    LabelExt3 = Lang.Action_Unqualified;
                    Ext3ActionType = "UNQUALIFIED";
                    Set_CommandVisibilty(CommandLst.Ext3Command);
                } else if (AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus.ToLower().Equals("c")) { // Completed
                    var uriSourceRF = new Uri(@"/RollsMary.Share;Component/Resources/images/refund.png", UriKind.Relative);
                    ImageSourceExt1 = new System.Windows.Media.Imaging.BitmapImage(uriSourceRF);
                    LabelExt1 = Lang.Action_Refund;
                    Ext1ActionType = "REFUND";
                    Set_CommandVisibilty(CommandLst.Ext1Command);
                }
            }

            if (AdditionalExpensesModel != null)
                LockUnLockFields(AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus);
            if (AdditionalExpensesModel != null && AdditionalExpensesModel.pAdditionalExpensesDetails != null
                && AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus != null
                && AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus.ToLower().Equals("rf")) {
                UcDebitDateVM.IsEnableCancelDebitDate = false;
            }
            //base.Set_ViewModel();
        }
        #endregion OVERRIDE FUNCTIONS

        #region EVENTS
        private void __ucBookingRelatedExpTranLstVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcBookingRelatedExpTranLstViewModel" + "_" + e.PropertyName);
        }

        private void __ucCashTransferVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcCashTransferViewModel" + "_" + e.PropertyName);
        }

        private void __UcDebitDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDebitDateViewModel" + "_" + e.PropertyName);
        }

        private void __ucDocumentLstViewModel_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDocumentLstViewModel" + "_" + e.PropertyName);
        }

        private void __ucStrCounterAndAccountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcStrCounterAndAccountViewModel" + "_" + e.PropertyName);
        }

        private void __ucTaskSheetLstViewModel_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcTaskSheetLstViewModel" + "_" + e.PropertyName);
        }

        private void __ucTravelPackageVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "IsUseTravelPackage":
                    if (AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus == null || AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus == "P") {
                        if (__ucTravelPackageVM.IsUseTravelPackage) {
                            PaymentMethod = "TP";
                            AdditionalExpensesModel.pAdditionalExpensesDetails.wExpAmt = 0;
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
        private async void AddCashTransfer() {
            if (OldPaymentMethod == PaymentMethod &&
                AdditionalExpensesModel != null &&
                AdditionalExpensesModel.pAdditionalExpensesDetails != null &&
                UcStrCounterAndAccountVM != null &&
                AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingRefRid > 0 &&
                AdditionalExpensesModel.pAdditionalExpensesServiceCounter?.wDebitAccount == UcStrCounterAndAccountVM.wDebitAccount &&
                AdditionalExpensesModel.pAdditionalExpensesServiceCounter?.wDebitStrCounter == UcStrCounterAndAccountVM.wDebitStrCounter) {

                GetBookingByCashTransferResult _item = new GetBookingByCashTransferResult() {
                    RowID = AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingRefRid,
                    wDebitAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount,
                    wDebitCounterRid = UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>()
                };
                ModelBase _param = new ModelBase() { bData = _item, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                CreatePopup(typeof(CashTransferDtlView), "", _param, true, ActionType.UPDATE);
                UcCashTransferVM.BookingRid = AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingRefRid;
                await UcCashTransferVM.LoadData();
                if (UcCashTransferVM != null && UcCashTransferVM.CashTransferLst_UserControlData != null && UcCashTransferVM.CashTransferLst_UserControlData.Count() > 0) {
                    ReceiptNo = string.Join(",", UcCashTransferVM.CashTransferLst_UserControlData.Select(obj => obj.wRefNo));
                    IsPaymentMethod_DC = false;
                }
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveHeliBookingFirst);
            }
        }

        private void AddVoucher() {
            if (AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingId > 0) {
                ModelBase _param = new ModelBase();
                _param.bFunctionCd = FunctionCd;
                _param.bData = GeTempUsedVoucherNo();
                CreatePopup(typeof(eVoucherLstView), "", _param, true);
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveAdditionalExpensesBookingFirst);
                return;
            }
        }

        private void AddVoucherLstData(ModelBase pRtn) {
            List<GetVoucherResult> result = pRtn.bData as List<GetVoucherResult>;

            if (VoucherLstData == null) {
                VoucherLstData = new ObservableCollection<VoucherDetails>();
            }
            VoucherDetails _rt;
            if (result != null && result.Count > 0) {
                foreach (var item in result) {
                    _rt = new VoucherDetails();
                    _rt.wVoucherRid = item.RowID;
                    _rt.wVoucherNo = item.wVoucherRefNo.ToString();
                    _rt.wBookingRid = AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingRefRid == 0 ? AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingId : AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingRefRid;
                    _rt.wVoucherType = item.wVoucherType;
                    _rt.wAmount = item.wVoucherValue;
                    _rt.wServiceCounterName = item.wCounterCName;
                    _rt.wServiceCounterRid = item.wCounterRID;
                    _rt.wLineGrp = item.wCorporateCName;
                    _rt.wCurrCode = item.wVoucherCurrCode;
                    _rt.wRemark = item.wRemark;
                    _rt.wTicketType = "ADDITIONALEXPENSES";
                    _rt.wSeqNo = 1;
                    _rt.wStatus = "I";
                    _rt.wCrtDt = RollsMary.Share.Utils.Now;
                    _rt.wCrtBy = base.UpdateUserRid ?? 0;
                    //_rt.wUpdBy = (long)LoginInfo.wUserRid;
                    //_rt.wUpdBy = (long)base.UpdateUserRid;
                    _rt.wUpdBy = base.UpdateUserRid ?? 0;
                    _rt.wUpdDt = RollsMary.Share.Utils.Now;

                    if (_rt.wLineGrp == null)
                        _rt.wLineGrp = string.Empty;

                    var q = VoucherLstData.ToList().IndexOf(VoucherLstData.Where(obj => obj.wVoucherRid == item.RowID).FirstOrDefault());
                    if (!(q > -1)) {
                        VoucherLstData.Add(_rt);
                    }
                    AdditionalExpensesModel.pVoucherDetails = VoucherLstData.ToList();
                }
            }
        }

        private void BindDefaultData() {
            // ExpenseStatusId = "P";
            OldPaymentMethod = PaymentMethod = "DA";
            Currency = "HKD";
        }

        private async Task BindServiceCounterAndDebiDate(AdditionalExpensesModel additionalExpensesModel) {
            EnableServiceCounterField();

            if (additionalExpensesModel != null) {
                long _wDebitStrCounter;
                long _wReqStrCounter;
                long _wClientRequested;
                long _wStaffRequested;
                long _wDebitClientAccount;

                Int64.TryParse(additionalExpensesModel.pAdditionalExpensesServiceCounter.wDebitStrCounter, out _wDebitStrCounter);
                Int64.TryParse(additionalExpensesModel.pAdditionalExpensesServiceCounter.wReqStrCounter, out _wReqStrCounter);
                Int64.TryParse(additionalExpensesModel.pAdditionalExpensesServiceCounter.wClientRequested, out _wClientRequested);
                Int64.TryParse(additionalExpensesModel.pAdditionalExpensesServiceCounter.wStaffRequested, out _wStaffRequested);
                Int64.TryParse(additionalExpensesModel.pAdditionalExpensesServiceCounter.wDebitClientAccount, out _wDebitClientAccount);

                await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(_wDebitStrCounter, _wReqStrCounter, additionalExpensesModel.pAdditionalExpensesServiceCounter.wAccountRequested,
                   additionalExpensesModel.pAdditionalExpensesServiceCounter.wDebitAccount, additionalExpensesModel.pAdditionalExpensesServiceCounter.wAssistantBooker,
                   additionalExpensesModel.pAdditionalExpensesServiceCounter.wAssistantBookerPhn, _wClientRequested, additionalExpensesModel.pAdditionalExpensesServiceCounter.wDepartmentRequested,
                   _wStaffRequested, _wDebitClientAccount, additionalExpensesModel.pAdditionalExpensesServiceCounter.wOwnerCode,
                   additionalExpensesModel.pAdditionalExpensesServiceCounter.wAsstBookerEmail, additionalExpensesModel.pAdditionalExpensesServiceCounter.wDeptFollwedCd, additionalExpensesModel.pAdditionalExpensesServiceCounter.wStaffFollwedRid, additionalExpensesModel.pAdditionalExpensesServiceCounter.wStaffTelephone, additionalExpensesModel.pAdditionalExpensesServiceCounter.wOwnerAuthTelephone);

                UcStrCounterAndAccountVM.IsEditMode = true;
                UcDebitDateVM.wDebitDate = additionalExpensesModel.pAdditionalExpensesServiceCounter.wDebitDate == null ? DateTime.Now.Date : additionalExpensesModel.pAdditionalExpensesServiceCounter.wDebitDate;
                UcDebitDateVM.wExpenseDateTime = additionalExpensesModel.pAdditionalExpensesServiceCounter.wExpDt == null ? RollsMary.Share.Utils.Now : additionalExpensesModel.pAdditionalExpensesServiceCounter.wExpDt;

                UcDebitDateVM.wCancelDate = additionalExpensesModel.pAdditionalExpensesDetails.wCancelDt;
                UcDebitDateVM.wCancelReason = additionalExpensesModel.pAdditionalExpensesDetails.wCancelReason;
                UcDebitDateVM.wOtherReason = (additionalExpensesModel.pAdditionalExpensesDetails.wOtherReason == null ? string.Empty : additionalExpensesModel.pAdditionalExpensesDetails.wOtherReason);
                UcDebitDateVM.wCancelDebitDate = additionalExpensesModel.pAdditionalExpensesDetails.wCancelDebitDt;

                UcTravelPackageVM.wEventCodeRid = additionalExpensesModel.pAdditionalExpensesServiceCounter != null ? additionalExpensesModel.pAdditionalExpensesServiceCounter.wEventCodeRid : -1;
                if (UcTravelPackageVM.EventCodeLst != null && UcTravelPackageVM.EventCodeLst.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0) {
                    UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.Where(obj => obj.Key == UcTravelPackageVM.wEventCodeRid.ToString()).FirstOrDefault();
                }
                UcTravelPackageVM.wTravePkgRid = additionalExpensesModel.pAdditionalExpensesDetails.pAdditionalExpensesServiceCounter != null ? additionalExpensesModel.pAdditionalExpensesDetails.pAdditionalExpensesServiceCounter.wTravePkgRid.ToString() : "0";
            }
        }

        private bool CheckBookingDetailChanges() {
            if (__oldAdditionalExpensesData.pAdditionalExpensesDetails.RowID != AdditionalExpensesModel.pAdditionalExpensesDetails.RowID)
                return true;
            else if (__oldAdditionalExpensesData.pAdditionalExpensesDetails.wCancelReason != AdditionalExpensesModel.pAdditionalExpensesDetails.wCancelReason)
                return true;
            else if (__oldAdditionalExpensesData.pAdditionalExpensesDetails.wTravelAgencyRid != AdditionalExpensesModel.pAdditionalExpensesDetails.wTravelAgencyRid)
                return true;
            else if (__oldAdditionalExpensesData.pAdditionalExpensesDetails.wOtherReason != AdditionalExpensesModel.pAdditionalExpensesDetails.wOtherReason)
                return true;
            else if (__oldAdditionalExpensesData.pAdditionalExpensesDetails.wCost != AdditionalExpensesModel.pAdditionalExpensesDetails.wCost)
                return true;
            else if (__oldAdditionalExpensesData.pAdditionalExpensesDetails.wCurrcode != Currency)
                return true;
            else if (__oldAdditionalExpensesData.pAdditionalExpensesDetails.wExpAmt != ExpAmount)
                return true;
            else if (__oldAdditionalExpensesData.pAdditionalExpensesDetails.wExpenseSubtype != ExpenseSubTypeId)
                return true;
            else if (__oldAdditionalExpensesData.pAdditionalExpensesDetails.wExpenseType != ExpenseTypeId)
                return true;
            else if (__oldAdditionalExpensesData.pAdditionalExpensesDetails.wIsUseBlackCard != AdditionalExpensesModel.pAdditionalExpensesDetails.wIsUseBlackCard)
                return true;
            else if (__oldAdditionalExpensesData.pAdditionalExpensesDetails.wOrderNo != AdditionalExpensesModel.pAdditionalExpensesDetails.wOrderNo)
                return true;
            else if (__oldAdditionalExpensesData.pAdditionalExpensesDetails.wPaymentMethod != PaymentMethod)
                return true;
            else if (__oldAdditionalExpensesData.pAdditionalExpensesDetails.wReceiptNo != AdditionalExpensesModel.pAdditionalExpensesDetails.wReceiptNo)
                return true;
            else if (__oldAdditionalExpensesData.pAdditionalExpensesDetails.wRemarks != AdditionalExpensesModel.pAdditionalExpensesDetails.wRemarks)
                return true;
            else if (__oldAdditionalExpensesData.pAdditionalExpensesDetails.wSeqNo != AdditionalExpensesModel.pAdditionalExpensesDetails.wSeqNo)
                return true;
            else if (__oldAdditionalExpensesData.pAdditionalExpensesDetails.wBookingStatus != ExpenseStatusId)
                return true;
            else if (__oldAdditionalExpensesData.pAdditionalExpensesDetails.wTotalAmt != TotalAmoumt)
                return true;
            else if (__oldAdditionalExpensesData.pAdditionalExpensesDetails.wSpaRid != AdditionalExpensesModel.pAdditionalExpensesDetails.wSpaRid)
                return true;
            else if (__oldAdditionalExpensesData.pAdditionalExpensesDetails.wRestaurantRid != AdditionalExpensesModel.pAdditionalExpensesDetails.wRestaurantRid)
                return true;
            return false;
        }

        private bool CheckChanges() {
            bool isDirty = false;
            isDirty = UcStrCounterAndAccountVM.CheckChange();
            if (isDirty)
                return isDirty;

            // check booking Details
            isDirty = CheckBookingDetailChanges();
            if (isDirty)
                return isDirty;

            // check Voucher Details
            isDirty = CheckVoucherChanges();
            if (isDirty)
                return isDirty;

            return isDirty;
        }

        private bool CheckVoucherChanges() {
            // Voucher check
            if (__oldVoucherLstData != null && VoucherLstData != null && __oldVoucherLstData.Count != VoucherLstData.Count)
                return true;
            return false;
        }

        private async void EditCashTransfer(object pRecord) {
            GetCashTransferLst_UserControlResult _rec = pRecord as GetCashTransferLst_UserControlResult;
            ModelBase _param = new ModelBase() { bRowID = _rec.RowID, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            CreatePopup(typeof(CashTransferDtlView), "", _param, true, ActionType.UPDATE);
            UcCashTransferVM.BookingRid = AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingRefRid;
            await UcCashTransferVM.LoadData();
        }

        private void EnableServiceCounterField() {
            //Service Counter Fields
            IsEnable = true;
            UcStrCounterAndAccountVM.IsEnable = true;
            UcStrCounterAndAccountVM.IsEnableClientReqDetail = true;
            UcStrCounterAndAccountVM.IsEnableActReqDetail = true;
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
            UcStrCounterAndAccountVM.IsUpdate = false;
        }

        private List<string> GeTempUsedVoucherNo() {
            List<string> usedVoucherNo = new List<string>();
            if (VoucherLstData != null && VoucherLstData.Count > 0) {
                usedVoucherNo = VoucherLstData.Where(x => x.RowID == 0).Select(x => x.wVoucherNo).ToList();
            }
            if (AdditionalExpensesModel.pUsedVoucherNoLst != null) {
                usedVoucherNo.AddRange(AdditionalExpensesModel.pUsedVoucherNoLst);
            }
            return usedVoucherNo;
        }

        private void LoadAdditionalExpenseDetails(AdditionalExpensesModel result) {
            if (result == null || result.pAdditionalExpensesDetails == null) {
                return;
            }
            ExpAmount = result.pAdditionalExpensesDetails.wExpAmt;
            TotalAmoumt = result.pAdditionalExpensesDetails.wTotalAmt;
            ExpenseStatusId = result.pAdditionalExpensesDetails.wBookingStatus;
            PaymentMethod = result.pAdditionalExpensesDetails.wPaymentMethod;
            ExpenseTypeId = result.pAdditionalExpensesDetails.wExpenseType;
            if (ExpenseTypeResultLst != null) {
                if (ExpenseTypeResultLst.Where(w => w.RowID == result.pAdditionalExpensesDetails.wExpenseType).Any()) {
                    string _etrStr = ExpenseTypeResultLst.Where(w => w.RowID == result.pAdditionalExpensesDetails.wExpenseType).Select(s => s.wCode).FirstOrDefault();
                    ExpenseTypeOption = ExpenseTypeLst.Where(w => w.Key == _etrStr).FirstOrDefault();
                }
            }
            ExpenseSubTypeId = result.pAdditionalExpensesDetails.wExpenseSubtype;
            ReceiptNo = result.pAdditionalExpensesDetails.wReceiptNo;
            Currency = result.pAdditionalExpensesDetails.wCurrcode;
            if (IsShowExpenseTypeSetting) {
                ExpenseTypeSettingId = IsExpenseTypeRestaurant ? result.pAdditionalExpensesDetails.wRestaurantRid : result.pAdditionalExpensesDetails.wSpaRid;
            }
            OrderNo = result.pAdditionalExpensesDetails.wOrderNo;
            TravelAgencyRid = result.pAdditionalExpensesDetails.wTravelAgencyRid;
            if (SupplierLst != null && SupplierLst.Count > 0 && TravelAgencyRid > 0) {
                SelectedSupplier = SupplierLst.Where(obj => obj.Key == TravelAgencyRid.ToString()).FirstOrDefault();
            }
            Remarks = result.pAdditionalExpensesDetails.wRemarks;
            IsUseBlackCard = result.pAdditionalExpensesDetails.wIsUseBlackCard;
            Cost = result.pAdditionalExpensesDetails.wCost;
        }

        private void LoadServiceCounter(AdditionalExpensesModel bookingResult) {
            if (bookingResult != null && bookingResult.pAdditionalExpensesServiceCounter != null) {
                UcStrCounterAndAccountVM.wAccountRequested = bookingResult.pAdditionalExpensesServiceCounter.wAccountRequested;
                UcStrCounterAndAccountVM.wAssistantBooker = bookingResult.pAdditionalExpensesServiceCounter.wAssistantBooker;
                UcStrCounterAndAccountVM.wAssistantBookerPhn = bookingResult.pAdditionalExpensesServiceCounter.wAssistantBookerPhn;
                UcStrCounterAndAccountVM.wClientRequested = bookingResult.pAdditionalExpensesServiceCounter.wClientRequested;
                UcStrCounterAndAccountVM.wClientRequestedName = bookingResult.pAdditionalExpensesServiceCounter.wClientRequestedName;
                UcStrCounterAndAccountVM.wDebitAccount = bookingResult.pAdditionalExpensesServiceCounter.wDebitAccount;
                UcStrCounterAndAccountVM.wDebitAccountName = bookingResult.pAdditionalExpensesServiceCounter.wDebitAccountName;
                UcStrCounterAndAccountVM.wDebitClientAccount = bookingResult.pAdditionalExpensesServiceCounter.wDebitClientAccount;
                UcStrCounterAndAccountVM.wDebitClientAccountName = bookingResult.pAdditionalExpensesServiceCounter.wDebitClientAccountName;
                UcStrCounterAndAccountVM.wDebitStrCounter = bookingResult.pAdditionalExpensesServiceCounter.wDebitStrCounter;
                UcStrCounterAndAccountVM.wDepartmentRequested = bookingResult.pAdditionalExpensesServiceCounter.wDepartmentRequested;
                UcStrCounterAndAccountVM.wReqStrCounter = bookingResult.pAdditionalExpensesServiceCounter.wReqStrCounter;
                UcStrCounterAndAccountVM.wStaffRequested = bookingResult.pAdditionalExpensesServiceCounter.wStaffRequested;
                UcStrCounterAndAccountVM.wStaffRequestedName = bookingResult.pAdditionalExpensesServiceCounter.wStaffRequestedName;

                UcStrCounterAndAccountVM.UcAgentVM.wAgentCode = bookingResult.pAdditionalExpensesServiceCounter.wAgentCode1;
                UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode = bookingResult.pAdditionalExpensesServiceCounter.wAgentCode2;
                UcStrCounterAndAccountVM.UcAgentVM.wAgentCName = bookingResult.pAdditionalExpensesServiceCounter.wAgentCName1;
                UcStrCounterAndAccountVM.UcAgentVM1.wAgentCName = bookingResult.pAdditionalExpensesServiceCounter.wAgentCName2;

                UcDebitDateVM.wDebitDate = bookingResult.pAdditionalExpensesServiceCounter.wDebitDate;
                UcDebitDateVM.wExpenseDateTime = bookingResult.pAdditionalExpensesServiceCounter.wExpDt;
            }
        }

        private void LoadVoucherList(AdditionalExpensesModel result) {
            VoucherLstData = new ObservableCollection<VoucherDetails>();
            if (result != null && result.pVoucherDetails != null) {
                foreach (var item in result.pVoucherDetails) {
                    VoucherDetails pVoucherDetail = new VoucherDetails();
                    pVoucherDetail.RowID = item.RowID;
                    pVoucherDetail.wServiceCounterRid = item.wServiceCounterRid;
                    pVoucherDetail.wServiceCounterName = item.wServiceCounterName;
                    pVoucherDetail.wVoucherNo = item.wVoucherNo;
                    pVoucherDetail.wVoucherType = item.wVoucherType;
                    pVoucherDetail.wAmount = item.wAmount;
                    pVoucherDetail.wRemark = item.wRemark;
                    pVoucherDetail.wLineGrp = item.wLineGrp;
                    pVoucherDetail.wVoucherRid = item.wVoucherRid;
                    pVoucherDetail.wBookingRid = item.wBookingRid;
                    pVoucherDetail.wCurrCode = item.wCurrCode;
                    pVoucherDetail.wTicketType = item.wTicketType;
                    pVoucherDetail.wSeqNo = item.wSeqNo;
                    pVoucherDetail.wStatus = item.wStatus;
                    pVoucherDetail.wCrtDt = item.wCrtDt;
                    pVoucherDetail.wCrtBy = item.wCrtBy;
                    pVoucherDetail.wUpdDt = item.wUpdDt;
                    pVoucherDetail.wUpdBy = item.wUpdBy;
                    VoucherLstData.Add(pVoucherDetail);
                }

                __oldVoucherLstData = new ObservableCollection<VoucherDetails>(VoucherLstData);
            } else {
                return;
            }
        }

        private void LockUnLockFields(string status) {
            IsNotCancelled = false;
            IsReceiptShow = false;
            #region Booking Related Expenses Transaction
            UcBookingRelatedExpTranVM.IsVisible = true;
            #endregion Booking Related Expenses Transaction

            if (status == null) {
                IsEnable = true;
                IsPaymentInProgress = true;
                IsNotCancelled = true;
                IsReceiptShow = true;

                return;
            }
            // Set Leading Service Status
            if (status.ToLower().Equals("p")) { // In progress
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
                IsReceiptShow = true;
                IsEnableCurrency = false;

                // Booking Date fields
                IsPaymentInProgress = true;

                //Voucher Grid
                IsEnableVoucherGrid = true;
                IsNotCancelled = true;

                // Booking Date fields
                UcDebitDateVM.IsDebitDateEnable = true;
            } else if (status.ToLower().Equals("c")) { // Completed
                IsPaymentInProgress = false;
                IsPaymentMethod_DC = false;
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
                UcStrCounterAndAccountVM.IsOwnerEnable = false;
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;

                UcTravelPackageVM.IsEnable = true;

                IsEnableCurrency = false;

                // Booking Date fields
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;

                //Booking Details
                IsEnableCostField = false;

                //Voucher Grid
                IsEnableVoucherGrid = true;

                //Debit Date Control
                UcDebitDateVM.IsCancelVisible = false;
                IsNotCancelled = true;
            } else if (status.ToLower().Equals("cl") || status.ToLower().Equals("rf")) { // Cancelled
                IsPaymentInProgress = false;
                IsPaymentMethod_DC = false;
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
                UcStrCounterAndAccountVM.IsOwnerEnable = false;
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                UcTravelPackageVM.IsEnable = false;

                IsEnableCurrency = false;

                // Booking Date fields
                if (status.ToLower().Equals("cl")) {
                    UcDebitDateVM.IsCancelReasonEnable = true;
                    UcDebitDateVM.IsDebitDateEnable = false;
                    IsEnableVoucherGrid = false;
                    UcDebitDateVM.IsExpenseDateEnable = true;
                    UcDebitDateVM.IsCancelVisible = true;
                    UcDebitDateVM.IsCancelDebitVisible = false;
                }

                //Debit Date Control
                if (status.ToLower().Equals("rf")) {
                    UcDebitDateVM.IsCancelDebitVisible = true;
                    //Voucher Grid
                    IsEnableVoucherGrid = true;
                    UcDebitDateVM.IsDebitDateEnable = false;
                    UcDebitDateVM.IsExpenseDateEnable = true;
                    UcDebitDateVM.IsCancelVisible = true;
                    UcDebitDateVM.IsCancelReasonEnable = true;
                }

                //Booking Details
                IsEnableCostField = false;
            } else if (status.ToLower().Equals("uq")) { // unqualified
                IsPaymentInProgress = false;
                IsPaymentMethod_DC = false;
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
                UcStrCounterAndAccountVM.IsOwnerEnable = false;
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                UcTravelPackageVM.IsEnable = false;

                IsEnableCurrency = false;

                // Booking Date fields
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;

                //Debit Date Control
                UcDebitDateVM.IsCancelVisible = false;

                //Voucher Grid
                IsEnableVoucherGrid = false;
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
                UcStrCounterAndAccountVM.IsOwnerEnable = false;
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;

                // Booking Date fields
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;

                //Booking Details
                IsEnableCostField = false;

                //Voucher Grid
                IsEnableVoucherGrid = false;
            }
        }

        private void OnDeleteData(VoucherDetails pRecord) {
            if (VoucherLstData != null && pRecord != null) {
                VoucherLstData.Remove(pRecord);
                if (ParamIn != null)
                    ParamIn.IsDirty = true;
                //_temp.wStatus = "T";
                //VoucherLstData.Add(_temp);
                if (AdditionalExpensesModel != null && AdditionalExpensesModel.pVoucherDetails != null && AdditionalExpensesModel.pVoucherDetails.Count > 0) {
                    AdditionalExpensesModel.pVoucherDetails = VoucherLstData.ToList();
                    //_temp.wStatus = "T";
                    //AdditionalExpensesModel.pVoucherDetails.Add(_temp);
                }
            }
        }

        private void PaymentMethodAction() {
            if (AdditionalExpensesModel.pAdditionalExpensesDetails == null)
                AdditionalExpensesModel.pAdditionalExpensesDetails = new AdditionalExpensesDetails();
            AdditionalExpensesModel.pAdditionalExpensesDetails.wExpAmt = 0;
            AdditionalExpensesModel.pAdditionalExpensesDetails.wTotalAmt = TotalAmoumt;
            ExpAmount = 0;
            switch (PaymentMethod) {
                case "DA":
                case "ST-CASH": //Sun Travel-Cash
                case "ST-AP": //Sun Travel-Alipay
                case "ST-BT": //Sun Travel-Bank Transfer
                case "ST-CC": //Sun Travel-Credit Card
                    AdditionalExpensesModel.pAdditionalExpensesDetails.wExpAmt = TotalAmoumt;
                    ExpAmount = TotalAmoumt;
                    break;

                case "GC":
                    AdditionalExpensesModel.pAdditionalExpensesDetails.wExpAmt = TotalAmoumt;
                    ExpAmount = TotalAmoumt;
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

                if (!IsInitState)
                    SelectedGiftReasonCd = "";
            }
        }

        private void RemoveVoucher(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "VOUCHERLST");
            }
        }

        private void SetAdditionalExpensesServiceCounter() {
            AdditionalExpensesModel.pAdditionalExpensesServiceCounter.wAccountRequested = UcStrCounterAndAccountVM.wAccountRequested;
            AdditionalExpensesModel.pAdditionalExpensesServiceCounter.wDebitStrCounter = UcStrCounterAndAccountVM.wDebitStrCounter;

            AdditionalExpensesModel.pAdditionalExpensesServiceCounter.wAssistantBooker = UcStrCounterAndAccountVM.ComboText;
            AdditionalExpensesModel.pAdditionalExpensesServiceCounter.wAssistantBookerPhn = UcStrCounterAndAccountVM.wAssistantBookerPhn;

            AdditionalExpensesModel.pAdditionalExpensesServiceCounter.wDebitAccount = UcStrCounterAndAccountVM.wDebitAccount;
            AdditionalExpensesModel.pAdditionalExpensesServiceCounter.wDebitAccountName = UcStrCounterAndAccountVM.wDebitAccountName;

            AdditionalExpensesModel.pAdditionalExpensesServiceCounter.wClientRequested = UcStrCounterAndAccountVM.wClientRequested;
            AdditionalExpensesModel.pAdditionalExpensesServiceCounter.wClientRequestedName = UcStrCounterAndAccountVM.wClientRequestedName;

            AdditionalExpensesModel.pAdditionalExpensesServiceCounter.wDebitClientAccount = UcStrCounterAndAccountVM.wDebitClientAccount;
            AdditionalExpensesModel.pAdditionalExpensesServiceCounter.wDebitClientAccountName = UcStrCounterAndAccountVM.wDebitClientAccountName;

            AdditionalExpensesModel.pAdditionalExpensesServiceCounter.wDepartmentRequested = UcStrCounterAndAccountVM.wDepartmentRequested;
            AdditionalExpensesModel.pAdditionalExpensesServiceCounter.wReqStrCounter = UcStrCounterAndAccountVM.wReqStrCounter;
            AdditionalExpensesModel.pAdditionalExpensesServiceCounter.wStaffRequested = UcStrCounterAndAccountVM.wStaffRequested;
            AdditionalExpensesModel.pAdditionalExpensesServiceCounter.wStaffRequestedName = UcStrCounterAndAccountVM.wStaffRequestedName;

            AdditionalExpensesModel.pAdditionalExpensesServiceCounter.wAgentCode1 = UcStrCounterAndAccountVM.UcAgentVM.wAgentCode;
            AdditionalExpensesModel.pAdditionalExpensesServiceCounter.wAgentCode2 = UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode;
            AdditionalExpensesModel.pAdditionalExpensesServiceCounter.wAgentCName1 = UcStrCounterAndAccountVM.UcAgentVM.wAgentCName;
            AdditionalExpensesModel.pAdditionalExpensesServiceCounter.wAgentCName2 = UcStrCounterAndAccountVM.UcAgentVM1.wAgentCName;

            AdditionalExpensesModel.pAdditionalExpensesServiceCounter.wDebitDate = UcDebitDateVM.wDebitDate;
            AdditionalExpensesModel.pAdditionalExpensesServiceCounter.wEventCodeRid = ((UcTravelPackageVM.wEventCodeRid) == 0) ? 0 : UcTravelPackageVM.wEventCodeRid;//UcStrCounterAndAccountVM.wEventCodeRid;
            AdditionalExpensesModel.pAdditionalExpensesServiceCounter.wTravePkgRid = (string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) || !UcTravelPackageVM.IsUseTravelPackage) ? 0 : Convert.ToInt64(UcTravelPackageVM.wTravePkgRid);

            AdditionalExpensesModel.pAdditionalExpensesServiceCounter.wDeptFollwedCd = UcStrCounterAndAccountVM.wDeptFollwedCd;
            AdditionalExpensesModel.pAdditionalExpensesServiceCounter.wStaffTelephone = UcStrCounterAndAccountVM.wStaffTelephone;
            AdditionalExpensesModel.pAdditionalExpensesServiceCounter.wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid;
            AdditionalExpensesModel.pAdditionalExpensesServiceCounter.wOwnerAuthTelephone = UcStrCounterAndAccountVM.wOwnerAuthTelephone;
            AdditionalExpensesModel.pAdditionalExpensesServiceCounter.wAsstBookerEmail = UcStrCounterAndAccountVM.wAsstBookerEmail;
        }

        private void SetExpenseDetails() {
            // Set temp id for Additional Expenses Details.
            if (AdditionalExpensesModel.pAdditionalExpensesDetails.RowID == 0) {
                AdditionalExpensesModel.pAdditionalExpensesDetails.RowID = SetTempRowId();
            }
            AdditionalExpensesModel.pAdditionalExpensesDetails.wCurrcode = Currency;
            Option _currency = __currencyList.FirstOrDefault(x => x.Key == Currency);
            if (_currency != null)
                AdditionalExpensesModel.pAdditionalExpensesDetails.wCurrencyName = _currency.Title;
            AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus = ExpenseStatusId;
            AdditionalExpensesModel.pAdditionalExpensesDetails.wExpenseType = ExpenseTypeId;
            AdditionalExpensesModel.pAdditionalExpensesDetails.wExpenseSubtype = ExpenseSubTypeId;
            AdditionalExpensesModel.pAdditionalExpensesDetails.wTotalAmt = TotalAmoumt;
            AdditionalExpensesModel.pAdditionalExpensesDetails.wPaymentMethod = PaymentMethod;
            AdditionalExpensesModel.pAdditionalExpensesDetails.wExpAmt = ExpAmount;
            AdditionalExpensesModel.pAdditionalExpensesDetails.wRemarks = (AdditionalExpensesModel.pAdditionalExpensesDetails.wRemarks == null ? "" : AdditionalExpensesModel.pAdditionalExpensesDetails.wRemarks);
            if (IsShowExpenseTypeSetting) {
                AdditionalExpensesModel.pAdditionalExpensesDetails.wSpaRid = IsExpenseTypeRestaurant ? -1 : ExpenseTypeSettingId;
                AdditionalExpensesModel.pAdditionalExpensesDetails.wRestaurantRid = IsExpenseTypeRestaurant ? ExpenseTypeSettingId : -1;
            } else {
                AdditionalExpensesModel.pAdditionalExpensesDetails.wSpaRid = -1;
                AdditionalExpensesModel.pAdditionalExpensesDetails.wRestaurantRid = -1;
            }
            AdditionalExpensesModel.pAdditionalExpensesDetails.wCrtDt = RollsMary.Share.Utils.Now;
            AdditionalExpensesModel.pAdditionalExpensesDetails.wCrtBy = base.UpdateUserRid ?? 0;
            AdditionalExpensesModel.pAdditionalExpensesDetails.wUpdDt = RollsMary.Share.Utils.Now;
            //AdditionalExpensesModel.pAdditionalExpensesDetails.wUpdBy = (long)LoginInfo.wUserRid;
            AdditionalExpensesModel.pAdditionalExpensesDetails.wUpdBy = (long)base.UpdateUserRid;

            if (AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus == "CL" || AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus == "RF") {
                AdditionalExpensesModel.pAdditionalExpensesDetails.wCancelDt = Convert.ToDateTime(UcDebitDateVM.wCancelDate);
                AdditionalExpensesModel.pAdditionalExpensesDetails.wCancelReason = UcDebitDateVM.wCancelReason;
                AdditionalExpensesModel.pAdditionalExpensesDetails.wOtherReason = string.IsNullOrWhiteSpace(UcDebitDateVM.wOtherReason) ? string.Empty : UcDebitDateVM.wOtherReason;
                if (AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus == "RF")
                    AdditionalExpensesModel.pAdditionalExpensesDetails.wCancelDebitDt = Convert.ToDateTime(UcDebitDateVM.wCancelDebitDate);
            }

            if (PaymentMethodLst.Where(objPaymentMethod => objPaymentMethod.Key.Equals(PaymentMethod.ToString())).FirstOrDefault() != null) {
                PaymentMethodName = PaymentMethodLst.Where(objPaymentMethod => objPaymentMethod.Key.Equals(PaymentMethod.ToString())).FirstOrDefault().Title;
                AdditionalExpensesModel.pAdditionalExpensesDetails.PaymentMethodName = PaymentMethodName;
            }

            if (ExpenseSubTypeLst != null && ExpenseSubTypeLst.Where(objExpenseSubType => objExpenseSubType.Key.Equals(ExpenseSubTypeId.ToString())).FirstOrDefault() != null) {
                ExpenseSubTypeName = ExpenseSubTypeLst.Where(objExpenseSubType => objExpenseSubType.Key.Equals(ExpenseSubTypeId.ToString())).FirstOrDefault().Title;
                AdditionalExpensesModel.pAdditionalExpensesDetails.wExpenseSubtypeName = ExpenseSubTypeName;
            }

            if (ExpenseTypeLst.Where(objExpenseType => objExpenseType.Key.Equals(ExpenseTypeId.ToString())).FirstOrDefault() != null) {
                ExpenseTypeName = ExpenseTypeLst.Where(objExpenseType => objExpenseType.Key.Equals(ExpenseTypeId.ToString())).FirstOrDefault().Title;
                AdditionalExpensesModel.pAdditionalExpensesDetails.wExpenseTypeName = ExpenseTypeName;
            }

            if (StatusLst.Where(objStatus => objStatus.Key.Equals(ExpenseStatusId.ToString())).FirstOrDefault() != null) {
                AdditionalExpensesModel.pAdditionalExpensesDetails.wStatusName = Helper.Utils.GetLookupList("ADDITIONAL_EXPENSES_STATUS").Where(q => q.Key == ExpenseStatusId).Select(q => q.Title).FirstOrDefault();
            }

            if (IsUseBlackCard == '\0') {
                AdditionalExpensesModel.pAdditionalExpensesDetails.wIsUseBlackCard = 'F';
            }

            AdditionalExpensesModel.pAdditionalExpensesDetails.wDebitAccount = UcStrCounterAndAccountVM.wDebitAccountName;
            AdditionalExpensesModel.pAdditionalExpensesDetails.wAgentCode_Display = UcStrCounterAndAccountVM.wDebitAccountName;
            AdditionalExpensesModel.pAdditionalExpensesDetails.wDebitClient = UcStrCounterAndAccountVM.wDebitClientAccountName;
            AdditionalExpensesModel.pAdditionalExpensesDetails.wDebitDate = UcDebitDateVM.wDebitDate;
            AdditionalExpensesModel.pAdditionalExpensesDetails.wDebitServiceCounter = UcStrCounterAndAccountVM.wDebitStrCounter;
            if (ReceiptNo == null || string.IsNullOrWhiteSpace(ReceiptNo))
                AdditionalExpensesModel.pAdditionalExpensesDetails.wReceiptNo = string.Empty;
            else
                AdditionalExpensesModel.pAdditionalExpensesDetails.wReceiptNo = ReceiptNo;
            AdditionalExpensesModel.pAdditionalExpensesDetails.wDebitServiceCounter = UcStrCounterAndAccountVM.SelectedDebitStrCounter.Title;

            if (OrderNo == null || string.IsNullOrWhiteSpace(OrderNo))
                AdditionalExpensesModel.pAdditionalExpensesDetails.wOrderNo = string.Empty;
            else
                AdditionalExpensesModel.pAdditionalExpensesDetails.wOrderNo = OrderNo;

            AdditionalExpensesModel.pAdditionalExpensesDetails.wTravelAgencyRid = TravelAgencyRid;
            AdditionalExpensesModel.pAdditionalExpensesDetails.wRemarks = Remarks;
            AdditionalExpensesModel.pAdditionalExpensesDetails.wCost = Cost;
        }

        private long SetTempRowId() {
            Guid g = Guid.NewGuid();
            int pos = g.ToString().LastIndexOf('-');
            string part = g.ToString().Substring(pos + 1);
            long result = Convert.ToInt64(part, 16);
            return result;
        }

        private bool ValidateAdditionalExpenses() {
            if (AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus != "P") {
                if (ExpenseTypeId <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.wAddExp, " " + Lang.msgExpenseTypeError)));
                    return false;
                } else if (string.IsNullOrEmpty(PaymentMethod) || string.IsNullOrEmpty(PaymentMethod.Trim())) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAddExp, " " + Lang.wPaymentMethod)));
                    return false;
                } else if (string.IsNullOrEmpty(Currency) || string.IsNullOrEmpty(Currency.Trim())) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAddExp, " " + Lang.wCurrCode)));
                    return false;
                } else if (Cost < 0) {
                    ShowMessage(DialogType.Caution, Lang.msgCostMustBeGreaterThanZero);
                    return false;
                } else if (!UcDebitDateVM.ValidateCancelStatus(ExpenseStatusId, Lang.wAddExp)) {
                    return false;
                    //} else if (!(TravelAgencyRid > 0)) {
                    //    ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.wAddExp, " " + Lang.msgSupplierError)));
                    //    return false;
                }
            }

            if (string.IsNullOrEmpty(ExpenseStatusId) || string.IsNullOrEmpty(ExpenseStatusId.Trim())) {
                ExpenseStatusId = "P";
            }
            if (string.IsNullOrEmpty(AdditionalExpensesModel.pAdditionalExpensesDetails.wOrderNo) || string.IsNullOrEmpty(AdditionalExpensesModel.pAdditionalExpensesDetails.wOrderNo.Trim())) {
                AdditionalExpensesModel.pAdditionalExpensesDetails.wOrderNo = string.Empty;
            }

            AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus = ExpenseStatusId;
            return true;
        }

        private bool ValidateServiceCounterAndAccountObject() {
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

            if (reqStrCounter < 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingFerry, " " + Lang.wStrCntRequestedForBooking)));
                return false;
            } else if (debitCounterRid <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingFerry, " " + Lang.wDebitServiceCounter)));
                return false;
            } else if (string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitAccount) || UcStrCounterAndAccountVM.wDebitAccount.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingFerry, " " + Lang.wDebitAccount)));
                return false;
            }

            if (AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus != "P") {
                if (string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDepartmentRequested) || UcStrCounterAndAccountVM.wDepartmentRequested.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingFerry, " " + Lang.wDepReqForBooking)));
                    return false;
                } else if (staffRequested <= 0) {
                    UcStrCounterAndAccountVM.wStaffRequested = string.Empty;
                }

                if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.StaffFollwedText)) {
                    if (UcStrCounterAndAccountVM.StaffFollLst != null && UcStrCounterAndAccountVM.StaffFollLst.Count > 0) {
                        if (UcStrCounterAndAccountVM.StaffFollLst.Where(obj => obj.wCName.ToString() == UcStrCounterAndAccountVM.StaffFollwedText.ToString()).FirstOrDefault() == null) {
                            ShowMessage(DialogType.Caution, string.Format(Lang.msgStaffFollwedError));
                            return false;
                        }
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
            }

            UcStrCounterAndAccountVM.ComboText = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.ComboText) ? string.Empty : UcStrCounterAndAccountVM.ComboText;
            UcStrCounterAndAccountVM.wAssistantBookerPhn = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wAssistantBookerPhn) ? string.Empty : UcStrCounterAndAccountVM.wAssistantBookerPhn;

            if (debitClientAccount <= 0) {
                UcStrCounterAndAccountVM.wDebitClientAccount = string.Empty;
            }
            if (clientRequested <= 0) {
                UcStrCounterAndAccountVM.wClientRequested = string.Empty;
            }
            return true;
        }
        #endregion PRIVATE FUNCTIONS

        #region PUBLIC FUNCTIONS
        public async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _statusLst = null;
                ObservableCollection<Option> _paymentMethodLst = null;
                ObservableCollection<Option> _currencyList = null;
                ObservableCollection<Option> _expenseTypeLst = null;
                ObservableCollection<Option> _giftReasonLst = null;
                ObservableCollection<Option> _travelAgencyList = null;
                ObservableCollection<GetSpaListResult> _spaLst = null;
                ObservableCollection<GetRestaurantSettings_BookingResult> _restaurantSettingsLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _statusLst = this.LoadStatus(),
                        () => _paymentMethodLst = this.LoadPaymentMethod(),
                        () => _currencyList = this.LoadCurrency(),
                        () => _expenseTypeLst = this.LoadExpenseType(),
                        () => _giftReasonLst = this.LoadGiftReason(),
                        () => _travelAgencyList = LoadSupplier(),
                        () => _spaLst = this.LoadSpa(),
                        () => _restaurantSettingsLst = this.LoadRestaurantSettings());
                });

                StatusLst = _statusLst;
                PaymentMethodLst = _paymentMethodLst;
                CurrencyLst = _currencyList;
                ExpenseTypeLst = _expenseTypeLst;
                SpaListResult = _spaLst;
                RestaurantSettingsData = _restaurantSettingsLst;
                GiftReasonLst = _giftReasonLst;
                SupplierLst = _travelAgencyList;

                if (SupplierLst != null && SupplierLst.Count > 0 && TravelAgencyRid > 0) {
                    SelectedSupplier = SupplierLst.Where(obj => obj.Key == TravelAgencyRid.ToString()).FirstOrDefault();
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wBookingAirTicket, ParamIn.bActionType.ToString(), e.Message));
            }
        }

        private ObservableCollection<Option> LoadStatus() {
            var _statusLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = "0" } };
            if (SysInfo.mCRMDBLookup?.Count > 0)
                _statusLst.AddRange(SysInfo.mCRMDBLookup.Where(item => item.wType == "ADDITIONAL_EXPENSES_STATUS").Select(item => new Option { Title = item.wTitle, Key = item.wCode.ToString() }));

            return _statusLst;
        }

        private ObservableCollection<Option> LoadPaymentMethod() {
            var _paymentMethodLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = "0" } };
            if (SysInfo.mCRMDBLookup?.Count > 0)
                _paymentMethodLst.AddRange(SysInfo.mCRMDBLookup.Where(item => item.wType == "PAYMENT_TYPE").Select(item => new Option { Title = item.wCode + " - " + item.wTitle, Key = item.wCode.ToString() }));

            return _paymentMethodLst;
        }

        private ObservableCollection<Option> LoadCurrency() {
            var _currencyLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = "" } };
            if (SysInfo.mCRMDBLookup?.Count > 0)
                _currencyLst.AddRange(SysInfo.mCRMDBLookup.Where(item => item.wType == "CURRENCY").Select(item => new Option { Title = item.wCode + " - " + item.wTitle, Key = item.wCode.ToString() }));

            return _currencyLst;
        }

        private ObservableCollection<Option> LoadGiftReason() {
            return Helper.Utils.GetLookupList(CRMConstant.GiftReason);
        }

        private ObservableCollection<GetSpaListResult> LoadSpa() {
            ObservableCollection<GetSpaListResult> _spaLst = null;
            var _rt = new GetSpaListRt() {
                pStatus = string.Empty,
                bIp = LoginInfo.wCurrentIp
            };
            var _rp = __bookingRepository.GetSpaList(_rt);
            if (_rp.msg == "OK" && _rp.wLst.Length > 0) {
                _spaLst = new ObservableCollection<GetSpaListResult>(_rp.wLst);
            }

            return _spaLst;
        }

        private ObservableCollection<GetRestaurantSettings_BookingResult> LoadRestaurantSettings() {
            ObservableCollection<GetRestaurantSettings_BookingResult> _restaurantSettingsLst = null;

            var _rt = new GetRestaurantSettingsRt() {
                pStatus = "A",
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            };
            var _rp = __bookingRepository.GetRestaurantSetting(_rt);
            if (_rp.msg == "OK" && _rp.wLst?.Length > 0) {
                _restaurantSettingsLst = new ObservableCollection<GetRestaurantSettings_BookingResult>(_rp.wLst);
            }

            return _restaurantSettingsLst;
        }

        private ObservableCollection<Option> LoadSupplier() {
            var _travelAgencyList = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = "0" } };
            var _rt = new GetTravelAgencyListRt() {
                pStatus = 'A',
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            var _rp = __bookingRepository.GetTravelAgencyList(_rt);
            if (_rp.msg == "OK" && _rp.wLst?.Length > 0)
                _travelAgencyList.AddRange(_rp.wLst.Select(result => new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString() }));

            return _travelAgencyList;
        }

        private ObservableCollection<Option> LoadExpenseType() {
            var _expenseTypeLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = "0" } };

            var _rt = new GetExpenseTypeRt() {
                pName = null,
                pwCode = null,
                bPageNum = 1,
                bPageSize = int.MaxValue,
                pwExpenseCategory = null,
                pStatus = "A",
                bIp = LoginInfo.wCurrentIp
            };
            var _rp = __bookingRepository.GetExpenseType(_rt);
            if (_rp.msg == "OK" && _rp.wLst?.Length > 0) {
                ExpenseTypeResultLst = _rp.wLst.ToList();
                _expenseTypeLst.AddRange(_rp.wLst.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));
            }

            return _expenseTypeLst;
        }

        private ObservableCollection<Option> LoadExpenseSubType(long expenseTypeRid) {
            var _expenseSubTypeLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = "0" } };

            if (expenseTypeRid > 0) {
                var _rt = new GetExpenseSubtypeRt() {
                    wExpenseTypeId = expenseTypeRid,
                    bPageNum = 1,
                    bPageSize = int.MaxValue,
                    bIp = LoginInfo.wCurrentIp
                };
                var _rp = __bookingRepository.GetExpenseSubtype(_rt);
                if (_rp.msg == "OK" && _rp.wLst?.Length > 0) {
                    ExpenseSubTypeResultLst = _rp.wLst.ToList();
                    _expenseSubTypeLst.AddRange(_rp.wLst.Where(item => item.wStatus == 'A').Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));
                }
            }

            return _expenseSubTypeLst;
        }

        private async void LoadSubExpenseType(long expenseTypeRid) {

            IsShowExpenseTypeSetting = false;
            if (!string.IsNullOrWhiteSpace(ExpenseTypeName)) {
                string _expenseType = string.Empty;
                string[] type = ExpenseTypeName.Split('-');
                if (type != null && type.Count() > 1)
                    _expenseType = type[0].Trim();
                ExpenseTypeSettingLst = new ObservableCollection<Option>();

                if (_expenseType.ToUpper().Equals(Share.Global.Constants.ConstantString.SPA)) {
                    IsShowExpenseTypeSetting = true;
                    IsExpenseTypeRestaurant = false;
                    if (SpaListResult != null && SpaListResult.Count > 0) {
                        foreach (var item in SpaListResult) {
                            ExpenseTypeSettingLst.Add(new Option { Title = item.wName, Key = item.RowID.ToString() });
                        }
                    }
                } else if ((_expenseType.ToUpper().Equals(Share.Global.Constants.ConstantString.MEALINVOICE))
                    || (_expenseType.ToUpper().Equals(Share.Global.Constants.ConstantString.CARTERINGINVOICE))) {
                    IsShowExpenseTypeSetting = IsExpenseTypeRestaurant = true;
                    if (RestaurantSettingsData != null && RestaurantSettingsData.Count > 0) {
                        foreach (var item in RestaurantSettingsData) {
                            ExpenseTypeSettingLst.Add(new Option { Title = item.wName, Key = item.RowID.ToString() });
                        }
                    }
                } else {
                    IsShowExpenseTypeSetting = false;
                }
            }
            ExpenseSubTypeLst = await Task.Factory.StartNew(() => this.LoadExpenseSubType(expenseTypeRid));
        }

        public void RefreshAdditionalExpensesDtlModel(AdditionalExpensesModel additionalExpensesModel) {
            if (AdditionalExpensesModel == null) {
                AdditionalExpensesModel = new AdditionalExpensesModel();
            }
            AdditionalExpensesModel = additionalExpensesModel;
        }

        public void SetExpenseTypeValue(string pMsg) {
            string _expenseTypeCode = string.Empty;
            switch (pMsg) {
                case "Heli":
                    _expenseTypeCode = "005";
                    break;

                case "Ferry":
                    _expenseTypeCode = "002";
                    break;

                case "Show Ticket":
                    _expenseTypeCode = "006";
                    break;

                case "Private Plane":
                    _expenseTypeCode = "008";
                    break;

                case "Tour":
                    _expenseTypeCode = "011";
                    break;

                case "Visa":
                    _expenseTypeCode = "012";
                    break;

                case "Air Ticket":
                    _expenseTypeCode = "003";
                    break;

                case "Check In Services":
                    _expenseTypeCode = "022";
                    break;

                case "Pick Up":
                    _expenseTypeCode = "023";
                    break;

                case "SPA":
                    _expenseTypeCode = "017";
                    break;

                case "Leading":
                    _expenseTypeCode = "020";
                    break;

                case "Room":
                    _expenseTypeCode = "013";
                    break;

                case "Restaurant":
                    _expenseTypeCode = "REST";
                    break;

                default:
                    _expenseTypeCode = "0";
                    break;
            }

            if (ExpenseTypeResultLst?.Count > 0) {
                var _expenseType = ExpenseTypeResultLst.FirstOrDefault(item => item.wCode == _expenseTypeCode);
                if (_expenseType != null)
                    ExpenseTypeId = _expenseType.RowID;

                if (ExpenseTypeLst != null && ExpenseTypeLst.Count > 0 && _expenseType != null && _expenseType.RowID > 0) {
                    ExpenseTypeOption = ExpenseTypeLst.FirstOrDefault(item => item.Key == _expenseType.RowID.ToString());
                }
            }
        }

        public void SetVoucherCommandVisibility(string wStatus) {
            IsVoucherAddVisibility = false;
            IsVoucherDeleteVisibility = false;

            if (wStatus.ToLower() == "p") {
                IsVoucherAddVisibility = true;
                IsVoucherDeleteVisibility = true;
            }
        }
        #endregion PUBLIC FUNCTIONS
    }
}