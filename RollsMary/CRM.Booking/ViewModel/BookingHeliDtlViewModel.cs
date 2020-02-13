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
    public class BookingHeliDtlViewModel : BookingBase {
        #region CLEANUP
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucStrCounterAndAccountVM != null) {
                __ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged -= UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                __ucStrCounterAndAccountVM.Cleanup();
            }

            if (__ucAdditionalExpensesLstVM != null) {
                __ucAdditionalExpensesLstVM.Cleanup();
            }

            if (__ucDebitDateVM != null) {
                __ucDebitDateVM.Cleanup();
            }

            if (__ucTaskSheetLstVM != null) {
                __ucTaskSheetLstVM.Cleanup();
            }

            if (__ucTravelPackageVM != null) {
                __ucTravelPackageVM.Cleanup();
            }

            if (__ucDocumentLstVM != null) {
                __ucDocumentLstVM.Cleanup();
            }

            if (__ucCashTransferVM != null) {
                __ucCashTransferVM.Cleanup();
            }

            if (__ucBookingRelatedExpTranLstVM != null) {
                __ucBookingRelatedExpTranLstVM.Cleanup();
            }

            if (__ucBookingRelatedExpTranLstVM != null) {
                __ucBookingRelatedExpTranLstVM.Cleanup();
            }

            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BookingHeliDtlViewModel>(TypeKey);
            /******************************************************/
        }
        #endregion

        #region FIELDS
        private string __oldBookingStatus = "P"; // 订单Get到数据后，Save后的状态，Save时此值需要回传，除了LoadBookingVisaDataCallback，其他地方禁止设置此值 

        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __originalBookingStatus = string.Empty;

        private bool __isChangeOrderForSMS = false;
        // Change Order
        private bool __isPassengerCO = false;
        // Refund
        private bool __isPassengerRF = false;

        // 更改行程客戶
        private string __personRidCO = string.Empty;
        // 退款客戶
        private string __personRidRF = string.Empty;

        private IBookingRepository __repository;

        private GetBookingResult __oldBookingResult;
        private GetBookingHeliByBookingRidResult __oldBookingHeliResult;
        private List<SeteVoucherResult> __oldVoucherLst;
        private List<GetPassengerByBookingRidResult> __oldPassengerLst;

        private List<SetPassengerTravelDocResult> __setPassengerTravelDocLst;

        // 機票設定成本、價格
        private GetPriceCostAndHandlingFeeResult __heliPriceCostAndHandlingFeeResult;
        // 乘客退款操作
        public List<AirTicketChangeModel> __changePassengerActionLst = new List<AirTicketChangeModel>();
        private ReadOnlyCollection<GetProgramAgentLstResult> __programAgentLst;
        #endregion

        #region PROPERTY
        private UcStrCounterAndAccountViewModel __ucStrCounterAndAccountVM;
        public UcStrCounterAndAccountViewModel UcStrCounterAndAccountVM {
            get {
                if (__ucStrCounterAndAccountVM == null) {
                    __ucStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Visible, false, false);
                    __ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged += UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                }

                return __ucStrCounterAndAccountVM;
            }
        }

        private UcTaskSheetLstViewModel __ucTaskSheetLstVM;
        public UcTaskSheetLstViewModel UcTaskSheetLstVM {
            get { return __ucTaskSheetLstVM ?? (__ucTaskSheetLstVM = new UcTaskSheetLstViewModel()); }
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
            get { return __ucBookingRelatedExpTranLstVM ?? (__ucBookingRelatedExpTranLstVM = new UcBookingRelatedExpTranLstViewModel()); }
        }

        private UcCashTransferViewModel __ucCashTransferVM;
        public UcCashTransferViewModel UcCashTransferVM {
            get {
                if (__ucCashTransferVM == null) {
                    __ucCashTransferVM = new UcCashTransferViewModel();
                    __ucCashTransferVM.AddCashTransferCmd = new RelayCommand(AddCashTransfer);
                    __ucCashTransferVM.EditCashTransferCmd = new RelayCommand<object>(EditCashTransfer);
                }

                return __ucCashTransferVM;
            }
        }

        private UcDebitDateViewModel __ucDebitDateVM;
        public UcDebitDateViewModel UcDebitDateVM {
            get { return __ucDebitDateVM ?? (__ucDebitDateVM = new UcDebitDateViewModel()); }
        }

        private UcDocumentLstViewModel __ucDocumentLstVM;
        public UcDocumentLstViewModel UcDocumentLstVM {
            get { return __ucDocumentLstVM ?? (__ucDocumentLstVM = new UcDocumentLstViewModel()); }
        }

        private GetBookingResult __bookingResult;
        public GetBookingResult BookingResult {
            get { return __bookingResult ?? (__bookingResult = new GetBookingResult()); }
            set { Set(() => BookingResult, ref __bookingResult, value); }
        }

        private GetBookingHeliByBookingRidResult __bookingHeliResult;
        public GetBookingHeliByBookingRidResult BookingHeliResult {
            get { return __bookingHeliResult ?? (__bookingHeliResult = new GetBookingHeliByBookingRidResult()); }
            set { Set(() => BookingHeliResult, ref __bookingHeliResult, value); }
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

        private GetDocumentByRefTable_ShareRt __getDocumentByRefTableRt;
        public GetDocumentByRefTable_ShareRt GetDocumentByRefTableRt {
            get { return __getDocumentByRefTableRt ?? (__getDocumentByRefTableRt = UcDocumentLstVM.GetDocumentByRefTableRt); }
        }

        private GetTaskSheetLst_Base_ShareRt __taskSheetLstRt;
        public GetTaskSheetLst_Base_ShareRt TaskSheetLstRt {
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstVM.TaskSheetLstRt); }
        }

        private ObservableCollection<Option> __paymentMethodLst;
        public ObservableCollection<Option> PaymentMethodLst {
            get { return __paymentMethodLst; }
            set { Set(() => PaymentMethodLst, ref __paymentMethodLst, value); }
        }

        private ObservableCollection<Option> __giftReasonLst;
        public ObservableCollection<Option> GiftReasonLst {
            get { return __giftReasonLst; }
            set { Set(() => GiftReasonLst, ref __giftReasonLst, value); }
        }

        private ObservableCollection<Option> __routeLst;
        public ObservableCollection<Option> RouteLst {
            get { return __routeLst; }
            set { Set(() => RouteLst, ref __routeLst, value); }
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

        private Option __selectedRoute;
        public Option SelectedRoute {
            get { return __selectedRoute; }
            set {
                Set(() => SelectedRoute, ref __selectedRoute, value);
                RouteRID = (value?.Key).TryParse<long>();
            }
        }

        private Option __selectedSupplier;
        public Option SelectedSupplier {
            get { return __selectedSupplier; }
            set {
                Set(() => SelectedSupplier, ref __selectedSupplier, value);
                BookingHeliResult.wBookingLocation = (value?.Key).IsNull(string.Empty);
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

        private string __routeName;
        public string RouteName {
            get { return __routeName; }
            set { Set(() => RouteName, ref __routeName, value); }
        }

        private string __supplierName;
        public string SupplierName {
            get { return __supplierName; }
            set { Set(() => SupplierName, ref __supplierName, value); }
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
                        BookingResult.wGiftReasonCd = string.Empty;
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

        private decimal __unitPrice;
        public decimal UnitPrice {
            get { return __unitPrice; }
            set {
                Set(() => UnitPrice, ref __unitPrice, value);
                CalculateTotalAmt();
            }
        }

        private decimal __cost;
        public decimal Cost {
            get { return __cost; }
            set { Set(() => Cost, ref __cost, value); }
        }

        private decimal __totalAmount;
        public decimal TotalAmount {
            get { return __totalAmount; }
            set {
                Set(() => TotalAmount, ref __totalAmount, value);
                SetExpAmt();
            }
        }

        private int __handlingFee;
        public int HandlingFee {
            get { return __handlingFee; }
            set { Set(() => HandlingFee, ref __handlingFee, value); }
        }

        private int __quantity;
        public int Quantity {
            get { return __quantity; }
            set {
                Set(() => Quantity, ref __quantity, value);
                CalculateTotalAmt();
                UpdateUnitPriceAndCost(__heliPriceCostAndHandlingFeeResult);
            }
        }

        private long __routeRID;
        public long RouteRID {
            get { return __routeRID; }
            set {
                Set(() => RouteRID, ref __routeRID, value);
                GetPriceCostAndHandlingFee();
                CalculateTotalAmt();
                // 直升機，處理中狀態，包機更改行程，修改了大單的出發日期，客戶資料的航線要跟著變化
                // 不能在save那里设置 因为客户会可能修改航線后直接确认消费
                // 初始化過程中不能更新航線，否則大單航線覆蓋小單的航線（如果小單修改過行程）
                if (!this.IsInitState && ((__oldBookingHeliResult?.wBookingStatus).IsNull("P") == "P" || (BookingHeliResult.wBookingStatus == "CO" && BookingHeliResult.wIsCharteredFlight == 'Y')))
                    PassengerLst.Foreach(item => item.wRouteRid = value);
            }
        }

        private DateTime __departDt;
        public DateTime DepartDt {
            get { return __departDt; }
            set {
                if (Set(() => DepartDt, ref __departDt, value)) {
                    GetPriceCostAndHandlingFee();
                    CalculateTotalAmt();
                    // 直升機，處理中狀態，包機更改行程，修改了大單的出發日期，客戶資料那裡的出發日期要跟著變化
                    // 不能在save那里设置 因为客户会可能修改日期后直接确认消费
                    // 初始化過程中不能更新出發時間，否則大單航線覆蓋小單的出發時間（如果小單修改過出發時間）
                    if (!this.IsInitState && ((__oldBookingHeliResult?.wBookingStatus).IsNull("P") == "P" || (BookingHeliResult.wBookingStatus == "CO" && BookingHeliResult.wIsCharteredFlight == 'Y'))) {
                        PassengerLst.Foreach(item => item.wTakeOffDt = value);
                    }
                }
            }
        }

        private bool __isDepartDtValid = true;
        public bool IsDepartDtValid {
            get { return __isDepartDtValid; }
            set { Set(() => IsDepartDtValid, ref __isDepartDtValid, value); }
        }

        private bool __isAdditionalEnable;
        public bool IsAdditionalEnable {
            get { return __isAdditionalEnable; }
            set { Set(() => IsAdditionalEnable, ref __isAdditionalEnable, value); }
        }

        private bool __isBookingEnable = true;
        public bool IsBookingEnable {
            get { return __isBookingEnable; }
            set { Set(() => IsBookingEnable, ref __isBookingEnable, value); }
        }

        private bool __isCharteredFlight;
        public bool IsCharteredFlight {
            get { return __isCharteredFlight; }
            set {
                Set(() => IsCharteredFlight, ref __isCharteredFlight, value);
                if (!UpdateCharteredFlight()) {
                    // 如果放棄修改，取反恢復原來的值!value
                    Set(() => IsCharteredFlight, ref __isCharteredFlight, !value);
                }
            }
        }

        private bool __isClientEnable = true;
        public bool IsClientEnable {
            get { return __isClientEnable; }
            set { Set(() => IsClientEnable, ref __isClientEnable, value); }
        }

        private bool __isDisplayHandlingFee;
        public bool IsDisplayHandlingFee {
            get { return __isDisplayHandlingFee; }
            set { Set(() => IsDisplayHandlingFee, ref __isDisplayHandlingFee, value); }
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

        private bool __isReceiptShow;
        public bool IsReceiptShow {
            get { return __isReceiptShow; }
            set { Set(() => IsReceiptShow, ref __isReceiptShow, value); }
        }

        private bool __isRouteAndDateEnabled;
        public bool IsRouteAndDateEnabled {
            get { return __isRouteAndDateEnabled; }
            set { Set(() => IsRouteAndDateEnabled, ref __isRouteAndDateEnabled, value); }
        }

        private bool __isCounterViewEnable = true;
        public bool IsCounterViewEnable {
            get { return __isCounterViewEnable; }
            set { Set(() => IsCounterViewEnable, ref __isCounterViewEnable, value); }
        }

        private bool __isVoucherEnable = true;
        public bool IsVoucherEnable {
            get { return __isVoucherEnable; }
            set { Set(() => IsVoucherEnable, ref __isVoucherEnable, value); }
        }

        private bool __isProgramIDEnabled;
        public bool IsProgramIDEnabled {
            get { return __isProgramIDEnabled; }
            set { Set(() => IsProgramIDEnabled, ref __isProgramIDEnabled, value); }
        }

        private string __addionalExpInProgressMsg;
        public string AddionalExpInProgressMsg {
            get { return __addionalExpInProgressMsg; }
            set { Set(() => AddionalExpInProgressMsg, ref __addionalExpInProgressMsg, value); }
        }

        public bool __isChangeOrder;
        public bool IsChangeOrder {
            get { return __isChangeOrder; }
            set { Set(() => IsChangeOrder, ref __isChangeOrder, value); }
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
        private ICommand __addPassengerCommand;
        public ICommand AddPassengerCommand {
            get { return __addPassengerCommand ?? (__addPassengerCommand = new RelayCommand(AddPassenger)); }
        }

        private ICommand __editPassengerCommand;
        public ICommand EditPassengerCommand {
            get { return __editPassengerCommand ?? (__editPassengerCommand = new RelayCommand<GetPassengerByBookingRidResult>(EditPassenger)); }
        }

        private ICommand __deletePassengerCommand;
        public ICommand DeletePassengerCommand {
            get { return __deletePassengerCommand ?? (__deletePassengerCommand = new RelayCommand<GetPassengerByBookingRidResult>(DeletePassenger)); }
        }

        private ICommand __addVoucherCommand;
        public ICommand AddVoucherCommand {
            get { return __addVoucherCommand ?? (__addVoucherCommand = new RelayCommand(AddVoucher)); }
        }

        private ICommand __removeVoucherCommand;
        public ICommand RemoveVoucherCommand {
            get { return __removeVoucherCommand ?? (__removeVoucherCommand = new RelayCommand<SeteVoucherResult>(RemoveVoucher)); }
        }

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
        public BookingHeliDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE FUNCTIONS

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.HELICOPTERTICKETBOOKINGDTL;
            ModuleTitle = "HELICOPTERTICKETBOOKINGDTL";
            TitleName = Lang.typeBOOKINGHELIDTL_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.OnLoaded();
        }

        public async void OnLoaded() {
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

            if (ParamIn.bPageActionType?.ToString() == "HeliTravelPackage") {
                if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                    SetDefaultValueForTravelPkg();

                    var _travelPkg = (ParamIn.bData as ActionBookingTravelPkgRt);
                    if (_travelPkg != null) {
                        UcTravelPackageVM.wTravePkgRid = _travelPkg.pBookingTravelPkgResult.RowID.ToString();
                        BookingResult.wTravePkgRid = _travelPkg.pBookingTravelPkgResult.RowID;
                        await UpdateBookingDetailByTravelPkg(_travelPkg);
                    }

                    PaymentMethod = "TP";
                    BookingHeliResult.wCurrCode = "HKD";
                    DepartDt = DateTime.Now;
                }
            } else {
                if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                    UcStrCounterAndAccountVM.IsEnable = true;
                    UcDebitDateVM.IsEnable = true;

                    PaymentMethod = "DA";
                    BookingHeliResult.wCurrCode = "HKD";
                    DepartDt = DateTime.Now;
                    BookingHeliResult.wDepartDt = DateTime.Now;
                    UcDebitDateVM.wExpenseDateTime = DateTime.Now;
                    UcStrCounterAndAccountVM.IsUser = true;
                } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    //如果該條record是昨天createb，按金 = 0 ,訂單 = 處理中，按金日期= 昨天的日期，但今天再開的時候，就要自動update至今天的日期
                    if (BookingResult.wDepositAmt == 0 && BookingHeliResult.wBookingStatus == "P") {
                        BookingResult.wDepositDebitDt = DateTime.Now.Date;
                    }

                    await this.UpdateBookingData();
                    this.UpdateBookingHeliData();

                    UcCashTransferVM.BookingRid = BookingHeliResult.wBookingRid;
                    await UcCashTransferVM.LoadData();

                    // Booking Related Expenses Transaction
                    UcBookingRelatedExpTranVM.BookingRid = BookingHeliResult.wBookingRid;
                    UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                    UcBookingRelatedExpTranVM.Status = 'A';
                    UcBookingRelatedExpTranVM.LoadData();

                    GetDocumentByRefTableRt.pRefRID = BookingHeliResult.wBookingRid;
                    GetDocumentByRefTableRt.pRefTable = "eBooking";

                    TaskSheetLstRt.pRelatedRid = BookingHeliResult.wBookingRid;
                    TaskSheetLstRt.pRelatedType = "eBooking";

                } else if (ParamIn.bActionType.Equals(ActionType.COPY)) {
                    var actionBooking = ParamIn.bData as ActionBookingHeliRt;

                    UpdateBookingDataByCopy(actionBooking.pBookingResult);

                    await UpdateBookingData();
                    UpdateBookingHeliByCopy(actionBooking.pBookingHeliResult);

                    UcStrCounterAndAccountVM.IsEnable = true;
                    UcDebitDateVM.IsEnable = true;
                    UcDebitDateVM.wDebitDate = DateTime.Now.Date;
                    UcDebitDateVM.wExpenseDateTime = DateTime.Now;
                    UcDebitDateVM.UcUpdatedbyVM.IsShow = false;

                    ParamIn.bActionType = ActionType.INSERT;
                }
            }

            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete && new[] { "P", "A", "I" }.Contains(BookingHeliResult.wBookingStatus));

            if (ParamIn != null) {
                this.PageActionType = ParamIn.bActionType;
                UcStrCounterAndAccountVM.PageActionType = this.PageActionType;
            }

            if (PaymentMethod == "DC" && UcCashTransferVM?.CashTransferLst_UserControlData?.Count > 0) {
                IsPaymentMethod_DC = false;
            }

            // 使用戶口Program Setting
            if (BookingHeliResult.wPaymentMethod == "PR") {
                await this.LoadProgramLst(BookingResult.wReqAgentCodeIn);
            }

            if (BookingResult.wProgramCentreRid > 0) {
                SelectedProgram = ProgramLst?.FirstOrDefault(item => item.Key == BookingResult.wProgramCentreRid.ToString());
            }


            if (SupplierLst?.Count > 0 && !string.IsNullOrWhiteSpace(BookingHeliResult.wBookingLocation))
                SelectedSupplier = SupplierLst.FirstOrDefault(item => item.Key == BookingHeliResult.wBookingLocation);

            // SMS
            __originalBookingStatus = BookingHeliResult.wBookingStatus;

            KeepOldBookingResult();

            base.Preload();

            UcStrCounterAndAccountVM.IsInitState = false;
            UcTravelPackageVM.IsInitState = false;
            this.IsDirty = false;
            this.IsBusy = false;
        }

        protected override void PreCheckUpdateActionBar() {
            if (BookingHeliResult != null) {
                /*------- Status Management Comman Code Started ----*/
                TypeOfBooking = BookingType.HELI;
                BookingStatus = BookingHeliResult.wBookingStatus;
                IsChangeOrderVisible = IsCharteredFlight;
                UpdateActionBarStausButtonHandler();
                /*------- Status Management Common Code Ended ----*/

                LockUnLockFields(BookingHeliResult.wBookingStatus);

                if (BookingHeliResult.wBookingStatus?.ToUpper() == "RF")
                    UcDebitDateVM.IsEnableCancelDebitDate = false;
            }

            base.PreCheckUpdateActionBar();

            // 要放到PreCheckUpdateActionBar後面
            if (BookingStatus == "C" && IsCharteredFlight)
                Set_CommandEnable(CommandLst.Ext4Command, false);
        }

        public override bool Before_SaveCommand() {
            string _bookingStatus = BookingHeliResult.wBookingStatus ?? "P";
            if (_bookingStatus == "C"
                && BookingResult.wDepositAmt > 0
                && Convert.ToDateTime(UcDebitDateVM.wDebitDate).Date != Convert.ToDateTime(UcStrCounterAndAccountVM.wDepositDebitDate).Date) {
                if (MessageBox.Show(Lang.msg_DifferenceDates_IsSave, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                    return false;
                }
            }

            if (!ValidateBookingResult()) {
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override async void Run_SaveCommand() {
            if (!this.IsBusy) {
                var hasError = await this.SaveBookingResult(base.UpdateUserRid.GetValueOrDefault(0));
                if (!hasError) {
                    this.PreCheckUpdateActionBar();
                    base.Run_SaveCommand();
                }
            }
        }

        public override void Run_CancelCommand() {
            BookingHeliResult.wBookingStatus = "CL";
            UcDebitDateVM.Status = BookingHeliResult.wBookingStatus;
            UcDebitDateVM.IsCancelVisible = true;
            UcDebitDateVM.IsCancelDebitVisible = false;
            UcDebitDateVM.wCancelDate = DateTime.Now.Date;
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;

            this.UpdatePassengerStatus(BookingHeliResult.wBookingStatus);
        }

        public override async void Run_UnqualifiedCommand() {
            //取消按金的日期 不可早於 確認該筆按金時的日期
            if (BookingResult.wDepositAmt > 0 &&
                (Convert.ToDateTime(UcDebitDateVM.wDebitDate).Date < BookingResult.wDepositDebitDt.Date)) {
                ShowMessage(DialogType.Caution, Lang.msgCancelDepositError);
                return;
            }

            if (this.BookingResult.RowID > 0) {
                var _result = new GetUnqualifiedResult() {
                    wAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount,
                    wBookingRid = this.BookingResult.RowID,
                    wBookingType = "eBooking"
                };
                ModelBase _param = new ModelBase() { bData = _result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.HELICOPTERTICKETBOOKINGDTL };
                CreatePopup(typeof(UnqualifiedDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                if (_param.bRefNo == "UNQUILIFED" && _param.bRowID > 0) {
                    Set_CommandEnable(CommandLst.Ext1Command, false);
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                    Set_CommandEnable(CommandLst.Ext3Command, false);

                    BookingHeliResult.wUnqualifiedRid = _param.bRowID;
                    BookingHeliResult.wBookingStatus = "UQ";
                    UcDebitDateVM.Status = BookingHeliResult.wBookingStatus;
                    UcStrCounterAndAccountVM.wDepositAmt = 0;
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    UcDebitDateVM.IsOtherReasonVisible = false;
                    UcDebitDateVM.IsCancelVisible = false;

                    UpdatePassengerStatus(BookingHeliResult.wBookingStatus);

                    _result = _param.bData as GetUnqualifiedResult;
                    if (_result?.wUpdBy > 0) {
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
            if (BookingHeliResult.wBookingStatus == "CO") {  //完成鍵
                if (MessageBox.Show(Lang.msg_ConfirmChange, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                    Set_CommandEnable(CommandLst.SaveCommand, true);
                    Set_CommandEnable(CommandLst.Ext4Command, false);

                    BookingHeliResult.wChangeOrderCount++;
                    BookingHeliResult.wBookingStatus = "C";

                    HandlingFee = 0;
                    IsChangeOrder = true;
                    IsDisplayHandlingFee = true;
                    __isPassengerCO = true;
                } else {
                    return;
                }
            } else {  //確認消費鍵
                var _oldBookingStatus = BookingHeliResult.wBookingStatus;
                BookingHeliResult.wBookingStatus = "C";

                if (!ValidateCommonBookingResult() || !ValidateBookingHeliResult()) {
                    BookingHeliResult.wBookingStatus = _oldBookingStatus;
                    return;
                }
            }

            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            UcDebitDateVM.IsCancelVisible = false;
            UcDebitDateVM.IsOtherReasonVisible = false;

            this.UpdatePassengerStatus(BookingHeliResult.wBookingStatus);
        }

        public override void Run_RefundCommand() {
            if (ValidatePassengerBookingStatus("RF")) {
                UcStrCounterAndAccountVM.wDepositAmt = 0;
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                if (MessageBox.Show(Lang.msg_ConfirmRefund, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                    RefundActions();
                }
            }
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                if (__oldBookingHeliResult != null) {
                    if (__oldBookingHeliResult.wOrderNo != BookingHeliResult.wOrderNo ||
                       __oldBookingHeliResult.wReceiptNo != BookingHeliResult.wReceiptNo ||
                       __oldBookingHeliResult.wUseBlackCardFlag != BookingHeliResult.wUseBlackCardFlag ||
                       __oldBookingHeliResult.wRemark != BookingHeliResult.wRemark)
                        IsDirty = true;
                }
            }

            if (!IsDirty) IsDirty = CompareVoucherChanges();

            if (IsDirty && BookingHeliResult.wBookingStatus == "CO") {
                Run_ConfirmPaymentCommand();
                if (BookingHeliResult.wBookingStatus == "C") {
                    return false;
                } else {
                    return true;
                }
            } else {
                return base.Before_CloseCommand();
            }
        }

        public override bool Before_Ext2Command() {
            if (BookingHeliResult.wBookingStatus == "C") {
                //change order command,no need to input action code
                Run_Ext2Command();
                return false;
            } else {
                return base.Before_Ext2Command();
            }
        }

        public override bool Before_Ext4Command() {
            if (BookingHeliResult.wBookingStatus == "CO") {
                //cnofirm order command,no need to input action code
                Run_Ext4Command();
                return false;
            } else {
                return base.Before_Ext4Command();
            }
        }

        public override void Run_ChangeOrderCommand() {
            __isChangeOrderForSMS = true;
            IsChangeOrder = true;
            IsRouteAndDateEnabled = true;
            UcDebitDateVM.IsCancelVisible = false;

            BookingHeliResult.wBookingStatus = "CO";

            Set_CommandEnable(CommandLst.SaveCommand, false);
            Set_CommandEnable(CommandLst.Ext4Command, true);
            //点击了改票不能再點擊退款
            if (Ext1ActionType == "REFUND") {
                Set_CommandEnable(CommandLst.Ext1Command, false);
            }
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

                case "HELICOPTERTICKETBOOKINGDTL":
                    OnDeletePassenger(pParam.bData as GetPassengerByBookingRidResult);
                    break;

                case "VOUCHERLST":
                    OnDeleteVoucher(pParam.bData as SeteVoucherResult);
                    break;
            }
        }

        public void RefundActions() {
            Set_CommandEnable(CommandLst.Ext4Command, false);
            //点击了退款不能再點擊改票
            if (Ext2ActionType == "CHANGEORDER") {
                Set_CommandEnable(CommandLst.Ext2Command, false);
            }

            __isPassengerRF = true;
            BookingHeliResult.wBookingStatus = "RF";
            UcDebitDateVM.Status = BookingHeliResult.wBookingStatus;
            UcDebitDateVM.IsEnable = true;
            UcDebitDateVM.IsCancelVisible = true;
            UcDebitDateVM.IsCancelDebitVisible = true;
            UcDebitDateVM.wCancelDate = DateTime.Now.Date;
            UcDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;

            this.UpdatePassengerStatus(BookingHeliResult.wBookingStatus);
        }

        #region Booking Receipt
        protected override long? BookingRefRid => this.BookingHeliResult.wBookingRid;

        protected override GetBookingReceiptRt GetBookingReceiptRt() {
            return new GetBookingReceiptRt {
                FunctionCd = this.FunctionCd,
                CustomerName = this.UcStrCounterAndAccountVM.wOwnerName,
                CustomerPhone = this.UcStrCounterAndAccountVM.wOwnerAuthTelephone,
                CreateUsrName = this.BookingHeliResult.wCreatedByCName,
                ReceitNo = this.BookingHeliResult.wRefNo,//發票單號為eBooking.wRefNo
                CurrencyType = this.BookingHeliResult.wCurrCode,
                PayMethod = this.PaymentMethodLst.FirstOrDefault(item => item.Key == this.PaymentMethod)?.Title?.Replace($"{this.PaymentMethod} - ", ""),
                Bookings = this.IsCharteredFlight ? new BookingRt[] { //是否包机
                    new BookingRt {
                        BookingRid = this.BookingRefRid,
                        BookingRefNo = this.BookingHeliResult.wRefNo,
                        BookingType = Lang.wHelicopter,
                        UnitPrice = this.UnitPrice,
                        Quantity = 1, //包机不跟大单数量
                        DebitDate = this.UcDebitDateVM.wDebitDate,
                        Contents = new BookingHeliInfo[] {
                            new BookingHeliInfo {
                                BookerName = this.UcStrCounterAndAccountVM.wOwnerName,
                                DepartureDateTime = DepartDt,
                                Route =  this.SelectedRoute?.Title?.Split(',').Last().Trim(),
                            }
                        }
                    }//非包机，按客户资料打印
                } : this.PassengerLst?.Where(item => string.Compare(item.wPassengerBookingStatus, "DL", true) != 0).OrderBy(item => item.wRefNo).Select(item => new BookingRt {
                    BookingRid = this.BookingRefRid,
                    BookingRefNo = item.wRefNo,
                    BookingType = Lang.wHelicopter,
                    UnitPrice = this.UnitPrice,
                    Quantity = 1,
                    DebitDate = this.UcDebitDateVM.wDebitDate,
                    Contents = new BookingHeliInfo[] {
                            new BookingHeliInfo {
                                BookerName = item.wCName,
                                DepartureDateTime = item.wTakeOffDt,
                                Route =  this.SelectedRoute?.Title?.Split(',').Last().Trim(),
                            }
                        }
                }).ToArray()
            };
        }
        #endregion
        #endregion

        #region PROPERTY CHANGED EVENTS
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

        private void UcTravelPackageVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "IsUseTravelPackage":
                    if (BookingHeliResult.wBookingStatus.IsNull("P") == "P" && !UcTravelPackageVM.IsInitState) {
                        if (UcTravelPackageVM.IsUseTravelPackage) {
                            PaymentMethod = "TP";
                            BookingHeliResult.wExpAmt = 0;
                        } else if (PaymentMethod == "TP") {
                            PaymentMethod = "DA";
                        }
                    }
                    break;
            }
        }
        #endregion

        #region Load DropDown
        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _paymentMethodLst = null;
                ObservableCollection<Option> _giftReasonLst = null;
                ObservableCollection<Option> _supplierLst = null;
                ObservableCollection<Option> _locationLst = null;
                ObservableCollection<Option> _routeLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => this.LoadProgramAgentLst(),
                        () => _paymentMethodLst = Utils.GetLookupList("PAYMENT_TYPE"),
                        () => _giftReasonLst = Utils.GetLookupList(CRMConstant.GiftReason),
                        () => _supplierLst = Utils.GetLookupList("HELICOPTER_BOOKING_LOCATION"),
                        () => _locationLst = Utils.GetLookupList("HELICOPTER_BOOKING_LOCATION"),
                        () => _routeLst = this.LoadRoute());
                });

                PaymentMethodLst = new ObservableCollection<Option>(_paymentMethodLst.Foreach(item => item.IsEnabled = item.Key != "PR"));
                GiftReasonLst = _giftReasonLst;
                SupplierLst = _supplierLst;
                SupplierLst = _locationLst;
                RouteLst = _routeLst;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> LoadRoute() {
            return CRM.Share.Global.OptionLst.RouteLst.GetHeliRouteLst(false);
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
                    GetBookingHeliByBookingRidRp _heliRp = null;

                    await Task.Run(() => {
                        Parallel.Invoke(
                            () => _bookingRp = this.LoadBookingData(pBookingRid),
                            () => _heliRp = this.LoadBookingHeliData(pBookingRid));
                    });

                    if (!hasError)
                        hasError = this.LoadBookingDataCallback(_bookingRp);

                    if (!hasError)
                        hasError = this.LoadBookingHeliDataCallback(_heliRp);

                    // load eBooking、eBookingHeli，不再load其他數據
                    if (!hasError)
                        await this.LoadBookingRelatedData(pBookingRid);
                } catch (Exception e) {
                    hasError = true;
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wHeliBooking, ParamIn.bActionType.ToString(), e.Message));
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

        private GetBookingHeliByBookingRidRp LoadBookingHeliData(long pBookingRid) {
            var _rt = new GetBookingHeliByBookingRidRt() {
                pBookingRid = pBookingRid,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetBookingHeliByBookingRid(_rt);
        }

        private bool LoadBookingHeliDataCallback(GetBookingHeliByBookingRidRp _rp) {
            bool hasError = true;

            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        BookingHeliResult = _rp.wLst.FirstOrDefault();

                        this.__oldBookingStatus = BookingHeliResult.wBookingStatus; // 唯一设置此值的地方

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
            VoucherLst = new ObservableCollection<SeteVoucherResult>();
            VoucherLst.AddRange(_rp?.wLst?.Select(item => new SeteVoucherResult {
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
                wUpdDt = item.wUpdDt,
            }));

            __oldVoucherLst = VoucherLst.Select(item => (SeteVoucherResult)RollsMary.Share.Utils.CloneObject(item)).ToList();
        }

        private GetPassengerByBookingRidRp LoadPassengerData(long wBookingRid) {
            var _rt = new GetPassengerByBookingRidRt() {
                pBookingRid = wBookingRid,
                pType = PASSENGER_TYPE.HELI,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return wBookingRid <= 0 ? null : __repository.GetPassengerByBookingRid(_rt);
        }

        private void LoadPassengerDataCallback(GetPassengerByBookingRidRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                _rp.wLst.Foreach(item => item.wTakeOffDt = item.wTakeOffDtStr.TryParse<DateTime>(item.wTakeOffDt));
                _rp.wLst.Foreach(item => item.wPersonRole = SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType == "PERSON_ROLE" && x.wCode == item.wPersonRole.Trim())?.wTitle);

                PassengerLst = new ObservableCollection<GetPassengerByBookingRidResult>(_rp.wLst);
            } else {
                PassengerLst = new ObservableCollection<GetPassengerByBookingRidResult>();
            }

            //数量只包含状态：处理中（P）、完成（C）、取消（CL）、退款（RF），不包含删除（DL）
            // Quantity = PassengerLst.Count(item => new string[] { "C", "CL", "P", "RF" }.Contains(item.wPassengerBookingStatus?.ToUpper()));
            Quantity = PassengerLst.Count(item => item.wStatus == "A" && item.wPassengerBookingStatus != "DL");

            __oldPassengerLst = PassengerLst.Select(item => (GetPassengerByBookingRidResult)RollsMary.Share.Utils.CloneObject(item)).ToList();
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
            if (_rp?.msg == "OK" && _rp?.wLst.Length > 0) {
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

        private async void GetPriceCostAndHandlingFee() {
            //已完成和已退款的单 不需要更新成本和单价
            // 初始化且預訂狀態是處理中，更新成本和单价
            if ((this.IsInitState && BookingHeliResult.wBookingStatus == "P") || (__oldBookingHeliResult != null && __oldBookingHeliResult.wBookingStatus != "C" && __oldBookingHeliResult.wBookingStatus != "RF")) {
                if (RouteRID > 0 && DepartDt > DateTime.MinValue) {
                    var _rt = new GetPriceCostAndHandlingFeeRt() {
                        pRouteRid = RouteRID,
                        pDepartureDate = DepartDt,
                        bIp = LoginInfo.wCurrentIp
                    };

                    var _rp = await Task.Run(() => __repository.GetPriceCostAndHandlingFee(_rt));
                    if (_rp?.msg == "OK" && _rp.wLst?.Length > 0 && _rp.wLst[0].wAmount >= 0) {
                        __heliPriceCostAndHandlingFeeResult = _rp.wLst[0];
                        UpdateUnitPriceAndCost(__heliPriceCostAndHandlingFeeResult);
                        BookingHeliResult.wHandlingFee = IsCharteredFlight ? __heliPriceCostAndHandlingFeeResult.wCharteredHandlingFee : (decimal)(__heliPriceCostAndHandlingFeeResult.wHandlingFee == null ? 0 : __heliPriceCostAndHandlingFeeResult.wHandlingFee);

                    } else {
                        if (!this.IsInitState)
                            ShowMessage(DialogType.Caution, Lang.msgUpdatePriceCostOnSettingPageFirst);

                        Cost = 0;
                        UnitPrice = 0;
                        BookingHeliResult.wHandlingFee = 0;
                        __heliPriceCostAndHandlingFeeResult = null;

                    }
                }
            }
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

                    var _rt = new ActionBookingHeliRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bNonceToken = __nonceGuid,
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };

                    _rt.pBookingResult = this.SetBookingResult(BookingHeliResult.wBookingStatus, pUpdBy);
                    _rt.pBookingHeliResult = this.SetBookingHeliResult(BookingHeliResult.wBookingStatus, pUpdBy);
                    _rt.pPassengerLst = this.SetPassengerResult(BookingHeliResult.wBookingStatus, pUpdBy);
                    _rt.pPassengerTravelDocLst = this.SetPassengerTravelDocResult(pUpdBy);
                    _rt.pVoucherLst = this.SetVoucherResult(BookingHeliResult.wBookingStatus, pUpdBy);
                    //获取扣數櫃台的貨幣
                    _rt.pBookingHeliResult.wCurrCode = this.GetDebitCounterCurrrCode(BookingResult.wDebitCounterRid);

                    //datime 转string 转到WCF 解决时区
                    _rt.pBookingResult.wCancelDate = _rt.pBookingResult.wCancelDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                    _rt.pBookingResult.wDepositDebitDate = _rt.pBookingResult.wDepositDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                    _rt.pBookingResult.wCancelDebitDate = _rt.pBookingResult.wCancelDebitDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                    _rt.pBookingResult.wDebitDate = _rt.pBookingResult.wDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                    _rt.pBookingResult.wExpDateTime = _rt.pBookingResult.wExpDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                    _rt.pBookingHeliResult.wDepartDateTime = DepartDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);

                    SetDefualtValue(_rt);

                    var _rp = await Task.Run(() => __repository.ActionBookingHeli(_rt, BookingHeliResult.wBookingRid, ParamIn.bActionType));
                    if (_rp.msg != "OK") {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Heli", ParamIn.bActionType.ToString(), _rp.msg));
                    } else {
                        hasError = false;

                        var pBookingRid = _rp.wBookingRid;

                        if (pBookingRid > 0) {//For Insert case need to update the bookingid values, while updating it is not required
                            this.IsInitState = true;

                            await this.LoadData(pBookingRid);
                            await UpdateBookingData();

                            HandlingFee = 0;
                            IsDisplayHandlingFee = false;
                            PaymentMethod = BookingHeliResult.wPaymentMethod;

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

                            this.KeepOldBookingResult();

                            if (ParamIn.bActionType == ActionType.INSERT) {
                                ParamIn.bActionType = ActionType.UPDATE;
                                __isChangeOrderForSMS = false;
                            }

                            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete && new[] { "P", "A", "I" }.Contains(BookingHeliResult.wBookingStatus));

                            ShowMessage(DialogType.Information, Lang.booking_Show_Save_Success);

                            this.IsInitState = false;
                            this.IsDirty = false;

                            // Send SMS
                            //----------------------------------------------------------
                            var _chargeGuid = string.Empty;
                            #region 乘客更改行程 ----------------------------------------------
                            if (__isPassengerCO) {
                                __isPassengerCO = false;
                                if (MessageBox.Show(Lang.Msg_AddAdditionExpConfForChangeOrder, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK))
                                    _chargeGuid = await AddBookingFee(10000000010031);
                            }
                            // Send SMS for Change Order
                            if (__changePassengerActionLst?.Count(item => item.wChangeActionType == "CO") > 0) {
                                try {
                                    CreatePopup(typeof(PopupCRMSMSPreviewView), string.Empty, new ModelBase() {
                                        bPageActionType = SMSTemplateType.SMS_CRM_HELICLIENT,
                                        bType = AcsFabric.Data.Helper.Transform.ToXML(__changePassengerActionLst.Where(x => x.wChangeActionType == "CO").ToList()).InnerXml,
                                        bRowID = pBookingRid,
                                        bRefNo = "SMS_CRM_HELICLIENT",
                                        bGuid = __nonceGuid,
                                        bData = _chargeGuid
                                    }, true);

                                    // remove
                                    _chargeGuid = string.Empty;
                                    __changePassengerActionLst.RemoveAll(x => x.wChangeActionType == "CO");
                                    __originalBookingStatus = BookingHeliResult.wBookingStatus;
                                } catch (Exception e) {
                                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), e.Message));
                                }
                            }
                            #endregion

                            #region 乘客退款 --------------------------------------
                            if (__isPassengerRF) {
                                __isPassengerRF = false;
                                if (MessageBox.Show(Lang.Msg_AddAdditionExpConfForRefund, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK))
                                    _chargeGuid = await AddBookingFee(10000000010032);
                            }
                            // Send SMS for Refund
                            if (__changePassengerActionLst?.Count(x => x.wChangeActionType == "RF") > 0) {
                                try {
                                    CreatePopup(typeof(PopupCRMSMSPreviewView), string.Empty, new ModelBase() {
                                        bPageActionType = SMSTemplateType.SMS_CRM_HELICLIENT_REFUND,
                                        bType = AcsFabric.Data.Helper.Transform.ToXML(__changePassengerActionLst.Where(x => x.wChangeActionType == "RF").ToList()).InnerXml,
                                        bRowID = pBookingRid,
                                        bRefNo = "SMS_CRM_HELICLIENT",
                                        bGuid = __nonceGuid,
                                        bData = _chargeGuid
                                    }, true);

                                    // remove
                                    _chargeGuid = string.Empty;
                                    __changePassengerActionLst.RemoveAll(x => x.wChangeActionType == "RF");
                                    __originalBookingStatus = BookingHeliResult.wBookingStatus;
                                } catch (Exception e) {
                                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), e.Message));
                                }
                            }
                            #endregion

                            #region 完成、退款、大單更改行程
                            if (ParamIn.bActionType != ActionType.INSERT && !(__changePassengerActionLst?.Count > 0)) {
                                if (ParamIn.bActionType == ActionType.UPDATE &&
                                    (BookingHeliResult.wBookingStatus == "C" || BookingHeliResult.wBookingStatus == "RF") &&
                                    (__originalBookingStatus != BookingHeliResult.wBookingStatus || __isChangeOrderForSMS)) {
                                    string _smsTemplateType = string.Empty;
                                    if (BookingHeliResult.wBookingStatus != __originalBookingStatus && BookingHeliResult.wBookingStatus == "C") {
                                        _smsTemplateType = BookingHeliResult.wIsCharteredFlight == 'Y' ? SMSTemplateType.SMS_CRM_HELIBOOKING_CHARTER : SMSTemplateType.SMS_CRM_HELIBOOKING;

                                    } else if (BookingHeliResult.wBookingStatus != __originalBookingStatus && BookingHeliResult.wBookingStatus == "RF") {
                                        _smsTemplateType = BookingHeliResult.wIsCharteredFlight == 'Y' ? SMSTemplateType.SMS_CRM_HELIBOOKING_CHARTER_REFUND : SMSTemplateType.SMS_CRM_HELIBOOKING_REFUND;

                                    } else if (__isChangeOrderForSMS) {
                                        _smsTemplateType = BookingHeliResult.wIsCharteredFlight == 'Y' ? SMSTemplateType.SMS_CRM_HELIBOOKING_CHARTER_UPDATE : SMSTemplateType.SMS_CRM_HELIBOOKING_UPDATE;
                                    }

                                    try {
                                        if (!string.IsNullOrEmpty(_smsTemplateType)) {
                                            CreatePopup(typeof(Share.View.Popup.PopupCRMSMSPreviewView), "", new ModelBase() {
                                                bPageActionType = _smsTemplateType,
                                                bRowID = pBookingRid,
                                                bRefNo = "SMS_CRM_HELIBOOKING",
                                                bGuid = _chargeGuid
                                            }, true);
                                        }

                                        _chargeGuid = string.Empty; ;
                                        __originalBookingStatus = BookingHeliResult.wBookingStatus;
                                        __isChangeOrderForSMS = false;
                                    } catch (Exception e) {
                                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), e.Message));
                                    }
                                }
                            }
                            #endregion
                            //----------------------------------------------------------
                        }
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Details", ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    this.IsBusy = false;
                }
            }

            return hasError;
        }

        private SetBookingResult SetBookingResult(string pBookingStatus, long pUpdBy) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            if (new[] { "CL", "RF" }.Contains(BookingHeliResult.wBookingStatus)) {
                BookingResult.wCancelReasonCd = UcDebitDateVM.wCancelReason.IsNull(string.Empty);
                BookingResult.wOtherReason = UcDebitDateVM.wOtherReason.IsNull(string.Empty);
                BookingResult.wCancelBy = pUpdBy;
                BookingResult.wCancelDt = UcDebitDateVM.wCancelDate;
                if (BookingHeliResult.wBookingStatus == "RF")
                    BookingResult.wCancelDebitDt = UcDebitDateVM.wCancelDebitDate;
            }

            var _bookingResult = new SetBookingResult {
                RowID = BookingResult.RowID,
                wBookingType = "HELI",
                wRefNo = BookingResult.wRefNo,
                wGUID = Guid.NewGuid(),
                wReqCounterRid = UcStrCounterAndAccountVM.wReqStrCounter.TryParse<long>(),
                wDebitCounterRid = UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>(),
                wReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested,
                wDebitAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount,
                wReqCustomerRid = UcStrCounterAndAccountVM.wClientRequested.TryParse<long>(),
                wDebitCustomerRid = UcStrCounterAndAccountVM.wDebitClientAccount.TryParse<long>(),
                wReqDepartment = UcStrCounterAndAccountVM.wDepartmentRequested.IsNull(string.Empty),
                wReqUserRid = UcStrCounterAndAccountVM.wStaffRequested.TryParse<long>(),
                wAsstBooker = UcStrCounterAndAccountVM.ComboText.IsNull(string.Empty),
                wAssBookerTel = UcStrCounterAndAccountVM.wAssistantBookerPhn.IsNull(string.Empty),
                wApprovalAgentCodeIn = UcStrCounterAndAccountVM.wOwnerCode.IsNull(string.Empty),
                wDebitDt = UcDebitDateVM.wDebitDate.GetValueOrDefault(),
                wDebitDate = UcDebitDateVM.wDebitDate?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE),
                wExpDt = UcDebitDateVM.wExpenseDateTime.GetValueOrDefault(),
                wExpDateTime = UcDebitDateVM.wExpenseDateTime?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME),
                wCancelDt = BookingResult.wCancelDt,
                wCancelDate = BookingResult.wCancelDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE),
                wCancelBy = BookingResult.wCancelBy,
                wCancelDebitDt = BookingResult.wCancelDebitDt,
                wCancelDebitDate = BookingResult.wCancelDebitDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE),
                wCancelReasonCd = BookingResult.wCancelReasonCd.IsNull(string.Empty),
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
                wDepositAmt = UcStrCounterAndAccountVM.wDepositAmt,
                wDepositDebitDt = UcStrCounterAndAccountVM.wDepositDebitDate ?? DateTime.Today,
                wGiftReasonCd = BookingResult.wGiftReasonCd.IsNull(string.Empty),
                wBookingStatus = pBookingStatus,
                wCoordinator = UcStrCounterAndAccountVM.wCoordinator,
                wIsUser = UcStrCounterAndAccountVM.IsUser ? 'Y' : 'N',
                wUser = UcStrCounterAndAccountVM.wUser,
                wProgramCentreRid = BookingResult.wProgramCentreRid
            };

            _bookingResult.wDepositDebitDate = _bookingResult.wDepositDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);

            return _bookingResult;
        }

        private GetBookingHeliResult SetBookingHeliResult(string pBookingStatus, long pUpdBy) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            return new GetBookingHeliResult {
                RowID = BookingHeliResult.RowID,
                wBookingRid = BookingHeliResult.wBookingRid,
                wAdditionalExp = BookingHeliResult.wAdditionalExp,
                wPaymentMethod = PaymentMethod,
                wRouteRid = RouteRID,
                wDepartDt = DepartDt,
                wUnitAmt = UnitPrice,
                wQuantity = Quantity,
                wTotalAmt = TotalAmount,
                wCost = Cost,
                wIsCharteredFlight = IsCharteredFlight ? 'Y' : 'N',
                wUseBlackCardFlag = BookingHeliResult.wUseBlackCardFlag == 'Y' ? 'Y' : 'N',
                wChangeOrderCount = BookingHeliResult.wChangeOrderCount,
                wExpAmt = BookingHeliResult.wExpAmt,
                wTicketId = BookingHeliResult.wTicketId,
                wCurrCode = BookingHeliResult.wCurrCode,
                wHandlingFee = BookingHeliResult.wHandlingFee,
                wOrderNo = BookingHeliResult.wOrderNo.IsNull("0"),
                wReceiptNo = BookingHeliResult.wReceiptNo.IsNull(string.Empty),
                wSeqNo = BookingHeliResult.wSeqNo,
                wBookingLocation = BookingHeliResult.wBookingLocation,
                wRemark = BookingHeliResult.wRemark.IsNull(string.Empty),
                wUnqualifiedRid = BookingHeliResult.wUnqualifiedRid,
                wBookingStatus = pBookingStatus,
                wOldBookingStatus = this.__oldBookingStatus, // 返回此值用来判断订单是否被其他用户做了状态转换操作（确认消费等）
                wCrtBy = BookingHeliResult.RowID > 0 ? BookingHeliResult.wCrtBy : pUpdBy,
                wCrtDt = BookingHeliResult.RowID > 0 ? BookingHeliResult.wCrtDt : RollsMary.Share.Utils.Now,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
                wStatus = 'A'
            };
        }

        private GetPassengerDetailsResult[] SetPassengerResult(string pBookingStatus, long pUpdBy) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            var _passengerLst = this.PassengerLst.Select(item => new GetPassengerDetailsResult {
                RowID = item.RowID,
                wBookingRid = BookingHeliResult.wBookingRid,
                wRoomBookingRid = -1,
                wPersonRid = item.wPersonRid,
                wClientTicketNo = item.wClientTicketNo.IsNull(string.Empty),
                wStatus = item.wStatus.IsNull("A"),
                wRemark = item.wRemark.IsNull(string.Empty),
                wRequesterAcc = item.wRequesterAcc > 0 ? item.wRequesterAcc : -1,
                wCrtBy = pUpdBy,
                wCrtDt = RollsMary.Share.Utils.Now,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
                wType = item.wType,
                wAmount = item.wAmount,
                wCost = item.wCost,
                wPassengerSeqNo = item.wPassengerSeqNo,
                wCancelBy = item.wCancelBy,
                wCancelDebitDt = item.wCancelDebitDt,
                wCancelDt = item.wCancelDt,
                wApplicationStatus = string.Empty,
                wApplicationType = string.Empty,
                wIsWaiting = item.wIsWaiting,
                wRouteRid = item.wRouteRid,
                wTakeOffDt = item.wTakeOffDt,
                wCancelReasonCd = item.wCancelReasonCd.IsNull(string.Empty),
                wOtherReason = item.wOtherReason.IsNull(string.Empty),
                wPassengerBookingStatus = item.wPassengerBookingStatus,
                wChangeOrderCount = item.wChangeOrderCount,
            }).ToArray();

            //设置小单取消/退款原因
            foreach (var passenger in _passengerLst) {
                if (passenger.wPassengerBookingStatus == "CL" || passenger.wPassengerBookingStatus == "RF") {
                    //如果小单没有取消/退款原因，使用大单取消/退款原因
                    if (string.IsNullOrWhiteSpace(passenger.wCancelReasonCd) || passenger.wCancelDt == null) {
                        passenger.wCancelDt = this.UcDebitDateVM.wCancelDate;
                        passenger.wCancelDebitDt = this.UcDebitDateVM.wCancelDebitDate;
                        passenger.wCancelReasonCd = this.UcDebitDateVM.wCancelReason.IsNull(string.Empty);
                        passenger.wOtherReason = this.UcDebitDateVM.wOtherReason.IsNull(string.Empty);
                    } else {
                        //取消/退款日期
                        passenger.wCancelDt = passenger.wCancelDt;
                        //取消/退款日期
                        passenger.wCancelDebitDt = passenger.wCancelDebitDt;
                        //取消/退款原因类型
                        //原因不能为null，当null时，使用string.Empty
                        passenger.wCancelReasonCd = passenger.wCancelReasonCd.IsNull(string.Empty);
                        //取消/退款其他原因
                        //原因不能为null，当null时，使用string.Empty
                        passenger.wOtherReason = passenger.wOtherReason.IsNull(string.Empty);
                    }
                }
            }

            // 如果大单状态是 完成  小单的状态 也要变为 完成
            // 如果大单状态是 取消、退款、不達標  小单的状态 也要变为 取消
            //根据大单改变小单的状态，否则会出现大、小单状态不一致的情况
            //e.g. 新建一张单，保存完成后（此时没有客户）， 完成 --> 不保存 --> 添加客户 --> 保存（大单完成，小单处理中）
            var _passengerBookingStatus = new[] { "CL", "UQ" }.Contains(pBookingStatus) ? "CL" : pBookingStatus;
            _passengerLst.Where(item => item.wStatus == "A" && item.wPassengerBookingStatus != "DL" && item.wPassengerBookingStatus != "RF").Foreach(item => item.wPassengerBookingStatus = _passengerBookingStatus);

            return _passengerLst;
        }

        private SetPassengerTravelDocResult[] SetPassengerTravelDocResult(long pUpdBy) {
            return this.__setPassengerTravelDocLst?.Foreach(item => {
                item.wUpdBy = pUpdBy.ToString();
                item.wUpdDt = RollsMary.Share.Utils.Now;
            }).ToArray();
        }

        private SeteVoucherResult[] SetVoucherResult(string pBookingStatus, long pUpdBy) {
            pBookingStatus = pBookingStatus.IsNull(string.Empty);

            if (new[] { "CL", "UQ", "RF" }.Contains(pBookingStatus))
                VoucherLst.Foreach(item => item.wStatus = "T");

            return VoucherLst.Foreach(item => {
                item.wCrtBy = item.wCrtBy > 0 ? item.wCrtBy : pUpdBy;
                item.wCrtDt = RollsMary.Share.Utils.Now;
                item.wUpdBy = pUpdBy;
                item.wUpdDt = RollsMary.Share.Utils.Now;
            }).ToArray();
        }

        // 手續費
        private async Task<string> AddBookingFee(long pExpenseSubType = 0) {
            var _chargeGuid = string.Empty;

            if (new[] { 10000000010031, 10000000010032 }.Contains(pExpenseSubType)) {
                var _personRid = string.Empty;

                // “其他消费”关联到指定客户
                if (pExpenseSubType == 10000000010031) _personRid = __personRidCO;
                if (pExpenseSubType == 10000000010032) _personRid = __personRidRF;
                // 清空對應關聯客戶
                if (pExpenseSubType == 10000000010031) __personRidCO = string.Empty;
                if (pExpenseSubType == 10000000010032) __personRidRF = string.Empty;

                var _bookingResult = this.BookingResult;

                var _addExp = new AdditionalExpensesDetails() {
                    wPersonRid = _personRid,
                    wOrderNo = BookingHeliResult.wOrderNo,
                    wBookingId = BookingHeliResult.wBookingRid,
                    wTotalAmt = BookingHeliResult.wHandlingFee,
                    wPaymentMethod = BookingHeliResult.wPaymentMethod,
                    wCurrcode = BookingHeliResult.wCurrCode,
                    wExpenseSubtype = pExpenseSubType,
                    pAdditionalExpensesServiceCounter = new AdditionalExpenseServiceCounter {
                        wAccountRequested = _bookingResult.wReqAgentCodeIn,
                        wDebitStrCounter = _bookingResult.wDebitCounterRid.ToString(),
                        wAssistantBooker = _bookingResult.wAsstBooker,
                        wAssistantBookerPhn = _bookingResult.wAssBookerTel,
                        wDebitAccount = _bookingResult.wDebitAgentCodeIn,
                        wDebitAccountName = _bookingResult.wDebitCustomerRid.ToString(),
                        wDebitClientAccount = _bookingResult.wDebitCustomerRid.ToString(),
                        wClientRequested = _bookingResult.wReqCustomerRid.ToString(),
                        wDepartmentRequested = _bookingResult.wReqDepartment,
                        wReqStrCounter = _bookingResult.wReqCounterRid.ToString(),
                        wStaffRequested = _bookingResult.wReqUserRid.ToString(),
                        wAgentCode1 = _bookingResult.wDebitAgentCodeIn,
                        wAgentCode2 = _bookingResult.wReqAgentCodeIn,
                        wDebitDate = UcDebitDateVM.wDebitDate,
                        wExpDt = UcDebitDateVM.wExpenseDateTime,
                        wEventCodeRid = _bookingResult.wEventCodeRid,
                        wDeptFollwedCd = _bookingResult.wDeptFollwedCd,
                        wStaffTelephone = _bookingResult.wStaffTelephone,
                        wStaffFollwedRid = _bookingResult.wStaffFollwedRid,
                        wOwnerAuthTelephone = _bookingResult.wOwnerAuthTelephone,
                        wAsstBookerEmail = _bookingResult.wAsstBookerEmail
                    }
                };

                ModelBase _param = new ModelBase() { bData = _addExp, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bMsg = "Heli";
                _param.bPageActionType = "AdditionalExpenseDetails";
                _param.bRowID = BookingHeliResult.wBookingRid;
                CreatePopup(typeof(AdditionalExpensesInfoDtlView), "AdditionalExpensesInfoDtlView", _param, true, ActionType.INSERT, true, false);

                if (_param.bPageActionType.Equals("AdditionalExpenseDetails") && !string.IsNullOrEmpty(_param.bGuid)) {
                    _chargeGuid = _param.bGuid;
                }

                // 添加完手續費后重新Load一次其他消費（在Send SMS之前就已經Load過整張單，如果此處不重新Load，新加的Record會出不來）
                this.LoadAdditionalExpenseDataCallback(await Task.Run(() => LoadAdditionalExpenseData(BookingHeliResult.wBookingRid)));
            }

            return _chargeGuid;
        }


        public void SetDefualtValue(ActionBookingHeliRt rt) {
            string _bookingStatus = BookingHeliResult?.wBookingStatus ?? "P";
            if (_bookingStatus == "P" || _bookingStatus == "RF" || _bookingStatus == "CL" || _bookingStatus == "UQ") {
                rt.pBookingResult.wReqDepartment = rt.pBookingResult.wReqDepartment.IsNull("0");
                rt.pBookingHeliResult.wPaymentMethod = rt.pBookingHeliResult.wPaymentMethod.IsNull("DA");
                rt.pBookingHeliResult.wRouteRid = rt.pBookingHeliResult.wRouteRid < 0 ? 0 : rt.pBookingHeliResult.wRouteRid;
                rt.pBookingHeliResult.wCurrCode = rt.pBookingHeliResult.wCurrCode.IsNull("AUD");
                rt.pBookingHeliResult.wOrderNo = rt.pBookingHeliResult.wOrderNo.IsNull("0");
                rt.pBookingHeliResult.wBookingLocation = rt.pBookingHeliResult.wBookingLocation.IsNull("0");
            }
        }
        #endregion

        #region Delete Booking
        private async Task<bool> DeleteBookingResult() {
            var hasError = true;

            try {
                // Check經手人，如果沒有，提示經手人錯誤
                long _wUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
                if (_wUpdBy <= 0)
                    throw new ArgumentException(Lang.global_msgMissActionCode);

                this.IsBusy = true;

                var _result = __oldBookingHeliResult;

                var _rt = new ActionBookingHeliRt {
                    bActionType = 'D',
                    bNonceToken = __nonceGuid,
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };
                _rt.pBookingResult = SetBookingResult(_result, _wUpdBy);
                _rt.pBookingHeliResult = SetBookingHeliResult(_result, _wUpdBy);
                _rt.pVoucherLst = null; // 傳空值，刪除所有使用的消費券

                var _rp = await Task.Run(() => __repository.ActionBookingHeli(_rt, _result.wBookingRid, ActionType.DELETE));
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Heli Delete", _rp.msg));
                } else {
                    hasError = false;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Heli Delete", e.Message));
            } finally {
                this.IsBusy = false;
            }

            return hasError;
        }

        private SetBookingResult SetBookingResult(GetBookingHeliByBookingRidResult result, long pUpdBy) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRid,
                wCancelBy = pUpdBy,
                wUpdBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetBookingHeliResult SetBookingHeliResult(GetBookingHeliByBookingRidResult result, long pUpdBy) {
            return result == null ? null : new GetBookingHeliResult {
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
            if (BookingResult.RowID <= 0 || BookingHeliResult.wBookingRid <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingFirst);
            } else {
                Before_CloseCommand();
                base.Run_CloseCommand();

                var actionBooking = new ActionBookingHeliRt { bIp = LoginInfo.wCurrentIp };
                actionBooking.pBookingResult = this.SetBookingResult("P", 0);
                actionBooking.pBookingHeliResult = this.SetBookingHeliResult("P", 0);

                var _param = new ModelBase() {
                    bRowID = ParamIn.bRowID,
                    bData = actionBooking,
                    bActionType = ActionType.COPY,
                    bFunctionCd = ViewModelCode.HELICOPTERTICKETBOOKINGLST
                };
                CreatePopup(typeof(BookingHeliDtlView), string.Empty, _param, true, _param.bActionType);
            }
        }


        #endregion

        #region CashTransfer
        private async void AddCashTransfer() {
            if (__oldBookingHeliResult.wPaymentMethod == PaymentMethod &&
                BookingResult.RowID > 0 &&
                BookingResult.wDebitAgentCodeIn == UcStrCounterAndAccountVM.wDebitAccount &&
                BookingResult.wDebitCounterRid == UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>()) {
                var _result = new GetBookingByCashTransferResult() {
                    RowID = BookingResult.RowID,
                    wDebitAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount,
                    wDebitCounterRid = UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>()
                };
                ModelBase _param = new ModelBase() { bData = _result, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                CreatePopup(typeof(CashTransferDtlView), string.Empty, _param, true, ActionType.UPDATE);

                UcCashTransferVM.BookingRid = BookingResult.RowID;
                await UcCashTransferVM.LoadData();

                if (UcCashTransferVM.CashTransferLst_UserControlData?.Count() > 0) {
                    BookingHeliResult.wReceiptNo = string.Join(",", UcCashTransferVM.CashTransferLst_UserControlData.Select(item => item.wRefNo));
                    IsPaymentMethod_DC = false;
                }
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingFirst);
            }
        }

        private async void EditCashTransfer(object pRecord) {
            var _result = pRecord as GetCashTransferLst_UserControlResult;
            ModelBase _param = new ModelBase() { bRowID = _result.RowID, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            CreatePopup(typeof(CashTransferDtlView), string.Empty, _param, true, ActionType.UPDATE);

            UcCashTransferVM.BookingRid = BookingResult.RowID;
            await UcCashTransferVM.LoadData();
        }

        private async void OpenRelatedCashTransfer() {
            if (BookingResult.RowID > 0) {
                var _result = new GetCashTransferByBookingResult() { wOutAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount, wCrtDt = (DateTime)UcDebitDateVM.wDebitDate };
                ModelBase _param = new ModelBase() { bData = _result, bFunctionCd = FunctionCd, bRowID = BookingResult.RowID, bRefNo = "" };
                CreatePopup(typeof(UcRelatedCashTransferView), string.Empty, _param, true);

                if (!string.IsNullOrEmpty(_param.bRefNo) && BookingHeliResult.wReceiptNo != _param.bRefNo)
                    BookingHeliResult.wReceiptNo = _param.bRefNo;

                UcCashTransferVM.BookingRid = BookingResult.RowID;
                await UcCashTransferVM.LoadData();
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingFirst);
            }
        }
        #endregion

        #region AdditonalExpense
        private async void AddAdditonalExpense() {
            if (BookingHeliResult.RowID <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingFirst);
            } else {
                var _additionalExpensesDetails = new AdditionalExpensesDetails();
                _additionalExpensesDetails.pAdditionalExpensesServiceCounter = Utils.SetAdditionalExpensesServiceCounter(UcStrCounterAndAccountVM, UcDebitDateVM, UcTravelPackageVM.wEventCodeRid);

                ModelBase _param = new ModelBase() { bData = _additionalExpensesDetails, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bMsg = "Heli";
                _param.bPageActionType = "AdditionalExpenseDetails";
                _param.bRowID = BookingResult.RowID;
                CreatePopup(typeof(AdditionalExpensesInfoDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                //when save, it will change to update
                if (_param.bActionType == ActionType.UPDATE) {
                    //其他消費保存后就不能再點擊完成鍵
                    Set_CommandEnable(CommandLst.Ext4Command, false);
                }

                this.LoadAdditionalExpenseDataCallback(await Task.Run(() => LoadAdditionalExpenseData(BookingHeliResult.wBookingRid)));
            }
        }

        private async void EditAdditonalExpense(object pRecord) {
            var _result = pRecord as AdditionalExpensesDetails;

            ModelBase _param = new ModelBase() { bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bPageActionType = "AdditionalExpenseDetails";
            _param.bRowID = _result.wBookingRefRid;
            _param.bMsg = "Heli";
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), string.Empty, _param, true, ActionType.UPDATE, true, false);

            this.LoadAdditionalExpenseDataCallback(await Task.Run(() => LoadAdditionalExpenseData(BookingHeliResult.wBookingRid)));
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
                    this.LoadAdditionalExpenseDataCallback(await Task.Run(() => LoadAdditionalExpenseData(BookingHeliResult.wBookingRid)));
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
                var _lst = UcAdditionalExpensesLstVM.AdditionalExpensesList.Where(item => item.wBookingStatus.ToUpper().Equals("C") || item.wBookingStatus.ToUpper().Equals("P"));
                BookingHeliResult.wAdditionalExp = _lst.Sum(item => item.wTotalAmt);
            } else {
                BookingHeliResult.wAdditionalExp = 0;
            }
        }

        // 未完成其他消费数量
        private void ShowAddionalExpInProgressMsg(bool pDisplayMsg = false) {
            var _unCompletedCount = UcAdditionalExpensesLstVM?.AdditionalExpensesList?.Count(x => x.wBookingStatus == "P");
            if (_unCompletedCount > 0) {
                if (pDisplayMsg && BookingHeliResult.wBookingStatus == "C")
                    ShowMessage(DialogType.Information, string.Format(Lang.Msg_AdditionalExpensesInInProgress, _unCompletedCount));
                else
                    AddionalExpInProgressMsg = string.Format(Lang.Msg_AdditionalExpensesInInProgress, _unCompletedCount);
            } else
                AddionalExpInProgressMsg = string.Empty;
        }
        #endregion

        #region Passenger
        private void AddPassenger() {
            if (BookingResult.RowID > 0 && BookingHeliResult.wBookingRid > 0) {
                UcPassengerInfoModel _passenger = SetPassengerDetails(null);
                _passenger.wPassengerSeqNo = (PassengerLst.Max(x => x.wPassengerSeqNo) ?? 0) + 1;
                _passenger.GetPassengerDetailsResult.wPassengerSeqNo = (PassengerLst.Max(x => x.wPassengerSeqNo) ?? 0) + 1;

                //Note : This List contains only 2 elements, first, passenger info data,  and second, its copy of original one that can be used to reset data.
                var _passengerLst = new List<UcPassengerInfoModel>();
                //Actual passenger info data, the first element
                _passengerLst.Add(_passenger);
                //Original passenger info data, the second element
                _passengerLst.Add(_passenger);

                ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bData = _passengerLst;
                _param.bMsg = BookingType.HELI.ToString();
                _param.bPageActionType = "AddPassengerInfoPageGridDetails";
                CreatePopup(typeof(UcPassengerInfoView), string.Empty, _param, true, ActionType.INSERT);

                if (_param.bPageActionType.Equals("AddPassengerInfoPageGridDetails") && _param.bData != null) {
                    SetPassengerLst(_param);
                }

                // GetPriceCostAndHandlingFee();
                CalculateTotalAmt();
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingFirst);
            }
        }

        private void EditPassenger(GetPassengerByBookingRidResult result) {
            // 如果包機狀態下，修改行程，沒有保存就Edit小單，在小單Save，但是大單放棄Save，可能會導致航線、出發時間不一致
            // 此處Popup Message，先保存后才能Edit小單
            if (BookingHeliResult.wBookingStatus == "CO") {
                ShowMessage(DialogType.Caution, Lang.txtChangingHeliOrder);
            } else {
                // SMS
                long _passengerRid = result.RowID;

                //Note : This List contains only 2 elements, first, passenger info data,  and second, its copy of original one that can be used to reset data.
                var _passengerLst = new List<UcPassengerInfoModel>();
                //Actual passenger info data, the first element
                UcPassengerInfoModel _passenger = SetPassengerDetails(result);
                _passenger.wRouteRid = RouteRID; ;
                _passenger.wTicketPrice = UnitPrice;
                //處理中狀態，修改了大單的出發日期，客戶資料那裡的出發日期要跟著變化
                _passenger.wDepartDt = BookingHeliResult.wBookingStatus == "P" ? DepartDt : result.wTakeOffDt;
                _passengerLst.Add(_passenger);

                //Original passenger info data, the second element
                result = __oldPassengerLst?.FirstOrDefault(item => item.RowID == result.RowID && item.wPassengerSeqNo == result.wPassengerSeqNo); // Reload original data
                _passenger = SetPassengerDetails(result);
                _passenger.wRouteRid = RouteRID; ;
                _passenger.wTicketPrice = UnitPrice;
                //處理中狀態，修改了大單的出發日期，客戶資料那裡的出發日期要跟著變化
                _passenger.wDepartDt = BookingHeliResult.wBookingStatus == "P" ? DepartDt : result.wTakeOffDt;
                _passengerLst.Add(_passenger);

                ModelBase _param = new ModelBase() { bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
                _param.bRowID = result.wPersonRid;
                _param.bData = _passengerLst;
                _param.bMsg = BookingType.HELI.ToString();
                _param.bPageActionType = "UpdatePassengerInfoPageGridDetails";
                CreatePopup(typeof(UcPassengerInfoView), string.Empty, _param, true, ActionType.UPDATE);

                if (_param.bPageActionType.Equals("UpdatePassengerInfoPageGridDetails") && _param.bData != null) {
                    SetPassengerLst(_param);

                    _passenger = (_param.bData as List<UcPassengerInfoModel>)?.FirstOrDefault();
                    if (_passenger != null) {
                        // 小單更改行程
                        if (result.wChangeOrderCount != _passenger.GetPassengerDetailsResult?.wChangeOrderCount) {
                            if (string.IsNullOrWhiteSpace(__personRidCO)) {
                                __personRidCO = _param.bRowID.ToString();
                            } else if (!__personRidCO.Contains(_param.bRowID.ToString())) {
                                __personRidCO += "," + _param.bRowID.ToString();
                            }
                        }

                        // 小單退款
                        if (_passenger.GetPassengerDetailsResult?.wPassengerBookingStatus == "RF") {
                            if (result.wPassengerBookingStatus != _passenger.GetPassengerDetailsResult?.wPassengerBookingStatus) {
                                if (string.IsNullOrWhiteSpace(__personRidRF)) {
                                    __personRidRF = _param.bRowID.ToString();
                                } else if (!__personRidRF.Contains(_param.bRowID.ToString())) {
                                    __personRidRF += "," + _param.bRowID.ToString();
                                }
                            }
                        }
                    }

                    //Set For SMS Info
                    if (ParamIn.bActionType != ActionType.INSERT && BookingHeliResult.wBookingStatus != "P") {
                        SetPassengerActionType(_passengerRid);
                    }
                }
            }
        }

        private UcPassengerInfoModel SetPassengerDetails(GetPassengerByBookingRidResult result) {
            var _passenger = new UcPassengerInfoModel();

            _passenger.ReqAgentCode = UcStrCounterAndAccountVM.wAccountRequested;

            if (result != null) {
                //Open Passenger Info Page from booking page to update data
                _passenger.GetPassengerDetailsResult = (GetPassengerByBookingRidResult)RollsMary.Share.Utils.CloneObject(result);
                _passenger.PassengerBookingStatus = result.wPassengerBookingStatus;
                _passenger.BookingStatus = BookingHeliResult.wBookingStatus;
                _passenger.ReqAgentCodeIn = result.wRequesterAcc;
                _passenger.GetPassengerDetailsResult.wRouteRid = result.wRouteRid;
                _passenger.GetPassengerDetailsResult.wAmount = result.wAmount;
                _passenger.GetPassengerDetailsResult.wTakeOffDt = result.wTakeOffDt;
                _passenger.BookingRefNo = Utils.GetPassengerRefNo(BookingResult.wRefNo, _passenger.GetPassengerDetailsResult.wPassengerSeqNo);
                _passenger.wPassengerSeqNo = result.wPassengerSeqNo.GetValueOrDefault(0);

                var _setPassengerTravelDocLst = new List<SetPassengerTravelDocResult>();
                if (this.__setPassengerTravelDocLst?.Count > 0)
                    _setPassengerTravelDocLst.AddRange(this.__setPassengerTravelDocLst.Where(item => item.wSeqNo == result.wPassengerSeqNo));

                _passenger.SetPassengerTravelDocResult = _setPassengerTravelDocLst;
            } else {
                _passenger.GetPassengerDetailsResult = new GetPassengerByBookingRidResult {
                    RowID = 0,
                    wStatus = "A",
                    wRouteRid = RouteRID,
                    wTakeOffDt = DepartDt,
                    wPassengerBookingStatus = string.Empty,
                    wCrtDt = RollsMary.Share.Utils.Now
                };

                _passenger.wTicketPrice = BookingHeliResult.wUnitAmt;
                _passenger.ReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested.TryParse<long>();
                _passenger.GetPassengerDetailsResult.wPassengerSeqNo = (PassengerLst.Max(x => x.wPassengerSeqNo) ?? 0) + 1;
                _passenger.BookingRefNo = Utils.GetPassengerRefNo(BookingResult.wRefNo, _passenger.GetPassengerDetailsResult.wPassengerSeqNo);
            }

            _passenger.BookingType = BookingType.HELI;
            _passenger.wHandlingFee = BookingHeliResult.wHandlingFee;
            _passenger.wTicketPrice = IsCharteredFlight ? BookingHeliResult.wTotalAmt : BookingHeliResult.wUnitAmt;
            _passenger.wDepartDt = BookingHeliResult.wDepartDt;
            _passenger.wDebitDt = UcDebitDateVM.wDebitDate;
            _passenger.wExpDt = UcDebitDateVM.wExpenseDateTime;
            _passenger.IsCharteredFlight = IsCharteredFlight;
            _passenger.BookingRid = BookingHeliResult.wBookingRid;
            _passenger.BookingStatus = BookingHeliResult.wBookingStatus;

            return _passenger;
        }

        private void SetPassengerLst(ModelBase pRtn) {
            //Get edited data
            var _passenger = (pRtn.bData as List<UcPassengerInfoModel>)?.FirstOrDefault();

            if (_passenger != null) {
                // 小單更改行程
                __isPassengerCO |= _passenger.GetPassengerDetailsResult.wPassengerBookingStatus == "CO";
                // 小單退款
                __isPassengerRF |= _passenger.GetPassengerDetailsResult.wPassengerBookingStatus == "RF";

                // 刪除舊的緩存記錄
                if (_passenger.GetPassengerDetailsResult.RowID > 0) {
                    PassengerLst.Remove(PassengerLst.FirstOrDefault(x => x.RowID == _passenger.GetPassengerDetailsResult.RowID));
                } else if (PassengerLst.Count > 0) {
                    PassengerLst.Remove(PassengerLst.FirstOrDefault(x => x.wPassengerSeqNo == _passenger.GetPassengerDetailsResult.wPassengerSeqNo));
                }

                _passenger.GetPassengerDetailsResult.wBookingRid = BookingHeliResult.wBookingRid;
                _passenger.GetPassengerDetailsResult.wRefNo = Utils.GetPassengerRefNo(BookingResult.wRefNo, _passenger.GetPassengerDetailsResult.wPassengerSeqNo);
                this.PassengerLst.Add(_passenger.GetPassengerDetailsResult);

                //Note : OriginalGetPassengerDetailsByBookingIdResult is used to revert change when edit passenger info data again
                if (!(__oldPassengerLst?.Count(item => item.wPassengerSeqNo == _passenger.GetPassengerDetailsResult.wPassengerSeqNo) > 0))
                    __oldPassengerLst.Add(_passenger.GetPassengerDetailsResult);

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

            this.UpdatePassengerStatus(BookingHeliResult.wBookingStatus);

            RefundBookingByPassengerBookingStatus();
        }

        private void DeletePassenger(object pRecord) {
            Check_ActionCodeProcess("DELPASSENGER", new ModelBase() { bData = pRecord }, "HELICOPTERTICKETBOOKINGDTL");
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


            RefundBookingByPassengerBookingStatus();
            Quantity = PassengerLst.Count(item => item.wStatus == "A" && item.wPassengerBookingStatus != "DL");
        }

        private void UpdatePassengerStatus(string pBookingStatus) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            var passengerBookingStatus = new[] { "CL", "UQ" }.Contains(pBookingStatus) ? "CL" : pBookingStatus;
            PassengerLst.Where(item => item.wStatus == "A" && item.wPassengerBookingStatus != "DL" && item.wPassengerBookingStatus != "RF").Foreach(item => item.wPassengerBookingStatus = passengerBookingStatus);

            //数量只包含状态：处理中（P）、完成（C）、取消（CL）、退款（RF）不包含删除（DL）
            Quantity = PassengerLst.Count(item => item.wStatus == "A" && item.wPassengerBookingStatus != "DL");
        }

        private void RefundBookingByPassengerBookingStatus() {
            if (PassengerLst.Count(x => x.wStatus == "A") > 0 && PassengerLst.Count(x => x.wStatus == "A") == PassengerLst.Count(x => x.wStatus == "A" && x.wPassengerBookingStatus == "RF")) {
                RefundActions();
            }
        }

        private bool ValidatePassengerBookingStatus(string pBookingStatus) {
            if (PassengerLst.Count(item => item.wPassengerBookingStatus == "CO") > 0) {
                ShowMessage(DialogType.Information, Lang.msgPassChangeOrderValidation);
                return false;
            }

            return true;
        }

        private void SetPassengerActionType(long pPassengerRid) {
            string _action = string.Empty;
            if (__isPassengerCO) {
                _action = "CO";
            } else if (__isPassengerRF) {
                _action = "RF";
            }

            if (!string.IsNullOrWhiteSpace(_action)) {
                if (__changePassengerActionLst.Count(item => item.RowID == pPassengerRid) == 0) {
                    // Add
                    __changePassengerActionLst.Add(new AirTicketChangeModel { wChangeActionType = _action, RowID = pPassengerRid });
                } else {
                    // update
                    __changePassengerActionLst.Where(item => item.RowID == pPassengerRid).Foreach(item => item.wChangeActionType = _action);
                }
            }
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
                ShowMessage(DialogType.Information, Lang.msg_saveBookingFirst);
            }
        }

        private void AddVoucherLst(ModelBase pRtn) {
            var _lst = pRtn.bData as List<GetVoucherResult>;

            if (_lst?.Count > 0) {
                foreach (var item in _lst) {
                    var _voucher = new SeteVoucherResult {
                        wVoucherRid = item.RowID,
                        wBookingRid = BookingHeliResult.wBookingRid <= 0 ? 0 : BookingHeliResult.wBookingRid,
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
                case "DA": //Debit in account
                case "ST-CASH": //Sun Travel-Cash
                case "ST-AP": //Sun Travel-Alipay
                case "ST-BT": //Sun Travel-Bank Transfer
                case "ST-CC": //Sun Travel-Credit Card
                case "ST-WC": // Sun Travel-WeChat
                case "PR": //Program
                    BookingHeliResult.wExpAmt = TotalAmount;
                    break;
                case "GC": //Gifts from company
                    BookingHeliResult.wExpAmt = TotalAmount;
                    break;
                default:
                    BookingHeliResult.wExpAmt = 0;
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


        private void CalculateTotalAmt() {
            TotalAmount = IsCharteredFlight ? UnitPrice : UnitPrice * Quantity;
        }

        private bool UpdateCharteredFlight() {
            bool _isFlag = true;

            if (!this.IsInitState && PassengerLst.Count > 0) {
                if (MessageBox.Show(Lang.msgConfirmClientAddedToBookingMightGetAffected, Lang.global_txtAskConfirm, MessageBoxButton.YesNo).Equals(MessageBoxResult.Yes)) {
                    UpdateUnitPriceAndCost(__heliPriceCostAndHandlingFeeResult);
                } else {
                    _isFlag = false;
                }
            } else {
                //GetPriceCostAndHandlingFee();
                CalculateTotalAmt();
                UpdateUnitPriceAndCost(__heliPriceCostAndHandlingFeeResult);
            }
            return _isFlag;
        }

        //private void UpdatePriceAndCost(GetPriceCostAndHandlingFeeResult pPriceCostAndHandlingFeeResult) {
        //    //已完成和已退款的单 不需要更新成本和单价
        //    if (BookingHeliResult.wBookingStatus != "C" && BookingHeliResult.wBookingStatus != "RF") {
        //        if (pPriceCostAndHandlingFeeResult != null) {
        //            if (IsCharteredFlight) {
        //                Cost = pPriceCostAndHandlingFeeResult.wCharteredCost;
        //                UnitPrice = pPriceCostAndHandlingFeeResult.wCharteredAmount;
        //                BookingHeliResult.wHandlingFee = pPriceCostAndHandlingFeeResult.wCharteredHandlingFee;
        //            } else {
        //                Cost = pPriceCostAndHandlingFeeResult.wCost * Quantity;
        //                UnitPrice = pPriceCostAndHandlingFeeResult.wAmount;
        //                BookingHeliResult.wHandlingFee = pPriceCostAndHandlingFeeResult.wHandlingFee.GetValueOrDefault();
        //            }
        //        }
        //    }
        //}

        private void UpdateUnitPriceAndCost(GetPriceCostAndHandlingFeeResult pPriceCostAndHandlingFeeResult) {
            //已完成和已退款的单 不需要更新成本和单价
            if (__oldBookingHeliResult != null && __oldBookingHeliResult.wBookingStatus != "C" && __oldBookingHeliResult.wBookingStatus != "RF") {
                if (pPriceCostAndHandlingFeeResult != null) {
                    if (IsCharteredFlight) {
                        Cost = pPriceCostAndHandlingFeeResult.wCharteredCost;
                        UnitPrice = pPriceCostAndHandlingFeeResult.wCharteredAmount;
                        BookingHeliResult.wHandlingFee = pPriceCostAndHandlingFeeResult.wCharteredHandlingFee;
                    } else {
                        Cost = pPriceCostAndHandlingFeeResult.wCost * Quantity;
                        UnitPrice = pPriceCostAndHandlingFeeResult.wAmount;
                        BookingHeliResult.wHandlingFee = pPriceCostAndHandlingFeeResult.wHandlingFee.GetValueOrDefault();
                    }
                } else {
                    UnitPrice = 0;
                    Cost = 0;
                }
            }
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
            UcDebitDateVM.Status = BookingHeliResult.wBookingStatus;
            UcDebitDateVM.wCancelDate = BookingResult.wCancelDt;
            UcDebitDateVM.wCancelDebitDate = BookingResult.wCancelDebitDt;
            UcDebitDateVM.wCancelReason = BookingResult.wCancelReasonCd;
            UcDebitDateVM.wOtherReason = BookingResult.wOtherReason;

            //Assign Travel Package Id
            UcTravelPackageVM.IsUseTravelPackage = BookingResult.wUseTravelPkg == 'Y';
            UcTravelPackageVM.wTravePkgRid = BookingResult.wTravePkgRid.ToString();
            UcTravelPackageVM.wEventCodeRid = BookingResult.wEventCodeRid;
            if (UcTravelPackageVM.EventCodeLst?.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0)
                UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.FirstOrDefault(item => item.Key == UcTravelPackageVM.wEventCodeRid.ToString());
        }

        private void UpdateBookingHeliData() {
            RouteRID = BookingHeliResult.wRouteRid;
            Cost = BookingHeliResult.wCost;
            UnitPrice = BookingHeliResult.wUnitAmt;
            Quantity = BookingHeliResult.wQuantity;
            TotalAmount = BookingHeliResult.wTotalAmt;
            PaymentMethod = BookingHeliResult.wPaymentMethod;
            IsChangeOrder = BookingHeliResult.wChangeOrderCount > 0;
            IsCharteredFlight = BookingHeliResult.wIsCharteredFlight == 'Y';
            DepartDt = BookingHeliResult.wDepartDateTime.TryParse<DateTime>(BookingHeliResult.wDepartDt);

            UcDebitDateVM.UcUpdatedbyVM.IsShow = true;
            UcDebitDateVM.UcUpdatedbyVM.wUpdByCName = BookingHeliResult.wUpdByCName;
            UcDebitDateVM.UcUpdatedbyVM.wUpdDt = BookingHeliResult.wUpdDt;
            UcDebitDateVM.UcUpdatedbyVM.wCreateDate = BookingHeliResult.wCrtDt;
            UcDebitDateVM.UcUpdatedbyVM.wCreatedByCName = BookingHeliResult.wCreatedByCName;

            //即使被T掉的数据也能显示出来
            SelectedRoute = CRM.Share.Global.OptionLst.RouteLst.GetHeliRouteLst(true)?.FirstOrDefault(item => item.Key == BookingHeliResult.wRouteRid.ToString());
        }

        private void UpdateBookingDataByCopy(SetBookingResult pBookingResult) {
            BookingResult.wDebitCounterRid = pBookingResult.wDebitCounterRid;
            BookingResult.wReqCounterRid = pBookingResult.wReqCounterRid;
            BookingResult.wReqAgentCodeIn = pBookingResult.wReqAgentCodeIn;
            BookingResult.wDebitAgentCodeIn = pBookingResult.wDebitAgentCodeIn;
            BookingResult.wAsstBooker = pBookingResult.wAsstBooker;
            BookingResult.wAssBookerTel = pBookingResult.wAssBookerTel;
            BookingResult.wReqCustomerRid = pBookingResult.wReqCustomerRid;
            BookingResult.wReqDepartment = pBookingResult.wReqDepartment;
            BookingResult.wReqUserRid = pBookingResult.wReqUserRid;
            BookingResult.wDebitCustomerRid = pBookingResult.wDebitCustomerRid;
            BookingResult.wApprovalAgentCodeIn = pBookingResult.wApprovalAgentCodeIn;
            BookingResult.wAsstBookerEmail = pBookingResult.wAsstBookerEmail;
            BookingResult.wDeptFollwedCd = pBookingResult.wDeptFollwedCd;
            BookingResult.wStaffFollwedRid = pBookingResult.wStaffFollwedRid;
            BookingResult.wStaffTelephone = pBookingResult.wStaffTelephone;
            BookingResult.wOwnerAuthTelephone = pBookingResult.wOwnerAuthTelephone;
            BookingResult.wDepositAmt = 0;
            BookingResult.wEventCodeRid = pBookingResult.wEventCodeRid;
            BookingResult.wTravePkgRid = pBookingResult.wTravePkgRid;
            BookingResult.wIsUser = pBookingResult.wIsUser;
            BookingResult.wCoordinator = pBookingResult.wCoordinator;
            BookingResult.wUser = pBookingResult.wUser;
            BookingResult.wProgramCentreRid = pBookingResult.wProgramCentreRid;
        }

        private void UpdateBookingHeliByCopy(GetBookingHeliResult pBookingHeliResult) {
            Cost = 0;
            Quantity = 0;
            TotalAmount = 0;
            UnitPrice = pBookingHeliResult.wUnitAmt;
            PaymentMethod = pBookingHeliResult.wPaymentMethod;
            RouteRID = pBookingHeliResult.wRouteRid;
            IsCharteredFlight = BookingHeliResult.wIsCharteredFlight == 'Y';
            DepartDt = BookingHeliResult.wDepartDateTime.TryParse<DateTime>(pBookingHeliResult.wDepartDt);

            SelectedRoute = RouteLst?.FirstOrDefault(item => item.Key == RouteRID.ToString());

            BookingHeliResult.wDepartDt = BookingHeliResult.wDepartDateTime.TryParse<DateTime>(pBookingHeliResult.wDepartDt);
            BookingHeliResult.wOrderNo = pBookingHeliResult.wOrderNo;
            BookingHeliResult.wUseBlackCardFlag = pBookingHeliResult.wUseBlackCardFlag;
            BookingHeliResult.wRouteRid = pBookingHeliResult.wRouteRid;
            BookingHeliResult.wBookingLocation = pBookingHeliResult.wBookingLocation;
            BookingHeliResult.wHandlingFee = pBookingHeliResult.wHandlingFee;
            BookingHeliResult.wExpAmt = pBookingHeliResult.wExpAmt;
            BookingHeliResult.wCurrCode = pBookingHeliResult.wCurrCode;
            BookingHeliResult.wRemark = pBookingHeliResult.wRemark;
            BookingHeliResult.wReceiptNo = pBookingHeliResult.wReceiptNo;
            BookingHeliResult.wSeqNo = pBookingHeliResult.wSeqNo;
            BookingHeliResult.wTicketId = pBookingHeliResult.wTicketId;
            BookingHeliResult.wPaymentMethod = pBookingHeliResult.wPaymentMethod;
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
            BookingHeliResult.wCurrCode = "HKD";
            UcDebitDateVM.wExpenseDateTime = DateTime.Now;
        }

        private void LockUnLockFields(string pBookingStatus) {
            /* ----- Grid Visibility Common Code Started ----- */
            UpdateGridVisibilityHandler(pBookingStatus);
            UcAdditionalExpensesLstVM.IsVisibleAddAdditionalExpBtn = AdditionalExpGridStatusHandler.AddVisibility;
            UcAdditionalExpensesLstVM.IsVisibleDeleteAdditionalExpBtn = AdditionalExpGridStatusHandler.DeleteVisibility;
            UcAdditionalExpensesLstVM.IsVisibleEditAdditionalExpBtn = AdditionalExpGridStatusHandler.EditVisibility;
            /* ----- Grid Visibility Common Code Ended ----- */

            IsNotCancelled = true;
            IsReceiptShow = false;
            IsRouteAndDateEnabled = false;

            if (ParamIn.bActionType == ActionType.UPDATE) {
                this.SetCopyButtonVisible();
            }

            //Booking Related Expenses Transaction
            UcBookingRelatedExpTranVM.IsVisible = true;

            if (string.IsNullOrWhiteSpace(pBookingStatus)) {
                IsReceiptShow = true;
                IsPaymentInProgress = true;
                IsRouteAndDateEnabled = true;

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
                IsPaymentMethod_DC = (this.SelectedProgram?.Key).TryParse<long>() <= 0;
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
                IsPaymentInProgress = true;
                IsRouteAndDateEnabled = true;
                IsAdditionalEnable = true;
                IsPaymentMethod_DC = (this.SelectedProgram?.Key).TryParse<long>() <= 0;
                IsProgramIDEnabled = true;
            } else if (pBookingStatus.ToLower().Equals("c")) { // Completed
                IsRouteAndDateEnabled = false;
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
                UcStrCounterAndAccountVM.IsOwnerEnable = true;
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                UcTravelPackageVM.IsEnable = true;

                // Booking Date fields
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;

                //Debit Date Control
                UcDebitDateVM.IsCancelVisible = false;
                IsAdditionalEnable = true;
                IsProgramIDEnabled = false;
            } else if (pBookingStatus.ToLower().Equals("cl") || pBookingStatus.ToLower().Equals("rf")) { // Cancelled
                IsNotCancelled = false;
                IsPaymentInProgress = false;
                IsPaymentMethod_DC = false;
                IsRouteAndDateEnabled = false;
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
                UcDebitDateVM.IsCancelVisible = true;
                if (pBookingStatus.ToLower().Equals("rf")) {
                    UcDebitDateVM.IsCancelDebitVisible = true;
                }
                IsAdditionalEnable = true;
                IsProgramIDEnabled = false;
            } else if (pBookingStatus.ToLower().Equals("uq")) { // unqualified
                IsNotCancelled = false;
                IsPaymentInProgress = false;
                IsPaymentMethod_DC = false;
                IsRouteAndDateEnabled = false;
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
                IsAdditionalEnable = true;
                IsProgramIDEnabled = false;
            } else if (pBookingStatus.ToLower().Equals("co")) {
                IsRouteAndDateEnabled = true;
                IsChangeOrder = true;
                IsProgramIDEnabled = false;
            } else if (pBookingStatus.ToLower().Equals("dl")) {
                IsCounterViewEnable = false;
                IsBookingEnable = false;
                IsClientEnable = false;
                IsVoucherEnable = false;
                IsAdditionalEnable = false;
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
                UcTravelPackageVM.IsEnable = false;

                // Booking Date fields
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;
                IsAdditionalEnable = true;
                IsProgramIDEnabled = false;
            }
        }

        private void KeepOldBookingResult() {
            __oldBookingResult = (GetBookingResult)RollsMary.Share.Utils.CloneObject(BookingResult);
            __oldBookingHeliResult = (GetBookingHeliByBookingRidResult)RollsMary.Share.Utils.CloneObject(BookingHeliResult);
        }
        #endregion

        #region Validate Or Compare
        private bool ValidateBookingResult() {
            if (!ValidateCommonBookingResult()) {
                return false;
            } else if (!ValidateBookingHeliResult()) {
                return false;
            }

            //所有客户都已经取消或退款
            //没有客户资料，set false
            bool isAllPassengerRefundOrCancel = this.PassengerLst.Count(item => item.wStatus == "A") > 0 && this.PassengerLst.Where(item => item.wStatus == "A").All(item => (item.wPassengerBookingStatus == "RF" || item.wPassengerBookingStatus == "CL") && !string.IsNullOrWhiteSpace(item.wCancelReasonCd));
            //如果小单没有全部填写取消/退款原因，大单必填原因
            if (!isAllPassengerRefundOrCancel && !UcDebitDateVM.ValidateCancelStatus(BookingHeliResult.wBookingStatus, Lang.wBookingHelicopter)) {
                return false;
            }

            return true;
        }

        private bool ValidateCommonBookingResult() {
            if (!ValidateAutoComplete()) return false;

            if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDebitStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingHelicopter, " " + Lang.wDebitServiceCounter)));
                return false;
            } else if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wReqStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingHelicopter, " " + Lang.wStrCntRequestedForBooking)));
                return false;
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingHelicopter, " " + Lang.wAccountRequest)));
                return false;
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingHelicopter, " " + Lang.wDebitAccount)));
                return false;
            }

            //确认消费时要check確認戶主/授權人
            if (BookingHeliResult.wBookingStatus == "C" && UcStrCounterAndAccountVM.UcAgentVM.AgentData?.wType == "AGENT" && string.IsNullOrEmpty(UcStrCounterAndAccountVM.cmbOwnerText)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingHelicopter, " " + Lang.wAccOwnerAuthorizer)));
                return false;
            }

            string _bookingStatus = BookingHeliResult.wBookingStatus.IsNull("P");
            if (!new[] { "P", "CL", "UQ", "RF" }.Contains(_bookingStatus)) {
                if (string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDepartmentRequested) || UcStrCounterAndAccountVM.wDepartmentRequested.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingHelicopter, " " + Lang.wDepReqForBooking)));
                    return false;
                } else if (UcDebitDateVM.wExpenseDateTime == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingHelicopter, " " + Lang.txtExpenseDateTime)));
                    return false;
                } else if (UcDebitDateVM.wDebitDate == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingHelicopter, " " + Lang.txtDebitDate)));
                    return false;
                } else if ((!((!string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) ? Convert.ToInt64(UcTravelPackageVM.wTravePkgRid) : 0) > 0) && UcTravelPackageVM.IsUseTravelPackage)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingHelicopter, " " + Lang.wTravelPackage)));
                    return false;
                }

                if ((PaymentMethod == "GC" || PaymentMethod == "GC0") && _bookingStatus == "C" && UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingHelicopter, " " + Lang.wStaffReqForBooking)));
                    return false;
                }
                if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wCoordinator))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingHelicopter, " " + Lang.wCoordinator)));
                    return false;
                } else if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wUser))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingHelicopter, " " + Lang.wUser)));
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

            return true;
        }

        private bool ValidateBookingHeliResult() {
            string _bookingStatus = BookingHeliResult.wBookingStatus.IsNull("P");
            if (!new[] { "P", "CL", "UQ", "RF" }.Contains(_bookingStatus)) {
                if (string.IsNullOrEmpty(BookingHeliResult.wOrderNo)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingHelicopter, " " + Lang.wOrderNoOrConfirmationNo)));
                    return false;
                } else if (string.IsNullOrWhiteSpace(PaymentMethod)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgPaymentMethodError));
                    return false;
                } else if (RouteRID <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.wBookingHelicopter, " " + Lang.msgRouteError)));
                    return false;
                } else if (BookingHeliResult.wExpAmt < 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingHelicopter, " " + Lang.wExpAmt)));
                    return false;
                } else if (TotalAmount < 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingHelicopter, " " + Lang.wTotalAmt)));
                    return false;
                } else if (BookingHeliResult.wBookingLocation.IsNull("0") == "0") {  //新增的時候如果沒有設置供應商，保存的時候會賦值為0
                    ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.wBookingHelicopter, " " + Lang.msgSupplierError)));
                    return false;
                } else if ((__oldBookingHeliResult?.wBookingStatus).IsNull("P") == "P" && __heliPriceCostAndHandlingFeeResult == null) {
                    ShowMessage(DialogType.Caution, Lang.msgUpdatePriceCostOnSettingPageFirst);
                    return false;
                } else if (!IsDepartDtValid) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wDepartureDate));
                    return false;
                } else if (PaymentMethod == "PR" && BookingResult.wProgramCentreRid <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingHelicopter, " " + Lang.wProgramID)));
                    return false;
                }
            }

            if (this.PaymentMethod == "PR" && UcStrCounterAndAccountVM.UcAgentVM1.AgentData?.wAgentCode_Old != this.PRDebitAgentCode) {
                ShowMessage(DialogType.Caution, Lang.msgProgramPayDebitAgentError);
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
            //航線
            if (SelectedRoute == null) {
                if (!string.IsNullOrWhiteSpace(RouteName) && RouteLst != null && RouteLst.Count > 0) {
                    if (RouteLst.Where(obj => obj.Title == RouteName).ToList().Count == 0) {
                        RouteName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgRouteError);
                        return false;
                    } else {
                        SelectedRoute = RouteLst.Where(dl => dl.Title == RouteName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(RouteName) && (RouteLst == null || RouteLst.Count == 0)) {
                    RouteName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgRouteError);
                    return false;
                }
            }
            //供應商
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

        private bool CompareVoucherChanges() {
            if (__oldVoucherLst?.Count != VoucherLst.Count)
                return true;

            return false;
        }
        #endregion
    }
}