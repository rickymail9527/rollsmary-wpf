using AcsFabric.Data.Helper;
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
using RollsMary.Base.ViewModel.UserControls;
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
    public class BookingAirTicketDtlViewModel : BookingBase {
        #region CLEANUP
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (UcStrCounterAndAccountVM != null) {
                UcStrCounterAndAccountVM.UcAgentVM.PropertyChanged -= UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                UcStrCounterAndAccountVM.PropertyChanged -= UcStrCounterAndAccountVM_PropertyChanged;
                UcStrCounterAndAccountVM.Cleanup();
            }
            if (__ucDateVM != null) {
                __ucDateVM.PropertyChanged -= UcDateVM_PropertyChanged;
                __ucDateVM.Cleanup();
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
                __ucTaskSheetLstVM = null;
            }

            if (__ucRouteVM != null) {
                __ucRouteVM.PropertyChanged -= UcRouteVM_PropertyChanged;
                __ucRouteVM.Cleanup();
            }

            if (__ucTravelPackageVM != null) {
                __ucTravelPackageVM.Cleanup();
            }

            if (__ucBookingRelatedExpTranLstVM != null)
                __ucBookingRelatedExpTranLstVM.PropertyChanged -= UcBookingRelatedExpTranLstVM_PropertyChanged;

            if (__ucDocumentLstVM != null)
                __ucDocumentLstVM.PropertyChanged -= UcDocumentLstVM_PropertyChanged;

            // Booking Related Expenses Transaction
            if (__ucBookingRelatedExpTranLstVM != null) {
                __ucBookingRelatedExpTranLstVM = null;
            }

            if (__ucCashTransferVM != null) {
                __ucCashTransferVM.PropertyChanged -= UcCashTransferVM_PropertyChanged;
                __ucCashTransferVM = null;
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BookingAirTicketDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private string __oldBookingStatus = "P"; // 订单Get到数据后，Save后的状态，Save时此值需要回传，除了LoadBookingAirTicketDataCallback，其他地方禁止设置此值 

        // Old Values
        private GetBookingResult __oldBookingResult;
        private GetBookingAirTicketByBookingRidResult __oldBookingAirTicketResult;
        private GetTicketCollectionByBookingRidResult __oldTicketCollectionResult;

        private List<GetAirportListForBookingResult> __airportLst;
        private ObservableCollection<Option> __airLineLst;
        private ObservableCollection<Option> __airportOptionsLst;
        //Note : __originalSetPassengerTravelDocList is used to revert change in route when edit passenger info data again
        private readonly List<GetAirTicketRouteLstResult> __oldPassengerRouteLst = new List<GetAirTicketRouteLstResult>();
        private readonly List<GetAirTicketRouteLstResult> __passengerRouteLst = new List<GetAirTicketRouteLstResult>();
        private readonly List<SetPassengerTravelDocResult> __passengerTravelDocLst = new List<SetPassengerTravelDocResult>();

        private bool __isUpdate;
        private DateTime? __expiryDateOrig;
        private IBookingRepository __repository;
        private int __originalNoOfPassenger = 0;
        private List<GetPassengerByBookingRidResult> __oldPassengerLst;
        private ObservableCollection<SeteVoucherResult> __oldVoucherLst;
        private List<UcAirTicketRouteModel> __oldAirRouteLst;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __originalBookingStatus = string.Empty;
        private string __chargeGuid;
        private ReadOnlyCollection<GetProgramAgentLstResult> __programAgentLst;

        #region 乘客改單
        // 更改行程
        private bool __isPassengerChangeOrder;
        private readonly List<long> __personChangedOrder = new List<long>();
        // 退款
        private bool __isPassengerRefund;
        private readonly List<long> __personRefund = new List<long>();
        // 待飛
        private bool __isPassengerWaiting;
        private readonly List<long> __personWaiting = new List<long>();
        // 操作列表
        private readonly List<AirTicketChangeModel> __passengerChangedTicketActionLst = new List<AirTicketChangeModel>();
        #endregion
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        private UcAdditionalExpensesLstViewModel __ucAdditionalExpensesLstVM;
        public UcAdditionalExpensesLstViewModel UcAdditionalExpensesLstVM {
            get {
                if (__ucAdditionalExpensesLstVM == null) {
                    __ucAdditionalExpensesLstVM = new UcAdditionalExpensesLstViewModel() {
                        wOtherExpText = Lang.wAddExp,
                        AddAdditonalExpensesCmd = new RelayCommand(AddAdditionalExpense),
                        EditAdditionalExpCmd = new RelayCommand<AdditionalExpensesDetails>(EditAdditonalExpense),
                        DeleteAdditionalExpCmd = new RelayCommand<AdditionalExpensesDetails>(DeleteAdditonalExpense)
                    };
                    __ucAdditionalExpensesLstVM.PropertyChanged += UcAdditionalExpensesLstVM_PropertyChanged;
                }

                return __ucAdditionalExpensesLstVM;
            }
        }

        private UcAirTicketRouteDtlViewModel __ucRouteVM;
        public UcAirTicketRouteDtlViewModel UcRouteVM {
            get {
                if (__ucRouteVM == null) {
                    __ucRouteVM = new UcAirTicketRouteDtlViewModel();
                    __ucRouteVM.PropertyChanged += UcRouteVM_PropertyChanged;
                }

                return __ucRouteVM;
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
                        AddCashTransferCmd = new RelayCommand(AddCashTransfer),
                        EditCashTransferCmd = new RelayCommand<GetCashTransferLst_UserControlResult>(EditCashTransfer)
                    };
                    __ucCashTransferVM.PropertyChanged += UcCashTransferVM_PropertyChanged;
                }

                return __ucCashTransferVM;
            }
        }

        private UcDateViewModel __ucDateVM;
        public UcDateViewModel UcDateVM {
            get {
                if (__ucDateVM == null) {
                    __ucDateVM = new UcDateViewModel() {
                        IsShowYear = false,
                        IsShowYearMth = false,
                        IsShowDateText = false,
                        IsShowDate = true,
                        IsShowTime = true
                    };
                    __ucDateVM.PropertyChanged += UcDateVM_PropertyChanged;
                }

                return __ucDateVM;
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
                    __ucDocumentLstVM.PropertyChanged += UcDocumentLstVM_PropertyChanged;
                }

                return __ucDocumentLstVM;
            }
        }

        private UcStrCounterAndAccountViewModel __ucStrCounterAndAccountVM;
        public UcStrCounterAndAccountViewModel UcStrCounterAndAccountVM {
            get {
                if (__ucStrCounterAndAccountVM == null) {
                    __ucStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Visible, false, false);
                    __ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged += UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                    __ucStrCounterAndAccountVM.PropertyChanged += UcStrCounterAndAccountVM_PropertyChanged;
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

        private GetBookingResult __bookingResult;
        public GetBookingResult BookingResult {
            get { return __bookingResult ?? (__bookingResult = new GetBookingResult()); }
            set { Set(() => BookingResult, ref __bookingResult, value); }
        }

        private GetBookingAirTicketByBookingRidResult __bookingAirTicketResult;
        public GetBookingAirTicketByBookingRidResult BookingAirTicketResult {
            get { return __bookingAirTicketResult; }
            set { Set(() => BookingAirTicketResult, ref __bookingAirTicketResult, value); }
        }

        private GetTicketCollectionByBookingRidResult __ticketCollectionResult;
        public GetTicketCollectionByBookingRidResult TicketCollectionResult {
            get { return __ticketCollectionResult ?? (__ticketCollectionResult = new GetTicketCollectionByBookingRidResult()); }
            set { Set(() => TicketCollectionResult, ref __ticketCollectionResult, value); }
        }

        private GetDocumentByRefTable_ShareRt __getDocumentByRefTableRt;
        public GetDocumentByRefTable_ShareRt GetDocumentByRefTableRt {
            get { return __getDocumentByRefTableRt ?? (__getDocumentByRefTableRt = UcDocumentLstVM.GetDocumentByRefTableRt); }
        }

        private GetTaskSheetLst_Base_ShareRt __taskSheetLstRt;
        public GetTaskSheetLst_Base_ShareRt TaskSheetLstRt {
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstVM.TaskSheetLstRt); }
        }

        private List<long> __editedPassInfoLst;
        public List<long> EditedPassInfoLst {
            get { return __editedPassInfoLst ?? (__editedPassInfoLst = new List<long>()); }
            set { Set(() => EditedPassInfoLst, ref __editedPassInfoLst, value); }
        }

        //Note : OriginalPassengerInfoListData is used to revert change when edit passenger info data again
        private ObservableCollection<GetPassengerByBookingRidResult> __orgPassengerLst;
        public ObservableCollection<GetPassengerByBookingRidResult> OrgPassengerLst {
            get { return __orgPassengerLst ?? (__orgPassengerLst = new ObservableCollection<GetPassengerByBookingRidResult>()); }
            set { Set(() => OrgPassengerLst, ref __orgPassengerLst, value); }
        }

        private ObservableCollection<GetPassengerByBookingRidResult> __passengerLst;
        public ObservableCollection<GetPassengerByBookingRidResult> PassengerLst {
            get { return __passengerLst ?? (__passengerLst = new ObservableCollection<GetPassengerByBookingRidResult>()); }
            set { Set(() => PassengerLst, ref __passengerLst, value); }
        }

        private ObservableCollection<Option> __bookingFlightTypeLst;
        public ObservableCollection<Option> BookingFlightTypeLst {
            get { return __bookingFlightTypeLst; }
            set { Set(() => BookingFlightTypeLst, ref __bookingFlightTypeLst, value); }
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

        private ObservableCollection<Option> __refundLst;
        public ObservableCollection<Option> RefundLst {
            get { return __refundLst; }
            set { Set(() => RefundLst, ref __refundLst, value); }
        }

        private ObservableCollection<Option> __ticketChangeOptionLst;
        public ObservableCollection<Option> TicketChangeOptionLst {
            get { return __ticketChangeOptionLst; }
            set { Set(() => TicketChangeOptionLst, ref __ticketChangeOptionLst, value); }
        }

        private ObservableCollection<Option> __ticketCollectionPointLst;
        public ObservableCollection<Option> TicketCollectionPointLst {
            get { return __ticketCollectionPointLst; }
            set { Set(() => TicketCollectionPointLst, ref __ticketCollectionPointLst, value); }
        }

        private ObservableCollection<Option> __travelAgencyLst;
        public ObservableCollection<Option> TravelAgencyLst {
            get { return __travelAgencyLst; }
            set { Set(() => TravelAgencyLst, ref __travelAgencyLst, value); }
        }

        private ObservableCollection<Option> __travelClassLst;
        public ObservableCollection<Option> TravelClassLst {
            get { return __travelClassLst; }
            set { Set(() => TravelClassLst, ref __travelClassLst, value); }
        }

        private ObservableCollection<SeteVoucherResult> __voucherLst;
        public ObservableCollection<SeteVoucherResult> VoucherLst {
            get { return __voucherLst ?? (__voucherLst = new ObservableCollection<SeteVoucherResult>()); }
            set { Set(() => VoucherLst, ref __voucherLst, value); }
        }

        private ObservableCollection<Option> __programLst;
        public ObservableCollection<Option> ProgramLst {
            get { return __programLst; }
            set { Set(() => ProgramLst, ref __programLst, value); }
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

        private bool __isPaymentInProgress;
        public bool IsPaymentInProgress {
            get { return __isPaymentInProgress; }
            set { Set(() => IsPaymentInProgress, ref __isPaymentInProgress, value); }
        }

        private bool __isPaymentMethod_DC = true;
        public bool IsPaymentMethod_DC {
            get { return this.__isPaymentMethod_DC; }
            set {
                Set(() => IsPaymentMethod_DC, ref __isPaymentMethod_DC, value);
            }
        }

        private bool __isProgramIDEnabled;
        public bool IsProgramIDEnabled {
            get { return __isProgramIDEnabled; }
            set { Set(() => IsProgramIDEnabled, ref __isProgramIDEnabled, value); }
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

        private DateTime? _expiryDate = DateTime.Now.Date;
        public DateTime? ExpiryDate {
            get { return this._expiryDate; }
            set { Set(() => ExpiryDate, ref _expiryDate, value); }
        }

        private decimal __totalAmount;
        public decimal TotalAmount {
            get { return __totalAmount; }
            set {
                Set(() => TotalAmount, ref __totalAmount, value);
                SetExpAmt();
            }
        }

        private decimal __totalCost;
        public decimal TotalCost {
            get { return __totalCost; }
            set { Set(() => TotalCost, ref __totalCost, value); }
        }

        private Option __selectedCollPoint;
        public Option SelectedCollPoint {
            get { return __selectedCollPoint; }
            set {
                Set(() => SelectedCollPoint, ref __selectedCollPoint, value);
                if (TicketCollectionResult != null) {
                    TicketCollectionResult.wTicCollPoint = value?.Key ?? string.Empty;
                    SelectedCollPointAddress = value?.wDescr ?? string.Empty;
                }
            }
        }

        private string __selectedCollPointAddress;
        public string SelectedCollPointAddress {
            get { return __selectedCollPointAddress; }
            set { Set(() => SelectedCollPointAddress, ref __selectedCollPointAddress, value); }
        }

        private Option __selectedSupplier;
        public Option SelectedSupplier {
            get { return __selectedSupplier; }
            set {
                Set(() => SelectedSupplier, ref __selectedSupplier, value);
                if (BookingAirTicketResult != null)
                    BookingAirTicketResult.wTravelAgencyRid = value?.Key.TryParse<long>() ?? 0;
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

        private string __bookingFlightType;
        public string BookingFlightType {
            get { return __bookingFlightType; }
            set {
                Set(() => BookingFlightType, ref __bookingFlightType, value);
                // 更新航線
                this.UpdateAirRoute();
            }
        }

        private string __paymentMethod;
        public string PaymentMethod {
            get { return __paymentMethod; }
            set {
                var _oldValue = __paymentMethod;
                Set(() => PaymentMethod, ref __paymentMethod, value);

                switch (PaymentMethod) {
                    case "GC":
                    case "GC0":
                        IsVisPaymentMethod_GC = Visibility.Visible;
                        IsVisPaymentMethod_DC = Visibility.Collapsed;
                        break;
                    case "DA":
                    case "DC":
                        IsVisPaymentMethod_DC = Visibility.Visible;
                        IsVisPaymentMethod_GC = Visibility.Collapsed;
                        break;
                    default:
                        IsVisPaymentMethod_GC = Visibility.Collapsed;
                        IsVisPaymentMethod_DC = Visibility.Collapsed;

                        if (!this.IsInitState)
                            BookingResult.wGiftReasonCd = string.Empty;
                        break;
                }
                SetExpAmt();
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

        // 是否可以退票
        private string __selectedIsRefund;
        public string SelectedIsRefund {
            get { return __selectedIsRefund; }
            set {
                Set(() => SelectedIsRefund, ref __selectedIsRefund, value);
                BookingAirTicketResult.wIsRefund = value == "YES" ? 'Y' : (value == "NO" ? 'N' : ' ');
            }
        }

        private string __bookingRefNo;
        public string BookingRefNo {
            get { return __bookingRefNo; }
            set { Set(() => BookingRefNo, ref __bookingRefNo, value); }
        }

        private string __supplierName;
        public string SupplierName {
            get { return __supplierName; }
            set { Set(() => SupplierName, ref __supplierName, value); }
        }

        private string __collPointName;
        public string CollPointName {
            get { return __collPointName; }
            set { Set(() => CollPointName, ref __collPointName, value); }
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
        #endregion PROPERTY

        #region ICOMMAND
        #region Passenger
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
        #endregion

        #region Voucher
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
            get { return __copyBookingCommand ?? (__copyBookingCommand = new RelayCommand(CopyBooking)); }
        }
        #endregion

        #region CONSTRUCTOR
        public BookingAirTicketDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.BOOKINGAIRTICKETDTL;
            ModuleTitle = ViewModelCode.BOOKINGAIRTICKETDTL;
            TitleName = Lang.typeBOOKINGAIRTICKETDTL_Core;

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

            this.BookingResult = new GetBookingResult();
            this.BookingAirTicketResult = new GetBookingAirTicketByBookingRidResult() { wBookingStatus = "P" };
            this.TicketCollectionResult = new GetTicketCollectionByBookingRidResult();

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

            var _bookingStatus = BookingAirTicketResult.wBookingStatus?.ToUpper() ?? "P";

            if (ParamIn.bActionType == ActionType.INSERT && ParamIn.bPageActionType?.ToString() == "AirTicketTravelPackage") {
                EnableAirTicketFieldsForTravelPkg();

                BookingFlightType = Share.Global.Constants.BookingFlightType.ONEWAY.ToString();
                if (ParamIn?.bData != null) {
                    var _actionBookingTravelPkgResult = (ParamIn.bData as ActionBookingTravelPkgRt);
                    if (_actionBookingTravelPkgResult != null) {
                        PaymentMethod = "DA";
                        BookingAirTicketResult.wCurrCode = "HKD";
                        UcTravelPackageVM.IsUseTravelPackage = true;
                        UcTravelPackageVM.wTravePkgRid = _actionBookingTravelPkgResult.pBookingTravelPkgResult.RowID.ToString();
                        await UpdateBookingDetailByTravelPkg(_actionBookingTravelPkgResult);
                    }
                }

                UcDebitDateVM.wExpenseDateTime = DateTime.Now;
                InitFirstRoute();
                KeepOldBookingValues();
                KeepOldBookingAirTicketValues();
            } else {
                UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
                UcStrCounterAndAccountVM.IsUpdate = false;
                UcStrCounterAndAccountVM.LoadData(false);
                UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

                if (ParamIn.bActionType == ActionType.INSERT) {
                    UcStrCounterAndAccountVM.IsUser = true;
                    PaymentMethod = "DA";
                    BookingAirTicketResult.wCurrCode = "HKD";
                    UcStrCounterAndAccountVM.IsEnable = true;
                    UcDebitDateVM.IsEnable = true;
                    UcDebitDateVM.wExpenseDateTime = DateTime.Now;
                    BookingFlightType = Share.Global.Constants.BookingFlightType.ONEWAY.ToString();
                    InitFirstRoute();
                    KeepOldBookingValues();
                    KeepOldBookingAirTicketValues();
                } else if (ParamIn.bActionType == ActionType.UPDATE) {
                    //如果該條record是昨天createb，按金 = 0 ,訂單 = 處理中，按金日期= 昨天的日期，但今天再開的時候，就要自動update至今天的日期
                    if (BookingResult.wDepositAmt == 0 && _bookingStatus == "P") {
                        BookingResult.wDepositDebitDt = DateTime.Now.Date;
                    }

                    await UpdateBookingData();
                    UpdateBookingAirTicketData();

                    SelectedIsRefund = BookingAirTicketResult.wIsRefund == 'Y' ? "YES" : "NO";
                    BookingFlightType = BookingAirTicketResult.wFlightType;
                    PaymentMethod = BookingAirTicketResult.wPaymentMethod;
                    ExpiryDate = BookingAirTicketResult.wExpiryDt;
                    __expiryDateOrig = BookingAirTicketResult.wExpiryDt;

                    GetDocumentByRefTableRt.pRefTable = "eBooking";
                    GetDocumentByRefTableRt.pRefRID = BookingAirTicketResult.wBookingRid;

                    //UC TaskSheetLst
                    TaskSheetLstRt.pRelatedType = "eBooking";
                    TaskSheetLstRt.pRelatedRid = BookingAirTicketResult.wBookingRid;

                    UcBookingRelatedExpTranVM.BookingRid = BookingAirTicketResult.wBookingRid;
                    UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                    UcBookingRelatedExpTranVM.Status = 'A';
                    UcBookingRelatedExpTranVM.LoadData();

                    UcCashTransferVM.BookingRid = BookingAirTicketResult.wBookingRid;
                    await UcCashTransferVM.LoadData();

                    KeepOldBookingAirTicketValues();
                } else if (ParamIn.bActionType.Equals(ActionType.COPY)) {
                    PaymentMethod = "DA";
                    UcStrCounterAndAccountVM.IsEnable = true;
                    UcDebitDateVM.IsEnable = true;
                    BookingFlightType = Share.Global.Constants.BookingFlightType.ONEWAY.ToString();
                    var _copyActionBookingAirTicketResult = (ParamIn.bData as ActionBookingAirTicketRt);
                    if (_copyActionBookingAirTicketResult != null) {
                        var _bookingResult = _copyActionBookingAirTicketResult.pBookingResult;
                        var _bookingAirTicketResult = _copyActionBookingAirTicketResult.pBookingAirTicketResult;
                        var _ticketCollectionResult = _copyActionBookingAirTicketResult.pTicketCollectionResult;

                        //加载户口和场馆数据
                        await UpdateUcStrCounterAndAccountByCopy(_bookingResult);
                        //加载取票信息
                        UpdateTicketCollectionByCopy(_ticketCollectionResult);
                        //加载航班资料
                        await UpdateAirTicketRouteByCopy(_bookingAirTicketResult.wBookingRid, _bookingAirTicketResult.wFlightType);
                        //加载旅游套票
                        UcTravelPackageVM.IsUseTravelPackage = _copyActionBookingAirTicketResult.pBookingResult.wUseTravelPkg == 'Y' ? true : false;
                        UcTravelPackageVM.wTravePkgRid = _copyActionBookingAirTicketResult.pBookingResult.wTravePkgRid.ToString();
                        UcTravelPackageVM.wEventCodeRid = _copyActionBookingAirTicketResult.pBookingResult.wEventCodeRid;
                        if (UcTravelPackageVM.EventCodeLst != null && UcTravelPackageVM.EventCodeLst.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0) {
                            UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.Where(obj => obj.Key == UcTravelPackageVM.wEventCodeRid.ToString()).FirstOrDefault();
                        }

                        //预订资料
                        UpdateBookingByCopy(_bookingAirTicketResult);
                    }

                    BookingResult.RowID = 0;
                    BookingAirTicketResult.wBookingStatus = "P";
                    BookingAirTicketResult.RowID = 0;
                    BookingAirTicketResult.wBookingRid = 0;
                    BookingAirTicketResult.wQuantity = 0;
                    PassengerLst = null;
                    UcDebitDateVM.wDebitDate = DateTime.Now.Date;
                    UcDebitDateVM.wExpenseDateTime = DateTime.Now;
                    UcDebitDateVM.wCancelDate = DateTime.Now.Date;
                    UcDebitDateVM.wCancelReason = null;
                    UcDebitDateVM.wOtherReason = null;

                    ParamIn.bActionType = ActionType.INSERT;

                    KeepOldBookingAirTicketValues();
                    KeepOldBookingValues();
                }
            }

            //SMS
            __originalBookingStatus = _bookingStatus;
            __originalNoOfPassenger = PassengerLst?.Count ?? 0;

            __isUpdate = true;
            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete && new[] { "P", "A", "I" }.Contains(_bookingStatus));

            if (ParamIn != null) {
                this.PageActionType = ParamIn.bActionType;
                UcStrCounterAndAccountVM.PageActionType = this.PageActionType;
            }

            if (BookingAirTicketResult.wTravelAgencyRid > 0) {
                var _supplierLst = Share.Global.OptionLst.TravelAgencyList.GetAirTicketTravelAgencyLst(true);
                SelectedSupplier = _supplierLst.FirstOrDefault(item => item.Key == BookingAirTicketResult.wTravelAgencyRid.ToString());
            }

            if (_bookingStatus == "RF")
                UcDebitDateVM.IsEnableCancelDebitDate = false;

            if (PaymentMethod == "DC" && UcCashTransferVM?.CashTransferLst_UserControlData?.Count > 0) {
                IsPaymentMethod_DC = false;
            }

            // 使用戶口Program Setting
            if (BookingAirTicketResult.wPaymentMethod == "PR") {
                await this.LoadProgramLst(BookingResult.wReqAgentCodeIn);
            }

            if (BookingResult.wProgramCentreRid > 0) {
                SelectedProgram = ProgramLst?.FirstOrDefault(item => item.Key == BookingResult.wProgramCentreRid.ToString());
            }

            var _result = Share.Global.OptionLst.TicketCollectionPointLst.GetAirTicketCollectionPointLst(true);
            SelectedCollPoint = _result?.FirstOrDefault(item => item.Key == TicketCollectionResult?.wTicCollPoint);


            base.Preload();
            UcStrCounterAndAccountVM.IsInitState = false;
            UcTravelPackageVM.IsInitState = false;
            this.IsBusy = false;
        }

        protected override void PreCheckUpdateActionBar() {
            if (!string.IsNullOrWhiteSpace(BookingAirTicketResult.wRefNo)) {
                /*------- Status Management Comman Code Started ----*/
                if (TicketCollectionResult?.wIsCollected == null)
                    IsCollected = false;
                else
                    IsCollected = true;

                TypeOfBooking = BookingType.AIRTICKET;
                BookingStatus = BookingAirTicketResult.wBookingStatus;
                /*------- Status Management Comman Code Ended ----*/
            }

            LockUnLockFields(BookingAirTicketResult.wBookingStatus);

            base.PreCheckUpdateActionBar();
        }

        public override bool Before_SaveCommand() {
            if (!ValidateBooking())
                return false;

            string _newBookingStatus = BookingAirTicketResult?.wBookingStatus ?? "P";
            if (_newBookingStatus == "C" && __originalBookingStatus != "C"
                && BookingResult.wDepositAmt > 0
                && Convert.ToDateTime(UcDebitDateVM.wDebitDate).Date != Convert.ToDateTime(UcStrCounterAndAccountVM.wDepositDebitDate).Date) {
                if (MessageBox.Show(Lang.msg_DifferenceDates_IsSave, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                    return false;
                }
            }

            return base.Before_SaveCommand();
        }

        public override async void Run_SaveCommand() {
            if (BookingResult != null && BookingAirTicketResult != null && !this.IsBusy) {
                var hasError = await SaveBookingResult(base.UpdateUserRid.GetValueOrDefault(0));
                if (!hasError) {
                    this.PreCheckUpdateActionBar();
                    base.Run_SaveCommand();
                }
            }
        }

        public override void Run_CancelCommand() {
            BookingAirTicketResult.wBookingStatus = "CL";

            UcDebitDateVM.Status = BookingAirTicketResult.wBookingStatus;
            UcDebitDateVM.IsCancelDebitVisible = false;
            UcDebitDateVM.wCancelDate = DateTime.Now.Date;
            BookingResult.wCancelDt = UcDebitDateVM.wCancelDate;
            BookingResult.wCancelReasonCd = UcDebitDateVM.wCancelReason;
            BookingResult.wOtherReason = UcDebitDateVM.wOtherReason ?? string.Empty;
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            UcDebitDateVM.IsCancelVisible = true;
            UcDebitDateVM.IsCancelDebitVisible = false;

            UpdatePassengerStatus(BookingAirTicketResult.wBookingStatus);
            CalculateTotalAmount();
        }

        public override async void Run_UnqualifiedCommand() {
            //取消按金的日期 不可早於 確認該筆按金時的日期
            if (BookingResult != null && BookingResult.wDepositAmt > 0 &&
                (Convert.ToDateTime(UcDebitDateVM.wDebitDate).Date < BookingResult.wDepositDebitDt.Date)) {
                ShowMessage(DialogType.Caution, Lang.msgCancelDepositError);
                return;
            }
            if (this.BookingAirTicketResult?.wBookingRid > 0) {
                var _result = new GetUnqualifiedResult {
                    wAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount,
                    wBookingRid = this.BookingAirTicketResult.wBookingRid,
                    wBookingType = "eBooking"
                };

                ModelBase _param = new ModelBase() { bData = _result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.BOOKINGAIRTICKETDTL };
                CreatePopup(typeof(UnqualifiedDtlView), "", _param, true, ActionType.INSERT, true, false);

                if (_param.bRefNo == "UNQUILIFED" && _param.bRowID > 0) {
                    BookingAirTicketResult.wUnqualifiedRid = _param.bRowID;
                    Set_CommandEnable(CommandLst.Ext1Command, false);
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                    Set_CommandEnable(CommandLst.Ext3Command, false);

                    BookingAirTicketResult.wBookingStatus = "UQ";
                    UcDebitDateVM.Status = BookingAirTicketResult.wBookingStatus;
                    UcStrCounterAndAccountVM.wDepositAmt = 0;
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    UcDebitDateVM.IsOtherReasonVisible = false;
                    UcDebitDateVM.IsCancelVisible = false;

                    UpdatePassengerStatus(BookingAirTicketResult.wBookingStatus);
                    CalculateTotalAmount();

                    _result = _param.bData as GetUnqualifiedResult;
                    if (_result?.wUpdBy > 0) {
                        // Save UQ Result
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
            string _oldBookingStatus = BookingAirTicketResult.wBookingStatus;
            BookingAirTicketResult.wBookingStatus = "C";
            if (!IsPassengerChangingOrder(BookingAirTicketResult.wBookingStatus) && ValidateBooking() && UcDebitDateVM.ValidateCancelStatus(BookingAirTicketResult.wBookingStatus, Lang.wBookingAirTicket)) {
                UcDebitDateVM.Status = BookingAirTicketResult.wBookingStatus;
                //取消按金金額
                UcStrCounterAndAccountVM.wDepositAmt = 0;
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                UcDebitDateVM.IsOtherReasonVisible = false;
                UcDebitDateVM.IsCancelVisible = false;

                UpdatePassengerStatus(BookingAirTicketResult.wBookingStatus);
                CalculateTotalAmount();
            } else {
                BookingAirTicketResult.wBookingStatus = _oldBookingStatus;
            }
        }

        public override void Run_RefundCommand() {
            if (!IsPassengerChangingOrder("RF")) {
                if (MessageBox.Show(Lang.msg_ConfirmRefund, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                    //如果是因為客戶狀態全部變為退款導致的大單退款，則只需要執行這個邏輯
                    RefundBooking(true);
                }

                //case :先Click取票，未Save，再Click退款，此时应该把取票的相关信息（「已取票」、「取票日期」、「經手人」）都清空，如果已经取票并Save，不清空
                if (!IsCollected) {
                    TicketCollectionResult.wTicCollPoint = null;
                    TicketCollectionResult.wIsCollected = null;
                    TicketCollectionResult.wCollDate = null;
                    TicketCollectionResult.wCollRemark = null;
                    TicketCollectionResult.wSeqNo = null;
                    TicketCollectionResult.wCrtBy = 0;
                    TicketCollectionResult.wUpdBy = 0;
                    TicketCollectionResult.wUpdDt = RollsMary.Share.Utils.Now;
                    SelectedCollPoint = null;
                }

                base.Run_RefundCommand();
            }
        }

        public override void Run_TicketCollectionCommand() {
            //如在大單或是乘客小單做了其他操作，要先保存才能取票
            if (BookingAirTicketResult?.wBookingStatus == "RF") {
                ShowMessage(DialogType.Caution, Lang.msg_saveAirTicketRefundFirst);
                return;
            } else if (__passengerChangedTicketActionLst?.Count > 0) {
                ShowMessage(DialogType.Caution, Lang.msg_savePassengerInfoFirst);
                return;
            }

            if (string.IsNullOrWhiteSpace(TicketCollectionResult.wTicCollPoint)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketCollection, " " + Lang.wTicketCollectionPoint)));
            } else {
                // 取票狀態變成完成，否則先Click退款，再Click取票，此時狀態還是退款，但是票已經取了，還退了款
                BookingAirTicketResult.wBookingStatus = "C";
                UcDebitDateVM.Status = BookingAirTicketResult.wBookingStatus;

                TicketCollectionResult.wIsCollected = "true";
                TicketCollectionResult.wCollDate = DateTime.Now.Date;
                TicketCollectionResult.wUpdDt = RollsMary.Share.Utils.Now;
                UcDebitDateVM.IsOtherReasonVisible = false;
                UcDebitDateVM.IsCancelDebitVisible = false;
                UcDebitDateVM.IsCancelVisible = false;

                var _confirmPassengerLst = this.__oldPassengerLst?.Where(item => item.wStatus == "A" && item.wPassengerBookingStatus == "C").Select(item => item.RowID).ToList();

                if (_confirmPassengerLst?.Count > 0)
                    PassengerLst.Where(item => _confirmPassengerLst.Contains(item.RowID))?.Foreach(item => item.wPassengerBookingStatus = BookingAirTicketResult.wBookingStatus);
            }
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                if (__oldBookingAirTicketResult != null && BookingAirTicketResult != null) {
                    if (__oldBookingAirTicketResult.wReceiptNo != BookingAirTicketResult.wReceiptNo ||
                        __oldBookingAirTicketResult.wOrderNo != BookingAirTicketResult.wOrderNo ||
                        __oldBookingAirTicketResult.wChangeTicket != BookingAirTicketResult.wChangeTicket ||
                        __oldBookingAirTicketResult.wRemark != BookingAirTicketResult.wRemark)
                        IsDirty = true;
                }
            }
            if (!IsDirty) IsDirty = IsAirRoutesChanged();
            if (!IsDirty) IsDirty = IsTicketCollectionChanged();
            if (!IsDirty) IsDirty = IsVoucherChanged();

            return base.Before_CloseCommand();
        }

        public async override void Run_DelCommand() {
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
        protected override long? BookingRefRid => this.BookingAirTicketResult?.wBookingRid;

        protected override GetBookingReceiptRt GetBookingReceiptRt() {
            return new GetBookingReceiptRt {
                FunctionCd = this.FunctionCd,
                CustomerName = this.UcStrCounterAndAccountVM.wOwnerName,
                CustomerPhone = this.UcStrCounterAndAccountVM.wOwnerAuthTelephone,
                CreateUsrName = this.BookingAirTicketResult.wCreatedByCName,
                ReceitNo = this.BookingAirTicketResult.wRefNo, //發票單號為eBooking.wRefNo
                CurrencyType = this.BookingAirTicketResult.wCurrCode,
                PayMethod = this.PaymentMethodLst.FirstOrDefault(item => item.Key == this.PaymentMethod)?.Title?.Replace($"{this.PaymentMethod} - ", ""),
                Bookings = this.PassengerLst?.Where(item => string.Compare(item.wPassengerBookingStatus, "DL", true) != 0).OrderBy(item => item.wRefNo).Select(item => new BookingRt {
                    BookingRid = this.BookingRefRid,
                    BookingRefNo = item.wRefNo,
                    BookingType = Lang.wAirTicket,
                    UnitPrice = item.wAmount,
                    Quantity = 1,
                    DebitDate = this.UcDebitDateVM.wDebitDate,
                    Contents = new BookingFlightInfo[] {
                        new BookingFlightInfo {
                            BookerName = item.wCName,
                            TravalClass = item.wAirportTravelClass,
                            FlightNo = item.wDepartFlightNo,
                            DepartureDateTime = item.wDepartureTime,
                            ReturnDateTime = item.wReturnDepartureTime,
                            Route = string.IsNullOrWhiteSpace(item.wDepartureAirport) || string.IsNullOrWhiteSpace(item.wArrivalAirport) ? null : $"{item.wDepartureAirport} <-> {item.wArrivalAirport}"
                        }
                    }
                }).ToArray()
            };
        }
        #endregion
        #endregion OVERRIDE FUNCTIONS

        #region PROPERTY CHANGED EVENTS
        private void UcAdditionalExpensesLstVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcAdditionalExpensesLstViewModel" + "_" + e.PropertyName);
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

        private void UcRouteVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcAirTicketRouteDtlViewModel" + "_" + e.PropertyName);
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
                    if (BookingAirTicketResult.wBookingStatus.IsNull("P") == "P" && !UcTravelPackageVM.IsInitState) {
                        if (UcTravelPackageVM.IsUseTravelPackage) {
                            PaymentMethod = "TP";
                            BookingAirTicketResult.wExpAmt = 0;
                        } else if (PaymentMethod == "TP") {
                            PaymentMethod = "DA";
                        }
                    }
                    break;
            }

            RaisePropertyChanged("UcTravelPackageViewModel" + "_" + e.PropertyName);
        }

        private void UcDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDateViewModel" + "_" + e.PropertyName);
        }

        private void UcDebitDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDebitDateViewModel" + "_" + e.PropertyName);
        }
        #endregion EVENTS

        #region LOADDROPDOWN
        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _ticketChangeOptionLst = null;
                ObservableCollection<Option> _paymentMethodLst = null;
                ObservableCollection<Option> _currencyLst = null;
                ObservableCollection<Option> _statusLst = null;
                ObservableCollection<Option> _refundLst = null;
                ObservableCollection<Option> _giftReasonLst = null;
                ObservableCollection<Option> _bookingFlightTypeLst = null;
                ObservableCollection<Option> _travelClassLst = null;
                ObservableCollection<Option> _travelAgencyList = null;
                ObservableCollection<Option> _airLineList = null;
                ObservableCollection<Option> _ticketCollectionPointLst = null;
                List<GetAirportListForBookingResult> _airportLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => this.LoadProgramAgentLst(),
                        () => _ticketChangeOptionLst = Utils.GetLookupList("AIR_TICKET_CHANGE_OPTION", false),
                        () => _paymentMethodLst = Utils.GetLookupList("PAYMENT_TYPE", false),
                        () => _currencyLst = Utils.GetLookupList("CURRENCY", false),
                        () => _statusLst = Utils.GetLookupList("AIR_TICKET_BOOKING_STATUS", false, false),
                        () => _refundLst = Utils.GetLookupList("AIR_REFUND_OPTION"),
                        () => _giftReasonLst = Utils.GetLookupList(CRMConstant.GiftReason),
                        () => _bookingFlightTypeLst = Utils.GetLookupList(CRMConstant.AirTicketType),
                        () => _travelClassLst = Utils.GetLookupList("AIR_CLASS"),
                        () => _airLineList = Utils.GetLookupList("AIRLINES"),
                        () => _airportLst = LoadAirport(),
                        () => _travelAgencyList = LoadTravelAgency(),
                        () => _ticketCollectionPointLst = LoadTicketCollectionPoint());
                });

                TicketChangeOptionLst = _ticketChangeOptionLst;
                PaymentMethodLst = new ObservableCollection<Option>(_paymentMethodLst.Foreach(item => item.IsEnabled = item.Key != "PR"));
                CurrencyLst = _currencyLst;
                RefundLst = _refundLst;
                GiftReasonLst = _giftReasonLst;
                TravelClassLst = _travelClassLst;
                BookingFlightTypeLst = _bookingFlightTypeLst;
                TravelAgencyLst = _travelAgencyList;
                TicketCollectionPointLst = _ticketCollectionPointLst;

                __airLineLst = _airLineList;
                __airportLst = _airportLst;
                __airportOptionsLst = new ObservableCollection<Option>(_airportLst.Select(item => new Option { Title = item.wCode + ", " + (LoginInfo.wUsrSysLang.ToLower().Equals("zh-tw") ? item.wCName : item.wEName) + ", " + item.wCity, Key = item.RowID.ToString() }));
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wBookingAirTicket, ParamIn.bActionType.ToString(), e.Message));
            }
        }

        private ObservableCollection<Option> LoadTravelAgency() {
            return Share.Global.OptionLst.TravelAgencyList.GetAirTicketTravelAgencyLst(false);
        }

        private List<GetAirportListForBookingResult> LoadAirport() {
            var _rt = new GetAirportListForBookingRt() {
                bIp = LoginInfo.wCurrentIp
            };
            var rp = __repository.GetAirportList(_rt);
            if (rp?.wLst?.Length > 0) {
                return rp.wLst.Where(item => item.wLangCd.ToLower() == LoginInfo.wUsrSysLang.ToLower() && item.wStatus == 'A').ToList();
            }

            return new List<GetAirportListForBookingResult>();
        }

        private ObservableCollection<Option> LoadTicketCollectionPoint() {
            return Share.Global.OptionLst.TicketCollectionPointLst.GetAirTicketCollectionPointLst(false);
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
                    GetBookingAirTicketByBookingRidRp _airTicketRp = null;

                    await Task.Factory.StartNew(() => {
                        Parallel.Invoke(
                            () => _bookingRp = LoadBookingData(pBookingRid),
                            () => _airTicketRp = LoadBookingAirTicketData(pBookingRid));
                    });

                    if (!hasError)
                        hasError = this.LoadBookingDataCallback(_bookingRp);

                    if (!hasError)
                        hasError = this.LoadBookingAirTicketDataCallback(_airTicketRp);

                    // load eBooking、eBookingAirTicket失敗，不再load其他數據
                    if (!hasError)
                        await this.LoadBookingRelatedData(pBookingRid);
                } catch (Exception e) {
                    hasError = true;
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wBookingAirTicket, ParamIn.bActionType.ToString(), e.Message));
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

        private GetBookingAirTicketByBookingRidRp LoadBookingAirTicketData(long pBookingRid) {
            var _rt = new GetBookingAirTicketByBookingRidRt() {
                pBookingRid = pBookingRid,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetBookingAirTicketByBookingRid(_rt);
        }

        private bool LoadBookingAirTicketDataCallback(GetBookingAirTicketByBookingRidRp _rp) {
            bool hasError = true;
            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        BookingAirTicketResult = _rp.wLst.First(); // eBookingAirTicket Record
                        this.__oldBookingStatus = BookingAirTicketResult.wBookingStatus; // 唯一设置此值的地方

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
            GetTicketCollectionByBookingRidRp _ticketCollectionRp = null;
            GetAdditionalExpenseByBookingRidRp _addExpRp = null;
            GetVoucherByBookingRidRp _voucherRp = null;
            GetPassengerByBookingRidRp _passengerRp = null;
            GetPassengerTravelDocsRp _travelDocRp = null;
            GetAirTicketRouteLstRp _airRouteRp = null;

            await Task.Factory.StartNew(() => {
                Parallel.Invoke(
                    () => _ticketCollectionRp = LoadTicketCollectionData(pBookingRid),
                    () => _addExpRp = LoadAdditionalExpenseData(pBookingRid),
                    () => _voucherRp = LoadVoucherData(pBookingRid),
                    () => _passengerRp = LoadPassengerData(pBookingRid),
                    () => _travelDocRp = LoadPassengerTravelDocData(pBookingRid),
                    () => _airRouteRp = LoadAirTicketRouteData(pBookingRid));
            });

            this.LoadTicketCollectionDataCallback(_ticketCollectionRp);
            this.LoadAdditionalExpenseDataCallback(_addExpRp);
            this.LoadVoucherDataCallback(_voucherRp);
            this.LoadPassengerDataCallback(_passengerRp);
            this.LoadPassengerTravelDocDataCallback(_travelDocRp);
            this.LoadAirTicketRouteDataCallback(_airRouteRp);
        }

        private GetTicketCollectionByBookingRidRp LoadTicketCollectionData(long pBookingRid) {
            var _rt = new GetTicketCollectionByBookingRidRt() {
                pBookingRid = pBookingRid,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetTicketCollectionByBookingRid(_rt);
        }

        private void LoadTicketCollectionDataCallback(GetTicketCollectionByBookingRidRp _rp) {
            if (_rp?.wLst?.Length > 0) {
                TicketCollectionResult = _rp.wLst.First();
                if (!string.IsNullOrWhiteSpace(TicketCollectionResult.wTicCollPoint) && TicketCollectionPointLst?.Count > 0) {
                    SelectedCollPoint = TicketCollectionPointLst.FirstOrDefault(item => item.Key == TicketCollectionResult.wTicCollPoint);
                }
                IsCollected = TicketCollectionResult.wIsCollected == "true" ? true : false;

                __oldTicketCollectionResult = (GetTicketCollectionByBookingRidResult)RollsMary.Share.Utils.CloneObject(TicketCollectionResult);
            }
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
                        wOtherReason = item.wOtherReason ?? string.Empty,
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
            this.ShowAddionalExpInProgressMsg(true);
            this.IsInitState = _oldIsInitState;
        }

        private GetVoucherByBookingRidRp LoadVoucherData(long pBookingRid) {
            var _rt = new GetVoucherByBookingRidRt() {
                pBookingRid = pBookingRid,
                pLangCd = LoginInfo.wUsrSysLang,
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
            });

            _list.AddRange(_lst);

            return _list;
        }

        private GetPassengerByBookingRidRp LoadPassengerData(long pBookingRid) {
            var _rt = new GetPassengerByBookingRidRt() {
                pBookingRid = pBookingRid,
                pType = BookingType.AIRTICKET.ToString(),
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetPassengerByBookingRid(_rt);
        }

        private void LoadPassengerDataCallback(GetPassengerByBookingRidRp _rp) {
            if (_rp?.wLst?.Length > 0) {
                foreach (var item in _rp.wLst) {
                    item.wPersonRole = SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType == "PERSON_ROLE" && x.wCode == item.wPersonRole.Trim())?.wTitle;
                    item.wAirportTravelClass = SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType == "AIR_CLASS" && x.wCode == item.wAirportTravelClass.Trim() && x.wStatus == 'A')?.wTitle;
                    // 出發地
                    if (!string.IsNullOrWhiteSpace(item.wDepartureAirport)) {
                        string[] s = item.wDepartureAirport.Split(',');
                        string temp = s[2].ToString();
                        s[2] = SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType == "CITY" && x.wCode == temp.Trim() && x.wStatus == 'A')?.wTitle;
                        item.wDepartureAirport = s[0] + "," + s[1] + "," + s[2];
                    }

                    // 目的地
                    if (!string.IsNullOrWhiteSpace(item.wArrivalAirport)) {
                        string[] s = item.wArrivalAirport.Split(',');
                        string temp = s[2].ToString();
                        s[2] = SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType == "CITY" && x.wCode == temp.Trim() && x.wStatus == 'A')?.wTitle;
                        item.wArrivalAirport = s[0] + "," + s[1] + "," + s[2];
                    }
                }

                PassengerLst = new ObservableCollection<GetPassengerByBookingRidResult>(_rp.wLst);
                OrgPassengerLst = new ObservableCollection<GetPassengerByBookingRidResult>(_rp.wLst);
            } else {
                PassengerLst = new ObservableCollection<GetPassengerByBookingRidResult>();
                OrgPassengerLst = new ObservableCollection<GetPassengerByBookingRidResult>();
            }

            __oldPassengerLst = PassengerLst.Select(x => {
                var item = new GetPassengerByBookingRidResult();
                RollsMary.Share.Utils.CopyClassProperties(x, ref item);
                return item;
            }).ToList();
        }

        private GetPassengerTravelDocsRp LoadPassengerTravelDocData(long pBookingRid) {
            var _rt = new GetPassengerTravelDocRt() {
                pBookingRid = pBookingRid,
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetPassengerTravelDocs(_rt);
        }

        private void LoadPassengerTravelDocDataCallback(GetPassengerTravelDocsRp _rp) {
            __passengerTravelDocLst.Clear();
            __passengerTravelDocLst.AddRange(_rp?.wLst?.Select(item => new SetPassengerTravelDocResult() {
                RowID = item.RowID,
                wPassengerDetailsRid = item.wPassengerDetailsRid,
                wPersonTravelDocRid = item.wPersonTravelDocRid,
                wUpdBy = item.wUpdBy,
                wUpdDt = item.wUpdDt,
            }));
        }

        private GetAirTicketRouteLstRp LoadAirTicketRouteData(long pBookingRid) {
            var _rt = new GetAirTicketRouteLstRt() {
                pBookingRid = pBookingRid,
                pType = BookingType.AIRTICKET.ToString(),
                pStatus = 'A',
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetAirTicketRouteLst(_rt);
        }

        private void LoadAirTicketRouteDataCallback(GetAirTicketRouteLstRp _rp) {
            // 多航線，顯示Add Button
            UcRouteVM.IsVisibileAddFlightBtn = BookingAirTicketResult.wFlightType == Share.Global.Constants.BookingFlightType.MULTI.ToString();

            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    if (_rp.wLst.Count(x => x.wType == BookingType.PASSENGER.ToString()) > 0) {
                        __passengerRouteLst.Clear();
                        __oldPassengerRouteLst.Clear();
                        foreach (var item in PassengerLst) {
                            // 此處要用ToArray，如果用延遲查詢，會導致數據Add不到List，因為wTypeRid已經發生改變，查到的數據為空值
                            var _passengerRoutes = _rp.wLst.Where(x => x.wType == BookingType.PASSENGER.ToString() && x.wTypeRid == item.RowID).ToArray();
                            // 把客戶個人航線的RowId轉為wSeqNo
                            _passengerRoutes.Foreach(x => x.wTypeRid = item.wPassengerSeqNo.GetValueOrDefault());

                            __passengerRouteLst.AddRange(_passengerRoutes);
                            __oldPassengerRouteLst.AddRange(_passengerRoutes);
                        }
                    }

                    UcRouteVM.AirRouteLst = CreateRouteLst(_rp.wLst.Where(x => x.wType == BookingType.AIRTICKET.ToString()).OrderBy(x => x.wLine));
                } else
                    InitFirstRoute();

                __oldAirRouteLst = UcRouteVM.AirRouteLst.Select(x => {
                    var item = new UcAirTicketRouteModel();
                    RollsMary.Share.Utils.CopyClassProperties(x, ref item);
                    return item;
                }).ToList();
            }
        }
        #endregion

        #region CashTransfer
        private async void AddCashTransfer() {
            if (__oldBookingAirTicketResult.wPaymentMethod == PaymentMethod &&
                BookingResult.RowID > 0 &&
                BookingResult.wDebitAgentCodeIn == UcStrCounterAndAccountVM.wDebitAccount &&
                BookingResult.wDebitCounterRid == UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>()) {
                var _item = new GetBookingByCashTransferResult() {
                    RowID = BookingResult.RowID,
                    wDebitAgentCodeIn = BookingResult.wDebitAgentCodeIn,
                    wDebitCounterRid = UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>()
                };
                ModelBase _param = new ModelBase() { bData = _item, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                CreatePopup(typeof(CashTransferDtlView), string.Empty, _param, true, ActionType.UPDATE);

                UcCashTransferVM.BookingRid = BookingResult.RowID;
                await UcCashTransferVM.LoadData();

                if (UcCashTransferVM?.CashTransferLst_UserControlData?.Count > 0) {
                    BookingAirTicketResult.wReceiptNo = string.Join(",", UcCashTransferVM.CashTransferLst_UserControlData.Select(x => x.wRefNo));
                    IsPaymentMethod_DC = false;
                }
            } else {
                ShowMessage(DialogType.Information, Lang.Msg_SaveBookingValidationMessage);
            }
        }

        private async void EditCashTransfer(GetCashTransferLst_UserControlResult result) {
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            CreatePopup(typeof(CashTransferDtlView), string.Empty, _param, true, ActionType.UPDATE);

            UcCashTransferVM.BookingRid = BookingResult.RowID;
            await UcCashTransferVM.LoadData();
        }

        private async void OpenRelatedCashTransfer() {
            if (BookingResult.RowID <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveHeliBookingFirst);
            } else {
                var _item = new GetCashTransferByBookingResult() { wOutAgentCodeIn = BookingResult.wDebitAgentCodeIn, wCrtDt = BookingResult.wDebitDt };
                ModelBase _param = new ModelBase() { bData = _item, bFunctionCd = FunctionCd, bRowID = BookingResult.RowID, bRefNo = "" };
                CreatePopup(typeof(UcRelatedCashTransferView), "", _param, true);

                if (!string.IsNullOrWhiteSpace(_param.bRefNo) && BookingAirTicketResult.wReceiptNo != _param.bRefNo)
                    BookingAirTicketResult.wReceiptNo = _param.bRefNo;

                UcCashTransferVM.BookingRid = BookingResult.RowID;
                await UcCashTransferVM.LoadData();
            }
        }
        #endregion

        #region AdditionalExpense
        private async void AddAdditionalExpense() {
            if (BookingAirTicketResult.wBookingRid <= 0) {
                ShowMessage(DialogType.Information, Lang.Msg_SaveBookingValidationMessage);
            } else {
                ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "AdditionalExpenseDetails";
                _param.bRowID = BookingAirTicketResult.wBookingRid;
                _param.bData = Utils.SetAdditionalExpensesServiceCounter(UcStrCounterAndAccountVM, UcDebitDateVM, UcTravelPackageVM.wEventCodeRid);
                _param.bMsg = "Air Ticket";
                CreatePopup(typeof(AdditionalExpensesInfoDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                this.LoadAdditionalExpenseDataCallback(await Task.Factory.StartNew(() => LoadAdditionalExpenseData(BookingAirTicketResult.wBookingRid)));
            }
        }

        private async void EditAdditonalExpense(AdditionalExpensesDetails result) {
            ModelBase _param = new ModelBase() { bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bPageActionType = "AdditionalExpenseDetails";
            _param.bRowID = result.wBookingRefRid;
            _param.bMsg = "Air Ticket";
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), string.Empty, _param, true, ActionType.UPDATE, true, false);

            this.LoadAdditionalExpenseDataCallback(await Task.Factory.StartNew(() => LoadAdditionalExpenseData(BookingAirTicketResult.wBookingRid)));
        }

        private void DeleteAdditonalExpense(AdditionalExpensesDetails result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result }, "ADDITIONALEXPENSESLST");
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
                    this.LoadAdditionalExpenseDataCallback(await Task.Factory.StartNew(() => LoadAdditionalExpenseData(BookingResult.RowID)));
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
                wIsUseBlackCard = result.wIsUseBlackCard,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now
            };
        }

        private void UpdateAdditionalFee() {
            if (UcAdditionalExpensesLstVM?.AdditionalExpensesList?.Count > 0) {
                var _list = UcAdditionalExpensesLstVM.AdditionalExpensesList.Where(item => string.Compare(item.wBookingStatus, "C", true) == 0 || string.Compare(item.wBookingStatus, "P", true) == 0);
                BookingAirTicketResult.wAdditionalExp = _list.Sum(a => a.wTotalAmt);
            } else {
                BookingAirTicketResult.wAdditionalExp = 0;
            }
        }

        private void ShowAddionalExpInProgressMsg(bool pDisplayMsg = false) {
            // 未完成其他消费数量
            var _unCompletedCount = UcAdditionalExpensesLstVM?.AdditionalExpensesList?.Count(x => x.wBookingStatus == "P");
            if (_unCompletedCount > 0) {
                if (pDisplayMsg && BookingAirTicketResult.wBookingStatus == "C")
                    ShowMessage(DialogType.Information, string.Format(Lang.Msg_AdditionalExpensesInInProgress, _unCompletedCount));
                else
                    AddionalExpInProgressMsg = string.Format(Lang.Msg_AdditionalExpensesInInProgress, _unCompletedCount);
            } else {
                AddionalExpInProgressMsg = string.Empty;
            }
        }

        private async Task AddPassengerActionAdditionalExpenses(long pExpenseSubType = 0) {
            try {
                var _rp = await Task.Factory.StartNew(() => this.LoadBookingData(BookingAirTicketResult.wBookingRid));
                if (string.Compare(_rp?.msg, "OK", true) == 0 && _rp.wLst?.Length > 0) {
                    List<long> _personRid = null;
                    var _bookingResult = _rp.wLst.FirstOrDefault();
                    //“其他消费”关联到指定客户
                    if (pExpenseSubType == 10000000010061) _personRid = __personChangedOrder;
                    if (pExpenseSubType == 10000000010062) _personRid = __personRefund;
                    if (pExpenseSubType == 10000000010066) _personRid = __personWaiting;

                    var _addExp = new AdditionalExpensesDetails() { wPersonRid = string.Join(",", _personRid) };
                    _addExp.pAdditionalExpensesServiceCounter = new AdditionalExpenseServiceCounter {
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
                    };
                    _addExp.wOrderNo = BookingAirTicketResult.wOrderNo;
                    _addExp.wBookingId = BookingAirTicketResult.wBookingRid;
                    _addExp.wPaymentMethod = BookingAirTicketResult.wPaymentMethod;
                    _addExp.wCurrcode = BookingAirTicketResult.wCurrCode;
                    _addExp.wExpenseSubtype = pExpenseSubType;

                    ModelBase _param = new ModelBase() { bData = _addExp, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                    _param.bMsg = "Air Ticket";
                    _param.bPageActionType = "AdditionalExpenseDetails";
                    _param.bRowID = BookingAirTicketResult.wBookingRid;
                    CreatePopup(typeof(AdditionalExpensesInfoDtlView), "AdditionalExpensesInfoDtlView", _param, true, ActionType.INSERT, true, false);

                    if (_param.bPageActionType.Equals("AdditionalExpenseDetails") && !string.IsNullOrEmpty(_param.bGuid)) {
                        __chargeGuid = _param.bGuid;
                    }

                    // 添加完手續費后重新Load一次其他消費（在Send SMS之前就已經Load過整張單，如果此處不重新Load，新加的Record會出不來）
                    this.LoadAdditionalExpenseDataCallback(await Task.Factory.StartNew(() => LoadAdditionalExpenseData(BookingAirTicketResult.wBookingRid)));

                    if (pExpenseSubType == 10000000010061) __personChangedOrder.Clear();
                    if (pExpenseSubType == 10000000010062) __personRefund.Clear();
                    if (pExpenseSubType == 10000000010066) __personWaiting.Clear();
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            } finally {
                IsBusy = false;
            }
        }
        #endregion

        #region Passenger
        private void AddPassenger() {
            if (BookingResult.RowID <= 0) {
                ShowMessage(DialogType.Information, Lang.Msg_SaveBookingValidationMessage);
            } else if (string.IsNullOrEmpty(BookingFlightType)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.msgBookingTypeError));
            } else {
                //Note : This List contains only 2 elements, first, passenger info data,  and second, its copy of original one that can be used to reset data.
                var _ucPassengerLst = new List<UcPassengerInfoModel>();

                var _ucPassenger = CreateUcPassenger(null);
                _ucPassenger.wPassengerSeqNo = PassengerLst.Count + 1;
                _ucPassenger.ReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested.TryParse<long>();
                //Actual passenger info data, the first element
                _ucPassengerLst.Add(_ucPassenger);
                //Original passenger info data, the second element
                _ucPassengerLst.Add(_ucPassenger);

                if (!string.IsNullOrWhiteSpace(BookingResult.wReqAgentCodeIn)) {
                    ModelBase _param = new ModelBase() {
                        bActionType = ActionType.INSERT,
                        bData = _ucPassengerLst,
                        bFunctionCd = FunctionCd,
                        bPageActionType = ViewModelCode.UCPASSENGERINFO,
                        bMsg = BookingType.AIRTICKET.ToString()
                    };
                    CreatePopup(typeof(UcPassengerInfoView), string.Empty, _param, true, ActionType.INSERT);

                    if (_param.bPageActionType.Equals(ViewModelCode.UCPASSENGERINFO) && _param.bData != null) {
                        //Get add passenger data
                        UcPassengerInfoModel _addUcPassenger = null;
                        var _passengerLst = _param.bData as List<UcPassengerInfoModel>;
                        if (_passengerLst != null) {
                            _addUcPassenger = _passengerLst.FirstOrDefault() ?? new UcPassengerInfoModel();
                        } else {
                            _addUcPassenger = _param.bData as UcPassengerInfoModel;
                        }

                        UpdatePassengerLst(0, _addUcPassenger);
                    }
                } else {
                    ShowMessage(DialogType.Information, Lang.Msg_SaveBookingValidationMessage);
                }
            }
        }

        private void EditPassenger(GetPassengerByBookingRidResult pPassengerResult) {
            if (string.IsNullOrEmpty(BookingFlightType)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.msgBookingTypeError));
                return;
            }

            long _passengerRid = pPassengerResult.RowID;

            //Note : This List contains only 2 elements, first, passenger info data,  and second, its copy of original one that can be used to reset data.
            var _ucPassengerLst = new List<UcPassengerInfoModel>();
            //Actual passenger info data, the first element
            var _editUcPassenger = CreateUcPassenger(pPassengerResult);
            _ucPassengerLst.Add(_editUcPassenger);

            //Original passenger info data, the second element 
            pPassengerResult = OrgPassengerLst.FirstOrDefault(x => x.RowID == pPassengerResult.RowID); //Reload original data
            _ucPassengerLst.Add(CreateUcPassenger(pPassengerResult, true));

            var _oldAirTicketRouteLst = new List<UcAirTicketRouteModel>();
            _oldAirTicketRouteLst.AddRange(_editUcPassenger.UcAirTicketRouteModelList?.Select(route => RollsMary.Share.Utils.CastWithPropertyNames<UcAirTicketRouteModel>(route)));
            //-----------------------------------------------------------------------------------------

            ModelBase _param = new ModelBase() { bData = _ucPassengerLst, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bRowID = pPassengerResult.wPersonRid;
            _param.bMsg = BookingType.AIRTICKET.ToString();
            _param.bPageActionType = ViewModelCode.UCPASSENGERINFO;
            CreatePopup(typeof(UcPassengerInfoView), string.Empty, _param, true, ActionType.UPDATE);

            if (_param.bPageActionType.Equals(ViewModelCode.UCPASSENGERINFO) && _param.bData != null) {
                if (!EditedPassInfoLst.Contains(_passengerRid))
                    EditedPassInfoLst.Add(_passengerRid);

                var _passengerLst = _param.bData as List<UcPassengerInfoModel>;
                if (_passengerLst != null) {
                    _editUcPassenger = _passengerLst.FirstOrDefault() ?? new UcPassengerInfoModel();
                } else {
                    _editUcPassenger = _param.bData as UcPassengerInfoModel;
                }

                UpdatePassengerLst(_passengerRid, _editUcPassenger);

                // 更改行程
                if (pPassengerResult.wChangeOrderCount != _editUcPassenger.GetPassengerDetailsResult?.wChangeOrderCount) {
                    if (!__personChangedOrder.Contains(_param.bRowID))
                        __personChangedOrder.Add(_param.bRowID);
                }

                // 退款
                if (_editUcPassenger.GetPassengerDetailsResult?.wPassengerBookingStatus == "RF") {
                    if (pPassengerResult.wPassengerBookingStatus != _editUcPassenger.GetPassengerDetailsResult?.wPassengerBookingStatus) {
                        if (!__personRefund.Contains(_param.bRowID))
                            __personRefund.Add(_param.bRowID);
                    }
                }

                // 待飛
                if (__isPassengerWaiting) {
                    if (!__personWaiting.Contains(_param.bRowID))
                        __personWaiting.Add(_param.bRowID);
                }

                //Set For SMS Info
                if (ParamIn.bActionType != ActionType.INSERT && BookingAirTicketResult.wBookingStatus != "P") {
                    CheckPassengerRouteAction(_passengerRid, _editUcPassenger.AirTicketRoutesResultList, _oldAirTicketRouteLst);
                }

                //只有 wClassCd 可以轉
                foreach (var route in _editUcPassenger.AirTicketRoutesResultList)
                    __passengerRouteLst.Where(x => x.RowID == route.RowID && x.wLine == route.wLine && x.wClassCd != route.wClassCd).Foreach(x => { x.wClassCd = route.wClassCd; x.wUpdBy = -1; });
            }
        }

        private void DeletePassenger(GetPassengerByBookingRidResult pPassengerResult) {
            if (pPassengerResult != null) {
                pPassengerResult.wPassengerBookingStatus = "DL";
                pPassengerResult.wStatus = "T";

                __passengerRouteLst.Where(x => x.wTypeRid == pPassengerResult.RowID && x.wType == BookingType.PASSENGER.ToString()).Foreach(x => x.wStatus = 'T');
                __passengerRouteLst.Where(x => x.wTypeRid == pPassengerResult.wPassengerSeqNo && x.wType == BookingType.PASSENGER.ToString()).Foreach(x => x.wStatus = 'T');
                __oldPassengerRouteLst.Where(x => x.wTypeRid == pPassengerResult.RowID && x.wType == BookingType.PASSENGER.ToString()).Foreach(x => x.wStatus = 'T');
                __oldPassengerRouteLst.Where(x => x.wTypeRid == pPassengerResult.wPassengerSeqNo && x.wType == BookingType.PASSENGER.ToString()).Foreach(x => x.wStatus = 'T');

                SetPassengerTravelDocResult _travelDoc = null;
                while ((_travelDoc = __passengerTravelDocLst.FirstOrDefault(x => x.wSeqNo == pPassengerResult.wPassengerSeqNo)) != null)
                    __passengerTravelDocLst.Remove(_travelDoc);

                while ((_travelDoc = __passengerTravelDocLst.FirstOrDefault(x => x.wPassengerDetailsRid == pPassengerResult.RowID)) != null)
                    __passengerTravelDocLst.Remove(_travelDoc);

                CalculateTotalAmount();
            }
        }

        private UcPassengerInfoModel CreateUcPassenger(GetPassengerByBookingRidResult result, bool pIsReload = false) {
            var _ucPassenger = new UcPassengerInfoModel() {
                BookingType = BookingType.AIRTICKET,
                wDebitDt = UcDebitDateVM.wDebitDate,
                wExpDt = UcDebitDateVM.wExpenseDateTime,
                BookingRid = BookingResult.RowID,
                BookingStatus = BookingAirTicketResult.wBookingStatus,
                ReqAgentCode = UcStrCounterAndAccountVM.wAccountRequested,
                UcAirTicketRouteModelList = new List<UcAirTicketRouteModel>(),
                BookingFlightTypeName = BookingFlightTypeLst.FirstOrDefault(x => x.Key == BookingFlightType)?.Key,
                Currency = CurrencyLst.FirstOrDefault(x => x.Key == BookingAirTicketResult.wCurrCode)?.Title
            };


            var _ucRouteLst = new List<UcAirTicketRouteModel>();
            if (result != null) {
                _ucPassenger.ReqAgentCodeIn = result.wRequesterAcc;
                _ucPassenger.PassengerBookingStatus = result.wPassengerBookingStatus;
                _ucPassenger.BookingRefNo = Utils.GetPassengerRefNo(BookingResult.wRefNo, result.wPassengerSeqNo);

                //Opend Passenger Info Page from booking page to update data
                _ucPassenger.GetPassengerDetailsResult = (GetPassengerByBookingRidResult)RollsMary.Share.Utils.CloneObject(result);
                _ucPassenger.wPassengerSeqNo = result.wPassengerSeqNo.GetValueOrDefault(0);
                if (__passengerTravelDocLst.Count > 0)
                    _ucPassenger.SetPassengerTravelDocResult = __passengerTravelDocLst.FindAll(x => x.wPassengerDetailsRid == result.wPassengerSeqNo || x.wPassengerDetailsRid == result.RowID);

                // Note : If reload, original data will be assigned instead of edited data
                var _passengerRouteLst = pIsReload ? __oldPassengerRouteLst : __passengerRouteLst;

                if (_passengerRouteLst?.Count > 0) {
                    var _list = _passengerRouteLst.FindAll(x => x.wTypeRid == result.wPassengerSeqNo.GetValueOrDefault(-1));
                    if (_list.Count > 0) {
                        if (__originalBookingStatus == "P") {
                            _ucRouteLst.AddRange(CopyOriginalRouteLst());
                            foreach (var item in _ucRouteLst) {
                                foreach (var old in _list) {
                                    if (item.wLine == old.wLine) {
                                        item.RowID = old.RowID;
                                        item.wClassCd = old.wClassCd;
                                    } else {
                                        item.RowID = -item.RowID;
                                    }
                                }
                            }
                        } else {
                            _ucRouteLst.AddRange(CreateRouteLst(_list));
                        }

                    } else {
                        _ucRouteLst.AddRange(CopyOriginalRouteLst());
                        _ucRouteLst.ForEach(x => x.RowID = -x.RowID);
                    }
                } else {
                    _ucRouteLst.AddRange(CopyOriginalRouteLst());
                    _ucRouteLst.ForEach(x => x.RowID = -x.RowID);
                }
            } else {
                // We need to remove all Row Ids before save which are having value < 0 and reest it to 0.
                _ucPassenger.ReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested.TryParse<long>();
                _ucPassenger.GetPassengerDetailsResult = new GetPassengerByBookingRidResult() { wCrtDt = RollsMary.Share.Utils.Now, wStatus = "A" };
                _ucPassenger.PassengerBookingStatus = string.Empty;
                _ucPassenger.GetPassengerDetailsResult.RowID = PassengerLst.Count > 0 ? -(PassengerLst.Count + 2) : 0;
                _ucPassenger.GetPassengerDetailsResult.wPassengerSeqNo = PassengerLst.Count + 1;
                _ucPassenger.BookingRefNo = Utils.GetPassengerRefNo(BookingResult.wRefNo, _ucPassenger.GetPassengerDetailsResult.wPassengerSeqNo);
                _ucRouteLst.AddRange(this.CopyOriginalRouteLst());
                _ucRouteLst.ForEach(item => { item.RowID = -item.RowID; item.wExpiryDt = (DateTime)ExpiryDate; item.wIsWaiting = 'N'; });//待飛到期日需要default 為大單的到期日
            }

            _ucPassenger.UcAirTicketRouteModelList.AddRange(_ucRouteLst);

            if (PassengerLst.Count(item => item.RowID != _ucPassenger.GetPassengerDetailsResult.RowID) > 0)
                _ucPassenger.ClientAirTicketNoList = PassengerLst.Where(item => item.RowID != _ucPassenger.GetPassengerDetailsResult.RowID).Select(item => item.wClientTicketNo).ToList();

            return _ucPassenger;
        }

        private void UpdatePassengerStatus(string pBookingStatus) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            var passengerBookingStatus = pBookingStatus == "UQ" ? "CL" : pBookingStatus;
            PassengerLst.Where(item => item.wStatus == "A" && item.wPassengerBookingStatus != "DL")?.Foreach(item => item.wPassengerBookingStatus = passengerBookingStatus);
        }

        private void UpdateBookingStatusByPassengerBookingStatus() {
            // 所有小單都退款，大單退款
            if (PassengerLst.Count(x => x.wStatus == "A") > 0) {
                if (PassengerLst.Count(x => x.wStatus == "A") == PassengerLst.Count(x => x.wStatus == "A" && x.wPassengerBookingStatus == "RF")) {
                    RefundBooking(true);
                }
            }
        }

        /// <summary>
        /// 添加或更新乘客資料
        /// 添加或更新乘客航線
        /// </summary>
        /// <param name="pPassengerRid">原來的PassengerRid，Edit時>0，Add時=0</param>
        /// <param name="newPassenger">添加或修改后的乘客資料</param>
        private void UpdatePassengerLst(long pPassengerRid, UcPassengerInfoModel newPassenger) {
            // 刪除舊記錄
            {
                GetPassengerByBookingRidResult _passenger = null;
                while ((_passenger = PassengerLst.FirstOrDefault(x => (pPassengerRid > 0 && x.RowID == pPassengerRid) || (x.wPassengerSeqNo == newPassenger?.GetPassengerDetailsResult?.wPassengerSeqNo))) != null)
                    PassengerLst.Remove(_passenger);
            }

            if (newPassenger != null) {
                var _passenger = newPassenger.GetPassengerDetailsResult;
                _passenger.wBookingRid = BookingAirTicketResult.wBookingRid;
                _passenger.wRefNo = BookingResult.wRefNo;
                if (_passenger.wCrtDt == DateTime.MinValue) {
                    _passenger.wCrtDt = RollsMary.Share.Utils.Now;
                    _passenger.wCrtBy = LoginInfo.wUserRid.GetValueOrDefault();
                }

                // 檢查航線是否有修改，并更新passengerLst記錄
                CheckAndUpdatePassengerRoute(newPassenger.AirTicketRoutesResultList, _passenger.wPassengerSeqNo.GetValueOrDefault(0));

                // add route details
                if (__airportLst?.Count > 0) {
                    var _passengerRouteLst = __passengerRouteLst.FindAll(x => x.wTypeRid == _passenger.wPassengerSeqNo);
                    if (_passengerRouteLst?.Count > 0) {
                        var _departureRoute = _passengerRouteLst.Find(x => x.wLine == 1);
                        var _departureAirport = __airportLst.Find(x => x.RowID == _departureRoute.wDepartureAirportRid);
                        if (_departureAirport != null) {
                            _passenger.wDepartureAirport = _departureAirport.wCode + ", " + (LoginInfo.wUsrSysLang.ToLower().Equals("zh-tw") ? _departureAirport.wCName : _departureAirport.wEName) + ", " + _departureAirport.wCity;
                            _passenger.wAirportTravelClass = TravelClassLst.FirstOrDefault(x => x.Key == _departureRoute.wClassCd)?.Title;
                        }
                        // last arrival / first return details
                        int _minReturnWline = _passengerRouteLst.Where(y => y.wIsReturn == 'Y').Select(x => x.wLine).DefaultIfEmpty(0).Min();
                        int _maxArrivalWline = _passengerRouteLst.Where(y => y.wIsReturn == 'N').Select(x => x.wLine).DefaultIfEmpty(0).Max();
                        int _wLine = _minReturnWline != 0 ? _minReturnWline : _maxArrivalWline;

                        //Airport
                        long _arrivalRid = _passengerRouteLst.FirstOrDefault(x => x.wLine == _wLine).wArrivalAirportRid;
                        var _arrivalAirport = __airportLst.Find(x => x.RowID == _arrivalRid);
                        if (_arrivalAirport != null)
                            _passenger.wArrivalAirport = _arrivalAirport.wCode + ", " + (LoginInfo.wUsrSysLang.ToLower().Equals("zh-tw") ? _arrivalAirport.wCName : _arrivalAirport.wEName) + ", " + _arrivalAirport.wCity;

                        //Date
                        var _returnArrival = _passengerRouteLst.Find(y => y.wLine == _wLine);
                        if (_returnArrival != null)
                            _passenger.wReturnDepartureTime = _returnArrival.wTakeOffDt;
                    } else {
                        var _departureRoute = UcRouteVM.AirRouteLst.First(x => x.wLine == 1);
                        long _departureRid = _departureRoute.wDepartureAirportRid;
                        var _departureAirport = __airportLst.Find(x => x.RowID == _departureRid);
                        if (_departureAirport != null) {
                            _passenger.wDepartureAirport = _departureAirport.wCode + ", " + _departureAirport.wCName + ", " + _departureAirport.wCity;
                            _passenger.wAirportTravelClass = TravelClassLst.FirstOrDefault(x => x.Key == _departureRoute.wClassCd)?.Title;
                        }
                        // last arrival / first return details
                        int _minReturnWline = UcRouteVM.AirRouteLst.Where(x => x.wIsReturn == 'Y').Select(x => x.wLine).DefaultIfEmpty(0).Min();
                        int _maxArrivalWline = UcRouteVM.AirRouteLst.Where(x => x.wIsReturn == 'N').Select(x => x.wLine).DefaultIfEmpty(0).Max();
                        int _wLine = _minReturnWline != 0 ? _minReturnWline : _maxArrivalWline;

                        //Airport
                        long _arrivalRid = UcRouteVM.AirRouteLst.FirstOrDefault(x => x.wLine == _wLine).wArrivalAirportRid;
                        var _arrivalPort = __airportLst.Find(x => x.RowID == _arrivalRid);
                        if (_arrivalPort != null)
                            _passenger.wArrivalAirport = _arrivalPort.wCode + ", " + (LoginInfo.wUsrSysLang.ToLower().Equals("zh-tw") ? _arrivalPort.wCName : _arrivalPort.wEName) + ", " + _arrivalPort.wCity;

                        //Date
                        var _returnArrival = UcRouteVM.AirRouteLst.FirstOrDefault(x => x.wLine == _wLine);
                        if (_returnArrival != null)
                            _passenger.wReturnDepartureTime = _returnArrival.wTakeOffDt;
                    }

                    PassengerLst.Add(_passenger);

                    __isPassengerChangeOrder = PassengerLst.Any(x => x.wPassengerBookingStatus == "CO" && EditedPassInfoLst.Contains(x.RowID));
                    __isPassengerRefund = PassengerLst.Any(x => x.wPassengerBookingStatus == "RF" && EditedPassInfoLst.Contains(x.RowID));
                    // __isPassengerInfoWT = PassengerInfoListData.Any(q => q.wPassengerBookingStatus == "WT" && EditedPassInfoLst.Contains(q.RowID));

                    //Note : OriginalPassengerInfoListData is used to revert change when edit passenger info data again
                    if (OrgPassengerLst.Any(x => x.RowID == _passenger.RowID) == false)
                        OrgPassengerLst.Add(_passenger);

                    __passengerTravelDocLst.RemoveAll(x => x.wPassengerDetailsRid == _passenger.wPassengerSeqNo);
                    __passengerTravelDocLst.RemoveAll(x => x.wPassengerDetailsRid == _passenger.RowID);

                    if (newPassenger.SetPassengerTravelDocResult?.Count > 0)
                        __passengerTravelDocLst.AddRange(newPassenger.SetPassengerTravelDocResult);

                    CalculateTotalAmount();
                    UpdateBookingStatusByPassengerBookingStatus();
                }
            }
        }

        private void CheckPassengerRouteAction(long passengerRid, List<GetAirTicketRouteLstResult> newRouteLst, List<UcAirTicketRouteModel> oldRouteLst) {
            string _actionType = string.Empty;

            if (__isPassengerChangeOrder) {
                _actionType = "CO";
            } else if (__isPassengerRefund) {
                _actionType = "RF";
            } else if (__isPassengerWaiting) {
                _actionType = "WT";
            } else {
                foreach (var rout in newRouteLst) {
                    var _oldRoute = oldRouteLst.FirstOrDefault(item => item.wLine == rout.wLine);
                    if (_oldRoute == null) {
                        _actionType = "CO";
                    } else if (_oldRoute.wDepartureAirportRid != rout.wDepartureAirportRid
                           || _oldRoute.wArrivalAirportRid != rout.wArrivalAirportRid
                           || _oldRoute.wTakeOffDt != rout.wTakeOffDt
                           || _oldRoute.wClassCd != rout.wClassCd
                           || _oldRoute.wFlightType != rout.wFlightType
                           || _oldRoute.wDepartFlightNo != rout.wDepartFlightNo
                           || _oldRoute.wDepartureTerminal != rout.wDepartureTerminal
                           || _oldRoute.wAirline != rout.wAirline
                           || _oldRoute.wPNRNo != rout.wPNRNo) {
                        _actionType = "CO";
                    }

                    // 任意一條航線被修改，跳出Checking
                    if (!string.IsNullOrWhiteSpace(_actionType))
                        break;
                }
            }

            if (!string.IsNullOrWhiteSpace(_actionType)) {
                if (this.__passengerChangedTicketActionLst.Count(x => x.RowID == passengerRid) == 0) {
                    // Add
                    this.__passengerChangedTicketActionLst.Add(new AirTicketChangeModel { wChangeActionType = _actionType, RowID = passengerRid });
                } else {
                    // update
                    this.__passengerChangedTicketActionLst.Where(x => x.RowID == passengerRid).Foreach(x => x.wChangeActionType = _actionType);
                }
            }
        }

        private void CheckAndUpdatePassengerRoute(IEnumerable<GetAirTicketRouteLstResult> pRouteLst, int pSeqNo) {
            __isPassengerWaiting = false;

            // 乘客有自己的航線
            if (pRouteLst != null) {
                // 刪除舊客戶航線，然後添加新的客戶航線
                __passengerRouteLst.RemoveAll(item => item.wTypeRid == pSeqNo && item.wType == BookingType.PASSENGER.ToString());
                // Asign wType = Passenger And Add To List
                __passengerRouteLst.AddRange(pRouteLst.Foreach(x => { x.wType = BookingType.PASSENGER.ToString(); x.wTypeRid = pSeqNo; }));

                // __isPassengerInfoWT = true 说明已经在前面check过wIsWaiting
                if (!__isPassengerWaiting)
                    foreach (var item in __passengerRouteLst) {
                        var airTicketRoute = __oldPassengerRouteLst?.FirstOrDefault(x => x.RowID == item.RowID);
                        if (airTicketRoute != null && airTicketRoute.wIsWaiting != item.wIsWaiting) {
                            __isPassengerWaiting = true;
                            break;
                        }
                    }
            }
        }
        #endregion

        #region Voucher
        private void AddVoucher() {
            if (BookingAirTicketResult.wBookingRid <= 0) {
                ShowMessage(DialogType.Information, Lang.Msg_SaveBookingValidationMessage);
            } else {
                ModelBase _param = new ModelBase() { bData = Utils.GeTempUsedVoucherNo(VoucherLst, UcAdditionalExpensesLstVM), bFunctionCd = ViewModelCode.VOUCHERLST };
                CreatePopup(typeof(eVoucherLstView), "", _param, true);

                AddVoucherLstData(_param);
            }
        }

        private void AddVoucherLstData(ModelBase pRtn) {
            var _voucherLst = pRtn.bData as List<GetVoucherResult>;

            if (_voucherLst?.Count > 0) {
                foreach (var item in _voucherLst) {
                    var rt = new SeteVoucherResult() {
                        wBookingRid = BookingAirTicketResult.wBookingRid,
                        wVoucherRid = item.RowID,
                        wVoucherNo = item.wVoucherRefNo.ToString(),
                        wVoucherType = item.wVoucherType,
                        wAmount = item.wVoucherValue,
                        wServiceCounterName = item.wCounterCName,
                        wServiceCounterRid = item.wCounterRID,
                        wLineGrp = item.wCorporateCName.IsNull(string.Empty),
                        wCurrCode = item.wVoucherCurrCode,
                        wRemark = item.wRemark,
                        wTicketType = "AIRTICKET",
                        wSeqNo = 1,
                        wStatus = "I",
                        wCrtDt = RollsMary.Share.Utils.Now,
                        wCrtBy = base.UpdateUserRid ?? 0,
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wUpdDt = RollsMary.Share.Utils.Now
                    };

                    if (VoucherLst.Count(x => x.wVoucherRid == item.RowID) == 0)
                        VoucherLst.Add(rt);
                }
            }
        }

        private void RemoveVoucher(SeteVoucherResult voucher) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                VoucherLst.Remove(voucher);
                voucher.wStatus = "T";
            }
        }
        #endregion

        #region Route
        // 根據機票類型更新航線
        private void UpdateAirRoute() {
            if (!__isUpdate) return;

            // 如果沒有航線，初始化第一條航線
            if (!(UcRouteVM.AirRouteLst?.Count > 0))
                this.InitFirstRoute(BookingResult?.RowID ?? 0);

            var _routeLst = new ObservableCollection<UcAirTicketRouteModel>();
            //航線類型
            var _bookingFlightType = Share.Global.Constants.BookingFlightType.None;
            Enum.TryParse(BookingFlightType, out _bookingFlightType);

            switch (_bookingFlightType) {
                case Share.Global.Constants.BookingFlightType.ONEWAY: // 單程
                    // 隱藏添加航線Button
                    UcRouteVM.IsVisibileAddFlightBtn = false;
                    if (UcRouteVM.AirRouteLst.Count > 0) {
                        var _route = UcRouteVM.AirRouteLst.First();
                        // 非回程
                        _route.IsEnableReturnBtn = false;
                        // 隱藏刪除航線Button
                        _route.IsVisibleDeleteBtn = false;
                        // 出發機場
                        _route.SelectedDepartureAirport = __airportOptionsLst.FirstOrDefault(x => x.Key == _route.wDepartureAirportRid.ToString());
                        // 抵達機場
                        _route.SelectedArrivalAirport = __airportOptionsLst.FirstOrDefault(x => x.Key == _route.wArrivalAirportRid.ToString());
                        // 航班
                        _route.SelectedAirline = __airLineLst.FirstOrDefault(x => x.Key == _route.wAirline);
                        _route.wIsWaiting = 'N';

                        _routeLst.Add(_route);
                    }
                    break;
                case Share.Global.Constants.BookingFlightType.ROUND: // 雙程
                    // 隱藏添加航線Button
                    UcRouteVM.IsVisibileAddFlightBtn = false;
                    // 只取前兩條航線的數據
                    for (int i = 0; i < UcRouteVM.AirRouteLst.Take(2).Count(); i++) {
                        var _route = UcRouteVM.AirRouteLst[i];

                        _route.IsEnableReturnBtn = i == 1;
                        _route.SelectedDepartureAirport = __airportOptionsLst.FirstOrDefault(x => x.Key == _route.wDepartureAirportRid.ToString());
                        _route.SelectedArrivalAirport = __airportOptionsLst.FirstOrDefault(x => x.Key == _route.wArrivalAirportRid.ToString());
                        _route.SelectedAirline = __airLineLst.FirstOrDefault(x => x.Key == _route.wAirline);
                        _route.wIsWaiting = 'N';

                        _route.wIsReturn = i == 1 ? 'Y' : 'N';
                        _routeLst.Add(_route);
                    }

                    // 單程 --> 雙程，增加一條航線
                    if (_routeLst.Count < 2) {
                        var _route = new UcAirTicketRouteModel();
                        _route.wIsReturn = 'Y';
                        _route.wIsWaiting = 'N';
                        _route.wLine = 2;
                        _route.wTakeOffDt = DateTime.Now;
                        _route.wArrivalDt = DateTime.Now;
                        _route.wType = BookingType.AIRTICKET.ToString();
                        _route.IsVisibleDeleteBtn = false;
                        _route.IsEnableReturnBtn = true;
                        _route.SelectedArrivalAirport = __airportOptionsLst.FirstOrDefault(x => x.Key == UcRouteVM.AirRouteLst[0].wDepartureAirportRid.ToString());
                        _route.SelectedDepartureAirport = __airportOptionsLst.FirstOrDefault(x => x.Key == UcRouteVM.AirRouteLst[0].wArrivalAirportRid.ToString());
                        _routeLst.Add(_route);
                    }
                    break;
                case Share.Global.Constants.BookingFlightType.MULTI: // 多程
                    // 顯示添加航線Button
                    UcRouteVM.IsVisibileAddFlightBtn = true;
                    for (int i = 0; i < UcRouteVM.AirRouteLst.Count; i++) {
                        var item = UcRouteVM.AirRouteLst[i];

                        item.IsEnableReturnBtn = i > 0;
                        item.IsVisibleDeleteBtn = i > 1;
                        item.SelectedDepartureAirport = __airportOptionsLst.FirstOrDefault(x => x.Key == item.wDepartureAirportRid.ToString());
                        item.SelectedArrivalAirport = __airportOptionsLst.FirstOrDefault(x => x.Key == item.wArrivalAirportRid.ToString());
                        item.SelectedAirline = __airLineLst.FirstOrDefault(x => x.Key == item.wAirline);
                        item.wIsReturn = 'N';
                        item.wIsWaiting = 'N';

                        _routeLst.Add(item);
                    }

                    if (UcRouteVM.AirRouteLst.Count < 2) {
                        var _route = new UcAirTicketRouteModel {
                            wIsReturn = 'N',
                            wIsWaiting = 'N',
                            wLine = 2,
                            wTakeOffDt = DateTime.Now,
                            wArrivalDt = DateTime.Now,
                            wType = BookingType.AIRTICKET.ToString(),
                            IsVisibleDeleteBtn = false,
                            IsEnableReturnBtn = true
                        };


                        _routeLst.Add(_route);
                    }
                    break;
                default:
                    break;
            }

            _routeLst.Foreach(item => item.IsDestination = false);
            var _rout = _routeLst.Where(item => item.wIsReturn == 'N').OrderBy(item => item.wLine).LastOrDefault();
            if (_rout != null)
                _rout.IsDestination = true;
            UcRouteVM.AirRouteLst = _routeLst;
            // 大單盤結
            UcRouteVM.AirRouteLst.Foreach(x => {
                // 航線類型 wType = "AIRTICKET"
                x.wType = BookingType.AIRTICKET.ToString();
                // 關聯訂單 wTypeRid = eBookingAirTicket.RowId
                x.wTypeRid = BookingAirTicketResult.RowID;
            });
        }

        private void InitFirstRoute(long pBookingRid = 0) {
            UcRouteVM.AirRouteLst = new ObservableCollection<UcAirTicketRouteModel>() {
                new UcAirTicketRouteModel() {
                    wLine = 1,
                    wTypeRid = pBookingRid,
                    wIsReturn = 'N',
                    wIsWaiting = 'N',
                    wTakeOffDt = DateTime.Now,
                    wArrivalDt = DateTime.Now,
                    wType = BookingType.AIRTICKET.ToString(),
                    IsDestination = true
                }
            };
        }

        private ObservableCollection<UcAirTicketRouteModel> CreateRouteLst(IEnumerable<GetAirTicketRouteLstResult> routeLst) {
            var _rtnLst = new ObservableCollection<UcAirTicketRouteModel>();

            if (routeLst?.Any() == true) {
                var _result = Share.Global.OptionLst.AirportLst.GetAirportLst(true);

                foreach (var item in routeLst.OrderBy(item => item.wLine)) {
                    var _route = new UcAirTicketRouteModel();
                    RollsMary.Share.Utils.CopyClassProperties(item, ref _route);
                    _route.RowID = item.RowID;
                    _route.SelectedAirline = __airLineLst.FirstOrDefault(x => x.Key == item.wAirline);
                    _route.SelectedDepartureAirport = _result.FirstOrDefault(x => x.Key == item.wDepartureAirportRid.ToString());
                    _route.SelectedArrivalAirport = _result.FirstOrDefault(x => x.Key == item.wArrivalAirportRid.ToString());
                    _route.IsEnableReturnBtn = item.wLine > 1;
                    _route.IsVisibleDeleteBtn = _rtnLst.Count > 1;
                    _route.wArrivalDt = item.wArrivalDateTime.TryParse<DateTime>();
                    _route.wTakeOffDt = item.wTakeOffDateTime.TryParse<DateTime>();
                    _route.IsDestination = item.wIsDestination == 'Y';

                    _rtnLst.Add(_route);
                }
            }

            return _rtnLst;
        }

        private List<UcAirTicketRouteModel> CopyOriginalRouteLst() {
            return UcRouteVM.AirRouteLst.Select(x => RollsMary.Share.Utils.CloneObject(x) as UcAirTicketRouteModel).ToList();
        }
        #endregion

        #region SAVE BOOKING
        private async Task<bool> SaveBookingResult(long pUpdBy) {
            var hasError = true;
            if (!this.IsBusy) {
                try {
                    // 如果沒有經手人，拋出異常
                    if (pUpdBy <= 0)
                        throw new ArgumentException(Lang.global_msgMissActionCode);

                    this.IsBusy = true;

                    // 狀態
                    if (string.IsNullOrWhiteSpace(BookingAirTicketResult.wBookingStatus))
                        BookingAirTicketResult.wBookingStatus = "P";

                    var _rt = new ActionBookingAirTicketRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bNonceToken = __nonceGuid,
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pBookingResult = SetBookingResult(BookingAirTicketResult.wBookingStatus, pUpdBy);
                    _rt.pBookingAirTicketResult = SetBookingAirTicketResult(BookingAirTicketResult.wBookingStatus, pUpdBy);
                    // 取票地點
                    _rt.pTicketCollectionResult = SetTicketCollectionResult(BookingAirTicketResult.wBookingRid, pUpdBy);
                    // 消費券
                    _rt.pVoucherLst = SetVoucherResult(BookingAirTicketResult.wBookingStatus, pUpdBy);
                    // 客戶資料
                    _rt.pPassengerLst = SetPassengerResult(BookingAirTicketResult.wBookingStatus, pUpdBy);
                    // 旅遊旅遊證件
                    _rt.pPassengerTravelDocLst = __passengerTravelDocLst?.ToArray();
                    // 航線
                    _rt.pAirTicketRouteLst = SetAirTicketRouteResult(pUpdBy);

                    this.SetDefualtValue(_rt);

                    //设置小单取消/退款原因
                    if (_rt.pPassengerLst?.Length > 0) {
                        foreach (var item in _rt.pPassengerLst) {
                            var passenger = this.PassengerLst?.FirstOrDefault(x => x.RowID == item.RowID);
                            if (passenger != null && (passenger.wPassengerBookingStatus == "CL" || passenger.wPassengerBookingStatus == "RF")) {
                                //如果小单没有取消/退款原因，使用大单取消/退款原因
                                if (string.IsNullOrWhiteSpace(passenger.wCancelReasonCd) || passenger.wCancelDt == null) {
                                    item.wCancelDt = this.UcDebitDateVM.wCancelDate;
                                    item.wCancelReasonCd = this.UcDebitDateVM.wCancelReason.IsNull(string.Empty);
                                    item.wOtherReason = this.UcDebitDateVM.wOtherReason.IsNull(string.Empty);
                                    if (passenger.wPassengerBookingStatus == "RF") {
                                        item.wCancelDebitDt = this.UcDebitDateVM.wCancelDebitDate;
                                    }
                                } else {
                                    //取消/退款日期
                                    item.wCancelDt = passenger.wCancelDt;
                                    //取消/退款日期
                                    item.wCancelDebitDt = passenger.wCancelDebitDt;
                                    //取消/退款原因类型
                                    //原因不能为null，当null时，使用string.Empty
                                    item.wCancelReasonCd = passenger.wCancelReasonCd.IsNull(string.Empty);
                                    //取消/退款其他原因
                                    //原因不能为null，当null时，使用string.Empty
                                    item.wOtherReason = passenger.wOtherReason.IsNull(string.Empty);
                                }
                            }
                        }
                    }

                    //根据大单改变小单的状态，否则会出现大、小单状态不一致的情况
                    //e.g. 新建一张单，保存完成后（此时没有客户）， 完成 --> 不保存 --> 添加客户 --> 保存（大单完成，小单处理中）
                    if (_rt.pBookingAirTicketResult.wBookingStatus != "P" && _rt.pPassengerLst?.Length > 0) {
                        foreach (var item in _rt.pPassengerLst.Where(item => item.wStatus == "A")) {
                            switch (_rt.pBookingAirTicketResult.wBookingStatus) {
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

                    //获取扣數櫃台的貨幣
                    _rt.pBookingAirTicketResult.wCurrCode = this.GetDebitCounterCurrrCode(_rt.pBookingResult.wDebitCounterRid);

                    //datime 转string 转到WCF 解决时区
                    _rt.pBookingResult.wCancelDate = _rt.pBookingResult.wCancelDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                    _rt.pBookingResult.wDepositDebitDate = _rt.pBookingResult.wDepositDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                    _rt.pBookingResult.wCancelDebitDate = _rt.pBookingResult.wCancelDebitDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                    _rt.pBookingResult.wDebitDate = _rt.pBookingResult.wDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                    _rt.pBookingAirTicketResult.wExpiryDate = _rt.pBookingAirTicketResult.wExpiryDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                    _rt.pBookingResult.wExpDateTime = _rt.pBookingResult.wExpDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);

                    var _rp = await Task.Factory.StartNew(() => __repository.ActionBookingAirTicket(_rt, ParamIn.bActionType));
                    if (_rp.msg != "OK") {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wBookingAirTicket, ParamIn.bActionType.ToString(), _rp.msg));
                    } else {
                        hasError = false;

                        await this.LoadData(_rp.wBookingRid);

                        await this.ReloadBookingData(_rp.wBookingRid);

                        await this.SendSMS(_rp.wBookingRid);
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wBookingAirTicket, ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    this.IsBusy = false;
                }
            }

            return hasError;
        }

        private SetBookingResult SetBookingResult(string pBookingStatus, long pUpdBy) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            var _bookingResult = new SetBookingResult {
                RowID = BookingResult.RowID,
                wBookingType = BookingType.AIRTICKET.ToString(),// booking type is air ticket need to modified with enum or mLookup table
                wRefNo = BookingResult.wRefNo,
                wGUID = Guid.NewGuid(),
                wDebitCounterRid = UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>(-1),
                wReqCounterRid = UcStrCounterAndAccountVM.wReqStrCounter.TryParse<long>(-1),
                wReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested,
                wDebitAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount,
                wReqCustomerRid = UcStrCounterAndAccountVM.wClientRequested.TryParse<long>(-1),
                wDebitCustomerRid = UcStrCounterAndAccountVM.wDebitClientAccount.TryParse<long>(-1),
                wApprovalAgentCodeIn = UcStrCounterAndAccountVM.wOwnerCode, // need to change Acount Owner/Authorizier - query how to get
                wReqDepartment = UcStrCounterAndAccountVM.wDepartmentRequested,
                wReqUserRid = UcStrCounterAndAccountVM.wStaffRequested.TryParse<long>(-1),
                wAsstBooker = UcStrCounterAndAccountVM.ComboText.IsNull(string.Empty),
                wAssBookerTel = UcStrCounterAndAccountVM.wAssistantBookerPhn.IsNull(string.Empty),
                wCrtBy = BookingResult.RowID > 0 ? BookingResult.wCrtBy : pUpdBy,
                wCrtDt = BookingResult.RowID > 0 ? BookingResult.wCrtDt : RollsMary.Share.Utils.Now,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
                wDebitDt = UcDebitDateVM.wDebitDate.GetValueOrDefault(),
                wExpDt = UcDebitDateVM.wExpenseDateTime.GetValueOrDefault(),
                wUseTravelPkg = UcTravelPackageVM.IsUseTravelPackage ? 'Y' : 'N',
                wTravePkgRid = !UcTravelPackageVM.IsUseTravelPackage ? -1 : UcTravelPackageVM.wTravePkgRid.TryParse<long>(-1),
                wEventCodeRid = UcTravelPackageVM.wEventCodeRid,
                wDeptFollwedCd = UcStrCounterAndAccountVM.wDeptFollwedCd.IsNull(string.Empty),
                wStaffTelephone = UcStrCounterAndAccountVM.wStaffTelephone.IsNull(string.Empty),
                wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid <= 0 ? -1 : UcStrCounterAndAccountVM.wStaffFollwedRid,
                wAsstBookerEmail = UcStrCounterAndAccountVM.wAsstBookerEmail.IsNull(string.Empty),
                wOwnerAuthTelephone = UcStrCounterAndAccountVM.wOwnerAuthTelephone.IsNull(string.Empty),
                wDepositAmt = UcStrCounterAndAccountVM.wDepositAmt,
                wDepositDebitDt = UcStrCounterAndAccountVM.wDepositDebitDate.GetValueOrDefault(DateTime.Today),
                wBookingStatus = pBookingStatus,
                wCancelBy = BookingResult.wCancelBy,
                wCancelDebitDt = BookingResult.wCancelDebitDt,
                wCancelDt = BookingResult.wCancelDt,
                wCancelReasonCd = string.Empty,
                wOtherReason = string.Empty,
                wGiftReasonCd = BookingResult.wGiftReasonCd,
                wCoordinator = UcStrCounterAndAccountVM.wCoordinator,
                wIsUser = UcStrCounterAndAccountVM.IsUser ? 'Y' : 'N',
                wUser = UcStrCounterAndAccountVM.wUser,
                wProgramCentreRid = BookingResult.wProgramCentreRid

            };

            //根據狀態設置eBooking中取消相關的屬性，避免在界面上操作多個按鈕時會把這些保存起來
            //e.g.狀態處理中，點擊取消后不保存再點擊確認消費，會把取消日期原因等保存進去
            if (new string[] { "RF", "CL", "UQ" }.Contains(pBookingStatus)) {
                _bookingResult.wCancelBy = pUpdBy;
                _bookingResult.wCancelDt = UcDebitDateVM.wCancelDate;
                _bookingResult.wCancelDebitDt = UcDebitDateVM.wCancelDebitDate;

                _bookingResult.wOtherReason = UcDebitDateVM.wOtherReason.IsNull(string.Empty);
                _bookingResult.wCancelReasonCd = new[] { "CL", "RF" }.Contains(pBookingStatus) ? UcDebitDateVM.wCancelReason : string.Empty;
            }

            return _bookingResult;
        }

        private GetBookingAirTicketResult SetBookingAirTicketResult(string pBookingStatus, long pUpdBy) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            var _airTicketResult = new GetBookingAirTicketResult {
                RowID = BookingAirTicketResult.RowID,
                wBookingRid = BookingAirTicketResult.wBookingRid,
                wAdditionalExp = UcAdditionalExpensesLstVM.AdditionalExpensesList?.Sum(x => x.wTotalAmt) ?? 0,
                wChangeTicket = BookingAirTicketResult.wChangeTicket,
                wCurrCode = BookingAirTicketResult.wCurrCode,
                wExpAmt = BookingAirTicketResult.wExpAmt,
                wExpiryDt = ExpiryDate.GetValueOrDefault(DateTime.MinValue),
                wFlightType = BookingFlightType,
                wIsRefund = BookingAirTicketResult.wIsRefund,
                wOrderNo = BookingAirTicketResult.wOrderNo.IsNull(string.Empty),
                wPaymentMethod = PaymentMethod,
                wQuantity = BookingAirTicketResult.wQuantity,
                wReceiptNo = BookingAirTicketResult.wReceiptNo.IsNull(string.Empty),
                wRemark = BookingAirTicketResult.wRemark.IsNull(string.Empty),
                wSeqNo = BookingAirTicketResult.wSeqNo,
                wStatus = 'A',
                wTotalAmt = TotalAmount,
                wTotalCost = TotalCost,
                wTravelAgencyRid = BookingAirTicketResult.wTravelAgencyRid,
                wUnqualifiedRid = BookingAirTicketResult.wUnqualifiedRid,
                wCrtBy = BookingAirTicketResult.RowID > 0 ? BookingAirTicketResult.wCrtBy : pUpdBy,
                wCrtDt = BookingAirTicketResult.RowID > 0 ? BookingAirTicketResult.wCrtDt : RollsMary.Share.Utils.Now,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
                wBookingStatus = pBookingStatus,
                wOldBookingStatus = this.__oldBookingStatus // 返回此值用来判断订单是否被其他用户做了状态转换操作（确认消费等）
            };


            if (BookingAirTicketResult.wIsRefund == '\0') {
                BookingAirTicketResult.wIsRefund = 'N';
            }

            if (BookingAirTicketResult.wTravelAgencyRid < 1)
                BookingAirTicketResult.wTravelAgencyRid = -1;

            if (string.IsNullOrEmpty(BookingAirTicketResult.wOrderNo))
                BookingAirTicketResult.wOrderNo = string.Empty;

            if (string.IsNullOrEmpty(BookingAirTicketResult.wCurrCode))
                BookingAirTicketResult.wCurrCode = string.Empty;

            if (string.IsNullOrEmpty(BookingAirTicketResult.wRemark))
                BookingAirTicketResult.wRemark = string.Empty;

            return _airTicketResult;
        }

        private SetTicketCollectionResult SetTicketCollectionResult(long pBookingRid, long pUpdBy) {
            return TicketCollectionResult == null ? null : new SetTicketCollectionResult {
                RowID = TicketCollectionResult.RowID,
                wBookingRid = pBookingRid,
                wCollDate = TicketCollectionResult.wCollDate,
                wCollDateTime = TicketCollectionResult.wCollDateTime,
                wCollRemark = TicketCollectionResult.wCollRemark,
                wCollStaff = TicketCollectionResult.wCollStaff,
                wCrtBy = TicketCollectionResult.RowID > 0 ? TicketCollectionResult.wCrtBy : pUpdBy,
                wCrtDt = TicketCollectionResult.RowID > 0 ? TicketCollectionResult.wCrtDt : RollsMary.Share.Utils.Now,
                wIsCollected = TicketCollectionResult.wIsCollected,
                wSeqNo = TicketCollectionResult.wSeqNo,
                wTicCollPoint = TicketCollectionResult.wTicCollPoint,
                wUpdBy = string.Compare(TicketCollectionResult.wIsCollected, "true", true) == 0 ? pUpdBy : 0,
                wUpdDt = RollsMary.Share.Utils.Now
            };
        }

        private SeteVoucherResult[] SetVoucherResult(string pBookingStatus, long pUpdBy) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            if (new[] { "CL", "UQ", "RF" }.Contains(pBookingStatus))
                VoucherLst.Foreach(item => item.wStatus = "T");

            return VoucherLst.Foreach(item => {
                item.wCrtBy = item.wCrtBy > 0 ? item.wCrtBy : pUpdBy;
                item.wUpdBy = pUpdBy;
                item.wUpdDt = RollsMary.Share.Utils.Now;
            }).ToArray();
        }

        private GetPassengerDetailsResult[] SetPassengerResult(string pBookingStatus, long pUpdBy) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            var _passengerLst = this.PassengerLst.Select(result => new GetPassengerDetailsResult {
                RowID = result.RowID,
                wBookingRid = result.wBookingRid,
                wRoomBookingRid = -1,
                wPersonRid = result.wPersonRid,
                wClientTicketNo = result.wClientTicketNo,
                wStatus = string.IsNullOrWhiteSpace(result.wStatus) ? "A" : result.wStatus,
                wPassengerBookingStatus = (result.wPassengerBookingStatus == "CO" || result.wPassengerBookingStatus == "WT") ? "C" : result.wPassengerBookingStatus,
                wRemark = string.IsNullOrEmpty(result.wRemark) ? string.Empty : result.wRemark,
                wRequesterAcc = result.wRequesterAcc > 0 ? result.wRequesterAcc : -1,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
                wCrtBy = result.RowID > 0 ? result.wCrtBy : pUpdBy,
                wCrtDt = result.RowID > 0 ? result.wCrtDt : RollsMary.Share.Utils.Now,
                wType = BookingType.AIRTICKET.ToString(),
                wAmount = result.wAmount,
                wCost = result.wCost,
                wPassengerSeqNo = result.wPassengerSeqNo,
                wCancelBy = result.wCancelBy,
                wCancelDebitDt = result.wCancelDebitDt,
                wCancelDt = result.wCancelDt,
                wChangeOrderCount = result.wChangeOrderCount,
                wCancelReasonCd = result.wCancelReasonCd,
                wOtherReason = result.wOtherReason ?? string.Empty,
                wIsWaiting = result.wIsWaiting,
                wRouteRid = -1
            }).ToArray();

            if (new[] { "CL", "UQ" }.Contains(pBookingStatus))
                _passengerLst.Where(item => item.wStatus == "A").Foreach(item => item.wPassengerBookingStatus = "CL");

            return _passengerLst;
        }

        private GetAirTicketRouteLstResult[] SetAirTicketRouteResult(long pUpdBy) {
            var _routeLst = new List<GetAirTicketRouteLstResult>();
            // 設定航線 - 機票
            if (UcRouteVM.AirRouteLst?.Count > 0) {
                foreach (var item in UcRouteVM.AirRouteLst) {
                    var _result = new GetAirTicketRouteLstResult();
                    RollsMary.Share.Utils.CopyClassProperties(item, ref _result);

                    _result.RowID = item.RowID;
                    _result.wTypeRid = BookingAirTicketResult.RowID;
                    _result.wFlightType = BookingAirTicketResult.wFlightType;
                    _result.wUpdBy = pUpdBy;
                    _result.wUpdDt = RollsMary.Share.Utils.Now;
                    _result.wIsDestination = item.IsDestination ? 'Y' : 'N';

                    _routeLst.Add(_result);
                }

                _routeLst.Where(item => item.RowID <= 0).Foreach(item => {
                    item.wCrtBy = pUpdBy;
                    item.wCrtDt = RollsMary.Share.Utils.Now;
                });
            }

            //設定航線 - 乘客
            if (__passengerRouteLst?.Count > 0) {
                __passengerRouteLst.Where(item => item.RowID <= 0).Foreach(item => {
                    item.wCrtBy = pUpdBy;
                    item.wCrtDt = RollsMary.Share.Utils.Now;
                    item.wUpdBy = pUpdBy;
                    item.wUpdDt = RollsMary.Share.Utils.Now;
                });

                // 如果狀態是【處理中】，小單航線要跟著大單一起修改
                if (__oldBookingStatus.IsNull("P") == "P") {
                    foreach (var num in __passengerRouteLst.GroupBy(x => x.wTypeRid)) {
                        var _passengerRoute = __passengerRouteLst.FindAll(x => x.wTypeRid == num.Key);
                        foreach (var item in UcRouteVM.AirRouteLst) {
                            var result = new GetAirTicketRouteLstResult();
                            RollsMary.Share.Utils.CopyClassProperties(item, ref result);
                            result.RowID = -(_passengerRoute[0].RowID);
                            result.wTypeRid = _passengerRoute[0].wTypeRid;
                            result.wType = "PASSENGER";
                            result.wCrtBy = pUpdBy;
                            result.wUpdBy = pUpdBy;
                            result.wExpiryDt = ExpiryDate;
                            result.wIsDestination = item.IsDestination ? 'Y' : 'N';
                            foreach (var old in _passengerRoute) {
                                if (result.wLine == old.wLine) {
                                    result.RowID = old.RowID;
                                    result.wClassCd = old.wClassCd.IsNull(item.wClassCd);
                                    result.wTypeRid = old.wTypeRid;
                                }
                            }

                            _routeLst.Add(result);
                        }
                    }
                } else {
                    _routeLst.AddRange(__passengerRouteLst);
                }
            }

            // 如果小單（乘客）沒有航線，根據大單創建航線
            if (PassengerLst?.Count > 0) {
                foreach (var item in PassengerLst.Where(item => _routeLst.Any(rout => rout.wTypeRid == item.wPassengerSeqNo.GetValueOrDefault(0) && rout.wType == "PASSENGER") == false)) {
                    foreach (var rout in _routeLst.Where(rout => rout.wType == "AIRTICKET").Select(rout => RollsMary.Share.Utils.CloneObject(rout) as GetAirTicketRouteLstResult).ToList()) {
                        rout.RowID = -1;
                        rout.wType = "PASSENGER";
                        rout.wTypeRid = item.wPassengerSeqNo.GetValueOrDefault(0);
                        _routeLst.Add(rout);
                    }
                }
            }

            // 把出發時間、到達時間轉成字符串形式，否則會出現時區偏差問題
            foreach (var item in _routeLst) {
                item.wTakeOffDateTime = item.wTakeOffDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                item.wArrivalDateTime = item.wArrivalDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
            }

            // 重新排一下序，否則可能會有間隔或者重複（bug. UcAirTicketRouteDtlViewModel.AddFlightDetails有說明）
            foreach (var group in _routeLst.GroupBy(item => new { item.wTypeRid, item.wType })) {
                var _wLine = 1;
                _routeLst.Where(item => item.wTypeRid == group.Key.wTypeRid && item.wType == group.Key.wType).OrderBy(item => item.wLine).Foreach(item => item.wLine = _wLine++);
            }

            return _routeLst.ToArray();
        }

        private void SetDefualtValue(ActionBookingAirTicketRt rt) {
            if (new[] { "P", "CL", "UQ", "RF" }.Contains(rt.pBookingAirTicketResult.wBookingStatus ?? "P")) {
                rt.pBookingResult.wReqDepartment = rt.pBookingResult.wReqDepartment ?? "0";
                rt.pBookingAirTicketResult.wPaymentMethod = rt.pBookingAirTicketResult.wPaymentMethod ?? "DA";
                rt.pBookingAirTicketResult.wFlightType = rt.pBookingAirTicketResult.wFlightType ?? "ONEWAY";

                rt.pBookingAirTicketResult.wChangeTicket = rt.pBookingAirTicketResult.wChangeTicket ?? "H";
                rt.pBookingAirTicketResult.wIsRefund = rt.pBookingAirTicketResult.wIsRefund == ' ' ? 'N' : rt.pBookingAirTicketResult.wIsRefund;
            }
        }

        private async Task ReloadBookingData(long pBookingRid) {
            if (pBookingRid > 0) {
                TicketCollectionResult.wBookingRid = pBookingRid;
                UcDebitDateVM.Status = BookingAirTicketResult.wBookingStatus;
                BookingStatus = BookingAirTicketResult.wBookingStatus;
                BookingRefNo = BookingResult.wRefNo;
                PaymentMethod = BookingAirTicketResult.wPaymentMethod;

                await UpdateBookingData();

                TaskSheetLstRt.pRelatedType = "eBooking";
                TaskSheetLstRt.pRelatedRid = pBookingRid;

                //related Booking
                GetDocumentByRefTableRt.pRefTable = "eBooking";
                GetDocumentByRefTableRt.pRefRID = pBookingRid;

                // Booking Related Expenses Transaction
                UcBookingRelatedExpTranVM.BookingRid = pBookingRid;
                UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                UcBookingRelatedExpTranVM.Status = 'A';
                UcBookingRelatedExpTranVM.LoadData();

                UcCashTransferVM.BookingRid = pBookingRid;
                await UcCashTransferVM.LoadData();

                UcRouteVM.AirRouteLst.Foreach(x => {
                    x.wType = BookingType.AIRTICKET.ToString();
                    x.wTypeRid = BookingAirTicketResult.RowID;
                });

                __oldTicketCollectionResult = (GetTicketCollectionByBookingRidResult)RollsMary.Share.Utils.CloneObject(TicketCollectionResult);

                if (string.Compare(BookingAirTicketResult.wBookingStatus, "RF", true) == 0)
                    UcDebitDateVM.IsEnableCancelDebitDate = false;

                ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);

                if (ParamIn.bActionType == ActionType.INSERT) {
                    ParamIn.bActionType = ActionType.UPDATE;
                    __originalBookingStatus = BookingAirTicketResult.wBookingStatus;
                }

                KeepOldBookingAirTicketValues();
            }
        }
        #endregion

        #region DELETE
        private async Task<bool> DeleteBookingResult() {
            bool hasError = true;

            try {
                // 檢查是否輸入經手人
                long _wUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
                if (_wUpdBy <= 0)
                    throw new ArgumentException(Lang.global_msgMissActionCode);

                this.IsBusy = true;

                var result = __oldBookingAirTicketResult;

                var _rt = new ActionBookingAirTicketRt() {
                    bActionType = 'D',
                    bNonceToken = __nonceGuid,
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };
                _rt.pBookingResult = SetBookingResult(result, _wUpdBy);
                _rt.pBookingAirTicketResult = SetBookingAirTicketResult(result, _wUpdBy);
                _rt.pAirTicketRouteLst = await SetAirTicketRoute(result, _wUpdBy);

                var _rp = await Task.Factory.StartNew(() => __repository.ActionBookingAirTicket(_rt, ActionType.DELETE));
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Air Ticket Delete", _rp.msg));
                } else {
                    hasError = false;
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Air Ticket Delete", ex.Message));
            } finally {
                this.IsBusy = false;
            }

            return hasError;
        }

        private SetBookingResult SetBookingResult(GetBookingAirTicketByBookingRidResult result, long pUpdBy) {
            return result == null ? null : new SetBookingResult() {
                RowID = result.wBookingRid,
                wUpdBy = pUpdBy,
                wCancelBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetBookingAirTicketResult SetBookingAirTicketResult(GetBookingAirTicketByBookingRidResult result, long pUpdBy) {
            return result == null ? null : new GetBookingAirTicketResult() {
                RowID = result.RowID,
                wBookingRid = result.wBookingRid,
                wBookingStatus = string.Compare(result.wBookingStatus, "C", true) == 0 ? "RF" : "CL",
                wOldBookingStatus = result.wBookingStatus, // 此值不能為空
                wIsRefund = result.wIsRefund,
                wExpiryDt = result.wExpiryDt,
                wFlightType = result.wFlightType,
                wStatus = 'T',
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
            };
        }

        private async Task<GetAirTicketRouteLstResult[]> SetAirTicketRoute(GetBookingAirTicketByBookingRidResult result, long pUpdBy) {
            var _rt = new GetAirTicketRouteLstRt() {
                pType = "AIRTICKET",
                pBookingRid = result.wBookingRid,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = await Task.Factory.StartNew(() => this.LoadAirTicketRouteData(result?.wBookingRid ?? 0));
            return _rp?.wLst;
        }
        #endregion

        #region SMS
        private async Task SendSMS(long pBookingRid) {
            if (pBookingRid > 0) {
                // Send SMS for Change Order
                await this.SendSMSForChangedOrder(pBookingRid);
                // Send SMS for Refund
                await this.SendSMSForRefund(pBookingRid);
                // Send SMS for Wait
                await this.SendSMSForWaiting(pBookingRid);

                // Send SMS 大單
                if (ParamIn.bActionType != ActionType.INSERT && !(this.__passengerChangedTicketActionLst?.Count > 0)) {
                    if (__originalBookingStatus != BookingAirTicketResult.wBookingStatus && BookingAirTicketResult.wBookingStatus != "P") {
                        string _smsTemplateType = "";
                        if ((__originalBookingStatus != BookingAirTicketResult.wBookingStatus && BookingAirTicketResult.wBookingStatus == "C") ||
                             (__originalNoOfPassenger == 0 && BookingAirTicketResult.wBookingStatus == "C")) {
                            _smsTemplateType = SMSTemplateType.SMS_CRM_AIRTICKETBOOKING;
                        } else if (__originalBookingStatus != BookingAirTicketResult.wBookingStatus && BookingAirTicketResult.wBookingStatus == "RF") {
                            _smsTemplateType = SMSTemplateType.SMS_CRM_AIRTICKETBOOKING_CANCEL;
                        }

                        try {
                            if (BookingAirTicketResult.wBookingStatus == "C" || BookingAirTicketResult.wBookingStatus == "RF")
                                CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                                    bPageActionType = _smsTemplateType,
                                    bRowID = pBookingRid,
                                    bRefNo = "SMS_CRM_AIRTICKETBOOKING",
                                    bGuid = __chargeGuid
                                }, true);

                            __chargeGuid = "";
                            __originalBookingStatus = BookingAirTicketResult.wBookingStatus;
                        } catch (Exception ex) {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), ex.Message));
                        }
                    }
                }
            }
        }

        private async Task SendSMSForChangedOrder(long pBookingRid) {
            if (__isPassengerChangeOrder) {
                // 是否收取手續費
                if (MessageBox.Show(Lang.Msg_AddAdditionExpConfForChangeOrder, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK))
                    await AddPassengerActionAdditionalExpenses(10000000010061);

                __isPassengerChangeOrder = false;
                EditedPassInfoLst = null;//不清空 会出现这种情况 有两个客户 一个可以做退款 大单save 后，没退出大单继续做另一个客户改票动作 在大单save，会弹出退款消费 
            }

            if (this.__passengerChangedTicketActionLst.Any(x => x.wChangeActionType == "CO")) {
                try {
                    CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                        bPageActionType = SMSTemplateType.SMS_CRM_AIRTICKETCLIENT,
                        bType = Transform.ToXML(this.__passengerChangedTicketActionLst.Where(x => x.wChangeActionType == "CO").ToList()).InnerXml,
                        bRowID = pBookingRid,
                        bRefNo = "SMS_CRM_AIRTICKETCLIENT",
                        bGuid = __nonceGuid,
                        bData = __chargeGuid
                    }, true);

                    // remove
                    __chargeGuid = "";
                    this.__passengerChangedTicketActionLst.RemoveAll(x => x.wChangeActionType == "CO");
                    __originalBookingStatus = BookingAirTicketResult.wBookingStatus;
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), ex.Message));
                }
            }
        }

        private async Task SendSMSForRefund(long pBookingRid) {
            if (__isPassengerRefund) {
                // 是否收取手續費
                if (MessageBox.Show(Lang.Msg_AddAdditionExpConfForRefund, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK))
                    await AddPassengerActionAdditionalExpenses(10000000010062);

                __isPassengerRefund = false;
                EditedPassInfoLst = null;
            }

            if (this.__passengerChangedTicketActionLst.Any(x => x.wChangeActionType == "RF")) {
                try {
                    CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                        bPageActionType = SMSTemplateType.SMS_CRM_AIRTICKETCLIENT_REFUND,
                        bType = Transform.ToXML(this.__passengerChangedTicketActionLst.Where(x => x.wChangeActionType == "RF").ToList()).InnerXml,
                        bRowID = pBookingRid,
                        bRefNo = "SMS_CRM_AIRTICKETCLIENT",
                        bGuid = __nonceGuid,
                        bData = __chargeGuid
                    }, true);

                    // remove
                    __chargeGuid = "";
                    this.__passengerChangedTicketActionLst.RemoveAll(x => x.wChangeActionType == "RF");
                    __originalBookingStatus = BookingAirTicketResult.wBookingStatus;
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), ex.Message));
                }
            }

        }

        private async Task SendSMSForWaiting(long pBookingRid) {
            if (__isPassengerWaiting) {
                if (MessageBox.Show(Lang.Msg_AddAdditionExpConfForWaiting, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK))
                    await AddPassengerActionAdditionalExpenses(10000000010066);

                __isPassengerWaiting = false;
            }

            if (this.__passengerChangedTicketActionLst.Any(x => x.wChangeActionType == "WT")) {
                try {
                    CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                        bPageActionType = SMSTemplateType.SMS_CRM_AIRTICKETCLIENT_WAIT,
                        bType = Transform.ToXML(this.__passengerChangedTicketActionLst.Where(x => x.wChangeActionType == "WT").ToList()).InnerXml,
                        bRowID = pBookingRid,
                        bRefNo = "SMS_CRM_AIRTICKETCLIENT",
                        bGuid = __nonceGuid,
                        bData = __chargeGuid
                    }, true);

                    // remove
                    __chargeGuid = "";
                    this.__passengerChangedTicketActionLst.RemoveAll(x => x.wChangeActionType == "WT");
                    __originalBookingStatus = BookingAirTicketResult.wBookingStatus;
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), ex.Message));
                }
            }
        }

        #endregion

        #region COPY BOOKING
        private void CopyBooking() {
            var _actionAirTicket = new ActionBookingAirTicketRt();
            _actionAirTicket.pBookingResult = SetBookingResult("P", 0);
            _actionAirTicket.pBookingAirTicketResult = SetBookingAirTicketResult("P", 0);
            _actionAirTicket.pTicketCollectionResult = SetTicketCollectionResult(0, 0);

            base.Run_CloseCommand();
            ModelBase _param = new ModelBase() { bData = _actionAirTicket, bActionType = ActionType.COPY, bFunctionCd = ViewModelCode.BOOKINGAIRTICKETDTL, bRowID = ParamIn.bRowID };
            CreatePopup(typeof(BookingAirTicketDtlView), string.Empty, _param, true, _param.bActionType);
        }
        #endregion

        #region UPDATE Booking
        private async Task UpdateBookingData() {
            if (BookingResult != null) {
                UcStrCounterAndAccountVM.IsEditMode = true;

                // Update允許加載非"Active"的戶口，否則舊數據（戶口已停用），加載后戶口顯示不出來（IncludeTerminate = "Y"）
                // 加載完成后，不可以再修改為已停用的戶口（IncludeTerminate = string.Empty）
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
                    BookingResult.wDepositDebitDt
                   );
                UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = string.Empty;
                UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = string.Empty;

                UcDebitDateVM.Status = BookingAirTicketResult.wBookingStatus;
                UcDebitDateVM.wDebitDate = BookingResult.wDebitDt;
                UcDebitDateVM.wExpenseDateTime = BookingResult.wExpDateTime.TryParse<DateTime>(BookingResult.wExpDt);
                UcDebitDateVM.wCancelDate = BookingResult.wCancelDt;
                UcDebitDateVM.wCancelDebitDate = BookingResult.wCancelDebitDt;
                UcDebitDateVM.wCancelReason = BookingResult.wCancelReasonCd;
                UcDebitDateVM.wOtherReason = BookingResult.wOtherReason;

                //Travel Package
                UcTravelPackageVM.IsUseTravelPackage = BookingResult.wUseTravelPkg == 'Y';
                UcTravelPackageVM.wTravePkgRid = BookingResult.wTravePkgRid.ToString();
                UcTravelPackageVM.wEventCodeRid = BookingResult.wEventCodeRid;
                if (UcTravelPackageVM.EventCodeLst?.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0)
                    UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.FirstOrDefault(x => x.Key == UcTravelPackageVM.wEventCodeRid.ToString());

                KeepOldBookingValues();
            }
        }

        private void UpdateBookingAirTicketData() {
            TotalAmount = BookingAirTicketResult.wTotalAmt;
            TotalCost = BookingAirTicketResult.wTotalCost;

            if (!string.IsNullOrWhiteSpace(BookingAirTicketResult.wRefNo))
                BookingRefNo = BookingAirTicketResult.wRefNo;

            UcDebitDateVM.UcUpdatedbyVM.wUpdByCName = BookingAirTicketResult.wUpdByCName;
            UcDebitDateVM.UcUpdatedbyVM.wUpdDt = BookingAirTicketResult.wUpdDt;
            UcDebitDateVM.UcUpdatedbyVM.wCreateDate = BookingAirTicketResult.wCrtDt;
            UcDebitDateVM.UcUpdatedbyVM.wCreatedByCName = BookingAirTicketResult.wCreatedByCName;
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
                    pBookingResult.wOwnerAuthTelephone
                   );

                UcDebitDateVM.wDebitDate = pBookingResult.wDebitDt;
                UcDebitDateVM.wExpenseDateTime = pBookingResult.wExpDt;
                UcDebitDateVM.wCancelDate = pBookingResult.wCancelDt;
                UcDebitDateVM.wCancelDebitDate = pBookingResult.wCancelDebitDt;
                UcDebitDateVM.wCancelReason = pBookingResult.wCancelReasonCd;
                UcDebitDateVM.wOtherReason = pBookingResult.wOtherReason.IsNull(string.Empty);
            }
        }

        private void UpdateTicketCollectionByCopy(SetTicketCollectionResult pTicketCollectionResult) {
            if (pTicketCollectionResult != null) {
                TicketCollectionResult.wTicCollPoint = pTicketCollectionResult.wTicCollPoint;
                TicketCollectionResult.wCollRemark = TicketCollectionResult.wCollRemark = pTicketCollectionResult.wCollRemark;
                if (!string.IsNullOrWhiteSpace(pTicketCollectionResult.wTicCollPoint) && TicketCollectionPointLst?.Count > 0)
                    SelectedCollPoint = TicketCollectionPointLst.FirstOrDefault(x => x.Key == pTicketCollectionResult.wTicCollPoint);
            }
        }

        private async Task UpdateUcStrCounterAndAccountByCopy(SetBookingResult pBookingResult) {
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
                    pBookingResult.wOwnerAuthTelephone,

                    0);

                BookingResult.wGiftReasonCd = pBookingResult.wGiftReasonCd;
                BookingResult.wReqAgentCodeIn = pBookingResult.wReqAgentCodeIn;
                BookingResult.wProgramCentreRid = pBookingResult.wProgramCentreRid;
            }
        }

        private void UpdateBookingByCopy(GetBookingAirTicketResult pBookingAirTicketResult) {
            if (pBookingAirTicketResult != null) {
                TotalCost = 0;
                TotalAmount = 0;
                BookingAirTicketResult.wExpAmt = 0;
                ExpiryDate = pBookingAirTicketResult.wExpiryDt;
                PaymentMethod = pBookingAirTicketResult.wPaymentMethod;
                BookingFlightType = pBookingAirTicketResult.wFlightType;
                SelectedIsRefund = pBookingAirTicketResult.wIsRefund == 'Y' ? "YES" : "NO";
                BookingAirTicketResult.wReceiptNo = pBookingAirTicketResult.wReceiptNo;
                BookingAirTicketResult.wOrderNo = pBookingAirTicketResult.wOrderNo;
                BookingAirTicketResult.wChangeTicket = pBookingAirTicketResult.wChangeTicket;
                BookingAirTicketResult.wRemark = pBookingAirTicketResult.wRemark;
                BookingAirTicketResult.wPaymentMethod = pBookingAirTicketResult.wPaymentMethod;

                if (TravelAgencyLst?.Count > 0 && pBookingAirTicketResult.wTravelAgencyRid > 0)
                    SelectedSupplier = TravelAgencyLst.FirstOrDefault(x => x.Key == pBookingAirTicketResult.wTravelAgencyRid.ToString());
            }
        }

        private async Task UpdateAirTicketRouteByCopy(long pBookingRid, string pFlightType) {
            UcRouteVM.IsVisibileAddFlightBtn = pFlightType == Share.Global.Constants.BookingFlightType.MULTI.ToString();

            var _rt = new GetAirTicketRouteLstRt() {
                pBookingRid = pBookingRid,
                pStatus = 'A',
                pType = BookingType.AIRTICKET.ToString(),
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = await Task.Factory.StartNew(() => pBookingRid <= 0 ? null : __repository.GetAirTicketRouteLst(_rt));
            if (_rp?.wLst?.Length > 0) {
                InitRouteLstByCopy(_rp.wLst.OrderBy(x => x.wLine).Where(x => x.wType == BookingType.AIRTICKET.ToString()));
            } else {
                InitFirstRoute();
            }
        }

        private void InitRouteLstByCopy(IEnumerable<GetAirTicketRouteLstResult> routeLst) {
            var _lst = new ObservableCollection<UcAirTicketRouteModel>();
            if (routeLst?.Any() == true) {
                foreach (var item in routeLst) {
                    var _route = new UcAirTicketRouteModel {
                        wLine = item.wLine,
                        wTypeRid = item.wTypeRid,
                        wIsReturn = item.wIsReturn,
                        SelectedArrivalAirport = __airportOptionsLst.FirstOrDefault(x => x.Key == item.wArrivalAirportRid.ToString()),
                        SelectedDepartureAirport = __airportOptionsLst.FirstOrDefault(x => x.Key == item.wDepartureAirportRid.ToString()),
                        wType = item.wType,
                        wTakeOffDt = item.wTakeOffDt,
                        wArrivalDt = item.wArrivalDt,
                        SelectedAirline = __airLineLst.FirstOrDefault(x => x.Key == item.wAirline),
                        wArrivalTerminal = item.wArrivalTerminal,
                        wClassCd = item.wClassCd,
                        wDepartFlightNo = item.wDepartFlightNo,
                        wDepartureTerminal = item.wDepartureTerminal,
                        wFlightType = item.wFlightType,
                        IsEnableReturnBtn = item.wLine > 1,
                        wIsWaiting = 'N'
                    };

                    _lst.Add(_route);
                }
            }

            UcRouteVM.AirRouteLst = _lst;
        }
        #endregion

        #region PRIVATE FUNCTIONS
        private void EnableAirTicketFieldsForTravelPkg() {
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
            BookingAirTicketResult.wCurrCode = LoginInfo.wCurrCode;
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
                    BookingAirTicketResult.wExpAmt = TotalAmount;
                    break;
                case "GC": //Gifts from company
                    BookingAirTicketResult.wExpAmt = TotalAmount;
                    break;
                default:
                    BookingAirTicketResult.wExpAmt = 0;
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

        private void CalculateTotalAmount() {
            //只包含状态：处理中（P）、完成（C）、取消（CL）、退款（RF）、改票(CO)、待飛(WT)，不包含删除（DL）
            var passengerLst = PassengerLst.Where(x => x.wStatus == "A" && new string[] { "C", "CL", "CO", "P", "RF", "WT" }.Contains(x.wPassengerBookingStatus));
            TotalAmount = passengerLst.Sum(x => x.wAmount.GetValueOrDefault(0));
            TotalCost = passengerLst.Sum(x => x.wCost);
            BookingAirTicketResult.wQuantity = passengerLst.Count();
        }

        private void RefundBooking(bool isPassengerRefund) {
            BookingAirTicketResult.wBookingStatus = "RF";
            UcDebitDateVM.Status = BookingAirTicketResult.wBookingStatus;
            BookingResult.wCancelDt = DateTime.Now.Date;
            BookingResult.wCancelDebitDt = DateTime.Now.Date;
            UcDebitDateVM.wCancelDate = BookingResult.wCancelDt;
            UcDebitDateVM.wCancelDebitDate = BookingResult.wCancelDebitDt;
            BookingResult.wCancelReasonCd = UcDebitDateVM.wCancelReason;
            BookingResult.wOtherReason = UcDebitDateVM.wOtherReason ?? string.Empty;
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            UcDebitDateVM.IsCancelVisible = true;
            UcDebitDateVM.IsCancelDebitVisible = true;

            __isPassengerRefund = isPassengerRefund;

            this.UpdatePassengerStatus(BookingAirTicketResult.wBookingStatus);
        }

        private void LockUnLockFields(string pBookingStatus) {
            /* ----- Grid Visibility Common Code Started ----- */
            UpdateGridVisibilityHandler(pBookingStatus);
            UcAdditionalExpensesLstVM.IsVisibleAddAdditionalExpBtn = AdditionalExpGridStatusHandler.AddVisibility;
            UcAdditionalExpensesLstVM.IsVisibleDeleteAdditionalExpBtn = AdditionalExpGridStatusHandler.DeleteVisibility;
            UcAdditionalExpensesLstVM.IsVisibleEditAdditionalExpBtn = AdditionalExpGridStatusHandler.EditVisibility;
            /* ----- Grid Visibility Common Code Ended ----- */

            IsReceiptShow = true;
            UcBookingRelatedExpTranVM.IsVisible = true;

            if (ParamIn.bActionType == ActionType.UPDATE)
                this.SetCopyButtonVisible();

            if (string.IsNullOrEmpty(pBookingStatus)) {
                IsPaymentInProgress = true;
                IsReceiptShow = true;
                IsAdditionalEnable = true;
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
                IsPaymentInProgress = true;
                IsAdditionalEnable = true;
                IsPaymentMethod_DC = (this.SelectedProgram?.Key).TryParse<long>() <= 0;
                IsProgramIDEnabled = true;
            } else if (pBookingStatus.ToLower().Equals("c")) { // Completed
                UcDateVM.IsEnable = false;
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
                IsPaymentInProgress = false;
                IsPaymentMethod_DC = false;
                UcDateVM.IsEnable = false;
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
                // UcExpireDateVM.wIsEnabled = false;
                UcTravelPackageVM.IsEnable = true;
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
                IsPaymentInProgress = false;
                IsPaymentMethod_DC = false;
                UcDateVM.IsEnable = false;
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
                //UcExpireDateVM.wIsEnabled = false;
                // Booking Date fields
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;
                //Debit Date Control
                UcDebitDateVM.IsCancelVisible = false;
                IsAdditionalEnable = true;
                IsProgramIDEnabled = false;
            } else if (pBookingStatus.ToLower().Equals("dl")) { //delete
                IsCounterViewEnable = false;
                IsBookingEnable = false;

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

                // Booking Date fields
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;
                IsAdditionalEnable = true;
                IsPaymentInProgress = false;
                IsPaymentMethod_DC = false;
                IsProgramIDEnabled = false;
            }
        }
        #endregion PRIVATE FUNCTIONS

        #region VALIDATE OR COMPARE
        private void KeepOldBookingValues() {
            UcStrCounterAndAccountVM.SetOldObject();
            __oldBookingResult = (GetBookingResult)RollsMary.Share.Utils.CloneObject(BookingResult);
            __oldBookingResult.wTravePkgRid = (string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) || !UcTravelPackageVM.IsUseTravelPackage) ? -1 : Convert.ToInt64(UcTravelPackageVM.wTravePkgRid);
        }

        private void KeepOldBookingAirTicketValues() {
            __oldBookingAirTicketResult = (GetBookingAirTicketByBookingRidResult)RollsMary.Share.Utils.CloneObject(BookingAirTicketResult);
            __oldBookingAirTicketResult.wPaymentMethod = PaymentMethod;
            __oldBookingAirTicketResult.wBookingStatus = BookingAirTicketResult.wBookingStatus;
            __oldBookingAirTicketResult.wFlightType = BookingFlightType;
            __oldBookingAirTicketResult.wTotalAmt = TotalAmount;
            __oldBookingAirTicketResult.wTotalCost = TotalCost;
        }

        private bool IsPassengerChangingOrder(string pBookingStatus) {
            bool _isChangingOrder = PassengerLst.Any(item => string.Compare(item.wPassengerBookingStatus, "CO", true) == 0);
            if (_isChangingOrder)
                ShowMessage(DialogType.Information, Lang.msgPassChangeOrderValidation);

            return _isChangingOrder;
        }

        private bool ValidateBooking() {
            if (!IsAutoCompleteTextBoxValid()) return false;

            if (!IsBookingValid()) {
                return false;
            }

            if (!new[] { "P", "CL", "UQ", "RF", "DL" }.Contains(BookingAirTicketResult?.wBookingStatus ?? "P")) {
                if (!IsAirBookingValid())
                    return false;
                else if (!IsAirRoutesValid())
                    return false;
            }

            // 當機票預訂類型不為空，航線必須 > 0
            if (!string.IsNullOrWhiteSpace(BookingFlightType) && !(UcRouteVM.AirRouteLst?.Count > 0)) {
                ShowMessage(DialogType.Caution, Lang.msgRouteError);
                return false;
            }

            //所有客户都已经取消或退款
            //没有客户资料，set false
            bool isAllPassengerRefundOrCancel = this.PassengerLst.All(item => (item.wPassengerBookingStatus == "RF" || item.wPassengerBookingStatus == "CL") && !string.IsNullOrWhiteSpace(item.wCancelReasonCd));
            //如果小单没有全部填写取消/退款原因，大单必填原因
            if (!isAllPassengerRefundOrCancel && !(UcDebitDateVM.ValidateCancelStatus(BookingAirTicketResult.wBookingStatus, Lang.wBookingAirTicket))) {
                return false;
            }

            return true;
        }

        private bool IsBookingValid() {
            bool _isValid = true;
            string _bookingStatus = BookingAirTicketResult?.wBookingStatus?.ToUpper();

            if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDebitStrCounter)) {
                _isValid = false;
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingAirTicket, " " + Lang.wDebitServiceCounter)));
            } else if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wReqStrCounter)) {
                _isValid = false;
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingAirTicket, " " + Lang.wStrCntRequestedForBooking)));
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM.wAgentCode))) {
                _isValid = false;
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingAirTicket, " " + Lang.wAccountRequest)));
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode))) {
                _isValid = false;
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingAirTicket, " " + Lang.wDebitAccount)));
            } else if (!string.IsNullOrWhiteSpace(_bookingStatus) && !new[] { "P", "RF", "UQ", "CL" }.Contains(_bookingStatus)) {
                //确认消费时要check確認戶主/授權人
                if (_bookingStatus == "C" && UcStrCounterAndAccountVM.UcAgentVM.AgentData?.wType == "AGENT" && string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.cmbOwnerText)) {
                    _isValid = false;
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingAirTicket, " " + Lang.wAccOwnerAuthorizer)));
                } else if ((PaymentMethod == "GC" || PaymentMethod == "GC0") && UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                    _isValid = false;
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingAirTicket, " " + Lang.wStaffReqForBooking)));
                } else if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDepartmentRequested)) {
                    _isValid = false;
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingAirTicket, " " + Lang.wDepReqForBooking)));
                } else if (UcDebitDateVM.wExpenseDateTime == null) {
                    _isValid = false;
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingAirTicket, " " + Lang.txtExpenseDateTime)));
                } else if (UcDebitDateVM.wDebitDate == null) {
                    _isValid = false;
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingAirTicket, " " + Lang.txtDebitDate)));
                } else if (TicketCollectionResult.wIsCollected == "true" && string.IsNullOrWhiteSpace(TicketCollectionResult.wTicCollPoint)) {
                    _isValid = false;
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketCollection, " " + Lang.wTicketCollectionPoint)));
                } else if (TicketCollectionResult.wIsCollected == "true" && string.IsNullOrWhiteSpace(TicketCollectionResult.wCollRemark)) {
                    _isValid = false;
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketCollection, " " + Lang.wRemarks)));
                } else if (UcTravelPackageVM.IsUseTravelPackage && UcTravelPackageVM.wTravePkgRid.TryParse<long>() <= 0) {
                    _isValid = false;
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingAirTicket, " " + Lang.wTravelPackage)));
                } else if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wCoordinator))) {
                    _isValid = false;
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingAirTicket, " " + Lang.wCoordinator)));
                } else if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wUser))) {
                    _isValid = false;
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingAirTicket, " " + Lang.wUser)));
                } else if (PaymentMethod == "PR" && BookingResult.wProgramCentreRid <= 0) {
                    _isValid = false;
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingAirTicket, " " + Lang.wProgramID)));
                }
            }

            if (this.PaymentMethod == "PR" && UcStrCounterAndAccountVM.UcAgentVM1.AgentData?.wAgentCode_Old != this.PRDebitAgentCode) {
                _isValid = false;
                ShowMessage(DialogType.Caution, Lang.msgProgramPayDebitAgentError);
            }

            return _isValid;
        }

        private bool IsAirBookingValid() {
            bool _isValid = true;

            if (string.IsNullOrWhiteSpace(BookingFlightType)) {
                _isValid = false;
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingAirTicket, " " + Lang.wFlightType)));
            } else if (string.IsNullOrEmpty(BookingAirTicketResult.wOrderNo)) {
                _isValid = false;
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingAirTicket, " " + Lang.wOrderNoOrConfirmationNo)));
            } else if (BookingAirTicketResult.wIsRefund != 'Y' && BookingAirTicketResult.wIsRefund != 'N') {
                _isValid = false;
                ShowMessage(DialogType.Caution, string.Format(Lang.msgIsRefundError));
            } else if (string.IsNullOrWhiteSpace(PaymentMethod)) {
                _isValid = false;
                ShowMessage(DialogType.Caution, string.Format(Lang.msgPaymentMethodError));
            } else if (string.IsNullOrWhiteSpace(BookingAirTicketResult.wChangeTicket)) {
                _isValid = false;
                ShowMessage(DialogType.Caution, string.Format(Lang.msgTicketChangePolicyError));
            }

            return _isValid;
        }

        private bool IsAirRoutesValid() {
            bool _isValid = true;
            if (UcRouteVM.AirRouteLst?.Count > 0) {
                foreach (var item in UcRouteVM.AirRouteLst) {
                    if (item.wDepartureAirportRid < 1) {
                        _isValid = false;
                        ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingAirTicket, " " + Lang.wDepartureAirport)));
                    } else if (item.wArrivalAirportRid < 1) {
                        _isValid = false;
                        ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingAirTicket, " " + Lang.wArrivalAirport)));
                    } else if (item.wDepartureAirportRid == item.wArrivalAirportRid) {
                        _isValid = false;
                        ShowMessage(DialogType.Caution, string.Format(Lang.global_msgFieldACannotMatchFieldB, string.Concat(Lang.wBookingAirTicket, Lang.wArrivalAirport), string.Concat(Lang.wDepartureAirport)));
                    }

                    if (!_isValid)
                        break;
                }
            }

            return _isValid;
        }

        private bool IsAutoCompleteTextBoxValid() {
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
            //活動代碼
            if (UcTravelPackageVM.SelectedEventCode == null && !string.IsNullOrEmpty(UcTravelPackageVM.EventCodeText)) {
                if (UcTravelPackageVM.EventCodeLst?.Count > 0) {
                    if (UcTravelPackageVM.EventCodeLst.Where(obj => obj.Title.ToString() == UcTravelPackageVM.EventCodeText.ToString()).FirstOrDefault() == null) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.msgEventCodeError));
                        return false;
                    }
                }
            }
            //航程
            if (UcRouteVM != null && UcRouteVM.AirRouteLst != null && UcRouteVM.AirRouteLst.Count > 0) {
                for (int i = 0; i < UcRouteVM.AirRouteLst.Count; i++) {
                    //出發機場
                    if (UcRouteVM.AirRouteLst[i].SelectedDepartureAirport == null) {
                        if (!string.IsNullOrWhiteSpace(UcRouteVM.AirRouteLst[i].DepartureAirportName) && __airportOptionsLst != null && __airportOptionsLst.Count > 0) {
                            if (__airportOptionsLst.Where(obj => obj.Title == UcRouteVM.AirRouteLst[i].DepartureAirportName).ToList().Count == 0) {
                                UcRouteVM.AirRouteLst[i].DepartureAirportName = string.Empty;
                                ShowMessage(DialogType.Warning, Lang.msgDepartureAirportError);
                                return false;
                            } else {
                                UcRouteVM.AirRouteLst[i].SelectedDepartureAirport = __airportOptionsLst.Where(dl => dl.Title == UcRouteVM.AirRouteLst[i].DepartureAirportName).FirstOrDefault();
                            }
                        } else if (!string.IsNullOrWhiteSpace(UcRouteVM.AirRouteLst[i].DepartureAirportName) && (__airportOptionsLst == null || __airportOptionsLst.Count == 0)) {
                            UcRouteVM.AirRouteLst[i].DepartureAirportName = string.Empty;
                            ShowMessage(DialogType.Warning, Lang.msgDepartureAirportError);
                            return false;
                        }
                    }
                    //抵達機場
                    if (UcRouteVM.AirRouteLst[i].SelectedArrivalAirport == null) {
                        if (!string.IsNullOrWhiteSpace(UcRouteVM.AirRouteLst[i].ArrivalAirportName) && __airportOptionsLst != null && __airportOptionsLst.Count > 0) {
                            if (__airportOptionsLst.Where(obj => obj.Title == UcRouteVM.AirRouteLst[i].ArrivalAirportName).ToList().Count == 0) {
                                UcRouteVM.AirRouteLst[i].ArrivalAirportName = string.Empty;
                                ShowMessage(DialogType.Warning, Lang.msgArrivalAirportError);
                                return false;
                            } else {
                                UcRouteVM.AirRouteLst[i].SelectedArrivalAirport = __airportOptionsLst.Where(dl => dl.Title == UcRouteVM.AirRouteLst[i].ArrivalAirportName).FirstOrDefault();
                            }
                        } else if (!string.IsNullOrWhiteSpace(UcRouteVM.AirRouteLst[i].ArrivalAirportName) && (__airportOptionsLst == null || __airportOptionsLst.Count == 0)) {
                            UcRouteVM.AirRouteLst[i].ArrivalAirportName = string.Empty;
                            ShowMessage(DialogType.Warning, Lang.msgArrivalAirportError);
                            return false;
                        }
                    }
                    //航機
                    if (UcRouteVM.AirRouteLst[i].SelectedAirline == null) {
                        if (!string.IsNullOrWhiteSpace(UcRouteVM.AirRouteLst[i].AirlineName) && __airLineLst != null && __airLineLst.Count > 0) {
                            if (__airLineLst.Where(obj => obj.Title == UcRouteVM.AirRouteLst[i].AirlineName).ToList().Count == 0) {
                                UcRouteVM.AirRouteLst[i].AirlineName = string.Empty;
                                ShowMessage(DialogType.Warning, Lang.msgAirlineError);
                                return false;
                            } else {
                                UcRouteVM.AirRouteLst[i].SelectedAirline = __airLineLst.Where(dl => dl.Title == UcRouteVM.AirRouteLst[i].AirlineName).FirstOrDefault();
                            }
                        } else if (!string.IsNullOrWhiteSpace(UcRouteVM.AirRouteLst[i].AirlineName) && (__airLineLst == null || __airLineLst.Count == 0)) {
                            UcRouteVM.AirRouteLst[i].AirlineName = string.Empty;
                            ShowMessage(DialogType.Warning, Lang.msgAirlineError);
                            return false;
                        }
                    }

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
            //取票地點
            if (SelectedCollPoint == null) {
                if (!string.IsNullOrWhiteSpace(CollPointName) && TicketCollectionPointLst != null && TicketCollectionPointLst.Count > 0) {
                    if (TicketCollectionPointLst.Count(obj => obj.Title == CollPointName) == 0) {
                        CollPointName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgCollectionPointError);
                        return false;
                    } else {
                        SelectedCollPoint = TicketCollectionPointLst.FirstOrDefault(dl => dl.Title == CollPointName);
                    }
                } else if (!string.IsNullOrWhiteSpace(CollPointName) && (TicketCollectionPointLst == null || TicketCollectionPointLst.Count == 0)) {
                    CollPointName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgCollectionPointError);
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

        private bool IsAirRoutesChanged() {
            bool _isChanged = false;

            if (UcRouteVM.AirRouteLst == null && __oldAirRouteLst == null) {
                _isChanged = false;
            } else if (UcRouteVM.AirRouteLst?.Count == 0 && __oldAirRouteLst?.Count == 0) {
                _isChanged = false;
            } else if (UcRouteVM.AirRouteLst == null && __oldAirRouteLst?.Count > 0) {
                _isChanged = true;
            } else if (__oldAirRouteLst == null && UcRouteVM.AirRouteLst?.Count > 0) {
                _isChanged = true;
            } else if (UcRouteVM.AirRouteLst.Count != __oldAirRouteLst.Count) {
                _isChanged = true;
            } else {
                for (int i = 0; i < __oldAirRouteLst.Count; i++) {
                    if (__oldAirRouteLst[i].SelectedAirline != UcRouteVM.AirRouteLst[i].SelectedAirline ||
                        __oldAirRouteLst[i].SelectedArrivalAirport != UcRouteVM.AirRouteLst[i].SelectedArrivalAirport ||
                        __oldAirRouteLst[i].SelectedDepartureAirport != UcRouteVM.AirRouteLst[i].SelectedDepartureAirport ||
                        __oldAirRouteLst[i].wAirline != UcRouteVM.AirRouteLst[i].wAirline ||
                        __oldAirRouteLst[i].wArrivalAirportRid != UcRouteVM.AirRouteLst[i].wArrivalAirportRid ||
                        __oldAirRouteLst[i].wArrivalDt != UcRouteVM.AirRouteLst[i].wArrivalDt ||
                        __oldAirRouteLst[i].wArrivalTerminal != UcRouteVM.AirRouteLst[i].wArrivalTerminal ||
                        __oldAirRouteLst[i].wClassCd != UcRouteVM.AirRouteLst[i].wClassCd ||
                        __oldAirRouteLst[i].wDepartFlightNo != UcRouteVM.AirRouteLst[i].wDepartFlightNo ||
                        __oldAirRouteLst[i].wDepartureAirportRid != UcRouteVM.AirRouteLst[i].wDepartureAirportRid ||
                        __oldAirRouteLst[i].wDepartureTerminal != UcRouteVM.AirRouteLst[i].wDepartureTerminal ||
                        __oldAirRouteLst[i].wFlightType != UcRouteVM.AirRouteLst[i].wFlightType ||
                        __oldAirRouteLst[i].wIsReturn != UcRouteVM.AirRouteLst[i].wIsReturn ||
                        __oldAirRouteLst[i].wLine != UcRouteVM.AirRouteLst[i].wLine ||
                        __oldAirRouteLst[i].wPNRNo != UcRouteVM.AirRouteLst[i].wPNRNo ||
                        __oldAirRouteLst[i].wTakeOffDt != UcRouteVM.AirRouteLst[i].wTakeOffDt ||
                        __oldAirRouteLst[i].wType != UcRouteVM.AirRouteLst[i].wType)

                        _isChanged = true;

                    if (_isChanged)
                        break;
                }

            }

            return _isChanged;
        }

        private bool IsTicketCollectionChanged() {
            bool _isChanged = false;

            if (__oldTicketCollectionResult == null && TicketCollectionResult == null)
                _isChanged = false;
            else if (__oldTicketCollectionResult == null && TicketCollectionResult != null)
                _isChanged = true;
            else if (__oldTicketCollectionResult != null && TicketCollectionResult == null)
                _isChanged = true;
            else if (__oldTicketCollectionResult.wCollRemark != TicketCollectionResult.wCollRemark)
                _isChanged = true;
            else if (__oldTicketCollectionResult.wIsCollected != TicketCollectionResult.wIsCollected)
                _isChanged = true;
            else if (__oldTicketCollectionResult.wTicCollPoint != TicketCollectionResult.wTicCollPoint)
                _isChanged = true;

            return _isChanged;
        }

        private bool IsVoucherChanged() {
            bool _isChanged = false;

            if (VoucherLst == null && __oldVoucherLst == null) {
                _isChanged = false;
            } else if (VoucherLst == null && __oldVoucherLst != null) {
                _isChanged = true;
            } else if (VoucherLst != null && __oldVoucherLst == null) {
                _isChanged = true;
            } else if (VoucherLst.Count != __oldVoucherLst.Count) {
                _isChanged = true;
            } else if (VoucherLst.Any(item => item.RowID <= 0)) {
                _isChanged = true;
            }

            return _isChanged;
        }

        #endregion
    }
}