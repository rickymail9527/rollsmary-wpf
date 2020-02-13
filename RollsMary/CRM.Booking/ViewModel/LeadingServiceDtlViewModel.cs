using CRM.Booking.BookingReceipt;
using CRM.Booking.BookingService;
using CRM.Booking.Helper;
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
using RollsMary.Share.Helper;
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
    public class LeadingServiceDtlViewModel : BookingBase {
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
                __ucAdditionalExpensesLstVM.PropertyChanged -= UcAdditionalExpensesLstVM_PropertyChanged;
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

            if (__ucCashTransferVM != null) {
                __ucCashTransferVM.PropertyChanged -= UcCashTransferVM_PropertyChanged;
                __ucCashTransferVM.Cleanup();
                __ucCashTransferVM = null;
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<LeadingServiceDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private string __oldBookingStatus = "P"; // 订单Get到数据后，Save后的状态，Save时此值需要回传，除了LoadBookingFerryDataCallback，其他地方禁止设置此值 

        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __originalBookingStatus = string.Empty;

        private IBookingRepository __repository;

        private decimal? __oldDepositAmt;
        private GetBookingResult __oldBookingResult;
        private GetBookingLeadingByBookingRidResult __oldBookingLeadingResult;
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

        private GetBookingResult __bookingResult;
        public GetBookingResult BookingResult {
            get { return __bookingResult ?? (__bookingResult = new GetBookingResult()); }
            set { Set(() => BookingResult, ref __bookingResult, value); }
        }

        private GetBookingLeadingByBookingRidResult __bookingLeadingResult;
        public GetBookingLeadingByBookingRidResult BookingLeadingResult {
            get { return __bookingLeadingResult ?? (__bookingLeadingResult = new GetBookingLeadingByBookingRidResult { wRegion = "MNL", wStartDt = DateTime.Now }); }
            set { Set(() => BookingLeadingResult, ref __bookingLeadingResult, value); }
        }

        private GetDocumentByRefTable_ShareRt __getDocumentByRefTableRt;
        public GetDocumentByRefTable_ShareRt GetDocumentByRefTableRt {
            get { return __getDocumentByRefTableRt ?? (__getDocumentByRefTableRt = UcDocumentLstVM.GetDocumentByRefTableRt); }
        }

        private GetTaskSheetLst_Base_ShareRt __taskSheetLstRt;
        public GetTaskSheetLst_Base_ShareRt TaskSheetLstRt {
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstVM.TaskSheetLstRt); }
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

        private bool __isAdditionaEnable = true;
        public bool IsAdditionaEnable {
            get { return __isAdditionaEnable; }
            set { Set(() => IsAdditionaEnable, ref __isAdditionaEnable, value); }
        }

        private bool __isBookingEnable = true;
        public bool IsBookingEnable {
            get { return __isBookingEnable; }
            set { Set(() => IsBookingEnable, ref __isBookingEnable, value); }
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

        private bool __isCounterViewEnable = true;
        public bool IsCounterViewEnable {
            get { return __isCounterViewEnable; }
            set { Set(() => IsCounterViewEnable, ref __isCounterViewEnable, value); }
        }

        private bool __isUpdatingText;
        public bool IsUpdatingText {
            get { return __isUpdatingText; }
            set { Set(() => IsUpdatingText, ref __isUpdatingText, value); }
        }

        private bool __isBookingCompleted = true;
        public bool IsBookingCompleted {
            get { return __isBookingCompleted; }
            set { Set(() => IsBookingCompleted, ref __isBookingCompleted, value); }
        }

        private bool __isProgramIDEnabled;
        public bool IsProgramIDEnabled {
            get { return __isProgramIDEnabled; }
            set { Set(() => IsProgramIDEnabled, ref __isProgramIDEnabled, value); }
        }

        private decimal? __totalAmount = 0;
        public decimal? TotalAmount {
            get { return __totalAmount; }
            set {
                Set(() => TotalAmount, ref __totalAmount, value);
                SetExpAmt();
            }
        }

        private Option __selectedRegion;
        public Option SelectedRegion {
            get { return __selectedRegion; }
            set {
                Set(() => SelectedRegion, ref __selectedRegion, value);
                if (BookingLeadingResult != null) {
                    BookingLeadingResult.wRegion = value != null ? value.Key : string.Empty;
                }
            }
        }

        private Option __selectedSupplier;
        public Option SelectedSupplier {
            get { return __selectedSupplier; }
            set {
                Set(() => SelectedSupplier, ref __selectedSupplier, value);
                if (BookingLeadingResult != null) {
                    if (value != null) { BookingLeadingResult.wTravelAgencyRid = long.Parse(value.Key); }
                }
            }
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

        private string __selectedGiftReasonCd = "";
        public string SelectedGiftReasonCd {
            get { return __selectedGiftReasonCd; }
            set { Set(() => SelectedGiftReasonCd, ref __selectedGiftReasonCd, value); }
        }

        private string __supplierText;
        public string SupplierText {
            get { return __supplierText; }
            set { Set(() => SupplierText, ref __supplierText, value); }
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
        #endregion

        #region ICOMMAND
        private ICommand __copyBookingCommand;
        public ICommand CopyBookingCommand {
            get { return __copyBookingCommand ?? (__copyBookingCommand = new RelayCommand<object>((param) => CopyBooking(param))); }
        }

        private ICommand __openRelatedCashTransferCommand;
        public ICommand OpenRelatedCashTransferCommand {
            get { return __openRelatedCashTransferCommand ?? (__openRelatedCashTransferCommand = new RelayCommand(() => OpenRelatedCashTransfer())); }
        }
        #endregion

        #region CONSTRUCTOR
        public LeadingServiceDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE FUNCTIONS
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.LEADINGSERVICEDTL;
            ModuleTitle = "LEADINGSERVICEDTL";
            TitleName = Lang.typeLEADINGSERVICEDTL_Core;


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

            __oldBookingResult = new GetBookingResult();
            __oldBookingLeadingResult = new GetBookingLeadingByBookingRidResult();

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

            if (ParamIn.bPageActionType?.ToString() == "LeadingServiceTravelPackage") {
                if (ParamIn.bActionType == ActionType.INSERT) {
                    SetDefaultValueForTravelPkg();

                    var _travelPkg = ParamIn.bData as ActionBookingTravelPkgRt;
                    if (_travelPkg != null) {
                        UcTravelPackageVM.wTravePkgRid = _travelPkg.pBookingTravelPkgResult.RowID.ToString();
                        BookingResult.wTravePkgRid = _travelPkg.pBookingTravelPkgResult.RowID;
                        await UpdateBookingDetailByTravelPkg(_travelPkg);

                        PaymentMethod = "DA";
                        BookingLeadingResult.wPaymentMethod = "DA";
                        BookingLeadingResult.wCurrCode = "HKD";
                    }
                }
            } else {
                UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
                UcStrCounterAndAccountVM.IsUpdate = false;
                UcStrCounterAndAccountVM.LoadData(false);
                UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

                if (ParamIn.bActionType == ActionType.INSERT) {
                    UcStrCounterAndAccountVM.IsEnable = true;
                    UcStrCounterAndAccountVM.IsUser = true;

                    UcDebitDateVM.IsEnable = true;
                    UcDebitDateVM.wExpenseDateTime = DateTime.Now;

                    PaymentMethod = "DA";
                    BookingLeadingResult.wPaymentMethod = "DA";
                    BookingLeadingResult.wCurrCode = "HKD";
                } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    //如果該條record是昨天createb，按金 = 0 ,訂單 = 處理中，按金日期= 昨天的日期，但今天再開的時候，就要自動update至今天的日期
                    if (BookingResult.wDepositAmt == 0 && BookingLeadingResult.wBookingStatus == "P") {
                        BookingResult.wDepositDebitDt = DateTime.Now.Date;
                    }

                    await UpdateBookingData();
                    UpdateBookingLeadingData();

                    GetDocumentByRefTableRt.pRefRID = BookingLeadingResult.wBookingRid;
                    GetDocumentByRefTableRt.pRefTable = "eBooking";

                    IsVisAddMode = Visibility.Visible;
                    TaskSheetLstRt.pRelatedRid = BookingResult.RowID;
                    TaskSheetLstRt.pRelatedType = "eBooking";
                } else if (ParamIn.bActionType.Equals(ActionType.COPY)) {
                    UcStrCounterAndAccountVM.IsEnable = true;
                    UcDebitDateVM.IsEnable = true;

                    var actionBooking = ParamIn.bData as ActionBookingLeadingRt;
                    var _bookingResult = new GetBookingResult();
                    var _bookingLeadingResult = new GetBookingLeadingByBookingRidResult();
                    RollsMary.Share.Utils.CopyClassProperties(actionBooking.pBookingResult, ref _bookingResult);
                    RollsMary.Share.Utils.CopyClassProperties(actionBooking.pBookingLeadingResult, ref _bookingLeadingResult);
                    BookingResult = _bookingResult;
                    BookingLeadingResult = _bookingLeadingResult;

                    await UpdateBookingData();
                    UpdateBookingLeadingData();

                    UcStrCounterAndAccountVM.IsEnable = true;
                    UcDebitDateVM.IsEnable = true;
                    UcDebitDateVM.wDebitDate = DateTime.Now.Date;
                    UcDebitDateVM.wExpenseDateTime = DateTime.Now;
                    UcDebitDateVM.UcUpdatedbyVM.IsShow = false;

                    // Copy時不能有狀態，否則確認消費Button就會看得見（必須要保證保存一次之後才能確認）
                    BookingLeadingResult.wBookingStatus = string.Empty;

                    ParamIn.bActionType = ActionType.INSERT;
                }
            }

            if (!string.IsNullOrWhiteSpace(BookingLeadingResult.wRegion) && RegionLst?.Count > 0) {
                if (RegionLst.FirstOrDefault(x => x.Key == BookingLeadingResult.wRegion) != null)
                    IsUpdatingText = true;

                SelectedRegion = RegionLst.FirstOrDefault(x => x.Key == BookingLeadingResult.wRegion);
            }

            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete && new[] { "P", "A", "I" }.Contains(BookingLeadingResult.wBookingStatus));

            if (ParamIn != null) {
                this.PageActionType = ParamIn.bActionType;
                UcStrCounterAndAccountVM.PageActionType = this.PageActionType;
            }

            if (PaymentMethod == "DC" && UcCashTransferVM?.CashTransferLst_UserControlData?.Count > 0)
                IsPaymentMethod_DC = false;

            // 使用戶口Program Setting
            if (BookingLeadingResult.wPaymentMethod == "PR") {
                await this.LoadProgramLst(BookingResult.wReqAgentCodeIn);
            }

            if (BookingResult.wProgramCentreRid > 0) {
                SelectedProgram = ProgramLst?.FirstOrDefault(item => item.Key == BookingResult.wProgramCentreRid.ToString());
            }


            if (BookingLeadingResult.wTravelAgencyRid > 0) {
                var _supplierlst = CRM.Share.Global.OptionLst.TravelAgencyList.GetLeadingTravelAgencyLst(true);
                SelectedSupplier = _supplierlst.FirstOrDefault(x => x.Key == BookingLeadingResult.wTravelAgencyRid.ToString());
            }

            // SMS keep status for checking
            __originalBookingStatus = BookingLeadingResult.wBookingStatus;
            __oldDepositAmt = BookingResult.wDepositAmt;
            __oldBookingResult = (GetBookingResult)RollsMary.Share.Utils.CloneObject(BookingResult);
            __oldBookingLeadingResult = (GetBookingLeadingByBookingRidResult)RollsMary.Share.Utils.CloneObject(BookingLeadingResult);

            base.Preload();

            UcStrCounterAndAccountVM.IsInitState = false;
            UcTravelPackageVM.IsInitState = false;
            this.IsBusy = false;
        }

        protected override void PreCheckUpdateActionBar() {
            if (BookingLeadingResult != null) {
                /*------- Status Management Comman Code Started ----*/
                TypeOfBooking = BookingType.LEADINGSERVICE;
                BookingStatus = BookingLeadingResult.wBookingStatus;
                UpdateActionBarStausButtonHandler();
                /*------- Status Management Comman Code Ended ----*/

                LockUnLockFields(BookingLeadingResult.wBookingStatus);

                if (BookingLeadingResult.wBookingStatus?.ToUpper() == "RF")
                    UcDebitDateVM.IsEnableCancelDebitDate = false;
            }

            base.PreCheckUpdateActionBar();
        }

        public override bool Before_SaveCommand() {
            string _bookingStatus = BookingLeadingResult.wBookingStatus ?? "P";
            if (_bookingStatus == "C" && __oldDepositAmt > 0
                && Convert.ToDateTime(UcDebitDateVM.wDebitDate).Date != Convert.ToDateTime(UcStrCounterAndAccountVM.wDepositDebitDate).Date) {
                if (MessageBox.Show(Lang.msg_DifferenceDates_IsSave, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                    return false;
                }
            }

            if (!BeforeSaveBookingResult()) {
                return false;
            } else if (!BeforeSaveBookingLeadingResult()) {
                return false;
            }

            ShowAddionalExpInProgressMsg(true);

            return base.Before_SaveCommand();
        }

        public override async void Run_SaveCommand() {
            if (BookingResult != null && BookingLeadingResult != null && !this.IsBusy) {
                var hasError = await SaveBookingResult(base.UpdateUserRid.GetValueOrDefault(0));
                if (!hasError) {
                    this.PreCheckUpdateActionBar();
                    base.Run_SaveCommand();
                }
            }
        }

        public override void Run_CancelCommand() {
            BookingLeadingResult.wBookingStatus = "CL";
            UcDebitDateVM.Status = BookingLeadingResult.wBookingStatus;
            UcDebitDateVM.IsDebitDateEnable = false;
            UcDebitDateVM.IsExpenseDateEnable = true;
            UcDebitDateVM.wCancelDate = DateTime.Now.Date;
            UcDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
            UcDebitDateVM.IsCancelReasonEnable = true;
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            UcDebitDateVM.IsCancelDebitVisible = false;
            UcDebitDateVM.IsCancelVisible = true;
        }

        public override async void Run_UnqualifiedCommand() {
            //取消按金的日期 不可早於 確認該筆按金時的日期
            if (__oldBookingResult != null && __oldBookingResult.wDepositAmt > 0 &&
                (Convert.ToDateTime(UcDebitDateVM.wDebitDate).Date < __oldBookingResult.wDepositDebitDt.Date)) {
                ShowMessage(DialogType.Caution, Lang.msgCancelDepositError);
                return;
            }

            if (this.BookingResult?.RowID > 0) {
                var result = new GetUnqualifiedResult() {
                    wAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount,
                    wBookingRid = this.BookingResult.RowID,
                    wBookingType = "eBooking"
                };

                ModelBase _param = new ModelBase() { bData = result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.LEADINGSERVICEDTL };
                CreatePopup(typeof(UnqualifiedDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                if (_param.bRefNo == "UNQUILIFED" && _param.bRowID > 0) {
                    Set_CommandEnable(CommandLst.Ext1Command, false);
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                    Set_CommandEnable(CommandLst.Ext3Command, false);

                    BookingLeadingResult.wUnqualifiedRid = _param.bRowID;
                    BookingLeadingResult.wBookingStatus = "UQ";
                    UcDebitDateVM.Status = BookingLeadingResult.wBookingStatus;
                    UcDebitDateVM.IsDebitDateEnable = false;
                    UcDebitDateVM.IsExpenseDateEnable = true;
                    UcStrCounterAndAccountVM.wDepositAmt = 0;
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    UcDebitDateVM.IsOtherReasonVisible = false;
                    UcDebitDateVM.IsCancelVisible = false;

                    result = _param.bData as GetUnqualifiedResult;
                    if (result?.wUpdBy > 0) {
                        // Update this.BookingResult
                        this.SetBookingResult();
                        // Save Result
                        var hasError = await this.SaveBookingResult(result.wUpdBy);
                        if (!hasError) {
                            this.PreCheckUpdateActionBar();
                            base.Run_SaveCommand();
                        }
                    }
                }
            }
        }

        public override void Run_ConfirmPaymentCommand() {
            string _oldBookingStatus = BookingLeadingResult.wBookingStatus;
            BookingLeadingResult.wBookingStatus = "C";

            if (!BeforeSaveBookingResult() || !BeforeSaveBookingLeadingResult()) {
                BookingLeadingResult.wBookingStatus = _oldBookingStatus;
                return;
            }

            //取消按金金額
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            UcDebitDateVM.IsOtherReasonVisible = false;
            UcDebitDateVM.IsCancelVisible = false;
        }

        public override void Run_RefundCommand() {
            BookingLeadingResult.wBookingStatus = "RF";
            UcDebitDateVM.Status = BookingLeadingResult.wBookingStatus;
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
                if (__oldBookingLeadingResult != null) {
                    if (__oldBookingLeadingResult.wOrderNo != BookingLeadingResult.wOrderNo ||
                       __oldBookingLeadingResult.wLang != BookingLeadingResult.wLang ||
                       __oldBookingLeadingResult.wNoofPolice != BookingLeadingResult.wNoofPolice ||
                       __oldBookingLeadingResult.wStartDt != BookingLeadingResult.wStartDt ||
                       __oldBookingLeadingResult.wTotalCost != BookingLeadingResult.wTotalCost ||
                       __oldBookingLeadingResult.wRemark != BookingLeadingResult.wRemark ||
                       __oldBookingLeadingResult.wUseBlackCard != BookingLeadingResult.wUseBlackCard ||
                       __oldBookingLeadingResult.wBookingStatus != BookingLeadingResult.wBookingStatus)
                        IsDirty = true;
                }
            }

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
            }
        }

        #region Booking Receipt
        protected override long? BookingRefRid => this.BookingLeadingResult?.wBookingRid;

        protected override GetBookingReceiptRt GetBookingReceiptRt() {
            return new GetBookingReceiptRt {
                FunctionCd = this.FunctionCd,
                CustomerName = this.UcStrCounterAndAccountVM.wOwnerName,
                CustomerPhone = this.UcStrCounterAndAccountVM.wOwnerAuthTelephone,
                CreateUsrName = this.BookingLeadingResult.wCreatedByCName,
                ReceitNo = this.BookingLeadingResult.wRefNo, //發票單號為eBooking.wRefNo
                CurrencyType = this.BookingLeadingResult.wCurrCode,
                PayMethod = this.PaymentMethodLst.FirstOrDefault(item => item.Key == this.PaymentMethod)?.Title?.Replace($"{this.PaymentMethod} - ", ""),
                Bookings = new BookingRt[] {
                    new BookingRt {
                        BookingRid = this.BookingRefRid,
                        BookingRefNo = this.BookingLeadingResult.wRefNo,
                        BookingType = Lang.typeLEADINGSERVICE_Core,
                        UnitPrice = this.TotalAmount,
                        Quantity = 1,
                        DebitDate = this.UcDebitDateVM.wDebitDate,
                        Contents = new BookingLeadingServiceInfo[] {
                            new BookingLeadingServiceInfo {
                                Region = this.SelectedRegion?.Title.Replace($"{this.SelectedRegion.Key} - ", "") + Lang.wBookingLeadingService,
                                NoOfPolice = this.BookingLeadingResult.wNoofPolice
                            }
                        }
                    }
                }
            };
        }
        #endregion
        #endregion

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

        private void UcStrCounterAndAccountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcStrCounterAndAccountViewModel" + "_" + e.PropertyName);
        }

        private void UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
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
                    if (BookingLeadingResult.wBookingStatus.IsNull("P") == "P" && !UcTravelPackageVM.IsInitState) {
                        if (UcTravelPackageVM.IsUseTravelPackage) {
                            PaymentMethod = "TP";
                            BookingLeadingResult.wExpenseAmt = 0;
                        } else if (PaymentMethod == "TP") {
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
        #endregion

        #region Load DropDown
        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _regionLst = null;
                ObservableCollection<Option> _languageLst = null;
                ObservableCollection<Option> _paymentMethodLst = null;
                ObservableCollection<Option> _giftReasonLst = null;
                ObservableCollection<Option> _supplierLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => this.LoadProgramAgentLst(),
                        () => _regionLst = Utils.GetLookupList("REGION"),
                        () => _languageLst = Utils.GetLookupList("SPEAK_LANG"),
                        () => _paymentMethodLst = Utils.GetLookupList("PAYMENT_TYPE"),
                        () => _giftReasonLst = Utils.GetLookupList(CRMConstant.GiftReason),
                        () => _supplierLst = CRM.Share.Global.OptionLst.TravelAgencyList.GetLeadingTravelAgencyLst(false));
                });

                RegionLst = _regionLst;
                LanguageLst = _languageLst;
                PaymentMethodLst = new ObservableCollection<Option>(_paymentMethodLst.Foreach(item => item.IsEnabled = item.Key != "PR"));
                GiftReasonLst = _giftReasonLst;
                SupplierLst = _supplierLst;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wBookingLeadingService, ParamIn.bActionType.ToString(), e.Message));
            }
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
                    GetBookingLeadingByBookingRidRp _leadingRp = null;

                    await Task.Run(() => {
                        Parallel.Invoke(
                            () => _bookingRp = LoadBookingData(pBookingRid),
                            () => _leadingRp = LoadLeadingServiceData(pBookingRid));
                    });

                    if (!hasError)
                        hasError = this.LoadBookingDataCallback(_bookingRp);

                    if (!hasError)
                        hasError = this.LoadLeadingServiceDataCallback(_leadingRp);

                    // load eBooking、eBookingLeading失敗，不再load其他數據
                    if (!hasError)
                        await this.LoadBookingRelatedData(pBookingRid);
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wBookingLeadingService, ParamIn.bActionType.ToString(), e.Message));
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

        private GetBookingLeadingByBookingRidRp LoadLeadingServiceData(long pBookingRid) {
            var _rt = new GetBookingLeadingByBookingRidRt() {
                pBookingRid = pBookingRid,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetBookingLeadingByBookingRid(_rt);
        }

        private bool LoadLeadingServiceDataCallback(GetBookingLeadingByBookingRidRp _rp) {
            bool hasError = true;
            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        BookingLeadingResult = _rp.wLst.First(); // eBookingLeading Record

                        this.__oldBookingStatus = BookingLeadingResult.wBookingStatus; // 唯一设置此值的地方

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
            GetAdditionalExpenseByBookingRidRp _addExpRp = null;

            await Task.Run(() => _addExpRp = LoadAdditionalExpenseData(pBookingRid));

            this.LoadAdditionalExpenseDataCallback(_addExpRp);

            this.LoadBookingRelatedExpTran(pBookingRid);
            this.LoadCashTransfer(pBookingRid);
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
                        wIsUseBlackCard = item.wIsUseBlackCard,
                        wCost = item.wCost,
                        wCrtBy = item.wCrtBy,
                        wCrtDt = item.wCrtDt,
                        wCurrcode = item.wCurrcode,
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
                        wAgentCode_Display = item.wDebitAccount,
                        wAgentCodeIn = item.wAgentCodeIn,
                        wCreatedByCName = item.wCreatedByCName,
                        wUpdByCName = item.wUpdByCName,
                        wSpaRid = item.wSpaRid <= 0 ? -1 : item.wSpaRid,
                        wRestaurantRid = item.wRestaurantRid <= 0 ? -1 : item.wRestaurantRid,
                        wOtherReason = item.wOtherReason.IsNull(string.Empty),
                        wTravelAgencyRid = item.wTravelAgencyRid <= 0 ? -1 : item.wTravelAgencyRid,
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
        #endregion

        #region Save Booking
        private async Task<bool> SaveBookingResult(long pUpdBy) {
            bool hasError = true;

            if (!this.IsBusy) {
                try {
                    // 如果沒有經手人，拋出異常
                    if (pUpdBy <= 0)
                        throw new ArgumentException(Lang.global_msgMissActionCode);

                    this.IsBusy = true;

                    var _rt = new ActionBookingLeadingRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bNonceToken = __nonceGuid,
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };

                    _rt.pBookingResult = this.SetBookingResult(BookingLeadingResult.wBookingStatus, pUpdBy);
                    _rt.pBookingLeadingResult = this.SetBookingLeadingResult(BookingLeadingResult.wBookingStatus, pUpdBy);

                    //获取扣數櫃台的
                    _rt.pBookingLeadingResult.wCurrCode = this.GetDebitCounterCurrrCode(BookingResult.wDebitCounterRid);

                    this.SetDefualtValue(_rt);

                    var _rp = await Task.Factory.StartNew(() => __repository.ActionBookingLeading(_rt, ParamIn.bActionType));

                    if (_rp.msg != "OK") {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Details", ParamIn.bActionType.ToString(), _rp.msg));
                    } else {
                        hasError = false;

                        var pBookingRid = _rp.wBookingRid;

                        if (pBookingRid > 0) {//For Insert case need to update the bookingid values, while updating it is not required
                            IsInitState = true;

                            await this.LoadData(pBookingRid);
                            await UpdateBookingData();
                            PaymentMethod = BookingLeadingResult.wPaymentMethod;

                            IsVisAddMode = Visibility.Visible;
                            TaskSheetLstRt.pRelatedRid = pBookingRid;
                            TaskSheetLstRt.pRelatedType = "eBooking";

                            GetDocumentByRefTableRt.pRefRID = pBookingRid;
                            GetDocumentByRefTableRt.pRefTable = "eBooking";

                            // Booking Related Expenses Transaction
                            UcBookingRelatedExpTranVM.BookingRid = pBookingRid;
                            UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                            UcBookingRelatedExpTranVM.Status = 'A';
                            UcBookingRelatedExpTranVM.LoadData();

                            UcCashTransferVM.BookingRid = pBookingRid;
                            await UcCashTransferVM.LoadData();

                            __oldDepositAmt = BookingResult?.wDepositAmt;
                            __oldBookingResult = (GetBookingResult)RollsMary.Share.Utils.CloneObject(BookingResult);
                            __oldBookingLeadingResult = (GetBookingLeadingByBookingRidResult)RollsMary.Share.Utils.CloneObject(BookingLeadingResult);

                            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete && new[] { "P", "A", "I" }.Contains(BookingLeadingResult.wBookingStatus));

                            ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);

                            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                                ParamIn.bActionType = ActionType.UPDATE;
                                __originalBookingStatus = BookingLeadingResult.wBookingStatus;
                            }

                            this.IsInitState = false;
                            this.IsDirty = false;

                            // Send SMS
                            //----------------------------------------------------------------------------------------------------
                            if (ParamIn.bActionType != ActionType.INSERT) {
                                if (BookingLeadingResult.wBookingStatus != __originalBookingStatus && (
                                    BookingLeadingResult.wBookingStatus == "C" || BookingLeadingResult.wBookingStatus == "RF")) {
                                    string _smsType = "";

                                    if (BookingLeadingResult.wBookingStatus == "C")
                                        _smsType = SMSTemplateType.SMS_CRM_LEADINGBOOKING;
                                    else if (BookingLeadingResult.wBookingStatus == "RF")
                                        _smsType = SMSTemplateType.SMS_CRM_LEADINGBOOKING_REFUND;

                                    try {
                                        CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                                            bPageActionType = _smsType,
                                            bRowID = pBookingRid,
                                            bRefNo = "SMS_CRM_LEADINGBOOKING",
                                            bGuid = __nonceGuid
                                        }, true);
                                        __originalBookingStatus = BookingLeadingResult.wBookingStatus;
                                    } catch (Exception ex) {
                                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), ex.Message));
                                    }
                                }
                            }
                        }
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Leading", ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    IsBusy = false;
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
                wAsstBooker = BookingResult.wAsstBooker,
                wAssBookerTel = BookingResult.wAssBookerTel,
                wApprovalAgentCodeIn = BookingResult.wApprovalAgentCodeIn,
                wDebitDt = UcDebitDateVM.wDebitDate.Value,
                wDebitDate = UcDebitDateVM.wDebitDate?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE),
                wExpDt = UcDebitDateVM.wExpenseDateTime.Value,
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

        private GetBookingLeadingResult SetBookingLeadingResult(string pBookingStatus, long pUpdBy) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            return new GetBookingLeadingResult {
                RowID = BookingLeadingResult.RowID,
                wBookingRid = BookingLeadingResult.wBookingRid,
                wRegion = BookingLeadingResult.wRegion,
                wTravelAgencyRid = BookingLeadingResult.wTravelAgencyRid,
                wLang = BookingLeadingResult.wLang.IsNull(string.Empty),
                wOrderNo = BookingLeadingResult.wOrderNo,
                wNoofPolice = BookingLeadingResult.wNoofPolice,
                wCurrCode = BookingLeadingResult.wCurrCode,
                wPaymentMethod = PaymentMethod,
                wReceiptNo = ReceiptNo.IsNull(string.Empty),
                wExpenseAmt = BookingLeadingResult.wExpenseAmt,
                wTotalAmt = this.TotalAmount.GetValueOrDefault(),
                wTotalCost = BookingLeadingResult.wTotalCost,
                wRemark = BookingLeadingResult.wRemark,
                wAdditionalExp = BookingLeadingResult.wAdditionalExp,
                wUseBlackCard = BookingLeadingResult.wUseBlackCard == 'Y' ? 'Y' : 'N',
                wStartDt = BookingLeadingResult.wStartDt,
                wStartDateTime = BookingLeadingResult.wStartDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME),
                wStatus = 'A',
                wSeqNo = 1,
                wUnqualifiedRid = BookingLeadingResult.wUnqualifiedRid,
                wBookingStatus = pBookingStatus,
                wOldBookingStatus = this.__oldBookingStatus, // 返回此值用来判断订单是否被其他用户做了状态转换操作（确认消费等）
                wCrtBy = BookingLeadingResult.RowID > 0 ? BookingLeadingResult.wCrtBy : pUpdBy,
                wCrtDt = BookingLeadingResult.RowID > 0 ? BookingLeadingResult.wCrtDt : RollsMary.Share.Utils.Now,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
            };
        }

        public void SetDefualtValue(ActionBookingLeadingRt rt) {
            string _bookingStatus = rt.pBookingLeadingResult.wBookingStatus.IsNull("P");

            if (_bookingStatus == "P" || _bookingStatus == "CL" || _bookingStatus == "UQ" || _bookingStatus == "RF") {
                rt.pBookingResult.wReqDepartment = rt.pBookingResult.wReqDepartment.IsNull("0");
                rt.pBookingLeadingResult.wPaymentMethod = rt.pBookingLeadingResult.wPaymentMethod.IsNull("DA");
                rt.pBookingLeadingResult.wOrderNo = rt.pBookingLeadingResult.wOrderNo.IsNull("0");
                rt.pBookingLeadingResult.wTravelAgencyRid = rt.pBookingLeadingResult.wTravelAgencyRid <= 0 ? 0 : rt.pBookingLeadingResult.wTravelAgencyRid;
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

                var result = __oldBookingLeadingResult;

                var _rt = new ActionBookingLeadingRt() {
                    bActionType = 'D',
                    bNonceToken = __nonceGuid,
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };
                _rt.pBookingResult = SetBookingResult(result, _wUpdBy);
                _rt.pBookingLeadingResult = SetBookingLeadingResult(result, _wUpdBy);

                var _rp = await Task.Run(() => __repository.ActionBookingLeading(_rt, ActionType.DELETE));
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Leading Delete", _rp.msg));
                } else {
                    hasError = false;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Leading Delete", e.Message));
            } finally {
                this.IsBusy = false;
            }

            return hasError;
        }

        private SetBookingResult SetBookingResult(GetBookingLeadingByBookingRidResult result, long pUpdBy) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRid,
                wCancelBy = pUpdBy,
                wUpdBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetBookingLeadingResult SetBookingLeadingResult(GetBookingLeadingByBookingRidResult result, long pUpdBy) {
            return result == null ? null : new GetBookingLeadingResult {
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
        private void CopyBooking(Object pRecord) {
            if (BookingLeadingResult == null || BookingLeadingResult.RowID <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingLeadingFirst);
                return;
            }

            var actionBooking = new ActionBookingLeadingRt() { bIp = LoginInfo.wCurrentIp };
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

            actionBooking.pBookingLeadingResult = new GetBookingLeadingResult {
                RowID = -1,
                wBookingRid = -1,
                wRegion = BookingLeadingResult.wRegion,
                wTravelAgencyRid = BookingLeadingResult.wTravelAgencyRid.Equals(0) ? -1 : BookingLeadingResult.wTravelAgencyRid,
                wLang = BookingLeadingResult.wLang.IsNull(string.Empty),
                wOrderNo = BookingLeadingResult.wOrderNo,
                wNoofPolice = BookingLeadingResult.wNoofPolice,
                wCurrCode = BookingLeadingResult.wCurrCode,
                wPaymentMethod = BookingLeadingResult.wPaymentMethod = PaymentMethod,
                wReceiptNo = ReceiptNo.IsNull(string.Empty),
                wExpenseAmt = BookingLeadingResult.wExpenseAmt,
                wTotalAmt = this.TotalAmount.GetValueOrDefault(),
                wTotalCost = BookingLeadingResult.wTotalCost,
                wRemark = BookingLeadingResult.wRemark,
                wAdditionalExp = 0,
                wUseBlackCard = BookingLeadingResult.wUseBlackCard == 'Y' ? 'Y' : 'N',
                wStartDt = BookingLeadingResult.wStartDt,
                wStatus = 'A',
                wSeqNo = 1,
                wBookingStatus = "P"
            };

            Before_CloseCommand();
            base.Run_CloseCommand();

            ModelBase _param = new ModelBase() { bData = actionBooking, bActionType = ActionType.COPY, bFunctionCd = FunctionCd, bRowID = ParamIn.bRowID };
            CreatePopup(typeof(LeadingServiceDtlView), string.Empty, _param, true, _param.bActionType);
        }
        #endregion

        #region CashTransfer
        private async void AddCashTransfer() {
            if (__oldBookingLeadingResult.wPaymentMethod == PaymentMethod &&
                UcStrCounterAndAccountVM != null &&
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

                if (UcCashTransferVM?.CashTransferLst_UserControlData?.Count() > 0) {
                    ReceiptNo = string.Join(",", UcCashTransferVM.CashTransferLst_UserControlData.Select(obj => obj.wRefNo));
                    IsPaymentMethod_DC = false;
                }
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingLeadingFirst);
            }
        }

        private async void EditCashTransfer(object pRecord) {
            var _result = pRecord as GetCashTransferLst_UserControlResult;
            ModelBase _param = new ModelBase() { bRowID = _result.RowID, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            CreatePopup(typeof(CashTransferDtlView), "", _param, true, ActionType.UPDATE);

            UcCashTransferVM.BookingRid = BookingLeadingResult.wBookingRid;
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
            if (BookingLeadingResult.RowID <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingLeadingFirst);
            } else {
                ModelBase _param = new ModelBase() { bData = Utils.SetAdditionalExpensesServiceCounter(UcStrCounterAndAccountVM, UcDebitDateVM, UcTravelPackageVM.wEventCodeRid), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "AdditionalExpenseDetails";
                _param.bRowID = BookingResult.RowID;
                _param.bMsg = "Leading";
                CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.INSERT, true, false);

                this.LoadAdditionalExpenseDataCallback(await Task.Run(() => LoadAdditionalExpenseData(BookingLeadingResult.wBookingRid)));
            }
        }

        private async void EditAdditonalExpense(object pRecord) {
            var result = pRecord as AdditionalExpensesDetails;

            ModelBase _param = new ModelBase() { bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bPageActionType = "AdditionalExpenseDetails";
            _param.bRowID = result.wBookingRefRid;
            _param.bMsg = "Leading";
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.UPDATE, true, false);

            this.LoadAdditionalExpenseDataCallback(await Task.Run(() => LoadAdditionalExpenseData(BookingLeadingResult.wBookingRid)));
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

                var _rp = await Task.Factory.StartNew(() => __repository.ActionBookingAdditionalExpenses(_rt, result.wBookingRefRid, ActionType.DELETE));
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Additional Expenses Booking", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    this.LoadAdditionalExpenseDataCallback(await Task.Run(() => LoadAdditionalExpenseData(BookingLeadingResult.wBookingRid)));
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
                BookingLeadingResult.wAdditionalExp = _lst.Sum(x => x.wTotalAmt);
            } else {
                BookingLeadingResult.wAdditionalExp = 0;
            }
        }

        // 未完成其他消费数量
        private void ShowAddionalExpInProgressMsg(bool pDisplayMsg = false) {
            var _unCompletedCount = UcAdditionalExpensesLstVM?.AdditionalExpensesList?.Count(x => x.wBookingStatus == "P");
            if (_unCompletedCount > 0) {
                if (pDisplayMsg && BookingLeadingResult.wBookingStatus == "C")
                    ShowMessage(DialogType.Information, string.Format(Lang.Msg_AdditionalExpensesInInProgress, _unCompletedCount));
                else
                    AddionalExpInProgressMsg = string.Format(Lang.Msg_AdditionalExpensesInInProgress, _unCompletedCount);
            } else
                AddionalExpInProgressMsg = string.Empty;
        }
        #endregion

        #region PRIVATE FUNCTIONS
        private async Task UpdateBookingData() {
            if (BookingResult != null) {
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
                UcDebitDateVM.Status = BookingLeadingResult.wBookingStatus;
                UcDebitDateVM.wCancelDate = BookingResult.wCancelDt;
                UcDebitDateVM.wCancelDebitDate = BookingResult.wCancelDebitDt;
                UcDebitDateVM.wCancelReason = BookingResult.wCancelReasonCd;
                UcDebitDateVM.wOtherReason = BookingResult.wOtherReason;
                SelectedGiftReasonCd = BookingResult.wGiftReasonCd;

                //Assign Travel Package Id
                UcTravelPackageVM.IsUseTravelPackage = BookingResult.wUseTravelPkg == 'Y';
                UcTravelPackageVM.wTravePkgRid = BookingResult.wTravePkgRid.ToString();
                UcTravelPackageVM.wEventCodeRid = BookingResult.wEventCodeRid;
                if (UcTravelPackageVM.EventCodeLst?.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0) {
                    UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.FirstOrDefault(x => x.Key == UcTravelPackageVM.wEventCodeRid.ToString());
                }
            }
        }

        private void UpdateBookingLeadingData() {
            PaymentMethod = BookingLeadingResult.wPaymentMethod;
            TotalAmount = BookingLeadingResult.wTotalAmt;
            if (!(string.IsNullOrWhiteSpace(BookingLeadingResult.wReceiptNo)))
                ReceiptNo = BookingLeadingResult.wReceiptNo;
            if (!string.IsNullOrEmpty(BookingLeadingResult.wRegion) && RegionLst?.Count > 0) {
                // Updating the property to display selected text for second time object assignment.
                IsUpdatingText = !IsUpdatingText;
                SelectedRegion = RegionLst.FirstOrDefault(x => x.Key == BookingLeadingResult.wRegion);
            }
            if (!string.IsNullOrEmpty(BookingLeadingResult.wTravelAgencyRid.ToString()) && SupplierLst?.Count > 0) {
                SelectedSupplier = SupplierLst.FirstOrDefault(x => x.Key == BookingLeadingResult.wTravelAgencyRid.ToString());
            }
            UcDebitDateVM.UcUpdatedbyVM.wUpdByCName = BookingLeadingResult.wUpdByCName;
            UcDebitDateVM.UcUpdatedbyVM.wUpdDt = BookingLeadingResult.wUpdDt;
            UcDebitDateVM.UcUpdatedbyVM.wCreateDate = BookingLeadingResult.wCrtDt;
            UcDebitDateVM.UcUpdatedbyVM.wCreatedByCName = BookingLeadingResult.wCreatedByCName;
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
                UcDebitDateVM.wCancelDate = pBookingResult.wCancelDt;
                UcDebitDateVM.wCancelDebitDate = pBookingResult.wCancelDebitDt;
                UcDebitDateVM.wCancelReason = pBookingResult.wCancelReasonCd;
                UcDebitDateVM.wOtherReason = pBookingResult.wOtherReason.IsNull(string.Empty);
            }
        }

        private void SetDefaultValueForTravelPkg() {
            UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
            UcStrCounterAndAccountVM.IsUpdate = false;
            UcStrCounterAndAccountVM.LoadData(false);
            UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

            UcStrCounterAndAccountVM.IsUpdate = false;

            IsEnableBookingDetails = true;
            IsReceiptShow = true;
            UcStrCounterAndAccountVM.IsEnable = true;
            UcDebitDateVM.IsEnable = true;

            UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
            UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
            UcStrCounterAndAccountVM.IsClientReqEnable = true;
            UcStrCounterAndAccountVM.IsDebitClientEnable = true;

            BookingLeadingResult.wCurrCode = "HKD";
            PaymentMethod = "DA";
            UcDebitDateVM.wExpenseDateTime = DateTime.Now;
        }

        private void SetExpAmt() {
            switch (PaymentMethod) {
                case "DA": //Debit in account
                case "ST-CASH": //Sun Travel-Cash
                case "ST-AP": //Sun Travel-Alipay
                case "ST-BT": //Sun Travel-Bank Transfer
                case "ST-CC": //Sun Travel-Credit Card
                case "ST-WC": // Sun Travel-WeChat
                case "PR": //Program
                    BookingLeadingResult.wExpenseAmt = TotalAmount.GetValueOrDefault();
                    break;
                case "GC": //Gifts from company
                    BookingLeadingResult.wExpenseAmt = TotalAmount.GetValueOrDefault();
                    break;
                default:
                    BookingLeadingResult.wExpenseAmt = 0;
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
                IsPaymentMethod_DC = (this.SelectedProgram?.Key).TryParse<long>() <= 0;
                IsProgramIDEnabled = true;
                return;
            }

            if (pBookingStatus.ToLower().Equals("p")) { // In progress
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
                IsReceiptShow = true;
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

                //Debit Date Control
                UcDebitDateVM.IsCancelVisible = false;
                IsProgramIDEnabled = false;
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
                IsAdditionaEnable = false;
                IsBookingEnable = false;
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
                IsReceiptShow = true;
                IsProgramIDEnabled = false;
            }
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
            BookingResult.wBookingType = "LEADING_SERVICE";// booking type is Ferry need to modified with enum or mLookup table

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitStrCounter))
                BookingResult.wDebitCounterRid = Convert.ToInt64(UcStrCounterAndAccountVM.wDebitStrCounter);

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wReqStrCounter))
                BookingResult.wReqCounterRid = Convert.ToInt64(UcStrCounterAndAccountVM.wReqStrCounter);

            BookingResult.wReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested;
            BookingResult.wApprovalAgentCodeIn = UcStrCounterAndAccountVM.wOwnerCode;

            BookingResult.wDebitAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount;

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
            //            BookingResultData.wReqUserRid = Convert.ToInt64(staff.RowID);
            //    }
            //} else {
            //    BookingResultData.wReqUserRid = Convert.ToInt64(UcStrCounterAndAccountVM.wStaffRequested);
            //}

            BookingResult.wReqUserRid = UcStrCounterAndAccountVM.wStaffRequested == "" ? 0 : Convert.ToInt64(UcStrCounterAndAccountVM.wStaffRequested);
            BookingResult.wAsstBooker = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.ComboText) ? string.Empty : UcStrCounterAndAccountVM.ComboText;//UcStrCounterAndAccountVM.ComboText;
            BookingResult.wAssBookerTel = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wAssistantBookerPhn) ? string.Empty : UcStrCounterAndAccountVM.wAssistantBookerPhn;//UcStrCounterAndAccountVM.wAssistantBookerPhn;
                                                                                                                                                                                //BookingResultData.wEventCodeRid = UcStrCounterAndAccountVM.wEventCodeRid;

            BookingResult.wDeptFollwedCd = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDeptFollwedCd) ? string.Empty : UcStrCounterAndAccountVM.wDeptFollwedCd;
            BookingResult.wStaffTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wStaffTelephone) ? string.Empty : UcStrCounterAndAccountVM.wStaffTelephone;
            BookingResult.wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? UcStrCounterAndAccountVM.wStaffFollwedRid : -1;
            BookingResult.wAsstBookerEmail = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wAsstBookerEmail) ? string.Empty : UcStrCounterAndAccountVM.wAsstBookerEmail;
            BookingResult.wOwnerAuthTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wOwnerAuthTelephone) ? string.Empty : UcStrCounterAndAccountVM.wOwnerAuthTelephone;
            BookingResult.wOtherReason = string.Empty;
            BookingResult.wDepositAmt = UcStrCounterAndAccountVM.wDepositAmt;
            BookingResult.wDepositDebitDt = UcStrCounterAndAccountVM.wDepositDebitDate ?? DateTime.Today;
            BookingResult.wGiftReasonCd = SelectedGiftReasonCd;
            BookingResult.wCoordinator = UcStrCounterAndAccountVM.wCoordinator;
            BookingResult.wIsUser = UcStrCounterAndAccountVM.IsUser ? 'Y' : 'N';
            BookingResult.wUser = UcStrCounterAndAccountVM.wUser;
            BookingResult.wProgramCentreRid = (this.SelectedProgram?.Key).TryParse<long>();

            if (UcDebitDateVM.IsEnable) {
                BookingResult.wDebitDt = (DateTime)UcDebitDateVM.wDebitDate;
                BookingResult.wExpDt = (DateTime)UcDebitDateVM.wExpenseDateTime;

                if ((BookingLeadingResult.wBookingStatus == "CL" || BookingLeadingResult.wBookingStatus == "RF")) {
                    BookingResult.wCancelDt = (DateTime)UcDebitDateVM.wCancelDate;
                    BookingResult.wCancelReasonCd = UcDebitDateVM.wCancelReason;
                    BookingResult.wCancelBy = (long)LoginInfo.wUserRid;
                    BookingResult.wOtherReason = UcDebitDateVM.wOtherReason == null ? string.Empty : UcDebitDateVM.wOtherReason;

                    if (BookingLeadingResult.wBookingStatus == "RF") {
                        BookingResult.wCancelDebitDt = UcDebitDateVM.wCancelDebitDate;
                    }
                }
            }
        }

        private bool BeforeSaveBookingResult() {
            if (!ValidateAutoComplete()) return false;

            SetBookingResult();

            if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDebitStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeLEADINGSERVICE_Core, " " + Lang.wDebitServiceCounter)));
                return false;
            } else if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wReqStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeLEADINGSERVICE_Core, " " + Lang.wStrCntRequestedForBooking)));
                return false;
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeLEADINGSERVICE_Core, " " + Lang.wAccountRequest)));
                return false;
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeLEADINGSERVICE_Core, " " + Lang.wDebitAccount)));
                return false;
            }
            //确认消费时要check確認戶主/授權人
            if (BookingLeadingResult?.wBookingStatus == "C" && UcStrCounterAndAccountVM.UcAgentVM.AgentData?.wType == "AGENT" && string.IsNullOrEmpty(UcStrCounterAndAccountVM.cmbOwnerText)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeLEADINGSERVICE_Core, " " + Lang.wAccOwnerAuthorizer)));
                return false;
            }
            string tempStatus = BookingLeadingResult?.wBookingStatus ?? "P";
            if (tempStatus != "P" && tempStatus != "UQ" && tempStatus != "CL" && tempStatus != "RF") {
                if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDepartmentRequested))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeLEADINGSERVICE_Core, " " + Lang.wDepReqForBooking)));
                    return false;
                }
                if ((!((!string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) ? Convert.ToInt64(UcTravelPackageVM.wTravePkgRid) : 0) > 0) && UcTravelPackageVM.IsUseTravelPackage)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeLEADINGSERVICE_Core, " " + Lang.wTravelPackage)));
                    return false;
                }
                if ((PaymentMethod == "GC" || PaymentMethod == "GC0") && tempStatus != "" && UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeLEADINGSERVICE_Core, " " + Lang.wStaffReqForBooking)));
                    return false;
                }
                if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wCoordinator))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeLEADINGSERVICE_Core, " " + Lang.wCoordinator)));
                    return false;
                } else if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wUser))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeLEADINGSERVICE_Core, " " + Lang.wUser)));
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

        private bool BeforeSaveBookingLeadingResult() {
            string tempStatus = BookingLeadingResult?.wBookingStatus ?? "P";
            if (tempStatus != "P" && tempStatus != "CL" && tempStatus != "UQ" && tempStatus != "RF") {
                if (string.IsNullOrWhiteSpace(PaymentMethod)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgPaymentMethodError));
                    return false;
                } else if (!(BookingLeadingResult.wTravelAgencyRid > 0)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingLeadingService, " " + Lang.wSupplier)));
                    return false;
                } else if (string.IsNullOrWhiteSpace(BookingLeadingResult.wOrderNo)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingLeadingService, " " + Lang.wOrderNo)));
                    return false;
                } else if (string.IsNullOrEmpty(BookingLeadingResult.wRegion) || BookingLeadingResult.wRegion.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.wBookingLeadingService, " " + Lang.msgRegionError)));
                    return false;
                } else if (PaymentMethod == "PR" && BookingResult.wProgramCentreRid <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingLeadingService, " " + Lang.wProgramID)));
                    return false;
                }
            }

            if (this.PaymentMethod == "PR" && UcStrCounterAndAccountVM.UcAgentVM1.AgentData?.wAgentCode_Old != this.PRDebitAgentCode) {
                ShowMessage(DialogType.Caution, Lang.msgProgramPayDebitAgentError);
                return false;
            }

            if (BookingLeadingResult.wNoofPolice < 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typePICKUPSERVICE_Core, " " + Lang.wNoOfPolice)));
                return false;
            } else if (TotalAmount < 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingLeadingService, " " + Lang.wTotalAmt)));
                return false;
            } else if (!UcDebitDateVM.ValidateCancelStatus(BookingLeadingResult.wBookingStatus, Lang.wBookingLeadingService)) {
                return false;
            }
            if (string.IsNullOrEmpty(BookingLeadingResult.wRemark) || BookingLeadingResult.wRemark.Trim() == "") {
                BookingLeadingResult.wRemark = string.Empty;
            }
            if (!string.IsNullOrEmpty(SupplierText)) {
                if (SupplierLst != null && SupplierLst.Count > 0) {
                    if (SupplierLst.Where(obj => obj.Title.ToString() == SupplierText.ToString()).FirstOrDefault() == null) {
                        ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.wBookingTour, " " + Lang.msgSupplierError)));
                        return false;
                    }
                }
            }
            if (string.IsNullOrWhiteSpace(BookingLeadingResult.wOrderNo)) {
                BookingLeadingResult.wOrderNo = string.Empty;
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
            // 地區
            if (SelectedRegion == null) {
                if (!string.IsNullOrWhiteSpace(RegionName) && RegionLst?.Count > 0) {
                    if (RegionLst.Count(obj => obj.Title == RegionName) == 0) {
                        RegionName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgRegionError);
                        return false;
                    } else {
                        SelectedRegion = RegionLst.FirstOrDefault(dl => dl.Title == RegionName);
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
        #endregion
    }
}