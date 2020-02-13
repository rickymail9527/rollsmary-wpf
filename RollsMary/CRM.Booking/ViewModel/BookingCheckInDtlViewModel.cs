using CRM.Booking.BookingReceipt;
using CRM.Booking.BookingService;
using CRM.Booking.Helper;
using CRM.Booking.Model;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Booking.View.UserControls;
using CRM.Booking.ViewModel.UserControls;
using CRM.Share.Model;
using CRM.Share.ShareService;
using CRM.Share.View;
using CRM.Share.View.Popup;
using CRM.Share.ViewModel.UserControls;
using GalaSoft.MvvmLight.Command;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper;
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
    public class BookingCheckInDtlViewModel : BookingBase {
        #region CLEANUP
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucTravelPackageVM != null) {
                __ucTravelPackageVM.Cleanup();
            }

            if (__ucAdditionalExpensesLstVM != null) {
                __ucAdditionalExpensesLstVM.Cleanup();
            }

            if (__ucStrCounterAndAccountVM != null) {
                __ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged -= UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                __ucStrCounterAndAccountVM.Cleanup();
            }

            if (__ucDebitDateVM != null) {
                __ucDebitDateVM.Cleanup();
            }

            if (__ucTaskSheetLstVM != null) {
                __ucTaskSheetLstVM.Cleanup();
                __ucTaskSheetLstVM = null;
            }

            if (__ucBookingRelatedExpTranLstVM != null)
                __ucBookingRelatedExpTranLstVM = null;

            if (__ucDocumentLstVM != null)
                __ucDocumentLstVM = null;

            if (__ucBookingRelatedExpTranLstVM != null) {
                __ucBookingRelatedExpTranLstVM.Cleanup();
                __ucBookingRelatedExpTranLstVM = null;
            }

            if (__ucCashTransferVM != null) {
                __ucCashTransferVM.Cleanup();
                __ucCashTransferVM = null;
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BookingCheckInDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private string __oldBookingStatus = "P"; // 订单Get到数据后，Save后的状态，Save时此值需要回传，除了LoadBookingVisaDataCallback，其他地方禁止设置此值 

        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __originalBookingStatus = string.Empty;

        private IBookingRepository __repository;

        private GetBookingResult __oldBookingResult;
        private GetBookingCheckInServiceByBookingRidResult __oldBookingCheckInServiceResult;
        private GetTicketCollectionByBookingRidResult __oldTicketCollectionResult;

        private List<SetPassengerTravelDocResult> __setPassengerTravelDocLst;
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

        private GetBookingCheckInServiceByBookingRidResult __bookingCheckInServiceResult;
        public GetBookingCheckInServiceByBookingRidResult BookingCheckInServiceResult {
            get { return __bookingCheckInServiceResult ?? (__bookingCheckInServiceResult = new GetBookingCheckInServiceByBookingRidResult()); }
            set { Set(() => BookingCheckInServiceResult, ref __bookingCheckInServiceResult, value); }
        }

        private GetTicketCollectionByBookingRidResult __ticketCollectionResult;
        public GetTicketCollectionByBookingRidResult TicketCollectionResult {
            get { return __ticketCollectionResult ?? (__ticketCollectionResult = new GetTicketCollectionByBookingRidResult()); }
            set { Set(() => TicketCollectionResult, ref __ticketCollectionResult, value); }
        }

        private ObservableCollection<GetPassengerByBookingRidResult> __passengerLst;
        public ObservableCollection<GetPassengerByBookingRidResult> PassengerLst {
            get { return __passengerLst ?? (__passengerLst = new ObservableCollection<GetPassengerByBookingRidResult>()); }
            set { Set(() => PassengerLst, ref __passengerLst, value); }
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

        private ObservableCollection<Option> __paymentMethodLst;
        public ObservableCollection<Option> PaymentMethodLst {
            get { return __paymentMethodLst; }
            set { Set(() => PaymentMethodLst, ref __paymentMethodLst, value); }
        }

        private ObservableCollection<Option> __supplierLst;
        public ObservableCollection<Option> SupplierLst {
            get { return __supplierLst; }
            set { Set(() => SupplierLst, ref __supplierLst, value); }
        }

        private ObservableCollection<Option> __airportLst;
        public ObservableCollection<Option> AirportLst {
            get { return __airportLst; }
            set { Set(() => AirportLst, ref __airportLst, value); }
        }

        private ObservableCollection<Option> __ticketCollectionPointLst;
        public ObservableCollection<Option> TicketCollectionPointLst {
            get { return __ticketCollectionPointLst; }
            set { Set(() => TicketCollectionPointLst, ref __ticketCollectionPointLst, value); }
        }

        private ObservableCollection<Option> __programLst;
        public ObservableCollection<Option> ProgramLst {
            get { return __programLst; }
            set { Set(() => ProgramLst, ref __programLst, value); }
        }

        private Option __selectedSupplier;
        public Option SelectedSupplier {
            get { return __selectedSupplier; }
            set {
                Set(() => SelectedSupplier, ref __selectedSupplier, value);
                BookingCheckInServiceResult.wSupplier = long.Parse((value?.Key).IsNull("0"));
            }
        }

        private Option __selectedDepartAirport;
        public Option SelectedDepartAirport {
            get { return __selectedDepartAirport; }
            set {
                Set(() => SelectedDepartAirport, ref __selectedDepartAirport, value);
                DepartAirport = (value?.Key).IsNull(string.Empty);
            }
        }

        private Option __selectedDestination;
        public Option SelectedDestination {
            get { return __selectedDestination; }
            set {
                Set(() => SelectedDestination, ref __selectedDestination, value);
                Destination = (value?.Key).IsNull(string.Empty);
            }
        }

        private Option __selectedCollPoint;
        public Option SelectedCollPoint {
            get { return __selectedCollPoint; }
            set {
                Set(() => SelectedCollPoint, ref __selectedCollPoint, value);
                TicketCollectionResult.wTicCollPoint = (value?.Key).IsNull(string.Empty);
                SelectedCollPointAddress = (value?.wDescr).IsNull(string.Empty);
            }
        }

        private string __supplierName;
        public string SupplierName {
            get { return __supplierName; }
            set { Set(() => SupplierName, ref __supplierName, value); }
        }

        private string __destinationName;
        public string DestinationName {
            get { return __destinationName; }
            set { Set(() => DestinationName, ref __destinationName, value); }
        }

        private string __departAirportName;
        public string DepartAirportName {
            get { return __departAirportName; }
            set { Set(() => DepartAirportName, ref __departAirportName, value); }
        }

        private string __collPointName;
        public string CollPointName {
            get { return __collPointName; }
            set { Set(() => CollPointName, ref __collPointName, value); }
        }

        private string __selectedCollPointAddress;
        public string SelectedCollPointAddress {
            get { return __selectedCollPointAddress; }
            set { Set(() => SelectedCollPointAddress, ref __selectedCollPointAddress, value); }
        }

        private string __departAirport;
        public string DepartAirport {
            get { return __departAirport; }
            set { Set(() => DepartAirport, ref __departAirport, value); }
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

        private string __destination;
        public string Destination {
            get { return __destination; }
            set { Set(() => Destination, ref __destination, value); }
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

        private bool __isClientEnable = true;
        public bool IsClientEnable {
            get { return __isClientEnable; }
            set { Set(() => IsClientEnable, ref __isClientEnable, value); }
        }

        private bool __isEnable = true;
        public bool IsEnable {
            get { return __isEnable; }
            set { Set(() => IsEnable, ref __isEnable, value); }
        }

        private bool __isNotCancelled;
        public bool IsNotCancelled {
            get { return __isNotCancelled; }
            set { Set(() => IsNotCancelled, ref __isNotCancelled, value); }
        }

        private bool __isReceiptShow = true;
        public bool IsReceiptShow {
            get { return __isReceiptShow; }
            set { Set(() => IsReceiptShow, ref __isReceiptShow, value); }
        }

        private bool __isRemarkEnable = true;
        public bool IsRemarkEnable {
            get { return __isRemarkEnable; }
            set { Set(() => IsRemarkEnable, ref __isRemarkEnable, value); }
        }

        private bool __isTicketCollectedEnable = true;
        public bool IsTicketCollectedEnable {
            get { return __isTicketCollectedEnable; }
            set { Set(() => IsTicketCollectedEnable, ref __isTicketCollectedEnable, value); }
        }

        private bool __isTicketCollectionEnabled = true;
        public bool IsTicketCollectionEnabled {
            get { return __isTicketCollectionEnabled; }
            set { Set(() => IsTicketCollectionEnabled, ref __isTicketCollectionEnabled, value); }
        }

        private bool __isCounterViewEnable = true;
        public bool IsCounterViewEnable {
            get { return __isCounterViewEnable; }
            set { Set(() => IsCounterViewEnable, ref __isCounterViewEnable, value); }
        }

        private bool __isPaymentMethod_DC = true;
        public bool IsPaymentMethod_DC {
            get { return __isPaymentMethod_DC; }
            set { Set(() => IsPaymentMethod_DC, ref __isPaymentMethod_DC, value); }
        }

        private decimal? __totalAmount;
        public decimal? TotalAmount {
            get { return __totalAmount; }
            set {
                Set(() => TotalAmount, ref __totalAmount, value);
                SetExpAmt();
            }
        }

        private int __quantity;
        public int Quantity {
            get { return __quantity; }
            set { Set(() => Quantity, ref __quantity, value); }
        }

        private bool __isArrivalTimeToG15nG16Valid = true;
        public bool IsArrivalTimeToG15nG16Valid {
            get { return __isArrivalTimeToG15nG16Valid; }
            set { Set(() => IsArrivalTimeToG15nG16Valid, ref __isArrivalTimeToG15nG16Valid, value); }
        }

        private string __addionalExpInProgressMsg;
        public string AddionalExpInProgressMsg {
            get { return __addionalExpInProgressMsg; }
            set { Set(() => AddionalExpInProgressMsg, ref __addionalExpInProgressMsg, value); }
        }

        private string __flightNo;
        public string FlightNo {
            get { return __flightNo; }
            set { Set(() => FlightNo, ref __flightNo, value); }
        }

        private string __passangerPhoneNo;
        public string PassangerPhoneNo {
            get { return __passangerPhoneNo; }
            set {
                if (string.IsNullOrWhiteSpace(value) || Regex.IsMatch(value, "^[0-9]*$"))
                    Utils.SetTelCountryCode(ref value);

                Set(() => PassangerPhoneNo, ref __passangerPhoneNo, value);
            }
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

        private string __receiptNo = string.Empty;
        public string ReceiptNo {
            get { return __receiptNo; }
            set { Set(() => ReceiptNo, ref __receiptNo, value); }
        }

        private string __relatedOrderNo = string.Empty;
        public string RelatedOrderNo {
            get { return __relatedOrderNo; }
            set {
                if (__relatedOrderNo != value && !this.IsInitState)
                    LoadAirTicketDetails(value);

                Set(() => RelatedOrderNo, ref __relatedOrderNo, value);
            }
        }

        private string __selectedGiftReasonCd = string.Empty;
        public string SelectedGiftReasonCd {
            get { return __selectedGiftReasonCd; }
            set { Set(() => SelectedGiftReasonCd, ref __selectedGiftReasonCd, value); }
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
        private ICommand __addPassengerCommand;
        public ICommand AddPassengerCommand {
            get { return __addPassengerCommand ?? (__addPassengerCommand = new RelayCommand(AddPassenger)); }
        }

        private ICommand __deletePassengerCommand;
        public ICommand DeletePassengerCommand {
            get { return __deletePassengerCommand ?? (__deletePassengerCommand = new RelayCommand<GetPassengerByBookingRidResult>(DeletePassenger)); }
        }

        private ICommand __editPassengerCommand;
        public ICommand EditPassengerCommand {
            get { return __editPassengerCommand ?? (__editPassengerCommand = new RelayCommand<GetPassengerByBookingRidResult>(EditPassenger)); }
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
        public BookingCheckInDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE FUNCTIONS
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.BOOKINGCHECKINDTLVIEW;
            ModuleTitle = "BOOKINGCHECKINDTLVIEW";
            TitleName = Lang.typeBookingCheckInSvcDtl_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);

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

            UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
            UcStrCounterAndAccountVM.IsUpdate = false;
            UcStrCounterAndAccountVM.LoadData(false);
            UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                if (ParamIn.bPageActionType?.ToString() == "CheckInServiceTravelPackage") {
                    var _travelPkg = ParamIn.bData as ActionBookingTravelPkgRt;
                    if (_travelPkg != null) {
                        UcTravelPackageVM.wTravePkgRid = _travelPkg.pBookingTravelPkgResult.RowID.ToString();
                        BookingResult.wTravePkgRid = _travelPkg.pBookingTravelPkgResult.RowID;
                        await UpdateBookingDetailByTravelPkg(_travelPkg);
                    }
                }

                UcStrCounterAndAccountVM.IsUser = true;

                UcDebitDateVM.wDebitDate = DateTime.Now.Date;
                UcDebitDateVM.wExpenseDateTime = DateTime.Now;

                TotalAmount = 1000;
                PaymentMethod = PaymentMethod.IsNull("DA");
                BookingCheckInServiceResult.wCurrCode = "HKD";
                BookingCheckInServiceResult.wDepartDt = DateTime.Now;
                BookingCheckInServiceResult.wArrivalDt = DateTime.Now;
                BookingCheckInServiceResult.wArrivalTimeToG15nG16 = DateTime.Now;

            } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                //如果該條record是昨天createb，按金 = 0 ,訂單 = 處理中，按金日期= 昨天的日期，但今天再開的時候，就要自動update至今天的日期
                if (BookingResult.wDepositAmt == 0 && BookingCheckInServiceResult.wBookingStatus == "P") {
                    BookingResult.wDepositDebitDt = DateTime.Now.Date;
                }

                await UpdateBookingData();
                UpdateBookingCheckInServiceData();

                UcCashTransferVM.BookingRid = BookingCheckInServiceResult.wBookingRid;
                await UcCashTransferVM.LoadData();

                // Booking Related Expenses Transaction
                UcBookingRelatedExpTranVM.BookingRid = BookingCheckInServiceResult.wBookingRid;
                UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                UcBookingRelatedExpTranVM.Status = 'A';
                UcBookingRelatedExpTranVM.LoadData();

                GetDocumentByRefTableRt.pRefRID = BookingCheckInServiceResult.wBookingRid;
                GetDocumentByRefTableRt.pRefTable = "eBooking";

                TaskSheetLstRt.pRelatedRid = BookingResult.RowID;
                TaskSheetLstRt.pRelatedType = "eBooking";

            } else if (ParamIn.bActionType.Equals(ActionType.COPY)) {
                var actionBooking = ParamIn.bData as ActionCheckInServiceRt;

                UpdateBookingDataByCopy(actionBooking.pBookingResult);
                UpdateBookingCheckInServiceByCopy(actionBooking.pBookingCheckInServiceResult);
                UpdateTicketCollectionDataByCopy(actionBooking.pTicketCollectionResult);

                await UpdateBookingData();
                UpdateBookingCheckInServiceData();

                UcStrCounterAndAccountVM.IsEnable = true;
                UcDebitDateVM.IsEnable = true;
                UcDebitDateVM.wDebitDate = DateTime.Now.Date;
                UcDebitDateVM.wExpenseDateTime = DateTime.Now;
                UcDebitDateVM.UcUpdatedbyVM.IsShow = false;

                // Copy時不能有狀態，否則確認消費Button就會看得見（必須要保證保存一次之後才能確認）
                BookingCheckInServiceResult.wBookingStatus = string.Empty;

                ParamIn.bActionType = ActionType.INSERT;
            }

            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete && new[] { "P", "A", "I" }.Contains(BookingCheckInServiceResult.wBookingStatus));

            if (ParamIn != null) {
                this.PageActionType = ParamIn.bActionType;
                UcStrCounterAndAccountVM.PageActionType = this.PageActionType;
            }

            if (PaymentMethod == "DC" && UcCashTransferVM.CashTransferLst_UserControlData?.Count > 0) {
                IsPaymentMethod_DC = false;
            }

            // 使用戶口Program Setting
            if (BookingCheckInServiceResult.wPaymentMethod == "PR") {
                await this.LoadProgramLst(BookingResult.wReqAgentCodeIn);
            }

            if (BookingResult.wProgramCentreRid > 0) {
                SelectedProgram = ProgramLst?.FirstOrDefault(item => item.Key == BookingResult.wProgramCentreRid.ToString());
            }


            if (!string.IsNullOrWhiteSpace(DepartAirport) || !string.IsNullOrWhiteSpace(Destination)) {
                var _airportLst = CRM.Share.Global.OptionLst.AirportLst.GetAirportLst(true);
                SelectedDestination = _airportLst?.FirstOrDefault(item => item.Key == BookingCheckInServiceResult.wDestination);
                SelectedDepartAirport = _airportLst?.FirstOrDefault(item => item.Key == BookingCheckInServiceResult.wDepartAirport);
            }

            if (BookingCheckInServiceResult.wSupplier > 0) {
                var _supplierLst = CRM.Share.Global.OptionLst.TravelAgencyList.GetCheckInTravelAgencyLst(true);
                SelectedSupplier = _supplierLst.FirstOrDefault(item => item.Key == BookingCheckInServiceResult.wSupplier.ToString());
            }

            if (!string.IsNullOrWhiteSpace(TicketCollectionResult.wTicCollPoint)) {
                var _collPointLst = CRM.Share.Global.OptionLst.TicketCollectionPointLst.GetCheckInTicketCollectionPointLst(true);
                SelectedCollPoint = _collPointLst?.FirstOrDefault(item => item.Key == TicketCollectionResult.wTicCollPoint);
            }

            // SMS
            __originalBookingStatus = BookingCheckInServiceResult.wBookingStatus;

            KeepOldBookingResult();

            base.Preload();

            UcStrCounterAndAccountVM.IsInitState = false;
            UcTravelPackageVM.IsInitState = false;
            this.IsDirty = false;
            this.IsBusy = false;

        }

        protected override void PreCheckUpdateActionBar() {
            if (BookingCheckInServiceResult != null) {
                /*------- Status Management Comman Code Started ----*/
                TypeOfBooking = BookingType.CHECKINSERVICE;
                BookingStatus = BookingCheckInServiceResult.wBookingStatus;
                UpdateActionBarStausButtonHandler();
                /*------- Status Management Comman Code Ended ----*/

                LockUnLockFields(BookingCheckInServiceResult.wBookingStatus);

                IsCollected = TicketCollectionResult.wIsCollected == "true";

                if (BookingCheckInServiceResult.wBookingStatus?.ToUpper() == "RF")
                    UcDebitDateVM.IsEnableCancelDebitDate = false;
            }

            base.PreCheckUpdateActionBar();
        }

        public override bool Before_SaveCommand() {
            string _bookingStatus = BookingCheckInServiceResult.wBookingStatus.IsNull("P");
            if (_bookingStatus == "C"
                && BookingResult.wDepositAmt > 0
                && Convert.ToDateTime(UcDebitDateVM.wDebitDate).Date != Convert.ToDateTime(UcStrCounterAndAccountVM.wDepositDebitDate).Date) {
                if (MessageBox.Show(Lang.msg_DifferenceDates_IsSave, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                    return false;
                }
            }

            if (!BeforeSaveBookingResult()) {
                return false;
            }

            return base.Before_SaveCommand();
        }

        public async override void Run_SaveCommand() {
            if (!this.IsBusy) {
                var hasError = await this.SaveBookingResult(base.UpdateUserRid.GetValueOrDefault(0));
                if (!hasError) {
                    this.PreCheckUpdateActionBar();
                    base.Run_SaveCommand();
                }
            }
        }

        public override void Run_CancelCommand() {
            BookingCheckInServiceResult.wBookingStatus = "CL";
            UcDebitDateVM.IsCancelVisible = true;
            UcDebitDateVM.IsCancelDebitVisible = false;
            UcDebitDateVM.Status = BookingCheckInServiceResult.wBookingStatus;
            UcDebitDateVM.wCancelDate = DateTime.Now.Date;
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;

            this.UpdatePassengerStatus(BookingCheckInServiceResult.wBookingStatus);

            Quantity = PassengerLst.Count(item => item.wStatus == "A" && item.wPassengerBookingStatus != "DL");
        }

        public async override void Run_UnqualifiedCommand() {
            //取消按金的日期 不可早於 確認該筆按金時的日期
            if (BookingResult.wDepositAmt > 0 &&
                (Convert.ToDateTime(UcDebitDateVM.wDebitDate).Date < BookingResult.wDepositDebitDt.Date)) {
                ShowMessage(DialogType.Caution, Lang.msgCancelDepositError);
                return;
            }

            if (this.BookingResult.RowID > 0) {
                var _result = new GetUnqualifiedResult {
                    wAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount,
                    wBookingRid = BookingResult.RowID,
                    wBookingType = "eBooking"
                };

                ModelBase _param = new ModelBase() { bData = _result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.BOOKINGCHECKINDTLVIEW };
                CreatePopup(typeof(UnqualifiedDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                if (_param.bRefNo == "UNQUILIFED" && _param.bRowID > 0) {
                    Set_CommandEnable(CommandLst.Ext1Command, false);
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                    Set_CommandEnable(CommandLst.Ext3Command, false);

                    BookingCheckInServiceResult.wUnqualifiedRid = _param.bRowID;
                    BookingCheckInServiceResult.wBookingStatus = "UQ";
                    UcDebitDateVM.Status = BookingCheckInServiceResult.wBookingStatus;
                    UcStrCounterAndAccountVM.wDepositAmt = 0;
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    UcDebitDateVM.IsOtherReasonVisible = false;
                    UcDebitDateVM.IsCancelVisible = false;

                    this.UpdatePassengerStatus(BookingCheckInServiceResult.wBookingStatus);

                    Quantity = PassengerLst.Count(item => item.wStatus == "A" && item.wPassengerBookingStatus != "DL");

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
            string _oldBookingStatus = BookingCheckInServiceResult.wBookingStatus;
            BookingCheckInServiceResult.wBookingStatus = "C";
            if (!ValidateCommonBookingObject() || !ValidateBookingCheckInServiceResult() || !ValidateTicketCollectionObject()) {
                BookingCheckInServiceResult.wBookingStatus = _oldBookingStatus;
            } else {
                //取消按金金額
                UcStrCounterAndAccountVM.wDepositAmt = 0;
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                UcDebitDateVM.IsOtherReasonVisible = false;
                UcDebitDateVM.IsCancelVisible = false;

                this.UpdatePassengerStatus(BookingCheckInServiceResult.wBookingStatus);

                Quantity = PassengerLst.Count(item => item.wStatus == "A" && item.wPassengerBookingStatus != "DL");
            }
        }

        public override void Run_RefundCommand() {
            BookingCheckInServiceResult.wBookingStatus = "RF";
            UcDebitDateVM.Status = BookingCheckInServiceResult.wBookingStatus;
            UcDebitDateVM.IsEnable = true;
            UcDebitDateVM.IsCancelVisible = true;
            UcDebitDateVM.IsCancelDebitVisible = true;
            UcDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
            UcDebitDateVM.wCancelDate = DateTime.Now.Date;
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;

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

            UpdatePassengerStatus(BookingCheckInServiceResult.wBookingStatus);

            Quantity = PassengerLst.Count(item => item.wStatus == "A" && item.wPassengerBookingStatus != "DL");
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                if (__oldBookingCheckInServiceResult != null) {
                    if (__oldBookingCheckInServiceResult.wOrderNo != BookingCheckInServiceResult.wOrderNo ||
                        __oldBookingCheckInServiceResult.wNoOfBaggage != BookingCheckInServiceResult.wNoOfBaggage ||
                        __oldBookingCheckInServiceResult.wVIPRoomPrice != BookingCheckInServiceResult.wVIPRoomPrice ||
                        __oldBookingCheckInServiceResult.wVIPRoom != BookingCheckInServiceResult.wVIPRoom ||
                        __oldBookingCheckInServiceResult.wCost != BookingCheckInServiceResult.wCost ||
                        __oldBookingCheckInServiceResult.wSeatRequest != BookingCheckInServiceResult.wSeatRequest ||
                        __oldBookingCheckInServiceResult.wPassengerName != BookingCheckInServiceResult.wPassengerName ||
                        __oldBookingCheckInServiceResult.wCheckInRemarks != BookingCheckInServiceResult.wCheckInRemarks ||
                        __oldBookingCheckInServiceResult.wRemark != BookingCheckInServiceResult.wRemark
                        )
                        IsDirty = true;
                }
            }

            if (!IsDirty) IsDirty = CompareTicketCollectionChanges();

            return base.Before_CloseCommand();
        }

        public override async void Run_DelCommand() {
            var hasError = await this.DeleteBookingResult();
            if (!hasError) {
                base.Run_DelCommand();
                base.Run_CloseCommand();
            }
        }

        public override void Run_TicketCollectionCommand() {
            if (string.IsNullOrWhiteSpace(TicketCollectionResult.wTicCollPoint)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketCollection, " " + Lang.wTicketCollectionPoint)));
            } else {
                IsTicketCollectionEnabled = true;
                IsTicketCollectedEnable = true;
                TicketCollectionResult.wIsCollected = "true";
                TicketCollectionResult.wCollDate = DateTime.Now;

                //完成狀態下點擊了退款，沒有進行保存再點取票
                if (BookingCheckInServiceResult.wBookingStatus != "C") {
                    BookingCheckInServiceResult.wBookingStatus = "C";

                    UcStrCounterAndAccountVM.wDepositAmt = 0;
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;

                    UpdatePassengerStatus(BookingCheckInServiceResult.wBookingStatus);

                    Quantity = PassengerLst.Count(item => item.wStatus == "A" && item.wPassengerBookingStatus != "DL");
                }

                UcDebitDateVM.IsOtherReasonVisible = false;
                UcDebitDateVM.IsCancelDebitVisible = false;
                UcDebitDateVM.IsCancelVisible = false;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                case "ADDITIONALEXPENSESLST":
                    OnDeleteAdditionalExpense(pParam.bData as AdditionalExpensesDetails);
                    break;

                case "BOOKINGCHECKINPASSENGERLST":
                    OnDeletePassenger(pParam.bData as GetPassengerByBookingRidResult);
                    break;
            }
        }

        #region Booking Receipt
        protected override long? BookingRefRid => this.BookingCheckInServiceResult?.wBookingRid;

        protected override GetBookingReceiptRt GetBookingReceiptRt() {
            return new GetBookingReceiptRt {
                FunctionCd = this.FunctionCd,
                CustomerName = this.UcStrCounterAndAccountVM.wOwnerName,
                CustomerPhone = this.UcStrCounterAndAccountVM.wOwnerAuthTelephone,
                CreateUsrName = this.BookingCheckInServiceResult.wCreatedByCName,
                ReceitNo = this.BookingCheckInServiceResult.wRefNo,//發票單號為eBooking.wRefNo
                CurrencyType = this.BookingCheckInServiceResult.wCurrCode,
                PayMethod = this.PaymentMethodLst.FirstOrDefault(item => item.Key == this.PaymentMethod)?.Title?.Replace($"{this.PaymentMethod} - ", ""),
                Bookings = new BookingRt[] {
                    new BookingRt {
                        BookingRid = this.BookingRefRid,
                        BookingRefNo = this.BookingCheckInServiceResult.wRefNo,
                        BookingType = Lang.typeCHECK_IN_SERVICE_Core,
                        UnitPrice = this.TotalAmount,
                        Quantity = 1,
                        DebitDate = this.UcDebitDateVM.wDebitDate,
                        Contents = new BookingCheckInInfo[] {
                            new BookingCheckInInfo {
                                BookerName =this.PassengerLst?.Any() == true ? string.Join("，", this.PassengerLst?.Select(item=> item.wCName)) : null,
                                FlightNo = this.FlightNo,
                                DeptName = DepartmentLst.OptionsForRealDept.FirstOrDefault(item => item.Key == this.BookingCheckInServiceResult.wReqDepartment)?.Title,
                                DateTime = this.BookingCheckInServiceResult.wDepartDt
                            }
                        }
                    }
                }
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
                    if (BookingCheckInServiceResult.wBookingStatus.IsNull("P") == "P" && !UcTravelPackageVM.IsInitState) {
                        if (UcTravelPackageVM.IsUseTravelPackage) {
                            PaymentMethod = "TP";
                            BookingCheckInServiceResult.wExpAmt = 0;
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
                ObservableCollection<Option> _airportLst = null;
                ObservableCollection<Option> _ticketCollectionPointLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => this.LoadProgramAgentLst(),
                        () => _paymentMethodLst = Utils.GetLookupList("PAYMENT_TYPE"),
                        () => _giftReasonLst = Utils.GetLookupList("GIFT_REASON"),
                        () => _supplierLst = this.LoadSupplier(),
                        () => _airportLst = this.LoadAirport(),
                        () => _ticketCollectionPointLst = this.LoadTicketCollectionPoint());
                });

                PaymentMethodLst = _paymentMethodLst;
                GiftReasonLst = _giftReasonLst;
                SupplierLst = _supplierLst;
                AirportLst = _airportLst;
                TicketCollectionPointLst = _ticketCollectionPointLst;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            }
        }

        private ObservableCollection<Option> LoadSupplier() {
            return CRM.Share.Global.OptionLst.TravelAgencyList.GetCheckInTravelAgencyLst(false);
        }

        private ObservableCollection<Option> LoadAirport() {
            return CRM.Share.Global.OptionLst.AirportLst.GetAirportLst(false);
        }

        private ObservableCollection<Option> LoadTicketCollectionPoint() {
            return CRM.Share.Global.OptionLst.TicketCollectionPointLst.GetCheckInTicketCollectionPointLst(false);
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
                    GetBookingCheckInServiceByBookingRidRp _checkinRp = null;

                    await Task.Run(() => {
                        Parallel.Invoke(
                            () => _bookingRp = this.LoadBookingData(pBookingRid),
                            () => _checkinRp = this.LoadBookingCheckInServiceData(pBookingRid));
                    });

                    if (!hasError)
                        hasError = this.LoadBookingDataCallback(_bookingRp);

                    if (!hasError)
                        hasError = this.LoadBookingCheckInServiceDataCallback(_checkinRp);

                    // load eBooking、eBookingCheckInService失敗，不再load其他數據
                    if (!hasError)
                        await this.LoadBookingRelatedData(pBookingRid);
                } catch (Exception e) {
                    hasError = true;
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wCheckInService, ParamIn.bActionType.ToString(), e.Message));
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

        private GetBookingCheckInServiceByBookingRidRp LoadBookingCheckInServiceData(long pBookingRid) {
            var _rt = new GetBookingCheckInServiceByBookingRidRt() {
                pBookingRid = pBookingRid,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetBookingCheckInServiceByBookingRid(_rt);
        }

        private bool LoadBookingCheckInServiceDataCallback(GetBookingCheckInServiceByBookingRidRp _rp) {
            bool hasError = true;
            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        BookingCheckInServiceResult = _rp.wLst.FirstOrDefault();

                        this.__oldBookingStatus = BookingCheckInServiceResult.wBookingStatus; // 唯一设置此值的地方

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
            GetPassengerByBookingRidRp _passengerRp = null;
            GetAdditionalExpenseByBookingRidRp _addExpRp = null;
            GetTicketCollectionByBookingRidRp _ticketCollectionRp = null;

            await Task.Run(() => {
                Parallel.Invoke(
                    () => _passengerRp = this.LoadPassengerData(pBookingRid),
                    () => _addExpRp = this.LoadAdditionalExpenseData(pBookingRid),
                    () => _ticketCollectionRp = this.LoadTicketCollectionData(pBookingRid));
            });

            this.LoadPassengerDataCallback(_passengerRp);
            this.LoadAdditionalExpenseDataCallback(_addExpRp);
            this.LoadTicketCollectionDataCallback(_ticketCollectionRp);
        }

        private GetPassengerByBookingRidRp LoadPassengerData(long pBookingRid) {
            var _rt = new GetPassengerByBookingRidRt() {
                pBookingRid = pBookingRid,
                pType = PASSENGER_TYPE.CHECKIN_SERVICE,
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

                PassengerLst = new ObservableCollection<GetPassengerByBookingRidResult>(_rp.wLst.GroupBy(item => item.RowID).SelectMany(group => new[] { group.FirstOrDefault() }, (group, value) => value));

                Quantity = PassengerLst.Count(item => item.wStatus == "A" && item.wPassengerBookingStatus != "DL");
            } else {
                PassengerLst = new ObservableCollection<GetPassengerByBookingRidResult>();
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

        private GetTicketCollectionByBookingRidRp LoadTicketCollectionData(long pBookingRid) {
            var _rt = new GetTicketCollectionByBookingRidRt() {
                pBookingRid = pBookingRid,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetTicketCollectionByBookingRid(_rt);
        }

        private void LoadTicketCollectionDataCallback(GetTicketCollectionByBookingRidRp _rp) {
            if (_rp?.wLst?.Length > 0) {
                TicketCollectionResult = _rp.wLst.FirstOrDefault();

                if (!string.IsNullOrWhiteSpace(TicketCollectionResult?.wTicCollPoint))
                    SelectedCollPoint = TicketCollectionPointLst?.FirstOrDefault(item => item.Key == TicketCollectionResult.wTicCollPoint);

                TicketCollectionResult.wCollDate = TicketCollectionResult.wCollDateTime.TryParse<DateTime>(TicketCollectionResult.wCollDate.GetValueOrDefault());
            }
        }

        private void LoadAirTicketDetails(string pOrderNo) {
            if (string.IsNullOrWhiteSpace(pOrderNo)) {
                FlightNo = null;
                DepartAirport = null;
                Destination = null;
                SelectedDepartAirport = null;
                SelectedDestination = null;
                BookingCheckInServiceResult.wDepartDt = DateTime.Now;
                BookingCheckInServiceResult.wArrivalDt = DateTime.Now;
            } else {
                var _rt = new GetAirTicketDetailsByOrderNoRt() {
                    pOrderNo = pOrderNo,
                    pLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = __repository.GetAirticketDetailsByOrderNo(_rt);
                if (_rp.wLst?.Length > 0) {
                    var _result = _rp.wLst[0];

                    FlightNo = _result.wFlightNo;
                    DepartAirport = _result.wDepartureAirportRid.ToString();
                    Destination = _result.wArrivalAirportRid.ToString();

                    SelectedDepartAirport = AirportLst?.FirstOrDefault(item => item.Key == DepartAirport);
                    SelectedDestination = AirportLst?.FirstOrDefault(item => item.Key == Destination);

                    if (_result.wDepartureDateTime != null)
                        BookingCheckInServiceResult.wDepartDt = _result.wDepartDt.TryParse<DateTime>(_result.wDepartureDateTime.GetValueOrDefault());

                    if (_result.wArrivalDateTime != null)
                        BookingCheckInServiceResult.wArrivalDt = _result.wArrivalDt.TryParse<DateTime>(_result.wArrivalDateTime.GetValueOrDefault());
                } else {
                    FlightNo = null;
                    DepartAirport = null;
                    Destination = null;
                    SelectedDepartAirport = null;
                    SelectedDestination = null;
                    BookingCheckInServiceResult.wDepartDt = DateTime.Now;
                    BookingCheckInServiceResult.wArrivalDt = DateTime.Now;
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

                    var _rt = new ActionCheckInServiceRt() {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bNonceToken = __nonceGuid,
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };

                    _rt.pBookingResult = this.SetBookingResult(BookingCheckInServiceResult.wBookingStatus, pUpdBy);
                    _rt.pBookingCheckInServiceResult = this.SetBookingCheckInServiceResult(BookingCheckInServiceResult.wBookingStatus, pUpdBy);
                    _rt.pTicketCollectionResult = this.SetTicketCollectionResult(BookingCheckInServiceResult.wBookingRid, pUpdBy);
                    _rt.pPassengerLst = this.SetPassengerResult(BookingCheckInServiceResult.wBookingStatus, pUpdBy);
                    _rt.pPassengerTravelDocLst = this.SetPassengerTravelDocResult(pUpdBy);
                    _rt.pVoucherLst = null;
                    //获取扣數櫃台的貨幣
                    _rt.pBookingCheckInServiceResult.wCurrCode = this.GetDebitCounterCurrrCode(BookingResult.wDebitCounterRid);

                    _rt.pBookingResult.wExpDateTime = UcDebitDateVM.wExpenseDateTime?.ToString(ConstantString.STR_DATETIME);
                    _rt.pBookingCheckInServiceResult.wArrivalDateTime = BookingCheckInServiceResult.wArrivalDt.ToString(ConstantString.STR_DATETIME);
                    _rt.pBookingCheckInServiceResult.wDepartDateTime = BookingCheckInServiceResult.wDepartDt.ToString(ConstantString.STR_DATETIME);
                    _rt.pBookingCheckInServiceResult.wArrivalDateTimeToG15nG16 = BookingCheckInServiceResult.wArrivalTimeToG15nG16.ToString(ConstantString.STR_DATETIME);
                    _rt.pTicketCollectionResult.wCollDateTime = TicketCollectionResult.wCollDate?.ToString(ConstantString.STR_DATETIME);

                    this.SetDefualtValue(_rt);

                    var _rp = await Task.Run(() => __repository.ActionCheckInService(_rt, ParamIn.bActionType));
                    if (_rp.msg != "OK") {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.msgCheckInServiceBookingDetails, ParamIn.bActionType.ToString(), _rp.msg));
                    } else {
                        hasError = false;

                        var pBookingRid = _rp.wBookingRid;

                        if (pBookingRid > 0) {
                            IsInitState = true;

                            await this.LoadData(pBookingRid);
                            await UpdateBookingData();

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

                            ParamIn.bActionType = ActionType.UPDATE;

                            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete && new[] { "P", "A", "I" }.Contains(BookingCheckInServiceResult.wBookingStatus));

                            ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);

                            this.IsInitState = false;
                            this.IsDirty = false;

                            // Send SMS
                            //----------------------------------------------------------
                            if (ParamIn.bActionType != ActionType.INSERT) {
                                if (__originalBookingStatus != BookingCheckInServiceResult.wBookingStatus &&
                                    (BookingCheckInServiceResult.wBookingStatus == "C" || BookingCheckInServiceResult.wBookingStatus == "RF")) {
                                    string _smsTemplateType = "";

                                    if (BookingCheckInServiceResult.wBookingStatus == "C")
                                        _smsTemplateType = SMSTemplateType.SMS_CRM_CHECKINBOOKING;
                                    else if (BookingCheckInServiceResult.wBookingStatus == "RF")
                                        _smsTemplateType = SMSTemplateType.SMS_CRM_CHECKINBOOKING_CANCEL;

                                    try {
                                        CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                                            bPageActionType = _smsTemplateType,
                                            bRowID = pBookingRid,
                                            bRefNo = "SMS_CRM_CHECKINBOOKING",
                                            bGuid = __nonceGuid
                                        }, true);

                                        __originalBookingStatus = BookingCheckInServiceResult.wBookingStatus;
                                    } catch (Exception e) {
                                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), e.Message));
                                    }
                                }
                            }
                        }
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking CheckIn", ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    this.IsBusy = false;
                }
            }

            return hasError;
        }

        private SetBookingResult SetBookingResult(string pBookingStatus, long pUpdBy) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            if (new[] { "CL", "UQ", "RF" }.Contains(pBookingStatus)) {
                if (pBookingStatus == "RF" || pBookingStatus == "CL")
                    BookingResult.wCancelReasonCd = UcDebitDateVM.wCancelReason.IsNull(string.Empty);

                BookingResult.wOtherReason = UcDebitDateVM.wOtherReason.IsNull(string.Empty);
                BookingResult.wCancelBy = pUpdBy;
                BookingResult.wCancelDt = UcDebitDateVM.wCancelDate;
                BookingResult.wCancelDebitDt = UcDebitDateVM.wCancelDebitDate;
            }

            var _bookingResult = new SetBookingResult {
                RowID = BookingResult.RowID,
                wBookingType = "CHK_IN_SVC",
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
                wDebitDate = UcDebitDateVM.wDebitDate?.ToString(ConstantString.STR_DATE),
                wExpDt = UcDebitDateVM.wExpenseDateTime.GetValueOrDefault(),
                wExpDateTime = UcDebitDateVM.wExpenseDateTime?.ToString(ConstantString.STR_DATETIME),
                wCancelDt = BookingResult.wCancelDt,
                wCancelDate = BookingResult.wCancelDt?.ToString(ConstantString.STR_DATE),
                wCancelBy = BookingResult.wCancelBy,
                wCancelDebitDt = BookingResult.wCancelDebitDt,
                wCancelDebitDate = BookingResult.wCancelDebitDt?.ToString(ConstantString.STR_DATE),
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
                wGiftReasonCd = SelectedGiftReasonCd.IsNull(string.Empty),
                wBookingStatus = pBookingStatus,
                wCoordinator = UcStrCounterAndAccountVM.wCoordinator,
                wIsUser = UcStrCounterAndAccountVM.IsUser ? 'Y' : 'N',
                wUser = UcStrCounterAndAccountVM.wUser,
                wProgramCentreRid = BookingResult.wProgramCentreRid
            };

            _bookingResult.wDepositDebitDate = _bookingResult.wDepositDebitDt.ToString(ConstantString.STR_DATE);

            return _bookingResult;
        }

        private GetBookingCheckInServiceResult SetBookingCheckInServiceResult(string pBookingStatus, long pUpdBy) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            return new GetBookingCheckInServiceResult {
                RowID = BookingCheckInServiceResult.RowID,
                wBookingRid = BookingCheckInServiceResult.wBookingRid,
                wTotalAmt = TotalAmount.GetValueOrDefault(),
                wPaymentMethod = PaymentMethod.IsNull(string.Empty),
                wArrivalTimeToG15nG16 = BookingCheckInServiceResult.wArrivalTimeToG15nG16,
                wRelatedOrderNo = RelatedOrderNo.IsNull(string.Empty),
                wDepartAirport = DepartAirport.IsNull(string.Empty),
                wDestination = Destination.IsNull(string.Empty),
                wFlightNo = FlightNo.IsNull(string.Empty),
                wArrivalDt = BookingCheckInServiceResult.wArrivalDt,
                wDepartDt = BookingCheckInServiceResult.wDepartDt,
                wUnitPrice = 0,
                wQuantity = Quantity,
                wStatus = 'A',
                wVIPRoom = BookingCheckInServiceResult.wVIPRoom == 'Y' ? 'Y' : 'N',
                wSeatRequest = BookingCheckInServiceResult.wSeatRequest.IsNull(string.Empty),
                wCheckInRemarks = BookingCheckInServiceResult.wCheckInRemarks.IsNull(string.Empty),
                wPassengerPhoneTel = PassangerPhoneNo.IsNull(string.Empty),
                wPassengerName = BookingCheckInServiceResult.wPassengerName.IsNull(string.Empty),
                wAdditionalFee = BookingCheckInServiceResult.wAdditionalFee,
                wBookDt = BookingCheckInServiceResult.wBookDt,
                wBookingDateRid = BookingCheckInServiceResult.wBookingDateRid,
                wCost = BookingCheckInServiceResult.wCost,
                wExpAmt = BookingCheckInServiceResult.wExpAmt,
                wExtraFee = 0,
                wVIPRoomPrice = BookingCheckInServiceResult.wVIPRoomPrice,
                wSupplier = BookingCheckInServiceResult.wSupplier,
                wNoOfBaggage = BookingCheckInServiceResult.wNoOfBaggage,
                wReceiptNo = ReceiptNo.IsNull(string.Empty),
                wOrderNo = BookingCheckInServiceResult.wOrderNo.IsNull(string.Empty),
                wRemark = BookingCheckInServiceResult.wRemark.IsNull(string.Empty),
                wServiceCounterRid = BookingCheckInServiceResult.wServiceCounterRid,
                wTicketCollectionRid = BookingCheckInServiceResult.wTicketCollectionRid,
                wUnqualifiedRid = BookingCheckInServiceResult.wUnqualifiedRid,
                wBookingStatus = pBookingStatus,
                wOldBookingStatus = this.__oldBookingStatus, // 返回此值用来判断订单是否被其他用户做了状态转换操作（确认消费等）
                wCrtBy = BookingCheckInServiceResult.RowID > 0 ? BookingCheckInServiceResult.wCrtBy : pUpdBy,
                wCrtDt = BookingCheckInServiceResult.RowID > 0 ? BookingCheckInServiceResult.wCrtDt : RollsMary.Share.Utils.Now,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
            };
        }

        private SetTicketCollectionResult SetTicketCollectionResult(long pBookingRid, long pUpdBy) {
            return new SetTicketCollectionResult {
                RowID = TicketCollectionResult.RowID,
                wBookingRid = pBookingRid,
                wCollDate = TicketCollectionResult.wCollDate,
                wCollDateTime = TicketCollectionResult.wCollDateTime,
                wCollRemark = TicketCollectionResult.wCollRemark,
                wCollStaff = TicketCollectionResult.wCollStaff,
                wIsCollected = TicketCollectionResult.wIsCollected,
                wTicCollPoint = TicketCollectionResult.wTicCollPoint,
                wSeqNo = TicketCollectionResult.wSeqNo,
                wCrtBy = TicketCollectionResult.RowID > 0 ? TicketCollectionResult.wCrtBy : pUpdBy,
                wCrtDt = TicketCollectionResult.RowID > 0 ? TicketCollectionResult.wCrtDt : RollsMary.Share.Utils.Now,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now
            };
        }

        private GetPassengerDetailsResult[] SetPassengerResult(string pBookingStatus, long pUpdBy) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            var _passengerLst = new List<GetPassengerDetailsResult>();
            _passengerLst.AddRange(PassengerLst.Select(item => new GetPassengerDetailsResult {
                RowID = item.RowID,
                wBookingRid = BookingCheckInServiceResult.wBookingRid,
                wRoomBookingRid = -1,
                wPersonRid = item.wPersonRid,
                wClientTicketNo = item.wClientTicketNo,
                wStatus = item.wStatus.IsNull("A"),
                wRemark = item.wRemark.IsNull(string.Empty),
                wRequesterAcc = item.wRequesterAcc > 0 ? item.wRequesterAcc : -1,
                wCrtBy = pUpdBy,
                wCrtDt = RollsMary.Share.Utils.Now,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
                wType = item.wType,
                wAmount = 0,
                wCost = 0,
                wPassengerSeqNo = item.wPassengerSeqNo,
                wCancelBy = item.wCancelBy,
                wCancelDebitDt = item.wCancelDebitDt,
                wCancelDt = item.wCancelDt,
                wApplicationStatus = string.Empty,
                wApplicationType = string.Empty,
                wIsWaiting = 'N',
                wRouteRid = -1,
                wTakeOffDt = item.wTakeOffDt,
                wCancelReasonCd = item.wCancelReasonCd.IsNull(string.Empty),
                wOtherReason = item.wOtherReason.IsNull(string.Empty),
                wPassengerBookingStatus = item.wPassengerBookingStatus,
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

        public void SetDefualtValue(ActionCheckInServiceRt rt) {
            string _bookingStatus = rt.pBookingCheckInServiceResult.wBookingStatus.IsNull("P");
            if (_bookingStatus == "P" || _bookingStatus == "RF" || _bookingStatus == "UQ" || _bookingStatus == "CL") {
                rt.pBookingResult.wReqDepartment = rt.pBookingResult.wReqDepartment.IsNull("0");
                rt.pBookingCheckInServiceResult.wPaymentMethod = rt.pBookingCheckInServiceResult.wPaymentMethod.IsNull("DA");
                rt.pBookingCheckInServiceResult.wArrivalDt = rt.pBookingCheckInServiceResult.wArrivalDt.Date == DateTime.MinValue ? DateTime.Now : rt.pBookingCheckInServiceResult.wArrivalDt;
                rt.pBookingCheckInServiceResult.wRelatedOrderNo = rt.pBookingCheckInServiceResult.wRelatedOrderNo.IsNull("0");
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

                var result = __oldBookingCheckInServiceResult;

                var _rt = new ActionCheckInServiceRt() {
                    bActionType = 'D',
                    bNonceToken = __nonceGuid,
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };
                _rt.pBookingResult = SetBookingResult(result, _wUpdBy);
                _rt.pBookingCheckInServiceResult = SetBookingCheckInServiceResult(result, _wUpdBy);
                _rt.pVoucherLst = null; // 傳空值，刪除所有使用的消費券

                var _rp = await Task.Run(() => __repository.ActionCheckInService(_rt, ActionType.DELETE));
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking CheckIn Service Delete", _rp.msg));
                } else {
                    hasError = false;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking CheckIn Service Delete", e.Message));
            } finally {
                this.IsBusy = false;
            }

            return hasError;
        }

        private SetBookingResult SetBookingResult(GetBookingCheckInServiceByBookingRidResult result, long pUpdBy) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRid,
                wCancelBy = pUpdBy,
                wUpdBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetBookingCheckInServiceResult SetBookingCheckInServiceResult(GetBookingCheckInServiceByBookingRidResult result, long pUpdBy) {
            return result == null ? null : new GetBookingCheckInServiceResult {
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
            if (BookingCheckInServiceResult.RowID < 1) {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingLeadingFirst);
                return;
            }
            Before_CloseCommand();
            base.Run_CloseCommand();

            var actionBooking = new ActionCheckInServiceRt() { bIp = LoginInfo.wCurrentIp };
            actionBooking.pBookingResult = this.SetBookingResult("P", 0);
            actionBooking.pBookingCheckInServiceResult = this.SetBookingCheckInServiceResult("P", 0);
            actionBooking.pTicketCollectionResult = this.SetTicketCollectionResult(0, 0);

            ModelBase _param = new ModelBase() { bData = actionBooking, bActionType = ActionType.COPY, bFunctionCd = ViewModelCode.BOOKINGCHECKINLST, bRowID = ParamIn.bRowID };
            CreatePopup(typeof(BookingCheckInDtlView), string.Empty, _param, true, _param.bActionType);
        }
        #endregion

        #region CashTransfer
        private async void AddCashTransfer() {
            if (__oldBookingCheckInServiceResult.wPaymentMethod == PaymentMethod &&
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

                if (UcCashTransferVM.CashTransferLst_UserControlData?.Count > 0) {
                    ReceiptNo = string.Join(",", UcCashTransferVM.CashTransferLst_UserControlData.Select(item => item.wRefNo));
                    IsPaymentMethod_DC = false;
                }
            } else {
                ShowMessage(DialogType.Information, Lang.global_SaveBookingDetailsFirst);
            }
        }

        private async void EditCashTransfer(object pRecord) {
            var _result = pRecord as GetCashTransferLst_UserControlResult;
            ModelBase _param = new ModelBase() { bRowID = _result.RowID, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            CreatePopup(typeof(CashTransferDtlView), string.Empty, _param, true, ActionType.UPDATE);

            UcCashTransferVM.BookingRid = BookingCheckInServiceResult.wBookingRid;
            await UcCashTransferVM.LoadData();
        }

        private async void OpenRelatedCashTransfer() {
            if (BookingResult.RowID > 0) {
                var _result = new GetCashTransferByBookingResult() { wOutAgentCodeIn = BookingResult.wDebitAgentCodeIn, wCrtDt = BookingResult.wDebitDt };
                ModelBase _param = new ModelBase() { bData = _result, bFunctionCd = FunctionCd, bRowID = BookingResult.RowID, bRefNo = string.Empty };
                CreatePopup(typeof(UcRelatedCashTransferView), string.Empty, _param, true);

                if (!string.IsNullOrWhiteSpace(_param.bRefNo) && ReceiptNo != _param.bRefNo)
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
            if (BookingResult.RowID <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingFirst);
            } else {
                ModelBase _param = new ModelBase() { bData = Utils.SetAdditionalExpensesServiceCounter(UcStrCounterAndAccountVM, UcDebitDateVM, UcTravelPackageVM.wEventCodeRid), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "AdditionalExpenseDetails";
                _param.bRowID = BookingResult.RowID;
                _param.bMsg = "Check In Services";
                CreatePopup(typeof(AdditionalExpensesInfoDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                this.LoadAdditionalExpenseDataCallback(await Task.Run(() => LoadAdditionalExpenseData(BookingCheckInServiceResult.wBookingRid)));
            }
        }

        private async void EditAdditonalExpense(object pRecord) {
            var _result = pRecord as AdditionalExpensesDetails;

            ModelBase _param = new ModelBase() { bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bPageActionType = "AdditionalExpenseDetails";
            _param.bRowID = _result.wBookingRefRid;
            _param.bMsg = "Check In Services";
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), string.Empty, _param, true, ActionType.UPDATE, true, false);

            this.LoadAdditionalExpenseDataCallback(await Task.Run(() => LoadAdditionalExpenseData(BookingCheckInServiceResult.wBookingRid)));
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
                var _rt = new ActionBookingAdditionalExpensesRt {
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
                    this.LoadAdditionalExpenseDataCallback(await Task.Run(() => LoadAdditionalExpenseData(BookingCheckInServiceResult.wBookingRid)));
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

        private void UpdateAdditionalFee() {
            if (UcAdditionalExpensesLstVM.AdditionalExpensesList?.Count > 0) {
                var _lst = UcAdditionalExpensesLstVM.AdditionalExpensesList.Where(x => x.wBookingStatus.ToUpper().Equals("C") || x.wBookingStatus.ToUpper().Equals("P"));
                BookingCheckInServiceResult.wAdditionalFee = _lst.Sum(a => a.wTotalAmt);
            } else {
                BookingCheckInServiceResult.wAdditionalFee = 0;
            }
        }

        // 未完成其他消费数量
        private void ShowAddionalExpInProgressMsg(bool pDisplayMsg = false) {
            var _unCompletedCount = UcAdditionalExpensesLstVM?.AdditionalExpensesList?.Count(x => x.wBookingStatus == "P");
            if (_unCompletedCount > 0) {
                if (pDisplayMsg && BookingCheckInServiceResult.wBookingStatus == "C")
                    ShowMessage(DialogType.Information, string.Format(Lang.Msg_AdditionalExpensesInInProgress, _unCompletedCount));
                else
                    AddionalExpInProgressMsg = string.Format(Lang.Msg_AdditionalExpensesInInProgress, _unCompletedCount);
            } else
                AddionalExpInProgressMsg = string.Empty;
        }
        #endregion

        #region Passenger
        private void AddPassenger() {
            if (BookingResult.RowID > 0 && BookingCheckInServiceResult.wBookingRid > 0) {
                UcPassengerInfoModel _passenger = SetPassengerDetails(null);
                _passenger.wPassengerSeqNo = (PassengerLst.Max(x => x.wPassengerSeqNo) ?? 0) + 1;
                _passenger.ReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested.TryParse<long>();

                ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bData = _passenger;
                _param.bMsg = BookingType.CHECKINSERVICE.ToString();
                _param.bPageActionType = "AddPassengerInfoPageGridDetails";
                CreatePopup(typeof(UcPassengerInfoView), string.Empty, _param, true, ActionType.INSERT);

                if (_param.bPageActionType.Equals("AddPassengerInfoPageGridDetails") && _param.bData != null) {
                    SetPassengerLst(_param);
                }
            } else {
                ShowMessage(DialogType.Information, Lang.Msg_SaveBookingValidationMessage);
            }
        }

        private void EditPassenger(GetPassengerByBookingRidResult result) {
            ModelBase _param = new ModelBase() { bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bRowID = result.wPersonRid;
            _param.bData = SetPassengerDetails(result);
            _param.bMsg = BookingType.CHECKINSERVICE.ToString();
            _param.bPageActionType = "UpdatePassengerInfoPageGridDetails";
            CreatePopup(typeof(UcPassengerInfoView), string.Empty, _param, true, ActionType.UPDATE);

            if (_param.bPageActionType.Equals("UpdatePassengerInfoPageGridDetails") && _param.bData != null) {
                SetPassengerLst(_param);
            }
        }

        private UcPassengerInfoModel SetPassengerDetails(GetPassengerByBookingRidResult result) {
            var _passenger = new UcPassengerInfoModel();

            _passenger.ReqAgentCode = UcStrCounterAndAccountVM.wAccountRequested;

            if (result != null) {
                //Open Passenger Info Page from booking page to update data
                _passenger.GetPassengerDetailsResult = (GetPassengerByBookingRidResult)RollsMary.Share.Utils.CloneObject(result);
                _passenger.ReqAgentCodeIn = result.wRequesterAcc;
                _passenger.PassengerBookingStatus = result.wPassengerBookingStatus;
                _passenger.BookingRefNo = Utils.GetPassengerRefNo(BookingResult.wRefNo, result.wPassengerSeqNo);
                _passenger.wPassengerSeqNo = result.wPassengerSeqNo.GetValueOrDefault(0);

                var _setPassengerTravelDocLst = new List<SetPassengerTravelDocResult>();
                if (this.__setPassengerTravelDocLst?.Count > 0)
                    _setPassengerTravelDocLst.AddRange(this.__setPassengerTravelDocLst.Where(x => x.wPassengerDetailsRid == result.RowID || x.wSeqNo == result.wPassengerSeqNo));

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

            _passenger.BookingType = BookingType.CHECKINSERVICE;
            _passenger.wDebitDt = UcDebitDateVM.wDebitDate;
            _passenger.wExpDt = UcDebitDateVM.wExpenseDateTime;
            _passenger.BookingRid = BookingCheckInServiceResult.wBookingRid;
            _passenger.BookingStatus = BookingCheckInServiceResult.wBookingStatus;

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

                _passenger.GetPassengerDetailsResult.wType = PASSENGER_TYPE.CHECKIN_SERVICE.ToString();
                _passenger.GetPassengerDetailsResult.wBookingRid = BookingCheckInServiceResult.wBookingRid;
                _passenger.GetPassengerDetailsResult.wRefNo = Utils.GetPassengerRefNo(BookingResult.wRefNo, _passenger.GetPassengerDetailsResult.wPassengerSeqNo);

                PassengerLst.Add(_passenger.GetPassengerDetailsResult);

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

                this.UpdatePassengerStatus(BookingCheckInServiceResult.wBookingStatus);
                Quantity = PassengerLst.Count(item => item.wStatus == "A" && item.wPassengerBookingStatus != "DL");
                RefundBookingByPassengerBookingStatus();
            }
        }

        private void DeletePassenger(GetPassengerByBookingRidResult pRecord) {
            Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "BOOKINGCHECKINPASSENGERLST");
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

            var passengerBookingStatus = new[] { "CL", "UQ", "RF" }.Contains(pBookingStatus) ? "CL" : pBookingStatus;
            this.PassengerLst.Where(item => item.wStatus == "A" && item.wPassengerBookingStatus != "DL").Foreach(item => item.wPassengerBookingStatus = passengerBookingStatus);
        }

        private void RefundBookingByPassengerBookingStatus() {
            if (PassengerLst.Count(x => x.wStatus == "A") > 0 && PassengerLst.Count(x => x.wStatus == "A") == PassengerLst.Count(x => x.wStatus == "A" && x.wPassengerBookingStatus == "RF")) {
                Run_RefundCommand();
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
                    BookingCheckInServiceResult.wExpAmt = TotalAmount.GetValueOrDefault(0);
                    break;
                case "GC": //Gifts from company
                    BookingCheckInServiceResult.wExpAmt = TotalAmount.GetValueOrDefault(0);
                    break;
                default:
                    BookingCheckInServiceResult.wExpAmt = 0;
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

            UcStrCounterAndAccountVM.wAssistantBooker = BookingResult.wAsstBooker;
            UcStrCounterAndAccountVM.ComboText = BookingResult.wAsstBooker;
            UcStrCounterAndAccountVM.wAssistantBookerPhn = BookingResult.wAssBookerTel;

            UcDebitDateVM.wDebitDate = BookingResult.wDebitDt;
            UcDebitDateVM.wExpenseDateTime = BookingResult.wExpDateTime.TryParse<DateTime>(BookingResult.wExpDt);
            UcDebitDateVM.Status = BookingCheckInServiceResult.wBookingStatus;
            UcDebitDateVM.wCancelDate = BookingResult.wCancelDt ?? DateTime.Now.Date;
            UcDebitDateVM.wCancelDebitDate = BookingResult.wCancelDebitDt ?? DateTime.Now.Date;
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

        private void UpdateBookingCheckInServiceData() {
            PassangerPhoneNo = BookingCheckInServiceResult.wPassengerPhoneTel;
            FlightNo = BookingCheckInServiceResult.wFlightNo;
            RelatedOrderNo = BookingCheckInServiceResult.wRelatedOrderNo;
            DepartAirport = BookingCheckInServiceResult.wDepartAirport;
            Destination = BookingCheckInServiceResult.wDestination;
            PaymentMethod = BookingCheckInServiceResult.wPaymentMethod;
            TotalAmount = BookingCheckInServiceResult.wTotalAmt;
            ReceiptNo = BookingCheckInServiceResult.wReceiptNo;

            UcDebitDateVM.UcUpdatedbyVM.IsShow = true;
            UcDebitDateVM.UcUpdatedbyVM.wUpdByCName = BookingCheckInServiceResult.wUpdByCName;
            UcDebitDateVM.UcUpdatedbyVM.wUpdDt = BookingCheckInServiceResult.wUpdDt;
            UcDebitDateVM.UcUpdatedbyVM.wCreateDate = BookingCheckInServiceResult.wCrtDt;
            UcDebitDateVM.UcUpdatedbyVM.wCreatedByCName = BookingCheckInServiceResult.wCreatedByCName;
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
            BookingResult.wDepositDebitDt = pBookingResult.wDepositDebitDt;
            BookingResult.wCoordinator = pBookingResult.wCoordinator;
            BookingResult.wIsUser = pBookingResult.wIsUser;
            BookingResult.wUser = pBookingResult.wUser;
            BookingResult.wProgramCentreRid = pBookingResult.wProgramCentreRid;
        }

        private void UpdateBookingCheckInServiceByCopy(GetBookingCheckInServiceResult pBookingCheckInServiceResult) {
            BookingCheckInServiceResult.wReceiptNo = pBookingCheckInServiceResult.wReceiptNo;
            BookingCheckInServiceResult.wOrderNo = pBookingCheckInServiceResult.wOrderNo;
            BookingCheckInServiceResult.wCurrCode = pBookingCheckInServiceResult.wCurrCode;
            BookingCheckInServiceResult.wRemark = pBookingCheckInServiceResult.wRemark;
            BookingCheckInServiceResult.wRelatedOrderNo = pBookingCheckInServiceResult.wRelatedOrderNo;
            BookingCheckInServiceResult.wDepartAirport = pBookingCheckInServiceResult.wDepartAirport;
            BookingCheckInServiceResult.wDestination = pBookingCheckInServiceResult.wDestination;
            BookingCheckInServiceResult.wFlightNo = pBookingCheckInServiceResult.wFlightNo;
            BookingCheckInServiceResult.wArrivalDt = pBookingCheckInServiceResult.wArrivalDt;
            BookingCheckInServiceResult.wDepartDt = pBookingCheckInServiceResult.wDepartDt;
            BookingCheckInServiceResult.wPassengerName = pBookingCheckInServiceResult.wPassengerName;
            BookingCheckInServiceResult.wVIPRoom = pBookingCheckInServiceResult.wVIPRoom;
            BookingCheckInServiceResult.wVIPRoomPrice = pBookingCheckInServiceResult.wVIPRoomPrice;
            BookingCheckInServiceResult.wSeatRequest = pBookingCheckInServiceResult.wSeatRequest;
            BookingCheckInServiceResult.wCheckInRemarks = pBookingCheckInServiceResult.wCheckInRemarks;
            BookingCheckInServiceResult.wArrivalTimeToG15nG16 = pBookingCheckInServiceResult.wArrivalTimeToG15nG16;
            BookingCheckInServiceResult.wSupplier = pBookingCheckInServiceResult.wSupplier;
            BookingCheckInServiceResult.wNoOfBaggage = pBookingCheckInServiceResult.wNoOfBaggage;
            BookingCheckInServiceResult.wCost = pBookingCheckInServiceResult.wCost;
            BookingCheckInServiceResult.wPaymentMethod = pBookingCheckInServiceResult.wPaymentMethod;
            BookingCheckInServiceResult.wPassengerPhoneTel = pBookingCheckInServiceResult.wPassengerPhoneTel;
            BookingCheckInServiceResult.wTotalAmt = pBookingCheckInServiceResult.wTotalAmt;
            BookingCheckInServiceResult.wBookingStatus = pBookingCheckInServiceResult.wBookingStatus;
            BookingCheckInServiceResult.wPaymentMethod = pBookingCheckInServiceResult.wPaymentMethod;
        }

        private void UpdateTicketCollectionDataByCopy(SetTicketCollectionResult pTicketCollectionResult) {
            TicketCollectionResult.wCollRemark = pTicketCollectionResult.wCollRemark;
            TicketCollectionResult.wTicCollPoint = pTicketCollectionResult.wTicCollPoint;
        }

        private void LockUnLockFields(string pBookingStatus) {
            /* ----- Grid Visibility Common Code Started ----- */
            UpdateGridVisibilityHandler(pBookingStatus);
            UcAdditionalExpensesLstVM.IsVisibleAddAdditionalExpBtn = AdditionalExpGridStatusHandler.AddVisibility;
            UcAdditionalExpensesLstVM.IsVisibleDeleteAdditionalExpBtn = AdditionalExpGridStatusHandler.DeleteVisibility;
            UcAdditionalExpensesLstVM.IsVisibleEditAdditionalExpBtn = AdditionalExpGridStatusHandler.EditVisibility;
            /* ----- Grid Visibility Common Code Ended ----- */

            if (ParamIn.bActionType == ActionType.UPDATE)
                this.SetCopyButtonVisible();

            //Booking Related Expenses Transaction
            UcBookingRelatedExpTranVM.IsVisible = true;

            if (string.IsNullOrWhiteSpace(pBookingStatus)) {
                IsNotCancelled = true;
                IsReceiptShow = true;
                //Copy时 狀態無設置
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = this.PaymentMethod != "PR";
                IsPaymentMethod_DC = (this.SelectedProgram?.Key).TryParse<long>() <= 0;
                IsProgramIDEnabled = true;
                return;
            }

            switch (pBookingStatus) {
                case "P":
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
                    UcDebitDateVM.IsEnable = true;
                    UcDebitDateVM.IsExpenseDateEnable = true;
                    UcDebitDateVM.IsDebitDateEnable = true;
                    IsAdditionalEnable = true;

                    IsNotCancelled = true;
                    IsEnable = true;
                    IsReceiptShow = true;
                    IsRemarkEnable = true;
                    IsTicketCollectedEnable = true;
                    IsTicketCollectionEnabled = true;
                    IsPaymentMethod_DC = (this.SelectedProgram?.Key).TryParse<long>() <= 0;
                    IsProgramIDEnabled = true;
                    break;

                case "C":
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
                    UcTravelPackageVM.IsEnable = true;
                    UcStrCounterAndAccountVM.IsOwnerEnable = true;
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;

                    // Booking Date fields
                    UcDebitDateVM.IsExpenseDateEnable = false;
                    UcDebitDateVM.IsDebitDateEnable = false;
                    UcDebitDateVM.IsCancelDebitVisible = false;
                    UcDebitDateVM.IsCancelVisible = false;
                    IsAdditionalEnable = true;

                    IsNotCancelled = true;
                    IsEnable = false;
                    IsPaymentMethod_DC = false;
                    IsReceiptShow = false;
                    UcDebitDateVM.IsEnable = false;
                    IsRemarkEnable = true;
                    IsTicketCollectedEnable = true;
                    IsTicketCollectionEnabled = true;
                    IsProgramIDEnabled = false;
                    break;

                case "RF":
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
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    UcTravelPackageVM.IsEnable = false;

                    // Booking Date fields
                    UcDebitDateVM.IsExpenseDateEnable = false;
                    UcDebitDateVM.IsDebitDateEnable = false;
                    UcDebitDateVM.IsCancelReasonEnable = true;

                    //Debit Date Control
                    UcDebitDateVM.IsEnable = true;
                    UcDebitDateVM.IsCancelVisible = true;
                    UcDebitDateVM.IsCancelDebitVisible = true;

                    IsNotCancelled = false;
                    IsEnable = false;
                    IsPaymentMethod_DC = false;
                    IsReceiptShow = false;
                    IsTicketCollectedEnable = true;
                    IsRemarkEnable = false;
                    IsRemarkEnable = false;
                    IsAdditionalEnable = true;
                    IsProgramIDEnabled = false;
                    break;

                case "CL":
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
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    UcTravelPackageVM.IsEnable = false;

                    // Booking Date fields
                    UcDebitDateVM.IsExpenseDateEnable = false;
                    UcDebitDateVM.IsDebitDateEnable = false;

                    //Debit Date Control
                    UcDebitDateVM.IsEnable = true;
                    UcDebitDateVM.IsCancelVisible = true;
                    UcDebitDateVM.IsCancelReasonEnable = true;

                    IsNotCancelled = false;
                    IsEnable = false;
                    IsPaymentMethod_DC = false;
                    IsReceiptShow = false;
                    IsTicketCollectedEnable = true;
                    IsRemarkEnable = false;
                    IsAdditionalEnable = true;
                    IsProgramIDEnabled = false;
                    break;

                case "UQ":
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
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    UcTravelPackageVM.IsEnable = false;

                    // Booking Date fields
                    UcDebitDateVM.IsExpenseDateEnable = false;
                    UcDebitDateVM.IsDebitDateEnable = false;
                    UcDebitDateVM.IsCancelDebitVisible = false;
                    UcDebitDateVM.IsCancelVisible = false;

                    IsNotCancelled = false;
                    IsEnable = false;
                    IsPaymentMethod_DC = false;
                    IsReceiptShow = false;
                    UcDebitDateVM.IsEnable = false;
                    IsRemarkEnable = false;
                    IsTicketCollectedEnable = true;
                    IsAdditionalEnable = true;
                    IsProgramIDEnabled = false;
                    break;

                case "DL":
                    IsCounterViewEnable = false;
                    IsBookingEnable = false;
                    IsTicketCollectionEnabled = false;
                    IsClientEnable = false;
                    IsAdditionalEnable = false;
                    IsProgramIDEnabled = false;
                    break;

                default:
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

                    // Booking Date fields
                    UcDebitDateVM.IsExpenseDateEnable = false;
                    UcDebitDateVM.IsDebitDateEnable = false;

                    IsRemarkEnable = false;
                    IsAdditionalEnable = true;
                    IsProgramIDEnabled = false;
                    break;
            }
        }

        private void KeepOldBookingResult() {
            __oldBookingResult = (GetBookingResult)RollsMary.Share.Utils.CloneObject(BookingResult);
            __oldBookingCheckInServiceResult = (GetBookingCheckInServiceByBookingRidResult)RollsMary.Share.Utils.CloneObject(BookingCheckInServiceResult);
            __oldTicketCollectionResult = (GetTicketCollectionByBookingRidResult)RollsMary.Share.Utils.CloneObject(TicketCollectionResult);
            UcStrCounterAndAccountVM.SetOldObject();
        }


        #endregion PRIVATE FUNCTIONS

        #region Validate Or Compare
        private bool BeforeSaveBookingResult() {
            if (!ValidateCommonBookingObject()) {
                return false;
            } else if (!ValidateBookingCheckInServiceResult()) {
                return false;
            } else if (!ValidateTicketCollectionObject()) {
                return false;
            }
            if (!UcDebitDateVM.ValidateCancelStatus(BookingCheckInServiceResult.wBookingStatus, Lang.wCheckInServiceDtl)) {
                return false;
            }

            ShowAddionalExpInProgressMsg(true);
            return true;
        }

        private bool ValidateCommonBookingObject() {
            if (!ValidateAutoComplete()) return false;

            if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDebitStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInService, " " + Lang.wDebitServiceCounter)));
                return false;
            } else if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wReqStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInService, " " + Lang.wStrCntRequestedForBooking)));
                return false;
            } else if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.UcAgentVM.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInService, " " + Lang.wAccountRequest)));
                return false;
            } else if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInService, " " + Lang.wDebitAccount)));
                return false;
            }

            string _bookingStatus = BookingCheckInServiceResult.wBookingStatus.IsNull("P");
            if (!new[] { "P", "CL", "UQ", "RF" }.Contains(_bookingStatus)) {
                //确认消费时要check確認戶主/授權人
                if (UcStrCounterAndAccountVM.UcAgentVM.AgentData?.wType == "AGENT" && string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.cmbOwnerText)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInService, " " + Lang.wAccOwnerAuthorizer)));
                    return false;
                }

                if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDepartmentRequested)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInService, " " + Lang.wDepReqForBooking)));
                    return false;
                }
                if (UcTravelPackageVM.IsUseTravelPackage && UcTravelPackageVM.wTravePkgRid.TryParse<long>() <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInService, " " + Lang.wTravelPackage)));
                    return false;
                }
                if ((PaymentMethod == "GC" || PaymentMethod == "GC0") && UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInService, " " + Lang.wStaffReqForBooking)));
                    return false;
                }
                if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wCoordinator))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInService, " " + Lang.wCoordinator)));
                    return false;
                } else if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wUser))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInService, " " + Lang.wUser)));
                    return false;
                }
            }

            if (UcTravelPackageVM.SelectedEventCode == null && !string.IsNullOrEmpty(UcTravelPackageVM.EventCodeText)) {
                if (UcTravelPackageVM.EventCodeLst?.Count > 0) {
                    if (UcTravelPackageVM.EventCodeLst.FirstOrDefault(item => item.Title.ToString() == UcTravelPackageVM.EventCodeText.ToString()) == null) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.msgEventCodeError));
                        return false;
                    }
                }
            }
            return true;
        }

        private bool ValidateBookingCheckInServiceResult() {
            string _bookingStatus = BookingCheckInServiceResult.wBookingStatus.IsNull("P");
            if (!new[] { "P", "CL", "UQ", "RF" }.Contains(_bookingStatus)) {
                if (string.IsNullOrWhiteSpace(PaymentMethod)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgPaymentMethodError));
                    return false;
                } else if (BookingCheckInServiceResult.wExpAmt < 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInServiceDtl, " " + Lang.wExpAmt)));
                    return false;
                } else if (!IsArrivalTimeToG15nG16Valid) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInServiceDtl, " " + Lang.wArrivalTimeToG17G18)));
                    return false;
                } else if (IsVisPaymentMethod_GC == Visibility.Visible && (BookingCheckInServiceResult.wSupplier <= 0)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInServiceDtl, " " + Lang.wSupplier)));
                    return false;
                } else if (string.IsNullOrWhiteSpace(BookingCheckInServiceResult.wOrderNo)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInServiceDtl, " " + Lang.wOrderNo)));
                    return false;
                } else if (string.IsNullOrWhiteSpace(FlightNo)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInServiceDtl, " " + Lang.wFlightNo)));
                    return false;
                } else if (string.IsNullOrWhiteSpace(Destination)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInServiceDtl, " " + Lang.wDestination)));
                    return false;
                } else if (string.IsNullOrWhiteSpace(DepartAirport)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInServiceDtl, " " + Lang.wPlaceOfDeparture)));
                    return false;
                } else if (PaymentMethod == "PR" && BookingResult.wProgramCentreRid <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInServiceDtl, " " + Lang.wProgramID)));
                    return false;
                }
            }

            if (this.PaymentMethod == "PR" && UcStrCounterAndAccountVM.UcAgentVM1.AgentData?.wAgentCode_Old != this.PRDebitAgentCode) {
                ShowMessage(DialogType.Caution, Lang.msgProgramPayDebitAgentError);
                return false;
            }

            return true;
        }

        private bool ValidateTicketCollectionObject() {
            string _bookingStatus = BookingCheckInServiceResult.wBookingStatus.IsNull("P");
            if (!new[] { "P", "CL", "UQ", "RF" }.Contains(_bookingStatus)) {
                if (TicketCollectionResult.wIsCollected == "true") {
                    if (string.IsNullOrWhiteSpace(TicketCollectionResult.wTicCollPoint)) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketCollection, " " + Lang.wTicketCollectionPoint)));
                        return false;
                    }
                    if (string.IsNullOrWhiteSpace(TicketCollectionResult.wCollRemark)) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketCollection, " " + Lang.wRemarks)));
                        return false;
                    }
                }
            }
            return true;
        }

        private bool CompareTicketCollectionChanges() {
            if (__oldTicketCollectionResult != null && __oldTicketCollectionResult.wCollRemark != TicketCollectionResult.wCollRemark)
                return true;
            else if (__oldTicketCollectionResult != null && __oldTicketCollectionResult.wIsCollected != TicketCollectionResult.wIsCollected)
                return true;
            else if (__oldTicketCollectionResult != null && __oldTicketCollectionResult.wTicCollPoint != TicketCollectionResult.wTicCollPoint)
                return true;
            return false;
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
            //目的地
            if (SelectedDestination == null) {
                if (!string.IsNullOrWhiteSpace(DestinationName) && AirportLst != null && AirportLst.Count > 0) {
                    if (AirportLst.Where(obj => obj.Title == DestinationName).ToList().Count == 0) {
                        DestinationName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgDestinationError);
                        return false;
                    } else {
                        SelectedDestination = AirportLst.Where(dl => dl.Title == DestinationName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(DestinationName) && (AirportLst == null || AirportLst.Count == 0)) {
                    DestinationName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgDestinationError);
                    return false;
                }
            }
            //出發地
            if (SelectedDepartAirport == null) {
                if (!string.IsNullOrWhiteSpace(DepartAirportName) && AirportLst != null && AirportLst.Count > 0) {
                    if (AirportLst.Where(obj => obj.Title == DepartAirportName).ToList().Count == 0) {
                        DepartAirportName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgRouteFromError);
                        return false;
                    } else {
                        SelectedDepartAirport = AirportLst.Where(dl => dl.Title == DepartAirportName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(DepartAirportName) && (AirportLst == null || AirportLst.Count == 0)) {
                    DepartAirportName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgRouteFromError);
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