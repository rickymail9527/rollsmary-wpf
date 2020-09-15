using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;
using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Share.Global.Constants;
using CRM.Share.Global.OptionLst;
using CRM.Share.Model;
using CRM.Share.ShareService;
using CRM.Share.View;
using CRM.Share.ViewModel.UserControls;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace CRM.Booking.ViewModel.UserControls {
    public class UcAdditionalExpensesDtlViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucStrCounterAndAccountVM != null) {
                __ucStrCounterAndAccountVM.PropertyChanged -= UcStrCounterAndAccountVM_PropertyChanged;
                __ucStrCounterAndAccountVM.Cleanup();
            }
            if (__ucDebitDateVM != null) {
                __ucDebitDateVM.PropertyChanged -= UcDebitDateVM_PropertyChanged;
                __ucDebitDateVM.Cleanup();
            }
            if (__ucTaskSheetLstVM != null) {
                __ucTaskSheetLstVM.PropertyChanged -= UcTaskSheetLstVM_PropertyChanged;
                __ucTaskSheetLstVM = null;
            }
            if (__ucTravelPackageVM != null) {
                __ucTravelPackageVM.PropertyChanged -= UcTravelPackageVM_PropertyChanged;
                __ucTravelPackageVM.Cleanup();
            }

            if (__ucBookingRelatedExpTranLstVM != null)
                __ucBookingRelatedExpTranLstVM.PropertyChanged -= UcBookingRelatedExpTranLstVM_PropertyChanged;

            if (__ucCashTransferVM != null) {
                __ucCashTransferVM.PropertyChanged -= UcCashTransferVM_PropertyChanged;
                __ucCashTransferVM = null;
            }

            if (__ucBookingRelatedExpTranLstVM != null) {
                __ucBookingRelatedExpTranLstVM = null;
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcAdditionalExpensesDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region FIELDS
        private IBookingRepository __repository;
        private ReadOnlyCollection<GetProgramAgentLstResult> __programAgentLst;
        #endregion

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
            private set { Set(() => AdditionalExpensesModel, ref __additionalExpensesModel, value); }
        }

        private UcBookingRelatedExpTranLstViewModel __ucBookingRelatedExpTranLstVM;
        public UcBookingRelatedExpTranLstViewModel UcBookingRelatedExpTranLstVM {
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
                    __ucCashTransferVM.AddCashTransferCmd = new RelayCommand(AddCashTransfer);
                    __ucCashTransferVM.EditCashTransferCmd = new RelayCommand<object>(EditCashTransfer);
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

        private GetDocumentByRefTable_ShareRt __getDocumentByRefTableRt;
        public GetDocumentByRefTable_ShareRt GetDocumentByRefTableRt {
            get { return __getDocumentByRefTableRt ?? (__getDocumentByRefTableRt = UcDocumentLstVM.GetDocumentByRefTableRt); }
        }

        private GetTaskSheetLst_Base_ShareRt __taskSheetLstRt;
        public GetTaskSheetLst_Base_ShareRt TaskSheetLstRt {
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstVM.TaskSheetLstRt); }
        }

        private GetPassengerByBookingRidResult[] __relatedPassengerLst;
        public GetPassengerByBookingRidResult[] RelatedPassengerLst {
            get { return __relatedPassengerLst; }
            set { Set(() => RelatedPassengerLst, ref __relatedPassengerLst, value); }
        }

        private bool __isFirstLoad = true;
        public bool IsFirstLoad {
            get { return __isFirstLoad; }
            set { Set(() => IsFirstLoad, ref __isFirstLoad, value); }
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

        private bool __isDebitDateViewEnable;
        public bool IsDebitDateViewEnable {
            get { return __isDebitDateViewEnable; }
            set { Set(() => IsDebitDateViewEnable, ref __isDebitDateViewEnable, value); }
        }

        private bool __isExpenseTypeRestaurant;
        public bool IsExpenseTypeRestaurant {
            get { return __isExpenseTypeRestaurant; }
            set { Set(() => IsExpenseTypeRestaurant, ref __isExpenseTypeRestaurant, value); }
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

        private bool __isCounterViewEnable = true;
        public bool IsCounterViewEnable {
            get { return __isCounterViewEnable; }
            set { Set(() => IsCounterViewEnable, ref __isCounterViewEnable, value); }
        }

        private bool __isVoucherEnable;
        public bool IsVoucherEnable {
            get { return __isVoucherEnable; }
            set { Set(() => IsVoucherEnable, ref __isVoucherEnable, value); }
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

        private decimal __totalAmoumt;
        public decimal TotalAmoumt {
            get { return __totalAmoumt; }
            set {
                Set(() => TotalAmoumt, ref __totalAmoumt, value);
                PaymentMethodAction();
            }
        }

        private long __expenseSubTypeId;
        public long ExpenseSubTypeId {
            get { return __expenseSubTypeId; }
            set {
                Set(() => ExpenseSubTypeId, ref __expenseSubTypeId, value);
                if (__expenseSubTypeId > 0 && ExpenseSubTypeLst?.Count > 0) {
                    ExpenseSubTypeName = ExpenseSubTypeLst.FirstOrDefault(item => item.Key == __expenseSubTypeId.ToString())?.Title ?? string.Empty;
                }
            }
        }

        private long __expenseTypeId;
        public long ExpenseTypeId {
            get { return __expenseTypeId; }
            set {
                if (__expenseTypeId == value)
                    return;

                Set(() => ExpenseTypeId, ref __expenseTypeId, value);

                if (__expenseTypeId > 0 && ExpenseTypeLst?.Count > 0) {
                    Option _etOpt = ExpenseTypeLst.FirstOrDefault(item => item.KeyID == __expenseTypeId);

                    if (_etOpt != null) {
                        ExpenseTypeName = _etOpt.Title;

                        if (ExpenseTypeOption == null || ExpenseTypeOption.Key != _etOpt.Key) {
                            ExpenseTypeOption = _etOpt;
                        }
                    } else {
                        ExpenseTypeName = string.Empty;
                    }
                }

                LoadSubExpenseType(__expenseTypeId);
            }
        }

        private long __travelAgencyRid;
        public long TravelAgencyRid {
            get { return __travelAgencyRid; }
            set { Set(() => TravelAgencyRid, ref __travelAgencyRid, value); }
        }

        public long __programRid;
        public long ProgramRid {
            get { return __programRid; }
            set { Set(() => ProgramRid, ref __programRid, value); }
        }

        private List<GetExpenseType_BookingResult> __expenseTypeResultLst;
        public List<GetExpenseType_BookingResult> ExpenseTypeResultLst {
            get { return __expenseTypeResultLst; }
            set { Set(() => ExpenseTypeResultLst, ref __expenseTypeResultLst, value); }
        }

        private ObservableCollection<Option> __expenseSubTypeLst;
        public ObservableCollection<Option> ExpenseSubTypeLst {
            get { return __expenseSubTypeLst; }
            set { Set(() => ExpenseSubTypeLst, ref __expenseSubTypeLst, value); }
        }

        private ObservableCollection<Option> __expenseTypeAllLst;
        public ObservableCollection<Option> ExpenseTypeAllLst {
            get { return __expenseTypeAllLst; }
            set { Set(() => ExpenseTypeAllLst, ref __expenseTypeAllLst, value); }
        }

        private ObservableCollection<Option> __expenseTypeLst;
        public ObservableCollection<Option> ExpenseTypeLst {
            get { return __expenseTypeLst; }
            set { Set(() => ExpenseTypeLst, ref __expenseTypeLst, value); }
        }

        private ObservableCollection<GetSpaListResult> __spaAllLst;
        public ObservableCollection<GetSpaListResult> SpaAllLst {
            get { return __spaAllLst; }
            set {
                Set(() => SpaAllLst, ref __spaAllLst, value);
            }
        }

        private ObservableCollection<Option> __spaLst;
        public ObservableCollection<Option> SpaLst {
            get { return __spaLst; }
            set { Set(() => SpaLst, ref __spaLst, value); }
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

        private ObservableCollection<Option> __supplierLst;
        public ObservableCollection<Option> SupplierLst {
            get { return __supplierLst; }
            set { Set(() => SupplierLst, ref __supplierLst, value); }
        }

        private ObservableCollection<Option> __restaurantSettingsLst;
        public ObservableCollection<Option> RestaurantSettingsLst {
            get { return __restaurantSettingsLst; }
            set { Set(() => RestaurantSettingsLst, ref __restaurantSettingsLst, value); }
        }

        private ObservableCollection<GetRestaurantSettings_BookingResult> __restaurantFullLst;
        public ObservableCollection<GetRestaurantSettings_BookingResult> RestaurantFullLst {
            get { return __restaurantFullLst; }
            set { Set(() => RestaurantFullLst, ref __restaurantFullLst, value); }
        }

        private ObservableCollection<VoucherDetails> __voucherLst;
        public ObservableCollection<VoucherDetails> VoucherLst {
            get { return __voucherLst ?? (__voucherLst = new ObservableCollection<VoucherDetails>()); }
            set { Set(() => VoucherLst, ref __voucherLst, value); }
        }

        private ObservableCollection<Option> __programLst;
        public ObservableCollection<Option> ProgramLst {
            get { return __programLst; }
            set { Set(() => ProgramLst, ref __programLst, value); }
        }

        public ReadOnlyCollection<GetProgramAgentLstResult> ProgramAgentLst {
            get { return __programAgentLst; }
            set { Set(() => ProgramAgentLst, ref __programAgentLst, value); }
        }


        private long __expenseTypeSettingId;
        public long ExpenseTypeSettingId {
            get { return __expenseTypeSettingId; }
            set {
                if (Set(() => ExpenseTypeSettingId, ref __expenseTypeSettingId, value)) {
                    if (IsExpenseTypeRestaurant) {
                        RestaurantOption = this.RestaurantSettingsLst.FirstOrDefault(item => item.Key == value.ToString());
                        IsBTM = value != -1 ? this.RestaurantFullLst.FirstOrDefault(item => item.RowID == value).wIsBtm : 'N';
                        if (IsBTM == 'Y') {
                            ShowMessage(DialogType.Information, Lang.txtIsBTMRestaurant);
                            //ShowDialogMessage(Lang.txtIsBTMRestaurant, DialogType.Information);
                        }
                    } else if (!IsExpenseTypeRestaurant)
                        SpaOption = SpaAllLst.Select(item => new Option { Title = item.wName, Key = item.RowID.ToString() }).FirstOrDefault(obj => obj.Key == value.ToString());
                }
            }
        }

        private Option __expenseTypeOption;
        public Option ExpenseTypeOption {
            get { return __expenseTypeOption; }
            set {
                if (Set(() => ExpenseTypeOption, ref __expenseTypeOption, value)) {
                    if (ExpenseTypeResultLst != null && value != null) {
                        if (ExpenseTypeResultLst.Any(item => item.wCode == value.Key)) {
                            ExpenseTypeId = ExpenseTypeResultLst.FirstOrDefault(item => item.wCode == value.Key).RowID;
                            ExpenseSubTypeId = 0;
                        }
                    } else {
                        ExpenseTypeId = 0;
                        ExpenseSubTypeId = 0;
                    }
                }
            }
        }

        private Option __restuarantOption;
        public Option RestaurantOption {
            get { return __restuarantOption; }
            set {
                if (Set(() => RestaurantOption, ref __restuarantOption, value))
                    ExpenseTypeSettingId = value == null ? -1 : value.Key.TryParse<long>();
            }
        }

        private Option __selectedSupplier;
        public Option SelectedSupplier {
            get { return __selectedSupplier; }
            set {
                Set(() => SelectedSupplier, ref __selectedSupplier, value);
                TravelAgencyRid = value == null ? 0 : value.Key.TryParse<long>();
            }
        }

        private Option __selectedProgram;
        public Option SelectedProgram {
            get { return __selectedProgram; }
            set {
                Set(() => SelectedProgram, ref __selectedProgram, value);
                ProgramRid = (value?.Key).TryParse<long>();
            }
        }

        private string __PRDebitAgentCode;
        public string PRDebitAgentCode {
            get { return __PRDebitAgentCode ?? (__PRDebitAgentCode = SysInfo.mSysTable?.FirstOrDefault(item => item.wItemCode == "PR_DEBIT_AGENT")?.wValue); }
        }

        private Option __spaOption;
        public Option SpaOption {
            get { return __spaOption; }
            set {
                if (Set(() => SpaOption, ref __spaOption, value))
                    ExpenseTypeSettingId = value == null ? -1 : value.Key.TryParse<long>();
            }
        }

        private string __bookingRefNo;
        public string BookingRefNo {
            get { return __bookingRefNo; }
            set { Set(() => BookingRefNo, ref __bookingRefNo, value); }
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

        private string __bookingStatus;
        public string BookingStatus {
            get { return __bookingStatus; }
            set { Set(() => BookingStatus, ref __bookingStatus, value); }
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
                var _oldValue = __paymentMethod;
                Set(() => PaymentMethod, ref __paymentMethod, value);
                if (!string.IsNullOrWhiteSpace(__paymentMethod) && PaymentMethodLst?.Count > 0) {
                    if (PaymentMethodLst.FirstOrDefault(item => item.Key == __paymentMethod) != null) {
                        PaymentMethodName = PaymentMethodLst.FirstOrDefault(item => item.Key == __paymentMethod).Title;
                    }
                }
                PaymentMethodAction();

                // Program付款方式Lock住扣數戶口唔比改
                if (!this.IsInitState) {
                    this.UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = this.PaymentMethod != "PR";
                }

                // 由Program付款方式切換到其他付款方式，扣數戶口自動切換回使用戶口
                if (_oldValue == "PR" && PaymentMethod != "PR" && !this.IsInitState) {
                    this.SelectedProgram = null;
                    UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode = UcStrCounterAndAccountVM.UcAgentVM.AgentData?.wAgentCode_Old;
                    UcStrCounterAndAccountVM.UcAgentVM1.wAgentCodeIn = null;
                }

                // 由其他付款方式切換到Program付款方式，扣數戶口自動切換回公司戶口，默認選中首個Program ID
                if (_oldValue != "PR" && PaymentMethod == "PR" && !this.IsInitState) {
                    this.SetProgramPaymentMethodValue();
                }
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

        private string __relatedBookingRefNo;
        public string RelatedBookingRefNo {
            get { return __relatedBookingRefNo; }
            set { Set(() => RelatedBookingRefNo, ref __relatedBookingRefNo, value); }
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

        private string __selectedGiftReasonCd = string.Empty;
        public string SelectedGiftReasonCd {
            get { return __selectedGiftReasonCd; }
            set { Set(() => SelectedGiftReasonCd, ref __selectedGiftReasonCd, value); }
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

        private string __programName;
        public string ProgramName {
            get { return __programName; }
            set { Set(() => ProgramName, ref __programName, value); }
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

        private bool __isProgramIDEnabled;
        public bool IsProgramIDEnabled {
            get { return __isProgramIDEnabled; }
            set { Set(() => IsProgramIDEnabled, ref __isProgramIDEnabled, value); }
        }

        private char __isBTM;
        public char IsBTM {
            get { return __isBTM; }
            set {
                Set(() => IsBTM, ref __isBTM, value);
            }
        }
        #endregion

        #region ICOMMAND
        private ICommand __addVoucherCommand;
        public ICommand AddVoucherCommand {
            get { return __addVoucherCommand ?? (__addVoucherCommand = new RelayCommand(AddVoucher)); }
        }

        private ICommand __removeVoucherCommand;
        public ICommand RemoveVoucherCommand {
            get { return __removeVoucherCommand ?? (__removeVoucherCommand = new RelayCommand<object>(RemoveVoucher)); }
        }

        private ICommand __openBookingCommand;
        public ICommand OpenBookingCommand {
            get { return __openBookingCommand; }
            set { Set(() => OpenBookingCommand, ref __openBookingCommand, value); }
        }

        private ICommand __openPassengerCommand;
        public ICommand OpenPassengerCommand {
            get { return __openPassengerCommand; }
            set { Set(() => OpenPassengerCommand, ref __openPassengerCommand, value); }
        }

        private ICommand __openRelatedCashTransferCommand;
        public ICommand OpenRelatedCashTransferCommand {
            get { return __openRelatedCashTransferCommand; }
            set { Set(() => OpenRelatedCashTransferCommand, ref __openRelatedCashTransferCommand, value); }
        }

        private ICommand __copyBookingCommand;
        public ICommand CopyBookingCommand {
            get { return __copyBookingCommand; }
            set { Set(() => CopyBookingCommand, ref __copyBookingCommand, value); }
        }
        #endregion

        #region CONSTRUCTOR
        public UcAdditionalExpensesDtlViewModel() {
            __repository = new BookingRepository();
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ADDITIONALEXPENSEDTL;
            ModuleTitle = Lang.typeADDITIONALEXPENSESDTL_Core;
            TitleName = Lang.typeADDITIONALEXPENSESDTL_Core;

            base.Set_ViewModel();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteVoucher(pParam.bData as VoucherDetails);
        }
        #endregion

        #region PROPERTY CHAGED EVENTS
        private void UcBookingRelatedExpTranLstVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcBookingRelatedExpTranLstVM" + "_" + e.PropertyName);
        }

        private void UcCashTransferVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcCashTransferVM" + "_" + e.PropertyName);
        }

        private void UcDebitDateVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDebitDateVM" + "_" + e.PropertyName);
        }

        private void UcDocumentLstVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDocumentLstVM" + "_" + e.PropertyName);
        }

        private void UcStrCounterAndAccountVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcStrCounterAndAccountVM" + "_" + e.PropertyName);
        }

        private void UcTaskSheetLstVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcTaskSheetLstVM" + "_" + e.PropertyName);
        }

        private void UcTravelPackageVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "IsUseTravelPackage":
                    if (AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus.IsNull("P") == "P" && !UcTravelPackageVM.IsInitState) {
                        if (__ucTravelPackageVM.IsUseTravelPackage) {
                            PaymentMethod = "TP";
                            AdditionalExpensesModel.pAdditionalExpensesDetails.wExpAmt = 0;
                        } else if (PaymentMethod == "TP") {
                            PaymentMethod = "DA";
                        }
                    }
                    break;
            }
            RaisePropertyChanged("UcTravelPackageVM" + "_" + e.PropertyName);
        }
        #endregion

        #region PRIVATE FUNCTIONS
        private async void AddCashTransfer() {
            if (OldPaymentMethod == PaymentMethod &&
                AdditionalExpensesModel != null &&
                AdditionalExpensesModel.pAdditionalExpensesDetails != null &&
                UcStrCounterAndAccountVM != null &&
                AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingRefRid > 0 &&
                AdditionalExpensesModel.pAdditionalExpensesServiceCounter?.wDebitAccount == UcStrCounterAndAccountVM.wDebitAccount &&
                AdditionalExpensesModel.pAdditionalExpensesServiceCounter?.wDebitStrCounter == UcStrCounterAndAccountVM.wDebitStrCounter) {

                var result = new GetBookingByCashTransferResult() {
                    RowID = AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingRefRid,
                    wDebitAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount,
                    wDebitCounterRid = UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>()
                };
                ModelBase _param = new ModelBase() { bData = result, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                CreatePopup(typeof(CashTransferDtlView), "", _param, true, ActionType.UPDATE);

                UcCashTransferVM.BookingRid = AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingRefRid;
                await UcCashTransferVM.LoadData();

                if (UcCashTransferVM?.CashTransferLst_UserControlData?.Count() > 0) {
                    ReceiptNo = string.Join(",", UcCashTransferVM.CashTransferLst_UserControlData.Select(item => item.wRefNo));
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

                AddVoucher(_param);
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveAdditionalExpensesBookingFirst);
            }
        }

        private void AddVoucher(ModelBase pRtn) {
            var _voucherLst = pRtn.bData as List<GetVoucherResult>;

            if (_voucherLst?.Count > 0) {
                foreach (var item in _voucherLst) {
                    var _rt = new VoucherDetails {
                        wVoucherRid = item.RowID,
                        wVoucherNo = item.wVoucherRefNo.ToString(),
                        wBookingRid = AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingRefRid == 0 ? AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingId : AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingRefRid,
                        wVoucherType = item.wVoucherType,
                        wAmount = item.wVoucherValue,
                        wServiceCounterName = item.wCounterCName,
                        wServiceCounterRid = item.wCounterRID,
                        wLineGrp = item.wCorporateCName ?? string.Empty,
                        wCurrCode = item.wVoucherCurrCode,
                        wRemark = item.wRemark,
                        wTicketType = "ADDITIONALEXPENSES",
                        wSeqNo = 1,
                        wStatus = "I",
                        wCrtDt = RollsMary.Share.Utils.Now,
                        wCrtBy = base.UpdateUserRid ?? 0,
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wUpdDt = RollsMary.Share.Utils.Now,
                    };


                    if (VoucherLst.FirstOrDefault(x => x.wVoucherRid == item.RowID) == null)
                        VoucherLst.Add(_rt);
                }

                AdditionalExpensesModel.pVoucherLst = VoucherLst.ToList();
            }
        }

        private void OnDeleteVoucher(VoucherDetails pVoucher) {
            if (VoucherLst != null && pVoucher != null) {
                VoucherLst.Remove(pVoucher);

                AdditionalExpensesModel.pVoucherLst = VoucherLst.ToList();

                if (ParamIn != null)
                    ParamIn.IsDirty = true;
            }
        }

        private async void EditCashTransfer(object pRecord) {
            var result = pRecord as GetCashTransferLst_UserControlResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            CreatePopup(typeof(CashTransferDtlView), "", _param, true, ActionType.UPDATE);

            UcCashTransferVM.BookingRid = AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingRefRid;
            await UcCashTransferVM.LoadData();
        }

        private List<string> GeTempUsedVoucherNo() {
            var _voucherNoLst = new List<string>();
            if (VoucherLst?.Count > 0)
                _voucherNoLst = VoucherLst.Where(x => x.RowID == 0).Select(x => x.wVoucherNo).ToList();

            if (AdditionalExpensesModel.pUsedVoucherNoLst != null) {
                _voucherNoLst.AddRange(AdditionalExpensesModel.pUsedVoucherNoLst);
            }

            return _voucherNoLst;
        }

        private void PaymentMethodAction() {
            if (AdditionalExpensesModel.pAdditionalExpensesDetails == null)
                AdditionalExpensesModel.pAdditionalExpensesDetails = new AdditionalExpensesDetails();

            AdditionalExpensesModel.pAdditionalExpensesDetails.wTotalAmt = TotalAmoumt;

            switch (PaymentMethod) {
                case "DA":
                case "ST-CASH": //Sun Travel-Cash
                case "ST-AP": //Sun Travel-Alipay
                case "ST-BT": //Sun Travel-Bank Transfer
                case "ST-CC": //Sun Travel-Credit Card
                case "ST-WC": // Sun Travel-WeChat
                case "PR": //Program
                    AdditionalExpensesModel.pAdditionalExpensesDetails.wExpAmt = TotalAmoumt;
                    ExpAmount = TotalAmoumt;
                    break;

                case "GC": //Gifts from company
                    AdditionalExpensesModel.pAdditionalExpensesDetails.wExpAmt = TotalAmoumt;
                    ExpAmount = TotalAmoumt;
                    break;
                default:
                    AdditionalExpensesModel.pAdditionalExpensesDetails.wExpAmt = 0;
                    ExpAmount = 0;
                    break;
            }


            if (PaymentMethod == "GC" || PaymentMethod == "GC0") {
                IsVisPaymentMethod_GC = Visibility.Visible;
                IsVisPaymentMethod_DC = Visibility.Collapsed;
            } else if (PaymentMethod == "DA" || PaymentMethod == "DC") {
                IsVisPaymentMethod_DC = Visibility.Visible;
                IsVisPaymentMethod_GC = Visibility.Collapsed;
            } else {
                IsVisPaymentMethod_GC = Visibility.Collapsed;
                IsVisPaymentMethod_DC = Visibility.Collapsed;

                if (!IsInitState)
                    SelectedGiftReasonCd = string.Empty;
            }
        }

        private async void SetProgramPaymentMethodValue() {
            var _programAgent = this.__programAgentLst?.FirstOrDefault(ma => ma.wAgentCodeIn == UcStrCounterAndAccountVM.UcAgentVM.wAgentCodeIn);
            if (_programAgent != null) {
                UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode = this.PRDebitAgentCode;
                UcStrCounterAndAccountVM.UcAgentVM1.wAgentCodeIn = null;
                await this.LoadProgramLst(_programAgent.wAgentCodeIn);
            } else {
                this.ProgramLst?.Clear();
            }

            this.SelectedProgram = this.ProgramLst?.Where(item => item.Key.TryParse<long>() > 0 && item.IsEnabled).FirstOrDefault();
        }

        private void RemoveVoucher(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "VOUCHERLST");
            }
        }
        #endregion PRIVATE FUNCTIONS

        #region PUBLIC FUNCTIONS
        public async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _statusLst = null;
                ObservableCollection<Option> _paymentMethodLst = null;
                ObservableCollection<Option> _expenseTypeLst = null;
                ObservableCollection<Option> _giftReasonLst = null;
                ObservableCollection<Option> _travelAgencyList = null;
                ObservableCollection<GetSpaListResult> _spaLst = null;
                ObservableCollection<Option> _restaurantSettingsLst = null;
                ObservableCollection<GetRestaurantSettings_BookingResult> _restaurantFullLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => this.LoadProgramAgentLst(),
                        () => _statusLst = this.LoadStatus(),
                        () => _paymentMethodLst = this.LoadPaymentMethod(),
                        () => _expenseTypeLst = this.LoadExpenseType(),
                        () => _giftReasonLst = Helper.Utils.GetLookupList(CRMConstant.GiftReason),
                        () => _travelAgencyList = TravelAgencyList.GetAddExpTravelAgencyLst(),
                        () => _spaLst = this.LoadSpa(),
                        () => _restaurantSettingsLst = this.LoadRestaurantSettings().Item1,
                        () => _restaurantFullLst = this.LoadRestaurantSettings().Item2);
                });

                StatusLst = _statusLst;
                PaymentMethodLst = _paymentMethodLst;
                ExpenseTypeLst = _expenseTypeLst;
                SpaAllLst = _spaLst;
                SpaLst = new ObservableCollection<Option>(_spaLst.Where(item => item.wStatus == 'A').Select(item => new Option { Title = item.wName, Key = item.RowID.ToString() }).OrderBy(item => item.Key));
                RestaurantSettingsLst = _restaurantSettingsLst;
                RestaurantFullLst = _restaurantFullLst;
                GiftReasonLst = _giftReasonLst;
                SupplierLst = _travelAgencyList;

                if (TravelAgencyRid > 0) {
                    SelectedSupplier = this.SupplierLst?.FirstOrDefault(item => item.Key == TravelAgencyRid.ToString());
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wBookingAirTicket, ParamIn.bActionType.ToString(), e.Message));
            }
        }

        private ObservableCollection<Option> LoadStatus() {
            var _statusLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = "0" } };
            _statusLst.AddRange(SysInfo.mCRMDBLookup?.Where(item => item.wType == "ADDITIONAL_EXPENSES_STATUS").Select(item => new Option { Title = item.wTitle, Key = item.wCode.ToString() }));

            return _statusLst;
        }

        private ObservableCollection<Option> LoadPaymentMethod() {
            var _paymentMethodLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = string.Empty } };
            _paymentMethodLst.AddRange(SysInfo.mCRMDBLookup?.Where(item => item.wType == "PAYMENT_TYPE").Select(item => new Option { Title = item.wCode + " - " + item.wTitle, Key = item.wCode.ToString(), IsEnabled = (item.wCode != "PR") }));
            return _paymentMethodLst;
        }

        private ObservableCollection<Option> LoadCurrency() {
            var _currencyLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = "" } };
            _currencyLst.AddRange(SysInfo.mCRMDBLookup?.Where(item => item.wType == "CURRENCY").Select(item => new Option { Title = item.wCode + " - " + item.wTitle, Key = item.wCode.ToString() }));

            return _currencyLst;
        }

        private ObservableCollection<GetSpaListResult> LoadSpa() {
            var _spaLst = new ObservableCollection<GetSpaListResult>();

            var _rt = new GetSpaListRt() {
                pStatus = string.Empty,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetSpaList(_rt);
            _spaLst.AddRange(_rp?.wLst);

            return _spaLst;
        }

        private (ObservableCollection<Option>, ObservableCollection<GetRestaurantSettings_BookingResult>) LoadRestaurantSettings() {
            var _restaurantSettingsLst = new ObservableCollection<Option>();


            var _rt = new GetRestaurantSettingsRt() {
                pStatus = "A",
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetRestaurantSettings(_rt);
            _restaurantSettingsLst.AddRange(_rp?.wLst.Select(item => new Option { Title = item.wName, Key = item.RowID.ToString() }).OrderBy(item => item.Key));
            var _restaurantFullLst = new ObservableCollection<GetRestaurantSettings_BookingResult>(_rp?.wLst);

            return (_restaurantSettingsLst, _restaurantFullLst);
        }

        private ObservableCollection<Option> LoadExpenseType() {
            var _expenseTypeLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = "0" } };
            var _expenseTypeAllLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = "0" } };

            var _rt = new GetExpenseTypeRt() {
                pName = null,
                pCode = null,
                bPageNum = 1,
                bPageSize = int.MaxValue,
                pExpenseCategory = null,
                pStatus = " ",
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetExpenseType(_rt);
            if (_rp.msg == "OK" && _rp.wLst?.Length > 0) {
                ExpenseTypeResultLst = _rp.wLst.Where(item => item.wStatus == 'A').ToList();
                _expenseTypeLst.AddRange(_rp.wLst.Where(item => item.wStatus == 'A').Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.wCode, KeyID = item.RowID }).OrderBy(item => item.Key));
                _expenseTypeAllLst.AddRange(_rp.wLst.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));
            }

            ExpenseTypeAllLst = _expenseTypeAllLst;

            return _expenseTypeLst;
        }

        private ObservableCollection<Option> LoadExpenseSubType(long expenseTypeRid) {
            var _expenseSubTypeLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = "0" } };

            if (expenseTypeRid > 0) {
                var _rt = new GetExpenseSubtypeRt() {
                    pExpenseTypeId = expenseTypeRid,
                    bPageNum = 1,
                    bPageSize = int.MaxValue,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = __repository.GetExpenseSubtype(_rt);
                _expenseSubTypeLst.AddRange(_rp?.wLst?.Where(item => IsFirstLoad || item.wStatus == 'A').Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));
            }

            return _expenseSubTypeLst;
        }

        private void LoadSubExpenseType(long expenseTypeRid) {
            if (!string.IsNullOrWhiteSpace(ExpenseTypeName)) {
                string _expenseType = (ExpenseTypeName.Split('-')?.FirstOrDefault()?.Trim() ?? string.Empty).ToUpper();

                ExpenseTypeSettingLst = new ObservableCollection<Option>();

                switch (_expenseType) {
                    case Share.Global.Constants.ConstantString.SPA:
                        IsShowExpenseTypeSetting = true;
                        IsExpenseTypeRestaurant = false;
                        ExpenseTypeSettingLst.AddRange(SpaLst?.Select(item => new Option { Title = item.Title, Key = item.Key }));
                        break;

                    case Share.Global.Constants.ConstantString.CARTERINGINVOICE:
                    case Share.Global.Constants.ConstantString.MEALINVOICE:
                        IsShowExpenseTypeSetting = true;
                        IsExpenseTypeRestaurant = true;
                        ExpenseTypeSettingLst.AddRange(RestaurantSettingsLst?.Select(item => new Option { Title = item.Title, Key = item.Key }));
                        break;

                    default:
                        IsShowExpenseTypeSetting = false;
                        break;
                }
            } else {
                IsShowExpenseTypeSetting = false;
            }

            ExpenseSubTypeLst = this.LoadExpenseSubType(expenseTypeRid);
        }

        private void LoadProgramAgentLst() {
            var _rt = new GetProgramAgentLstRt { bIp = LoginInfo.wCurrentIp };
            var _rp = this.__repository.GetProgramAgentLst(_rt);
            var _lst = new ObservableCollection<GetProgramAgentLstResult>();
            _lst.AddRange(_rp.wLst);

            this.ProgramAgentLst = new ReadOnlyCollection<GetProgramAgentLstResult>(_lst);
        }

        public async Task LoadProgramLst(string pAgentCodeIn) {
            var _rt = new GetProgramLstRt { pAgentCodeIn = pAgentCodeIn, bIp = LoginInfo.wCurrentIp };
            var _rp = await Task.Run(() => this.__repository.GetProgramLst(_rt));
            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            _lst.AddRange(_rp?.wLst?.Select(item => new Option { Key = item.RowID.ToString(), KeyID = item.RowID, Title = $"{item.wRefNo} - {item.wName}", IsEnabled = item.wStatus == "A" }).OrderBy(item => item.Title));

            this.ProgramLst = new ObservableCollection<Option>(_lst);
        }
        public void RefreshAdditionalExpensesDtlModel(AdditionalExpensesModel additionalExpensesModel) {
            AdditionalExpensesModel = additionalExpensesModel;
        }

        public void SetBookingDefaultExpenseType(string pBookingType) {
            string _expenseTypeCd = string.Empty;
            switch (pBookingType?.ToUpper()) {
                case "HELI":
                    _expenseTypeCd = "005";
                    break;
                case "FERRY":
                    _expenseTypeCd = "002";
                    break;
                case "SHOW TICKET":
                    _expenseTypeCd = "006";
                    break;
                case "PRIVATE PLANE":
                    _expenseTypeCd = "008";
                    break;
                case "TOUR":
                    _expenseTypeCd = "011";
                    break;
                case "VISA":
                    _expenseTypeCd = "012";
                    break;
                case "AIR TICKET":
                    _expenseTypeCd = "003";
                    break;
                case "CHECK IN SERVICES":
                    _expenseTypeCd = "022";
                    break;
                case "PICK UP":
                    _expenseTypeCd = "023";
                    break;
                case "SPA":
                    _expenseTypeCd = "017";
                    break;
                case "LEADING":
                    _expenseTypeCd = "020";
                    break;
                case "ROOM":
                    _expenseTypeCd = "013";
                    break;
                case "RESTAURANT":
                    _expenseTypeCd = "REST";
                    break;
                default:
                    _expenseTypeCd = "0";
                    break;
            }

            var _expenseType = ExpenseTypeResultLst?.FirstOrDefault(item => item.wCode == _expenseTypeCd);
            if (_expenseType?.RowID > 0) {
                ExpenseTypeId = _expenseType.RowID;
                ExpenseTypeOption = ExpenseTypeLst?.FirstOrDefault(item => item.KeyID == _expenseType.RowID);
            }
        }
        #endregion
    }
}