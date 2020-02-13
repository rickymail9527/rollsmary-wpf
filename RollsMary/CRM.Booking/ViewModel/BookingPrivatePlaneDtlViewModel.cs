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
    public class BookingPrivatePlaneDtlViewModel : BookingBase {
        #region CLEANUP
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucStrCounterAndAccountVM != null) {
                __ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged -= UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                __ucStrCounterAndAccountVM.Cleanup();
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

            if (__ucBookingRelatedExpTranLstVM != null) {
                __ucBookingRelatedExpTranLstVM.Cleanup();
            }

            if (__ucAdditionalExpensesLstVM != null) {
                __ucAdditionalExpensesLstVM.Cleanup();
            }

            if (__ucDocumentLstVM != null) {
                __ucDocumentLstVM.Cleanup();
            }

            if (__ucCashTransferVM != null) {
                __ucCashTransferVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BookingPrivatePlaneDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region PRIVATE VARIABLES
        private string __oldBookingStatus = "P"; // 订单Get到数据后，Save后的状态，Save时此值需要回传，除了LoadBookingVisaDataCallback，其他地方禁止设置此值 

        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __originalBookingStatus = string.Empty;

        private bool __isChangingOrder = false;
        private string __chargeGuid = string.Empty;

        private IBookingRepository __repository;

        private GetBookingResult __oldBookingResult;
        private GetBookingPrivatePlaneByBookingRidResult __oldBookingPrivatePlaneResult;
        private List<SeteVoucherResult> __oldVoucherLst;
        private List<PrivatePlaneRouteModel> __oldPrivatePlaneRouteLst;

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

        private GetBookingPrivatePlaneByBookingRidResult __bookingPrivatePlaneResult;
        public GetBookingPrivatePlaneByBookingRidResult BookingPrivatePlaneResult {
            get { return __bookingPrivatePlaneResult ?? (__bookingPrivatePlaneResult = new GetBookingPrivatePlaneByBookingRidResult()); }
            set { Set(() => BookingPrivatePlaneResult, ref __bookingPrivatePlaneResult, value); }
        }

        private ObservableCollection<GetPassengerByBookingRidResult> __passengerLst;
        public ObservableCollection<GetPassengerByBookingRidResult> PassengerLst {
            get { return __passengerLst ?? (__passengerLst = new ObservableCollection<GetPassengerByBookingRidResult>()); }
            set { Set(() => PassengerLst, ref __passengerLst, value); }
        }

        private ObservableCollection<PrivatePlaneRouteModel> __privatePlaneRouteLst;
        public ObservableCollection<PrivatePlaneRouteModel> PrivatePlaneRouteLst {
            get { return __privatePlaneRouteLst ?? (__privatePlaneRouteLst = new ObservableCollection<PrivatePlaneRouteModel>()); }
            set {
                if (__privatePlaneRouteLst != null)
                    __privatePlaneRouteLst.CollectionChanged -= PrivatePlaneRouteLst_CollectionChanged;

                if (value != null) {
                    value.CollectionChanged -= PrivatePlaneRouteLst_CollectionChanged;
                    value.CollectionChanged += PrivatePlaneRouteLst_CollectionChanged;
                }

                Set(() => PrivatePlaneRouteLst, ref __privatePlaneRouteLst, value);
            }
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

        private ObservableCollection<Option> __supplierTypeLst;
        public ObservableCollection<Option> SupplierTypeLst {
            get { return __supplierTypeLst; }
            set { Set(() => SupplierTypeLst, ref __supplierTypeLst, value); }
        }

        private ObservableCollection<Option> __hotelLst;
        public ObservableCollection<Option> HotelLst {
            get { return __hotelLst; }
            set { Set(() => HotelLst, ref __hotelLst, value); }
        }

        private ObservableCollection<Option> __travelAgencyLst;
        public ObservableCollection<Option> TravelAgencyLst {
            get { return __travelAgencyLst; }
            set { Set(() => TravelAgencyLst, ref __travelAgencyLst, value); }
        }

        private ObservableCollection<Option> __smokingTypeLst;
        public ObservableCollection<Option> SmokingTypeLst {
            get { return __smokingTypeLst; }
            set { Set(() => SmokingTypeLst, ref __smokingTypeLst, value); }
        }

        private ObservableCollection<Option> __flightTypeLst;
        public ObservableCollection<Option> FlightTypeLst {
            get { return __flightTypeLst; }
            set { Set(() => FlightTypeLst, ref __flightTypeLst, value); }
        }

        private ObservableCollection<Option> __wifiLst;
        public ObservableCollection<Option> WifiLst {
            get { return __wifiLst; }
            set { Set(() => WifiLst, ref __wifiLst, value); }
        }

        private ObservableCollection<Option> __airportLst;
        public ObservableCollection<Option> AirportLst {
            get { return __airportLst; }
            set { Set(() => AirportLst, ref __airportLst, value); }
        }

        private ObservableCollection<Option> __cityLst;
        public ObservableCollection<Option> CityLst {
            get { return __cityLst; }
            set { Set(() => CityLst, ref __cityLst, value); }
        }

        private ObservableCollection<Option> __programLst;
        public ObservableCollection<Option> ProgramLst {
            get { return __programLst; }
            set { Set(() => ProgramLst, ref __programLst, value); }
        }

        private Option __supplierType;
        public Option SupplierType {
            get { return __supplierType; }
            set {
                Set(() => SupplierType, ref __supplierType, value);
                SelectedSupplierType = (value?.Key).IsNull(string.Empty);
            }
        }

        private Option __selectedHotelSupplier;
        public Option SelectedHotelSupplier {
            get { return __selectedHotelSupplier; }
            set {
                Set(() => SelectedHotelSupplier, ref __selectedHotelSupplier, value);
                BookingPrivatePlaneResult.wHotelRid = (value?.Key).TryParse<long>();
            }
        }

        private Option __selectedTravelSupplier;
        public Option SelectedTravelSupplier {
            get { return __selectedTravelSupplier; }
            set {
                Set(() => SelectedTravelSupplier, ref __selectedTravelSupplier, value);
                BookingPrivatePlaneResult.wTravelAgencyRid = (value?.Key).TryParse<long>();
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


        private string __selectedSupplierType;
        public string SelectedSupplierType {
            get { return __selectedSupplierType.IsNull(string.Empty); }
            set { Set(() => SelectedSupplierType, ref __selectedSupplierType, value); }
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

        private string __selectedFlightType;
        public string SelectedFlightType {
            get { return __selectedFlightType; }
            set {
                Set(() => SelectedFlightType, ref __selectedFlightType, value);
                this.SetPrivatePlaneRoute();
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

                    // 初始化時不能把此值設置為空
                    // 如果選擇旅遊套票，付款方式選擇了‘公司送客’，送客原因會出不來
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

        private string __programName;
        public string ProgramName {
            get { return __programName; }
            set { Set(() => ProgramName, ref __programName, value); }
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

        private bool __isPaymentMethod_DC = true;
        public bool IsPaymentMethod_DC {
            get { return __isPaymentMethod_DC; }
            set { Set(() => IsPaymentMethod_DC, ref __isPaymentMethod_DC, value); }
        }

        private bool __isPrivatePlaneRouteEnable = true;
        public bool IsPrivatePlaneRouteEnable {
            get { return __isPrivatePlaneRouteEnable; }
            set { Set(() => IsPrivatePlaneRouteEnable, ref __isPrivatePlaneRouteEnable, value); }
        }

        private bool __isTotalEnable = true;
        public bool IsTotalEnable {
            get { return __isTotalEnable; }
            set { Set(() => IsTotalEnable, ref __isTotalEnable, value); }
        }

        private bool __isFlightEnable = true;
        public bool IsFlightEnable {
            get { return __isFlightEnable; }
            set { Set(() => IsFlightEnable, ref __isFlightEnable, value); }
        }

        private bool __isReceiptShow = true;
        public bool IsReceiptShow {
            get { return __isReceiptShow; }
            set { Set(() => IsReceiptShow, ref __isReceiptShow, value); }
        }

        private bool __isCounterViewEnable = true;
        public bool IsCounterViewEnable {
            get { return __isCounterViewEnable; }
            set { Set(() => IsCounterViewEnable, ref __isCounterViewEnable, value); }
        }

        private bool __isVisibileAddFlightBtn;
        public bool IsVisibileAddFlightBtn {
            get { return __isVisibileAddFlightBtn; }
            set { Set(() => IsVisibileAddFlightBtn, ref __isVisibileAddFlightBtn, value); }
        }

        private bool __isVoucherEnable = true;
        public bool IsVoucherEnable {
            get { return __isVoucherEnable; }
            set { Set(() => IsVoucherEnable, ref __isVoucherEnable, value); }
        }

        private bool __isOrderNoEnable = true;
        public bool IsOrderNoEnable {
            get { return __isOrderNoEnable; }
            set { Set(() => IsOrderNoEnable, ref __isOrderNoEnable, value); }
        }

        private bool __isRemarkEnable = true;
        public bool IsRemarkEnable {
            get { return __isRemarkEnable; }
            set { Set(() => IsRemarkEnable, ref __isRemarkEnable, value); }
        }

        private bool __isProgramIDEnabled;
        public bool IsProgramIDEnabled {
            get { return __isProgramIDEnabled; }
            set { Set(() => IsProgramIDEnabled, ref __isProgramIDEnabled, value); }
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
                SetExpAmt();
            }
        }

        private int __quantity;
        public int Quantity {
            get { return __quantity; }
            set { Set(() => Quantity, ref __quantity, value); }
        }

        private string __addionalExpInProgressMsg;
        public string AddionalExpInProgressMsg {
            get { return __addionalExpInProgressMsg; }
            set { Set(() => AddionalExpInProgressMsg, ref __addionalExpInProgressMsg, value); }
        }

        private string __serviceLangText = string.Empty;
        public string ServiceLangText {
            get { return __serviceLangText; }
            set { Set(() => ServiceLangText, ref __serviceLangText, value); }
        }

        private Visibility __isVisPaymentMethod_DC = Visibility.Collapsed;
        public Visibility IsVisPaymentMethod_DC {
            get { return __isVisPaymentMethod_DC; }
            set { Set(() => IsVisPaymentMethod_DC, ref __isVisPaymentMethod_DC, value); }
        }

        private Visibility __isVisPaymentMethod_GC = Visibility.Collapsed;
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

        private ICommand __addPrivatePlaneRouteCommand;
        public ICommand AddPrivatePlaneRouteCommand {
            get { return __addPrivatePlaneRouteCommand ?? (__addPrivatePlaneRouteCommand = new RelayCommand(AddPrivatePlaneRoute)); }
        }

        private ICommand __deletePrivatePlaneRouteCommand;
        public ICommand DeletePrivatePlaneRouteCommand {
            get { return __deletePrivatePlaneRouteCommand ?? (__deletePrivatePlaneRouteCommand = new RelayCommand<PrivatePlaneRouteModel>(DeletePrivatePlaneRoute)); }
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
        public BookingPrivatePlaneDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE FUNCTIONS
        public override void Set_ViewModel() {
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
                if (ParamIn.bPageActionType?.ToString() == "PrivatePlaneTravelPackage") {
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

                PaymentMethod = "DA";
                BookingPrivatePlaneResult.wCurrCode = "HKD";

                SelectedFlightType = Share.Global.Constants.BookingFlightType.ONEWAY.ToString();

                this.InitialPrivatePlaneRoute();
            } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                //如果該條record是昨天createb，按金 = 0 ,訂單 = 處理中，按金日期= 昨天的日期，但今天再開的時候，就要自動update至今天的日期
                if (BookingResult.wDepositAmt == 0 && BookingPrivatePlaneResult.wBookingStatus == "P") {
                    BookingResult.wDepositDebitDt = DateTime.Now.Date;
                }

                await this.UpdateBookingData();
                this.UpdateBookingPrivatePlaneData();

                UcCashTransferVM.BookingRid = BookingPrivatePlaneResult.wBookingRid;
                await UcCashTransferVM.LoadData();

                // Booking Related Expenses Transaction
                UcBookingRelatedExpTranVM.BookingRid = BookingPrivatePlaneResult.wBookingRid;
                UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                UcBookingRelatedExpTranVM.Status = 'A';
                UcBookingRelatedExpTranVM.LoadData();

                GetDocumentByRefTableRt.pRefRID = BookingPrivatePlaneResult.wBookingRid;
                GetDocumentByRefTableRt.pRefTable = "eBooking";

                TaskSheetLstRt.pRelatedRid = BookingPrivatePlaneResult.wBookingRid;
                TaskSheetLstRt.pRelatedType = "eBooking";

            } else if (ParamIn.bActionType.Equals(ActionType.COPY)) {
                var actionBooking = ParamIn.bData as ActionBookingPrivatePlaneRt;

                UpdateBookingDataByCopy(actionBooking.pBookingResult);

                await UpdateBookingData();
                UpdateBookingPrivatePlaneDataByCopy(actionBooking.pBookingPrivatePlaneResult);
                await UpdatePrivatePlaneRouteByCopy(actionBooking.pBookingPrivatePlaneResult.RowID);

                UcStrCounterAndAccountVM.IsEnable = true;
                UcDebitDateVM.IsEnable = true;
                UcDebitDateVM.wDebitDate = DateTime.Now.Date;
                UcDebitDateVM.wExpenseDateTime = DateTime.Now;
                UcDebitDateVM.UcUpdatedbyVM.IsShow = false;

                // Copy時不能有狀態，否則確認消費Button就會看得見（必須要保證保存一次之後才能確認）
                BookingPrivatePlaneResult.wBookingStatus = string.Empty;

                ParamIn.bActionType = ActionType.INSERT;
            }

            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete && new[] { "P", "A", "I" }.Contains(BookingPrivatePlaneResult.wBookingStatus));

            if (ParamIn != null) {
                this.PageActionType = ParamIn.bActionType;
                UcStrCounterAndAccountVM.PageActionType = this.PageActionType;
            }

            if (PaymentMethod == "DC" && UcCashTransferVM.CashTransferLst_UserControlData?.Count > 0) {
                IsPaymentMethod_DC = false;
            }
            // 使用戶口Program Setting
            if (BookingPrivatePlaneResult.wPaymentMethod == "PR") {
                await this.LoadProgramLst(BookingResult.wReqAgentCodeIn);
            }

            if (BookingResult.wProgramCentreRid > 0) {
                SelectedProgram = ProgramLst?.FirstOrDefault(item => item.Key == BookingResult.wProgramCentreRid.ToString());
            }

            if (!string.IsNullOrWhiteSpace(SelectedSupplierType)) {
                SupplierType = SupplierTypeLst?.FirstOrDefault(item => item.Key == SelectedSupplierType);
            }

            if (BookingPrivatePlaneResult.wTravelAgencyRid > 0) {
                var _taLst = CRM.Share.Global.OptionLst.TravelAgencyList.GetPrivatePlaneTicTravelAgencyLst(true);
                SelectedTravelSupplier = _taLst.FirstOrDefault(item => item.Key == BookingPrivatePlaneResult.wTravelAgencyRid.ToString());
            }

            if (BookingPrivatePlaneResult.wHotelRid > 0)
                SelectedHotelSupplier = HotelLst.FirstOrDefault(item => item.Key == BookingPrivatePlaneResult.wHotelRid.ToString());

            // SMS
            __originalBookingStatus = BookingPrivatePlaneResult.wBookingStatus;

            KeepOldBookingResult();
            KeepOldBookingPrivatePlaneResult();

            base.Preload();

            UcStrCounterAndAccountVM.IsInitState = false;
            UcTravelPackageVM.IsInitState = false;
            this.IsDirty = false;
            this.IsBusy = false;
        }

        protected override void PreCheckUpdateActionBar() {
            TypeOfBooking = BookingType.PRIVATEPLANE;
            BookingStatus = BookingPrivatePlaneResult.wBookingStatus;

            LabelExt1 = LabelExt2 = LabelExt3 = LabelExt4 = LabelExt5 = string.Empty;
            switch (BookingPrivatePlaneResult.wBookingStatus) {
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

            LockUnLockFields(BookingPrivatePlaneResult.wBookingStatus);

            if (BookingPrivatePlaneResult.wBookingStatus?.ToUpper() == "RF")
                UcDebitDateVM.IsEnableCancelDebitDate = false;

            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete && new[] { "P", "A", "I" }.Contains(BookingPrivatePlaneResult.wBookingStatus));

            base.PreCheckUpdateActionBar();

            if (BookingPrivatePlaneResult.wBookingStatus?.ToUpper() == "C")
                Set_CommandEnable(CommandLst.Ext4Command, false);
        }

        public override bool Before_SaveCommand() {
            string _bookingStatus = BookingPrivatePlaneResult.wBookingStatus.IsNull("P");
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

            if (!ValidateRouteResult())
                return false;

            ShowAddionalExpInProgressMsg(true);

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

        public override void Run_Ext1Command() {
            switch (Ext1ActionType) {
                case "CONFIRMPAYMENT":
                    string _oldBookingStatus = BookingPrivatePlaneResult.wBookingStatus;
                    BookingPrivatePlaneResult.wBookingStatus = "C";

                    if (!ValidateBookingResult() || !ValidateRouteResult()) {
                        BookingPrivatePlaneResult.wBookingStatus = _oldBookingStatus;
                    } else {
                        UcStrCounterAndAccountVM.wDepositAmt = 0;
                        UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                        UcDebitDateVM.IsCancelVisible = false;
                        UcDebitDateVM.IsOtherReasonVisible = false;

                        if (_oldBookingStatus == "CO") {
                            if (MessageBox.Show(Lang.Msg_ChangeOrderAddAdditionExpConf, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                                AddAdditonalExpense(true);
                            }
                        }

                        this.UpdatePassengerStatus(BookingPrivatePlaneResult.wBookingStatus);
                    }
                    break;

                case "REFUND":
                    RefundActions();

                    this.UpdatePassengerStatus(BookingPrivatePlaneResult.wBookingStatus);
                    break;
            }
        }

        public override void Run_Ext2Command() {
            switch (Ext2ActionType) {
                case "CANCELLED":
                    BookingPrivatePlaneResult.wBookingStatus = "CL";
                    UcDebitDateVM.Status = BookingPrivatePlaneResult.wBookingStatus;
                    UcDebitDateVM.IsCancelVisible = true;
                    UcDebitDateVM.IsCancelDebitVisible = false;
                    UcDebitDateVM.wCancelDate = DateTime.Now.Date;
                    UcStrCounterAndAccountVM.wDepositAmt = 0;
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;

                    this.UpdatePassengerStatus(BookingPrivatePlaneResult.wBookingStatus);
                    break;

                case "CHANGEORDER":
                    if (BookingPrivatePlaneResult.wBookingStatus != "CO") {
                        BookingPrivatePlaneResult.wBookingStatus = "CO";
                        UcStrCounterAndAccountVM.wDepositAmt = 0;
                        UcStrCounterAndAccountVM.IsEnableDepositAmt = false;

                        Set_CommandEnable(CommandLst.Ext4Command, true);
                        Set_CommandEnable(CommandLst.SaveCommand, false);

                        //点击了改票不能再點擊退款
                        if (Ext1ActionType == "REFUND") {
                            Set_CommandEnable(CommandLst.Ext1Command, false);
                        }

                        IsPrivatePlaneRouteEnable = true;
                        __isChangingOrder = true;
                    }
                    break;
            }
        }

        public async override void Run_Ext3Command() {
            switch (Ext3ActionType) {
                case "UNQUALIFIED":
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

                        ModelBase _param = new ModelBase() { bData = _result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.PRIVATEPLANETICKETBOOKINGDTL };
                        CreatePopup(typeof(UnqualifiedDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                        if (_param.bRefNo == "UNQUILIFED" && _param.bRowID > 0) {
                            Set_CommandEnable(CommandLst.Ext1Command, false);
                            Set_CommandEnable(CommandLst.Ext2Command, false);
                            Set_CommandEnable(CommandLst.Ext3Command, false);

                            BookingPrivatePlaneResult.wUnqualifiedRid = _param.bRowID;
                            BookingPrivatePlaneResult.wBookingStatus = "UQ";
                            UcDebitDateVM.Status = BookingPrivatePlaneResult.wBookingStatus;
                            UcStrCounterAndAccountVM.wDepositAmt = 0;
                            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                            UcDebitDateVM.IsOtherReasonVisible = false;
                            UcDebitDateVM.IsCancelVisible = false;

                            this.UpdatePassengerStatus(BookingPrivatePlaneResult.wBookingStatus);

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
                    break;
            }
        }

        public override void Run_Ext4Command() {
            switch (Ext4ActionType) {
                case "CONFIRMPAYMENT":
                    if (BookingPrivatePlaneResult.wBookingStatus == "CO") {
                        if (MessageBox.Show(Lang.msg_ConfirmChange, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                            Set_CommandEnable(CommandLst.SaveCommand, true);
                            if (MessageBox.Show(Lang.Msg_ChangeOrderAddAdditionExpConf, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                                AddAdditonalExpense(true);
                            }

                            BookingPrivatePlaneResult.wChangeOrderCount++;
                            BookingPrivatePlaneResult.wBookingStatus = "C";
                            UcStrCounterAndAccountVM.wDepositAmt = 0;
                            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                        }
                    }
                    break;
            }
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                if (__oldBookingPrivatePlaneResult != null) {
                    if (__oldBookingPrivatePlaneResult.wReceiptNo != BookingPrivatePlaneResult.wReceiptNo ||
                       __oldBookingPrivatePlaneResult.wOrderNo != BookingPrivatePlaneResult.wOrderNo ||
                       __oldBookingPrivatePlaneResult.wPlaneModel != BookingPrivatePlaneResult.wPlaneModel ||
                       __oldBookingPrivatePlaneResult.wHasWifi != BookingPrivatePlaneResult.wHasWifi ||
                       __oldBookingPrivatePlaneResult.wIsSmoking != BookingPrivatePlaneResult.wIsSmoking ||
                       __oldBookingPrivatePlaneResult.wNoOfServiceStaff != BookingPrivatePlaneResult.wNoOfServiceStaff ||
                       __oldBookingPrivatePlaneResult.wTotalCost != BookingPrivatePlaneResult.wTotalCost ||
                       __oldBookingPrivatePlaneResult.wRemark != BookingPrivatePlaneResult.wRemark ||
                       __oldBookingPrivatePlaneResult.wIsUseBlackCard != BookingPrivatePlaneResult.wIsUseBlackCard ||
                       __oldBookingPrivatePlaneResult.wBookingNo != BookingPrivatePlaneResult.wBookingNo)
                        IsDirty = true;
                }
            }

            if (!IsDirty) IsDirty = ComparePrivatePlaneRouteChanges();

            if (!IsDirty) IsDirty = CompareVoucherChanges();

            if (IsDirty && BookingPrivatePlaneResult.wBookingStatus == "CO") {
                Run_Ext4Command();

                if (BookingPrivatePlaneResult.wBookingStatus == "C") {
                    return false;
                } else {
                    return true;
                }
            } else {
                return base.Before_CloseCommand();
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

                case "PRIVATEPLANETICKETBOOKINGDTL":
                    OnDeletePassenger(pParam.bData as GetPassengerByBookingRidResult);
                    break;

                case "VOUCHERLST":
                    OnDeleteVoucher(pParam.bData as SeteVoucherResult);
                    break;
            }
        }

        private void RefundActions() {
            if (MessageBox.Show(Lang.msg_ConfirmRefund, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {

                if (MessageBox.Show(Lang.Msg_RefundOrderAddAdditionExpConf, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                    AddAdditonalExpense(true);
                }

                //点击了退款不能再點擊改票
                if (Ext2ActionType == "CHANGEORDER") {
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                }

                BookingPrivatePlaneResult.wBookingStatus = "RF";
                UcDebitDateVM.Status = BookingPrivatePlaneResult.wBookingStatus;
                UcDebitDateVM.IsEnable = true;
                UcDebitDateVM.IsCancelVisible = true;
                UcDebitDateVM.IsCancelDebitVisible = true;
                UcDebitDateVM.wCancelDate = DateTime.Now.Date;
                UcDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
                UcStrCounterAndAccountVM.wDepositAmt = 0;
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            }
        }

        #region Booking Receipt
        protected override long? BookingRefRid => this.BookingPrivatePlaneResult.wBookingRid;

        protected override GetBookingReceiptRt GetBookingReceiptRt() {
            var route = this.PrivatePlaneRouteLst.OrderBy(item => item.DepartureDateTime);

            return new GetBookingReceiptRt {
                FunctionCd = this.FunctionCd,
                CustomerName = this.UcStrCounterAndAccountVM.wOwnerName,
                CustomerPhone = this.UcStrCounterAndAccountVM.wOwnerAuthTelephone,
                CreateUsrName = this.BookingPrivatePlaneResult.wCreatedByCName,
                ReceitNo = this.BookingPrivatePlaneResult.wRefNo,//發票單號為eBooking.wRefNo
                CurrencyType = this.BookingPrivatePlaneResult.wCurrCode,
                PayMethod = this.PaymentMethodLst.FirstOrDefault(item => item.Key == this.PaymentMethod)?.Title?.Replace($"{this.PaymentMethod} - ", ""),
                Bookings = new BookingRt[] {
                    new BookingRt {
                        BookingRid = this.BookingRefRid,
                        BookingRefNo = this.BookingPrivatePlaneResult.wRefNo,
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
                    if (BookingPrivatePlaneResult.wBookingStatus.IsNull("P") == "P" && !UcTravelPackageVM.IsInitState) {
                        if (UcTravelPackageVM.IsUseTravelPackage) {
                            PaymentMethod = "TP";
                            BookingPrivatePlaneResult.wExpAmt = 0;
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
                ObservableCollection<Option> _paymentLst = null;
                ObservableCollection<Option> _giftReasonLst = null;
                ObservableCollection<Option> _supplierTypeLst = null;
                ObservableCollection<Option> _flightTypeLst = null;
                ObservableCollection<Option> _cityLst = null;
                ObservableCollection<Option> _airportLst = null;
                ObservableCollection<Option> _hotelLst = null;
                ObservableCollection<Option> _travelAgencyLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => this.LoadProgramAgentLst(),
                        () => _paymentLst = Utils.GetLookupList("PAYMENT_TYPE"),
                        () => _giftReasonLst = Utils.GetLookupList("GIFT_REASON"),
                        () => _supplierTypeLst = Utils.GetLookupList("SUPPLIER", false),
                        () => _flightTypeLst = Utils.GetLookupList("AIR_TICKET_TYPE"),
                        () => _cityLst = Utils.GetLookupList("CITY"),
                        () => _hotelLst = this.LoadHotel(),
                        () => _travelAgencyLst = this.LoadTravelAgency(),
                        () => _airportLst = this.LoadAirport());

                });

                PaymentMethodLst = new ObservableCollection<Option>(_paymentLst.Foreach(item => item.IsEnabled = item.Key != "PR")); ;
                GiftReasonLst = _giftReasonLst;
                SupplierTypeLst = _supplierTypeLst;
                FlightTypeLst = _flightTypeLst;
                CityLst = _cityLst;
                HotelLst = _hotelLst;
                TravelAgencyLst = _travelAgencyLst;
                AirportLst = _airportLst;
                WifiLst = this.LoadYN();
                SmokingTypeLst = this.LoadYN();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> LoadHotel() {
            var _rp = Share.Global.OptionLst.HotelLst.Get('A');

            var _hotelLst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = " " } };
            _hotelLst.AddRange(_rp?.wLst?.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }).OrderBy(item => item.Title));

            return _hotelLst;
        }

        private ObservableCollection<Option> LoadTravelAgency() {
            return CRM.Share.Global.OptionLst.TravelAgencyList.GetPrivatePlaneTicTravelAgencyLst(false);
        }

        private ObservableCollection<Option> LoadAirport() {
            return CRM.Share.Global.OptionLst.AirportLst.GetAirportLst(isIncludeTerminate: false);
        }

        private ObservableCollection<Option> LoadYN() {
            return new ObservableCollection<Option> {
                new Option { Title = "Yes", Key = "Y" },
                new Option { Title = "No", Key = "N" }
            };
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
                    GetBookingPrivatePlaneByBookingRidRp _ppRp = null;

                    await Task.Run(() => {
                        Parallel.Invoke(
                            () => _bookingRp = this.LoadBookingData(pBookingRid),
                            () => _ppRp = this.LoadPrivatePlaneData(pBookingRid));
                    });

                    if (!hasError)
                        hasError = this.LoadBookingDataCallback(_bookingRp);

                    if (!hasError)
                        hasError = this.LoadPrivatePlaneDataCallback(_ppRp);

                    // load eBooking、eBookingPrivatePlane，不再load其他數據
                    if (!hasError)
                        await this.LoadBookingRelatedData(pBookingRid, BookingPrivatePlaneResult.RowID);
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

        private GetBookingPrivatePlaneByBookingRidRp LoadPrivatePlaneData(long pBookingRid) {
            var _rt = new GetBookingPrivatePlaneByBookingRidRt() {
                pBookingRid = pBookingRid,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetBookingPrivatePlaneByBookingRid(_rt);
        }

        private bool LoadPrivatePlaneDataCallback(GetBookingPrivatePlaneByBookingRidRp _rp) {
            bool hasError = true;
            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        BookingPrivatePlaneResult = _rp.wLst.FirstOrDefault();
                        BookingPrivatePlaneResult.wHasWifi = BookingPrivatePlaneResult.wHasWifi?.Trim();// 呢兩個屬性結尾多一個空格，需要delete佐
                        BookingPrivatePlaneResult.wIsSmoking = BookingPrivatePlaneResult.wIsSmoking?.Trim();

                        this.__oldBookingStatus = BookingPrivatePlaneResult.wBookingStatus; // 唯一设置此值的地方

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
            GetVoucherByBookingRidRp _voucherRp = null;
            GetPassengerByBookingRidRp _passengerRp = null;
            GetAdditionalExpenseByBookingRidRp _addExpRp = null;
            GetPrivatePlaneRouteDtlLstRp _routeRp = null;

            await Task.Run(() => {
                Parallel.Invoke(
                    () => _voucherRp = this.LoadVoucherData(pBookingRid),
                    () => _passengerRp = this.LoadPassengerData(pBookingRid),
                    () => _addExpRp = this.LoadAdditionalExpenseData(pBookingRid),
                    () => _routeRp = this.LoadPrivatePlaneRouteData(pBookingPrivatePlaneRid));
            });

            this.LoadVoucherDataCallback(_voucherRp);
            this.LoadPassengerDataCallback(_passengerRp);
            this.LoadAdditionalExpenseDataCallback(_addExpRp);
            this.LoadPrivatePlaneRouteDataCallback(_routeRp);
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

            __oldVoucherLst = VoucherLst.Select(item => {
                var _voucher = new SeteVoucherResult();
                RollsMary.Share.Utils.CopyClassProperties(item, ref _voucher);
                return _voucher;
            }).ToList();
        }

        private GetPassengerByBookingRidRp LoadPassengerData(long pBookingRid) {
            var _rt = new GetPassengerByBookingRidRt() {
                pBookingRid = pBookingRid,
                pType = PASSENGER_TYPE.PRIVATE_PLANE,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetPassengerByBookingRid(_rt);
        }

        private void LoadPassengerDataCallback(GetPassengerByBookingRidRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                _rp.wLst.Foreach(item => item.wPersonRole = SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType == "PERSON_ROLE" && x.wCode == item.wPersonRole.Trim())?.wTitle);

                PassengerLst = new ObservableCollection<GetPassengerByBookingRidResult>(_rp.wLst);
            } else {
                PassengerLst = new ObservableCollection<GetPassengerByBookingRidResult>();
            }

            Quantity = PassengerLst.Count(item => item.wStatus == "A" && item.wPassengerBookingStatus != "DL");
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

        private GetPrivatePlaneRouteDtlLstRp LoadPrivatePlaneRouteData(long pBookingPrivatePlaneRid) {
            var _rt = new GetPrivatePlaneRouteDtlLstRt() {
                pStatus = 'A',
                pBookingPrivatePlaneRid = pBookingPrivatePlaneRid,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingPrivatePlaneRid <= 0 ? null : __repository.GetPrivatePlaneRouteDtlLst(_rt);
        }

        private void LoadPrivatePlaneRouteDataCallback(GetPrivatePlaneRouteDtlLstRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                SetPrivatePlaneRoute(_rp.wLst);
            } else
                InitialPrivatePlaneRoute();

            __oldPrivatePlaneRouteLst = PrivatePlaneRouteLst.Select(item => {
                var _route = new PrivatePlaneRouteModel();
                RollsMary.Share.Utils.CopyClassProperties(item, ref _route);
                return _route;
            }).ToList();
        }

        private void SetPrivatePlaneRoute(GetPrivatePlaneRouteDtlLstResult[] list) {
            var _lst = new List<PrivatePlaneRouteModel>();
            var _airportLst = CRM.Share.Global.OptionLst.AirportLst.GetAirportLst(true);

            foreach (var item in list) {
                var _route = new PrivatePlaneRouteModel();
                _route.PrivatePlaneRoute = item;

                _route.IsVisibleDeleteBtn = _lst.Count > 1;
                _route.City = CityLst.FirstOrDefault(x => x.Key == item.wCityCd);
                _route.ArrivalDateTime = item.ArrivalDateTime.TryParse<DateTime>(item.wArrivalDt);
                _route.DepartureDateTime = item.DepartureDateTime.TryParse<DateTime>(item.wTakeOffDt);
                _route.DepartureAirport = _airportLst.FirstOrDefault(x => x.Key == item.wDepartureAirportRid.ToString());
                _route.ArrivalAirport = _airportLst.FirstOrDefault(x => x.Key == item.wArrivalAirportRid.ToString());
                _route.IsEnableReturnBtn = BookingPrivatePlaneResult.wBookingType == BookingFlightType.ROUND.ToString() ? false : _lst.Count >= 1;


                _lst.Add(_route);
            }

            PrivatePlaneRouteLst = new ObservableCollection<PrivatePlaneRouteModel>(_lst.OrderBy(x => x.PrivatePlaneRoute.wLine));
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

                    var _rt = new ActionBookingPrivatePlaneRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bNonceToken = __nonceGuid,
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };

                    _rt.pBookingResult = this.SetBookingResult(BookingPrivatePlaneResult.wBookingStatus, pUpdBy);
                    _rt.pBookingPrivatePlaneResult = this.SetBookingPrivatePlaneResult(BookingPrivatePlaneResult.wBookingStatus, pUpdBy);
                    _rt.pPrivatePlaneRouteLst = this.SetPrivatePlaneRouteResult(pUpdBy);
                    _rt.pPassengerLst = this.SetPassengerResult(BookingPrivatePlaneResult.wBookingStatus, pUpdBy);
                    _rt.pPassengerTravelDocLst = this.SetPassengerTravelDocResult(pUpdBy);
                    _rt.pVoucherLst = this.SetVoucherResult(BookingPrivatePlaneResult.wBookingStatus, pUpdBy);
                    //获取扣數櫃台的貨幣
                    _rt.pBookingPrivatePlaneResult.wCurrCode = this.GetDebitCounterCurrrCode(BookingResult.wDebitCounterRid);

                    //datime 转string 转到WCF 解决时区
                    _rt.pBookingResult.wCancelDate = _rt.pBookingResult.wCancelDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                    _rt.pBookingResult.wDepositDebitDate = _rt.pBookingResult.wDepositDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                    _rt.pBookingResult.wCancelDebitDate = _rt.pBookingResult.wCancelDebitDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                    _rt.pBookingResult.wDebitDate = _rt.pBookingResult.wDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                    _rt.pBookingResult.wExpDateTime = _rt.pBookingResult.wExpDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                    _rt.pPrivatePlaneRouteLst?.Foreach(item => {
                        item.DepartureDateTime = item.wTakeOffDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);//DepartureDateTime
                        item.ArrivalDateTime = item.wArrivalDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);//DepartureDateTime
                    });

                    SetDefualtValue(_rt);

                    var _rp = await Task.Run(() => __repository.ActionBookingPrivatePlane(_rt, BookingPrivatePlaneResult.wBookingRid, ParamIn.bActionType));
                    if (_rp.msg != "OK") {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgBookingDetailsCaption, ParamIn.bActionType.ToString(), _rp.msg));
                    } else {
                        hasError = false;

                        var pBookingRid = _rp.pBookingRid;

                        if (pBookingRid > 0) {
                            IsInitState = true;

                            await this.LoadData(pBookingRid);
                            await UpdateBookingData();

                            PaymentMethod = BookingPrivatePlaneResult.wPaymentMethod;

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
                            this.KeepOldBookingPrivatePlaneResult();

                            ParamIn.bActionType = ActionType.UPDATE;

                            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete && new[] { "P", "A", "I" }.Contains(BookingPrivatePlaneResult.wBookingStatus));

                            ShowMessage(DialogType.Information, Lang.booking_Show_Save_Success);

                            this.IsInitState = false;
                            this.IsDirty = false;

                            // Send SMS
                            if (ParamIn.bActionType == ActionType.UPDATE &&
                                 (__isChangingOrder ||
                                 (__originalBookingStatus != BookingPrivatePlaneResult.wBookingStatus &&
                                 (BookingPrivatePlaneResult.wBookingStatus == "C" || BookingPrivatePlaneResult.wBookingStatus == "RF" || BookingPrivatePlaneResult.wBookingStatus == "CO")))) {
                                string _smsTemplateType = "";

                                if (__isChangingOrder && BookingPrivatePlaneResult.wBookingStatus == "C") {
                                    _smsTemplateType = SMSTemplateType.SMS_CRM_PRIVATEPLANEBOOKING_UPDATE;//改票
                                } else if (BookingPrivatePlaneResult.wBookingStatus == "C")
                                    _smsTemplateType = SMSTemplateType.SMS_CRM_PRIVATEPLANEBOOKING;
                                else if (BookingPrivatePlaneResult.wBookingStatus == "RF") {
                                    _smsTemplateType = SMSTemplateType.SMS_CRM_PRIVATEPLANEBOOKING_CANCEL;
                                } else if (BookingPrivatePlaneResult.wBookingStatus == "CO") {
                                    _smsTemplateType = SMSTemplateType.SMS_CRM_PRIVATEPLANEBOOKING_UPDATE;
                                }

                                try {
                                    CreatePopup(typeof(PopupCRMSMSPreviewView), string.Empty, new ModelBase() {
                                        bPageActionType = _smsTemplateType,
                                        bRowID = pBookingRid,
                                        bRefNo = "SMS_CRM_PRIVATEPLANEBOOKING",
                                        bGuid = string.IsNullOrWhiteSpace(__chargeGuid) ? __nonceGuid : __chargeGuid
                                    }, true);

                                    __chargeGuid = "";
                                    __originalBookingStatus = BookingPrivatePlaneResult.wBookingStatus;
                                } catch (Exception e) {
                                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), e.Message));
                                }
                            }

                            __isChangingOrder = false;
                        }
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgBookingDetailsCaption, ParamIn.bActionType.ToString(), e.Message));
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
                wBookingType = PASSENGER_TYPE.PRIVATE_PLANE,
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

        private GetBookingPrivatePlaneResult SetBookingPrivatePlaneResult(string pBookingStatus, long pUpdBy) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            return new GetBookingPrivatePlaneResult {
                RowID = BookingPrivatePlaneResult.RowID,
                wBookingRid = BookingPrivatePlaneResult.wBookingRid,
                wBookingNo = BookingPrivatePlaneResult.wBookingNo.IsNull(string.Empty),
                wBookingType = SelectedFlightType.IsNull(string.Empty),
                wExtraFee = AdditionalFee,
                wTotalAmt = TotalAmount,
                wTotalCost = BookingPrivatePlaneResult.wTotalCost,
                wExpAmt = BookingPrivatePlaneResult.wExpAmt,
                wConfirmPassengerNo = Quantity.ToString(),
                wChangeOrderCount = BookingPrivatePlaneResult.wChangeOrderCount,
                wNoOfServiceStaff = BookingPrivatePlaneResult.wNoOfServiceStaff,
                wHasWifi = BookingPrivatePlaneResult.wHasWifi == "Y" ? "Y" : "N",
                wIsSmoking = BookingPrivatePlaneResult.wIsSmoking == "Y" ? "Y" : "N",
                wIsUseBlackCard = BookingPrivatePlaneResult.wIsUseBlackCard == 'Y' ? 'Y' : 'N',
                wSupplier = SelectedSupplierType.IsNull(string.Empty),
                wHotelRid = SelectedSupplierType == "HO" ? BookingPrivatePlaneResult.wHotelRid : default(long?),
                wTravelAgencyRid = SelectedSupplierType == "TA" ? BookingPrivatePlaneResult.wTravelAgencyRid : default(long?),
                wSeatNo = string.Empty,
                wPaymentMethod = PaymentMethod.IsNull(string.Empty),
                wServiceLang = ServiceLangText.IsNull(string.Empty),
                wCancelDt = UcDebitDateVM.wCancelDate.GetValueOrDefault(),
                wCancelReason = UcDebitDateVM.wCancelReason.IsNull(string.Empty),
                wOrderNo = BookingPrivatePlaneResult.wOrderNo.IsNull(string.Empty),
                wReceiptNo = BookingPrivatePlaneResult.wReceiptNo.IsNull(string.Empty),
                wPlaneModel = BookingPrivatePlaneResult.wPlaneModel.IsNull(string.Empty),
                wRemark = BookingPrivatePlaneResult.wRemark.IsNull(string.Empty),
                wUnqualifiedRid = BookingPrivatePlaneResult.wUnqualifiedRid,
                wBookingStatus = pBookingStatus,
                wOldBookingStatus = this.__oldBookingStatus, // 返回此值用来判断订单是否被其他用户做了状态转换操作（确认消费等）
                wCrtBy = BookingPrivatePlaneResult.RowID > 0 ? BookingPrivatePlaneResult.wCrtBy : pUpdBy,
                wCrtDt = BookingPrivatePlaneResult.RowID > 0 ? BookingPrivatePlaneResult.wCrtDt : RollsMary.Share.Utils.Now,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
                wStatus = 'A'
            };
        }

        private SetPrivatePlaneRouteDtlResult[] SetPrivatePlaneRouteResult(long pUpdBy) {
            var _routeLst = this.PrivatePlaneRouteLst.Select(item => new SetPrivatePlaneRouteDtlResult {
                RowID = item.PrivatePlaneRoute.RowID,
                wBookingPrivatePlaneRid = BookingPrivatePlaneResult.RowID,
                wLine = item.PrivatePlaneRoute.wLine,
                wArrivalAirportRid = item.PrivatePlaneRoute.wArrivalAirportRid,
                wDepartureAirportRid = item.PrivatePlaneRoute.wDepartureAirportRid,
                wArrivalDt = item.ArrivalDateTime,
                wTakeOffDt = item.DepartureDateTime,
                wCityCd = item.PrivatePlaneRoute.wCityCd,
                wIsReturn = item.PrivatePlaneRoute.wIsReturn == 'Y' ? 'Y' : 'N',
                wIsDestination = item.PrivatePlaneRoute.wIsDestination == 'Y' ? 'Y' : 'N',
                RecordState = item.PrivatePlaneRoute.RowID > 0 ? "U" : "I",
                wCrtBy = pUpdBy,
                wCrtDt = RollsMary.Share.Utils.Now,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
                wStatus = 'A'
            }).ToArray();

            // 重新排一下序，否則可能會有間隔或者重複（bug. AddPrivatePlaneRoute有說明）
            var _wLine = 1;
            _routeLst.OrderBy(item => item.wLine).Foreach(item => item.wLine = _wLine++);

            return _routeLst;
        }

        private GetPassengerDetailsResult[] SetPassengerResult(string pBookingStatus, long pUpdBy) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            var _passengerLst = this.PassengerLst.Select(item => new GetPassengerDetailsResult {
                RowID = item.RowID,
                wBookingRid = BookingPrivatePlaneResult.wBookingRid,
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

            }).ToArray();

            // 如果大单状态是 完成  小单的状态 也要变为 完成
            // 如果大单状态是 取消、退款、不達標  小单的状态 也要变为 取消
            var _passengerBookingStatus = new[] { "CL", "RF", "UQ" }.Contains(pBookingStatus) ? "CL" : pBookingStatus;
            _passengerLst.Where(item => item.wStatus == "A").Foreach(item => item.wPassengerBookingStatus = _passengerBookingStatus);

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

        public void SetDefualtValue(ActionBookingPrivatePlaneRt rt) {
            string _bookingStatus = rt.pBookingPrivatePlaneResult.wBookingStatus.IsNull("P");
            if (_bookingStatus == "P" || _bookingStatus == "CL" || _bookingStatus == "RF" || _bookingStatus == "UQ") {
                rt.pBookingResult.wReqDepartment = rt.pBookingResult.wReqDepartment.IsNull("0");
                rt.pBookingPrivatePlaneResult.wPaymentMethod = rt.pBookingPrivatePlaneResult.wPaymentMethod.IsNull("DA");
                rt.pBookingPrivatePlaneResult.wBookingType = rt.pBookingPrivatePlaneResult.wBookingType.IsNull("ONEWAY");
                rt.pPrivatePlaneRouteLst?.Foreach(item => item.wCityCd = item.wCityCd.IsNull(string.Empty));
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

                var _result = __oldBookingPrivatePlaneResult;

                var _rt = new ActionBookingPrivatePlaneRt {
                    bActionType = 'D',
                    bNonceToken = __nonceGuid,
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };
                _rt.pBookingResult = SetBookingResult(_result, _wUpdBy);
                _rt.pBookingPrivatePlaneResult = SetBookingPrivatePlaneResult(_result, _wUpdBy);
                _rt.pVoucherLst = null; // 傳空值，刪除所有使用的消費券

                var _rp = await Task.Run(() => __repository.ActionBookingPrivatePlane(_rt, _result.wBookingRid, ActionType.DELETE));
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Private Plane Delete", _rp.msg));
                } else {
                    hasError = false;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Private Plane Delete", e.Message));
            } finally {
                this.IsBusy = false;
            }

            return hasError;
        }

        private SetBookingResult SetBookingResult(GetBookingPrivatePlaneByBookingRidResult result, long pUpdBy) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRid,
                wCancelBy = pUpdBy,
                wUpdBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetBookingPrivatePlaneResult SetBookingPrivatePlaneResult(GetBookingPrivatePlaneByBookingRidResult result, long pUpdBy) {
            return result == null ? null : new GetBookingPrivatePlaneResult {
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
            if (BookingResult.RowID <= 0 || BookingPrivatePlaneResult.wBookingRid <= 0) {
                ShowMessage(DialogType.Caution, Lang.global_SaveBookingDetailsFirst);
            } else {
                Before_CloseCommand();
                base.Run_CloseCommand();

                var actionBooking = new ActionBookingPrivatePlaneRt { bIp = LoginInfo.wCurrentIp };
                actionBooking.pBookingResult = this.SetBookingResult("P", 0);
                actionBooking.pBookingPrivatePlaneResult = this.SetBookingPrivatePlaneResult("P", 0);

                ModelBase _param = new ModelBase() { bData = actionBooking, bActionType = ActionType.COPY, bFunctionCd = ViewModelCode.PRIVATEPLANETICKETBOOKINGLST, bRowID = ParamIn.bRowID };
                CreatePopup(typeof(BookingPrivatePlaneDtlView), string.Empty, _param, true, _param.bActionType);
            }
        }
        #endregion

        #region CashTransfer
        private async void AddCashTransfer() {
            if (__oldBookingPrivatePlaneResult.wPaymentMethod == PaymentMethod &&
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
                    BookingPrivatePlaneResult.wReceiptNo = string.Join(",", UcCashTransferVM.CashTransferLst_UserControlData.Select(item => item.wRefNo));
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

            UcCashTransferVM.BookingRid = BookingResult.RowID;
            await UcCashTransferVM.LoadData();
        }

        private async void OpenRelatedCashTransfer() {
            if (BookingResult.RowID > 0) {
                var _result = new GetCashTransferByBookingResult() { wOutAgentCodeIn = BookingResult.wDebitAgentCodeIn, wCrtDt = BookingResult.wDebitDt };
                ModelBase _param = new ModelBase() { bData = _result, bFunctionCd = FunctionCd, bRowID = BookingResult.RowID, bRefNo = "" };
                CreatePopup(typeof(UcRelatedCashTransferView), string.Empty, _param, true);

                if (!string.IsNullOrEmpty(_param.bRefNo) && BookingPrivatePlaneResult.wReceiptNo != _param.bRefNo)
                    BookingPrivatePlaneResult.wReceiptNo = _param.bRefNo;

                UcCashTransferVM.BookingRid = BookingResult.RowID;
                await UcCashTransferVM.LoadData();
            } else {
                ShowMessage(DialogType.Information, Lang.global_SaveBookingDetailsFirst);
            }
        }
        #endregion

        #region AdditonalExpense
        private void AddAdditonalExpense() {
            this.AddAdditonalExpense(false);
        }

        // isChangeOrder是否發票手續費
        private async void AddAdditonalExpense(bool isChangeOrder) {
            if (BookingPrivatePlaneResult.RowID <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_SaveBookingDetailsFirst, string.Concat(Lang.wBookingPrivatePlane)));
            } else {
                var _additionalExpensesDetails = new AdditionalExpensesDetails();
                _additionalExpensesDetails.wExpenseSubtype = isChangeOrder ? 10000000010012 : 0;
                _additionalExpensesDetails.pAdditionalExpensesServiceCounter = Utils.SetAdditionalExpensesServiceCounter(UcStrCounterAndAccountVM, UcDebitDateVM, UcTravelPackageVM.wEventCodeRid);

                ModelBase _param = new ModelBase() { bData = _additionalExpensesDetails, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "AdditionalExpenseDetails";
                _param.bRowID = BookingResult.RowID;
                _param.bMsg = "Private Plane";
                CreatePopup(typeof(AdditionalExpensesInfoDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                if (_param.bPageActionType.Equals("AdditionalExpenseDetails") && !string.IsNullOrWhiteSpace(_param.bGuid))
                    __chargeGuid = _param.bGuid;

                //when save, it will change to update
                if (_param.bActionType == ActionType.UPDATE) {
                    //其他消費保存后就不能再點擊完成鍵
                    Set_CommandEnable(CommandLst.Ext4Command, false);
                }

                this.LoadAdditionalExpenseDataCallback(await Task.Run(() => LoadAdditionalExpenseData(BookingPrivatePlaneResult.wBookingRid)));
            }
        }

        private async void EditAdditonalExpense(object pRecord) {
            var _result = pRecord as AdditionalExpensesDetails;

            ModelBase _param = new ModelBase() { bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bPageActionType = "AdditionalExpenseDetails";
            _param.bRowID = _result.wBookingRefRid;
            _param.bMsg = "Private Plane";
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), string.Empty, _param, true, ActionType.UPDATE, true, false);

            this.LoadAdditionalExpenseDataCallback(await Task.Run(() => LoadAdditionalExpenseData(BookingPrivatePlaneResult.wBookingRid)));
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
                    this.LoadAdditionalExpenseDataCallback(await Task.Run(() => LoadAdditionalExpenseData(BookingPrivatePlaneResult.wBookingRid)));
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
                AdditionalFee = _lst.Sum(item => item.wTotalAmt);
            } else {
                AdditionalFee = 0;
            }
        }

        // 未完成其他消费数量
        private void ShowAddionalExpInProgressMsg(bool pDisplayMsg = false) {
            var _unCompletedCount = UcAdditionalExpensesLstVM?.AdditionalExpensesList?.Count(x => x.wBookingStatus == "P");
            if (_unCompletedCount > 0) {
                if (pDisplayMsg && BookingPrivatePlaneResult.wBookingStatus == "C")
                    ShowMessage(DialogType.Information, string.Format(Lang.Msg_AdditionalExpensesInInProgress, _unCompletedCount));
                else
                    AddionalExpInProgressMsg = string.Format(Lang.Msg_AdditionalExpensesInInProgress, _unCompletedCount);
            } else
                AddionalExpInProgressMsg = string.Empty;
        }
        #endregion

        #region Passenger
        private void AddPassenger() {
            if (BookingResult.RowID > 0 && BookingPrivatePlaneResult.wBookingRid > 0) {
                UcPassengerInfoModel _passenger = SetPassengerDetails(null);
                _passenger.wPassengerSeqNo = (PassengerLst.Max(x => x.wPassengerSeqNo) ?? 0) + 1;
                _passenger.ReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested.TryParse<long>();

                ModelBase _param = new ModelBase() { bData = new UcPassengerInfoModel(), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bData = _passenger;
                _param.bMsg = BookingType.PRIVATEPLANE.ToString();
                _param.bPageActionType = "AddPassengerInfoPageGridDetails";
                CreatePopup(typeof(UcPassengerInfoView), string.Empty, _param, true, ActionType.INSERT, true, false);

                if (_param.bPageActionType.Equals("AddPassengerInfoPageGridDetails") && _param.bData != null) {
                    SetPassengerLst(_param);
                }
            } else {
                ShowMessage(DialogType.Caution, Lang.global_SaveBookingDetailsFirst);
            }
        }

        private void EditPassenger(GetPassengerByBookingRidResult result) {
            ModelBase _param = new ModelBase() { bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bRowID = result.wPersonRid;
            _param.bData = SetPassengerDetails(result);
            _param.bMsg = BookingType.PRIVATEPLANE.ToString();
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

            _passenger.BookingType = BookingType.PRIVATEPLANE;
            _passenger.wDebitDt = UcDebitDateVM.wDebitDate;
            _passenger.wExpDt = UcDebitDateVM.wExpenseDateTime;
            _passenger.BookingRid = BookingPrivatePlaneResult.wBookingRid;
            _passenger.BookingStatus = BookingPrivatePlaneResult.wBookingStatus;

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

                _passenger.GetPassengerDetailsResult.wType = PASSENGER_TYPE.PRIVATE_PLANE;
                _passenger.GetPassengerDetailsResult.wBookingRid = BookingPrivatePlaneResult.wBookingRid;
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

                this.UpdatePassengerStatus(BookingPrivatePlaneResult.wBookingStatus);

                RefundBookingByPassengerBookingStatus();
            }
        }

        private void DeletePassenger(GetPassengerByBookingRidResult result) {
            Check_ActionCodeProcess("DELPASSENGER", new ModelBase() { bData = result }, "PRIVATEPLANETICKETBOOKINGDTL");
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

            Quantity = PassengerLst.Count(item => item.wStatus == "A" && item.wPassengerBookingStatus != "DL");
        }


        private void RefundBookingByPassengerBookingStatus() {
            if (PassengerLst.Count(x => x.wStatus == "A") > 0 && PassengerLst.Count(x => x.wStatus == "A") == PassengerLst.Count(x => x.wStatus == "A" && x.wPassengerBookingStatus == "RF")) {
                RefundActions();
            }
        }
        #endregion

        #region Voucher
        private void AddVoucher() {
            if (BookingResult.RowID > 0 && BookingPrivatePlaneResult.wBookingRid > 0) {
                ModelBase _param = new ModelBase();
                _param.bFunctionCd = ViewModelCode.VOUCHERLST;
                _param.bData = Utils.GeTempUsedVoucherNo(VoucherLst, UcAdditionalExpensesLstVM);
                CreatePopup(typeof(eVoucherLstView), string.Empty, _param, true);

                AddVoucherLst(_param);
            } else {
                ShowMessage(DialogType.Caution, Lang.global_SaveBookingDetailsFirst);
            }
        }

        private void AddVoucherLst(ModelBase pRtn) {
            var _lst = pRtn.bData as List<GetVoucherResult>;

            if (_lst?.Count > 0) {
                foreach (var item in _lst) {
                    var _voucher = new SeteVoucherResult {
                        wVoucherRid = item.RowID,
                        wBookingRid = BookingPrivatePlaneResult.wBookingRid,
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

        #region Private Plane Route
        public void SetDestination(PrivatePlaneRouteModel route) {
            this.PrivatePlaneRouteLst?.Where(item => item != route).Foreach(item => item.PrivatePlaneRoute.wIsDestination = 'N');
        }

        private void AddPrivatePlaneRoute() {
            var _route = new PrivatePlaneRouteModel() {
                IsEnableReturnBtn = PrivatePlaneRouteLst.Count > 1,
                IsVisibleDeleteBtn = PrivatePlaneRouteLst.Count > 1,
                PrivatePlaneRoute = new GetPrivatePlaneRouteDtlLstResult() {
                    // wLine = PrivatePlaneRouteLst.Count + 1, // 這種方法會有問題，如果有4程，把第3和刪掉，然後再加一程，那麼會有程是wLine=4
                    wLine = (PrivatePlaneRouteLst.Max(item => (int?)item.PrivatePlaneRoute.wLine) ?? 0) + 1,
                    wIsReturn = 'N',
                    wIsDestination = 'Y',
                    wStatus = 'A'
                }
            };

            PrivatePlaneRouteLst.Add(_route);

            this.SetDestination(_route);
        }

        private void DeletePrivatePlaneRoute(PrivatePlaneRouteModel route) {
            PrivatePlaneRouteLst.Remove(route);
        }

        private void InitialPrivatePlaneRoute() {
            this.PrivatePlaneRouteLst = new ObservableCollection<PrivatePlaneRouteModel> {
                new PrivatePlaneRouteModel {
                PrivatePlaneRoute = new GetPrivatePlaneRouteDtlLstResult() { wLine = 1, wIsReturn = 'N', wIsDestination = 'Y' },
                ArrivalAirport = new Option(),
                DepartureAirport = new Option(),
                City = new Option(),
                DepartureDateTime = DateTime.Now,
                ArrivalDateTime = DateTime.Now
            }
            };
        }

        private void SetPrivatePlaneRoute() {
            if (!this.IsInitState) {
                var _flightType = BookingFlightType.None;
                Enum.TryParse(SelectedFlightType, out _flightType);

                switch (_flightType) {
                    case BookingFlightType.ROUND: {
                            IsVisibileAddFlightBtn = false;

                            if (PrivatePlaneRouteLst.Count <= 0) {
                                this.InitialPrivatePlaneRoute();
                            }

                            var _routeLst = new ObservableCollection<PrivatePlaneRouteModel>();
                            foreach (var item in PrivatePlaneRouteLst) {
                                var _route = item;
                                _route.IsEnableReturnBtn = false;
                                _route.IsVisibleDeleteBtn = false;

                                _route.PrivatePlaneRoute.wLine = _routeLst.Count + 1;
                                _route.PrivatePlaneRoute.wIsReturn = _routeLst.Count == 1 ? 'Y' : 'N';
                                _route.PrivatePlaneRoute.wCityCd = (item.City?.Key).IsNull(string.Empty);
                                _route.PrivatePlaneRoute.wArrivalAirportRid = (item.ArrivalAirport?.Key).TryParse<long>();
                                _route.PrivatePlaneRoute.wDepartureAirportRid = (item.DepartureAirport?.Key).TryParse<long>();

                                _route.City = CityLst.FirstOrDefault(x => x.Key == item.PrivatePlaneRoute.wCityCd);
                                _route.DepartureAirport = AirportLst.FirstOrDefault(x => x.Key == item.PrivatePlaneRoute.wDepartureAirportRid.ToString());
                                _route.ArrivalAirport = AirportLst.FirstOrDefault(x => x.Key == item.PrivatePlaneRoute.wArrivalAirportRid.ToString());

                                _routeLst.Add(_route);

                                if (_routeLst.Count == 2)
                                    break;
                            }

                            if (_routeLst.Count < 2) {
                                _routeLst.Add(new PrivatePlaneRouteModel {
                                    IsVisibleDeleteBtn = false,
                                    IsEnableReturnBtn = false,
                                    PrivatePlaneRoute = new GetPrivatePlaneRouteDtlLstResult {
                                        wIsReturn = 'Y',
                                        wLine = 2
                                    }
                                });
                            }

                            PrivatePlaneRouteLst = _routeLst;
                        }
                        break;
                    case BookingFlightType.MULTI: {
                            IsVisibileAddFlightBtn = true;

                            if (PrivatePlaneRouteLst.Count <= 0) {
                                this.InitialPrivatePlaneRoute();
                            }

                            var _routeLst = new ObservableCollection<PrivatePlaneRouteModel>();
                            foreach (var item in PrivatePlaneRouteLst) {
                                var _route = item;
                                _route.IsEnableReturnBtn = _routeLst.Count >= 1;
                                _route.IsVisibleDeleteBtn = _routeLst.Count > 1;

                                _route.PrivatePlaneRoute.wLine = _routeLst.Count + 1;
                                _route.PrivatePlaneRoute.wIsReturn = 'N';
                                _route.PrivatePlaneRoute.wCityCd = (item.City?.Key).IsNull(string.Empty);
                                _route.PrivatePlaneRoute.wArrivalAirportRid = (item.ArrivalAirport?.Key).TryParse<long>();
                                _route.PrivatePlaneRoute.wDepartureAirportRid = (item.DepartureAirport?.Key).TryParse<long>();

                                _route.DepartureAirport = AirportLst.FirstOrDefault(x => x.Key == item.PrivatePlaneRoute.wDepartureAirportRid.ToString());
                                _route.ArrivalAirport = AirportLst.FirstOrDefault(x => x.Key == item.PrivatePlaneRoute.wArrivalAirportRid.ToString());
                                _route.City = CityLst.FirstOrDefault(x => x.Key == item.PrivatePlaneRoute.wCityCd);

                                _routeLst.Add(_route);
                            }

                            if (PrivatePlaneRouteLst.Count < 2) {
                                _routeLst.Add(new PrivatePlaneRouteModel {
                                    IsVisibleDeleteBtn = false,
                                    IsEnableReturnBtn = true,
                                    PrivatePlaneRoute = new GetPrivatePlaneRouteDtlLstResult {
                                        wIsReturn = 'N',
                                        wLine = 2
                                    }
                                });
                            }

                            PrivatePlaneRouteLst = _routeLst;
                        }
                        break;
                    case BookingFlightType.ONEWAY: {
                            IsVisibileAddFlightBtn = false;

                            if (PrivatePlaneRouteLst.Count <= 0) {
                                this.InitialPrivatePlaneRoute();
                            }

                            var _route = PrivatePlaneRouteLst.First();

                            _route.IsEnableReturnBtn = false;
                            _route.IsVisibleDeleteBtn = false;

                            _route.PrivatePlaneRoute.wLine = 1;
                            _route.PrivatePlaneRoute.wIsReturn = 'N';
                            _route.PrivatePlaneRoute.wCityCd = (_route.City?.Key).IsNull(string.Empty);
                            _route.PrivatePlaneRoute.wArrivalAirportRid = (_route.ArrivalAirport?.Key).TryParse<long>();
                            _route.PrivatePlaneRoute.wDepartureAirportRid = (_route.DepartureAirport?.Key).TryParse<long>();

                            _route.DepartureAirport = AirportLst.FirstOrDefault(x => x.Key == _route.PrivatePlaneRoute.wDepartureAirportRid.ToString());
                            _route.ArrivalAirport = AirportLst.FirstOrDefault(x => x.Key == _route.PrivatePlaneRoute.wArrivalAirportRid.ToString());
                            _route.City = CityLst.FirstOrDefault(x => x.Key == _route.PrivatePlaneRoute.wCityCd);


                            PrivatePlaneRouteLst = new ObservableCollection<PrivatePlaneRouteModel>() { _route };
                        }
                        break;
                }

                PrivatePlaneRouteLst.Foreach(item => item.PrivatePlaneRoute.wIsDestination = 'N');
                var _rout = PrivatePlaneRouteLst.Where(item => item.PrivatePlaneRoute.wIsReturn == 'N').OrderBy(item => item.PrivatePlaneRoute.wLine).LastOrDefault();
                if (_rout != null)
                    _rout.PrivatePlaneRoute.wIsDestination = 'Y';
            }
        }

        private void PrivatePlaneRouteLst_CollectionChanged(object sender, System.Collections.Specialized.NotifyCollectionChangedEventArgs e) {
            if (PrivatePlaneRouteLst.Count(item => item.PrivatePlaneRoute.wIsDestination == 'Y') == 0) {
                var _route = PrivatePlaneRouteLst.Where(item => item.PrivatePlaneRoute.wIsReturn != 'Y').OrderBy(item => item.PrivatePlaneRoute.wLine).LastOrDefault();
                if (_route != null)
                    _route.PrivatePlaneRoute.wIsDestination = 'Y';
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
                case "PR":
                    BookingPrivatePlaneResult.wExpAmt = TotalAmount;
                    break;
                case "GC": //Gifts from company
                    BookingPrivatePlaneResult.wExpAmt = TotalAmount;
                    break;
                default:
                    BookingPrivatePlaneResult.wExpAmt = 0;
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
            UcDebitDateVM.Status = BookingPrivatePlaneResult.wBookingStatus;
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

        private void UpdateBookingPrivatePlaneData() {
            if (!string.IsNullOrWhiteSpace(BookingPrivatePlaneResult.wSupplier)) {
                if (BookingPrivatePlaneResult.wSupplier.ToUpper().Trim() == "HOTEL" || BookingPrivatePlaneResult.wSupplier.ToUpper().Trim() == "HO") {
                    SelectedSupplierType = "HO";
                    SupplierType = SupplierTypeLst?.FirstOrDefault(item => item.Key == SelectedSupplierType);
                } else if (BookingPrivatePlaneResult.wSupplier.ToUpper().Trim() == "TRAVEL" || BookingPrivatePlaneResult.wSupplier.ToUpper().Trim() == "TA") {
                    SelectedSupplierType = "TA";
                    SupplierType = SupplierTypeLst?.FirstOrDefault(item => item.Key == SelectedSupplierType);
                } else {
                    SelectedSupplierType = BookingPrivatePlaneResult.wSupplier;
                    SupplierType = SupplierTypeLst?.FirstOrDefault(item => item.Key == SelectedSupplierType);
                }
            }

            Quantity = BookingPrivatePlaneResult.wConfirmPassengerNo.TryParse<int>();
            ServiceLangText = BookingPrivatePlaneResult.wServiceLang.IsNull(string.Empty);
            PaymentMethod = BookingPrivatePlaneResult.wPaymentMethod;
            TotalAmount = BookingPrivatePlaneResult.wTotalAmt;
            SelectedFlightType = BookingPrivatePlaneResult.wBookingType;
            IsVisibileAddFlightBtn = SelectedFlightType == Share.Global.Constants.BookingFlightType.MULTI.ToString();

            UcDebitDateVM.UcUpdatedbyVM.IsShow = true;
            UcDebitDateVM.UcUpdatedbyVM.wUpdByCName = BookingPrivatePlaneResult.wUpdByCName;
            UcDebitDateVM.UcUpdatedbyVM.wUpdDt = BookingPrivatePlaneResult.wUpdDt;
            UcDebitDateVM.UcUpdatedbyVM.wCreateDate = BookingPrivatePlaneResult.wCrtDt;
            UcDebitDateVM.UcUpdatedbyVM.wCreatedByCName = BookingPrivatePlaneResult.wCreatedByCName;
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

        private void UpdateBookingPrivatePlaneDataByCopy(GetBookingPrivatePlaneResult pBookingPrivatePlaneResult) {
            if (!string.IsNullOrEmpty(pBookingPrivatePlaneResult.wSupplier)) {
                if (pBookingPrivatePlaneResult.wSupplier.ToUpper().Trim() == "HOTEL" || pBookingPrivatePlaneResult.wSupplier.ToUpper().Trim() == "HO") {
                    SelectedSupplierType = "HO";
                    BookingPrivatePlaneResult.wHotelRid = pBookingPrivatePlaneResult.wHotelRid;
                    SupplierType = SupplierTypeLst?.FirstOrDefault(item => item.Key == SelectedSupplierType);
                } else {
                    SelectedSupplierType = "TA";
                    BookingPrivatePlaneResult.wTravelAgencyRid = pBookingPrivatePlaneResult.wTravelAgencyRid;
                    SupplierType = SupplierTypeLst?.FirstOrDefault(item => item.Key == SelectedSupplierType);
                }
            }

            Quantity = pBookingPrivatePlaneResult.wConfirmPassengerNo.TryParse<int>(0);
            ServiceLangText = pBookingPrivatePlaneResult.wServiceLang.IsNull(string.Empty);
            PaymentMethod = pBookingPrivatePlaneResult.wPaymentMethod;
            TotalAmount = pBookingPrivatePlaneResult.wTotalAmt;

            BookingPrivatePlaneResult.wSeatNo = pBookingPrivatePlaneResult.wSeatNo;
            BookingPrivatePlaneResult.wOrderNo = pBookingPrivatePlaneResult.wOrderNo;
            BookingPrivatePlaneResult.wReceiptNo = pBookingPrivatePlaneResult.wReceiptNo;
            BookingPrivatePlaneResult.wPlaneModel = pBookingPrivatePlaneResult.wPlaneModel;
            BookingPrivatePlaneResult.wIsSmoking = pBookingPrivatePlaneResult.wIsSmoking.IsNull("N");
            BookingPrivatePlaneResult.wHasWifi = pBookingPrivatePlaneResult.wHasWifi.IsNull("N");
            BookingPrivatePlaneResult.wServiceLang = pBookingPrivatePlaneResult.wServiceLang;
            BookingPrivatePlaneResult.wNoOfServiceStaff = pBookingPrivatePlaneResult.wNoOfServiceStaff;
            BookingPrivatePlaneResult.wExpAmt = pBookingPrivatePlaneResult.wExpAmt;
            BookingPrivatePlaneResult.wCurrCode = pBookingPrivatePlaneResult.wCurrCode;
            BookingPrivatePlaneResult.wExtraFee = pBookingPrivatePlaneResult.wExtraFee;
            BookingPrivatePlaneResult.wConfirmPassengerNo = pBookingPrivatePlaneResult.wConfirmPassengerNo;
            BookingPrivatePlaneResult.wRemark = pBookingPrivatePlaneResult.wRemark;
            BookingPrivatePlaneResult.wChangeOrderCount = pBookingPrivatePlaneResult.wChangeOrderCount;
            BookingPrivatePlaneResult.wIsUseBlackCard = pBookingPrivatePlaneResult.wIsUseBlackCard;
            BookingPrivatePlaneResult.wTotalCost = pBookingPrivatePlaneResult.wTotalCost;
            BookingPrivatePlaneResult.wBookingNo = pBookingPrivatePlaneResult.wBookingNo;
            BookingPrivatePlaneResult.wBookingStatus = "P";
            BookingPrivatePlaneResult.wPaymentMethod = pBookingPrivatePlaneResult.wPaymentMethod;
        }

        private async Task UpdatePrivatePlaneRouteByCopy(long pBookingPrivatePlaneRid) {
            if (SelectedFlightType == Share.Global.Constants.BookingFlightType.MULTI.ToString())
                IsVisibileAddFlightBtn = true;

            var _rp = await Task.Run(() => this.LoadPrivatePlaneRouteData(pBookingPrivatePlaneRid));
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                CreatePrivatePlaneRouteByCopy(_rp.wLst);
            } else {
                InitialPrivatePlaneRoute();
            }
        }

        private void CreatePrivatePlaneRouteByCopy(IEnumerable<GetPrivatePlaneRouteDtlLstResult> list) {
            var _routeLst = new List<PrivatePlaneRouteModel>();
            int _wline = 1;
            foreach (var item in list) {
                var _route = new PrivatePlaneRouteModel { PrivatePlaneRoute = new GetPrivatePlaneRouteDtlLstResult() { wLine = _wline, wIsReturn = item.wIsReturn } };

                _route.City = CityLst.FirstOrDefault(x => x.Key == item.wCityCd);
                _route.DepartureDateTime = item.DepartureDateTime.TryParse<DateTime>(item.wTakeOffDt);
                _route.ArrivalDateTime = item.ArrivalDateTime.TryParse<DateTime>(item.wArrivalDt);
                _route.ArrivalAirport = AirportLst.FirstOrDefault(x => x.Key == item.wArrivalAirportRid.ToString());
                _route.DepartureAirport = AirportLst.FirstOrDefault(x => x.Key == item.wDepartureAirportRid.ToString());

                _routeLst.Add(_route);

                _wline++;
            }

            PrivatePlaneRouteLst = new ObservableCollection<PrivatePlaneRouteModel>(_routeLst);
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

            UpdateByBookingStatus(pBookingStatus);

            if (!string.IsNullOrWhiteSpace(pBookingStatus)) {
                switch (pBookingStatus.ToUpper()) {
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
                        IsPrivatePlaneRouteEnable = false;
                        IsReceiptShow = false;
                        IsOrderNoEnable = true;
                        IsRemarkEnable = true;
                        IsTotalEnable = false;
                        IsAdditionalEnable = true;
                        IsProgramIDEnabled = false;
                        break;

                    case "CANCELLED":
                    case "CL":
                        SetLockCommonControls();
                        SetControlLockForCancelled();
                        IsAdditionalEnable = true;
                        IsProgramIDEnabled = false;
                        break;

                    case "REFUNDED":
                    case "RF":
                        SetLockCommonControls();
                        SetControlLockForRefunded();
                        IsAdditionalEnable = true;
                        IsProgramIDEnabled = false;
                        break;

                    case "UNQUALIFIED":
                    case "UQ":
                        SetLockCommonControls();
                        SetControlLockForUnqualified();
                        IsAdditionalEnable = true;
                        IsProgramIDEnabled = false;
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
                        IsProgramIDEnabled = false;
                        break;

                    case "DELETE":
                    case "DL":
                        IsCounterViewEnable = false;
                        IsBookingEnable = false;
                        IsFlightEnable = false;
                        IsClientEnable = false;
                        IsVoucherEnable = false;
                        IsAdditionalEnable = false;
                        IsPaymentMethod_DC = false;
                        IsProgramIDEnabled = false;
                        break;

                    default:
                        break;
                }
            } else {
                //copy時 不設置狀態 
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = this.PaymentMethod != "PR";
                IsPaymentMethod_DC = this.PaymentMethod != "PR"; // Program付款方式不可以修改
                IsProgramIDEnabled = true;
            }
        }

        private void UpdateByBookingStatus(string pBookingStatus) {
            switch (pBookingStatus) {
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
                case PRIVATE_PLANE_STATUS.IN_PROGRESS:
                default:
                    //SetControlLockForInProgress();
                    break;
            }
        }

        private void SetControlLockForCancelled() {
            //Booking Date
            UcDebitDateVM.IsEnable = true;
            UcDebitDateVM.wCancelDebitDate = BookingResult.wCancelDebitDt ?? DateTime.Now.Date;
            UcDebitDateVM.wCancelDate = BookingResult.wCancelDt ?? DateTime.Now.Date;

            UcDebitDateVM.IsCancelReasonEnable = true;
            UcDebitDateVM.IsCancelVisible = true;
            UcDebitDateVM.IsDebitDateEnable = false;
            UcDebitDateVM.IsExpenseDateEnable = false;
            UcDebitDateVM.IsCancelDebitVisible = false;
            UcTravelPackageVM.IsEnable = false;

            // Booking Details
            IsEnable = false;
            IsPaymentMethod_DC = false;
            IsPrivatePlaneRouteEnable = false;
            IsReceiptShow = false;
            IsOrderNoEnable = false;
            IsRemarkEnable = false;
            IsTotalEnable = false;
        }

        private void SetControlLockForChangeOrder() {
            IsOrderNoEnable = true;
            IsRemarkEnable = true;
            IsEnable = true;
            IsPrivatePlaneRouteEnable = true;
            IsReceiptShow = true;
            UcStrCounterAndAccountVM.IsEnable = false;
            IsTotalEnable = true;
        }

        private void SetControlLockForCompleted() {
            IsOrderNoEnable = true;
            IsRemarkEnable = true;
            IsEnable = false;
            IsPaymentMethod_DC = false;
            IsPrivatePlaneRouteEnable = false;
            IsReceiptShow = false;
            UcStrCounterAndAccountVM.IsEnable = false;
            IsTotalEnable = false;
            UcTravelPackageVM.IsEnable = true;
        }

        private void SetControlLockForInProgress() {
            IsTotalEnable = true;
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

            //Booking Details Fields
            IsEnable = false;
            IsPaymentMethod_DC = false;
            IsPrivatePlaneRouteEnable = false;
            IsReceiptShow = false;
            IsOrderNoEnable = false;
            IsRemarkEnable = false;
            IsTotalEnable = false;
        }

        private void SetLockUnlockControlsForInProgress() {
            //Service Counter Fields
            UcStrCounterAndAccountVM.IsEnable = true;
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

            //Booking Details Fields
            IsOrderNoEnable = true;
            IsTotalEnable = true;
            IsRemarkEnable = true;
            IsEnable = true;
            IsPrivatePlaneRouteEnable = true;
            IsReceiptShow = true;
            UcStrCounterAndAccountVM.IsEnable = true;
            UcDebitDateVM.IsEnable = true;

            IsPaymentMethod_DC = (this.SelectedProgram?.Key).TryParse<long>() <= 0;
            IsProgramIDEnabled = true;
        }

        private void KeepOldBookingResult() {
            UcStrCounterAndAccountVM.SetOldObject();
            __oldBookingResult = (GetBookingResult)RollsMary.Share.Utils.CloneObject(BookingResult);
            __oldBookingResult.wTravePkgRid = !UcTravelPackageVM.IsUseTravelPackage ? -1 : UcTravelPackageVM.wTravePkgRid.TryParse<long>();
            __oldBookingResult.wCancelReasonCd = UcDebitDateVM.wCancelReason;
            __oldBookingResult.wOtherReason = UcDebitDateVM.wOtherReason;
        }

        private void KeepOldBookingPrivatePlaneResult() {
            __oldBookingPrivatePlaneResult = (GetBookingPrivatePlaneByBookingRidResult)RollsMary.Share.Utils.CloneObject(BookingPrivatePlaneResult);
            __oldBookingPrivatePlaneResult.wTotalAmt = TotalAmount;
            __oldBookingPrivatePlaneResult.wSupplier = SelectedSupplierType;
            __oldBookingPrivatePlaneResult.wPaymentMethod = PaymentMethod;
            __oldBookingPrivatePlaneResult.wHasWifi = BookingPrivatePlaneResult.wHasWifi;
            __oldBookingPrivatePlaneResult.wTravelAgencyRid = __oldBookingPrivatePlaneResult.wTravelAgencyRid > 0 ? __oldBookingPrivatePlaneResult.wTravelAgencyRid : -1;
        }
        #endregion

        #region Validate Or Compare
        private bool ValidateBookingResult() {
            // validation for booking and private plane booking details
            if (!ValidateCommonBookingResult()) {
                return false;
            } else if (!ValidateBookingPrivatePlaneResult()) {
                return false;
            }
            return true;
        }

        private bool ValidateCommonBookingResult() {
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
            if (BookingPrivatePlaneResult.wBookingStatus == "C" && UcStrCounterAndAccountVM.UcAgentVM.AgentData?.wType == "AGENT" && string.IsNullOrEmpty(UcStrCounterAndAccountVM.cmbOwnerText)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingPrivatePlane, " " + Lang.wAccOwnerAuthorizer)));
                return false;
            }

            string _bookingStatus = BookingPrivatePlaneResult.wBookingStatus.IsNull("P");
            if (!new[] { "P", "CL", "UQ", "RF" }.Contains(_bookingStatus)) {
                if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDepartmentRequested)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingPrivatePlane, " " + Lang.wDepReqForBooking)));
                    return false;
                }

                if (UcDebitDateVM.wExpenseDateTime == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingPrivatePlane, " " + Lang.txtExpenseDateTime)));
                    return false;
                }

                if (UcDebitDateVM.wDebitDate == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingPrivatePlane, " " + Lang.txtDebitDate)));
                    return false;
                }

                if (UcTravelPackageVM.IsUseTravelPackage && UcTravelPackageVM.wTravePkgRid.TryParse<long>() <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingPrivatePlane, " " + Lang.wTravelPackage)));
                    return false;
                }

                if ((PaymentMethod == "GC" || PaymentMethod == "GC0") && UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingPrivatePlane, " " + Lang.wStaffReqForBooking)));
                    return false;
                }

                if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wCoordinator))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingPrivatePlane, " " + Lang.wCoordinator)));
                    return false;
                }

                if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wUser))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingPrivatePlane, " " + Lang.wUser)));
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

        private bool ValidateBookingPrivatePlaneResult() {
            //if payment method is "DA": //Debit
            // and "ST-CASH" : //Sun Travel-Cash
            // and "ST-AP": //Sun Travel-Alipay
            // and "ST-BT": //Sun Travel-Bank Transfer
            // and "ST-CC": //Sun Travel-Credit Card in account then it is requried.
            //if (new[] { "DA", "ST-CASH", "ST-AP", "ST-BT", "ST-CC" }.Contains(BookingPrivatePlaneResult.wPaymentMethod)
            //    && BookingPrivatePlaneResult.wBookingStatus == "C"
            //    && BookingPrivatePlaneResult.wExpAmt <= 0) {
            //    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingPrivatePlane, " " + Lang.wExpAmt)));
            //    return false;
            //}

            string _bookingStatus = BookingPrivatePlaneResult.wBookingStatus.IsNull("P");
            if (!new[] { "P", "CL", "UQ", "RF" }.Contains(_bookingStatus)) {
                if (string.IsNullOrWhiteSpace(PaymentMethod)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgPaymentMethodError));
                    return false;
                } else if (string.IsNullOrWhiteSpace(SelectedFlightType)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgBookingTypeError));
                    return false;
                } else if (PaymentMethod == "PR" && BookingResult.wProgramCentreRid <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingPrivatePlane, " " + Lang.wProgramID)));
                    return false;
                }
            }

            if (this.PaymentMethod == "PR" && UcStrCounterAndAccountVM.UcAgentVM1.AgentData?.wAgentCode_Old != this.PRDebitAgentCode) {
                ShowMessage(DialogType.Caution, Lang.msgProgramPayDebitAgentError);
                return false;
            }

            if (!UcDebitDateVM.ValidateCancelStatus(BookingPrivatePlaneResult.wBookingStatus, Lang.wBookingPrivatePlane)) {
                return false;
            }

            if (ServiceLangText.Length > 30) {
                ShowMessage(DialogType.Caution, string.Format(Lang.msgLanguageLengthError));
                return false;
            }

            return true;
        }

        private bool ValidateRouteResult() {
            bool _result = true;
            foreach (var item in PrivatePlaneRouteLst) {
                item.PrivatePlaneRoute.wDepartureAirportRid = (item.DepartureAirport?.Key).TryParse<long>();
                item.PrivatePlaneRoute.wArrivalAirportRid = (item.ArrivalAirport?.Key).TryParse<long>();
                item.PrivatePlaneRoute.wCityCd = (item.City?.Key).IsNull(string.Empty);

                string _bookingStatus = BookingPrivatePlaneResult.wBookingStatus.IsNull("P");
                if (_bookingStatus != "P" && _bookingStatus != "CL" && _bookingStatus != "RF" && _bookingStatus != "UQ") {
                    if (item.PrivatePlaneRoute.wDepartureAirportRid < 1) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingPrivatePlane, " " + Lang.wDepartureAirport)));
                        _result = false;
                        break;
                    }

                    if (item.PrivatePlaneRoute.wArrivalAirportRid < 1) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingPrivatePlane, " " + Lang.wArrivalAirport)));
                        _result = false;
                        break;
                    }
                }

                if (item.PrivatePlaneRoute.wDepartureAirportRid > 0 && item.PrivatePlaneRoute.wDepartureAirportRid == item.PrivatePlaneRoute.wArrivalAirportRid) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgFieldACannotMatchFieldB, string.Concat(Lang.wBookingPrivatePlane, Lang.wArrivalAirport), string.Concat(Lang.wDepartureAirport)));
                    _result = false;
                    break;
                }
            }

            return _result;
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
                if (!string.IsNullOrWhiteSpace(HotelSupplierName) && HotelLst != null && HotelLst.Count > 0) {
                    if (HotelLst.Where(obj => obj.Title == HotelSupplierName).ToList().Count == 0) {
                        HotelSupplierName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                        return false;
                    } else {
                        SelectedHotelSupplier = HotelLst.Where(dl => dl.Title == HotelSupplierName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(HotelSupplierName) && (HotelLst == null || HotelLst.Count == 0)) {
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

        private bool ComparePrivatePlaneRouteChanges() {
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
        #endregion
    }
}