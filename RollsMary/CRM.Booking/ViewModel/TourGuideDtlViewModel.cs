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
using CRM.Share.ViewModel.UserControls;
using GalaSoft.MvvmLight.Command;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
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

            if (__ucAdditionalExpensesLstVM != null) {
                __ucAdditionalExpensesLstVM.Cleanup();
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

            if (__ucBookingRelatedExpTranLstVM != null) {
                __ucBookingRelatedExpTranLstVM.PropertyChanged -= UcBookingRelatedExpTranLstVM_PropertyChanged;
                __ucBookingRelatedExpTranLstVM.Cleanup();
                __ucBookingRelatedExpTranLstVM = null;
            }

            if (__ucDocumentLstVM != null) {
                __ucDocumentLstVM.PropertyChanged -= UcDocumentLstViewModel_PropertyChanged;
            }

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
        private string __oldBookingStatus = "P"; // 订单Get到数据后，Save后的状态，Save时此值需要回传，除了LoadBookingTourDataCallback，其他地方禁止设置此值 

        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __originalBookingStatus = string.Empty;

        private IBookingRepository __repository;

        private decimal? __oldDepositAmt;
        private GetBookingResult __oldBookingResult;
        private GetBookingTourGuideByBookingRidResult __oldBookingTourResult;
        private ObservableCollection<SeteVoucherResult> __oldVoucherLst;

        private List<SetPassengerTravelDocResult> __setPassengerTravelDocLst;

        private ReadOnlyCollection<GetProgramAgentLstResult> __programAgentLst;
        #endregion

        #region PROPERTY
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

        private UcDebitDateViewModel __ucDebitDateVM;
        public UcDebitDateViewModel UcDebitDateVM {
            get {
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
                    __ucAdditionalExpensesLstVM = new UcAdditionalExpensesLstViewModel();
                    __ucAdditionalExpensesLstVM.PropertyChanged += UcAdditionalExpensesLstVM_PropertyChanged;
                    __ucAdditionalExpensesLstVM.wOtherExpText = Lang.wAddExp;
                    __ucAdditionalExpensesLstVM.AddAdditonalExpensesCmd = new RelayCommand(AddAdditonalExpense);
                    __ucAdditionalExpensesLstVM.EditAdditionalExpCmd = new RelayCommand<object>(EditAdditonalExpense);
                    __ucAdditionalExpensesLstVM.DeleteAdditionalExpCmd = new RelayCommand<object>(DeleteAdditonalExpense);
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
                    __ucCashTransferVM = new UcCashTransferViewModel();
                    __ucCashTransferVM.PropertyChanged += UcCashTransferVM_PropertyChanged;
                    __ucCashTransferVM.AddCashTransferCmd = new RelayCommand(AddCashTransfer);
                    __ucCashTransferVM.EditCashTransferCmd = new RelayCommand<object>(EditCashTransfer);
                }

                return __ucCashTransferVM;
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

        private GetBookingResult __bookingResult;
        public GetBookingResult BookingResult {
            get { return __bookingResult ?? (__bookingResult = new GetBookingResult()); }
            set { Set(() => BookingResult, ref __bookingResult, value); }
        }

        private GetBookingTourGuideByBookingRidResult __bookingTourResult;
        public GetBookingTourGuideByBookingRidResult BookingTourResult {
            get { return __bookingTourResult ?? (__bookingTourResult = new GetBookingTourGuideByBookingRidResult { wBookingStatus = "P" }); }
            set { Set(() => BookingTourResult, ref __bookingTourResult, value); }
        }

        private GetDocumentByRefTable_ShareRt __getDocumentByRefTableRt;
        public GetDocumentByRefTable_ShareRt GetDocumentByRefTableRt {
            get { return __getDocumentByRefTableRt ?? (__getDocumentByRefTableRt = UcDocumentLstVM.GetDocumentByRefTableRt); }
        }

        private GetTaskSheetLst_Base_ShareRt __taskSheetLstRt;
        public GetTaskSheetLst_Base_ShareRt TaskSheetLstRt {
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstVM.TaskSheetLstRt); }
        }

        private ObservableCollection<GetPassengerByBookingRidResult> __passengerLst;
        public ObservableCollection<GetPassengerByBookingRidResult> PassengerLst {
            get { return __passengerLst ?? (__passengerLst = new ObservableCollection<GetPassengerByBookingRidResult>()); }
            set { Set(() => PassengerLst, ref __passengerLst, value); }
        }

        private ObservableCollection<SeteVoucherResult> __voucherLst;
        public ObservableCollection<SeteVoucherResult> VoucherLst {
            get { return __voucherLst ?? (__voucherLst = new ObservableCollection<SeteVoucherResult>()); }
            set { Set(() => VoucherLst, ref __voucherLst, value); }
        }

        private bool __isBookingCompleted = true;
        public bool IsBookingCompleted {
            get { return __isBookingCompleted; }
            set { Set(() => IsBookingCompleted, ref __isBookingCompleted, value); }
        }

        private bool __isBookingEnable = true;
        public bool IsBookingEnable {
            get { return __isBookingEnable; }
            set { Set(() => IsBookingEnable, ref __isBookingEnable, value); }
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

        private bool __isCounterViewEnable = true;
        public bool IsCounterViewEnable {
            get { return __isCounterViewEnable; }
            set { Set(() => IsCounterViewEnable, ref __isCounterViewEnable, value); }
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
                SetExpAmt();
            }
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

        private ObservableCollection<Option> __programLst;
        public ObservableCollection<Option> ProgramLst {
            get { return __programLst; }
            set { Set(() => ProgramLst, ref __programLst, value); }
        }

        private Option __selectedRegion;
        public Option SelectedRegion {
            get { return __selectedRegion; }
            set {
                Set(() => SelectedRegion, ref __selectedRegion, value);
                BookingTourResult.wRegion = (value?.Key).IsNull(string.Empty);
            }
        }

        private string __regionName;
        public string RegionName {
            get { return __regionName; }
            set { Set(() => RegionName, ref __regionName, value); }
        }

        private Option __selectedSupplier;
        public Option SelectedSupplier {
            get { return __selectedSupplier; }
            set {
                Set(() => SelectedSupplier, ref __selectedSupplier, value);
                BookingTourResult.wTravelAgencyRid = (value?.Key).TryParse<long>();
            }
        }

        private string __supplierName;
        public string SupplierName {
            get { return __supplierName; }
            set { Set(() => SupplierName, ref __supplierName, value); }
        }

        private string __addionalExpInProgressMsg;
        public string AddionalExpInProgressMsg {
            get { return __addionalExpInProgressMsg; }
            set { Set(() => AddionalExpInProgressMsg, ref __addionalExpInProgressMsg, value); }
        }

        private string __paymentMethod;
        public string PaymentMethod {
            get { return __paymentMethod; }
            set {
                var _oldValue = __paymentMethod;
                Set(() => PaymentMethod, ref __paymentMethod, value);
                SetExpAmt();

                if (PaymentMethod == "GC" || PaymentMethod == "GC0") {
                    IsVisPaymentMethod_GC = Visibility.Visible;
                    IsVisPaymentMethod_DC = Visibility.Collapsed;
                } else if (PaymentMethod == "DA" || PaymentMethod == "DC") {
                    IsVisPaymentMethod_DC = Visibility.Visible;
                    IsVisPaymentMethod_GC = Visibility.Collapsed;
                } else {
                    IsVisPaymentMethod_GC = Visibility.Collapsed;
                    IsVisPaymentMethod_DC = Visibility.Collapsed;

                    if (!this.IsInitState)
                        SelectedGiftReasonCd = string.Empty;
                }

                if (_oldValue == "PR" && value != "PR" && !this.IsInitState) {
                    this.SelectedProgram = null;
                    UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode = UcStrCounterAndAccountVM.UcAgentVM.AgentData?.wAgentCode_Old;
                    UcStrCounterAndAccountVM.UcAgentVM1.wAgentCodeIn = null;
                }

                if (_oldValue != "PR" && value == "PR" && !this.IsInitState) {
                    this.SetProgramPaymentMethodValue();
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

        private Option __selectedProgram;
        public Option SelectedProgram {
            get { return __selectedProgram; }
            set {
                Set(() => SelectedProgram, ref __selectedProgram, value);
                BookingResult.wProgramCentreRid = (value?.Key).TryParse<long>();

                if (!this.IsInitState) {
                    this.IsPaymentMethod_DC = BookingResult.wProgramCentreRid <= 0; // 是否可以選擇付款方式（如果選擇了Program ID，禁止揀選其他付款方式）
                    this.UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = this.PaymentMethod != "PR"; //BookingResult.wProgramCentreRid <= 0; // 是否可以修改扣數戶口（如果選擇了Program ID，禁止修改其他扣數戶口，只能用公司戶口）

                    if (BookingResult.wProgramCentreRid > 0 && UcStrCounterAndAccountVM.UcAgentVM1.AgentData?.wAgentCode_Old != this.PRDebitAgentCode) {
                        UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode = this.PRDebitAgentCode;
                        UcStrCounterAndAccountVM.UcAgentVM1.wAgentCodeIn = null;
                    }
                }
            }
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
        #endregion

        #region ICOMMAND
        #region 客人
        private ICommand __addPassengerCommand;
        public ICommand AddPassengerCommand {
            get { return __addPassengerCommand ?? (__addPassengerCommand = new RelayCommand(AddPassenger)); }
        }

        private ICommand __editPassengerCommand;
        public ICommand EditPassengerCommand {
            get { return __editPassengerCommand ?? (__editPassengerCommand = new RelayCommand<object>(EditPassenger)); }
        }

        private ICommand __deletePassengerCommand;
        public ICommand DeletePassengerCommand {
            get { return __deletePassengerCommand ?? (__deletePassengerCommand = new RelayCommand<object>(DeletePassenger)); }
        }
        #endregion

        #region 消費券
        private ICommand __addVoucherCommand;
        public ICommand AddVoucherCommand {
            get { return __addVoucherCommand ?? (__addVoucherCommand = new RelayCommand(AddVoucher)); }
        }

        private ICommand __removeVoucherCommand;
        public ICommand RemoveVoucherCommand {
            get { return __removeVoucherCommand ?? (__removeVoucherCommand = new RelayCommand<SeteVoucherResult>(RemoveVoucher)); }
        }
        #endregion

        private ICommand __openRelatedCashTransferCommand;
        public ICommand OpenRelatedCashTransferCommand {
            get { return __openRelatedCashTransferCommand ?? (__openRelatedCashTransferCommand = new RelayCommand(OpenRelatedCashTransfer)); }
        }

        private ICommand __copyBookingCommand;
        public ICommand CopyBookingCommand {
            get { return __copyBookingCommand ?? (__copyBookingCommand = new RelayCommand<object>(CopyBooking)); }
        }
        #endregion

        #region CONSTRUCTOR
        public TourGuideDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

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
                    SetDefaultValueForTravelPkg();

                    var _travelPkg = ParamIn.bData as ActionBookingTravelPkgRt;
                    if (_travelPkg != null) {
                        UcTravelPackageVM.wTravePkgRid = _travelPkg.pBookingTravelPkgResult.RowID.ToString();
                        BookingResult.wTravePkgRid = _travelPkg.pBookingTravelPkgResult.RowID;
                        await UpdateBookingDetailByTravelPkg(_travelPkg);

                        PaymentMethod = "TP";
                        BookingTourResult.wCurrCode = "HKD";
                        BookingTourResult.wBookingStatus = "P";
                        BookingTourResult.wStartDt = DateTime.Today;
                        BookingTourResult.wEndtDt = DateTime.Today.AddDays(1);
                    }
                }
            } else {
                UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
                UcStrCounterAndAccountVM.IsUpdate = false;
                UcStrCounterAndAccountVM.LoadData(false);
                UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

                if (ParamIn.bActionType == ActionType.INSERT) {
                    UcStrCounterAndAccountVM.IsEnable = true;
                    UcDebitDateVM.IsEnable = true;

                    PaymentMethod = "DA";
                    BookingTourResult.wCurrCode = "HKD";
                    UcDebitDateVM.wExpenseDateTime = DateTime.Now;
                    BookingTourResult.wStartDt = DateTime.Now;
                    BookingTourResult.wEndtDt = DateTime.Now;
                    UcStrCounterAndAccountVM.IsUser = true;
                } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    //如果該條record是昨天createb，按金 = 0 ,訂單 = 處理中，按金日期= 昨天的日期，但今天再開的時候，就要自動update至今天的日期
                    if (BookingResult.wDepositAmt == 0 && BookingTourResult.wBookingStatus == "P") {
                        BookingResult.wDepositDebitDt = DateTime.Now.Date;
                    }

                    await UpdateBookingData();
                    this.UpdateBookingTourData();

                    UcCashTransferVM.BookingRid = BookingTourResult.wBookingRid;
                    await UcCashTransferVM.LoadData();

                    GetDocumentByRefTableRt.pRefRID = BookingTourResult.wBookingRid;
                    GetDocumentByRefTableRt.pRefTable = "eBooking";

                    UcBookingRelatedExpTranVM.BookingRid = BookingTourResult.wBookingRid;
                    UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                    UcBookingRelatedExpTranVM.Status = 'A';
                    UcBookingRelatedExpTranVM.LoadData();

                    IsVisAddMode = Visibility.Visible;
                    TaskSheetLstRt.pRelatedRid = BookingTourResult.wBookingRid;
                    TaskSheetLstRt.pRelatedType = "eBooking";


                } else if (ParamIn.bActionType.Equals(ActionType.COPY)) {
                    var actionBooking = ParamIn.bData as ActionBookingTourRt;

                    var _bookingResult = new GetBookingResult();
                    var _bookingTourResult = new GetBookingTourGuideByBookingRidResult();
                    RollsMary.Share.Utils.CopyClassProperties(actionBooking.pBookingResult, ref _bookingResult);
                    RollsMary.Share.Utils.CopyClassProperties(actionBooking.pBookingTourResult, ref _bookingTourResult);
                    BookingResult = _bookingResult;
                    BookingTourResult = _bookingTourResult;

                    await UpdateBookingData();
                    this.UpdateBookingTourData();

                    UcStrCounterAndAccountVM.IsEnable = true;
                    UcDebitDateVM.IsEnable = true;
                    UcDebitDateVM.wDebitDate = DateTime.Now.Date;
                    UcDebitDateVM.wExpenseDateTime = DateTime.Now;
                    UcDebitDateVM.UcUpdatedbyVM.IsShow = false;

                    // Copy時不能有狀態，否則確認消費Button就會看得見（必須要保證保存一次之後才能確認）
                    BookingTourResult.wBookingStatus = string.Empty;

                    ParamIn.bActionType = ActionType.INSERT;
                }
            }

            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete && new[] { "P", "A", "I" }.Contains(BookingTourResult.wBookingStatus));

            if (ParamIn != null) {
                this.PageActionType = ParamIn.bActionType;
                UcStrCounterAndAccountVM.PageActionType = this.PageActionType;
            }

            if (PaymentMethod == "DC" && UcCashTransferVM?.CashTransferLst_UserControlData?.Count > 0) {
                IsPaymentMethod_DC = false;
            }
            // 使用戶口Program Setting
            if (BookingTourResult.wPaymentMethod == "PR") {
                await this.LoadProgramLst(BookingResult.wReqAgentCodeIn);
            }

            if (BookingResult.wProgramCentreRid > 0) {
                SelectedProgram = ProgramLst?.FirstOrDefault(item => item.Key == BookingResult.wProgramCentreRid.ToString());
            }

            if (BookingTourResult.wTravelAgencyRid > 0) {
                var _supplierLst = CRM.Share.Global.OptionLst.TravelAgencyList.GetTourGuideTravelAgencyLst(true);
                SelectedSupplier = _supplierLst.FirstOrDefault(item => item.Key == BookingTourResult.wTravelAgencyRid.ToString());
            }

            __originalBookingStatus = BookingTourResult.wBookingStatus;
            __oldDepositAmt = BookingResult.wDepositAmt;

            KeepOldBookingResult();
            KeepOldBookingTourResult();

            base.Preload();

            UcStrCounterAndAccountVM.IsInitState = false;
            UcTravelPackageVM.IsInitState = false;
            this.IsDirty = false;
            this.IsBusy = false;
        }

        protected override void PreCheckUpdateActionBar() {
            if (BookingTourResult != null) {
                /*------- Status Management Comman Code Started ----*/
                TypeOfBooking = BookingType.TOURGUIDE;
                BookingStatus = BookingTourResult.wBookingStatus;
                UpdateActionBarStausButtonHandler();
                /*------- Status Management Comman Code Ended ----*/

                LockUnLockFields(BookingTourResult.wBookingStatus);

                if (BookingTourResult.wBookingStatus?.ToUpper() == "RF")
                    UcDebitDateVM.IsEnableCancelDebitDate = false;
            }

            base.PreCheckUpdateActionBar();
        }

        public override bool Before_SaveCommand() {
            string _bookingStatus = BookingTourResult.wBookingStatus ?? "P";
            if (_bookingStatus == "C" && __originalBookingStatus != "C"
                && __oldDepositAmt > 0
                && Convert.ToDateTime(UcDebitDateVM.wDebitDate).Date != Convert.ToDateTime(UcStrCounterAndAccountVM.wDepositDebitDate).Date) {
                if (MessageBox.Show(Lang.msg_DifferenceDates_IsSave, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                    return false;
                }
            }

            if (!BeforeSaveBookingResult()) {
                return false;
            } else if (!BeforeSaveBookingTourResult()) {
                return false;
            }

            ShowAddionalExpInProgressMsg(true);

            return base.Before_SaveCommand();
        }

        public override async void Run_SaveCommand() {
            if (BookingResult != null && BookingTourResult != null && !this.IsBusy) {
                var hasError = await this.SaveBookingResult(base.UpdateUserRid.GetValueOrDefault(0));
                if (!hasError) {
                    this.PreCheckUpdateActionBar();
                    base.Run_SaveCommand();
                }
            }
        }

        public override void Run_CancelCommand() {
            BookingTourResult.wBookingStatus = "CL";
            UcDebitDateVM.Status = BookingTourResult.wBookingStatus;
            UcDebitDateVM.IsEnable = true;
            UcDebitDateVM.IsDebitDateEnable = false;
            UcDebitDateVM.IsExpenseDateEnable = true;
            UcDebitDateVM.IsCancelVisible = true;
            UcDebitDateVM.wCancelDate = DateTime.Now.Date;
            UcDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
            UcDebitDateVM.IsCancelReasonEnable = true;
            UcDebitDateVM.IsCancelDebitVisible = false;
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
        }

        public override async void Run_UnqualifiedCommand() {
            //取消按金的日期 不可早於 確認該筆按金時的日期
            if (BookingResult.wDepositAmt > 0 &&
                (Convert.ToDateTime(UcDebitDateVM.wDebitDate).Date < BookingResult.wDepositDebitDt.Date)) {
                ShowMessage(DialogType.Caution, Lang.msgCancelDepositError);
                return;
            }

            if (this.BookingResult.RowID > 0) {
                var _result = new GetUnqualifiedResult {
                    wAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount,
                    wBookingRid = this.BookingResult.RowID,
                    wBookingType = "eBooking"
                };
                ModelBase _param = new ModelBase() { bData = _result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.TOURGUIDEDTL };
                CreatePopup(typeof(UnqualifiedDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                if (_param.bRefNo == "UNQUILIFED" && _param.bRowID > 0) {
                    Set_CommandEnable(CommandLst.Ext1Command, false);
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                    Set_CommandEnable(CommandLst.Ext3Command, false);

                    BookingTourResult.wUnqualifiedRid = _param.bRowID;
                    BookingTourResult.wBookingStatus = "UQ";
                    UcDebitDateVM.Status = BookingTourResult.wBookingStatus;
                    UcDebitDateVM.IsDebitDateEnable = false;
                    UcDebitDateVM.IsExpenseDateEnable = true;
                    UcDebitDateVM.IsOtherReasonVisible = false;
                    UcDebitDateVM.IsCancelVisible = false;
                    UcStrCounterAndAccountVM.wDepositAmt = 0;
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;

                    _result = _param.bData as GetUnqualifiedResult;
                    if (_result?.wUpdBy > 0) {
                        // Update this.BookingResult
                        this.SetBookingResult();
                        // Save Result
                        var hasError = await this.SaveBookingResult(_result.wUpdBy);
                        if (!hasError) {
                            this.PreCheckUpdateActionBar();
                            base.Run_SaveCommand();
                        }
                    }
                }
            }
        }

        public override void Run_ConfirmPaymentCommand() {
            string _oldBookingStatus = BookingTourResult.wBookingStatus;
            BookingTourResult.wBookingStatus = "C";

            if (!BeforeSaveBookingResult()) {
                BookingTourResult.wBookingStatus = _oldBookingStatus;
                return;
            } else if (!BeforeSaveBookingTourResult()) {
                BookingTourResult.wBookingStatus = _oldBookingStatus;
                return;
            }

            //取消按金金額
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            UcDebitDateVM.IsOtherReasonVisible = false;
            UcDebitDateVM.IsCancelVisible = false;
        }

        public override void Run_RefundCommand() {
            BookingTourResult.wBookingStatus = "RF";
            UcDebitDateVM.Status = BookingTourResult.wBookingStatus;
            UcDebitDateVM.IsDebitDateEnable = false;
            UcDebitDateVM.IsExpenseDateEnable = true;
            UcDebitDateVM.IsCancelVisible = true;
            UcDebitDateVM.wCancelDate = DateTime.Now.Date;
            UcDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
            UcDebitDateVM.IsCancelReasonEnable = true;
            UcDebitDateVM.IsCancelDebitVisible = true;
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                if (__oldBookingTourResult != null) {
                    if (__oldBookingTourResult.wOrderNo != BookingTourResult.wOrderNo ||
                        __oldBookingTourResult.wLang != BookingTourResult.wLang ||
                        __oldBookingTourResult.wStartDt != BookingTourResult.wStartDt ||
                        __oldBookingTourResult.wPeriod != BookingTourResult.wPeriod ||
                        __oldBookingTourResult.wEndtDt != BookingTourResult.wEndtDt ||
                        __oldBookingTourResult.wCost != BookingTourResult.wCost ||
                        __oldBookingTourResult.wRemark != BookingTourResult.wRemark ||
                        __oldBookingTourResult.wIsUseBlackCard != BookingTourResult.wIsUseBlackCard) {
                        IsDirty = true;
                    }
                }
            }
            if (!IsDirty) IsDirty = IsVoucherChanged();

            return base.Before_CloseCommand();
        }

        public override async void Run_DelCommand() {
            var hasError = await this.DeleteBookingResult();
            if (!hasError) {
                base.Run_DelCommand();
                base.Run_CloseCommand();
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                case "ADDITIONALEXPENSESLST":
                    OnDeleteAdditionalExpense(pParam.bData as AdditionalExpensesDetails);
                    break;

                case "TOURGUIDEDTL":
                    OnDeletePassenger(pParam.bData as GetPassengerByBookingRidResult);
                    break;

                case "VOUCHERLST":
                    OnDeleteVoucher(pParam.bData as SeteVoucherResult);
                    break;
            }
        }

        #region Booking Receipt
        protected override long? BookingRefRid => this.BookingTourResult?.wBookingRid;

        protected override GetBookingReceiptRt GetBookingReceiptRt() {
            return new GetBookingReceiptRt {
                FunctionCd = this.FunctionCd,
                CustomerName = this.UcStrCounterAndAccountVM.wOwnerName,
                CustomerPhone = this.UcStrCounterAndAccountVM.wOwnerAuthTelephone,
                CreateUsrName = this.BookingTourResult.wCreatedByCName,
                ReceitNo = this.BookingTourResult.wRefNo, //發票單號為eBooking.wRefNo
                CurrencyType = this.BookingTourResult.wCurrCode,
                PayMethod = this.PaymentMethodLst.FirstOrDefault(item => item.Key == this.PaymentMethod)?.Title?.Replace($"{this.PaymentMethod} - ", ""),
                Bookings = new BookingRt[] {
                    new BookingRt {
                        BookingRid = this.BookingRefRid,
                        BookingRefNo = this.BookingTourResult.wRefNo,
                        BookingType = Lang.wBookingTour,
                        UnitPrice = this.TotalAmount,
                        Quantity = 1,
                        DebitDate = this.UcDebitDateVM.wDebitDate,
                        Contents = new BookingTourGuideInfo[] {
                            new BookingTourGuideInfo {
                                Region = this.SelectedRegion?.Title.Replace($"{this.SelectedRegion.Key} - ", "") + Lang.wIsTourGuide,
                                DateTime = this.BookingTourResult.wStartDt
                            }
                        }
                    }
                }
            };
        }
        #endregion
        #endregion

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

        private void UcStrCounterAndAccountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcStrCounterAndAccountViewModel" + "_" + e.PropertyName);
        }

        private void UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    TaskSheetLstRt.pRelateAgentCodeIn = UcStrCounterAndAccountVM.UcAgentVM.wAgentCodeIn;

                    // 是否可以揀選Program付款方式
                    var _programAgent = this.__programAgentLst?.FirstOrDefault(ma => ma.wAgentCodeIn == UcStrCounterAndAccountVM.UcAgentVM.wAgentCodeIn);
                    this.PaymentMethodLst.Where(item => item.Key == "PR").Foreach(item => item.IsEnabled = _programAgent != null);

                    // 2020-02-12：不需要Default付款方式為Program，如果付款方式原來如果是PR，使用戶口不支持PR，付款方式Default為DA
                    if (!this.IsInitState && _programAgent == null && this.PaymentMethod == "PR") {
                        this.PaymentMethod = "DA";
                    }
                    break;
            }
        }

        private void UcTaskSheetLstVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcTaskSheetLstViewModel" + "_" + e.PropertyName);
        }

        private void UcTravelPackageVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "IsUseTravelPackage":
                    if (BookingTourResult.wBookingStatus.IsNull("P") == "P" && !UcTravelPackageVM.IsInitState) {
                        if (UcTravelPackageVM.IsUseTravelPackage) {
                            PaymentMethod = "TP";
                            BookingTourResult.wExpenseAmt = 0;
                        } else if (PaymentMethod == "TP") {
                            PaymentMethod = "DA";
                        }
                    }
                    break;
            }
            RaisePropertyChanged("UcTravelPackageViewModel" + "_" + e.PropertyName);
        }
        #endregion

        #region Load DropDown
        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _regionLst = null;
                ObservableCollection<Option> _languageLst = null;
                ObservableCollection<Option> _paymentMethodLst = null;
                ObservableCollection<Option> _giftReasonLst = null;
                ObservableCollection<Option> _travelAgencyLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => this.LoadProgramAgentLst(),
                        () => _regionLst = Utils.GetLookupList("REGION"),
                        () => _languageLst = Utils.GetLookupList("SPEAK_LANG"),
                        () => _paymentMethodLst = Utils.GetLookupList("PAYMENT_TYPE"),
                        () => _giftReasonLst = Utils.GetLookupList(CRMConstant.GiftReason),
                        () => _travelAgencyLst = this.LoadSupplier());
                });

                RegionLst = _regionLst;
                LanguageLst = _languageLst;
                GiftReasonLst = _giftReasonLst;
                SupplierLst = _travelAgencyLst;
                PaymentMethodLst = new ObservableCollection<Option>(_paymentMethodLst.Foreach(item => item.IsEnabled = item.Key != "PR"));
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> LoadSupplier() {
            return CRM.Share.Global.OptionLst.TravelAgencyList.GetTourGuideTravelAgencyLst(false);
        }


        private void LoadProgramAgentLst() {
            var _rt = new GetProgramAgentLstRt { bIp = LoginInfo.wCurrentIp };
            var _rp = this.__repository.GetProgramAgentLst(_rt);
            var _lst = new ObservableCollection<GetProgramAgentLstResult>();
            _lst.AddRange(_rp.wLst);

            this.__programAgentLst = new ReadOnlyCollection<GetProgramAgentLstResult>(_lst);
        }

        private async Task LoadProgramLst(string pAgentCodeIn) {
            var _rt = new GetProgramLstRt { pAgentCodeIn = pAgentCodeIn, bIp = LoginInfo.wCurrentIp };
            var _rp = await Task.Run(() => this.__repository.GetProgramLst(_rt));
            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            _lst.AddRange(_rp?.wLst?.Select(item => new Option { Key = item.RowID.ToString(), KeyID = item.RowID, Title = $"{item.wRefNo} - {item.wName}", IsEnabled = item.wStatus == "A" }).OrderBy(item => item.Title));

            this.ProgramLst = new ObservableCollection<Option>(_lst);
        }
        #endregion

        #region Load Booking
        private async Task<bool> LoadData(long pBookingRid) {
            bool hasError = false;

            if (pBookingRid > 0) {
                try {
                    GetBookingRp _bookingRp = null;
                    GetBookingTourGuideByBookingRidRp _tourRp = null;


                    await Task.Run(() => {
                        Parallel.Invoke(
                            () => _bookingRp = this.LoadBookingData(pBookingRid),
                            () => _tourRp = this.LoadBookingTourData(pBookingRid));
                    });

                    if (!hasError)
                        hasError = this.LoadBookingDataCallback(_bookingRp);

                    if (!hasError)
                        hasError = this.LoadBookingTourDataCallback(_tourRp);

                    // load eBooking、eBookingLeading失敗，不再load其他數據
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
                        BookingResult = _rp.wLst.First(); // eBooking Record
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

        private GetBookingTourGuideByBookingRidRp LoadBookingTourData(long pBookingRid) {
            var _rt = new GetBookingTourGuideByBookingRidRt() {
                pBookingRid = pBookingRid,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetBookingTourGuideByBookingRid(_rt);
        }

        private bool LoadBookingTourDataCallback(GetBookingTourGuideByBookingRidRp _rp) {
            bool hasError = true;
            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        BookingTourResult = _rp.wLst.FirstOrDefault();

                        this.__oldBookingStatus = BookingTourResult.wBookingStatus; // 唯一设置此值的地方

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

        private async Task LoadBookingRelatedData(long pBookingRid) {
            GetVoucherByBookingRidRp _voucherRp = null;
            GetPassengerByBookingRidRp _passengerRp = null;
            GetAdditionalExpenseByBookingRidRp _addExpRp = null;

            await Task.Run(() => {
                Parallel.Invoke(
                    () => _voucherRp = this.LoadVoucherData(pBookingRid),
                    () => _passengerRp = this.LoadPassengerData(pBookingRid),
                    () => _addExpRp = this.LoadAdditionalExpenseData(pBookingRid));
            });

            this.LoadVoucherDataCallback(_voucherRp);
            this.LoadPassengerDataCallback(_passengerRp);
            this.LoadAdditionalExpenseDataCallback(_addExpRp);
        }

        private GetVoucherByBookingRidRp LoadVoucherData(long pBookingRid) {
            var _rt = new GetVoucherByBookingRidRt() {
                pBookingRid = pBookingRid,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetVoucherByBookingRid(_rt);
        }

        private void LoadVoucherDataCallback(GetVoucherByBookingRidRp _rp) {
            VoucherLst = this.ParseVocherLst(_rp?.wLst);
            __oldVoucherLst = this.ParseVocherLst(_rp?.wLst);
        }

        private ObservableCollection<SeteVoucherResult> ParseVocherLst(GetVoucherByBookingRidResult[] list) {
            var _list = new ObservableCollection<SeteVoucherResult>();
            var _lst = list?.Select(item => new SeteVoucherResult {
                RowID = item.RowID,
                wBookingRid = item.wBookingRid,
                wVoucherRid = item.wVoucherRid,
                wVoucherNo = item.wVoucherNo,
                wVoucherType = item.wVoucherType,
                wAmount = item.wAmount,
                wServiceCounterName = item.wServiceCounterName,
                wServiceCounterRid = item.wServiceCounterRid,
                wLineGrp = item.wLineGrp.IsNull(string.Empty),
                wCurrCode = item.wCurrCode,
                wRemark = item.wRemark,
                wTicketType = item.wVoucherType,
                wSeqNo = item.wSeqNo,
                wStatus = item.wStatus,
                wCrtDt = item.wCrtDt,
                wCrtBy = item.wCrtBy,
                wUpdBy = item.wUpdBy,
                wUpdDt = item.wUpdDt
            });

            _list.AddRange(_lst);

            return _list;
        }

        private GetPassengerByBookingRidRp LoadPassengerData(long pBookingRid) {
            var _rt = new GetPassengerByBookingRidRt() {
                pBookingRid = pBookingRid,
                pType = BookingType.TOURGUIDE.ToString(),
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetPassengerByBookingRid(_rt);
        }

        private void LoadPassengerDataCallback(GetPassengerByBookingRidRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                _rp.wLst.Foreach(item => item.wPersonRole = SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType == "PERSON_ROLE" && x.wCode == item.wPersonRole.Trim())?.wTitle);

                PassengerLst = new ObservableCollection<GetPassengerByBookingRidResult>(_rp.wLst);
            } else
                PassengerLst = new ObservableCollection<GetPassengerByBookingRidResult>();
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

        private void LoadAdditionalExpenseDataCallback(GetAdditionalExpenseByBookingRidRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                var addExpLst = new List<AdditionalExpensesDetails>();
                foreach (var item in _rp.wLst) {
                    var addExp = new AdditionalExpensesDetails {
                        RowID = item.RowID,
                        wDebitDate = item.wDebitDate,
                        wDebitServiceCounter = item.wDebitServiceCounter,
                        wDebitAccount = item.wDebitAccount,
                        wDebitClient = item.wDebitClient,
                        PaymentMethodName = item.PaymentMethodName,
                        wExpenseTypeName = item.wExpenseTypeName,
                        wExpenseSubtypeName = item.wExpenseSubtypeName,
                        wTotalAmt = item.wTotalAmt,
                        wOrderNo = item.wOrderNo,
                        wBookingId = item.wBookingRid,
                        wIsUseBlackCard = item.wIsUseBlackCard == 'Y' ? 'Y' : 'N',
                        wCost = item.wCost,
                        wCrtBy = item.wCrtBy,
                        wCrtDt = item.wCrtDt,
                        wCurrcode = item.wCurrcode,
                        wCurrencyName = item.wCurrencyName,
                        wExpAmt = item.wExpAmt,
                        wExpenseSubtype = item.wExpenseSubtype,
                        wExpenseType = item.wExpenseType,
                        wPaymentMethod = item.wPaymentMethod,
                        wReceiptNo = item.wReceiptNo,
                        wBookingStatus = item.wBookingStatus,
                        wStatusName = item.wStatusName,
                        wUpdBy = item.wUpdBy,
                        wUpdDt = item.wUpdDt,
                        wRemarks = item.wRemark,
                        wSeqNo = item.wSeqNo,
                        wCreatedByCName = item.wCreatedByCName,
                        wUpdByCName = item.wUpdByCName,
                        wAgentCode_Display = item.wDebitAccount,
                        wAgentCodeIn = item.wAgentCodeIn,
                        wSpaRid = item.wSpaRid,
                        wRestaurantRid = item.wRestaurantRid,
                        wOtherReason = item.wOtherReason.IsNull(string.Empty),
                        wTravelAgencyRid = item.wTravelAgencyRid,
                        wGiftReasonCd = item.wGiftReasonCd,
                        wRefNo = item.wRefNo,
                        wBookingRefRid = item.wBookingRefRid
                    };

                    if (item.wBookingStatus == "CL" || item.wBookingStatus == "RF") {
                        addExp.wCancelReason = item.wCancelReasonCd;
                        addExp.wCancelDt = item.wCancelDt.GetValueOrDefault(DateTime.MinValue);
                        addExp.wCancelDebitDt = item.wCancelDebitDt.GetValueOrDefault(DateTime.MinValue);
                    }

                    addExpLst.Add(addExp);
                }

                UcAdditionalExpensesLstVM.AdditionalExpensesList = addExpLst;
            }

            bool _oldIsInitState = IsInitState;
            this.IsInitState = true;
            this.UpdateAdditionalFee();
            this.ShowAddionalExpInProgressMsg();
            this.IsInitState = _oldIsInitState;
        }
        #endregion

        #region Save Booking
        private async Task<bool> SaveBookingResult(long pUpdBy) {
            var hasError = true;

            if (!this.IsBusy) {
                try {
                    // 如果沒有經手人，拋出異常
                    if (pUpdBy <= 0)
                        throw new ArgumentException(Lang.global_msgMissActionCode);

                    this.IsBusy = true;

                    var _rt = new ActionBookingTourRt() {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bNonceToken = __nonceGuid,
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };

                    _rt.pBookingResult = this.SetBookingResult(BookingTourResult.wBookingStatus, pUpdBy);
                    _rt.pBookingTourResult = this.SetBookingTourResult(BookingTourResult.wBookingStatus, pUpdBy);
                    _rt.pPassengerLst = this.SetPassengerResult(BookingTourResult.wBookingStatus, pUpdBy);
                    _rt.pPassengerTravelDocLst = this.SetPassengerTravelDocResult(pUpdBy);
                    _rt.pVoucherLst = this.SetVoucherResult(BookingTourResult.wBookingStatus, pUpdBy);
                    //获取扣數櫃台的貨幣
                    _rt.pBookingTourResult.wCurrCode = this.GetDebitCounterCurrrCode(BookingResult.wDebitCounterRid);

                    _rt.pBookingResult.wExpDateTime = _rt.pBookingResult.wExpDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                    _rt.pBookingTourResult.wStartDateTime = _rt.pBookingTourResult.wStartDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                    _rt.pBookingTourResult.wEndtDateTime = _rt.pBookingTourResult.wEndtDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);

                    this.SetDefualtValue(_rt);

                    var _rp = await Task.Run(() => __repository.ActionBookingTour(_rt, ParamIn.bActionType));

                    if (_rp.msg != "OK") {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Tour", ParamIn.bActionType.ToString(), _rp.msg));
                    } else {
                        hasError = false;

                        var pBookingRid = _rp.wBookingRid;

                        if (pBookingRid > 0) {//For Insert case need to update the bookingid values, while updating it is not required
                            IsInitState = true;

                            await this.LoadData(pBookingRid);
                            await UpdateBookingData();
                            UcDebitDateVM.Status = BookingTourResult.wBookingStatus;
                            PaymentMethod = BookingTourResult.wPaymentMethod;

                            IsVisAddMode = Visibility.Visible;
                            TaskSheetLstRt.pRelatedRid = pBookingRid;
                            TaskSheetLstRt.pRelatedType = "eBooking";

                            GetDocumentByRefTableRt.pRefRID = pBookingRid;
                            GetDocumentByRefTableRt.pRefTable = "eBooking";

                            //Booking Related Expenses Transaction
                            UcBookingRelatedExpTranVM.BookingRid = pBookingRid;
                            UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                            UcBookingRelatedExpTranVM.Status = 'A';
                            UcBookingRelatedExpTranVM.LoadData();

                            UcCashTransferVM.BookingRid = pBookingRid;
                            await UcCashTransferVM.LoadData();

                            __oldDepositAmt = BookingResult.wDepositAmt;
                            this.KeepOldBookingResult();
                            this.KeepOldBookingTourResult();

                            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete && new[] { "P", "A", "I" }.Contains(BookingTourResult.wBookingStatus));

                            ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);

                            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                                ParamIn.bActionType = ActionType.UPDATE;
                            }

                            this.IsInitState = false;
                            this.IsDirty = false;

                            // Send SMS
                            //----------------------------------------------------------
                            if (ParamIn.bActionType != ActionType.INSERT) {
                                if (BookingTourResult.wBookingStatus != __originalBookingStatus &&
                                (BookingTourResult.wBookingStatus == "C" || BookingTourResult.wBookingStatus == "RF")) {
                                    string _smsTemplateType = "";
                                    if (BookingTourResult.wBookingStatus == "C")
                                        _smsTemplateType = SMSTemplateType.SMS_CRM_TOURGUIDEBOOKING;
                                    else if (BookingTourResult.wBookingStatus == "RF")
                                        _smsTemplateType = SMSTemplateType.SMS_CRM_TOURGUIDEBOOKING_REFUND;

                                    try {
                                        CreatePopup(typeof(Share.View.Popup.PopupCRMSMSPreviewView), "", new ModelBase() {
                                            bPageActionType = _smsTemplateType,
                                            bRowID = pBookingRid,
                                            bRefNo = "SMS_CRM_TOURGUIDEBOOKING",
                                            bGuid = __nonceGuid
                                        }, true);

                                        __originalBookingStatus = _rt.pBookingTourResult.wBookingStatus;
                                    } catch (Exception e) {
                                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), e.Message));
                                    }
                                }
                            }
                        }
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Tour", ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    this.IsBusy = false;
                }
            }

            return hasError;
        }

        private SetBookingResult SetBookingResult(string pBookingStatus, long pUpdBy) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            var _bookingResult = new SetBookingResult() {
                RowID = BookingResult.RowID,
                wBookingType = BookingResult.wBookingType,
                wRefNo = BookingResult.wRefNo,
                wGUID = Guid.NewGuid(),
                wReqCounterRid = BookingResult.wReqCounterRid,
                wDebitCounterRid = BookingResult.wDebitCounterRid,
                wReqAgentCodeIn = BookingResult.wReqAgentCodeIn,
                wDebitAgentCodeIn = BookingResult.wDebitAgentCodeIn,
                wReqCustomerRid = BookingResult.wReqCustomerRid,
                wDebitCustomerRid = BookingResult.wDebitCustomerRid,
                wReqDepartment = BookingResult.wReqDepartment,
                wReqUserRid = BookingResult.wReqUserRid,
                wAsstBooker = BookingResult.wAsstBooker.IsNull(string.Empty),
                wAssBookerTel = BookingResult.wAssBookerTel.IsNull(string.Empty),
                wApprovalAgentCodeIn = BookingResult.wApprovalAgentCodeIn,
                wDebitDt = BookingResult.wDebitDt,
                wDebitDate = UcDebitDateVM.wDebitDate?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE),
                wExpDt = BookingResult.wExpDt,
                wExpDateTime = UcDebitDateVM.wExpenseDateTime?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME),
                wCancelDt = BookingResult.wCancelDt,
                wCancelDate = UcDebitDateVM.wCancelDate?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE),
                wCancelBy = pUpdBy,
                wCancelDebitDt = BookingResult.wCancelDebitDt,
                wCancelDebitDate = UcDebitDateVM.wCancelDebitDate?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE),
                wCancelReasonCd = BookingResult.wCancelReasonCd,
                wOtherReason = BookingResult.wOtherReason.IsNull(string.Empty),
                wCrtBy = BookingResult.RowID > 0 ? BookingResult.wCrtBy : pUpdBy,
                wCrtDt = BookingResult.RowID > 0 ? BookingResult.wCrtDt : RollsMary.Share.Utils.Now,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
                wUseTravelPkg = UcTravelPackageVM.IsUseTravelPackage ? 'Y' : 'N',
                wTravePkgRid = !UcTravelPackageVM.IsUseTravelPackage ? 0 : UcTravelPackageVM.wTravePkgRid.TryParse<long>(0),
                wEventCodeRid = UcTravelPackageVM.wEventCodeRid,
                wDeptFollwedCd = UcStrCounterAndAccountVM.wDeptFollwedCd.IsNull(string.Empty),
                wStaffTelephone = UcStrCounterAndAccountVM.wStaffTelephone.IsNull(string.Empty),
                wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? UcStrCounterAndAccountVM.wStaffFollwedRid : -1,
                wAsstBookerEmail = UcStrCounterAndAccountVM.wAsstBookerEmail.IsNull(string.Empty),
                wOwnerAuthTelephone = UcStrCounterAndAccountVM.wOwnerAuthTelephone.IsNull(string.Empty),
                wDepositAmt = BookingResult.wDepositAmt,
                wDepositDebitDt = UcStrCounterAndAccountVM.wDepositDebitDate ?? DateTime.Today,
                wGiftReasonCd = SelectedGiftReasonCd,
                wBookingStatus = pBookingStatus,
                wCoordinator = UcStrCounterAndAccountVM.wCoordinator,
                wIsUser = UcStrCounterAndAccountVM.IsUser ? 'Y' : 'N',
                wUser = UcStrCounterAndAccountVM.wUser,
                wProgramCentreRid = BookingResult.wProgramCentreRid
            };

            _bookingResult.wDepositDebitDate = _bookingResult.wDepositDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);

            return _bookingResult;
        }

        private GetBookingTourGuideResult SetBookingTourResult(string pBookingStatus, long pUpdBy) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            return new GetBookingTourGuideResult {
                RowID = BookingTourResult.RowID,
                wBookingRid = BookingTourResult.wBookingRid,
                wRegion = BookingTourResult.wRegion.IsNull(string.Empty),
                wTravelAgencyRid = BookingTourResult.wTravelAgencyRid,
                wLang = BookingTourResult.wLang.IsNull(string.Empty),
                wOrderNo = BookingTourResult.wOrderNo.IsNull(string.Empty),
                wStartDt = BookingTourResult.wStartDt,
                wEndtDt = BookingTourResult.wEndtDt,
                wPaymentMethod = PaymentMethod.IsNull(string.Empty),
                wPeriod = BookingTourResult.wPeriod.IsNull(string.Empty),
                wExpenseAmt = BookingTourResult.wExpenseAmt,
                wTotalAmt = this.TotalAmount.GetValueOrDefault(),
                wCost = BookingTourResult.wCost,
                wAdditionalExp = BookingTourResult.wAdditionalExp,
                wCurrCode = BookingTourResult.wCurrCode.IsNull(string.Empty),
                wRemark = BookingTourResult.wRemark,
                wStatus = 'A',
                wReceiptNo = ReceiptNo.IsNull(string.Empty),
                wIsUseBlackCard = BookingTourResult.wIsUseBlackCard == 'Y' ? 'Y' : 'N',
                wUnqualifiedRid = BookingTourResult.wUnqualifiedRid,
                wBookingStatus = pBookingStatus,
                wOldBookingStatus = this.__oldBookingStatus, // 返回此值用来判断订单是否被其他用户做了状态转换操作（确认消费等）
                wCrtBy = BookingTourResult.RowID > 0 ? BookingTourResult.wCrtBy : pUpdBy,
                wCrtDt = BookingTourResult.RowID > 0 ? BookingTourResult.wCrtDt : RollsMary.Share.Utils.Now,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
            };
        }

        private GetPassengerDetailsResult[] SetPassengerResult(string pBookingStatus, long pUpdBy) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            var _passengerLst = new List<GetPassengerDetailsResult>();
            _passengerLst.AddRange(PassengerLst.Select(item => new GetPassengerDetailsResult {
                RowID = item.RowID,
                wBookingRid = item.wBookingRid,
                wRoomBookingRid = -1,
                wPersonRid = item.wPersonRid,
                wClientTicketNo = string.Empty,
                wStatus = item.wStatus.IsNull("A"),
                wRemark = item.wRemark.IsNull(string.Empty),
                wRequesterAcc = item.wRequesterAcc > 0 ? item.wRequesterAcc : -1,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
                wCrtBy = pUpdBy,
                wCrtDt = RollsMary.Share.Utils.Now,
                wType = PASSENGER_TYPE.TOURGUIDE,
                wAmount = 0,
                wCost = 0,
                wPassengerSeqNo = item.wPassengerSeqNo,
                wCancelBy = item.wCancelBy,
                wCancelDebitDt = item.wCancelDebitDt,
                wCancelDt = item.wCancelDt,
                wChangeOrderCount = 0,
                wIsWaiting = 'N',
                wRouteRid = -1,
                wCancelReasonCd = item.wCancelReasonCd.IsNull(string.Empty),
                wOtherReason = item.wOtherReason.IsNull(string.Empty),
                wPassengerBookingStatus = item.wPassengerBookingStatus
            }));

            // 如果大单状态是 完成  小单的状态 也要变为 完成
            // 如果大单状态是 取消、退款、不達標  小单的状态 也要变为 取消
            var _passengerBookingStatus = new[] { "CL", "RF", "UQ" }.Contains(pBookingStatus) ? "CL" : pBookingStatus;
            _passengerLst.Where(item => item.wStatus == "A").Foreach(item => item.wPassengerBookingStatus = _passengerBookingStatus);

            return _passengerLst.ToArray();
        }

        private SetPassengerTravelDocResult[] SetPassengerTravelDocResult(long pUpdBy) {
            return this.__setPassengerTravelDocLst?.Foreach(item => {
                item.wUpdBy = pUpdBy.ToString();
                item.wUpdDt = RollsMary.Share.Utils.Now;
            }).ToArray();
        }

        private SeteVoucherResult[] SetVoucherResult(string pBookingStatus, long pUpdBy) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            if (new[] { "CL", "RF", "UQ" }.Contains(pBookingStatus))
                VoucherLst.Foreach(item => item.wStatus = "T");

            return VoucherLst.Foreach(item => {
                item.wCrtBy = item.wCrtBy > 0 ? item.wCrtBy : pUpdBy;
                item.wCrtDt = RollsMary.Share.Utils.Now;
                item.wUpdBy = pUpdBy;
                item.wUpdDt = RollsMary.Share.Utils.Now;
            }).ToArray();
        }

        public void SetDefualtValue(ActionBookingTourRt rt) {
            string _bookingStatus = rt.pBookingTourResult.wBookingStatus ?? "P";
            if (_bookingStatus == "P" || _bookingStatus == "RF" || _bookingStatus == "CL" || _bookingStatus == "UQ") {
                rt.pBookingResult.wReqDepartment = rt.pBookingResult.wReqDepartment.IsNull("0");
                rt.pBookingTourResult.wPaymentMethod = rt.pBookingTourResult.wPaymentMethod.IsNull("DA");
                rt.pBookingTourResult.wOrderNo = rt.pBookingTourResult.wOrderNo.IsNull("0");
                rt.pBookingTourResult.wTravelAgencyRid = rt.pBookingTourResult.wTravelAgencyRid <= 0 ? 0 : rt.pBookingTourResult.wTravelAgencyRid;
                rt.pBookingTourResult.wRegion = rt.pBookingTourResult.wRegion.IsNull("MEM");
                rt.pBookingTourResult.wCurrCode = rt.pBookingTourResult.wCurrCode.IsNull("HKD");
            }
        }
        #endregion

        #region Delete Booking
        private async Task<bool> DeleteBookingResult() {
            var hasError = true;

            try {
                // 檢查是否輸入經手人
                long _wUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
                if (_wUpdBy <= 0)
                    throw new ArgumentException(Lang.global_msgMissActionCode);

                this.IsBusy = true;

                var result = __oldBookingTourResult;

                var _rt = new ActionBookingTourRt {
                    bActionType = 'D',
                    bNonceToken = __nonceGuid,
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };
                _rt.pBookingResult = this.SetBookingResult(result, _wUpdBy);
                _rt.pBookingTourResult = SetBookingTourResult(result, _wUpdBy);
                _rt.pVoucherLst = null; // 傳空值，刪除所有使用的消費券

                var _rp = await Task.Run(() => __repository.ActionBookingTour(_rt, ActionType.DELETE));
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Tour Delete", _rp.msg));
                } else {
                    hasError = false;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Tour Delete", e.Message));
            } finally {
                this.IsBusy = false;
            }

            return hasError;
        }

        private SetBookingResult SetBookingResult(GetBookingTourGuideByBookingRidResult result, long pUpdBy) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRid,
                wCancelBy = pUpdBy,
                wUpdBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetBookingTourGuideResult SetBookingTourResult(GetBookingTourGuideByBookingRidResult result, long pUpdBy) {
            return result == null ? null : new GetBookingTourGuideResult {
                RowID = result.RowID,
                wBookingRid = result.wBookingRid,
                wBookingStatus = string.Compare(result.wBookingStatus, "C", true) == 0 ? "RF" : "CL",
                wOldBookingStatus = result.wBookingStatus, // 此值不能为空
                wStatus = 'T',
                wUpdBy = pUpdBy
            };
        }
        #endregion

        #region Copy Booking
        private void CopyBooking(object pRecord) {
            if (BookingTourResult.RowID < 1) {
                ShowMessage(DialogType.Information, Lang.Msg_SaveBookingValidationMessage);
                return;
            }
            Before_CloseCommand();
            base.Run_CloseCommand();

            var actionBooking = new ActionBookingTourRt() { bIp = LoginInfo.wCurrentIp };
            actionBooking.pBookingResult = new SetBookingResult() {
                wBookingType = BookingResult.wBookingType,
                wRefNo = string.Empty,
                wReqCounterRid = BookingResult.wReqCounterRid,
                wDebitCounterRid = BookingResult.wDebitCounterRid,
                wReqAgentCodeIn = BookingResult.wReqAgentCodeIn,
                wDebitAgentCodeIn = BookingResult.wDebitAgentCodeIn,
                wReqCustomerRid = BookingResult.wReqCustomerRid,
                wDebitCustomerRid = BookingResult.wDebitCustomerRid,
                wReqDepartment = BookingResult.wReqDepartment,
                wReqUserRid = BookingResult.wReqUserRid,
                wAsstBooker = BookingResult.wAsstBooker.IsNull(string.Empty),
                wAssBookerTel = BookingResult.wAssBookerTel.IsNull(string.Empty),
                wApprovalAgentCodeIn = BookingResult.wApprovalAgentCodeIn,
                wDebitDt = BookingResult.wDebitDt,
                wExpDt = BookingResult.wExpDt,
                wUseTravelPkg = UcTravelPackageVM.IsUseTravelPackage ? 'Y' : 'N',
                wTravePkgRid = UcTravelPackageVM.IsUseTravelPackage ? UcTravelPackageVM.wTravePkgRid.TryParse<long>(0) : 0,
                wEventCodeRid = UcTravelPackageVM.wEventCodeRid,
                wDeptFollwedCd = UcStrCounterAndAccountVM.wDeptFollwedCd.IsNull(string.Empty),
                wStaffTelephone = UcStrCounterAndAccountVM.wStaffTelephone.IsNull(string.Empty),
                wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? UcStrCounterAndAccountVM.wStaffFollwedRid : -1,
                wAsstBookerEmail = UcStrCounterAndAccountVM.wAsstBookerEmail.IsNull(string.Empty),
                wOwnerAuthTelephone = UcStrCounterAndAccountVM.wOwnerAuthTelephone.IsNull(string.Empty),
                wDepositAmt = 0,
                wDepositDebitDt = DateTime.Now.Date,
                wCoordinator = UcStrCounterAndAccountVM.wCoordinator,
                wIsUser = UcStrCounterAndAccountVM.IsUser ? 'Y' : 'N',
                wUser = UcStrCounterAndAccountVM.wUser,
                wProgramCentreRid = BookingResult.wProgramCentreRid
            };
            actionBooking.pBookingTourResult = new GetBookingTourGuideResult {
                RowID = -1,
                wBookingRid = -1,
                wRegion = BookingTourResult.wRegion,
                wTravelAgencyRid = BookingTourResult.wTravelAgencyRid == 0 ? -1 : BookingTourResult.wTravelAgencyRid,
                wLang = BookingTourResult.wLang,
                wOrderNo = BookingTourResult.wOrderNo,
                wStartDt = BookingTourResult.wStartDt,
                wEndtDt = BookingTourResult.wEndtDt,
                wPaymentMethod = BookingTourResult.wPaymentMethod = PaymentMethod,
                wPeriod = BookingTourResult.wPeriod.IsNull(string.Empty),
                wExpenseAmt = BookingTourResult.wExpenseAmt,
                wTotalAmt = this.TotalAmount.GetValueOrDefault(),
                wCost = BookingTourResult.wCost,
                wAdditionalExp = 0,
                wCurrCode = BookingTourResult.wCurrCode,
                wRemark = BookingTourResult.wRemark,
                wStatus = 'A',
                wBookingStatus = "P",
                wReceiptNo = ReceiptNo.IsNull(string.Empty),
                wIsUseBlackCard = BookingTourResult.wIsUseBlackCard == 'Y' ? 'Y' : 'N'
            };

            ModelBase _param = new ModelBase() { bData = actionBooking, bActionType = ActionType.COPY, bFunctionCd = FunctionCd };
            CreatePopup(typeof(TourGuideDtlView), string.Empty, _param, true, _param.bActionType);
        }
        #endregion

        #region CashTransfer
        private async void AddCashTransfer() {
            if (__oldBookingTourResult.wPaymentMethod == PaymentMethod &&
                BookingResult.RowID > 0 &&
                BookingResult.wDebitAgentCodeIn == UcStrCounterAndAccountVM.wDebitAccount &&
                BookingResult.wDebitCounterRid == UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>()) {
                var _result = new GetBookingByCashTransferResult() {
                    RowID = BookingResult.RowID,
                    wDebitAgentCodeIn = BookingResult.wDebitAgentCodeIn,
                    wDebitCounterRid = UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>()
                };
                ModelBase _param = new ModelBase() { bData = _result, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                CreatePopup(typeof(CashTransferDtlView), string.Empty, _param, true, ActionType.UPDATE);

                UcCashTransferVM.BookingRid = BookingResult.RowID;
                await UcCashTransferVM.LoadData();

                if (UcCashTransferVM.CashTransferLst_UserControlData?.Count() > 0) {
                    ReceiptNo = string.Join(",", UcCashTransferVM.CashTransferLst_UserControlData.Select(item => item.wRefNo));
                    IsPaymentMethod_DC = false;
                }
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingTourFirst);
            }
        }

        private async void EditCashTransfer(object pRecord) {
            var _result = pRecord as GetCashTransferLst_UserControlResult;
            ModelBase _param = new ModelBase() { bRowID = _result.RowID, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            CreatePopup(typeof(CashTransferDtlView), string.Empty, _param, true, ActionType.UPDATE);

            UcCashTransferVM.BookingRid = BookingTourResult.wBookingRid;
            await UcCashTransferVM.LoadData();
        }

        private async void OpenRelatedCashTransfer() {
            if (BookingResult.RowID > 0) {
                var _result = new GetCashTransferByBookingResult() { wOutAgentCodeIn = BookingResult.wDebitAgentCodeIn, wCrtDt = BookingResult.wDebitDt };
                ModelBase _param = new ModelBase() { bData = _result, bFunctionCd = FunctionCd, bRowID = BookingResult.RowID, bRefNo = "" };
                CreatePopup(typeof(UcRelatedCashTransferView), string.Empty, _param, true);

                if (!string.IsNullOrEmpty(_param.bRefNo) && ReceiptNo != _param.bRefNo)
                    ReceiptNo = _param.bRefNo;

                UcCashTransferVM.BookingRid = BookingResult.RowID;
                await UcCashTransferVM.LoadData();
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveHeliBookingFirst);
            }
        }
        #endregion

        #region AdditonalExpense
        private async void AddAdditonalExpense() {
            if (BookingTourResult.RowID <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingTourFirst);
            } else {
                ModelBase _param = new ModelBase() { bData = Utils.SetAdditionalExpensesServiceCounter(UcStrCounterAndAccountVM, UcDebitDateVM, UcTravelPackageVM.wEventCodeRid), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "AdditionalExpenseDetails";
                _param.bRowID = BookingResult.RowID;
                _param.bMsg = "Tour";
                CreatePopup(typeof(AdditionalExpensesInfoDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                this.LoadAdditionalExpenseDataCallback(await Task.Run(() => LoadAdditionalExpenseData(BookingTourResult.wBookingRid)));
            }
        }

        private async void EditAdditonalExpense(object pRecord) {
            var _result = pRecord as AdditionalExpensesDetails;

            ModelBase _param = new ModelBase() { bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bPageActionType = "AdditionalExpenseDetails";
            _param.bRowID = _result.wBookingRefRid;
            _param.bMsg = "Tour";
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), string.Empty, _param, true, ActionType.UPDATE, true, false);

            this.LoadAdditionalExpenseDataCallback(await Task.Run(() => LoadAdditionalExpenseData(BookingTourResult.wBookingRid)));
        }

        private void DeleteAdditonalExpense(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "ADDITIONALEXPENSESLST");
            }
        }

        private async void OnDeleteAdditionalExpense(AdditionalExpensesDetails result) {
            // Check經手人，如果沒有，提示經手人錯誤
            long _wUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
            if (_wUpdBy <= 0) {
                ShowMessage(DialogType.Warning, Lang.global_msgMissActionCode);
            } else {
                var _rt = new ActionBookingAdditionalExpensesRt() {
                    bActionType = 'D',
                    bNonceToken = __nonceGuid,
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };

                _rt.pBookingResult = SetBookingResult(result, _wUpdBy);
                _rt.pAdditionalExpenseResult = SetAdditionalExpenseResult(result, _wUpdBy);
                _rt.pVoucherLst = null;

                var _rp = await Task.Run(() => __repository.ActionBookingAdditionalExpenses(_rt, result.wBookingRefRid, ActionType.DELETE));
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Additional Expenses Booking", ActionType.DELETE.ToString(), _rp.msg));
                } else {
                    this.LoadAdditionalExpenseDataCallback(await Task.Run(() => LoadAdditionalExpenseData(BookingTourResult.wBookingRid)));
                }
            }
        }

        private SetBookingResult SetBookingResult(AdditionalExpensesDetails result, long pUpdBy) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRefRid,
                wCancelBy = pUpdBy,
                wUpdBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetAdditionalExpenseResult SetAdditionalExpenseResult(AdditionalExpensesDetails result, long pUpdBy) {
            return result == null ? null : new GetAdditionalExpenseResult() {
                RowID = result.RowID,
                wBookingRefRid = result.wBookingRefRid,
                wBookingStatus = string.Compare(result.wBookingStatus, "C", true) == 0 ? "RF" : "CL",
                wOldBookingStatus = result.wBookingStatus,
                wStatus = 'T',
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now
            };
        }

        // 计算其他消费总值
        private void UpdateAdditionalFee() {
            if (UcAdditionalExpensesLstVM.AdditionalExpensesList?.Count > 0) {
                var _lst = UcAdditionalExpensesLstVM.AdditionalExpensesList.Where(x => x.wBookingStatus.ToUpper().Equals("C") || x.wBookingStatus.ToUpper().Equals("P"));
                BookingTourResult.wAdditionalExp = _lst.Sum(x => x.wTotalAmt);
            } else {
                BookingTourResult.wAdditionalExp = 0;
            }
        }

        // 未完成其他消费数量
        private void ShowAddionalExpInProgressMsg(bool pDisplayMsg = false) {
            var _unCompletedCount = UcAdditionalExpensesLstVM?.AdditionalExpensesList?.Count(x => x.wBookingStatus == "P");
            if (_unCompletedCount > 0) {
                if (pDisplayMsg && BookingTourResult.wBookingStatus == "C")
                    ShowMessage(DialogType.Information, string.Format(Lang.Msg_AdditionalExpensesInInProgress, _unCompletedCount));
                else
                    AddionalExpInProgressMsg = string.Format(Lang.Msg_AdditionalExpensesInInProgress, _unCompletedCount);
            } else
                AddionalExpInProgressMsg = string.Empty;
        }

        #endregion

        #region Passenger
        private void AddPassenger() {
            if (BookingResult.RowID > 0 && BookingTourResult.wBookingRid > 0) {
                UcPassengerInfoModel _passenger = SetPassengerDetails(null);
                _passenger.wPassengerSeqNo = (PassengerLst.Max(x => x.wPassengerSeqNo) ?? 0) + 1;
                _passenger.ReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested.TryParse<long>();

                ModelBase _param = new ModelBase() { bData = null, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bData = _passenger;
                _param.bMsg = BookingType.TOURGUIDE.ToString();
                _param.bPageActionType = ViewModelCode.UCPASSENGERINFO;
                CreatePopup(typeof(UcPassengerInfoView), string.Empty, _param, true, ActionType.INSERT);

                if (_param.bPageActionType.Equals(ViewModelCode.UCPASSENGERINFO) && _param.bData != null) {
                    SetPassengerLst(_param);
                }

                IsDirty = _param.IsDirty;
            } else {
                ShowMessage(DialogType.Information, Lang.Msg_SaveBookingValidationMessage);
            }
        }

        private void EditPassenger(object pRecord) {
            var _result = pRecord as GetPassengerByBookingRidResult;
            ModelBase _param = new ModelBase() { bData = null, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bRowID = _result.wPersonRid;
            _param.bData = SetPassengerDetails(_result);
            _param.bMsg = BookingType.TOURGUIDE.ToString();
            _param.bPageActionType = ViewModelCode.UCPASSENGERINFO;
            CreatePopup(typeof(UcPassengerInfoView), string.Empty, _param, true, ActionType.UPDATE);

            if (_param.bPageActionType.Equals(ViewModelCode.UCPASSENGERINFO) && _param.bData != null) {
                SetPassengerLst(_param);
            }

            IsDirty = _param.IsDirty;
        }

        private UcPassengerInfoModel SetPassengerDetails(GetPassengerByBookingRidResult result) {
            var _passenger = new UcPassengerInfoModel();

            _passenger.ReqAgentCode = UcStrCounterAndAccountVM.wAccountRequested;

            if (result != null) {
                //Opend Passenger Info Page from booking page to update data
                _passenger.GetPassengerDetailsResult = (GetPassengerByBookingRidResult)RollsMary.Share.Utils.CloneObject(result);
                _passenger.PassengerBookingStatus = result.wPassengerBookingStatus;
                _passenger.ReqAgentCodeIn = result.wRequesterAcc;
                _passenger.BookingRefNo = Utils.GetPassengerRefNo(BookingResult.wRefNo, result.wPassengerSeqNo);
                _passenger.wPassengerSeqNo = result.wPassengerSeqNo.GetValueOrDefault(0);

                var _setPassengerTravelDocLst = new List<SetPassengerTravelDocResult>();
                if (this.__setPassengerTravelDocLst?.Count > 0)
                    _setPassengerTravelDocLst.AddRange(this.__setPassengerTravelDocLst.Where(item => item.wPassengerDetailsRid == result.RowID || item.wPassengerDetailsRid == result.wPassengerSeqNo));

                _passenger.SetPassengerTravelDocResult = _setPassengerTravelDocLst;

            } else {
                _passenger.GetPassengerDetailsResult = new GetPassengerByBookingRidResult {
                    RowID = 0,
                    wStatus = "A",
                    wPassengerBookingStatus = string.Empty,
                    wCrtDt = RollsMary.Share.Utils.Now
                };

                _passenger.ReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested.TryParse<long>();
                _passenger.GetPassengerDetailsResult.wPassengerSeqNo = (PassengerLst.Max(x => x.wPassengerSeqNo) ?? 0) + 1;
                _passenger.BookingRefNo = Utils.GetPassengerRefNo(BookingResult.wRefNo, _passenger.GetPassengerDetailsResult.wPassengerSeqNo);
            }

            _passenger.BookingType = BookingType.TOURGUIDE;
            _passenger.wDebitDt = UcDebitDateVM.wDebitDate;
            _passenger.wExpDt = UcDebitDateVM.wExpenseDateTime;
            _passenger.BookingRid = BookingTourResult.wBookingRid;
            _passenger.BookingStatus = BookingTourResult.wBookingStatus;

            return _passenger;
        }

        private void SetPassengerLst(ModelBase pRtn) {
            var _passenger = pRtn.bData as UcPassengerInfoModel;

            if (_passenger != null) {
                // 刪除舊的緩存記錄
                if (_passenger.GetPassengerDetailsResult.RowID > 0) {
                    PassengerLst.Remove(PassengerLst.FirstOrDefault(x => x.RowID == _passenger.GetPassengerDetailsResult.RowID));
                } else if (PassengerLst.Count > 0) {
                    PassengerLst.Remove(PassengerLst.FirstOrDefault(x => x.wPassengerSeqNo == _passenger.GetPassengerDetailsResult.wPassengerSeqNo));
                }

                _passenger.GetPassengerDetailsResult.wBookingRid = BookingTourResult.wBookingRid;
                _passenger.GetPassengerDetailsResult.wRefNo = Utils.GetPassengerRefNo(BookingResult.wRefNo, _passenger.GetPassengerDetailsResult.wPassengerSeqNo);

                this.PassengerLst.Add(_passenger.GetPassengerDetailsResult);

                // 旅遊證件
                if (_passenger.SetPassengerTravelDocResult?.Count > 0) {
                    var _passengerTravelDocLst = new List<SetPassengerTravelDocResult>();
                    if (this.__setPassengerTravelDocLst?.Count > 0) {
                        _passengerTravelDocLst = this.__setPassengerTravelDocLst;
                        SetPassengerTravelDocResult doc = null;
                        while ((doc = _passengerTravelDocLst.FirstOrDefault(x => x.wSeqNo == _passenger.SetPassengerTravelDocResult[0].wSeqNo)) != null) {
                            _passengerTravelDocLst.Remove(doc);
                        }
                    }
                    _passengerTravelDocLst.AddRange(_passenger.SetPassengerTravelDocResult);

                    this.__setPassengerTravelDocLst = _passengerTravelDocLst;
                }
            }
        }

        private void DeletePassenger(object pRecord) {
            Check_ActionCodeProcess("DELPASSENGER", new ModelBase() { bData = pRecord }, "TOURGUIDEDTL");
        }

        private void OnDeletePassenger(GetPassengerByBookingRidResult result) {
            // 删除乘客
            int index = PassengerLst.IndexOf(result);
            if (index > -1) {
                PassengerLst[index].wPassengerBookingStatus = "DL";
                PassengerLst[index].wStatus = "T";
            }

            // 删除乘客旅游证件
            SetPassengerTravelDocResult doc = null;
            while ((doc = __setPassengerTravelDocLst?.FirstOrDefault(x => x.wSeqNo == result.wPassengerSeqNo)) != null) {
                __setPassengerTravelDocLst.Remove(doc);
            }

            IsDirty = true;
        }
        #endregion

        #region Voucher
        private void AddVoucher() {
            if (BookingResult.RowID > 0) {
                ModelBase _param = new ModelBase();
                _param.bFunctionCd = ViewModelCode.VOUCHERLST;
                _param.bData = Utils.GeTempUsedVoucherNo(VoucherLst, UcAdditionalExpensesLstVM);
                CreatePopup(typeof(eVoucherLstView), string.Empty, _param, true);

                AddVoucherLst(_param);
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingTourFirst);
            }
        }

        private void AddVoucherLst(ModelBase pRtn) {
            var _lst = pRtn.bData as List<GetVoucherResult>;

            if (_lst?.Count > 0) {
                foreach (var item in _lst) {
                    var _voucher = new SeteVoucherResult {
                        wVoucherRid = item.RowID,
                        wBookingRid = BookingTourResult.wBookingRid <= 0 ? 0 : BookingTourResult.wBookingRid,
                        wVoucherNo = item.wVoucherRefNo.ToString(),
                        wVoucherType = item.wVoucherType,
                        wAmount = item.wVoucherValue,
                        wServiceCounterName = item.wCounterCName,
                        wServiceCounterRid = item.wCounterRID,
                        wLineGrp = item.wCorporateCName.IsNull(string.Empty),
                        wCurrCode = item.wVoucherCurrCode,
                        wRemark = item.wRemark,
                        wTicketType = item.wVoucherType,
                        wSeqNo = 1,
                        wStatus = "I",
                        wCrtDt = RollsMary.Share.Utils.Now,
                        wUpdDt = RollsMary.Share.Utils.Now,

                    };

                    if (VoucherLst.FirstOrDefault(x => x.wVoucherRid == item.RowID) == null)
                        VoucherLst.Add(_voucher);
                }
            }
        }

        private void RemoveVoucher(SeteVoucherResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result }, "VOUCHERLST");
            }
        }

        private void OnDeleteVoucher(SeteVoucherResult result) {
            if (result != null) {
                result.wStatus = "T";
                VoucherLst.Remove(result);
            }
        }
        #endregion

        #region PRIVATE FUNCTIONS
        private void SetExpAmt() {
            switch (PaymentMethod) {
                case "DA":
                case "ST-CASH": //Sun Travel-Cash
                case "ST-AP": //Sun Travel-Alipay
                case "ST-BT": //Sun Travel-Bank Transfer
                case "ST-CC": //Sun Travel-Credit Card
                case "ST-WC": // Sun Travel-WeChat
                case "PR": // Program
                    BookingTourResult.wExpenseAmt = TotalAmount.GetValueOrDefault(0);
                    break;
                case "GC": //Gifts from company
                    BookingTourResult.wExpenseAmt = TotalAmount.GetValueOrDefault(0);
                    break;
                default:
                    BookingTourResult.wExpenseAmt = 0;
                    break;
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

        private async Task UpdateBookingData() {
            UcStrCounterAndAccountVM.IsEditMode = true;
            UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = "Y";
            UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = "Y";
            await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(
                BookingResult.wDebitCounterRid,
                BookingResult.wReqCounterRid,
                BookingResult.wReqAgentCodeIn,
                BookingResult.wDebitAgentCodeIn,
                BookingResult.wAsstBooker,
                BookingResult.wAssBookerTel,
                BookingResult.wReqCustomerRid,
                BookingResult.wReqDepartment,
                BookingResult.wReqUserRid,
                BookingResult.wDebitCustomerRid,
                BookingResult.wApprovalAgentCodeIn,
                BookingResult.wCoordinator,
                BookingResult.wIsUser,
                BookingResult.wUser,
                BookingResult.wAsstBookerEmail,
                BookingResult.wDeptFollwedCd,
                BookingResult.wStaffFollwedRid,
                BookingResult.wStaffTelephone,
                BookingResult.wOwnerAuthTelephone,
                BookingResult.wDepositAmt,
                BookingResult.wDepositDebitDt);
            UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = string.Empty;
            UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = string.Empty;

            UcDebitDateVM.wDebitDate = BookingResult.wDebitDt;
            UcDebitDateVM.wExpenseDateTime = BookingResult.wExpDateTime.TryParse<DateTime>(BookingResult.wExpDt);
            UcDebitDateVM.Status = BookingTourResult.wBookingStatus;
            UcDebitDateVM.wCancelDate = BookingResult.wCancelDt;
            UcDebitDateVM.wCancelDebitDate = BookingResult.wCancelDebitDt;
            UcDebitDateVM.wCancelReason = BookingResult.wCancelReasonCd;
            UcDebitDateVM.wOtherReason = BookingResult.wOtherReason;
            SelectedGiftReasonCd = BookingResult.wGiftReasonCd;

            //Assign Travel Package Id
            UcTravelPackageVM.IsUseTravelPackage = BookingResult.wUseTravelPkg == 'Y';
            UcTravelPackageVM.wTravePkgRid = BookingResult.wTravePkgRid.ToString();
            UcTravelPackageVM.wEventCodeRid = BookingResult.wEventCodeRid;
            if (UcTravelPackageVM.EventCodeLst?.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0)
                UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.FirstOrDefault(item => item.Key == UcTravelPackageVM.wEventCodeRid.ToString());
        }

        private void UpdateBookingTourData() {
            if (!string.IsNullOrEmpty(BookingTourResult.wRegion) && RegionLst?.Count > 0)
                SelectedRegion = RegionLst.FirstOrDefault(item => item.Key == BookingTourResult.wRegion);

            if (!string.IsNullOrEmpty(BookingTourResult.wTravelAgencyRid.ToString()) && SupplierLst?.Count > 0)
                SelectedSupplier = SupplierLst.FirstOrDefault(item => item.Key == BookingTourResult.wTravelAgencyRid.ToString());

            TotalAmount = BookingTourResult.wTotalAmt;
            PaymentMethod = BookingTourResult.wPaymentMethod;

            if (!(string.IsNullOrWhiteSpace(BookingTourResult.wReceiptNo)))
                ReceiptNo = BookingTourResult.wReceiptNo;

            UcDebitDateVM.UcUpdatedbyVM.wUpdByCName = BookingTourResult.wUpdByCName;
            UcDebitDateVM.UcUpdatedbyVM.wUpdDt = BookingTourResult.wUpdDt;
            UcDebitDateVM.UcUpdatedbyVM.wCreateDate = BookingTourResult.wCrtDt;
            UcDebitDateVM.UcUpdatedbyVM.wCreatedByCName = BookingTourResult.wCreatedByCName;
            UcDebitDateVM.UcUpdatedbyVM.IsShow = true;
        }

        private async Task UpdateBookingDetailByTravelPkg(ActionBookingTravelPkgRt pTravelPkg) {
            var pBookingResult = pTravelPkg?.pBookingResult;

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

        private void SetDefaultValueForTravelPkg() {
            UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
            UcStrCounterAndAccountVM.IsUpdate = false;
            UcStrCounterAndAccountVM.LoadData(false);
            UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

            UcStrCounterAndAccountVM.IsEnable = true;
            UcDebitDateVM.IsEnable = true;

            UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
            UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
            UcStrCounterAndAccountVM.IsClientReqEnable = true;
            UcStrCounterAndAccountVM.IsDebitClientEnable = true;

            PaymentMethod = "DA";
            BookingTourResult.wCurrCode = "HKD";
            UcDebitDateVM.wExpenseDateTime = DateTime.Now;
        }

        private void LockUnLockFields(string pBookingStatus) {
            /* ----- Grid Visibility Common Code Started ----- */
            UpdateGridVisibilityHandler(pBookingStatus);
            UcAdditionalExpensesLstVM.IsVisibleAddAdditionalExpBtn = AdditionalExpGridStatusHandler.AddVisibility;
            UcAdditionalExpensesLstVM.IsVisibleDeleteAdditionalExpBtn = AdditionalExpGridStatusHandler.DeleteVisibility;
            UcAdditionalExpensesLstVM.IsVisibleEditAdditionalExpBtn = AdditionalExpGridStatusHandler.EditVisibility;
            /* ----- Grid Visibility Common Code Ended ----- */
            IsReceiptShow = false;

            if (ParamIn.bActionType == ActionType.UPDATE)
                this.SetCopyButtonVisible();

            // Booking Related Expenses Transaction
            UcBookingRelatedExpTranVM.IsVisible = true;

            if (string.IsNullOrEmpty(pBookingStatus)) {
                IsReceiptShow = true;
                //COPY 狀態無設置
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = this.PaymentMethod != "PR";
                IsPaymentMethod_DC = this.PaymentMethod != "PR"; // Program付款方式不可以修改
                IsProgramIDEnabled = true;
                return;
            }

            if (pBookingStatus.ToLower().Equals("p")) { // In progress
                IsReceiptShow = true;
                //Service Counter Fields
                UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = true;
                UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true;
                UcStrCounterAndAccountVM.IsAccReqEnable = true;
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = this.PaymentMethod != "PR";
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
                UcDebitDateVM.IsExpenseDateEnable = true;
                UcDebitDateVM.IsDebitDateEnable = true;

                //Booking Details
                IsEnableBookingDetails = true;
                IsBookingCompleted = true;
                IsPaymentMethod_DC = (this.SelectedProgram?.Key).TryParse<long>() <= 0;
                IsProgramIDEnabled = true;
            } else if (pBookingStatus.ToLower().Equals("c")) { // Completed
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
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;

                //Booking Details
                IsEnableBookingDetails = false;
                IsPaymentMethod_DC = false;
                IsBookingCompleted = true;
                IsProgramIDEnabled = false;

                //Debit Date Control
                UcDebitDateVM.IsCancelVisible = false;
            } else if (pBookingStatus.ToLower().Equals("cl") || pBookingStatus.ToLower().Equals("rf")) { // Cancelled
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
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;
                if (pBookingStatus.ToLower().Equals("cl")) {
                    UcDebitDateVM.IsCancelReasonEnable = true;
                }

                //Debit Date Control
                UcDebitDateVM.IsCancelVisible = true;
                if (pBookingStatus.ToLower().Equals("rf")) {
                    UcDebitDateVM.IsCancelDebitVisible = true;
                }

                //Booking Details
                IsEnableBookingDetails = false;
                IsPaymentMethod_DC = false;
                IsBookingCompleted = false;
                IsProgramIDEnabled = false;
            } else if (pBookingStatus.ToLower().Equals("uq")) { // unqualified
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
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;

                //Debit Date Control
                UcDebitDateVM.IsCancelVisible = false;

                //Booking Details
                IsEnableBookingDetails = false;
                IsPaymentMethod_DC = false;
                IsBookingCompleted = false;
                IsProgramIDEnabled = false;
            } else if (pBookingStatus.ToLower().Equals("dl")) {//delete
                IsCounterViewEnable = false;
                IsBookingEnable = false;
                IsCashTransferEnable = false;
                IsClientDetailsEnable = false;
                IsVoucherAndAdditionalEnable = false;
                IsRelatedDocumentEnable = false;
                IsProgramIDEnabled = false;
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
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;

                //Booking Details
                IsEnableBookingDetails = true;
                IsBookingCompleted = true;
                IsProgramIDEnabled = false;
            }
        }

        private void KeepOldBookingResult() {
            UcStrCounterAndAccountVM.SetOldObject();
            __oldBookingResult = (GetBookingResult)RollsMary.Share.Utils.CloneObject(BookingResult);
            if (__oldBookingResult != null)
                __oldBookingResult.wTravePkgRid = (string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) || !UcTravelPackageVM.IsUseTravelPackage) ? -1 : Convert.ToInt64(UcTravelPackageVM.wTravePkgRid);
        }

        private void KeepOldBookingTourResult() {
            __oldBookingTourResult = (GetBookingTourGuideByBookingRidResult)RollsMary.Share.Utils.CloneObject(BookingTourResult);
            __oldBookingTourResult.wPaymentMethod = PaymentMethod;
            __oldBookingTourResult.wCurrCode = BookingTourResult.wCurrCode;
            __oldBookingTourResult.wStartDt = BookingTourResult.wStartDt;
            __oldBookingTourResult.wEndtDt = BookingTourResult.wEndtDt;
            __oldBookingTourResult.wTotalAmt = TotalAmount.GetValueOrDefault(0);
            __oldBookingTourResult.wReceiptNo = ReceiptNo;
        }
        #endregion

        #region Validate Or Compare
        private void SetBookingResult() {
            long _rowId = BookingResult.RowID;
            string _refno = BookingResult.wRefNo;
            Int64 _travelPackageId = BookingResult.wTravePkgRid;
            BookingResult = new GetBookingResult();
            BookingResult.RowID = _rowId;
            BookingResult.wRefNo = _refno;
            BookingResult.wTravePkgRid = _travelPackageId;
            BookingResult.wGUID = Guid.NewGuid();
            BookingResult.wBookingType = "TOUR";// booking type is TOUR need to modified with enum or mLookup table

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitStrCounter))
                BookingResult.wDebitCounterRid = Convert.ToInt64(UcStrCounterAndAccountVM.wDebitStrCounter);

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wReqStrCounter))
                BookingResult.wReqCounterRid = Convert.ToInt64(UcStrCounterAndAccountVM.wReqStrCounter);

            BookingResult.wReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested;

            BookingResult.wDebitAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount;
            BookingResult.wApprovalAgentCodeIn = UcStrCounterAndAccountVM.wOwnerCode; // need to change Acount Owner/Authorizier - query how to get

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wClientRequested))
                BookingResult.wReqCustomerRid = Convert.ToInt64(UcStrCounterAndAccountVM.wClientRequested);

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitClientAccount))
                BookingResult.wDebitCustomerRid = Convert.ToInt64(UcStrCounterAndAccountVM.wDebitClientAccount);

            BookingResult.wReqDepartment = UcStrCounterAndAccountVM.wDepartmentRequested;

            //if (UcStrCounterAndAccountVM.IsEnable) {
            //    if ((!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wStaffRequested)) && UcStrCounterAndAccountVM.StaffReqLst != null && UcStrCounterAndAccountVM.StaffReqLst.Count > 0) {
            //        string staffSelected = UcStrCounterAndAccountVM.cmbStaffReqText;
            //        var staff = UcStrCounterAndAccountVM.StaffReqLst.FirstOrDefault(obj => obj.wCName == staffSelected);
            //        if (staff != null)
            //            BookingResult.wReqUserRid = Convert.ToInt64(staff.RowID);
            //    }
            //} else {
            //    BookingResult.wReqUserRid = Convert.ToInt64(UcStrCounterAndAccountVM.wStaffRequested);
            //}

            BookingResult.wReqUserRid = UcStrCounterAndAccountVM.wStaffRequested == "" ? 0 : Convert.ToInt64(UcStrCounterAndAccountVM.wStaffRequested);
            BookingResult.wAsstBooker = UcStrCounterAndAccountVM.ComboText;
            BookingResult.wAssBookerTel = UcStrCounterAndAccountVM.wAssistantBookerPhn;
            //BookingResult.wEventCodeRid = UcStrCounterAndAccountVM.wEventCodeRid;

            BookingResult.wDeptFollwedCd = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDeptFollwedCd) ? string.Empty : UcStrCounterAndAccountVM.wDeptFollwedCd;
            BookingResult.wStaffTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wStaffTelephone) ? string.Empty : UcStrCounterAndAccountVM.wStaffTelephone;
            BookingResult.wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? UcStrCounterAndAccountVM.wStaffFollwedRid : -1;
            BookingResult.wAsstBookerEmail = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wAsstBookerEmail) ? string.Empty : UcStrCounterAndAccountVM.wAsstBookerEmail;
            BookingResult.wOwnerAuthTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wOwnerAuthTelephone) ? string.Empty : UcStrCounterAndAccountVM.wOwnerAuthTelephone;
            BookingResult.wOtherReason = string.Empty;
            BookingResult.wDepositAmt = UcStrCounterAndAccountVM.wDepositAmt;
            BookingResult.wDepositDebitDt = (DateTime)UcStrCounterAndAccountVM.wDepositDebitDate;
            BookingResult.wCoordinator = UcStrCounterAndAccountVM.wCoordinator;
            BookingResult.wIsUser = UcStrCounterAndAccountVM.IsUser ? 'Y' : 'N';
            BookingResult.wUser = UcStrCounterAndAccountVM.wUser;
            BookingResult.wProgramCentreRid = (this.SelectedProgram?.Key).TryParse<long>();

            if (UcDebitDateVM.IsEnable) {
                BookingResult.wDebitDt = (DateTime)UcDebitDateVM.wDebitDate;
                BookingResult.wExpDt = (DateTime)UcDebitDateVM.wExpenseDateTime;

                if ((BookingTourResult.wBookingStatus == "CL" || BookingTourResult.wBookingStatus == "RF")) {
                    BookingResult.wCancelDt = (DateTime)UcDebitDateVM.wCancelDate;
                    BookingResult.wCancelReasonCd = UcDebitDateVM.wCancelReason;
                    BookingResult.wCancelBy = LoginInfo.wUserRid;
                    BookingResult.wOtherReason = UcDebitDateVM.wOtherReason == null ? string.Empty : UcDebitDateVM.wOtherReason;

                    if (BookingTourResult.wBookingStatus == "RF") {
                        BookingResult.wCancelDebitDt = (DateTime)UcDebitDateVM.wCancelDebitDate;
                    }
                }
            }
        }

        private bool BeforeSaveBookingResult() {
            if (!ValidateAutoComplete()) return false;

            this.SetBookingResult();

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
            }
            //确认消费时要check確認戶主/授權人
            if (BookingTourResult?.wBookingStatus == "C" && UcStrCounterAndAccountVM.UcAgentVM.AgentData?.wType == "AGENT" && string.IsNullOrEmpty(UcStrCounterAndAccountVM.cmbOwnerText)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingTour, " " + Lang.wAccOwnerAuthorizer)));
                return false;
            }
            string tempStatus = BookingTourResult?.wBookingStatus ?? "P";
            if (tempStatus != "P" && tempStatus != "RF" && tempStatus != "CL" && tempStatus != "UQ") {
                if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDepartmentRequested))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingTour, " " + Lang.wDepReqForBooking)));
                    return false;
                }
                if ((!((!string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) ? Convert.ToInt64(UcTravelPackageVM.wTravePkgRid) : 0) > 0) && UcTravelPackageVM.IsUseTravelPackage)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingTour, " " + Lang.wTravelPackage)));
                    return false;
                }
                if ((PaymentMethod == "GC" || PaymentMethod == "GC0") && tempStatus != "" && UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingTour, " " + Lang.wStaffReqForBooking)));
                    return false;
                }
                if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wCoordinator))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingTour, " " + Lang.wCoordinator)));
                    return false;
                } else if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wUser))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingTour, " " + Lang.wUser)));
                    return false;
                } else if (PaymentMethod == "PR" && BookingResult.wProgramCentreRid <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingFerry, " " + Lang.wProgramID)));
                    return false;
                }
            }

            if (this.PaymentMethod == "PR" && UcStrCounterAndAccountVM.UcAgentVM1.AgentData?.wAgentCode_Old != this.PRDebitAgentCode) {
                ShowMessage(DialogType.Caution, Lang.msgProgramPayDebitAgentError);
                return false;
            }

            return true;
        }


        private bool BeforeSaveBookingTourResult() {
            string tempStatus = BookingTourResult?.wBookingStatus ?? "P";
            if (tempStatus != "P" && tempStatus != "CL" && tempStatus != "UQ" && tempStatus != "RF") {
                if (string.IsNullOrWhiteSpace(BookingTourResult.wRegion)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingTour, " " + Lang.wRegion)));
                    return false;
                } else if ((string.IsNullOrEmpty(PaymentMethod) || PaymentMethod.Trim() == "")) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgPaymentMethodError));
                    return false;
                } else if (string.IsNullOrEmpty(BookingTourResult.wOrderNo)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingTour, " " + Lang.wOrderNo)));
                    return false;
                } else if (BookingTourResult.wTravelAgencyRid < 1) {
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
            } else if (BookingTourResult.wStartDt != null && BookingTourResult.wEndtDt != null && BookingTourResult.wStartDt > BookingTourResult.wEndtDt) {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.wBookingTour, " " + Lang.msgStartDateValidation)));
                return false;
            } else if (!UcDebitDateVM.ValidateCancelStatus(BookingTourResult.wBookingStatus, Lang.wBookingTour)) {
                return false;
            }
            if (string.IsNullOrEmpty(BookingTourResult.wOrderNo) || BookingTourResult.wOrderNo.Trim() == "") {
                BookingTourResult.wOrderNo = string.Empty;
            }
            if (BookingTourResult.wTravelAgencyRid < 1)
                BookingTourResult.wTravelAgencyRid = -1;

            if (string.IsNullOrEmpty(BookingTourResult.wCurrCode) || BookingTourResult.wCurrCode.Trim() == "") {
                BookingTourResult.wCurrCode = string.Empty;
            }
            if (string.IsNullOrEmpty(BookingTourResult.wRemark) || BookingTourResult.wRemark.Trim() == "") {
                BookingTourResult.wRemark = string.Empty;
            }
            if (string.IsNullOrEmpty(BookingTourResult.wLang) || BookingTourResult.wLang.Trim() == "") {
                BookingTourResult.wLang = string.Empty;
            }
            if (string.IsNullOrWhiteSpace(ReceiptNo)) {
                BookingTourResult.wReceiptNo = string.Empty;
            } else {
                BookingTourResult.wReceiptNo = ReceiptNo;
            }
            if (string.IsNullOrEmpty(BookingTourResult.wRegion) || BookingTourResult.wRegion.Trim() == "") {
                BookingTourResult.wRegion = string.Empty;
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

            // Program ID
            if (SelectedProgram == null) {
                if (!string.IsNullOrWhiteSpace(ProgramName)) {
                    SelectedProgram = ProgramLst?.FirstOrDefault(item => item.Title == ProgramName);
                    if (SelectedProgram == null) {
                        ProgramName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgProgramIDError);
                        return false;
                    }
                }
            }

            return true;
        }

        private bool IsVoucherChanged() {
            // Voucher check
            if (VoucherLst == null && __oldVoucherLst == null) {

            } else if (VoucherLst == null && __oldVoucherLst != null) {
                return true;
            } else if (VoucherLst != null && __oldVoucherLst == null) {
                return true;
            } else if (VoucherLst.Count != __oldVoucherLst.Count) {
                return true;
            } else if (VoucherLst.Any(item => item.RowID <= 0)) {
                return true;
            }

            return false;
        }
        #endregion
    }
}