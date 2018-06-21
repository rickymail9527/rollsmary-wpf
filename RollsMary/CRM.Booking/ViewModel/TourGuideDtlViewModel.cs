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
    public class TourGuideDtlViewModel : BookingBase {
        #region CLEANUP
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucStrCounterAndAccountVM != null) {
                __ucStrCounterAndAccountVM.PropertyChanged -= UcStrCounterAndAccountVM_PropertyChanged;
                __ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged -= UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                __ucStrCounterAndAccountVM.Cleanup();
            }
            if (__ucStartDateVM != null) {
                __ucStartDateVM.PropertyChanged -= UcStartDateVM_PropertyChanged;
                __ucStartDateVM.Cleanup();
            }
            if (__ucEndDateVM != null) {
                __ucEndDateVM.PropertyChanged -= UcEndDateVM_PropertyChanged;
                __ucEndDateVM.Cleanup();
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
            if (__ucDocumentLstViewModel != null)
                __ucDocumentLstViewModel.PropertyChanged -= UcDocumentLstViewModel_PropertyChanged;
            if (__ucCashTransferVM != null) {
                __ucCashTransferVM.PropertyChanged -= UcCashTransferVM_PropertyChanged;
                __ucCashTransferVM.Cleanup();
                __ucCashTransferVM = null;
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TourGuideDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private GetBookingResult __oldBookingResultData;
        private GetBookingTourGuideResult __oldBookingTourResult;
        private List<SeteVoucherResult> __oldVoucherLstData;
        private GetPassengerDetailsByBookingId_BookingResult __editPassInfo = null;
        private List<SetPassengerTravelDocResult> __setPassengerTravelDocList;
        private IBookingRepository __repository;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __originalBookingStatus = string.Empty;
        private decimal? __oldDepositAmt;
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        private UcDebitDateViewModel __ucDebitDateVM;
        public UcDebitDateViewModel UCDebitDateVM {
            get {
                //Load when using control
                if (__ucDebitDateVM == null) {
                    __ucDebitDateVM = new UcDebitDateViewModel();
                    __ucDebitDateVM.PropertyChanged += UcDebitDateVM_PropertyChanged;
                }

                return __ucDebitDateVM;
            }
        }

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
                    __ucAdditionalExpensesLstVM.PropertyChanged += UcAdditionalExpensesLstVM_PropertyChanged;
                }

                return __ucAdditionalExpensesLstVM;
            }
        }

        private UcBookingRelatedExpTranLstViewModel __ucBookingRelatedExpTranLstVM;
        public UcBookingRelatedExpTranLstViewModel UcBookingRelatedExpTranVM {
            get {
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
                if (__ucCashTransferVM == null) {
                    __ucCashTransferVM = new UcCashTransferViewModel {
                        AddCashTransferCmd = new RelayCommand(() => AddCashTransfer()),
                        EditCashTransferCmd = new RelayCommand<object>((param) => EditCashTransfer(param))
                    };
                    __ucCashTransferVM.PropertyChanged += UcCashTransferVM_PropertyChanged;
                }

                return __ucCashTransferVM;
            }
        }

        private UcDateViewModel __ucEndDateVM;
        public UcDateViewModel UcEndDateVM {
            get {
                //Load when using control
                if (__ucEndDateVM == null) {
                    __ucEndDateVM = new UcDateViewModel {
                        CanShowDefaultTime = true,
                        IsShowDate = true,
                        IsShowTime = true,
                        IsShowYear = false,
                        IsShowYearMth = false,
                        IsShowDateText = false
                    };
                    __ucEndDateVM.PropertyChanged += UcEndDateVM_PropertyChanged;
                }

                return __ucEndDateVM;
            }
        }

        private UcDateViewModel __ucStartDateVM;
        public UcDateViewModel UcStartDateVM {
            get {
                //Load when using control
                if (__ucStartDateVM == null) {
                    __ucStartDateVM = new UcDateViewModel {
                        CanShowDefaultTime = true,
                        IsShowDate = true,
                        IsShowTime = true,
                        IsShowYear = false,
                        IsShowYearMth = false,
                        IsShowDateText = false
                    };

                    __ucStartDateVM.PropertyChanged += UcStartDateVM_PropertyChanged;
                }

                return __ucStartDateVM;
            }
        }

        private UcDocumentLstViewModel __ucDocumentLstViewModel;
        public UcDocumentLstViewModel UcDocumentLstViewModel {
            get {
                if (__ucDocumentLstViewModel == null) {
                    __ucDocumentLstViewModel = new UcDocumentLstViewModel();
                    __ucDocumentLstViewModel.PropertyChanged += UcDocumentLstViewModel_PropertyChanged;
                }

                return __ucDocumentLstViewModel;
            }
        }

        private UcStrCounterAndAccountViewModel __ucStrCounterAndAccountVM;
        public UcStrCounterAndAccountViewModel UcStrCounterAndAccountVM {
            get {
                if (__ucStrCounterAndAccountVM == null) {
                    __ucStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Visible, false, false);
                    __ucStrCounterAndAccountVM.PropertyChanged += UcStrCounterAndAccountVM_PropertyChanged;
                    __ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged += UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                }

                return __ucStrCounterAndAccountVM;
            }
        }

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

        private AdditionalExpensesDetails __additionalExpense;
        public AdditionalExpensesDetails AdditionalExpense {
            get { return __additionalExpense; }
            set { Set(() => AdditionalExpense, ref __additionalExpense, value); }
        }

        private bool __isAdditionalExpCancel;
        public bool IsAdditionalExpCancel {
            get { return __isAdditionalExpCancel; }
            set { Set(() => IsAdditionalExpCancel, ref __isAdditionalExpCancel, value); }
        }

        private bool __isBookingCompleted = true;
        public bool IsBookingCompleted {
            get { return __isBookingCompleted; }
            set { Set(() => IsBookingCompleted, ref __isBookingCompleted, value); }
        }

        private bool __isBookingDetailsEnable = true;
        public bool IsBookingDetailsEnable {
            get { return __isBookingDetailsEnable; }
            set { Set(() => IsBookingDetailsEnable, ref __isBookingDetailsEnable, value); }
        }

        private bool __isCashTransferEnable = true;
        public bool IsCashTransferEnable {
            get { return __isCashTransferEnable; }
            set { Set(() => IsCashTransferEnable, ref __isCashTransferEnable, value); }
        }

        private bool __isClientDetailsEnable = true;
        public bool IsClientDetailsEnable {
            get { return __isClientDetailsEnable; }
            set { Set(() => IsClientDetailsEnable, ref __isClientDetailsEnable, value); }
        }

        private bool __isDisplayAddionalExpenseMsg;
        public bool IsDisplayAddionalExpenseMsg {
            get { return __isDisplayAddionalExpenseMsg; }
            set { Set(() => IsDisplayAddionalExpenseMsg, ref __isDisplayAddionalExpenseMsg, value); }
        }

        private bool __isEnableAdditionalExpGrid = true;
        public bool IsEnableAdditionalExpGrid {
            get { return __isEnableAdditionalExpGrid; }
            set { Set(() => IsEnableAdditionalExpGrid, ref __isEnableAdditionalExpGrid, value); }
        }

        private bool __isEnableBookingDetails = true;
        public bool IsEnableBookingDetails {
            get { return __isEnableBookingDetails; }
            set { Set(() => IsEnableBookingDetails, ref __isEnableBookingDetails, value); }
        }

        private bool __isPaymentMethod_DC = true;
        public bool IsPaymentMethod_DC {
            get { return __isPaymentMethod_DC; }
            set { Set(() => IsPaymentMethod_DC, ref __isPaymentMethod_DC, value); }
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
            get { return __isReceiptShow; }
            set { Set(() => IsReceiptShow, ref __isReceiptShow, value); }
        }

        private bool __isRelatedDocumentEnable = true;
        public bool IsRelatedDocumentEnable {
            get { return __isRelatedDocumentEnable; }
            set { Set(() => IsRelatedDocumentEnable, ref __isRelatedDocumentEnable, value); }
        }

        private bool __isucControlEnable = true;
        public bool IsucControlEnable {
            get { return __isucControlEnable; }
            set { Set(() => IsucControlEnable, ref __isucControlEnable, value); }
        }

        private bool __isVoucherAndAdditionalEnable = true;
        public bool IsVoucherAndAdditionalEnable {
            get { return __isVoucherAndAdditionalEnable; }
            set { Set(() => IsVoucherAndAdditionalEnable, ref __isVoucherAndAdditionalEnable, value); }
        }

        private decimal? __totalAmount = 0;
        public decimal? TotalAmount {
            get { return __totalAmount; }
            set {
                Set(() => TotalAmount, ref __totalAmount, value);
                SetExpAmt(value);
            }
        }

        private GetBookingResult __BookingResultData;
        public GetBookingResult BookingResultData {
            get { return __BookingResultData; }
            set { Set(() => BookingResultData, ref __BookingResultData, value); }
        }

        private GetBookingTourGuideResult __bookingTourResultData;
        public GetBookingTourGuideResult BookingTourResultData {
            get { return __bookingTourResultData; }
            set { Set(() => BookingTourResultData, ref __bookingTourResultData, value); }
        }

        private GetDocumentByRefTable_ShareRt __getDocumentByRefTableRt;
        public GetDocumentByRefTable_ShareRt GetDocumentByRefTableRt {
            get { return __getDocumentByRefTableRt ?? (__getDocumentByRefTableRt = UcDocumentLstViewModel.GetDocumentByRefTableRt); }
        }

        private GetTaskSheetLst_Base_ShareRt __taskSheetLstRt;
        public GetTaskSheetLst_Base_ShareRt TaskSheetLstRt {
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstVM.TaskSheetLstRt); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private ObservableCollection<GetPassengerDetailsByBookingId_BookingResult> __passengerInfoListData;
        public ObservableCollection<GetPassengerDetailsByBookingId_BookingResult> PassengerInfoListData {
            get { return __passengerInfoListData; }
            set { Set(() => PassengerInfoListData, ref __passengerInfoListData, value); }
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

        private ObservableCollection<Option> __regionLst;
        public ObservableCollection<Option> RegionLst {
            get { return __regionLst; }
            set { Set(() => RegionLst, ref __regionLst, value); }
        }

        private ObservableCollection<Option> __supplierLst;
        public ObservableCollection<Option> SupplierLst {
            get { return __supplierLst; }
            set { Set(() => SupplierLst, ref __supplierLst, value); }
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


        private Option __selectedRegion;
        public Option SelectedRegion {
            get { return __selectedRegion; }
            set {
                Set(() => SelectedRegion, ref __selectedRegion, value);
                if (BookingTourResultData != null)
                    BookingTourResultData.wRegion = value != null ? value.Key : string.Empty;
            }
        }

        private Option __selectedSupplier;
        public Option SelectedSupplier {
            get { return __selectedSupplier; }
            set {
                Set(() => SelectedSupplier, ref __selectedSupplier, value);
                if (BookingTourResultData != null && value != null)
                    BookingTourResultData.wTravelAgencyRid = long.Parse(value.Key);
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
                        BookingTourResultData.wExpenseAmt = 0;
                        break;

                    case "DA": //Debit in account
                    case "ST-CASH": //Sun Travel-Cash
                    case "ST-AP": //Sun Travel-Alipay
                    case "ST-BT": //Sun Travel-Bank Transfer
                    case "ST-CC": //Sun Travel-Credit Card
                        BookingTourResultData.wExpenseAmt = BookingTourResultData.wTotalAmt;
                        break;

                    case "GC": //Gifts from company
                        BookingTourResultData.wExpenseAmt = BookingTourResultData.wTotalAmt;
                        break;

                    default:
                        BookingTourResultData.wExpenseAmt = 0;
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

        private string __receiptNo;
        public string ReceiptNo {
            get { return __receiptNo; }
            set { Set(() => ReceiptNo, ref __receiptNo, value); }
        }

        private string __selectedGiftReasonCd = string.Empty;
        public string SelectedGiftReasonCd {
            get { return __selectedGiftReasonCd ?? (__selectedGiftReasonCd = string.Empty); }
            set { Set(() => SelectedGiftReasonCd, ref __selectedGiftReasonCd, value); }
        }

        private string __statusName;
        public string StatusName {
            get { return __statusName; }
            set { Set(() => StatusName, ref __statusName, value); }
        }

        private string __tourGuidestatus;
        public string TourGuideStatus {
            get { return __tourGuidestatus; }
            set { Set(() => TourGuideStatus, ref __tourGuidestatus, value); }
        }

        private string __supplierName;
        public string SupplierName {
            get { return __supplierName; }
            set { Set(() => SupplierName, ref __supplierName, value); }
        }

        private string __regionName;
        public string RegionName {
            get { return __regionName; }
            set { Set(() => RegionName, ref __regionName, value); }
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

        private RegionSuggestionProvider __regionSuggestionProvider;
        public RegionSuggestionProvider RegionSuggestionProvider {
            get { return __regionSuggestionProvider; }
            set { Set(() => RegionSuggestionProvider, ref __regionSuggestionProvider, value); }
        }

        private SupplierSuggestionProvider __supplierSuggestionProvider;
        public SupplierSuggestionProvider SupplierSuggestionProvider {
            get { return __supplierSuggestionProvider; }
            set { Set(() => SupplierSuggestionProvider, ref __supplierSuggestionProvider, value); }
        }
        #endregion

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

        private ICommand __openRelatedCashTransferCommand;
        public ICommand OpenRelatedCashTransferCommand {
            get { return __openRelatedCashTransferCommand ?? (__openRelatedCashTransferCommand = new RelayCommand(() => OpenRelatedCashTransfer())); }
        }

        private ICommand __removeVoucher;
        public ICommand removeVoucher {
            get { return __removeVoucher ?? (__removeVoucher = new RelayCommand<object>((param) => RemoveVoucher(param))); }
        }

        private ICommand _copyOrder;
        public ICommand CopyOrder {
            get { return _copyOrder ?? (_copyOrder = new RelayCommand<object>((param) => CopyOrderData(param))); }
        }
        #endregion

        #region CONSTRUCTOR
        public TourGuideDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
            __oldBookingTourResult = new GetBookingTourGuideResult();
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.TOURGUIDEDTL;
            ModuleTitle = "TOURGUIDEDTL";
            TitleName = Lang.typeTOURGUIDEDETAILS_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.PrintCommand, false);
            Set_CommandEnable(CommandLst.SMSCommand, false);
            Set_CommandEnable(CommandLst.PreviewCommand, false);
            Set_CommandEnable(CommandLst.SpecialCommand, false);
            Set_CommandEnable(CommandLst.ExportCommand, false);
            Set_CommandEnable(CommandLst.ApproveCommand, false);
            Set_CommandEnable(CommandLst.SavePrintCommand, false);
            Set_CommandEnable(CommandLst.SearchCommand, false);

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            BookingResultData = new GetBookingResult();
            BookingTourResultData = new GetBookingTourGuideResult();
            RemoveVoucherLstData = new ObservableCollection<SeteVoucherResult>();

            UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
            UcStrCounterAndAccountVM.IsUpdate = false;
            UcStrCounterAndAccountVM.LoadData(false);
            UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;
            UcStrCounterAndAccountVM.IsUpdate = false;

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

            if (ParamIn.bPageActionType?.ToString() == "TourGuideTravelPackage") {
                if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                    UcStartDateVM.wDate = RollsMary.Share.Utils.Now;
                    UcStartDateVM.wTime = RollsMary.Share.Utils.Now;
                    UcEndDateVM.wDate = RollsMary.Share.Utils.Now;
                    UcEndDateVM.wTime = RollsMary.Share.Utils.Now;
                    EnableTourGuideFieldsForTravelPkg();

                    if (ParamIn?.bData != null) {
                        PaymentMethod = "TP";
                        BookingTourResultData.wCurrCode = "HKD";
                        var pkg = (ParamIn.bData as ActionBookingTravelPackageRt);
                        if (pkg != null) {
                            UcTravelPackageVM.wTravePkgRid = pkg.pBookingTravelPackageResult.RowID.ToString();
                            BookingResultData.wTravePkgRid = pkg.pBookingTravelPackageResult.RowID;
                            await SetBookingDetail(pkg.pBookingResult);
                        }

                        BookingTourResultData.wBookingStatus = "P";
                        BookingTourResultData.wStartDt = DateTime.Now;
                        BookingTourResultData.wEndtDt = DateTime.Now.AddDays(1);
                        KeepOldValues();
                    }
                } else if (ParamIn.bActionType == ActionType.UPDATE) {
                    if (LoginInfo.RoleFunctionList.Any(item => item.wFunctionCd == FunctionCd && item.wActionType == "COPY" && item.wActionType != "MENU"))
                        IsShowCopy = Visibility.Visible;

                    EnableTourGuideFieldsForTravelPkg();
                    SetBookingTourGuideDetails(ParamIn.bData as GetBookingTourDetailsByPackageIdResult);

                    if (BookingTourResultData.wBookingRid > 0) {
                        #region Booking Related Expenses Transaction
                        UcBookingRelatedExpTranVM.BookingRid = BookingTourResultData.wBookingRid;
                        UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                        UcBookingRelatedExpTranVM.Status = 'A';
                        UcBookingRelatedExpTranVM.LoadData();
                        #endregion Booking Related Expenses Transaction

                        UcCashTransferVM.BookingRid = BookingTourResultData.wBookingRid;
                        await UcCashTransferVM.LoadData();
                    }

                    //如果該條record是昨天createb，按金 = 0 ,訂單 = 處理中，按金日期= 昨天的日期，但今天再開的時候，就要自動update至今天的日期
                    if (BookingResultData?.wDepositAmt == 0 && BookingTourResultData?.wBookingStatus == "P") {
                        BookingResultData.wDepositDebitDt = DateTime.Now.Date;
                        UcStrCounterAndAccountVM.wDepositDebitDate = DateTime.Now.Date;
                    }

                    KeepOldValues();
                }
            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                UcStartDateVM.wDate = RollsMary.Share.Utils.Now;
                UcStartDateVM.wTime = RollsMary.Share.Utils.Now;
                UcEndDateVM.wDate = RollsMary.Share.Utils.Now;
                UcEndDateVM.wTime = RollsMary.Share.Utils.Now;
                UcStrCounterAndAccountVM.IsEnable = true;
                UCDebitDateVM.IsEnable = true;
                BookingTourResultData.wCurrCode = "HKD";
                //BookingTourResultData.wBookingStatus = "P";
                PaymentMethod = "DA";
                UCDebitDateVM.wExpenseDateTime = DateTime.Now;
                KeepOldValues();
                UcStrCounterAndAccountVM.SetOldObject();
                BookingTourResultData.wStartDt = DateTime.Now;
                BookingTourResultData.wEndtDt = DateTime.Now;
            } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                //暂时隐藏
                if (LoginInfo.RoleFunctionList.Any(item => item.wFunctionCd == FunctionCd && item.wActionType == "COPY"))
                    IsShowCopy = Visibility.Visible;

                GetDocumentByRefTableRt.pRefRID = BookingTourResultData.wBookingRid;
                GetDocumentByRefTableRt.pRefTable = "eBooking";

                #region Booking Related Expenses Transaction
                UcBookingRelatedExpTranVM.BookingRid = BookingTourResultData.wBookingRid;
                UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                UcBookingRelatedExpTranVM.Status = 'A';
                UcBookingRelatedExpTranVM.LoadData();
                #endregion Booking Related Expenses Transaction

                UcCashTransferVM.BookingRid = BookingTourResultData.wBookingRid;
                await UcCashTransferVM.LoadData();

                await SetBookingDetail(this.BookingResultData);
                this.SetBookingTourDetail();

                //如果該條record是昨天createb，按金 = 0 ,訂單 = 處理中，按金日期= 昨天的日期，但今天再開的時候，就要自動update至今天的日期
                if (BookingResultData?.wDepositAmt == 0 && BookingTourResultData?.wBookingStatus == "P") {
                    BookingResultData.wDepositDebitDt = DateTime.Now.Date;
                }

                // Load Additional Expenses and UC TaskSheetLst
                if (BookingTourResultData.wBookingRid > 0) {
                    IsVisAddMode = Visibility.Visible;
                    TaskSheetLstRt.pRelatedRid = BookingTourResultData.wBookingRid;
                    TaskSheetLstRt.pRelatedType = "eBooking";
                }
            } else if (ParamIn.bActionType.Equals(ActionType.COPY)) {
                var _actionBooking = ParamIn.bData as ActionBookingTourRt;
                var _bookingResult = new GetBookingResult();
                RollsMary.Share.Utils.CopyClassProperties(_actionBooking.pBookingResult, ref _bookingResult);
                BookingResultData = _bookingResult;
                BookingTourResultData = _actionBooking.pBookingTourResult;

                await SetBookingDetail(this.BookingResultData);
                this.SetBookingTourDetail();

                UcStrCounterAndAccountVM.IsEnable = true;
                UCDebitDateVM.IsEnable = true;
                UCDebitDateVM.wDebitDate = DateTime.Now.Date;
                UCDebitDateVM.wExpenseDateTime = DateTime.Now;
                UCDebitDateVM.UcUpdatedbyVM.IsShow = false;
                KeepOldValues();
                UcStrCounterAndAccountVM.SetOldObject();

                ParamIn.bActionType = ActionType.INSERT;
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

            if (PaymentMethod == "DC" && UcCashTransferVM != null && UcCashTransferVM.CashTransferLst_UserControlData != null && UcCashTransferVM.CashTransferLst_UserControlData.Count > 0)
                IsPaymentMethod_DC = false;

            __originalBookingStatus = BookingTourResultData.wBookingStatus;
            __oldDepositAmt = BookingResultData?.wDepositAmt;

            if (!string.IsNullOrEmpty(BookingTourResultData.wTravelAgencyRid.ToString())) {
                var _supplierLst = CRM.Share.Global.OptionLst.TravelAgency.GetTourGuideTravelAgencyLst(true);
                SelectedSupplier = _supplierLst.FirstOrDefault(item => item.Key == BookingTourResultData.wTravelAgencyRid.ToString());
            }

            base.Preload();
            UcStrCounterAndAccountVM.IsInitState = false;
            this.IsDirty = false;
            this.IsBusy = false;
        }

        protected override void PreCheckUpdateActionBar() {
            if (BookingTourResultData != null) {
                /*------- Status Management Comman Code Started ----*/
                TypeOfBooking = BookingType.TOURGUIDE;
                BookingStatus = BookingTourResultData.wBookingStatus;
                UpdateActionBarStausButtonHandler();
                /*------- Status Management Comman Code Ended ----*/
            }

            if (BookingTourResultData != null)
                LockUnLockFields(BookingTourResultData.wBookingStatus);
            if (BookingTourResultData != null && BookingTourResultData.wBookingStatus != null
                && BookingTourResultData.wBookingStatus.ToLower().Equals("rf")) {
                UCDebitDateVM.IsEnableCancelDebitDate = false;
            }
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                if (__oldBookingTourResult != null) {
                    if (__oldBookingTourResult.wOrderNo != BookingTourResultData.wOrderNo ||
                        __oldBookingTourResult.wLang != BookingTourResultData.wLang ||
                        __oldBookingTourResult.wStartDt != BookingTourResultData.wStartDt ||
                        __oldBookingTourResult.wPeriod != BookingTourResultData.wPeriod ||
                        __oldBookingTourResult.wEndtDt != BookingTourResultData.wEndtDt ||
                        __oldBookingTourResult.wCost != BookingTourResultData.wCost ||
                        __oldBookingTourResult.wRemark != BookingTourResultData.wRemark ||
                        __oldBookingTourResult.wIsUseBlackCard != BookingTourResultData.wIsUseBlackCard) {
                        IsDirty = true;
                    }
                }
            }
            if (!IsDirty) IsDirty = CompareVoucherChanges();

            return base.Before_CloseCommand();
        }

        public override bool Before_SaveCommand() {
            if (!BeforeSaveBookingResult()) {
                return false;
            } else if (!BeforeSaveBookingTourResult()) {
                return false;
            } else if (!BeforeSaveVoucherResult()) {
                return false;
            }

            string strStatus = BookingTourResultData?.wBookingStatus ?? "P";
            if (strStatus == "C" && __originalBookingStatus != "C"
                && __oldDepositAmt > 0
                && Convert.ToDateTime(UCDebitDateVM.wDebitDate).Date != Convert.ToDateTime(UcStrCounterAndAccountVM.wDepositDebitDate).Date) {
                if (MessageBox.Show(Lang.msg_DifferenceDates_IsSave, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                    return false;
                }
            }

            IsDirty = true;
            ShowAddionalExpInProgressMsg(true);
            return base.Before_SaveCommand();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            IsAdditionalExpCancel = false;
            if (pRtn != null) {
                if (string.Equals(pFunctionCd, "UCVOUCHERLST") && ((string.IsNullOrEmpty(pRtn.bFunctionCd)) || (!pRtn.bFunctionCd.ToLower().Equals("additionalexpensedtl")))) {
                    AddVoucherLst(pRtn);
                    IsDirty = true;
                }
                if (pRtnType == PopupResultType.Cancel && string.Equals(pFunctionCd, "ADDITIONALEXPENSEDTL")) {
                    IsAdditionalExpCancel = true;
                }
            }

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                case "ADDITIONALEXPENSESLST":
                    OnDeleteAdditionalExpenseData(pParam.bData as AdditionalExpensesDetails);
                    break;

                case "TOURGUIDEDTL":
                    OnDeletePassengerInfoData(pParam.bData as GetPassengerDetailsByBookingId_BookingResult);
                    break;

                case "VOUCHERLST":
                    OnDeleteVoucherData(pParam.bData as SeteVoucherResult);
                    break;
            }
        }

        public override void Run_CancelCommand() {
            TourGuideStatus = "CL";
            UCDebitDateVM.Status = TourGuideStatus;
            UCDebitDateVM.IsEnable = true;
            UCDebitDateVM.IsDebitDateEnable = false;
            UCDebitDateVM.IsExpenseDateEnable = true;
            UCDebitDateVM.IsCancelVisible = true;
            UCDebitDateVM.wCancelDate = DateTime.Now.Date;
            UCDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
            UCDebitDateVM.IsCancelReasonEnable = true;
            BookingTourResultData.wBookingStatus = TourGuideStatus;
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            StatusName = StatusLst.FirstOrDefault(item => item.Key == TourGuideStatus)?.Title;

            UCDebitDateVM.IsCancelDebitVisible = false;
            UCDebitDateVM.IsCancelVisible = true;

            base.Run_CancelCommand();
        }

        public override void Run_ConfirmPaymentCommand() {
            string _oldBookingStatus = BookingTourResultData.wBookingStatus;

            BookingTourResultData.wBookingStatus = "C";
            if (!BeforeSaveBookingResult()) {
                BookingTourResultData.wBookingStatus = _oldBookingStatus;
                return;
            } else if (!BeforeSaveBookingTourResult()) {
                BookingTourResultData.wBookingStatus = _oldBookingStatus;
                return;
            } else if (!BeforeSaveVoucherResult()) {
                BookingTourResultData.wBookingStatus = _oldBookingStatus;
                return;
            }

            TourGuideStatus = "C";
            //取消按金金額
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            BookingTourResultData.wBookingStatus = TourGuideStatus;
            StatusName = StatusLst.FirstOrDefault(item => item.Key == TourGuideStatus)?.Title;

            UCDebitDateVM.IsOtherReasonVisible = false;
            UCDebitDateVM.IsCancelVisible = false;

            base.Run_ConfirmPaymentCommand();
        }

        public override async void Run_DelCommand() {
            this.IsBusy = true;
            try {
                if (__oldBookingTourResult != null) {
                    this.LoadVoucherDataCallback(await Task.Factory.StartNew(() => LoadVoucherData(__oldBookingTourResult.wBookingRid)));

                    var _rt = new ActionBookingTourRt();
                    _rt.pVoucherResult = VoucherLstData?.ToArray();
                    _rt.pAdditionalExpenses = new AdditionalExpensesResult[0];
                    _rt.pBookingResult = new SetBookingResult() {
                        RowID = __oldBookingTourResult.wBookingRid,
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wCancelBy = LoginInfo.wUserRid.GetValueOrDefault(),
                        wBookingStatus = "DL"
                    };
                    _rt.pBookingTourResult = SetBookingTourgDetails(__oldBookingTourResult);

                    _rt.bActionType = 'D';
                    _rt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rt.bNonceToken = __nonceGuid;
                    _rt.bIp = LoginInfo.wCurrentIp;

                    var _rp = await Task.Factory.StartNew(() => __repository.ActionBookingTour(_rt, ActionType.DELETE));
                    if (_rp?.msg == "OK") {
                        base.Run_DelCommand();
                        base.Run_CloseCommand();
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Tour Delete", ex.Message));
            } finally {
                this.IsBusy = false;
            }
        }

        public override void Run_RefundCommand() {
            TourGuideStatus = "RF";
            UCDebitDateVM.Status = TourGuideStatus;
            UCDebitDateVM.IsDebitDateEnable = false;
            UCDebitDateVM.IsExpenseDateEnable = true;
            UCDebitDateVM.IsCancelVisible = true;
            UCDebitDateVM.wCancelDate = DateTime.Now.Date;
            UCDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
            UCDebitDateVM.IsCancelReasonEnable = true;
            UCDebitDateVM.IsCancelDebitVisible = true;

            BookingTourResultData.wBookingStatus = TourGuideStatus;
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            StatusName = StatusLst.FirstOrDefault(item => item.Key == TourGuideStatus)?.Title;

            base.Run_RefundCommand();
        }

        public override void Run_SaveCommand() {
            if (!this.IsBusy)
                this.SaveBookingResults(base.UpdateUserRid.GetValueOrDefault(0));

            base.Run_SaveCommand();
        }

        public override void Run_UnqualifiedCommand() {
            //取消按金的日期 不可早於 確認該筆按金時的日期
            if (BookingResultData != null && BookingResultData.wDepositAmt > 0 &&
                (UCDebitDateVM.wDebitDate < BookingResultData.wDepositDebitDt)) {
                ShowMessage(DialogType.Caution, Lang.msgCancelDepositError);
                return;
            }

            if (this.BookingTourResultData?.wBookingRid > 0) {
                var _result = new GetUnqualifiedResult {
                    wAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount,
                    wBookingRid = this.BookingTourResultData.wBookingRid,
                    wBookingType = "eBooking"
                };
                ModelBase _param = new ModelBase() { bData = _result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.TOURGUIDEDTL };
                CreatePopup(typeof(UnqualifiedDtlView), "", _param, true, ActionType.INSERT, true, false);

                if (_param.bRefNo == "UNQUILIFED" && _param.bRowID > 0) {
                    BookingTourResultData.wUnqualifiedRid = _param.bRowID;
                    Set_CommandEnable(CommandLst.Ext1Command, false);
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                    Set_CommandEnable(CommandLst.Ext3Command, false);
                    TourGuideStatus = "UQ";
                    UCDebitDateVM.Status = TourGuideStatus;
                    UCDebitDateVM.IsDebitDateEnable = false;
                    UCDebitDateVM.IsExpenseDateEnable = true;
                    BookingTourResultData.wBookingStatus = TourGuideStatus;
                    UcStrCounterAndAccountVM.wDepositAmt = 0;
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    StatusName = StatusLst.FirstOrDefault(item => item.Key == TourGuideStatus)?.Title;

                    UCDebitDateVM.IsOtherReasonVisible = false;
                    UCDebitDateVM.IsCancelVisible = false;

                    _result = _param.bData as GetUnqualifiedResult;
                    if (_result?.wUpdBy > 0) {
                        // Update this.BookingResult
                        this.SetBookingDetailObject();

                        // Save Result
                        this.SaveBookingResults(_result.wUpdBy);
                    }
                }
            }
        }

        #region Booking Receipt
        protected override long? BookingRefRid => this.BookingTourResultData?.wBookingRid;

        protected override GetBookingReceiptRt GetBookingReceiptRt() {
            return new GetBookingReceiptRt {
                FunctionCd = this.FunctionCd,
                CustomerName = this.UcStrCounterAndAccountVM.wOwnerName,
                CustomerPhone = this.UcStrCounterAndAccountVM.wOwnerAuthTelephone,
                CreateUsrName = this.BookingTourResultData.wCreatedByCName,
                ReceitNo = this.BookingTourResultData.wRefNo, //發票單號為eBooking.wRefNo
                CurrencyType = this.BookingTourResultData.wCurrCode,
                PayMethod = this.PaymentMethodLst.FirstOrDefault(item => item.Key == this.PaymentMethod)?.Title?.Replace($"{this.PaymentMethod} - ", ""),
                Bookings = new BookingRt[] {
                    new BookingRt {
                        BookingRid = this.BookingRefRid,
                        BookingRefNo = this.BookingTourResultData.wRefNo,
                        BookingType = Lang.wBookingTour,
                        UnitPrice = this.TotalAmount,
                        Quantity = 1,
                        DebitDate = this.UCDebitDateVM.wDebitDate,
                        Contents = new BookingTourGuideInfo[] {
                            new BookingTourGuideInfo {
                                Region = this.SelectedRegion?.Title.Replace($"{this.SelectedRegion.Key} - ", "") + Lang.wIsTourGuide,
                                DateTime = this.BookingTourResultData.wStartDt
                            }
                        }
                    }
                }
            };
        }
        #endregion
        #endregion OVERRIDE FUNCTIONS

        #region PROEPRTY CHANGED EVENTS
        private void UcAdditionalExpensesLstVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("ucAdditionalExpensesLstViewModel" + "_" + e.PropertyName);
        }

        private void UcBookingRelatedExpTranLstVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcBookingRelatedExpTranLstViewModel" + "_" + e.PropertyName);
        }

        private void UcCashTransferVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcCashTransferViewModel" + "_" + e.PropertyName);
        }

        private void UcDebitDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDebitDateViewModel" + "_" + e.PropertyName);
        }

        private void UcDocumentLstViewModel_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDocumentLstViewModel" + "_" + e.PropertyName);
        }

        private void UcEndDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wDate") {
                if (UcEndDateVM.wDate < UcStartDateVM.wDate) {
                    UcEndDateVM.wDate = UcStartDateVM.wDate;
                    UcEndDateVM.wDateTextChanges = UcStartDateVM.wDate.ToString();
                }
            }
            RaisePropertyChanged("UcDateViewModel" + "_" + e.PropertyName);
        }

        private void UcStartDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wDate") {
                UcEndDateVM.wDisplayStartDate = UcStartDateVM.wDate;
                if (UcEndDateVM.wDate < UcStartDateVM.wDate) {
                    UcEndDateVM.wDate = UcStartDateVM.wDate;
                }
            }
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
                    if (BookingTourResultData == null || BookingTourResultData.wBookingStatus == "P") {
                        if (__ucTravelPackageVM.IsUseTravelPackage) {
                            PaymentMethod = "TP";
                            BookingTourResultData.wExpenseAmt = 0;
                        } else {
                            PaymentMethod = "DA";
                        }
                    }
                    break;
            }
            RaisePropertyChanged("UcTravelPackageViewModel" + "_" + e.PropertyName);
        }
        #endregion

        #region ASYNC CALLS
        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _regionLst = null;
                ObservableCollection<Option> _languageLst = null;
                ObservableCollection<Option> _paymentMethodLst = null;
                ObservableCollection<Option> _currencyLst = null;
                ObservableCollection<Option> _statusLst = null;
                ObservableCollection<Option> _giftReasonLst = null;
                ObservableCollection<Option> _travelAgencyLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _regionLst = Utils.GetLookupList("REGION"),
                        () => _languageLst = Utils.GetLookupList("SPEAK_LANG"),
                        () => _paymentMethodLst = Utils.GetLookupList("PAYMENT_TYPE"),
                        () => _currencyLst = Utils.GetLookupList("CURRENCY"),
                        () => _statusLst = Utils.GetLookupList("TOUR_GUIDE_STATUS", true, false),
                        () => _giftReasonLst = Utils.GetLookupList(CRMConstant.GiftReason),
                        () => _travelAgencyLst = this.LoadSupplier());
                });

                RegionLst = _regionLst;
                LanguageLst = _languageLst;
                PaymentMethodLst = _paymentMethodLst;
                CurrencyLst = _currencyLst;
                StatusLst = _statusLst;
                GiftReasonLst = _giftReasonLst;
                SupplierLst = _travelAgencyLst;

                this.SupplierSuggestionProvider = new SupplierSuggestionProvider(_travelAgencyLst);
                this.RegionSuggestionProvider = new RegionSuggestionProvider(_regionLst);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> LoadSupplier() {
            return CRM.Share.Global.OptionLst.TravelAgency.GetTourGuideTravelAgencyLst(false);
        }

        private async Task<bool> LoadData(long pBookingRid) {
            bool hasError = false;

            if (pBookingRid > 0) {
                try {
                    GetBookingRp _bookingRp = null;
                    GetBookingTourGuideRp _tourRp = null;


                    await Task.Factory.StartNew(() => {
                        Parallel.Invoke(
                            () => _bookingRp = this.LoadBookingData(pBookingRid),
                            () => _tourRp = this.LoadTourGuideData(pBookingRid));
                    });

                    if (!hasError)
                        hasError = this.LoadBookingDataCallback(_bookingRp);

                    if (!hasError)
                        hasError = this.LoadTourGuideDataCallback(_tourRp);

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
            GeteVoucherRp _voucherRp = null;
            GetPassengerDetailsByBookingIdRp _passengerRp = null;
            GetAdditionalExpenseByBookingRidRp _addExpRp = null;

            await Task.Factory.StartNew(() => {
                Parallel.Invoke(
                    () => _voucherRp = this.LoadVoucherData(pBookingRid),
                    () => _passengerRp = this.LoadPassengerData(pBookingRid),
                    () => _addExpRp = this.LoadAdditionalExpenseData(pBookingRid));
            });

            this.LoadVoucherDataCallback(_voucherRp);
            this.LoadPassengerDataCallback(_passengerRp);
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

        private GetBookingTourGuideRp LoadTourGuideData(long pBookingRid) {
            var _rt = new GetBookingTourGuideRt() {
                pBookingRid = pBookingRid,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetBookingTourGuide(_rt);
        }

        private bool LoadTourGuideDataCallback(GetBookingTourGuideRp _rp) {
            bool hasError = true;
            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        BookingTourResultData = _rp.wLst.FirstOrDefault();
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
                pwType = BookingType.TOURGUIDE.ToString(),
                bPageNum = 1,
                bPageSize = int.MaxValue,
                pwLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetPassengerDetailsId(_rt);
        }

        private void LoadPassengerDataCallback(GetPassengerDetailsByBookingIdRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                _rp.wLst.Foreach(item => item.wPersonRole = SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType == "PERSON_ROLE" && x.wCode == item.wPersonRole.Trim())?.wTitle);

                PassengerInfoListData = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>(_rp.wLst);
            } else
                PassengerInfoListData = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>();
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
                    addExpInfo.wIsUseBlackCard = item.wIsUseBlackCard == 'Y' ? 'Y' : 'N';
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
                    addExpInfo.wSpaRid = item.wSpaRid;
                    addExpInfo.wRestaurantRid = item.wRestaurantRid;
                    addExpInfo.wOtherReason = (item.wOtherReason == null ? string.Empty : item.wOtherReason);
                    addExpInfo.wTravelAgencyRid = item.wTravelAgencyRid;
                    if (item.wBookingStatus == "CL" || item.wBookingStatus == "RF") {
                        addExpInfo.wCancelReason = item.wCancelReasonCd;
                        addExpInfo.wCancelDt = item.wCancelDt == null ? DateTime.MinValue : Convert.ToDateTime(item.wCancelDt);
                        addExpInfo.wCancelDebitDt = item.wCancelDebitDt == null ? DateTime.MinValue : Convert.ToDateTime(item.wCancelDebitDt);
                    }

                    addExpInfo.wRefNo = item.wRefNo;
                    addExpInfo.wBookingRefRid = item.wBookingRefRid;
                    addExpInfo.pAdditionalExpensesServiceCounter = await LoadAdditionalExpenseServiceCounterData(item.wBookingRefRid);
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
            try {

                // 如果沒有經手人，拋出異常
                if (pUpdBy <= 0)
                    throw new ArgumentException(Lang.global_msgMissActionCode);

                this.IsBusy = true;

                if (BookingResultData == null)
                    return;

                var _rt = new ActionBookingTourRt() { bIp = LoginInfo.wCurrentIp };
                //获取扣數櫃台的貨幣
                BookingTourResultData.wCurrCode = this.GetDebitCounterCurrrCode(BookingResultData.wDebitCounterRid);
                if (ParamIn.bActionType == ActionType.INSERT)
                    BookingTourResultData.wBookingStatus = "P";

                _rt.pBookingResult = GetBookingResult(pUpdBy);
                _rt.pBookingTourResult = GetBookingTourResult(pUpdBy);

                // Set Passengers
                _rt.pPassengerDetailsResult = GetPassengerLst(pUpdBy);
                _rt.pSetPassengerTravelDocResult = __setPassengerTravelDocList?.Foreach(item => { item.wUpdBy = pUpdBy.ToString(); item.wUpdDt = RollsMary.Share.Utils.Now; }).ToArray();

                // set Voucher Lst Data
                VoucherLstData.AddRange(RemoveVoucherLstData);

                if (new[] { "CL", "RF", "UQ" }.Contains(_rt.pBookingTourResult.wBookingStatus)) {
                    VoucherLstData.Foreach(c => c.wStatus = "T");

                    _rt.pPassengerDetailsResult.Where(item => item.wStatus == "A").Foreach(item => item.wPassengerBookingStatus = "CL");
                }

                _rt.pVoucherResult = VoucherLstData?.Foreach(item => { item.wUpdBy = pUpdBy; item.wUpdDt = RollsMary.Share.Utils.Now; }).ToArray();

                // set Additional Expenses Lst Data
                _rt.pAdditionalExpenses = SetAdditionalExpensesList(pUpdBy);

                if (string.IsNullOrWhiteSpace(_rt.pBookingResult.wOtherReason))
                    _rt.pBookingResult.wOtherReason = string.Empty;

                SetDefualtValue(_rt);
                _rt.pBookingResult.wExpDateTime = _rt.pBookingResult.wExpDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                _rt.pBookingTourResult.wStartDateTime = _rt.pBookingTourResult.wStartDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                _rt.pBookingTourResult.wEndtDateTime = _rt.pBookingTourResult.wEndtDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);

                _rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;

                var _rp = await Task.Factory.StartNew(() => __repository.ActionBookingTour(_rt, ParamIn.bActionType));

                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Details", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    IsInitState = true;

                    if (_rp.wBookingRid > 0) {//For Insert case need to update the bookingid values, while updating it is not required
                        BookingResultData.RowID = _rp.wBookingRid;
                        BookingTourResultData.wBookingRid = _rp.wBookingRid;
                        BookingTourResultData.RowID = _rp.wBookingTourRid;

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

                        StatusName = StatusLst.FirstOrDefault(x => x.Key == BookingTourResultData.wBookingStatus)?.Title;

                        this.LoadBookingDataCallback(await Task.Factory.StartNew(() => this.LoadBookingData(_rp.wBookingRid)));

                        UCDebitDateVM.Status = BookingTourResultData.wBookingStatus;
                        BookingTourResultData.wRefNo = BookingResultData.wRefNo;
                        __oldDepositAmt = BookingResultData.wDepositAmt;
                        await SetBookingDetail(this.BookingResultData);
                        PaymentMethod = _rt.pBookingTourResult.wPaymentMethod;

                        IsVisAddMode = Visibility.Visible;
                        TaskSheetLstRt.pRelatedRid = _rp.wBookingRid;
                        TaskSheetLstRt.pRelatedType = "eBooking";

                        if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                            ParamIn.bActionType = ActionType.UPDATE;
                        }

                        // Send SMS
                        //----------------------------------------------------------
                        if (ParamIn.bActionType != ActionType.INSERT) {
                            if (__originalBookingStatus != _rt.pBookingTourResult.wBookingStatus &&
                            (_rt.pBookingTourResult.wBookingStatus == "C" || _rt.pBookingTourResult.wBookingStatus == "RF")) {
                                string _smsTemplateType = "";
                                if (_rt.pBookingTourResult.wBookingStatus == "C")
                                    _smsTemplateType = SMSTemplateType.SMS_CRM_TOURGUIDEBOOKING;
                                else if (_rt.pBookingTourResult.wBookingStatus == "RF")
                                    _smsTemplateType = SMSTemplateType.SMS_CRM_TOURGUIDEBOOKING_REFUND;

                                try {
                                    CreatePopup(typeof(Share.View.Popup.PopupCRMSMSPreviewView), "", new ModelBase() {
                                        bPageActionType = _smsTemplateType,
                                        bRowID = _rt.pBookingResult.RowID,
                                        bRefNo = "SMS_CRM_TOURGUIDEBOOKING",
                                        bGuid = __nonceGuid
                                    }, true);

                                    __originalBookingStatus = _rt.pBookingTourResult.wBookingStatus;
                                } catch (Exception ex) {
                                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), ex.Message));
                                }
                            }
                        }
                        //------------------------------------
                    }

                    await this.LoadBookingRelatedData(_rp.wBookingRid);

                    RemoveVoucherLstData.Clear();

                    ResetActionBarStatusButton();
                    ParamIn.bActionType = ActionType.UPDATE;
                    KeepOldValues();

                    this.PreCheckUpdateActionBar();

                    Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
                       (string.Equals(this.BookingStatus, "P", StringComparison.OrdinalIgnoreCase) ||
                       string.Equals(this.BookingStatus, "A", StringComparison.OrdinalIgnoreCase) ||
                       string.Equals(this.BookingStatus, "I", StringComparison.OrdinalIgnoreCase)));

                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);

                    IsInitState = false;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Details", ParamIn.bActionType.ToString(), e.Message));
            } finally {
                this.IsBusy = false;
                this.IsDirty = false;
            }
        }
        #endregion ASYNC CALLS

        #region PRIVATE FUNCTIONS
        private SetBookingResult GetBookingResult(long pUpdBy) {
            return new SetBookingResult() {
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
                wAsstBooker = string.IsNullOrWhiteSpace(BookingResultData.wAsstBooker) ? string.Empty : BookingResultData.wAsstBooker,
                wAssBookerTel = string.IsNullOrWhiteSpace(BookingResultData.wAssBookerTel) ? string.Empty : BookingResultData.wAssBookerTel,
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
                wDepositDebitDt = BookingResultData.wDepositDebitDt == null ? DateTime.Today : BookingResultData.wDepositDebitDt,
                wDepositDebitDate = UcStrCounterAndAccountVM.wDepositDebitDate?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE) ?? DateTime.Today.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE),
                wGiftReasonCd = SelectedGiftReasonCd,
                wBookingStatus = BookingTourResultData.wBookingStatus,
                wCoordinator = UcStrCounterAndAccountVM.wCoordinator,
                wIsUser = UcStrCounterAndAccountVM.IsUser ? 'Y' : 'N',
                wUser = UcStrCounterAndAccountVM.wUser
            };
        }

        private GetBookingTourGuideResult GetBookingTourResult(long pUpdBy) {
            return new GetBookingTourGuideResult {
                RowID = BookingTourResultData.RowID,
                wBookingRid = BookingTourResultData.wBookingRid,
                wRegion = BookingTourResultData.wRegion,
                wTravelAgencyRid = BookingTourResultData.wTravelAgencyRid.Equals(0) ? -1 : BookingTourResultData.wTravelAgencyRid,
                wLang = BookingTourResultData.wLang,
                wOrderNo = BookingTourResultData.wOrderNo,
                wStartDt = BookingTourResultData.wStartDt,
                wEndtDt = BookingTourResultData.wEndtDt,
                wPaymentMethod = BookingTourResultData.wPaymentMethod = PaymentMethod,
                wPeriod = BookingTourResultData?.wPeriod ?? string.Empty,
                wExpenseAmt = BookingTourResultData.wExpenseAmt,
                wTotalAmt = BookingTourResultData.wTotalAmt,
                wCost = BookingTourResultData.wCost,
                wAdditionalExp = BookingTourResultData.wAdditionalExp,
                wCurrCode = BookingTourResultData.wCurrCode,
                wRemark = BookingTourResultData.wRemark,
                wStatus = 'A',
                wBookingStatus = BookingTourResultData.wBookingStatus,
                wUnqualifiedRid = BookingTourResultData.wUnqualifiedRid,
                wReceiptNo = BookingTourResultData.wReceiptNo = string.IsNullOrWhiteSpace(ReceiptNo) ? string.Empty : ReceiptNo,
                wCrtDt = RollsMary.Share.Utils.Now,
                wCrtBy = base.UpdateUserRid ?? 0,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
                wIsUseBlackCard = BookingTourResultData.wIsUseBlackCard == 'Y' ? 'Y' : 'N'
            };
        }

        private GetBookingTourGuideResult SetBookingTourgDetails(GetBookingTourGuideResult result) {
            return result == null ? null : new GetBookingTourGuideResult {
                RowID = result.RowID,
                wBookingRid = result.wBookingRid,
                wTravelAgencyRid = result.wTravelAgencyRid,
                wOrderNo = result.wOrderNo,
                wBookingStatus = result.wBookingStatus == "C" ? "RF" : "CL",
                wCurrCode = result.wCurrCode,
                wTotalAmt = result.wTotalAmt,
                wLang = result.wLang,
                wStatus = 'A',
                wCrtDt = RollsMary.Share.Utils.Now,
                wCrtBy = base.UpdateUserRid ?? 0,
                wUpdBy = base.UpdateUserRid ?? 0,
                wUpdDt = RollsMary.Share.Utils.Now,
                wIsUseBlackCard = 'N'
            };
        }

        private SetPassengerDetailsResult[] GetPassengerLst(long pUpdBy) {
            var _passengerLst = new List<SetPassengerDetailsResult>();
            if (PassengerInfoListData?.Count > 0) {
                _passengerLst.AddRange(PassengerInfoListData.Select(item => new SetPassengerDetailsResult {
                    wBookingRid = item.wBookingRid,
                    wRoomBookingRid = -1,
                    wCasinoCardRid = -1,
                    RowID = item.RowID,
                    wPersonRid = item.wPersonRid,
                    wPersonTravelDocRid = -1,
                    wTakeOffDt = item.wTakeOffDt,
                    wClientTicketNo = string.Empty,
                    wStatus = string.IsNullOrEmpty(item.wStatus) ? "A" : item.wStatus,
                    wAirTicketBookingRid = -1,
                    wAirTicketGroupBookingRid = -1,
                    wDestination = string.Empty,
                    wRemark = (string.IsNullOrEmpty(item.wRemark) ? string.Empty : item.wRemark),
                    wCheckInServiceBookingRid = -1,
                    wDepartFlightNo = string.Empty,
                    wAirlineId = string.Empty,
                    wPrivatePlaneBookingId = -1,
                    wRequesterAcc = item.wRequesterAcc > 0 ? item.wRequesterAcc : -1,
                    wClientBookingId = -1,
                    wUpdBy = pUpdBy,
                    wUpdDt = RollsMary.Share.Utils.Now,
                    wCrtBy = LoginInfo.wUserRid.GetValueOrDefault(-1),
                    wCrtDt = RollsMary.Share.Utils.Now,
                    wType = PASSENGER_TYPE.TOURGUIDE,
                    wAmount = 0,
                    wCost = 0,
                    wIsValidDateLessThanSixMnth = item.wIsValidDateLessThanSixMnth == '\0' ? 'N' : 'Y',
                    wRefRid = item.wRefRid,
                    wPassengerSeqNo = item.wPassengerSeqNo,
                    wCancelBy = item.wCancelBy,
                    wCancelDebitDt = item.wCancelDebitDt,
                    wCancelDt = item.wCancelDt,
                    wChangeOrderCount = 0,
                    wCancelReasonCd = string.IsNullOrWhiteSpace(item.wCancelReasonCd) ? string.Empty : item.wCancelReasonCd,
                    wIsWaiting = 'N',
                    wRouteRid = -1,
                    wOrderNo = string.IsNullOrWhiteSpace(item.wCheckInServiceOrderNo) ? string.Empty : item.wCheckInServiceOrderNo,
                    wOtherReason = string.IsNullOrWhiteSpace(item.wOtherReason) ? string.Empty : item.wOtherReason,
                    ///如果大单状态是 完成  小单的状态 也要变为 完成
                    wPassengerBookingStatus = BookingTourResultData.wBookingStatus == "C" && item.wStatus == "A" ? "C" : item.wPassengerBookingStatus
                }));
            }

            return _passengerLst.ToArray();
        }

        private async void AddCashTransfer() {
            if (__oldBookingTourResult.wPaymentMethod == PaymentMethod &&
                UcStrCounterAndAccountVM != null &&
                BookingResultData.RowID > 0 &&
                BookingResultData?.wDebitAgentCodeIn == UcStrCounterAndAccountVM.wDebitAccount &&
                BookingResultData?.wDebitCounterRid == UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>()) {
                var result = new GetBookingByCashTransferResult() {
                    RowID = BookingResultData.RowID,
                    wDebitAgentCodeIn = BookingResultData.wDebitAgentCodeIn,
                    wDebitCounterRid = UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>()
                };
                ModelBase _param = new ModelBase() { bData = result, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                CreatePopup(typeof(CashTransferDtlView), "", _param, true, ActionType.UPDATE);
                UcCashTransferVM.BookingRid = BookingResultData.RowID;
                await UcCashTransferVM.LoadData();
                if (UcCashTransferVM != null && UcCashTransferVM.CashTransferLst_UserControlData != null && UcCashTransferVM.CashTransferLst_UserControlData.Count() > 0) {
                    ReceiptNo = string.Join(",", UcCashTransferVM.CashTransferLst_UserControlData.Select(obj => obj.wRefNo));
                    IsPaymentMethod_DC = false;
                }
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingTourFirst);
            }
        }

        private async void AddAdditionalExpenseDetails() {
            if (BookingTourResultData.RowID <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingTourFirst);
            } else {
                ModelBase _param = new ModelBase() { bData = Utils.SetAdditionalExpensesServiceCounter(UcStrCounterAndAccountVM, UCDebitDateVM, UcTravelPackageVM.wEventCodeRid), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "AdditionalExpenseDetails";
                _param.bRowID = BookingResultData.RowID;
                _param.bMsg = "Tour";
                CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.INSERT, true, false);

                LoadAdditionalExpenseDataCallback(await Task.Factory.StartNew(() => LoadAdditionalExpenseData(BookingTourResultData.wBookingRid)));
            }
        }

        private void AddPassengerInfo() {
            if (BookingTourResultData.RowID <= 0) {
                ShowMessage(DialogType.Information, Lang.Msg_SaveBookingValidationMessage);
            } else {
                if (PassengerInfoListData == null)
                    PassengerInfoListData = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>();

                __editPassInfo = null;
                UcPassengerInfoModel _passModel = CreatePassengerInfoDetails(null);
                _passModel.wPassengerSeqNo = PassengerInfoListData.Count + 1;
                _passModel.ReqAgentCodeIn = Convert.ToInt64(UcStrCounterAndAccountVM.wAccountRequested);
                ModelBase _param = new ModelBase() { bData = null, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = ViewModelCode.UCPASSENGERINFO;
                _param.bData = _passModel;
                _param.bMsg = BookingType.TOURGUIDE.ToString();
                _param.bActionType = ActionType.INSERT;
                CreatePopup(typeof(UcPassengerInfoView), string.Empty, _param, true, ActionType.INSERT);
                if (_param.bPageActionType.Equals(ViewModelCode.UCPASSENGERINFO) && _param.bData != null) {
                    BindPassengerInfo(_param.bData as UcPassengerInfoModel);
                }

                IsDirty = _param.IsDirty;
            }
        }

        private void AddVoucher() {
            if (BookingResultData.RowID > 0) {
                ModelBase _param = new ModelBase() { bData = Utils.GeTempUsedVoucherNo(VoucherLstData, UcAdditionalExpensesLstVM), bFunctionCd = ViewModelCode.VOUCHERLST };
                CreatePopup(typeof(eVoucherLstView), "", _param, true);
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingTourFirst);
            }
        }

        private void AddVoucherLst(ModelBase pRtn) {
            var list = pRtn.bData as List<GetVoucherResult>;

            if (VoucherLstData == null)
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();

            if (list?.Count > 0) {
                foreach (var item in list) {
                    var result = new SeteVoucherResult();
                    result.wVoucherRid = item.RowID;
                    result.wVoucherNo = item.wVoucherRefNo.ToString();
                    result.wVoucherType = item.wVoucherType;
                    result.wAmount = item.wVoucherValue;
                    result.wServiceCounterName = item.wCounterCName;
                    result.wServiceCounterRid = item.wCounterRID;
                    result.wLineGrp = string.IsNullOrWhiteSpace(item.wCorporateCName) ? string.Empty : item.wCorporateCName;
                    result.wCurrCode = item.wVoucherCurrCode;
                    result.wRemark = item.wRemark;
                    result.wTicketType = item.wVoucherType;
                    result.wSeqNo = 1;
                    result.wStatus = "I";
                    result.wCrtDt = RollsMary.Share.Utils.Now;
                    result.wCrtBy = base.UpdateUserRid ?? 0;
                    result.wUpdBy = base.UpdateUserRid ?? 0;
                    result.wUpdDt = RollsMary.Share.Utils.Now;
                    result.wBookingRid = BookingTourResultData?.wBookingRid ?? 0;

                    if (VoucherLstData.FirstOrDefault(x => x.wVoucherRid == item.RowID) == null)
                        VoucherLstData.Add(result);
                }
            }
        }

        private bool BeforeSaveBookingResult() {
            if (!ValidateAutoComplete()) return false;
            SetBookingDetailObject();

            if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDebitStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingTour, " " + Lang.wDebitServiceCounter)));
                return false;
            } else if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wReqStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingTour, " " + Lang.wStrCntRequestedForBooking)));
                return false;
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingTour, " " + Lang.wAccountRequest)));
                return false;
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingTour, " " + Lang.wDebitAccount)));
                return false;
            } else if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wCoordinator))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingTour, " " + Lang.wCoordinator)));
                return false;
            } else if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wUser))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingTour, " " + Lang.wUser)));
                return false;
            }
            //确认消费时要check確認戶主/授權人
            if (BookingTourResultData?.wBookingStatus == "C" && UcStrCounterAndAccountVM.UcAgentVM.AgentData?.wType == "AGENT" && string.IsNullOrEmpty(UcStrCounterAndAccountVM.cmbOwnerText)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingTour, " " + Lang.wAccOwnerAuthorizer)));
                return false;
            }
            string tempStatus = BookingTourResultData?.wBookingStatus ?? "P";
            if (tempStatus != "P" && tempStatus != "RF" && tempStatus != "CL" && tempStatus != "UQ") {
                if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDepartmentRequested))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingTour, " " + Lang.wDepReqForBooking)));
                    return false;
                }
                if ((!((!string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) ? Convert.ToInt64(UcTravelPackageVM.wTravePkgRid) : 0) > 0) && UcTravelPackageVM.IsUseTravelPackage)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingTour, " " + Lang.wTravelPackage)));
                    return false;
                }
                if (PaymentMethod == "GC" && tempStatus != "" && UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingTour, " " + Lang.wStaffReqForBooking)));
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
            // 供應商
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
            //地區
            if (SelectedRegion == null) {
                if (!string.IsNullOrWhiteSpace(RegionName) && RegionLst != null && RegionLst.Count > 0) {
                    if (RegionLst.Where(obj => obj.Title == RegionName).ToList().Count == 0) {
                        RegionName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgRegionError);
                        return false;
                    } else {
                        SelectedRegion = RegionLst.Where(dl => dl.Title == RegionName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(RegionName) && (RegionLst == null || RegionLst.Count == 0)) {
                    RegionName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgRegionError);
                    return false;
                }
            }
            return true;
        }

        private bool BeforeSaveBookingTourResult() {
            string tempStatus = BookingTourResultData?.wBookingStatus ?? "P";
            if (tempStatus != "P" && tempStatus != "CL" && tempStatus != "UQ" && tempStatus != "RF") {
                if (string.IsNullOrEmpty(BookingTourResultData.wRegion) || BookingTourResultData.wRegion.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingTour, " " + Lang.wRegion)));
                    return false;
                } else if ((string.IsNullOrEmpty(PaymentMethod) || PaymentMethod.Trim() == "")) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgPaymentMethodError));
                    return false;
                } else if (string.IsNullOrEmpty(BookingTourResultData.wOrderNo)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingTour, " " + Lang.wOrderNo)));
                    return false;
                } else if (BookingTourResultData.wTravelAgencyRid < 1) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingTour, " " + Lang.wSupplier)));
                    return false;
                }
            }
            if (TotalAmount == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingTour, " " + Lang.wTotalAmt)));
                return false;
                //} else if (UcEndDateVM.wDate != null && UcStartDateVM.wDate != null && UcStartDateVM.wDate > UcEndDateVM.wDate) {
                //    ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.wBookingTour, " " + Lang.msgStartDateValidation)));
                //    return false;
            } else if (BookingTourResultData.wStartDt != null && BookingTourResultData.wEndtDt != null && BookingTourResultData.wStartDt > BookingTourResultData.wEndtDt) {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.wBookingTour, " " + Lang.msgStartDateValidation)));
                return false;
            } else if (!UCDebitDateVM.ValidateCancelStatus(BookingTourResultData.wBookingStatus, Lang.wBookingTour)) {
                return false;
            }
            if (string.IsNullOrEmpty(BookingTourResultData.wOrderNo) || BookingTourResultData.wOrderNo.Trim() == "") {
                BookingTourResultData.wOrderNo = string.Empty;
            }
            if (BookingTourResultData.wTravelAgencyRid < 1)
                BookingTourResultData.wTravelAgencyRid = -1;

            if (string.IsNullOrEmpty(BookingTourResultData.wCurrCode) || BookingTourResultData.wCurrCode.Trim() == "") {
                BookingTourResultData.wCurrCode = string.Empty;
            }
            if (string.IsNullOrEmpty(BookingTourResultData.wRemark) || BookingTourResultData.wRemark.Trim() == "") {
                BookingTourResultData.wRemark = string.Empty;
            }
            if (string.IsNullOrEmpty(BookingTourResultData.wLang) || BookingTourResultData.wLang.Trim() == "") {
                BookingTourResultData.wLang = string.Empty;
            }
            if (string.IsNullOrWhiteSpace(ReceiptNo)) {
                BookingTourResultData.wReceiptNo = string.Empty;
            } else {
                BookingTourResultData.wReceiptNo = ReceiptNo;
            }
            if (string.IsNullOrEmpty(BookingTourResultData.wRegion) || BookingTourResultData.wRegion.Trim() == "") {
                BookingTourResultData.wRegion = string.Empty;
            }
            return true;
        }

        private bool BeforeSaveVoucherResult() {
            return true;
        }

        private void BindPassengerInfo(UcPassengerInfoModel pPassengerInfoModelData) {
            if (__setPassengerTravelDocList == null)
                __setPassengerTravelDocList = new List<SetPassengerTravelDocResult>();
            if (__editPassInfo != null && PassengerInfoListData.Count > 0)
                PassengerInfoListData.Remove(__editPassInfo);
            __editPassInfo = null;
            if (pPassengerInfoModelData != null) {
                GetPassengerDetailsByBookingId_BookingResult _passInfo = new GetPassengerDetailsByBookingId_BookingResult();
                _passInfo = pPassengerInfoModelData.GetPassengerDetailsResult;
                if (_passInfo.wCrtDt == DateTime.MinValue) {
                    _passInfo.wCrtDt = RollsMary.Share.Utils.Now;
                    _passInfo.wCrtBy = LoginInfo.wUserRid.GetValueOrDefault();
                }
                _passInfo.wBookingRid = BookingTourResultData.wBookingRid;
                _passInfo.wRefNo = Utils.GetPassengerRefNo(BookingResultData.wRefNo, _passInfo.wPassengerSeqNo);

                PassengerInfoListData.Add(_passInfo);

                if (__setPassengerTravelDocList != null && __setPassengerTravelDocList.Count > 0) {
                    __setPassengerTravelDocList.RemoveAll(x => x.wPassengerDetailsRid == _passInfo.wPassengerSeqNo);
                    __setPassengerTravelDocList.RemoveAll(x => x.wPassengerDetailsRid == _passInfo.RowID);
                } else
                    __setPassengerTravelDocList = new List<BookingService.SetPassengerTravelDocResult>();
                if (pPassengerInfoModelData.SetPassengerTravelDocResult != null && pPassengerInfoModelData.SetPassengerTravelDocResult.Count > 0)
                    __setPassengerTravelDocList.AddRange(pPassengerInfoModelData.SetPassengerTravelDocResult);
                // Quantity = PassengerInfoListData.Count;
            }
        }

        private void SetExpAmt(decimal? totalAmt) {
            BookingTourResultData.wTotalAmt = totalAmt.GetValueOrDefault(0);
            switch (PaymentMethod) {
                case "DC":
                case "CASH":
                case "BT":
                case "AP": //Alipay
                case "OS": //Oversea
                    BookingTourResultData.wExpenseAmt = 0;
                    break;

                case "DA":
                case "ST-CASH": //Sun Travel-Cash
                case "ST-AP": //Sun Travel-Alipay
                case "ST-BT": //Sun Travel-Bank Transfer
                case "ST-CC": //Sun Travel-Credit Card
                    BookingTourResultData.wExpenseAmt = totalAmt.GetValueOrDefault(0);
                    break;

                case "GC":
                    BookingTourResultData.wExpenseAmt = totalAmt.GetValueOrDefault(0);
                    break;
            }
        }

        private bool CheckBookingDetailChanges() {
            if (__oldBookingTourResult.wRegion != BookingTourResultData.wRegion)
                return true;
            if (__oldBookingTourResult.wTravelAgencyRid != BookingTourResultData.wTravelAgencyRid)
                return true;
            if (__oldBookingTourResult.wOrderNo != BookingTourResultData.wOrderNo)
                return true;
            if (__oldBookingTourResult.wLang != BookingTourResultData.wLang)
                return true;
            if (__oldBookingTourResult.wRemark != BookingTourResultData.wRemark)
                return true;
            //if (__oldBookingTourResult.wStartDt != UcStartDateVM.wDateTime.GetValueOrDefault())
            //    return true;
            if (__oldBookingTourResult.wStartDt != BookingTourResultData.wStartDt)
                return true;
            //if (__oldBookingTourResult.wEndtDt != UcEndDateVM.wDateTime.GetValueOrDefault())
            //    return true;
            if (__oldBookingTourResult.wEndtDt != BookingTourResultData.wEndtDt)
                return true;
            if (__oldBookingTourResult.wPaymentMethod != PaymentMethod)
                return true;
            if (__oldBookingTourResult.wReceiptNo != ReceiptNo)
                return true;
            if (__oldBookingTourResult.wExpenseAmt != BookingTourResultData.wExpenseAmt)
                return true;
            if (__oldBookingTourResult.wTotalAmt != TotalAmount.GetValueOrDefault(0))
                return true;
            if (__oldBookingTourResult.wCurrCode != BookingTourResultData.wCurrCode)
                return true;
            if (__oldBookingTourResult.wBookingStatus != BookingTourResultData.wBookingStatus)
                return true;
            if (__oldBookingTourResult.wPeriod != BookingTourResultData.wPeriod)
                return true;
            if (__oldBookingTourResult.wCost != BookingTourResultData.wCost)
                return true;
            if (__oldBookingTourResult.wAdditionalExp != BookingTourResultData.wAdditionalExp)
                return true;
            return false;
        }

        private bool CompareBookingChanges() {
            long _travelPckRid = (string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) || !UcTravelPackageVM.IsUseTravelPackage) ? -1 : Convert.ToInt64(UcTravelPackageVM.wTravePkgRid);
            if (__oldBookingResultData != null) {
                if (__oldBookingResultData.wTravePkgRid != _travelPckRid)
                    return true;
                if (__oldBookingResultData.wCancelReasonCd != UCDebitDateVM.wCancelReason)
                    return true;
                else if (!string.IsNullOrWhiteSpace(UCDebitDateVM.wOtherReason) && string.IsNullOrWhiteSpace(__oldBookingResultData.wOtherReason) && __oldBookingResultData.wOtherReason != UCDebitDateVM.wOtherReason)
                    return true;
            } else {
                if (_travelPckRid > 0)
                    return false;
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

        private void CopyOrderData(Object pRecord) {
            if (BookingTourResultData.RowID < 1) {
                ShowMessage(DialogType.Information, Lang.Msg_SaveBookingValidationMessage);
                return;
            }
            Before_CloseCommand();
            base.Run_CloseCommand();

            ActionBookingTourRt actionBooking = new ActionBookingTourRt() { bIp = LoginInfo.wCurrentIp };
            actionBooking.pBookingResult = new CRM.Booking.BookingService.SetBookingResult() {
                wBookingType = BookingResultData.wBookingType,
                wRefNo = "",
                wReqCounterRid = BookingResultData.wReqCounterRid,
                wDebitCounterRid = BookingResultData.wDebitCounterRid,
                wReqAgentCodeIn = BookingResultData.wReqAgentCodeIn,
                wDebitAgentCodeIn = BookingResultData.wDebitAgentCodeIn,
                wReqCustomerRid = BookingResultData.wReqCustomerRid,
                wDebitCustomerRid = BookingResultData.wDebitCustomerRid,
                wReqDepartment = BookingResultData.wReqDepartment,
                wReqUserRid = BookingResultData.wReqUserRid,
                wAsstBooker = string.IsNullOrWhiteSpace(BookingResultData.wAsstBooker) ? string.Empty : BookingResultData.wAsstBooker,
                wAssBookerTel = string.IsNullOrWhiteSpace(BookingResultData.wAssBookerTel) ? string.Empty : BookingResultData.wAssBookerTel,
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
                wCoordinator = UcStrCounterAndAccountVM.wCoordinator,
                wIsUser = UcStrCounterAndAccountVM.IsUser ? 'Y' : 'N',
                wUser = UcStrCounterAndAccountVM.wUser
            };
            actionBooking.pBookingTourResult = new GetBookingTourGuideResult {
                RowID = -1,
                wBookingRid = -1,
                wRegion = BookingTourResultData.wRegion,
                wTravelAgencyRid = BookingTourResultData.wTravelAgencyRid.Equals(0) ? -1 : BookingTourResultData.wTravelAgencyRid,
                wLang = BookingTourResultData.wLang,
                wOrderNo = BookingTourResultData.wOrderNo,
                wStartDt = BookingTourResultData.wStartDt,
                wEndtDt = BookingTourResultData.wEndtDt,
                wPaymentMethod = BookingTourResultData.wPaymentMethod = PaymentMethod,
                wPeriod = string.IsNullOrEmpty(BookingTourResultData.wPeriod) ? string.Empty : BookingTourResultData.wPeriod,
                wExpenseAmt = BookingTourResultData.wExpenseAmt,
                wTotalAmt = BookingTourResultData.wTotalAmt,
                wCost = BookingTourResultData.wCost,
                wAdditionalExp = 0,
                wCurrCode = BookingTourResultData.wCurrCode,
                wRemark = BookingTourResultData.wRemark,
                wStatus = 'A',
                wBookingStatus = "P",
                wUnqualifiedRid = BookingTourResultData.wUnqualifiedRid,
                wReceiptNo = BookingTourResultData.wReceiptNo = string.IsNullOrWhiteSpace(ReceiptNo) ? string.Empty : ReceiptNo,
                wIsUseBlackCard = BookingTourResultData.wIsUseBlackCard == 'Y' ? 'Y' : 'N'
            };

            ModelBase _param = new ModelBase() { bData = actionBooking, bActionType = ActionType.COPY, bFunctionCd = FunctionCd };
            CreatePopup(typeof(TourGuideDtlView), string.Empty, _param, true, _param.bActionType);
        }

        private UcPassengerInfoModel CreatePassengerInfoDetails(GetPassengerDetailsByBookingId_BookingResult _result) {
            UcPassengerInfoModel _ucPassengerInfoModel = new UcPassengerInfoModel();
            _ucPassengerInfoModel.ReqAgentCode = UcStrCounterAndAccountVM.wAccountRequested;
            _ucPassengerInfoModel.BookingType = BookingType.TOURGUIDE;
            _ucPassengerInfoModel.wExpDt = UCDebitDateVM.wExpenseDateTime;
            _ucPassengerInfoModel.wDebitDt = UCDebitDateVM.wDebitDate;
            _ucPassengerInfoModel.ReqAgentCodeIn = Convert.ToInt64(UcStrCounterAndAccountVM.wAccountRequested);
            if (_result != null) {
                _ucPassengerInfoModel.BookingClientStatus = _result.wPassengerBookingStatus;
                _ucPassengerInfoModel.BookingRefNo = Utils.GetPassengerRefNo(BookingResultData.wRefNo, _result.wPassengerSeqNo);
                _ucPassengerInfoModel.ReqAgentCodeIn = _result.wRequesterAcc;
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
            _ucPassengerInfoModel.BookingRid = BookingTourResultData.wBookingRid;
            _ucPassengerInfoModel.BookingStatus = BookingTourResultData.wBookingStatus;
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
            Check_ActionCodeProcess("DELPASSENGER", new ModelBase() { bData = pRecord }, "TOURGUIDEDTL");
        }

        private async void EditAdditonalExpenseDetails(object pRecord) {
            AdditionalExpensesDetails result = pRecord as AdditionalExpensesDetails;

            ModelBase _param = new ModelBase() { bData = new GetAdditionalExpenseResult(), bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bPageActionType = "AdditionalExpenseDetails";
            _param.bRowID = result.wBookingRefRid;
            _param.bMsg = "Tour";
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.UPDATE, true, false);

            this.LoadAdditionalExpenseDataCallback(await Task.Factory.StartNew(() => LoadAdditionalExpenseData(BookingTourResultData.wBookingRid)));
        }

        private async void EditCashTransfer(object pRecord) {
            GetCashTransferLst_UserControlResult _rec = pRecord as GetCashTransferLst_UserControlResult;
            ModelBase _param = new ModelBase() { bRowID = _rec.RowID, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            CreatePopup(typeof(CashTransferDtlView), "", _param, true, ActionType.UPDATE);

            UcCashTransferVM.BookingRid = BookingTourResultData.wBookingRid;
            await UcCashTransferVM.LoadData();
        }

        private void EditPassengerInfo(object pRecord) {
            ModelBase _param = new ModelBase() { bData = null, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            GetPassengerDetailsByBookingId_BookingResult _passengerDetailsByBookingIdResult = pRecord as GetPassengerDetailsByBookingId_BookingResult;
            __editPassInfo = _passengerDetailsByBookingIdResult;
            _param.bData = CreatePassengerInfoDetails(_passengerDetailsByBookingIdResult);
            _param.bActionType = ActionType.UPDATE;
            _param.bRowID = _passengerDetailsByBookingIdResult.wPersonRid;
            _param.bMsg = BookingType.TOURGUIDE.ToString();
            _param.bPageActionType = ViewModelCode.UCPASSENGERINFO;
            CreatePopup(typeof(UcPassengerInfoView), string.Empty, _param, true, ActionType.UPDATE);
            if (_param.bPageActionType.Equals(ViewModelCode.UCPASSENGERINFO) && _param.bData != null) {
                BindPassengerInfo(_param.bData as UcPassengerInfoModel);
            }
            IsDirty = _param.IsDirty;
        }

        private void EnableTourGuideFieldsForTravelPkg() {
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

            BookingTourResultData.wCurrCode = "HKD";
            PaymentMethod = "DA";
            UCDebitDateVM.wExpenseDateTime = DateTime.Now;
        }

        private void KeepOldBookingObj() {
            UcStrCounterAndAccountVM.SetOldObject();
            __oldBookingResultData = (GetBookingResult)RollsMary.Share.Utils.CloneObject(BookingResultData);
            if (__oldBookingResultData != null)
                __oldBookingResultData.wTravePkgRid = (string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) || !UcTravelPackageVM.IsUseTravelPackage) ? -1 : Convert.ToInt64(UcTravelPackageVM.wTravePkgRid);
        }

        private void KeepOldValues() {
            __oldBookingTourResult = (GetBookingTourGuideResult)RollsMary.Share.Utils.CloneObject(BookingTourResultData);
            __oldBookingTourResult.wPaymentMethod = PaymentMethod;
            __oldBookingTourResult.wCurrCode = BookingTourResultData.wCurrCode;
            __oldBookingTourResult.wStartDt = BookingTourResultData.wStartDt;
            __oldBookingTourResult.wEndtDt = BookingTourResultData.wEndtDt;
            __oldBookingTourResult.wTotalAmt = TotalAmount.GetValueOrDefault(0);
            __oldBookingTourResult.wReceiptNo = ReceiptNo;
        }

        private async Task SetBookingDetail(GetBookingResult pBookingResult) {
            if (pBookingResult != null) {
                UcStrCounterAndAccountVM.IsEditMode = true;

                UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = "Y";
                UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = "Y";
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
                    pBookingResult.wOwnerAuthTelephone,
                    pBookingResult.wDepositAmt,
                    pBookingResult.wDepositDebitDt);
                UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = string.Empty;
                UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = string.Empty;

                UCDebitDateVM.wDebitDate = pBookingResult.wDebitDt;
                if (!string.IsNullOrEmpty(pBookingResult.wExpDateTime))
                    UCDebitDateVM.wExpenseDateTime = string.IsNullOrEmpty(pBookingResult.wExpDateTime) ? pBookingResult.wExpDt : Convert.ToDateTime(pBookingResult.wExpDateTime);
                UCDebitDateVM.Status = BookingTourResultData.wBookingStatus;
                UCDebitDateVM.wCancelDate = pBookingResult.wCancelDt;
                UCDebitDateVM.wCancelDebitDate = pBookingResult.wCancelDebitDt;
                UCDebitDateVM.wCancelReason = pBookingResult.wCancelReasonCd;
                UCDebitDateVM.wOtherReason = pBookingResult.wOtherReason;
                SelectedGiftReasonCd = pBookingResult.wGiftReasonCd;

                //Assign Travel Package Id
                UcTravelPackageVM.IsUseTravelPackage = pBookingResult.wUseTravelPkg == 'Y';
                UcTravelPackageVM.wTravePkgRid = pBookingResult.wTravePkgRid.ToString();
                UcTravelPackageVM.wEventCodeRid = pBookingResult.wEventCodeRid;
                if (UcTravelPackageVM.EventCodeLst?.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0)
                    UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.FirstOrDefault(item => item.Key == UcTravelPackageVM.wEventCodeRid.ToString());

                KeepOldBookingObj();
            }
        }

        private async Task SetBookingDetail(SetBookingResult pBookingResult) {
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
                pBookingResult.wCoordinator,
                pBookingResult.wIsUser,
                pBookingResult.wUser,
                pBookingResult.wAsstBookerEmail,
                pBookingResult.wDeptFollwedCd,
                pBookingResult.wStaffFollwedRid,
                pBookingResult.wStaffTelephone,
                pBookingResult.wOwnerAuthTelephone);

            UCDebitDateVM.wDebitDate = pBookingResult.wDebitDt;
            UCDebitDateVM.wExpenseDateTime = pBookingResult.wExpDt;
            KeepOldBookingObj();
        }

        private void SetBookingTourDetail() {
            if (!string.IsNullOrEmpty(BookingTourResultData.wRegion) && RegionLst?.Count > 0)
                SelectedRegion = RegionLst.FirstOrDefault(item => item.Key == BookingTourResultData.wRegion);

            if (!string.IsNullOrEmpty(BookingTourResultData.wTravelAgencyRid.ToString()) && SupplierLst?.Count > 0)
                SelectedSupplier = SupplierLst.FirstOrDefault(item => item.Key == BookingTourResultData.wTravelAgencyRid.ToString());

            UcStartDateVM.wDate = BookingTourResultData.wStartDt;
            UcStartDateVM.wTime = BookingTourResultData.wStartDt;
            UcEndDateVM.wDate = BookingTourResultData.wEndtDt;
            UcEndDateVM.wTime = BookingTourResultData.wEndtDt;
            PaymentMethod = BookingTourResultData.wPaymentMethod;
            TotalAmount = BookingTourResultData.wTotalAmt;

            if (!(string.IsNullOrWhiteSpace(BookingTourResultData.wReceiptNo)))
                ReceiptNo = BookingTourResultData.wReceiptNo;

            UCDebitDateVM.UcUpdatedbyVM.wUpdByCName = BookingTourResultData.wUpdByCName;
            UCDebitDateVM.UcUpdatedbyVM.wUpdDt = BookingTourResultData.wUpdDt;
            UCDebitDateVM.UcUpdatedbyVM.wCreateDate = BookingTourResultData.wCrtDt;
            UCDebitDateVM.UcUpdatedbyVM.wCreatedByCName = BookingTourResultData.wCreatedByCName;
            UCDebitDateVM.UcUpdatedbyVM.IsShow = true;

            KeepOldValues();
        }

        private void SetBookingTourGuideDetails(GetBookingTourDetailsByPackageIdResult pBookingTour) {
            if (pBookingTour != null) {
                if (!string.IsNullOrEmpty(BookingTourResultData.wRegion) && RegionLst?.Count > 0)
                    SelectedRegion = RegionLst.FirstOrDefault(item => item.Key == BookingTourResultData.wRegion);

                if (!string.IsNullOrEmpty(BookingTourResultData.wTravelAgencyRid.ToString()) && SupplierLst?.Count > 0)
                    SelectedSupplier = SupplierLst.FirstOrDefault(item => item.Key == BookingTourResultData.wTravelAgencyRid.ToString());

                UcStartDateVM.wDate = pBookingTour.wStartDt;
                UcStartDateVM.wTime = pBookingTour.wStartDt;
                UcEndDateVM.wDate = pBookingTour.wEndtDt;
                UcEndDateVM.wTime = pBookingTour.wEndtDt;
                PaymentMethod = pBookingTour.wPaymentMethod;
                StatusName = pBookingTour.wBookingTourStatusTitle;
                TotalAmount = pBookingTour.wTotalAmt;
                if (!string.IsNullOrWhiteSpace(pBookingTour.wReceiptNo)) {
                    ReceiptNo = pBookingTour.wReceiptNo;
                }

                UCDebitDateVM.UcUpdatedbyVM.wUpdByCName = pBookingTour.wUpdByCName;
                UCDebitDateVM.UcUpdatedbyVM.wUpdDt = pBookingTour.wUpdDt;
                UCDebitDateVM.UcUpdatedbyVM.wCreateDate = pBookingTour.wCrtDt;
                UCDebitDateVM.UcUpdatedbyVM.wCreatedByCName = pBookingTour.wCreatedByCName;
                UCDebitDateVM.UcUpdatedbyVM.IsShow = true;
            }
        }

        private void LockUnLockFields(string status) {
            /* ----- Grid Visibility Common Code Started ----- */
            UpdateGridVisibilityHandler(status);
            UcAdditionalExpensesLstVM.IsVisibleAddAdditionalExpBtn = AdditionalExpGridStatusHandler.AddVisibility;
            UcAdditionalExpensesLstVM.IsVisibleDeleteAdditionalExpBtn = AdditionalExpGridStatusHandler.DeleteVisibility;
            UcAdditionalExpensesLstVM.IsVisibleEditAdditionalExpBtn = AdditionalExpGridStatusHandler.EditVisibility;
            /* ----- Grid Visibility Common Code Ended ----- */

            IsReceiptShow = false;
            IsNotCancelled = true;

            #region Booking Related Expenses Transaction
            UcBookingRelatedExpTranVM.IsVisible = true;
            #endregion Booking Related Expenses Transaction

            if (string.IsNullOrEmpty(status)) {
                IsPaymentInProgress = true;
                IsReceiptShow = true;
                return;
            } else if (status.ToLower().Equals("p")) { // In progress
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

                //Booking Details
                IsEnableBookingDetails = true;
                IsBookingCompleted = true;
                IsEnableCurrency = false;

                //Additioanl Exp Grid
                IsEnableAdditionalExpGrid = true;

                //Voucher Grid
                IsEnableVoucherGrid = true;
            } else if (status.ToLower().Equals("c")) { // Completed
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
                UcTravelPackageVM.IsEnable = true;

                // Booking Date fields
                UCDebitDateVM.IsExpenseDateEnable = false;
                UCDebitDateVM.IsDebitDateEnable = false;

                //Booking Details
                IsEnableBookingDetails = false;
                IsPaymentMethod_DC = false;
                IsEnableCurrency = false;
                IsBookingCompleted = true;

                //Additioanl Exp Grid
                IsEnableAdditionalExpGrid = true;

                //Voucher Grid
                IsEnableVoucherGrid = false;

                //Debit Date Control
                UCDebitDateVM.IsCancelVisible = false;
            } else if (status.ToLower().Equals("cl") || status.ToLower().Equals("rf")) { // Cancelled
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

                // Booking Date fields
                UCDebitDateVM.IsExpenseDateEnable = false;
                UCDebitDateVM.IsDebitDateEnable = false;
                if (status.ToLower().Equals("cl")) {
                    UCDebitDateVM.IsCancelReasonEnable = true;
                }

                //Debit Date Control
                UCDebitDateVM.IsCancelVisible = true;
                if (status.ToLower().Equals("rf")) {
                    UCDebitDateVM.IsCancelDebitVisible = true;
                }

                //Booking Details
                IsEnableBookingDetails = false;
                IsPaymentMethod_DC = false;
                IsEnableCurrency = false;
                IsBookingCompleted = false;

                //Additioanl Exp Grid
                IsEnableAdditionalExpGrid = false;

                //Voucher Grid
                IsEnableVoucherGrid = false;
            } else if (status.ToLower().Equals("uq")) { // unqualified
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

                // Booking Date fields
                UCDebitDateVM.IsExpenseDateEnable = false;
                UCDebitDateVM.IsDebitDateEnable = false;

                //Debit Date Control
                UCDebitDateVM.IsCancelVisible = false;

                //Booking Details
                IsEnableBookingDetails = false;
                IsPaymentMethod_DC = false;
                IsEnableCurrency = false;
                IsBookingCompleted = false;

                //Additioanl Exp Grid
                IsEnableAdditionalExpGrid = false;

                //Voucher Grid
                IsEnableVoucherGrid = false;
            } else if (status.ToLower().Equals("dl")) {//delete
                IsucControlEnable = false;
                IsBookingDetailsEnable = false;
                IsCashTransferEnable = false;
                IsClientDetailsEnable = false;
                IsVoucherAndAdditionalEnable = false;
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

                //Booking Details
                IsEnableBookingDetails = true;
                IsEnableCurrency = true;
                IsBookingCompleted = true;

                //Additioanl Exp Grid
                IsEnableAdditionalExpGrid = false;

                //Voucher Grid
                IsEnableVoucherGrid = false;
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

            var _rp = await Task.Factory.StartNew(() => __repository.ActionBookingAdditionalExpenses(_rt, result.wBookingRefRid, ActionType.DELETE));
            if (!_rp.msg.Equals("OK")) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Additional Expenses Booking", ParamIn.bActionType.ToString(), _rp.msg));
            }

            LoadAdditionalExpenseDataCallback(await Task.Factory.StartNew(() => LoadAdditionalExpenseData(BookingTourResultData.wBookingRid)));

            SetAdditionalFee();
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
            IsDirty = true;
        }

        private void OnDeleteVoucherData(SeteVoucherResult pRecord) {
            if (VoucherLstData != null && pRecord != null) {
                VoucherLstData.Remove(pRecord);
                pRecord.wStatus = "T";
                RemoveVoucherLstData.Add(pRecord);
                IsDirty = true;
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
            var addExpLst = new List<AdditionalExpensesResult>();

            if (UcAdditionalExpensesLstVM?.AdditionalExpensesList?.Count > 0) {
                foreach (var result in UcAdditionalExpensesLstVM.AdditionalExpensesList) {
                    var addExp = new AdditionalExpensesResult();
                    addExp.SetAdditionalExpenses = new SetAdditionalExpensesResult();

                    addExp.SetAdditionalExpenses.RowID = result.RowID;
                    addExp.SetAdditionalExpenses.PaymentMethodName = result.PaymentMethodName;
                    addExp.SetAdditionalExpenses.wBookingRid = result.wBookingId;
                    addExp.SetAdditionalExpenses.wBookingRefRid = result.wBookingRefRid;
                    addExp.SetAdditionalExpenses.wCost = result.wCost;
                    addExp.SetAdditionalExpenses.wCrtBy = result.wCrtBy;
                    addExp.SetAdditionalExpenses.wCrtDt = result.wCrtDt;
                    addExp.SetAdditionalExpenses.wCurrcode = result.wCurrcode;
                    addExp.SetAdditionalExpenses.wExpAmt = result.wExpAmt;
                    addExp.SetAdditionalExpenses.wExpenseSubtype = result.wExpenseSubtype;
                    addExp.SetAdditionalExpenses.wExpenseSubtypeName = result.wExpenseSubtypeName;
                    addExp.SetAdditionalExpenses.wExpenseType = result.wExpenseType;
                    addExp.SetAdditionalExpenses.wExpenseTypeName = result.wExpenseTypeName;
                    addExp.SetAdditionalExpenses.wIsUseBlackCard = result.wIsUseBlackCard == 'Y' ? 'Y' : 'N';
                    addExp.SetAdditionalExpenses.wOrderNo = result.wOrderNo;
                    addExp.SetAdditionalExpenses.wPaymentMethod = result.wPaymentMethod;
                    addExp.SetAdditionalExpenses.wReceiptNo = result.wReceiptNo;
                    addExp.SetAdditionalExpenses.wRemark = result.wRemarks;
                    addExp.SetAdditionalExpenses.wSeqNo = result.wSeqNo;
                    addExp.SetAdditionalExpenses.wBookingStatus = result.wBookingStatus;
                    addExp.SetAdditionalExpenses.wStatusName = result.wStatusName;
                    addExp.SetAdditionalExpenses.wTotalAmt = result.wTotalAmt;
                    addExp.SetAdditionalExpenses.wUpdBy = pUpdBy;
                    addExp.SetAdditionalExpenses.wUpdDt = RollsMary.Share.Utils.Now;
                    addExp.SetAdditionalExpenses.wSpaRid = result.wSpaRid;
                    addExp.SetAdditionalExpenses.wRestaurantRid = result.wRestaurantRid;
                    addExp.SetAdditionalExpenses.wTravelAgencyRid = result.wTravelAgencyRid;
                    if (result.pAdditionalExpensesServiceCounter != null) {
                        addExp.wSetBookingResult = SetBookingDetailsFromAdditionalExpensesServiceCounter(result.pAdditionalExpensesServiceCounter);

                        if (addExp.wSetBookingResult.RowID == 0) {
                            if (result.wBookingRefRid == 0) {
                                addExp.wSetBookingResult.RowID = result.RowID;
                            } else {
                                addExp.wSetBookingResult.RowID = result.wBookingRefRid;
                            }
                        }
                        // Set cancel reson and date
                        if (result.wBookingStatus == "CL" || result.wBookingStatus == "RF") {
                            addExp.wSetBookingResult.wCancelDt = result.wCancelDt;
                            addExp.wSetBookingResult.wCancelReasonCd = result.wCancelReason;
                            addExp.wSetBookingResult.wOtherReason = (result.wOtherReason == null ? string.Empty : result.wOtherReason);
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
                            objVoucher.wLineGrp = item.wLineGrp;//CurrentLineGrp;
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
                    addExp.wSeteVoucherList = setVoucherList.ToArray();
                    addExpLst.Add(addExp);
                }
            }
            return addExpLst.ToArray();
        }

        private void SetAdditionalFee() {
            if (BookingTourResultData != null) {
                BookingTourResultData.wAdditionalExp = 0;
                if (UcAdditionalExpensesLstVM.AdditionalExpensesList != null && UcAdditionalExpensesLstVM.AdditionalExpensesList.Count > 0) {
                    var _additionalExpensesLst = UcAdditionalExpensesLstVM.AdditionalExpensesList.Where(a => a.wBookingStatus.ToUpper().Equals("C") || a.wBookingStatus.ToUpper().Equals("P"));
                    if (_additionalExpensesLst != null) {
                        BookingTourResultData.wAdditionalExp = _additionalExpensesLst.Sum(a => a.wTotalAmt);
                    }
                }
            }
        }

        private void SetBookingDetailObject() {
            long _rowId = BookingResultData.RowID;
            string _refno = BookingResultData.wRefNo;
            Int64 _travelPackageId = BookingResultData.wTravePkgRid;
            BookingResultData = new GetBookingResult();
            BookingResultData.RowID = _rowId;
            BookingResultData.wRefNo = _refno;
            BookingResultData.wTravePkgRid = _travelPackageId;
            BookingResultData.wGUID = Guid.NewGuid();
            BookingResultData.wBookingType = "TOUR";// booking type is TOUR need to modified with enum or mLookup table

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitStrCounter))
                BookingResultData.wDebitCounterRid = Convert.ToInt64(UcStrCounterAndAccountVM.wDebitStrCounter);

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wReqStrCounter))
                BookingResultData.wReqCounterRid = Convert.ToInt64(UcStrCounterAndAccountVM.wReqStrCounter);

            BookingResultData.wReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested;

            BookingResultData.wDebitAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount;
            BookingResultData.wApprovalAgentCodeIn = UcStrCounterAndAccountVM.wOwnerCode; // need to change Acount Owner/Authorizier - query how to get

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wClientRequested))
                BookingResultData.wReqCustomerRid = Convert.ToInt64(UcStrCounterAndAccountVM.wClientRequested);

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitClientAccount))
                BookingResultData.wDebitCustomerRid = Convert.ToInt64(UcStrCounterAndAccountVM.wDebitClientAccount);

            BookingResultData.wReqDepartment = UcStrCounterAndAccountVM.wDepartmentRequested;

            //if (UcStrCounterAndAccountVM.IsEnable) {
            //    if ((!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wStaffRequested)) && UcStrCounterAndAccountVM.StaffReqLst != null && UcStrCounterAndAccountVM.StaffReqLst.Count > 0) {
            //        string staffSelected = UcStrCounterAndAccountVM.cmbStaffReqText;
            //        var staff = UcStrCounterAndAccountVM.StaffReqLst.FirstOrDefault(obj => obj.wCName == staffSelected);
            //        if (staff != null)
            //            BookingResultData.wReqUserRid = Convert.ToInt64(staff.RowID);
            //    }
            //} else {
            //    BookingResultData.wReqUserRid = Convert.ToInt64(UcStrCounterAndAccountVM.wStaffRequested);
            //}

            BookingResultData.wReqUserRid = UcStrCounterAndAccountVM.wStaffRequested == "" ? 0 : Convert.ToInt64(UcStrCounterAndAccountVM.wStaffRequested);
            BookingResultData.wAsstBooker = UcStrCounterAndAccountVM.ComboText;
            BookingResultData.wAssBookerTel = UcStrCounterAndAccountVM.wAssistantBookerPhn;
            //BookingResultData.wEventCodeRid = UcStrCounterAndAccountVM.wEventCodeRid;

            BookingResultData.wDeptFollwedCd = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDeptFollwedCd) ? string.Empty : UcStrCounterAndAccountVM.wDeptFollwedCd;
            BookingResultData.wStaffTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wStaffTelephone) ? string.Empty : UcStrCounterAndAccountVM.wStaffTelephone;
            BookingResultData.wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? UcStrCounterAndAccountVM.wStaffFollwedRid : -1;
            BookingResultData.wAsstBookerEmail = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wAsstBookerEmail) ? string.Empty : UcStrCounterAndAccountVM.wAsstBookerEmail;
            BookingResultData.wOwnerAuthTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wOwnerAuthTelephone) ? string.Empty : UcStrCounterAndAccountVM.wOwnerAuthTelephone;
            BookingResultData.wOtherReason = string.Empty;
            BookingResultData.wDepositAmt = UcStrCounterAndAccountVM.wDepositAmt;
            BookingResultData.wDepositDebitDt = (DateTime)UcStrCounterAndAccountVM.wDepositDebitDate;
            BookingResultData.wCoordinator = UcStrCounterAndAccountVM.wCoordinator;
            BookingResultData.wIsUser = UcStrCounterAndAccountVM.IsUser ? 'Y' : 'N';
            BookingResultData.wUser = UcStrCounterAndAccountVM.wUser;

            if (UCDebitDateVM.IsEnable) {
                BookingResultData.wDebitDt = (DateTime)UCDebitDateVM.wDebitDate;
                BookingResultData.wExpDt = (DateTime)UCDebitDateVM.wExpenseDateTime;

                if ((BookingTourResultData.wBookingStatus == "CL" || BookingTourResultData.wBookingStatus == "RF")) {
                    BookingResultData.wCancelDt = (DateTime)UCDebitDateVM.wCancelDate;
                    BookingResultData.wCancelReasonCd = UCDebitDateVM.wCancelReason;
                    BookingResultData.wCancelBy = LoginInfo.wUserRid;
                    BookingResultData.wOtherReason = UCDebitDateVM.wOtherReason == null ? string.Empty : UCDebitDateVM.wOtherReason;

                    if (BookingTourResultData.wBookingStatus == "RF") {
                        BookingResultData.wCancelDebitDt = (DateTime)UCDebitDateVM.wCancelDebitDate;
                    }
                }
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



        private void ShowAddionalExpInProgressMsg(bool pDisplayMsg = false) {
            if (UcAdditionalExpensesLstVM != null && UcAdditionalExpensesLstVM.AdditionalExpensesList != null && UcAdditionalExpensesLstVM.AdditionalExpensesList.Count > 0) {
                List<AdditionalExpensesDetails> _additionalExpensesList = UcAdditionalExpensesLstVM.AdditionalExpensesList.ToList().FindAll(x => x.wBookingStatus == "P");
                if (_additionalExpensesList != null && _additionalExpensesList.Count > 0) {
                    if (TourGuideStatus == "C" && pDisplayMsg)
                        ShowMessage(DialogType.Information, string.Format(Lang.Msg_AdditionalExpensesInInProgress, _additionalExpensesList.Count));
                    else
                        AddionalExpInProgressMsg = string.Format(Lang.Msg_AdditionalExpensesInInProgress, _additionalExpensesList.Count);
                } else
                    AddionalExpInProgressMsg = string.Empty;
            } else
                AddionalExpInProgressMsg = string.Empty;
        }
        #endregion PRIVATE FUNCTIONS

        #region PUBLIC FUNCTIONS
        public void SetDefualtValue(ActionBookingTourRt rt) {
            string tempStatus = rt.pBookingTourResult?.wBookingStatus ?? "P";
            if (tempStatus == "P" || tempStatus == "RF" || tempStatus == "CL" || tempStatus == "UQ") {
                rt.pBookingResult.wReqDepartment = (rt.pBookingResult.wReqDepartment = rt.pBookingResult.wReqDepartment ?? "") == "" ? "0" : rt.pBookingResult.wReqDepartment;
                rt.pBookingTourResult.wPaymentMethod = (rt.pBookingTourResult.wPaymentMethod = rt.pBookingTourResult.wPaymentMethod ?? "DA") == "" ? "DA" : rt.pBookingTourResult.wPaymentMethod;
                rt.pBookingTourResult.wOrderNo = string.IsNullOrEmpty(rt.pBookingTourResult.wOrderNo.Trim()) ? "0" : rt.pBookingTourResult.wOrderNo;
                rt.pBookingTourResult.wTravelAgencyRid = rt.pBookingTourResult.wTravelAgencyRid <= 0 ? 1 : rt.pBookingTourResult.wTravelAgencyRid;
                rt.pBookingTourResult.wRegion = (rt.pBookingTourResult.wRegion = rt.pBookingTourResult.wRegion ?? "MFM") == "" ? "MEM" : rt.pBookingTourResult.wRegion;
                rt.pBookingTourResult.wCurrCode = (rt.pBookingTourResult.wCurrCode = rt.pBookingTourResult.wCurrCode ?? "HKD") == "" ? "HKD" : rt.pBookingTourResult.wCurrCode;
            }
        }
        #endregion PUBLIC FUNCTIONS
    }
}