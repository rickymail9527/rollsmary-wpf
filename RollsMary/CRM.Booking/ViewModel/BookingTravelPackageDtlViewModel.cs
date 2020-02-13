using CRM.Booking.BookingReceipt;
using CRM.Booking.BookingService;
using CRM.Booking.Helper;
using CRM.Booking.Model;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Booking.View.UserControls;
using CRM.Booking.ViewModel.UserControls;
using CRM.Share.Global.Constants;
using CRM.Share.Global.OptionLst;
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
    public class BookingTravelPackageDtlViewModel : BookingBase {
        #region CLEANUP
        // 旅遊套票，下面小單，多Click幾次新增，不保存直接退出，ToolBar會全部Disabled掉
        // 當訂單點了5次，NavigateHistoryViewModel 的AddHistory 就會執行清除緩存操作，然後旅遊套票的VM就被清除掉了
        // 此處加一下標識，只有窗口關閉才可以執行CleanUp
        private bool __shouldCleanUp = false;

        public override void Cleanup() {
            if (__shouldCleanUp) {
                //Clean all the vm which u use in this vm
                if (__ucStrCounterAndAccountVM != null) {
                    __ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged -= UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                    __ucStrCounterAndAccountVM.PropertyChanged -= UcStrCounterAndAccountVM_PropertyChanged;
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

                if (__ucBookingRelatedExpTranLstVM != null) {
                    __ucBookingRelatedExpTranLstVM.PropertyChanged -= UcBookingRelatedExpTranLstVM_PropertyChanged;
                    __ucBookingRelatedExpTranLstVM.Cleanup();
                    __ucBookingRelatedExpTranLstVM = null;
                }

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
                GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BookingTravelPackageDtlViewModel>(TypeKey);
                /**************************************************************/
            }
        }
        #endregion

        #region PRIVATE VARIABLES
        private string __oldBookingStatus = "P"; // 订单Get到数据后，Save后的状态，Save时此值需要回传，除了LoadBookingFerryDataCallback，其他地方禁止设置此值 

        private IBookingRepository __repository;

        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __originalBookingStatus = string.Empty;

        private GetBookingTravelPackageByBookingRidResult __oldBookingTravelPkgResult;
        private ObservableCollection<SeteVoucherResult> __oldVoucherLst;

        private readonly List<SetPassengerTravelDocResult> __passengerTravelDocLst = new List<SetPassengerTravelDocResult>();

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

        private UcAdditionalExpensesLstViewModel __ucAdditionalExpensesLstVM;
        public UcAdditionalExpensesLstViewModel UcAdditionalExpensesLstVM {
            get {
                if (__ucAdditionalExpensesLstVM == null) {
                    __ucAdditionalExpensesLstVM = new UcAdditionalExpensesLstViewModel() {
                        wOtherExpText = Lang.wAddExp,
                        AddAdditonalExpensesCmd = new RelayCommand(AddAdditonalExpenses),
                        EditAdditionalExpCmd = new RelayCommand<AdditionalExpensesDetails>(EditAdditonalExpenses),
                        DeleteAdditionalExpCmd = new RelayCommand<AdditionalExpensesDetails>(DeleteAdditonalExpenses)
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
                        AddCashTransferCmd = new RelayCommand(AddCashTransfer),
                        EditCashTransferCmd = new RelayCommand<GetCashTransferLst_UserControlResult>(EditCashTransfer)
                    };
                    __ucCashTransferVM.PropertyChanged += UcCashTransferVM_PropertyChanged;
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
                    __ucDocumentLstVM.PropertyChanged += UcDocumentLstVM_PropertyChanged;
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

        private GetBookingResult __bookingResult;
        public GetBookingResult BookingResult {
            get { return __bookingResult ?? (__bookingResult = new GetBookingResult()); }
            set { Set(() => BookingResult, ref __bookingResult, value); }
        }

        private GetBookingTravelPackageByBookingRidResult __bookingTravelPkgResult;
        public GetBookingTravelPackageByBookingRidResult BookingTravelPkgResult {
            get { return __bookingTravelPkgResult ?? (__bookingTravelPkgResult = new GetBookingTravelPackageByBookingRidResult()); }
            set { Set(() => BookingTravelPkgResult, ref __bookingTravelPkgResult, value); }
        }

        private ObservableCollection<GetPassengerByBookingRidResult> __passengerLst;
        public ObservableCollection<GetPassengerByBookingRidResult> PassengerLst {
            get { return __passengerLst ?? (__passengerLst = new ObservableCollection<GetPassengerByBookingRidResult>()); }
            set { Set(() => PassengerLst, ref __passengerLst, value); }
        }

        private GetBookingFerryByTravelPkgRidResult[] __bookingFerryLst;
        public GetBookingFerryByTravelPkgRidResult[] BookingFerryLst {
            get { return __bookingFerryLst; }
            set { Set(() => BookingFerryLst, ref __bookingFerryLst, value); }
        }

        private GetBookingHeliByTravelPkgRidResult[] __bookingHeliLst;
        public GetBookingHeliByTravelPkgRidResult[] BookingHeliLst {
            get { return __bookingHeliLst; }
            set { Set(() => BookingHeliLst, ref __bookingHeliLst, value); }
        }

        private GetBookingCheckInServiceByTravelPkgRidResult[] __bookingCheckInServiceLst;
        public GetBookingCheckInServiceByTravelPkgRidResult[] BookingCheckInServiceLst {
            get { return __bookingCheckInServiceLst; }
            set { Set(() => BookingCheckInServiceLst, ref __bookingCheckInServiceLst, value); }
        }

        private GetBookingAirTicketByTravelPkgRidResult[] __bookingAirTicketLst;
        public GetBookingAirTicketByTravelPkgRidResult[] BookingAirTicketLst {
            get { return __bookingAirTicketLst; }
            set { Set(() => BookingAirTicketLst, ref __bookingAirTicketLst, value); }
        }

        private GetBookingRoomLstResult[] __bookingRoomLst;
        public GetBookingRoomLstResult[] BookingRoomLst {
            get { return __bookingRoomLst; }
            set { Set(() => BookingRoomLst, ref __bookingRoomLst, value); }
        }

        private GetBookingShowByTravelPkgRidResult[] __bookingShowLst;
        public GetBookingShowByTravelPkgRidResult[] BookingShowLst {
            get { return __bookingShowLst; }
            set { Set(() => BookingShowLst, ref __bookingShowLst, value); }
        }

        private GetBookingLeadingByTravelPkgRidResult[] __bookingLeadingLst;
        public GetBookingLeadingByTravelPkgRidResult[] BookingLeadingLst {
            get { return __bookingLeadingLst; }
            set { Set(() => BookingLeadingLst, ref __bookingLeadingLst, value); }
        }

        private GetBookingTourGuideByTravelPkgRidResult[] __bookingTourLst;
        public GetBookingTourGuideByTravelPkgRidResult[] BookingTourLst {
            get { return __bookingTourLst; }
            set { Set(() => BookingTourLst, ref __bookingTourLst, value); }
        }

        private GetBookingPickUpByTravelPkgRidResult[] __bookingPickupLst;
        public GetBookingPickUpByTravelPkgRidResult[] BookingPickupLst {
            get { return __bookingPickupLst; }
            set { Set(() => BookingPickupLst, ref __bookingPickupLst, value); }
        }

        private GetBookingRestaurantByTravelPkgRidResult[] __bookingRestaurantLst;
        public GetBookingRestaurantByTravelPkgRidResult[] BookingRestaurantLst {
            get { return __bookingRestaurantLst; }
            set { Set(() => BookingRestaurantLst, ref __bookingRestaurantLst, value); }
        }

        private GetBookingVisaByTravelPkgRidResult[] __bookingVisaLst;
        public GetBookingVisaByTravelPkgRidResult[] BookingVisaLst {
            get { return __bookingVisaLst; }
            set { Set(() => BookingVisaLst, ref __bookingVisaLst, value); }
        }

        private GetBookingPrivatePlaneByTravelPkgRidResult[] __bookingPrivatePlaneLst;
        public GetBookingPrivatePlaneByTravelPkgRidResult[] BookingPrivatePlaneLst {
            get { return __bookingPrivatePlaneLst; }
            set { Set(() => BookingPrivatePlaneLst, ref __bookingPrivatePlaneLst, value); }
        }

        private ObservableCollection<SeteVoucherResult> __voucherLst;
        public ObservableCollection<SeteVoucherResult> VoucherLst {
            get { return __voucherLst ?? (__voucherLst = new ObservableCollection<SeteVoucherResult>()); }
            set { Set(() => VoucherLst, ref __voucherLst, value); }
        }

        private GetTaskSheetLst_Base_ShareRt __taskSheetLstRt;
        public GetTaskSheetLst_Base_ShareRt TaskSheetLstRt {
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstVM.TaskSheetLstRt); }
        }

        private GetDocumentByRefTable_ShareRt __getDocumentByRefTableRt;
        public GetDocumentByRefTable_ShareRt GetDocumentByRefTableRt {
            get { return __getDocumentByRefTableRt ?? (__getDocumentByRefTableRt = UcDocumentLstVM.GetDocumentByRefTableRt); }
        }

        private ObservableCollection<Option> __programLst;
        public ObservableCollection<Option> ProgramLst {
            get { return __programLst; }
            set { Set(() => ProgramLst, ref __programLst, value); }
        }

        private bool __isBookingEnable;
        public bool IsBookingEnable {
            get { return __isBookingEnable; }
            set { Set(() => IsBookingEnable, ref __isBookingEnable, value); }
        }

        private bool __isAdditionalEnable;
        public bool IsAdditionalEnable {
            get { return __isAdditionalEnable; }
            set { Set(() => IsAdditionalEnable, ref __isAdditionalEnable, value); }
        }

        private bool __isPaymentMethod_DC = true;
        public bool IsPaymentMethod_DC {
            get { return __isPaymentMethod_DC; }
            set { Set(() => IsPaymentMethod_DC, ref __isPaymentMethod_DC, value); }
        }

        private bool __isNotCancelled;
        public bool IsNotCancelled {
            get { return __isNotCancelled; }
            set { Set(() => IsNotCancelled, ref __isNotCancelled, value); }
        }

        private bool __isReceiptShow;
        public bool IsReceiptShow {
            get { return __isReceiptShow; }
            set { Set(() => IsReceiptShow, ref __isReceiptShow, value); }
        }

        private bool __isPackageEnable;
        public bool IsPackageEnable {
            get { return __isPackageEnable; }
            set { Set(() => IsPackageEnable, ref __isPackageEnable, value); }
        }

        private DateTime? __wStartDate;
        public DateTime? wStartDate {
            get { return __wStartDate; }
            set { Set(() => wStartDate, ref __wStartDate, value); }
        }

        private DateTime? __wEndDate;
        public DateTime? wEndDate {
            get { return __wEndDate; }
            set { Set(() => wEndDate, ref __wEndDate, value); }
        }

        private decimal __totalAmount;
        public decimal TotalAmount {
            get { return __totalAmount; }
            set {
                Set(() => TotalAmount, ref __totalAmount, value);
                SetExpAmt();
            }
        }

        private decimal __TotalCost;
        public decimal TotalCost {
            get { return __TotalCost; }
            set { Set(() => TotalCost, ref __TotalCost, value); }
        }

        private int __wNoOfPassenger;
        public int wNoOfPassenger {
            get { return __wNoOfPassenger; }
            set { Set(() => wNoOfPassenger, ref __wNoOfPassenger, value); }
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

        private ObservableCollection<Option> __TravelPackageLst;
        public ObservableCollection<Option> TravelPackageLst {
            get { return __TravelPackageLst; }
            set { Set(() => TravelPackageLst, ref __TravelPackageLst, value); }
        }

        private ObservableCollection<Option> __cityLst;
        public ObservableCollection<Option> CityLst {
            get { return __cityLst; }
            set { Set(() => CityLst, ref __cityLst, value); }
        }

        private Option __departureCity;
        public Option DepartureCity {
            get { return __departureCity; }
            set {
                Set(() => DepartureCity, ref __departureCity, value);
                BookingTravelPkgResult.wDeptCd = value?.Key.IsNull(string.Empty) ?? string.Empty;
            }
        }

        private string __departureCityName;
        public string DepartureCityName {
            get { return __departureCityName; }
            set { Set(() => DepartureCityName, ref __departureCityName, value); }
        }

        private Option __destinationCity;
        public Option DestinationCity {
            get { return __destinationCity; }
            set {
                Set(() => DestinationCity, ref __destinationCity, value);
                BookingTravelPkgResult.wDestCd = value?.Key.IsNull(string.Empty) ?? string.Empty;
            }
        }

        private string __destinationCityName;
        public string DestinationCityName {
            get { return __destinationCityName; }
            set { Set(() => DestinationCityName, ref __destinationCityName, value); }
        }

        private ObservableCollection<Option> __travelPackageTypeLst;
        public ObservableCollection<Option> TravelPackageTypeLst {
            get { return __travelPackageTypeLst; }
            set { Set(() => TravelPackageTypeLst, ref __travelPackageTypeLst, value); }
        }

        private Option __selectedTravelPackageType;
        public Option SelectedTravelPackageType {
            get { return __selectedTravelPackageType; }
            set {
                Set(() => SelectedTravelPackageType, ref __selectedTravelPackageType, value);
                BookingTravelPkgResult.wTravelPkgTypeRid = value?.Key.TryParse<long>() ?? 0;
            }
        }

        private ObservableCollection<Option> __travelAgencyLst;
        public ObservableCollection<Option> TravelAgencyLst {
            get { return __travelAgencyLst; }
            set { Set(() => TravelAgencyLst, ref __travelAgencyLst, value); }
        }

        private Option __selectedSupplier;
        public Option SelectedSupplier {
            get { return __selectedSupplier; }
            set {
                Set(() => SelectedSupplier, ref __selectedSupplier, value);
                BookingTravelPkgResult.wTravelAgencyRid = value?.Key.TryParse<long>() ?? 0;
            }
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
                    SelectedGiftReasonCd = "";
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

        private string __selectedGiftReasonCd = string.Empty;
        public string SelectedGiftReasonCd {
            get { return __selectedGiftReasonCd; }
            set { Set(() => SelectedGiftReasonCd, ref __selectedGiftReasonCd, value); }
        }

        private string __travelPackageTypeName;
        public string TravelPackageTypeName {
            get { return __travelPackageTypeName; }
            set { Set(() => TravelPackageTypeName, ref __travelPackageTypeName, value); }
        }

        private string __supplierName;
        public string SupplierName {
            get { return __supplierName; }
            set { Set(() => SupplierName, ref __supplierName, value); }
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
        private ICommand __copyBookingCommand;
        public ICommand CopyBookingCommand {
            get { return __copyBookingCommand ?? (__copyBookingCommand = new RelayCommand(CopyBooking)); }
        }

        private ICommand __openRelatedCashTransferCommand;
        public ICommand OpenRelatedCashTransferCommand {
            get { return __openRelatedCashTransferCommand ?? (__openRelatedCashTransferCommand = new RelayCommand(OpenRelatedCashTransfer)); }
        }
        #endregion

        #region CONSTRUCTOR
        public BookingTravelPackageDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE FUNCTIONS
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.BOOKINGTRAVELPACKAGEDTL;
            ModuleTitle = "BOOKINGTRAVELPACKAGEDTL";
            TitleName = Lang.typeTRAVELPACKAGEDTL_Core;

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

            UcDebitDateVM.IsEnable = true;
            UcDebitDateVM.wExpenseDateTime = DateTime.Now;
            UcDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
            UcDebitDateVM.wCancelDate = DateTime.Now.Date;

            PaymentMethod = "DA";
            BookingTravelPkgResult.wCurrCode = "HKD";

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
            UcStrCounterAndAccountVM.IsVisibleEventCode = true;

            if (ParamIn.bActionType == ActionType.INSERT) {
                IsBookingEnable = true;
                BookingTravelPkgResult.wBookingStatus = string.Empty;
                wStartDate = DateTime.Now.Date;
                wEndDate = DateTime.Now.Date;
                UcStrCounterAndAccountVM.IsUser = true;
            } else if (ParamIn.bActionType == ActionType.UPDATE) {
                // TravelPackage Booking
                IsPackageEnable = BookingTravelPkgResult.wPkgTypeCd == "PACKAGE";

                GetDocumentByRefTableRt.pRefRID = BookingTravelPkgResult.wBookingRid;
                GetDocumentByRefTableRt.pRefTable = "eBooking";

                await UpdateBookingData(BookingTravelPkgResult.wBookingStatus);
                UpdateBookingTravelPkgData();

                //UC TaskSheetLst
                TaskSheetLstRt.pRelatedRid = BookingTravelPkgResult.wBookingRid;
                TaskSheetLstRt.pRelatedType = "eBooking";

                //如果該條record是昨天createb，按金 = 0 ,訂單 = 處理中，按金日期= 昨天的日期，但今天再開的時候，就要自動update至今天的日期
                if (BookingResult.wDepositAmt == 0 && BookingTravelPkgResult.wBookingStatus == "P") {
                    BookingResult.wDepositDebitDt = DateTime.Now.Date;
                    UcStrCounterAndAccountVM.wDepositDebitDate = DateTime.Now.Date;
                }
            } else if (ParamIn.bActionType == ActionType.COPY) {
                IsBookingEnable = true;
                BookingResult = new GetBookingResult();
                var _copyActionBookingTravelPkgResult = (ParamIn.bData as ActionBookingTravelPkgRt);
                if (_copyActionBookingTravelPkgResult != null) {
                    //Load 场馆及户口
                    await UpdateBookingDataByCopy(_copyActionBookingTravelPkgResult.pBookingResult);
                    //Load 预订资料
                    UpdateBookingTravelPkgByCopy(_copyActionBookingTravelPkgResult.pBookingTravelPkgResult);
                }

                // Copy時不能有狀態，否則確認消費Button就會看得見（必須要保證保存一次之後才能確認）
                BookingTravelPkgResult.wBookingStatus = string.Empty;

                ParamIn.bActionType = ActionType.INSERT;
            }

            KeepOldValues();

            if (ParamIn != null) {
                this.PageActionType = ParamIn.bActionType;
                UcStrCounterAndAccountVM.PageActionType = this.PageActionType;
            }

            if (PaymentMethod == "DC" && UcCashTransferVM?.CashTransferLst_UserControlData?.Count > 0) {
                IsPaymentMethod_DC = false;
            }
            // 使用戶口Program Setting
            if (BookingTravelPkgResult.wPaymentMethod == "PR") {
                await this.LoadProgramLst(BookingResult.wReqAgentCodeIn);
            }

            if (BookingResult.wProgramCentreRid > 0) {
                SelectedProgram = ProgramLst?.FirstOrDefault(item => item.Key == BookingResult.wProgramCentreRid.ToString());
            }

            if (TravelPackageTypeLst?.Count > 0 && BookingTravelPkgResult.wTravelPkgTypeRid > 0)
                SelectedTravelPackageType = TravelPackageTypeLst.FirstOrDefault(x => x.Key == BookingTravelPkgResult.wTravelPkgTypeRid.ToString());

            if (BookingTravelPkgResult?.wTravelAgencyRid > 0)
                SelectedSupplier = this.TravelAgencyLst.FirstOrDefault(obj => obj.Key == BookingTravelPkgResult.wTravelAgencyRid.ToString());

            __originalBookingStatus = BookingTravelPkgResult.wBookingStatus;

            base.Preload();

            UcStrCounterAndAccountVM.IsInitState = false;
            this.IsDirty = false;
            this.IsBusy = false;
        }

        protected override void PreCheckUpdateActionBar() {
            TypeOfBooking = BookingType.TRAVEL_PACKAGE;
            BookingStatus = BookingTravelPkgResult.wBookingStatus;
            UpdateActionBarStausButtonHandler();

            LockUnLockFields(BookingTravelPkgResult.wBookingStatus);

            if (string.Compare(BookingTravelPkgResult.wBookingStatus, "RF", true) == 0)
                UcDebitDateVM.IsEnableCancelDebitDate = false;

            base.PreCheckUpdateActionBar();
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                if (__oldBookingTravelPkgResult != null) {
                    if (__oldBookingTravelPkgResult.wRefNo != BookingTravelPkgResult.wRefNo ||
                       __oldBookingTravelPkgResult.wPkgTypeCd != BookingTravelPkgResult.wPkgTypeCd ||
                       __oldBookingTravelPkgResult.wReceiptNo != BookingTravelPkgResult.wReceiptNo ||
                       __oldBookingTravelPkgResult.wRemark != BookingTravelPkgResult.wRemark ||
                       __oldBookingTravelPkgResult.wBookingStatus != BookingTravelPkgResult.wBookingStatus ||
                       __oldBookingTravelPkgResult.wOrderNo != BookingTravelPkgResult.wOrderNo)
                        IsDirty = true;
                }
            }
            if (!IsDirty) IsDirty = CompareVoucherChanges();
            return base.Before_CloseCommand();
        }

        public override void Run_CloseCommand() {
            this.__shouldCleanUp = true;

            base.Run_CloseCommand();
        }

        public override bool Before_SaveCommand() {
            if (!ValidateBooking()) {
                return false;
            }

            if (!UcDebitDateVM.ValidateCancelStatus(BookingTravelPkgResult.wBookingStatus.IsNull("P").ToUpper(), Lang.wTravelPackage)) {
                return false;
            }

            // 如果設定了按金，完成時，如果按金日期和扣數日期不一樣，Popup Message
            string _bookingStatus = BookingTravelPkgResult.wBookingStatus.IsNull("P").ToUpper();
            if (_bookingStatus == "C" && __originalBookingStatus != "C"
                && BookingResult.wDepositAmt > 0
                && Convert.ToDateTime(UcDebitDateVM.wDebitDate).Date != Convert.ToDateTime(UcStrCounterAndAccountVM.wDepositDebitDate).Date) {
                if (MessageBox.Show(Lang.msg_DifferenceDates_IsSave, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                    return false;
                }
            }

            ShowAddionalExpInProgressMsg(true);
            return base.Before_SaveCommand();
        }

        public override void Run_CancelCommand() {
            BookingTravelPkgResult.wBookingStatus = "CL";
            UcDebitDateVM.Status = BookingTravelPkgResult.wBookingStatus;
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            UcDebitDateVM.wCancelDate = DateTime.Now.Date;
            UcDebitDateVM.IsCancelDebitVisible = false;
            UcDebitDateVM.IsCancelVisible = true;

            UpdatePassengerStatus(BookingTravelPkgResult.wBookingStatus);
        }

        public override void Run_ConfirmPaymentCommand() {
            string _oldBookingStatus = BookingTravelPkgResult.wBookingStatus;
            BookingTravelPkgResult.wBookingStatus = "C";
            if (IsBookingTravelPkgValid() && IsBookingValid()) {
                UcDebitDateVM.Status = BookingTravelPkgResult.wBookingStatus;
                //取消按金金額
                UcStrCounterAndAccountVM.wDepositAmt = 0;
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                UcDebitDateVM.IsOtherReasonVisible = false;
                UcDebitDateVM.IsCancelVisible = false;
                UpdatePassengerStatus(BookingTravelPkgResult.wBookingStatus);
            } else {
                //如果缺少必填值 就返回原来的状态
                BookingTravelPkgResult.wBookingStatus = _oldBookingStatus;
            }
        }

        public override async void Run_DelCommand() {
            var hasError = await this.DeleteBookingResult();
            if (!hasError) {
                base.Run_DelCommand();
                base.Run_CloseCommand();
            }
        }

        public override void Run_RefundCommand() {
            BookingTravelPkgResult.wBookingStatus = "RF";
            UcDebitDateVM.Status = BookingTravelPkgResult.wBookingStatus;
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            UcDebitDateVM.wCancelDate = DateTime.Now.Date;
            UcDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
            UcDebitDateVM.IsCancelVisible = true;
            UcDebitDateVM.IsCancelDebitVisible = true;

            UpdatePassengerStatus(BookingTravelPkgResult.wBookingStatus);
        }

        public async override void Run_SaveCommand() {
            var hasError = await SaveBookingResult(base.UpdateUserRid.GetValueOrDefault(0));
            if (!hasError) {
                this.PreCheckUpdateActionBar();
                base.Run_SaveCommand();
            }
        }

        public async override void Run_UnqualifiedCommand() {
            //取消按金的日期 不可早於 確認該筆按金時的日期
            if (BookingResult != null && BookingResult.wDepositAmt > 0 &&
                (Convert.ToDateTime(UcDebitDateVM.wDebitDate).Date < BookingResult.wDepositDebitDt.Date)) {
                ShowMessage(DialogType.Caution, Lang.msgCancelDepositError);
                return;
            }

            if (this.BookingResult?.RowID > 0) {
                var result = new GetUnqualifiedResult {
                    wAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount,
                    wBookingRid = this.BookingResult.RowID,
                    wBookingType = "eBooking"
                };
                var _param = new ModelBase() {
                    bData = result,
                    bActionType = ActionType.INSERT,
                    bFunctionCd = ViewModelCode.BOOKINGTRAVELPACKAGEDTL
                };
                CreatePopup(typeof(UnqualifiedDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                if (_param.bRefNo == "UNQUILIFED" && _param.bRowID > 0) {
                    BookingTravelPkgResult.wUnqualifiedRid = _param.bRowID;
                    Set_CommandEnable(CommandLst.Ext1Command, false);
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                    Set_CommandEnable(CommandLst.Ext3Command, false);

                    BookingTravelPkgResult.wBookingStatus = "UQ";
                    UcDebitDateVM.Status = BookingTravelPkgResult.wBookingStatus;
                    UcStrCounterAndAccountVM.wDepositAmt = 0;
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    UcDebitDateVM.IsOtherReasonVisible = false;
                    UcDebitDateVM.IsCancelVisible = false;
                    UpdatePassengerStatus(BookingTravelPkgResult.wBookingStatus);

                    result = _param.bData as GetUnqualifiedResult;
                    if (result?.wUpdBy > 0) {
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

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                case "ADDITIONALEXPENSESLST":
                    OnDeleteAdditionalExpenses(pParam.bData as AdditionalExpensesDetails);
                    break;

                case "BOOKINGTRAVELPACKAGEDTL":
                    OnDeletePassenger(pParam.bData as GetPassengerByBookingRidResult);
                    break;

                case "BOOKINGFERRYLST":
                    OnDeleteBookingFerry(pParam.bData as GetBookingFerryByTravelPkgRidResult);
                    break;

                case "HELICOPTERTICKETBOOKINGLST":
                    OnDeleteBookingHeli(pParam.bData as GetBookingHeliByTravelPkgRidResult);
                    break;

                case "BOOKINGAIRTICKETLST":
                    OnDeleteBookingAirTicket(pParam.bData as GetBookingAirTicketByTravelPkgRidResult);
                    break;

                case "BOOKINGSHOWTICKETLST":
                    OnDeleteBookingShowTicket(pParam.bData as GetBookingShowByTravelPkgRidResult);
                    break;

                case "LEADINGSERVICELST":
                    OnDeleteBookingLeading(pParam.bData as GetBookingLeadingByTravelPkgRidResult);
                    break;

                case "TOURGUIDELST":
                    OnDeleteBookingTourGuide(pParam.bData as GetBookingTourGuideByTravelPkgRidResult);
                    break;

                case "PICKUPSERVICELST":
                    OnDeleteBookingPickupService(pParam.bData as GetBookingPickUpByTravelPkgRidResult);
                    break;

                case "BOOKINGRESTAURANTLIST":
                    OnDeleteBookingRestaurant(pParam.bData as GetBookingRestaurantByTravelPkgRidResult);
                    break;

                case "VISAAPPLICATIONBOOKINGLST":
                    OnDeleteBookingVisa(pParam.bData as GetBookingVisaByTravelPkgRidResult);
                    break;

                case "PRIVATEPLANETICKETBOOKINGLST":
                    OnDeleteBookingPrivatePlane(pParam.bData as GetBookingPrivatePlaneByTravelPkgRidResult);
                    break;

                case "BOOKINGCHECKINLST":
                    OnDeleteBookingCheckInService(pParam.bData as GetBookingCheckInServiceByTravelPkgRidResult);
                    break;

                case "VOUCHERLST":
                    OnDeleteVoucher(pParam.bData as SeteVoucherResult);
                    break;
            }
        }

        #region Booking Receipt
        protected override long? BookingRefRid => this.BookingTravelPkgResult?.wBookingRid;

        protected override GetBookingReceiptRt GetBookingReceiptRt() {
            var ferry = this.BookingFerryLst?.Select(item => new BookingFerryInfo {
                ServiceType = Lang.wFerryTicket,
                TicketType = item.wTicketType,
                DepartureDateTime = item.wDepartDt,
                Route = item.wRoute,
                TravalClass = item.wClassCd
            });
            var heli = this.BookingHeliLst?.Select(item => new BookingHeliInfo {
                ServiceType = Lang.wHelicopter,
                Route = item.wRoute,
                DepartureDateTime = item.wDepartDt,
                BookerName = this.UcStrCounterAndAccountVM.wOwnerName
            });
            var checkin = this.BookingCheckInServiceLst?.Select(item => new BookingCheckInInfo {
                ServiceType = Lang.wCheckInService,
                BookerName = item.wPassengerName,
                FlightNo = item.wFlightNo,
                DateTime = item.wDepartDt
            });
            var air = this.BookingAirTicketLst?.Select(item => new BookingFlightInfo {
                ServiceType = Lang.wAirTicket,
                BookerName = item.wCName,
                TravalClass = item.wClassCd,
                FlightNo = item.wDepartFlightNo,
                DepartureDateTime = item.wTakeOffDatetime,
                ReturnDateTime = item.wArrivalDateTime,
                Route = $"{item.DepartureAirport} <> {item.wArrivalDateTime}"
            });
            var room = this.BookingRoomLst?.Select(item => new BookingRoomInfo {
                ServiceType = Lang.wHotelName,
                BookerName = item.wAsstBooker,
                RoomType = item.wHotelRoomName,
                StartDateTime = item.wStartDate,
                EndDataTime = item.wEndtDate
            });
            var show = this.BookingShowLst?.Select(item => new BookingShowTicketInfo {
                ServiceType = Lang.wShow,
                BookerName = this.UcStrCounterAndAccountVM.wOwnerName,
                ShowName = item.wShowName,
                ShowTime = item.wShowDt
            });
            var leading = this.BookingLeadingLst?.Select(item => new BookingLeadingServiceInfo {
                ServiceType = Lang.wBookingLeadingService,
                NoOfPolice = item.wNoofPolice,
                Region = item.wRegion
            });
            var tours = this.BookingTourLst?.Select(item => new BookingTourGuideInfo {
                ServiceType = Lang.wIsTourGuide,
                Region = item.wRegion,
                DateTime = item.wStartDt
            });
            var pickup = this.BookingPickupLst?.Select(item => new BookingPickupInfo {
                ServiceType = Lang.wPickupService,
                DateTime = item.wApplyDt
            });
            //var restaurant = this.GetBookingRestaurantResultData;
            var visa = this.BookingVisaLst?.Select(item => new BookingVisaInfo {
                ServiceType = Lang.typeVISA_APPLICATION_Core,
                BookerName = this.UcStrCounterAndAccountVM.wOwnerName
            });
            var privatePlane = this.BookingPrivatePlaneLst?.Select(item => new BookingPrivatePlaneInfo {
                ServiceType = Lang.typePRIVATEPLANETICKET_Core,
                BookerName = this.UcStrCounterAndAccountVM.wOwnerName,
                Route = $"{item.wDepartAirport} <> {item.wArrivalAirport}",
                DepartureDateTime = item.wTakeOffDt,
                ReturnDateTime = item.wReturnDepartureDateTime
            });

            List<BookingInfo> bookings = new List<BookingInfo>();
            bookings.AddRange(ferry);
            bookings.AddRange(heli);
            bookings.AddRange(checkin);
            bookings.AddRange(air);
            bookings.AddRange(room);
            bookings.AddRange(show);
            bookings.AddRange(leading);
            bookings.AddRange(tours);
            bookings.AddRange(pickup);
            bookings.AddRange(visa);
            bookings.AddRange(privatePlane);

            return new GetBookingReceiptRt {
                FunctionCd = this.FunctionCd,
                CustomerName = this.UcStrCounterAndAccountVM.wOwnerName,
                CustomerPhone = this.UcStrCounterAndAccountVM.wOwnerAuthTelephone,
                CreateUsrName = this.BookingTravelPkgResult.wCreatedByCName,
                UpdateUsrName = this.BookingTravelPkgResult.wUpdByCName,
                ReceitNo = this.BookingTravelPkgResult.wReceiptNo,
                CurrencyType = this.BookingTravelPkgResult.wCurrCode,
                PayMethod = this.PaymentMethodLst.FirstOrDefault(item => item.Key == this.PaymentMethod)?.Title?.Replace($"{this.PaymentMethod} - ", ""),
                Bookings = new BookingRt[] {
                    new BookingRt {
                        BookingRid = this.BookingRefRid,
                        BookingRefNo = this.BookingTravelPkgResult.wRefNo,
                        BookingType = Lang.wTravelPackage,
                        UnitPrice = this.TotalAmount,
                        Quantity = 1,
                        DebitDate = this.UcDebitDateVM.wDebitDate,
                        Contents = bookings.ToArray()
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

        private void UcDebitDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDebitDateViewModel" + "_" + e.PropertyName);
        }

        private void UcDocumentLstVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDocumentLstViewModel" + "_" + e.PropertyName);
        }

        private void UcTaskSheetLstVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcTaskSheetLstViewModel" + "_" + e.PropertyName);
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
        #endregion

        #region LoadDropDown
        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _paymentMethodLst = null;
                ObservableCollection<Option> _cityLst = null;
                ObservableCollection<Option> _travelPackageLst = null;
                ObservableCollection<Option> _giftReasonLst = null;
                ObservableCollection<Option> _travelPackageTypeLst = null;
                ObservableCollection<Option> _travelAgencyLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                         () => this.LoadProgramAgentLst(),
                         () => _paymentMethodLst = Utils.GetLookupList(CRMConstant.PaymentType),
                         () => _cityLst = Utils.GetLookupList(CRMConstant.City),
                         () => _travelPackageLst = Utils.GetLookupList(CRMConstant.PackageType),
                         () => _giftReasonLst = Utils.GetLookupList(CRMConstant.GiftReason),
                         () => _travelPackageTypeLst = LoadTravelPackageType(),
                         () => _travelAgencyLst = TravelAgencyList.GetTravelPkgTravelAgencyLst());
                });

                CityLst = _cityLst;
                TravelPackageLst = _travelPackageLst;
                GiftReasonLst = _giftReasonLst;
                TravelPackageTypeLst = _travelPackageTypeLst;
                TravelAgencyLst = _travelAgencyLst;
                PaymentMethodLst = new ObservableCollection<Option>(_paymentMethodLst.Foreach(item => item.IsEnabled = item.Key != "PR"));
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wTravelPackage, ParamIn.bActionType.ToString(), e.Message));
            }
        }

        private ObservableCollection<Option> LoadTravelPackageType() {
            var _lst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = string.Empty, IsEnabled = true } };

            var _rt = new GetTravelPackageTypeLstRt() {
                pStatus = ' ',
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var rp = __repository.GetTravelPackageTypeLst(_rt);
            if (rp.msg == "OK" && rp.wLst?.Length > 0)
                _lst.AddRange(rp.wLst.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString(), IsEnabled = item.wStatus == 'A' }));

            return _lst;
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
                    GetBookingTravelPackageByBookingRidRp _travelPkgRp = null;

                    await Task.Run(() => {
                        Parallel.Invoke(
                            () => _bookingRp = LoadBookingData(pBookingRid),
                            () => _travelPkgRp = LoadTravelPackageData(pBookingRid));
                    });

                    if (!hasError)
                        hasError = this.LoadBookingDataCallback(_bookingRp);

                    if (!hasError)
                        hasError = this.LoadTravelPackageDataCallback(_travelPkgRp);

                    // 上面load 失敗，不再load其他數據
                    if (!hasError)
                        await this.LoadBookingRelatedData(pBookingRid, BookingTravelPkgResult.RowID);
                } catch (Exception e) {
                    hasError = true;
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wTravelPackage, ParamIn.bActionType.ToString(), e.Message));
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

        private GetBookingTravelPackageByBookingRidRp LoadTravelPackageData(long pBookingRid) {
            var _rt = new GetBookingTravelPkgByBookingRidRt() {
                pBookingRid = pBookingRid,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetBookingTravelPackageByBookingRid(_rt);
        }

        private bool LoadTravelPackageDataCallback(GetBookingTravelPackageByBookingRidRp _rp) {
            bool hasError = true;
            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        BookingTravelPkgResult = _rp.wLst.First(); // eBookingAirTicket Record
                        this.__oldBookingStatus = BookingTravelPkgResult.wBookingStatus; // 唯一设置此值的地方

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

        private async Task LoadBookingRelatedData(long pBookingRid, long pTravelPkgRid) {
            GetVoucherByBookingRidRp _voucherRp = null;
            GetPassengerByBookingRidRp _passengerRp = null;
            GetBookingFerryByTravelPkgRidRp _ferryRp = null;
            GetBookingHeliByTravelPkgRidRp _heliRp = null;
            GetBookingAirTicketByTravelPkgRidRp _airTicketRp = null;
            GetAdditionalExpenseByTravelPkgRidRp _addExpRp = null;
            GetBookingShowByTravelPkgRidRp _showTicketRp = null;
            GetBookingRoomLstRp _roomRp = null;
            GetBookingLeadingByTravelPkgRidRp _leadingRp = null;
            GetBookingTourGuideByTravelPkgRidRp _tourRp = null;
            GetBookingPickUpByTravelPkgRidRp _pickUpRp = null;
            GetBookingRestaurantByTravelPkgRidRp _restaurantRp = null;
            GetBookingVisaByTravelPkgRidRp _visaRp = null;
            GetBookingPrivatePlaneByTravelPkgRidRp _privatePlaneRp = null;
            GetBookingCheckInServiceByTravelPkgRidRp _checkInRp = null;

            await Task.Run(() => {
                Parallel.Invoke(
                    () => _voucherRp = LoadVoucherData(pBookingRid),
                    () => _passengerRp = LoadPassengerData(pBookingRid),
                    () => _ferryRp = LoadFerryData(pTravelPkgRid),
                    () => _heliRp = LoadHeliData(pTravelPkgRid),
                    () => _airTicketRp = LoadAirTicketData(pTravelPkgRid),
                    () => _addExpRp = LoadAdditionalExpenseData(pTravelPkgRid),
                    () => _showTicketRp = LoadShowTicketData(pTravelPkgRid),
                    () => _roomRp = LoadBookingRoomData(pTravelPkgRid),
                    () => _leadingRp = LoadLeadingData(pTravelPkgRid),
                    () => _tourRp = LoadTourData(pTravelPkgRid),
                    () => _pickUpRp = LoadPickUpData(pTravelPkgRid),
                    () => _restaurantRp = LoadRestaurantData(pTravelPkgRid),
                    () => _visaRp = LoadVisaData(pTravelPkgRid),
                    () => _privatePlaneRp = LoadPrivatePlaneData(pTravelPkgRid),
                    () => _checkInRp = LoadCheckInServiceData(pTravelPkgRid));
            });

            this.LoadVoucherDataCallback(_voucherRp);
            this.LoadPassengerDataCallback(_passengerRp);
            this.LoadFerryDataCallback(_ferryRp);
            this.LoadHeliDataCallback(_heliRp);
            this.LoadAirTicketDataCallback(_airTicketRp);
            this.LoadAdditionalExpenseDataCallback(_addExpRp);
            this.LoadShowTicketDataCallback(_showTicketRp);
            this.LoadRoomBookingDataCallback(_roomRp);
            this.LoadLeadingDataCallback(_leadingRp);
            this.LoadTourDataCallback(_tourRp);
            this.LoadPickUpDataCallback(_pickUpRp);
            this.LoadRestaurantDataCallback(_restaurantRp);
            this.LoadVisaDataCallback(_visaRp);
            this.LoadPrivatePlaneDataCallback(_privatePlaneRp);
            this.LoadCheckInServiceDataCallback(_checkInRp);

            this.LoadBookingRelatedExpTran(pBookingRid);
            this.LoadCashTransfer(pBookingRid);
        }

        private GetVoucherByBookingRidRp LoadVoucherData(long pBookingRid) {
            var _rt = new GetVoucherByBookingRidRt() {
                pBookingRid = pBookingRid,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetVoucherByBookingRid(_rt);
        }

        private void LoadVoucherDataCallback(GetVoucherByBookingRidRp _rp) {
            if (_rp?.wLst?.Length > 0) {
                VoucherLst = new ObservableCollection<SeteVoucherResult>(_rp.wLst.Select(item => new SeteVoucherResult {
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
                }));
            } else {
                VoucherLst = new ObservableCollection<SeteVoucherResult>();
            }

            __oldVoucherLst = new ObservableCollection<SeteVoucherResult>(VoucherLst);
        }

        private GetPassengerByBookingRidRp LoadPassengerData(long pBookingRid) {
            var _rt = new GetPassengerByBookingRidRt() {
                pBookingRid = pBookingRid,
                pType = BookingType.TRAVEL_PACKAGE.ToString(),
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetPassengerByBookingRid(_rt);
        }

        private void LoadPassengerDataCallback(GetPassengerByBookingRidRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                PassengerLst = new ObservableCollection<GetPassengerByBookingRidResult>(_rp.wLst);
                foreach (var result in PassengerLst) {
                    result.wPersonRole = SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType == "PERSON_ROLE" && x.wCode == result.wPersonRole.Trim())?.wTitle;
                }
            } else {
                PassengerLst.Clear();
            }

            wNoOfPassenger = PassengerLst.Count(item => item.wPassengerBookingStatus != "DL");
        }

        private GetBookingFerryByTravelPkgRidRp LoadFerryData(long pTravelPkgRid) {
            var _rt = new GetBookingFerryByTravelPkgRidRt() {
                pTravelPkgRid = pTravelPkgRid,
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pTravelPkgRid <= 0 ? null : __repository.GetBookingFerryByTravelPkgRid(_rt);
        }

        private void LoadFerryDataCallback(GetBookingFerryByTravelPkgRidRp _rp) {
            if (_rp?.msg == "OK")
                BookingFerryLst = _rp.wLst;
            else
                BookingFerryLst = null;
        }

        private GetBookingHeliByTravelPkgRidRp LoadHeliData(long pTravelPkgRid) {
            var _rt = new GetBookingHeliByTravelPkgRidRt() {
                pTravelPkgRid = pTravelPkgRid,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pTravelPkgRid <= 0 ? null : __repository.GetBookingHeliByTravelPkgRid(_rt);
        }

        private void LoadHeliDataCallback(GetBookingHeliByTravelPkgRidRp _rp) {
            BookingHeliLst = new GetBookingHeliByTravelPkgRidResult[0];
            if (_rp?.msg == "OK")
                BookingHeliLst = _rp.wLst;
            else
                BookingHeliLst = null;
        }

        private GetBookingAirTicketByTravelPkgRidRp LoadAirTicketData(long pTravelPkgRid) {
            var _rt = new GetBookingAirTicketByTravelPkgRidRt() {
                pTravelPkgRid = pTravelPkgRid,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pTravelPkgRid <= 0 ? null : __repository.GetBookingAirTicketByTravelPkgRid(_rt);
        }

        private void LoadAirTicketDataCallback(GetBookingAirTicketByTravelPkgRidRp _rp) {
            if (_rp?.msg == "OK")
                BookingAirTicketLst = _rp.wLst;
            else
                BookingAirTicketLst = null;
        }

        private GetBookingShowByTravelPkgRidRp LoadShowTicketData(long pTravelPkgRid) {
            var _rt = new GetBookingShowByTravelPkgRidRt {
                pTravelPkgRid = pTravelPkgRid,
                bPageSize = int.MaxValue,
                bPageNum = 1,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pTravelPkgRid <= 0 ? null : __repository.GetBookingShowByTravelPkgRid(_rt);
        }

        private void LoadShowTicketDataCallback(GetBookingShowByTravelPkgRidRp _rp) {
            if (_rp?.msg == "OK")
                BookingShowLst = _rp.wLst;
            else
                BookingShowLst = null;
        }

        private GetBookingRoomLstRp LoadBookingRoomData(long pTravelPkgRid) {
            var _rt = new GetBookingRoomLstRt {
                pTravelPkgRid = pTravelPkgRid,
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pTravelPkgRid <= 0 ? null : __repository.GetBookingRoomLst(_rt);
        }

        private void LoadRoomBookingDataCallback(GetBookingRoomLstRp _rp) {
            if (_rp?.msg == "OK")
                BookingRoomLst = _rp.wLst;
            else
                BookingRoomLst = null;
        }

        private GetBookingLeadingByTravelPkgRidRp LoadLeadingData(long pTravelPkgRid) {
            var _rt = new GetBookingLeadingByTravelPkgRidRt() {
                pTravelPkgRid = pTravelPkgRid,
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pTravelPkgRid <= 0 ? null : __repository.GetBookingLeadingByTravelPkgRid(_rt);
        }

        private void LoadLeadingDataCallback(GetBookingLeadingByTravelPkgRidRp _rp) {
            if (_rp?.msg == "OK")
                BookingLeadingLst = _rp.wLst;
            else
                BookingLeadingLst = null;
        }

        private GetBookingTourGuideByTravelPkgRidRp LoadTourData(long pTravelPkgRid) {
            var _rt = new GetBookingTourGuideByTravelPkgRidRt() {
                pTravelPkgRid = pTravelPkgRid,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pTravelPkgRid <= 0 ? null : __repository.GetBookingTourGuideByTravelPkgRid(_rt);
        }

        private void LoadTourDataCallback(GetBookingTourGuideByTravelPkgRidRp _rp) {
            if (_rp?.msg == "OK")
                BookingTourLst = _rp.wLst;
            else
                BookingTourLst = null;
        }

        private GetBookingPickUpByTravelPkgRidRp LoadPickUpData(long pTravelPkgRid) {
            var _rt = new GetBookingPickUpByTravelPkgRidRt() {
                pTravelPkgRid = pTravelPkgRid,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pTravelPkgRid <= 0 ? null : __repository.GetBookingPickUpByTravelPkgRid(_rt);
        }

        private void LoadPickUpDataCallback(GetBookingPickUpByTravelPkgRidRp _rp) {
            if (_rp?.msg == "OK") {
                BookingPickupLst = _rp.wLst;
                BookingPickupLst.Foreach(result => {
                    switch (result.wServiceType?.ToUpper()) {
                        case "PU":
                            result.wServiceTypeTitle = Lang.txtPickUpTitle;
                            break;
                        case "DO":
                            result.wServiceTypeTitle = Lang.txtDropOfTitle;
                            break;
                        case "EC":
                            result.wServiceTypeTitle = Lang.txtExpeditedClearance;
                            break;
                        default:
                            result.wServiceTypeTitle = string.Empty;
                            break;
                    }
                });
            } else {
                BookingPickupLst = null;
            }
        }

        private GetBookingRestaurantByTravelPkgRidRp LoadRestaurantData(long pTravelPkgRid) {
            var _rt = new GetBookingRestaurantByTravelPkgRidRt() {
                pTravelPkgRid = pTravelPkgRid,
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pTravelPkgRid <= 0 ? null : __repository.GetBookingRestaurantByTravelPkgRid(_rt);
        }

        private void LoadRestaurantDataCallback(GetBookingRestaurantByTravelPkgRidRp _rp) {
            if (_rp?.msg == "OK")
                BookingRestaurantLst = _rp.wLst;
            else
                BookingRestaurantLst = null;
        }

        private GetBookingVisaByTravelPkgRidRp LoadVisaData(long pTravelPkgRid) {
            var _rt = new GetBookingVisaByTravelPkgRidRt() {
                pTravelPkgRid = pTravelPkgRid,
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pTravelPkgRid <= 0 ? null : __repository.GetBookingVisaByTravelPkgRid(_rt);
        }

        private void LoadVisaDataCallback(GetBookingVisaByTravelPkgRidRp _rp) {
            if (_rp?.msg == "OK")
                BookingVisaLst = _rp.wLst;
            else
                BookingVisaLst = null;
        }

        private GetBookingPrivatePlaneByTravelPkgRidRp LoadPrivatePlaneData(long pTravelPkgRid) {
            var _rt = new GetBookingPrivatePlaneByTravelPkgRidRt() {
                pTravelPkgRid = pTravelPkgRid,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pTravelPkgRid <= 0 ? null : __repository.GetBookingPrivatePlaneByTravelPkgRid(_rt);
        }

        private void LoadPrivatePlaneDataCallback(GetBookingPrivatePlaneByTravelPkgRidRp _rp) {
            if (_rp?.msg == "OK")
                BookingPrivatePlaneLst = _rp.wLst;
            else
                BookingPrivatePlaneLst = null;
        }

        private GetBookingCheckInServiceByTravelPkgRidRp LoadCheckInServiceData(long pTravelPkgRid) {
            var _rt = new GetBookingCheckInServiceByTravelPkgRidRt() {
                pTravelPkgRid = pTravelPkgRid,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pTravelPkgRid <= 0 ? null : __repository.GetBookingCheckInServiceByTravelPkgRid(_rt);
        }

        private void LoadCheckInServiceDataCallback(GetBookingCheckInServiceByTravelPkgRidRp _rp) {
            if (_rp?.msg == "OK")
                BookingCheckInServiceLst = _rp.wLst;
            else
                BookingCheckInServiceLst = null;
        }

        private GetAdditionalExpenseByTravelPkgRidRp LoadAdditionalExpenseData(long pTravelPkgRid) {
            var _rt = new GetAdditionalExpenseByTravelPkgRidRt() {
                pTravelPkgRid = pTravelPkgRid,
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pTravelPkgRid <= 0 ? null : __repository.GetAdditionalExpenseByTravelPkgRid(_rt);
        }

        private void LoadAdditionalExpenseDataCallback(GetAdditionalExpenseByTravelPkgRidRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                var addExpLst = new List<AdditionalExpensesDetails>();
                foreach (var result in _rp.wLst) {
                    var addExp = new AdditionalExpensesDetails {
                        RowID = result.RowID,
                        wDebitDate = result.wDebitDate,
                        wDebitServiceCounter = result.wDebitServiceCounter,
                        wDebitAccount = result.wDebitAccount,
                        wDebitClient = result.wDebitClient,
                        PaymentMethodName = result.PaymentMethodName,
                        wExpenseTypeName = result.wExpenseTypeName,
                        wExpenseSubtypeName = result.wExpenseSubtypeName,
                        wStatusName = result.wStatusName,
                        wTotalAmt = result.wTotalAmt,
                        wOrderNo = result.wOrderNo,
                        wBookingId = result.wBookingRid,
                        wIsUseBlackCard = result.wIsUseBlackCard,
                        wCost = result.wCost,
                        wCrtBy = result.wCrtBy,
                        wCrtDt = result.wCrtDt,
                        wCurrcode = result.wCurrcode,
                        wExpAmt = result.wExpAmt,
                        wExpenseSubtype = result.wExpenseSubtype,
                        wExpenseType = result.wExpenseType,
                        wPaymentMethod = result.wPaymentMethod,
                        wReceiptNo = result.wReceiptNo,
                        wBookingStatus = result.wBookingStatus,
                        wUpdBy = result.wUpdBy,
                        wUpdDt = result.wUpdDt,
                        wRemarks = result.wRemark,
                        wSeqNo = result.wSeqNo,
                        wAgentCode_Display = result.wDebitAccount,
                        wAgentCodeIn = result.wAgentCodeIn,
                        wCreatedByCName = result.wCreatedByCName,
                        wUpdByCName = result.wUpdByCName,
                        wSpaRid = result.wSpaRid,
                        wRestaurantRid = result.wRestaurantRid,
                        wTravelAgencyRid = result.wTravelAgencyRid,
                        wOtherReason = result.wOtherReason.IsNull(string.Empty),
                        wRefNo = result.wRefNo,
                        wBookingRefRid = result.wBookingRefRid,
                    };

                    if (result.wBookingStatus == "CL" || result.wBookingStatus == "RF") {
                        addExp.wCancelReason = result.wCancelReasonCd;
                        addExp.wCancelDt = result.wCancelDt.GetValueOrDefault(DateTime.MinValue);
                        addExp.wCancelDebitDt = result.wCancelDebitDt.GetValueOrDefault(DateTime.MinValue);
                    }

                    addExpLst.Add(addExp);
                }
                UcAdditionalExpensesLstVM.AdditionalExpensesList = addExpLst;
            }

            ShowAddionalExpInProgressMsg();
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
            var hasError = true;

            if (!this.IsBusy) {
                try {
                    // 如果沒有經手人，拋出異常
                    if (pUpdBy <= 0)
                        throw new ArgumentException(Lang.global_msgMissActionCode);

                    this.IsBusy = true;

                    if (string.IsNullOrWhiteSpace(BookingTravelPkgResult.wBookingStatus))
                        BookingTravelPkgResult.wBookingStatus = "P";

                    var _rt = new ActionBookingTravelPkgRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bNonceToken = __nonceGuid,
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pBookingResult = SetBookingResult(BookingTravelPkgResult.wBookingStatus, pUpdBy);
                    _rt.pBookingTravelPkgResult = SetBookingTravelPkgResult(BookingTravelPkgResult.wBookingStatus, pUpdBy);
                    _rt.pPassengerLst = SetPassengerResult(BookingTravelPkgResult.wBookingStatus, pUpdBy);
                    _rt.pPassengerTravelDocLst = SetPassengerTravelDocResult(BookingTravelPkgResult.wBookingStatus, pUpdBy);
                    _rt.pVoucherLst = SetVoucherResult(BookingTravelPkgResult.wBookingStatus, pUpdBy);

                    SetDefualtValue(_rt);

                    //获取扣數櫃台的貨幣
                    _rt.pBookingTravelPkgResult.wCurrCode = this.GetDebitCounterCurrrCode(_rt.pBookingResult.wDebitCounterRid);

                    //datime 转string 转到WCF 解决时区
                    _rt.pBookingResult.wCancelDate = _rt.pBookingResult.wCancelDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                    _rt.pBookingResult.wDepositDebitDate = _rt.pBookingResult.wDepositDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                    _rt.pBookingResult.wCancelDebitDate = _rt.pBookingResult.wCancelDebitDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                    _rt.pBookingResult.wDebitDate = _rt.pBookingResult.wDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                    _rt.pBookingResult.wExpDateTime = _rt.pBookingResult.wExpDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                    _rt.pBookingTravelPkgResult.wStartDate = _rt.pBookingTravelPkgResult.wStartDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                    _rt.pBookingTravelPkgResult.wEndDate = _rt.pBookingTravelPkgResult.wEndDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);

                    var _rp = await Task.Run(() => __repository.ActionBookingTravelPackage(_rt, ParamIn.bActionType));
                    if (_rp.msg != "OK") {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Travel Package Booking Details", ParamIn.bActionType.ToString(), _rp.msg));
                    } else {
                        hasError = false;

                        if (_rp.wBookingRid > 0) {
                            await this.LoadData(_rp.wBookingRid);

                            await this.ReloadBookingData(_rp.wBookingRid);

                            this.SendSMS(_rp.wBookingRid);
                        }
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Travel Package Booking Details", ParamIn.bActionType.ToString(), e.Message));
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
                wBookingType = "TRAVEL_PACKAGE",// booking type is Helicopter need to modified with enum or mLookup table
                wRefNo = BookingResult.wRefNo,
                wGUID = Guid.NewGuid(),
                wDebitCounterRid = UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>(),
                wReqCounterRid = UcStrCounterAndAccountVM.wReqStrCounter.TryParse<long>(),
                wReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested,
                wDebitAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount,
                wReqCustomerRid = UcStrCounterAndAccountVM.wClientRequested.TryParse<long>(),
                wDebitCustomerRid = UcStrCounterAndAccountVM.wDebitClientAccount.TryParse<long>(),
                wApprovalAgentCodeIn = UcStrCounterAndAccountVM.wOwnerCode,
                wReqDepartment = UcStrCounterAndAccountVM.wDepartmentRequested,
                wReqUserRid = UcStrCounterAndAccountVM.wStaffRequested.TryParse<long>(),
                wAsstBooker = UcStrCounterAndAccountVM.ComboText.IsNull(string.Empty),
                wAssBookerTel = UcStrCounterAndAccountVM.wAssistantBookerPhn.IsNull(string.Empty),
                wCrtBy = BookingResult.RowID > 0 ? BookingResult.wCrtBy : pUpdBy,
                wCrtDt = BookingResult.RowID > 0 ? BookingResult.wCrtDt : RollsMary.Share.Utils.Now,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
                wDebitDt = UcDebitDateVM.wDebitDate.GetValueOrDefault(),
                wExpDt = UcDebitDateVM.wExpenseDateTime.GetValueOrDefault(),
                wUseTravelPkg = 'N',
                wTravePkgRid = -1,
                wEventCodeRid = UcStrCounterAndAccountVM.wEventCodeRid,
                wDeptFollwedCd = UcStrCounterAndAccountVM.wDeptFollwedCd.IsNull(string.Empty),
                wStaffTelephone = UcStrCounterAndAccountVM.wStaffTelephone.IsNull(string.Empty),
                wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? UcStrCounterAndAccountVM.wStaffFollwedRid : -1,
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
                wGiftReasonCd = SelectedGiftReasonCd,
                wCoordinator = UcStrCounterAndAccountVM.wCoordinator,
                wIsUser = UcStrCounterAndAccountVM.IsUser ? 'Y' : 'N',
                wUser = UcStrCounterAndAccountVM.wUser,
                wProgramCentreRid = BookingResult.wProgramCentreRid
            };

            if (new string[] { "RF", "CL" }.Contains(pBookingStatus)) {
                _bookingResult.wCancelBy = pUpdBy;
                _bookingResult.wCancelDt = UcDebitDateVM.wCancelDate;
                _bookingResult.wCancelReasonCd = UcDebitDateVM.wCancelReason;

                if (BookingTravelPkgResult.wBookingStatus == "RF")
                    _bookingResult.wCancelDebitDt = UcDebitDateVM.wCancelDebitDate;
            }

            return _bookingResult;
        }

        private GetBookingTravelPackageResult SetBookingTravelPkgResult(string pBookingStatus, long pUpdBy) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            return new GetBookingTravelPackageResult {
                RowID = BookingTravelPkgResult.RowID,
                wBookingRid = BookingTravelPkgResult.wBookingRid,
                wReceiptNo = BookingTravelPkgResult.wReceiptNo.IsNull(string.Empty),
                wOrderNo = BookingTravelPkgResult.wOrderNo.IsNull(string.Empty),
                wExpAmt = BookingTravelPkgResult.wExpAmt,
                wTotalAmt = TotalAmount,
                wTotalCost = TotalCost,
                wRemark = BookingTravelPkgResult.wRemark.IsNull(string.Empty),
                wDeptCd = BookingTravelPkgResult.wDeptCd.IsNull(string.Empty),
                wCurrCode = BookingTravelPkgResult.wCurrCode,
                wSeqNo = BookingTravelPkgResult.wSeqNo,
                wPaymentMethod = PaymentMethod,
                wCrtBy = BookingTravelPkgResult.RowID > 0 ? BookingTravelPkgResult.wCrtBy : pUpdBy,
                wCrtDt = BookingTravelPkgResult.RowID > 0 ? BookingTravelPkgResult.wCrtDt : RollsMary.Share.Utils.Now,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
                wPkgTypeCd = BookingTravelPkgResult.wPkgTypeCd.IsNull(string.Empty),
                wStatus = 'A',
                wTravelAgencyRid = BookingTravelPkgResult.wTravelAgencyRid,
                wStartDt = wStartDate.GetValueOrDefault(),
                wStartDate = wStartDate?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE),
                wEndDt = wEndDate.GetValueOrDefault(),
                wEndDate = wEndDate?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE),
                wDestCd = BookingTravelPkgResult.wDestCd.IsNull(string.Empty),
                wTravelPkgTypeRid = BookingTravelPkgResult.wTravelPkgTypeRid,
                wUnqualifiedRid = BookingTravelPkgResult.wUnqualifiedRid,
                wBookingStatus = pBookingStatus,
                wOldBookingStatus = this.__oldBookingStatus // 返回此值用来判断订单是否被其他用户做了状态转换操作（确认消费等）
            };
        }

        private GetPassengerDetailsResult[] SetPassengerResult(string pBookingStatus, long pUpdBy) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            var _passengerLst = this.PassengerLst.Select(result => new GetPassengerDetailsResult {
                RowID = result.RowID,
                wBookingRid = result.wBookingRid,
                wRoomBookingRid = result.wRoomBookingRid,
                wPersonRid = result.wPersonRid,
                wClientTicketNo = result.wClientTicketNo,
                wStatus = result.wStatus.IsNull("A"),
                wPassengerBookingStatus = result.wPassengerBookingStatus,
                wRemark = result.wRemark.IsNull(string.Empty),
                wRequesterAcc = result.wRequesterAcc > 0 ? result.wRequesterAcc : -1,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
                wCrtBy = result.RowID > 0 ? result.wCrtBy : pUpdBy,
                wCrtDt = result.RowID > 0 ? result.wCrtDt : RollsMary.Share.Utils.Now,
                wType = result.wType.IsNull(BookingType.TRAVEL_PACKAGE.ToString()),
                wAmount = result.wAmount,
                wCost = result.wCost,
                wPassengerSeqNo = result.wPassengerSeqNo,
                wCancelBy = result.wCancelBy,
                wCancelDebitDt = result.wCancelDebitDt,
                wCancelDt = result.wCancelDt,
                wChangeOrderCount = result.wChangeOrderCount,
                wCancelReasonCd = result.wCancelReasonCd,
                wOtherReason = result.wOtherReason.IsNull(string.Empty),
                wIsWaiting = result.wIsWaiting,
                wRouteRid = result.wRouteRid
            }).ToArray();

            if (new[] { "CL", "UQ", "RF" }.Contains(pBookingStatus))
                _passengerLst.Where(item => item.wStatus == "A").Foreach(item => item.wPassengerBookingStatus = "CL");

            //根据大单改变小单的状态，否则会出现大、小单状态不一致的情况
            //e.g. 新建一张单，保存完成后（此时没有客户）， 完成 --> 不保存 --> 添加客户 --> 保存（大单完成，小单处理中）
            if (pBookingStatus != "P" && _passengerLst.Length > 0) {
                foreach (var item in _passengerLst.Where(item => item.wStatus == "A")) {
                    switch (pBookingStatus) {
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
                                item.wPassengerBookingStatus = "CL";
                            break;
                        default:
                            break;
                    }

                }
            }

            return _passengerLst;
        }

        private SetPassengerTravelDocResult[] SetPassengerTravelDocResult(string pBookingStatus, long pUpdBy) {
            return __passengerTravelDocLst.Foreach(item => {
                item.wUpdBy = pUpdBy.ToString();
                item.wUpdDt = RollsMary.Share.Utils.Now;
            }).ToArray();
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

        private void SetDefualtValue(ActionBookingTravelPkgRt rt) {
            string tempStatus = rt.pBookingTravelPkgResult?.wBookingStatus ?? "P";
            if (tempStatus == "P" || tempStatus == "CL" || tempStatus == "UQ" || tempStatus == "RF") {
                rt.pBookingResult.wReqDepartment = (rt.pBookingResult.wReqDepartment = rt.pBookingResult.wReqDepartment ?? "") == "" ? "-1" : rt.pBookingResult.wReqDepartment;
                rt.pBookingTravelPkgResult.wPaymentMethod = (rt.pBookingTravelPkgResult.wPaymentMethod = rt.pBookingTravelPkgResult.wPaymentMethod ?? "DA") == "" ? "DA" : rt.pBookingTravelPkgResult.wPaymentMethod;
                rt.pBookingResult.wDebitDt = rt.pBookingResult.wDebitDt.ToString("yyyy-MM-dd") == "0001-01-01" ? DateTime.Now.Date : rt.pBookingResult.wDebitDt;
                rt.pBookingResult.wExpDt = rt.pBookingResult.wExpDt.ToString("yyyy-MM-dd") == "0001-01-01" ? DateTime.Now : rt.pBookingResult.wExpDt;
            }
        }

        private async Task ReloadBookingData(long? pBookingRid) {
            GetDocumentByRefTableRt.pRefRID = (long)pBookingRid;
            GetDocumentByRefTableRt.pRefTable = "eBooking";

            // Booking Related Expenses Transaction
            UcBookingRelatedExpTranVM.BookingRid = (long)pBookingRid;
            UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
            UcBookingRelatedExpTranVM.Status = 'A';
            UcBookingRelatedExpTranVM.LoadData();

            UcCashTransferVM.BookingRid = (long)pBookingRid;
            await UcCashTransferVM.LoadData();

            TaskSheetLstRt.pRelatedRid = (long)pBookingRid;
            TaskSheetLstRt.pRelatedType = "eBooking";

            await UpdateBookingData(BookingTravelPkgResult.wBookingStatus);

            if (ParamIn.bActionType == ActionType.INSERT)
                ParamIn.bActionType = ActionType.UPDATE;

            ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);

            KeepOldValues();

        }

        private void SendSMS(long pBookingRid) {
            if (ParamIn.bActionType != ActionType.INSERT && BookingTravelPkgResult.wPkgTypeCd == "PACKAGE") {
                if (__originalBookingStatus != BookingTravelPkgResult.wBookingStatus &&
                (BookingTravelPkgResult.wBookingStatus == "C" || BookingTravelPkgResult.wBookingStatus == "RF")) {
                    string _smsTemplateType = "";
                    if (BookingTravelPkgResult.wBookingStatus == "C")
                        _smsTemplateType = SMSTemplateType.SMS_CRM_TRAVELPACKAGEBOOKING;
                    else if (BookingTravelPkgResult.wBookingStatus == "RF")
                        _smsTemplateType = SMSTemplateType.SMS_CRM_TRAVELPACKAGEBOOKING_REFUND;

                    try {
                        CreatePopup(typeof(Share.View.Popup.PopupCRMSMSPreviewView), "", new ModelBase() {
                            bPageActionType = _smsTemplateType,
                            bRowID = pBookingRid,
                            bRefNo = "SMS_CRM_TRAVELPACKAGEBOOKING",
                            bGuid = __nonceGuid
                        }, true);

                        __originalBookingStatus = BookingTravelPkgResult.wBookingStatus;
                    } catch (Exception ex) {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), ex.Message));
                    }
                }
            }
        }
        #endregion

        #region Delete Booking
        private async Task<bool> DeleteBookingResult() {
            bool hasError = true;

            this.IsBusy = true;
            try {
                // 檢查是否輸入經手人
                long _wUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
                if (_wUpdBy <= 0)
                    throw new ArgumentException(Lang.global_msgMissActionCode);

                this.IsBusy = true;

                var result = __oldBookingTravelPkgResult;

                var _rt = new ActionBookingTravelPkgRt {
                    bActionType = 'D',
                    bNonceToken = __nonceGuid,
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };
                _rt.pBookingResult = SetBookingResult(result, _wUpdBy);
                _rt.pBookingTravelPkgResult = SetBookingTravelPkgResult(result, _wUpdBy);

                var _rp = await Task.Run(() => __repository.ActionBookingTravelPackage(_rt, ActionType.DELETE));
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Travel Package Booking Delete", _rp.msg));
                } else {
                    hasError = false;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Travel Package Booking Delete", e.Message));
            } finally {
                this.IsBusy = false;
            }

            return hasError;
        }

        private SetBookingResult SetBookingResult(GetBookingTravelPackageByBookingRidResult result, long pUpdBy) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRid,
                wUpdBy = pUpdBy,
                wCancelBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetBookingTravelPackageResult SetBookingTravelPkgResult(GetBookingTravelPackageByBookingRidResult result, long pUpdBy) {
            return result == null ? null : new GetBookingTravelPackageResult {
                RowID = result.RowID,
                wBookingRid = result.wBookingRid,
                wBookingStatus = string.Compare(result.wBookingStatus, "C", true) == 0 ? "RF" : "CL",
                wOldBookingStatus = result.wBookingStatus, // 此值不能為空
                wStatus = 'T',
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now
            };
        }
        #endregion

        #region Copy Booking
        private void CopyBooking() {
            if (IsTravelPkgBookingCreated()) {
                var _rt = new ActionBookingTravelPkgRt {
                    pBookingResult = SetBookingResult("P", 0),
                    pBookingTravelPkgResult = SetBookingTravelPkgResult("P", 0)
                };

                Before_CloseCommand();
                base.Run_CloseCommand();
                ModelBase _param = new ModelBase() { bData = _rt, bActionType = ActionType.COPY, bFunctionCd = FunctionCd, bRowID = ParamIn.bRowID };
                CreatePopup(typeof(BookingTravelPackageDtlView), string.Empty, _param, true, _param.bActionType);
            }
        }
        #endregion

        #region Update Booking
        private async Task UpdateBookingData(string pBookingStatus) {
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
                    BookingResult.wDepositDebitDt);
                UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = string.Empty;
                UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = string.Empty;

                UcStrCounterAndAccountVM.wEventCodeRid = BookingResult.wEventCodeRid;
                UcDebitDateVM.Status = pBookingStatus;
                UcDebitDateVM.wDebitDate = BookingResult.wDebitDt;
                UcDebitDateVM.wExpenseDateTime = BookingResult.wExpDateTime.TryParse<DateTime>(BookingResult.wExpDt);
                UcDebitDateVM.wCancelDate = BookingResult.wCancelDt;
                UcDebitDateVM.wCancelDebitDate = BookingResult.wCancelDebitDt;
                UcDebitDateVM.wCancelReason = BookingResult.wCancelReasonCd;
                UcDebitDateVM.wOtherReason = BookingResult.wOtherReason;
                SelectedGiftReasonCd = BookingResult.wGiftReasonCd;
            }
        }

        private void UpdateBookingTravelPkgData() {
            if (BookingTravelPkgResult != null) {
                TotalAmount = BookingTravelPkgResult.wTotalAmt;
                TotalCost = BookingTravelPkgResult.wTotalCost;
                PaymentMethod = BookingTravelPkgResult.wPaymentMethod;

                UcDebitDateVM.UcUpdatedbyVM.wUpdByCName = BookingTravelPkgResult.wUpdByCName;
                UcDebitDateVM.UcUpdatedbyVM.wUpdDt = BookingTravelPkgResult.wUpdDt;
                UcDebitDateVM.UcUpdatedbyVM.wCreateDate = BookingTravelPkgResult.wCrtDt;
                UcDebitDateVM.UcUpdatedbyVM.wCreatedByCName = BookingTravelPkgResult.wCreatedByCName;
                UcDebitDateVM.UcUpdatedbyVM.IsShow = true;

                if (!BookingTravelPkgResult.wStartDt.Equals(DateTime.MinValue))
                    wStartDate = BookingTravelPkgResult.wStartDt;

                if (!BookingTravelPkgResult.wEndDt.Equals(DateTime.MinValue))
                    wEndDate = BookingTravelPkgResult.wEndDt;

                if (!string.IsNullOrWhiteSpace(BookingTravelPkgResult.wDeptCd) && CityLst?.Count > 0)
                    DepartureCity = CityLst.FirstOrDefault(x => x.Key == BookingTravelPkgResult.wDeptCd);

                if (!string.IsNullOrWhiteSpace(BookingTravelPkgResult.wDestCd) && CityLst?.Count > 0)
                    DestinationCity = CityLst.FirstOrDefault(x => x.Key == BookingTravelPkgResult.wDestCd);
            }
        }

        private async Task UpdateBookingDataByCopy(SetBookingResult pBookingResult) {
            if (pBookingResult != null) {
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
                BookingResult.wCoordinator = pBookingResult.wCoordinator;
                BookingResult.wIsUser = pBookingResult.wIsUser;
                BookingResult.wUser = pBookingResult.wUser;
                BookingResult.wProgramCentreRid = pBookingResult.wProgramCentreRid;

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
                    BookingResult.wDepositAmt);

                UcStrCounterAndAccountVM.wEventCodeRid = BookingResult.wEventCodeRid;//活动代码
            }
        }

        private void UpdateBookingTravelPkgByCopy(GetBookingTravelPackageResult pBookingTravelPkgResult) {
            if (pBookingTravelPkgResult != null) {
                BookingTravelPkgResult.wExpAmt = pBookingTravelPkgResult.wExpAmt;
                BookingTravelPkgResult.wDeptCd = pBookingTravelPkgResult.wDeptCd;
                BookingTravelPkgResult.wDestCd = pBookingTravelPkgResult.wDestCd;
                BookingTravelPkgResult.wPkgTypeCd = pBookingTravelPkgResult.wPkgTypeCd;
                BookingTravelPkgResult.wReceiptNo = pBookingTravelPkgResult.wReceiptNo;
                BookingTravelPkgResult.wOrderNo = pBookingTravelPkgResult.wOrderNo;
                BookingTravelPkgResult.wTravelAgencyRid = pBookingTravelPkgResult.wTravelAgencyRid;
                BookingTravelPkgResult.wRemark = pBookingTravelPkgResult.wRemark;
                BookingTravelPkgResult.wCurrCode = pBookingTravelPkgResult.wCurrCode;
                BookingTravelPkgResult.wPaymentMethod = pBookingTravelPkgResult.wPaymentMethod;
                wStartDate = pBookingTravelPkgResult.wStartDt;
                wEndDate = pBookingTravelPkgResult.wEndDt;
                TotalAmount = pBookingTravelPkgResult.wTotalAmt;
                TotalCost = pBookingTravelPkgResult.wTotalCost;
                wNoOfPassenger = 0;
                PaymentMethod = pBookingTravelPkgResult.wPaymentMethod;
                if (!string.IsNullOrEmpty(BookingTravelPkgResult.wDeptCd) && CityLst?.Count > 0) {
                    DepartureCity = CityLst.FirstOrDefault(x => x.Key == BookingTravelPkgResult.wDeptCd);
                }
                if (!string.IsNullOrEmpty(BookingTravelPkgResult.wDestCd) && CityLst?.Count > 0) {
                    DestinationCity = CityLst.FirstOrDefault(x => x.Key == BookingTravelPkgResult.wDestCd);
                }
            }
        }
        #endregion

        #region 其他消費
        private async void AddAdditonalExpenses() {
            if (IsTravelPkgBookingCreated()) {
                var _actionRt = new ActionBookingTravelPkgRt {
                    pBookingResult = SetBookingResult("P", 0),
                    pBookingTravelPkgResult = new GetBookingTravelPackageResult { RowID = BookingTravelPkgResult.RowID }
                };
                ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "AdditionalExpenseDetails";
                _param.bMsg = "Travel Package";
                _param.bRowID = BookingTravelPkgResult.wBookingRid;
                _param.bData = _actionRt;
                CreatePopup(typeof(AdditionalExpensesInfoDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                var _rp = await Task.Run(() => LoadAdditionalExpenseData(BookingTravelPkgResult.RowID));
                this.LoadAdditionalExpenseDataCallback(_rp);
            }
        }

        private async void EditAdditonalExpenses(AdditionalExpensesDetails result) {
            if (result?.wBookingRefRid > 0) {
                var _param = new ModelBase() {
                    bRowID = result.wBookingRefRid,
                    bPageActionType = "AdditionalExpenseDetails",
                    bActionType = ActionType.UPDATE,
                    bFunctionCd = FunctionCd
                };
                CreatePopup(typeof(AdditionalExpensesInfoDtlView), string.Empty, _param, true, ActionType.UPDATE, true, false);

                var _rp = await Task.Run(() => LoadAdditionalExpenseData(BookingTravelPkgResult.RowID));
                this.LoadAdditionalExpenseDataCallback(_rp);
            }
        }

        private void DeleteAdditonalExpenses(AdditionalExpensesDetails result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result }, "ADDITIONALEXPENSESLST");
            }
        }

        private async void OnDeleteAdditionalExpenses(AdditionalExpensesDetails result) {
            if (result != null) {
                long _wUpdBy = this.GetUpdByUsrRid();
                if (_wUpdBy > 0) {
                    try {
                        this.IsBusy = true;

                        var _rt = new ActionBookingAdditionalExpensesRt() {
                            bActionType = 'D',
                            bNonceToken = __nonceGuid,
                            bMainCompNo = LoginInfo.wCompMainNo,
                            bIp = LoginInfo.wCurrentIp
                        };
                        _rt.pBookingResult = SetBookingResult(result, _wUpdBy);
                        _rt.pAdditionalExpenseResult = SetAdditionalExpenseResult(result, _wUpdBy);

                        var _actionRp = await Task.Run(() => __repository.ActionBookingAdditionalExpenses(_rt, result.wBookingRefRid, ActionType.DELETE));
                        if (_actionRp.msg != "OK") {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Additional Expenses Booking", ActionType.DELETE.ToString(), _actionRp.msg));
                        } else {
                            var _rp = await Task.Run(() => LoadAdditionalExpenseData(BookingTravelPkgResult.RowID));
                            this.LoadAdditionalExpenseDataCallback(_rp);
                        }
                    } catch (Exception e) {
                        ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Additional Expenses Booking Delete", e.Message));
                    } finally {
                        this.IsBusy = false;
                    }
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
            return result == null ? null : new GetAdditionalExpenseResult {
                RowID = result.RowID,
                wBookingRefRid = result.wBookingRefRid,
                wBookingStatus = "DL",
                wOldBookingStatus = result.wBookingStatus,
                wStatus = 'T',
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now
            };
        }

        private void ShowAddionalExpInProgressMsg(bool pDisplayMsg = false) {
            // 未完成其他消费数量
            var _unCompletedCount = UcAdditionalExpensesLstVM?.AdditionalExpensesList?.Count(x => x.wBookingStatus == "P");
            if (_unCompletedCount > 0) {
                if (pDisplayMsg && BookingTravelPkgResult.wBookingStatus == "C")
                    ShowMessage(DialogType.Information, string.Format(Lang.Msg_AdditionalExpensesInInProgress, _unCompletedCount));
                else
                    AddionalExpInProgressMsg = string.Format(Lang.Msg_AdditionalExpensesInInProgress, _unCompletedCount);
            } else {
                AddionalExpInProgressMsg = string.Empty;
            }
        }
        #endregion

        #region 船票
        public async void AddBookingFerry() {
            if (IsTravelPkgBookingCreated()) {
                var _actionRt = new ActionBookingTravelPkgRt {
                    pBookingResult = SetBookingResult("P", 0),
                    pBookingTravelPkgResult = new GetBookingTravelPackageResult { RowID = BookingTravelPkgResult.RowID }
                };
                var _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "FerryTravelPackage";
                _param.bData = _actionRt;
                CreatePopup(typeof(BookingFerryDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                var _rp = await Task.Run(() => LoadFerryData(BookingTravelPkgResult.RowID));
                this.LoadFerryDataCallback(_rp);
            }
        }

        public async void EditBookingFerry(GetBookingFerryByTravelPkgRidResult result) {
            if (result?.wBookingRid > 0) {
                var _param = new ModelBase() {
                    bRowID = result.wBookingRid,
                    bActionType = ActionType.UPDATE,
                    bFunctionCd = FunctionCd
                };
                CreatePopup(typeof(BookingFerryDtlView), string.Empty, _param, true, ActionType.UPDATE);

                var _rp = await Task.Run(() => LoadFerryData(BookingTravelPkgResult.RowID));
                this.LoadFerryDataCallback(_rp);
            }
        }

        public void DeleteBookingFerry(GetBookingFerryByTravelPkgRidResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result }, "BOOKINGFERRYLST");
            }
        }

        private async void OnDeleteBookingFerry(GetBookingFerryByTravelPkgRidResult result) {
            if (result != null) {
                long _wUpdBy = GetUpdByUsrRid();
                if (_wUpdBy > 0) {
                    try {
                        this.IsBusy = true;

                        var _rt = new ActionBookingFerryRt() {
                            bActionType = 'D',
                            bNonceToken = __nonceGuid,
                            bMainCompNo = LoginInfo.wCompMainNo,
                            bIp = LoginInfo.wCurrentIp
                        };
                        _rt.pBookingResult = SetBookingResult(result, _wUpdBy);
                        _rt.pBookingFerryResult = SetBookingFerryResult(result, _wUpdBy);

                        var _actionRp = await Task.Run(() => __repository.ActionBookingFerry(_rt, ActionType.DELETE));
                        if (_actionRp.msg != "OK") {
                            ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Ferry Delete", _actionRp.msg));
                        } else {
                            var _rp = await Task.Run(() => LoadFerryData(BookingTravelPkgResult.RowID));
                            this.LoadFerryDataCallback(_rp);
                        }
                    } catch (Exception e) {
                        ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Ferry Delete", e.Message));
                    } finally {
                        this.IsBusy = false;
                    }
                }
            }
        }

        private SetBookingResult SetBookingResult(GetBookingFerryByTravelPkgRidResult result, long pUpdBy) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRid,
                wCancelBy = pUpdBy,
                wUpdBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetBookingFerryResult SetBookingFerryResult(GetBookingFerryByTravelPkgRidResult result, long pUpdBy) {
            return result == null ? null : new GetBookingFerryResult {
                RowID = result.RowID,
                wBookingRid = result.wBookingRid,
                wBookingStatus = "DL", // 只有P【處理中】狀態才可以刪除記錄，狀態為T
                wOldBookingStatus = result.wBookingStatus, // 此值不能为空
                wStatus = 'T',
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now
            };
        }
        #endregion

        #region 機票
        public async void AddBookingAirTicket() {
            if (IsTravelPkgBookingCreated()) {
                var _actionRt = new ActionBookingTravelPkgRt {
                    pBookingResult = SetBookingResult("P", 0),
                    pBookingTravelPkgResult = new GetBookingTravelPackageResult { RowID = BookingTravelPkgResult.RowID }
                };
                ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "AirTicketTravelPackage";
                _param.bData = _actionRt;
                CreatePopup(typeof(BookingAirTicketDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                var _rp = await Task.Run(() => LoadAirTicketData(BookingTravelPkgResult.RowID));
                this.LoadAirTicketDataCallback(_rp);
            }
        }

        public async void EditBookingAirTicket(GetBookingAirTicketByTravelPkgRidResult result) {
            if (result?.wBookingRid > 0) {
                var _param = new ModelBase() {
                    bRowID = result.wBookingRid,
                    bActionType = ActionType.UPDATE,
                    bFunctionCd = FunctionCd
                };
                CreatePopup(typeof(BookingAirTicketDtlView), string.Empty, _param, true, ActionType.UPDATE);

                var _rp = await Task.Run(() => LoadAirTicketData(BookingTravelPkgResult.RowID));
                this.LoadAirTicketDataCallback(_rp);
            }
        }

        public void DeleteBookingAirTicket(GetBookingAirTicketByTravelPkgRidResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result }, "BOOKINGAIRTICKETLST");
            }
        }

        private async void OnDeleteBookingAirTicket(GetBookingAirTicketByTravelPkgRidResult result) {
            if (result != null) {
                long _wUpdBy = GetUpdByUsrRid();
                if (_wUpdBy > 0) {
                    try {
                        this.IsBusy = true;

                        var _rt = new ActionBookingAirTicketRt() {
                            bActionType = 'D',
                            bNonceToken = __nonceGuid,
                            bMainCompNo = LoginInfo.wCompMainNo,
                            bIp = LoginInfo.wCurrentIp
                        };
                        _rt.pBookingResult = SetBookingResult(result, _wUpdBy);
                        _rt.pBookingAirTicketResult = SetBookingAirTicketResult(result, _wUpdBy);

                        var _actionRp = await Task.Run(() => __repository.ActionBookingAirTicket(_rt, ActionType.DELETE));
                        if (_actionRp.msg != "OK") {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Air Ticket Delete", ActionType.DELETE.ToString(), _actionRp.msg));
                        } else {
                            var _rp = await Task.Run(() => LoadAirTicketData(BookingTravelPkgResult.RowID));
                            this.LoadAirTicketDataCallback(_rp);
                        }
                    } catch (Exception e) {
                        ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Air Ticket Delete", e.Message));
                    } finally {
                        this.IsBusy = false;
                    }
                }
            }
        }

        private SetBookingResult SetBookingResult(GetBookingAirTicketByTravelPkgRidResult result, long pUpdBy) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRid,
                wCancelBy = pUpdBy,
                wUpdBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetBookingAirTicketResult SetBookingAirTicketResult(GetBookingAirTicketByTravelPkgRidResult result, long pUpdBy) {
            return result == null ? null : new GetBookingAirTicketResult {
                RowID = result.RowID,
                wBookingRid = result.wBookingRid,
                wBookingStatus = "DL",
                wOldBookingStatus = result.wBookingStatus, // 此值不能为空
                wStatus = 'T',
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now
            };
        }
        #endregion

        #region 流動登機
        public async void AddBookingCheckInService() {
            if (IsTravelPkgBookingCreated()) {
                var _actionRt = new ActionBookingTravelPkgRt {
                    pBookingResult = SetBookingResult("P", 0),
                    pBookingTravelPkgResult = new GetBookingTravelPackageResult { RowID = BookingTravelPkgResult.RowID }
                };
                var _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "CheckInServiceTravelPackage";
                _param.bData = _actionRt;
                CreatePopup(typeof(BookingCheckInDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                var _rp = await Task.Run(() => LoadCheckInServiceData(BookingTravelPkgResult.RowID));
                this.LoadCheckInServiceDataCallback(_rp);
            }
        }

        public async void EditBookingCheckInService(GetBookingCheckInServiceByTravelPkgRidResult result) {
            if (result?.wBookingRid > 0) {
                var _param = new ModelBase() {
                    bRowID = result.wBookingRid,
                    bActionType = ActionType.UPDATE,
                    bFunctionCd = FunctionCd
                };
                CreatePopup(typeof(BookingCheckInDtlView), string.Empty, _param, true, ActionType.UPDATE);

                var _rp = await Task.Run(() => LoadCheckInServiceData(BookingTravelPkgResult.RowID));
                this.LoadCheckInServiceDataCallback(_rp);
            }
        }

        public void DeleteBookingCheckInService(GetBookingCheckInServiceByTravelPkgRidResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result }, "BOOKINGCHECKINLST");
            }
        }

        private async void OnDeleteBookingCheckInService(GetBookingCheckInServiceByTravelPkgRidResult result) {
            if (result != null) {
                long _wUpdBy = this.GetUpdByUsrRid();
                if (_wUpdBy > 0) {
                    try {
                        this.IsBusy = true;

                        var _rt = new ActionCheckInServiceRt {
                            bActionType = 'D',
                            bMainCompNo = LoginInfo.wCompMainNo,
                            bNonceToken = __nonceGuid,
                            bIp = LoginInfo.wCurrentIp
                        };
                        _rt.pBookingResult = SetBookingResult(result, _wUpdBy);
                        _rt.pBookingCheckInServiceResult = SetBookingCheckInServiceResult(result, _wUpdBy);
                        _rt.pVoucherLst = null;

                        var _actionRp = await Task.Run(() => __repository.ActionCheckInService(_rt, ActionType.DELETE));
                        if (_actionRp.msg != "OK") {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking CheckIn Service Delete", ActionType.DELETE.ToString(), _actionRp.msg));
                        } else {
                            var _rp = await Task.Run(() => LoadCheckInServiceData(BookingTravelPkgResult.RowID));
                            this.LoadCheckInServiceDataCallback(_rp);
                        }
                    } catch (Exception e) {
                        ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking CheckIn Service Delete", e.Message));
                    } finally {
                        this.IsBusy = false;
                    }
                }
            }
        }

        private SetBookingResult SetBookingResult(GetBookingCheckInServiceByTravelPkgRidResult result, long pUpdBy) {
            return result == null ? null : new SetBookingResult() {
                RowID = result.wBookingRid,
                wCancelBy = pUpdBy,
                wUpdBy = pUpdBy,
                wBookingStatus = "DL"
            };

        }

        private GetBookingCheckInServiceResult SetBookingCheckInServiceResult(GetBookingCheckInServiceByTravelPkgRidResult result, long pUpdBy) {
            return result == null ? null : new GetBookingCheckInServiceResult {
                RowID = result.RowID,
                wBookingRid = result.wBookingRid,
                wBookingStatus = "DL", // 只有P【處理中】狀態才可以刪除記錄，狀態為T
                wOldBookingStatus = result.wBookingStatus, // 此值不能为空
                wStatus = 'T',
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now
            };
        }
        #endregion

        #region 直升機
        public async void AddBookingHeli() {
            if (IsTravelPkgBookingCreated()) {
                var _actionRt = new ActionBookingTravelPkgRt {
                    pBookingResult = SetBookingResult("P", 0),
                    pBookingTravelPkgResult = new GetBookingTravelPackageResult { RowID = BookingTravelPkgResult.RowID }
                };
                var _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "HeliTravelPackage";
                _param.bData = _actionRt;
                CreatePopup(typeof(BookingHeliDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                var _rp = await Task.Run(() => LoadHeliData(BookingTravelPkgResult.RowID));
                this.LoadHeliDataCallback(_rp);
            }
        }

        public async void EditBookingHeli(GetBookingHeliByTravelPkgRidResult result) {
            if (result?.wBookingRid > 0) {
                var _param = new ModelBase() {
                    bRowID = result.wBookingRid,
                    bActionType = ActionType.UPDATE,
                    bFunctionCd = FunctionCd
                };
                CreatePopup(typeof(BookingHeliDtlView), string.Empty, _param, true, ActionType.UPDATE);

                var _rp = await Task.Run(() => LoadHeliData(BookingTravelPkgResult.RowID));
                this.LoadHeliDataCallback(_rp);
            }
        }

        public void DeleteBookingHeli(GetBookingHeliByTravelPkgRidResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result }, "HELICOPTERTICKETBOOKINGLST");
            }
        }

        private async void OnDeleteBookingHeli(GetBookingHeliByTravelPkgRidResult result) {
            if (result != null) {
                long _wUpdBy = this.GetUpdByUsrRid();
                if (_wUpdBy > 0) {
                    try {
                        this.IsBusy = true;

                        var _rt = new ActionBookingHeliRt {
                            bActionType = 'D',
                            bNonceToken = __nonceGuid,
                            bMainCompNo = LoginInfo.wCompMainNo,
                            bIp = LoginInfo.wCurrentIp
                        };
                        _rt.pBookingResult = SetBookingResult(result, _wUpdBy);
                        _rt.pBookingHeliResult = SetBookingHeliResult(result, _wUpdBy);
                        _rt.pVoucherLst = null; // 傳空值，刪除所有使用的消費券

                        var _actionRp = await Task.Run(() => __repository.ActionBookingHeli(_rt, result.wBookingRid, ActionType.DELETE));
                        if (_actionRp.msg != "OK") {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Heli Delete", ActionType.DELETE.ToString(), _actionRp.msg));
                        } else {
                            var _rp = await Task.Run(() => LoadHeliData(BookingTravelPkgResult.RowID));
                            this.LoadHeliDataCallback(_rp);
                        }
                    } catch (Exception e) {
                        ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Heli Delete", e.Message));
                    } finally {
                        this.IsBusy = false;
                    }
                }
            }
        }

        private SetBookingResult SetBookingResult(GetBookingHeliByTravelPkgRidResult result, long pUpdBy) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRid,
                wCancelBy = pUpdBy,
                wUpdBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetBookingHeliResult SetBookingHeliResult(GetBookingHeliByTravelPkgRidResult result, long pUpdBy) {
            return result == null ? null : new GetBookingHeliResult {
                RowID = result.RowID,
                wBookingRid = result.wBookingRid,
                wBookingStatus = "DL", // 只有P【處理中】狀態才可以刪除記錄，狀態為T
                wOldBookingStatus = result.wBookingStatus, // 此值不能为空
                wStatus = 'T',
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now
            };
        }
        #endregion

        #region 警察開路
        public async void AddBookingLeading() {
            if (IsTravelPkgBookingCreated()) {
                var _rt = new ActionBookingTravelPkgRt {
                    pBookingResult = SetBookingResult("P", 0),
                    pBookingTravelPkgResult = new GetBookingTravelPackageResult { RowID = BookingTravelPkgResult.RowID }
                };
                var _param = new ModelBase() {
                    bActionType = ActionType.INSERT,
                    bFunctionCd = FunctionCd,
                    bPageActionType = "LeadingServiceTravelPackage",
                    bData = _rt,
                };

                CreatePopup(typeof(LeadingServiceDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                var _rp = await Task.Run(() => LoadLeadingData(BookingTravelPkgResult.RowID));
                this.LoadLeadingDataCallback(_rp);
            }
        }

        public async void EditBookingLeading(GetBookingLeadingByTravelPkgRidResult result) {
            if (result?.wBookingRid > 0) {
                var _param = new ModelBase() {
                    bRowID = result.wBookingRid,
                    bActionType = ActionType.UPDATE,
                    bFunctionCd = FunctionCd
                };
                CreatePopup(typeof(LeadingServiceDtlView), string.Empty, _param, true, ActionType.UPDATE);

                var _rp = await Task.Run(() => LoadLeadingData(BookingTravelPkgResult.RowID));
                this.LoadLeadingDataCallback(_rp);
            }
        }

        public void DeleteBookingLeading(GetBookingLeadingByTravelPkgRidResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result }, "LEADINGSERVICELST");
            }
        }

        private async void OnDeleteBookingLeading(GetBookingLeadingByTravelPkgRidResult result) {
            if (result != null) {
                long _wUpdBy = this.GetUpdByUsrRid();
                if (_wUpdBy > 0) {
                    try {
                        this.IsBusy = true;

                        var _rt = new ActionBookingLeadingRt {
                            bActionType = 'D',
                            bMainCompNo = LoginInfo.wCompMainNo,
                            bNonceToken = __nonceGuid,
                            bIp = LoginInfo.wCurrentIp
                        };
                        _rt.pBookingResult = SetBookingResult(result, _wUpdBy);
                        _rt.pBookingLeadingResult = SetBookingLeadingResult(result, _wUpdBy);

                        var _actionRp = __repository.ActionBookingLeading(_rt, ActionType.DELETE);
                        if (_actionRp.msg != "OK") {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Leading Delete", ActionType.DELETE.ToString(), _actionRp.msg));
                        } else {
                            var _rp = await Task.Run(() => LoadLeadingData(BookingTravelPkgResult.RowID));
                            this.LoadLeadingDataCallback(_rp);
                        }
                    } catch (Exception e) {
                        ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Leading Delete", e.Message));
                    } finally {
                        this.IsBusy = false;
                    }
                }
            }
        }

        private SetBookingResult SetBookingResult(GetBookingLeadingByTravelPkgRidResult result, long pUpdBy) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRid,
                wCancelBy = pUpdBy,
                wUpdBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetBookingLeadingResult SetBookingLeadingResult(GetBookingLeadingByTravelPkgRidResult result, long pUpdBy) {
            return result == null ? null : new GetBookingLeadingResult {
                RowID = result.RowID,
                wBookingRid = result.wBookingRid,
                wBookingStatus = "DL", // 只有P【處理中】狀態才可以刪除記錄，狀態為T
                wOldBookingStatus = result.wBookingStatus, // 此值不能为空
                wStatus = 'T',
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now
            };
        }
        #endregion

        #region 機場服務
        public async void AddBookingPickUp() {
            if (IsTravelPkgBookingCreated()) {
                var _actionRt = new ActionBookingTravelPkgRt {
                    pBookingResult = SetBookingResult("P", 0),
                    pBookingTravelPkgResult = new GetBookingTravelPackageResult { RowID = BookingTravelPkgResult.RowID }
                };
                var _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.PICKUPSERVICEDTL };
                _param.bPageActionType = "PickupServiceTravelPackage";
                _param.bData = _actionRt;
                CreatePopup(typeof(PickupServiceDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                var _rp = await Task.Run(() => LoadPickUpData(BookingTravelPkgResult.RowID));
                this.LoadPickUpDataCallback(_rp);
            }
        }

        public async void EditBookingPickUp(GetBookingPickUpByTravelPkgRidResult result) {
            if (result?.wBookingRid > 0) {
                var _param = new ModelBase() {
                    bRowID = result.wBookingRid,
                    bActionType = ActionType.UPDATE,
                    bFunctionCd = ViewModelCode.PICKUPSERVICEDTL
                };
                CreatePopup(typeof(PickupServiceDtlView), string.Empty, _param, true, ActionType.UPDATE);

                var _rp = await Task.Run(() => LoadPickUpData(BookingTravelPkgResult.RowID));
                this.LoadPickUpDataCallback(_rp);
            }
        }

        public void DeleteBookingPickUp(GetBookingPickUpByTravelPkgRidResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmCancelBooking, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result }, "PICKUPSERVICELST");
            }
        }

        private async void OnDeleteBookingPickupService(GetBookingPickUpByTravelPkgRidResult result) {
            if (result != null) {
                long _wUpdBy = this.GetUpdByUsrRid();
                if (_wUpdBy > 0) {
                    try {
                        this.IsBusy = true;

                        var _rt = new ActionBookingPickUpRt() {
                            bActionType = 'D',
                            bNonceToken = __nonceGuid,
                            bMainCompNo = LoginInfo.wCompMainNo,
                            bIp = LoginInfo.wCurrentIp
                        };
                        _rt.pBookingResult = SetBookingResult(result, _wUpdBy);
                        _rt.pBookingPickUpResult = SetBookingPickupResult(result, _wUpdBy);
                        _rt.pVoucherLst = null; // 傳空值，刪除所有使用的消費券

                        var _actionRp = __repository.ActionBookingPickUp(_rt, ActionType.DELETE);
                        if (_actionRp.msg != "OK") {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking PickUp Delete", ActionType.DELETE.ToString(), _actionRp.msg));
                        } else {
                            var _rp = await Task.Run(() => LoadPickUpData(BookingTravelPkgResult.RowID));
                            this.LoadPickUpDataCallback(_rp);
                        }
                    } catch (Exception e) {
                        ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking PickUp Delete", e.Message));
                    } finally {
                        this.IsBusy = false;
                    }
                }
            }
        }

        private SetBookingResult SetBookingResult(GetBookingPickUpByTravelPkgRidResult result, long pUpdBy) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRid,
                wCancelBy = pUpdBy,
                wUpdBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetBookingPickUpResult SetBookingPickupResult(GetBookingPickUpByTravelPkgRidResult result, long pUpdBy) {
            return result == null ? null : new GetBookingPickUpResult {
                RowID = result.RowID,
                wBookingRid = result.wBookingRid,
                wBookingStatus = "DL", // 只有P【處理中】狀態才可以刪除記錄，狀態為T
                wOldBookingStatus = result.wBookingStatus, // 此值不能为空
                wStatus = 'T',
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now
            };
        }
        #endregion

        #region 私人飛機
        public async void AddBookingPrivatePlane() {
            if (IsTravelPkgBookingCreated()) {
                var _actionRt = new ActionBookingTravelPkgRt {
                    pBookingResult = SetBookingResult("P", 0),
                    pBookingTravelPkgResult = new GetBookingTravelPackageResult { RowID = BookingTravelPkgResult.RowID }
                };
                ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "PrivatePlaneTravelPackage";
                _param.bData = _actionRt;
                CreatePopup(typeof(BookingPrivatePlaneDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                var _rp = await Task.Run(() => LoadPrivatePlaneData(BookingTravelPkgResult.RowID));
                this.LoadPrivatePlaneDataCallback(_rp);
            }
        }

        public async void EditBookingPrivatePlane(GetBookingPrivatePlaneByTravelPkgRidResult result) {
            if (result?.wBookingRid > 0) {
                var _param = new ModelBase() {
                    bRowID = result.wBookingRid,
                    bActionType = ActionType.UPDATE,
                    bFunctionCd = FunctionCd
                };
                CreatePopup(typeof(BookingPrivatePlaneDtlView), string.Empty, _param, true, ActionType.UPDATE);

                var _rp = await Task.Run(() => LoadPrivatePlaneData(BookingTravelPkgResult.RowID));
                this.LoadPrivatePlaneDataCallback(_rp);
            }
        }

        public void DeleteBookingPrivatePlane(GetBookingPrivatePlaneByTravelPkgRidResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result }, "PRIVATEPLANETICKETBOOKINGLST");
            }
        }

        private async void OnDeleteBookingPrivatePlane(GetBookingPrivatePlaneByTravelPkgRidResult result) {
            if (result != null) {
                long _wUpdBy = this.GetUpdByUsrRid();
                if (_wUpdBy > 0) {
                    try {
                        this.IsBusy = true;

                        var _rt = new ActionBookingPrivatePlaneRt {
                            bActionType = 'D',
                            bNonceToken = __nonceGuid,
                            bMainCompNo = LoginInfo.wCompMainNo,
                            bIp = LoginInfo.wCurrentIp
                        };
                        _rt.pBookingResult = SetBookingResult(result, _wUpdBy);
                        _rt.pBookingPrivatePlaneResult = SetBookingPrivatePlaneResult(result, _wUpdBy);
                        _rt.pVoucherLst = null; // 傳空值，刪除所有使用的消費券

                        var _actionRp = __repository.ActionBookingPrivatePlane(_rt, result.wBookingRid, ActionType.DELETE);
                        if (_actionRp.msg != "OK") {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Private Plane Delete", ActionType.DELETE.ToString(), _actionRp.msg));
                        } else {
                            var _rp = await Task.Run(() => LoadPrivatePlaneData(BookingTravelPkgResult.RowID));
                            this.LoadPrivatePlaneDataCallback(_rp);
                        }
                    } catch (Exception e) {
                        ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Private Plane Delete", e.Message));
                    } finally {
                        this.IsBusy = false;
                    }
                }
            }
        }

        private SetBookingResult SetBookingResult(GetBookingPrivatePlaneByTravelPkgRidResult result, long pUpdBy) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRid,
                wCancelBy = pUpdBy,
                wUpdBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetBookingPrivatePlaneResult SetBookingPrivatePlaneResult(GetBookingPrivatePlaneByTravelPkgRidResult result, long pUpdBy) {
            return result == null ? null : new GetBookingPrivatePlaneResult {
                RowID = result.RowID,
                wBookingRid = result.wBookingRid,
                wBookingStatus = "DL", // 只有P【處理中】狀態才可以刪除記錄，狀態為T
                wOldBookingStatus = result.wBookingStatus, // 此值不能为空
                wStatus = 'T',
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now
            };
        }
        #endregion

        #region 餐廳
        public async void AddBookingRestaurant() {
            if (IsTravelPkgBookingCreated()) {
                var _actionRt = new ActionBookingTravelPkgRt {
                    pBookingResult = SetBookingResult("P", 0),
                    pBookingTravelPkgResult = new GetBookingTravelPackageResult { RowID = BookingTravelPkgResult.RowID }
                };
                ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.BOOKINGRESTAURANTLIST };
                _param.bPageActionType = "RestaurantTravelPackage";
                _param.bData = _actionRt;
                CreatePopup(typeof(BookingRestaurantDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                var _rp = await Task.Run(() => LoadRestaurantData(BookingTravelPkgResult.RowID));
                this.LoadRestaurantDataCallback(_rp);
            }
        }

        public async void EditBookingRestaurant(GetBookingRestaurantByTravelPkgRidResult result) {
            if (result?.wBookingRid > 0) {
                var _param = new ModelBase() {
                    bRowID = result.wBookingRid,
                    bActionType = ActionType.UPDATE,
                    bFunctionCd = ViewModelCode.BOOKINGRESTAURANTLIST
                };
                CreatePopup(typeof(BookingRestaurantDtlView), string.Empty, _param, true, ActionType.UPDATE);

                var _rp = await Task.Run(() => LoadRestaurantData(BookingTravelPkgResult.RowID));
                this.LoadRestaurantDataCallback(_rp);
            }
        }

        public void DeleteBookingRestaurant(GetBookingRestaurantByTravelPkgRidResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result }, "BOOKINGRESTAURANTLIST");
            }
        }

        private async void OnDeleteBookingRestaurant(GetBookingRestaurantByTravelPkgRidResult result) {
            if (result != null) {
                long _wUpdBy = this.GetUpdByUsrRid();
                if (_wUpdBy > 0) {
                    try {
                        this.IsBusy = true;

                        var _rt = new ActionBookingRestaurantRt {
                            bActionType = 'D',
                            bMainCompNo = LoginInfo.wCompMainNo,
                            bNonceToken = __nonceGuid,
                            bIp = LoginInfo.wCurrentIp
                        };
                        _rt.pBookingResult = SetBookingResult(result, _wUpdBy);
                        _rt.pBookingRestaurantResult = SetBookingRestaurantResult(result, _wUpdBy);

                        var _actionRp = await Task.Run(() => __repository.ActionBookingRestaurant(_rt, result.wBookingRid, ActionType.DELETE));
                        if (_actionRp.msg != "OK") {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Restaurant  Delete", ActionType.DELETE.ToString(), _actionRp.msg));
                        } else {
                            var _rp = await Task.Run(() => LoadRestaurantData(BookingTravelPkgResult.RowID));
                            this.LoadRestaurantDataCallback(_rp);
                        }
                    } catch (Exception e) {
                        ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Restaurant  Delete", e.Message));
                    } finally {
                        this.IsBusy = false;
                    }
                }
            }
        }

        private SetBookingResult SetBookingResult(GetBookingRestaurantByTravelPkgRidResult result, long pUpdBy) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRid,
                wUpdBy = pUpdBy,
                wCancelBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetBookingRestaurantResult SetBookingRestaurantResult(GetBookingRestaurantByTravelPkgRidResult result, long pUpdBy) {
            return result == null ? null : new GetBookingRestaurantResult {
                RowID = result.RowID,
                wBookingRid = result.wBookingRid,
                wBookingStatus = string.Compare(result.wBookingStatus, "C", true) == 0 ? "RF" : "CL",
                wOldBookingStatus = result.wBookingStatus, // 此值不能為空
                wStatus = 'T',
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
            };
        }
        #endregion

        #region 門票
        public async void AddBookingShowTicket() {
            if (IsTravelPkgBookingCreated()) {
                var _actionRt = new ActionBookingTravelPkgRt {
                    pBookingResult = SetBookingResult("P", 0),
                    pBookingTravelPkgResult = new GetBookingTravelPackageResult { RowID = BookingTravelPkgResult.RowID }
                };
                var _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "ShowTicketTravelPackage";
                _param.bData = _actionRt;
                CreatePopup(typeof(BookingShowTicketDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                var _rp = await Task.Run(() => LoadShowTicketData(BookingTravelPkgResult.RowID));
                this.LoadShowTicketDataCallback(_rp);
            }
        }

        public async void EditBookingShowTicket(GetBookingShowByTravelPkgRidResult result) {
            if (result?.wBookingRid > 0) {
                var _param = new ModelBase() {
                    bRowID = result.wBookingRid,
                    bActionType = ActionType.UPDATE,
                    bFunctionCd = FunctionCd
                };
                CreatePopup(typeof(BookingShowTicketDtlView), string.Empty, _param, true, ActionType.UPDATE);

                var _rp = await Task.Run(() => LoadShowTicketData(BookingTravelPkgResult.RowID));
                this.LoadShowTicketDataCallback(_rp);
            }
        }

        public void DeleteBookingShowTicket(GetBookingShowByTravelPkgRidResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result }, "BOOKINGSHOWTICKETLST");
            }
        }

        private async void OnDeleteBookingShowTicket(GetBookingShowByTravelPkgRidResult result) {
            if (result != null) {
                long _wUpdBy = this.GetUpdByUsrRid();
                if (_wUpdBy > 0) {
                    try {
                        this.IsBusy = true;

                        var _rt = new ActionBookingShowTicketRt {
                            bActionType = 'D',
                            bNonceToken = __nonceGuid,
                            bMainCompNo = LoginInfo.wCompMainNo,
                            bIp = LoginInfo.wCurrentIp
                        };
                        _rt.pBookingResult = SetBookingResult(result, _wUpdBy);
                        _rt.pBookingShowResult = SetBookingShowResult(result, _wUpdBy);

                        var _actionRp = await Task.Run(() => __repository.ActionBookingShowTicket(_rt, ActionType.DELETE));
                        if (_actionRp.msg != "OK") {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking ShowTicket Delete", ActionType.DELETE.ToString(), _actionRp.msg));
                        } else {
                            var _rp = await Task.Run(() => LoadShowTicketData(BookingTravelPkgResult.RowID));
                            this.LoadShowTicketDataCallback(_rp);
                        }
                    } catch (Exception e) {
                        ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking ShowTicket Delete", e.Message));
                    } finally {
                        this.IsBusy = false;
                    }
                }
            }
        }

        private SetBookingResult SetBookingResult(GetBookingShowByTravelPkgRidResult result, long pUpdBy) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRid,
                wCancelBy = pUpdBy,
                wUpdBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetBookingShowResult SetBookingShowResult(GetBookingShowByTravelPkgRidResult result, long pUpdBy) {
            return result == null ? null : new GetBookingShowResult {
                RowID = result.RowID,
                wBookingRid = result.wBookingRid,
                wBookingStatus = "DL",
                wOldBookingStatus = result.wBookingStatus, // 此值不能为空
                wStatus = 'T',
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now
            };
        }
        #endregion

        #region 導遊
        public async void AddBookingTour() {
            if (IsTravelPkgBookingCreated()) {
                var _actionRt = new ActionBookingTravelPkgRt {
                    pBookingResult = SetBookingResult("P", 0),
                    pBookingTravelPkgResult = new GetBookingTravelPackageResult { RowID = BookingTravelPkgResult.RowID }
                };
                var _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "TourGuideTravelPackage";
                _param.bData = _actionRt;
                CreatePopup(typeof(TourGuideDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                var _rp = await Task.Run(() => LoadTourData(BookingTravelPkgResult.RowID));
                this.LoadTourDataCallback(_rp);
            }
        }

        public async void EditBookingTour(GetBookingTourGuideByTravelPkgRidResult result) {
            if (result?.wBookingRid > 0) {
                var _param = new ModelBase() {
                    bRowID = result.wBookingRid,
                    bActionType = ActionType.UPDATE,
                    bFunctionCd = FunctionCd
                };
                CreatePopup(typeof(TourGuideDtlView), string.Empty, _param, true, ActionType.UPDATE);

                var _rp = await Task.Run(() => LoadTourData(BookingTravelPkgResult.RowID));
                this.LoadTourDataCallback(_rp);
            }
        }

        public void DeleteBookingTour(GetBookingTourGuideByTravelPkgRidResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result }, "TOURGUIDELST");
            }
        }

        private async void OnDeleteBookingTourGuide(GetBookingTourGuideByTravelPkgRidResult result) {
            if (result != null) {
                long _wUpdBy = this.GetUpdByUsrRid();
                if (_wUpdBy > 0) {
                    try {
                        this.IsBusy = true;

                        var _rt = new ActionBookingTourRt {
                            bActionType = 'D',
                            bNonceToken = __nonceGuid,
                            bMainCompNo = LoginInfo.wCompMainNo,
                            bIp = LoginInfo.wCurrentIp
                        };
                        _rt.pBookingResult = SetBookingResult(result, _wUpdBy);
                        _rt.pBookingTourResult = SetBookingTourResult(result, _wUpdBy);

                        var _actionRp = await Task.Run(() => __repository.ActionBookingTour(_rt, ActionType.DELETE));
                        if (_actionRp.msg != "OK") {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Tour Delete", ActionType.DELETE.ToString(), _actionRp.msg));
                        } else {
                            var _rp = await Task.Run(() => LoadTourData(BookingTravelPkgResult.RowID));
                            this.LoadTourDataCallback(_rp);
                        }
                    } catch (Exception e) {
                        ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Tour Delete", e.Message));
                    } finally {
                        this.IsBusy = false;
                    }
                }
            }
        }

        private SetBookingResult SetBookingResult(GetBookingTourGuideByTravelPkgRidResult result, long pUpdBy) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRid,
                wCancelBy = pUpdBy,
                wUpdBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetBookingTourGuideResult SetBookingTourResult(GetBookingTourGuideByTravelPkgRidResult result, long pUpdBy) {
            return result == null ? null : new GetBookingTourGuideResult {
                RowID = result.RowID,
                wBookingRid = result.wBookingRid,
                wBookingStatus = "DL", // 只有P【處理中】狀態才可以刪除記錄，狀態為T
                wOldBookingStatus = result.wBookingStatus, // 此值不能为空
                wStatus = 'T',
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now
            };
        }
        #endregion

        #region 簽證
        public async void AddBookingVisa() {
            if (IsTravelPkgBookingCreated()) {
                var _actionRt = new ActionBookingTravelPkgRt {
                    pBookingResult = SetBookingResult("P", 0),
                    pBookingTravelPkgResult = new GetBookingTravelPackageResult { RowID = BookingTravelPkgResult.RowID }
                };
                ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "VisaTravelPackage";
                _param.bData = _actionRt;
                CreatePopup(typeof(BookingVisaApplicationDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                var _rp = await Task.Run(() => LoadVisaData(BookingTravelPkgResult.RowID));
                this.LoadVisaDataCallback(_rp);
            }
        }

        public async void EditBookingVisa(GetBookingVisaByTravelPkgRidResult result) {
            if (result?.wBookingRid > 0) {
                var _param = new ModelBase() {
                    bRowID = result.wBookingRid,
                    bActionType = ActionType.UPDATE,
                    bFunctionCd = FunctionCd
                };
                CreatePopup(typeof(BookingVisaApplicationDtlView), string.Empty, _param, true, ActionType.UPDATE);

                var _rp = await Task.Run(() => LoadVisaData(BookingTravelPkgResult.RowID));
                this.LoadVisaDataCallback(_rp);
            }
        }

        public void DeleteBookingVisa(GetBookingVisaByTravelPkgRidResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result }, "VISAAPPLICATIONBOOKINGLST");
            }
        }

        private async void OnDeleteBookingVisa(GetBookingVisaByTravelPkgRidResult result) {
            if (result != null) {
                long _wUpdBy = this.GetUpdByUsrRid();
                if (_wUpdBy > 0) {
                    try {
                        this.IsBusy = true;

                        var _rt = new ActionBookingVisaRt() {
                            bActionType = 'D',
                            bNonceToken = __nonceGuid,
                            bMainCompNo = LoginInfo.wCompMainNo,
                            bIp = LoginInfo.wCurrentIp
                        };
                        _rt.pBookingResult = SetBookingResult(result, _wUpdBy);
                        _rt.pBookingVisaResult = SetBookingVisaResult(result, _wUpdBy);

                        var _actionRp = await Task.Run(() => __repository.ActionBookingVisa(_rt, result.wBookingRid, ActionType.DELETE));
                        if (_actionRp.msg != "OK") {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Visa Delete", ActionType.DELETE.ToString(), _actionRp.msg));
                        } else {
                            var _rp = await Task.Run(() => LoadVisaData(BookingTravelPkgResult.RowID));
                            this.LoadVisaDataCallback(_rp);
                        }
                    } catch (Exception e) {
                        ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Visa Delete", e.Message));
                    } finally {
                        this.IsBusy = false;
                    }
                }
            }
        }

        private SetBookingResult SetBookingResult(GetBookingVisaByTravelPkgRidResult result, long pUpdBy) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRid,
                wUpdBy = pUpdBy,
                wCancelBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetBookingVisaResult SetBookingVisaResult(GetBookingVisaByTravelPkgRidResult result, long pUpdBy) {
            return result == null ? null : new GetBookingVisaResult {
                RowId = result.RowId,
                wBookingRid = result.wBookingRid,
                wBookingStatus = "DL", // 只有P【處理中】狀態才可以刪除記錄，狀態為T
                wOldBookingStatus = result.wBookingStatus, // 此值不能为空
                wStatus = 'T',
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now
            };
        }
        #endregion

        #region 房間
        public async void EditBookingRoom(GetBookingRoomLstResult result) {
            ModelBase _param = new ModelBase() {
                bRowID = result.RowID, // 需要傳eBookingRoom.RowID，不能傳wBookingRid
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.HOTELBOOKINGDTL
            };
            CreatePopup(typeof(RoomBookingDtlView), string.Empty, _param, true, ActionType.UPDATE);

            var _rp = await Task.Run(() => LoadBookingRoomData(BookingTravelPkgResult.RowID));
            this.LoadRoomBookingDataCallback(_rp);
        }
        #endregion

        #region 消費券
        public void AddVoucher() {
            if (IsTravelPkgBookingCreated()) {
                ModelBase _param = new ModelBase() { bData = null, bFunctionCd = ViewModelCode.VOUCHERLST };
                CreatePopup(typeof(eVoucherLstView), string.Empty, _param, true);

                this.AddVoucherLstData(_param);
            }
        }

        public void RemoveVoucher(SeteVoucherResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result }, "VOUCHERLST");
            }
        }

        private void AddVoucherLstData(ModelBase pRtn) {
            var _voucherLst = pRtn.bData as List<GetVoucherResult>;

            if (_voucherLst?.Count > 0) {
                foreach (var item in _voucherLst) {
                    if (VoucherLst.Count(x => x.wVoucherRid == item.RowID) == 0) {
                        var rt = new SeteVoucherResult {
                            wBookingRid = BookingTravelPkgResult.wBookingRid,
                            wVoucherRid = item.RowID,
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
                            wCrtBy = base.UpdateUserRid ?? 0,
                            wUpdBy = base.UpdateUserRid ?? 0,
                            wUpdDt = RollsMary.Share.Utils.Now,
                        };

                        VoucherLst.Add(rt);
                    }
                }
            }
        }

        private void OnDeleteVoucher(SeteVoucherResult result) {
            VoucherLst.Remove(result);
            result.wStatus = "T";
        }
        #endregion

        #region 乘客
        public void AddPassenger() {
            if (IsTravelPkgBookingCreated()) {
                var _ucPassenger = CreateUcPassenger(null, true);
                _ucPassenger.GetPassengerDetailsResult.wPassengerSeqNo = PassengerLst.Any() ? Math.Max(PassengerLst.Max(x => x.wPassengerSeqNo.GetValueOrDefault()) + 1, 1) : 1;
                var _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "AddPassengerInfoPageGridDetails";
                _param.bData = _ucPassenger;
                CreatePopup(typeof(UcPassengerInfoView), string.Empty, _param, true, ActionType.INSERT, true, false);

                if (_param.bPageActionType.Equals("AddPassengerInfoPageGridDetails") && _param.bData != null)
                    UpdatePassengerLst(_param);
            }
        }

        public void EditPassenger(GetPassengerByBookingRidResult passenger) {
            var _param = new ModelBase() { bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bRowID = passenger.wPersonRid;
            _param.bPageActionType = "UpdatePassengerInfoPageGridDetails";
            _param.bData = CreateUcPassenger(passenger, false);
            CreatePopup(typeof(UcPassengerInfoView), string.Empty, _param, true, ActionType.UPDATE);

            if (_param.bPageActionType.Equals("UpdatePassengerInfoPageGridDetails") && _param.bData != null)
                UpdatePassengerLst(_param);
        }

        public void DeletePassenger(GetPassengerByBookingRidResult passenger) {
            Check_ActionCodeProcess("DELPASSENGER", new ModelBase() { bData = passenger }, "BOOKINGTRAVELPACKAGEDTL");
        }

        private void OnDeletePassenger(GetPassengerByBookingRidResult passenger) {
            if (passenger != null) {
                passenger.wPassengerBookingStatus = "DL";
                passenger.wStatus = "T";

                //__passengerTravelDocLst.RemoveAll(x => (passenger.RowID > 0 && x.wPassengerDetailsRid == passenger.RowID) || x.wPassengerDetailsRid == passenger.wPassengerSeqNo);

                wNoOfPassenger = PassengerLst.Count(x => x.wStatus == "A" && x.wPassengerBookingStatus != "DL");
            }
        }

        private void UpdatePassengerLst(ModelBase pRtn) {
            var newPassenger = pRtn.bData as UcPassengerInfoModel;
            if (newPassenger?.GetPassengerDetailsResult != null) {
                // 刪除舊記錄
                GetPassengerByBookingRidResult _passenger = null;
                while ((_passenger = PassengerLst.FirstOrDefault(x => (newPassenger.GetPassengerDetailsResult.RowID > 0 && x.RowID == newPassenger.GetPassengerDetailsResult.RowID) || x.wPassengerSeqNo == newPassenger.GetPassengerDetailsResult.wPassengerSeqNo)) != null)
                    PassengerLst.Remove(_passenger);

                _passenger = newPassenger.GetPassengerDetailsResult;
                _passenger.wBookingRid = BookingTravelPkgResult.wBookingRid;

                PassengerLst.Add(_passenger);

                __passengerTravelDocLst.RemoveAll(x => (_passenger.RowID > 0 && x.wPassengerDetailsRid == _passenger.RowID) || x.wPassengerDetailsRid == _passenger.wPassengerSeqNo);

                if (newPassenger.SetPassengerTravelDocResult?.Count > 0)
                    __passengerTravelDocLst.AddRange(newPassenger.SetPassengerTravelDocResult);

                UpdateBookingStatusByPassengerBookingStatus();
                UpdatePassengerStatus(BookingTravelPkgResult.wBookingStatus);

                wNoOfPassenger = PassengerLst.Count(x => x.wStatus == "A" && x.wPassengerBookingStatus != "DL");
            }
        }

        private UcPassengerInfoModel CreateUcPassenger(GetPassengerByBookingRidResult result, bool isNew) {
            var _ucPassenger = new UcPassengerInfoModel() {
                BookingType = BookingType.TRAVEL_PACKAGE,
                wDebitDt = UcDebitDateVM.wDebitDate,
                wExpDt = UcDebitDateVM.wExpenseDateTime,
                ReqAgentCode = UcStrCounterAndAccountVM.wAccountRequested,
                BookingRid = BookingTravelPkgResult.wBookingRid,
                BookingStatus = BookingTravelPkgResult.wBookingStatus
            };

            if (isNew) {
                _ucPassenger.ReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested.TryParse<long>();
                _ucPassenger.GetPassengerDetailsResult = new GetPassengerByBookingRidResult();
                _ucPassenger.GetPassengerDetailsResult.wCrtDt = RollsMary.Share.Utils.Now;
                _ucPassenger.GetPassengerDetailsResult.wCrtBy = base.UpdateUserRid ?? 0;
                _ucPassenger.GetPassengerDetailsResult.RowID = 0;
                _ucPassenger.GetPassengerDetailsResult.wStatus = "A";
            } else {
                if (result != null) {
                    _ucPassenger.PassengerBookingStatus = result.wPassengerBookingStatus;
                    _ucPassenger.ReqAgentCodeIn = result.wRequesterAcc;
                    _ucPassenger.BookingRefNo = Utils.GetPassengerRefNo(BookingResult.wRefNo, result.wPassengerSeqNo);

                    _ucPassenger.GetPassengerDetailsResult = (GetPassengerByBookingRidResult)RollsMary.Share.Utils.CloneObject(result);
                    if (__passengerTravelDocLst.Count > 0)
                        _ucPassenger.SetPassengerTravelDocResult = __passengerTravelDocLst.FindAll(x => x.wSeqNo == result.wPassengerSeqNo);
                }
            }

            return _ucPassenger;
        }

        private void UpdatePassengerStatus(string pBookingStatus) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            var passengerBookingStatus = pBookingStatus == "UQ" || pBookingStatus == "RF" ? "CL" : pBookingStatus;
            PassengerLst.Where(item => item.wStatus == "A" && item.wPassengerBookingStatus != "DL").Foreach(item => item.wPassengerBookingStatus = passengerBookingStatus);
        }

        // 小單全部退款，大單退款
        private void UpdateBookingStatusByPassengerBookingStatus() {
            if (PassengerLst.Count(x => x.wStatus == "A") > 0) {
                if (PassengerLst.Count(x => x.wStatus == "A") == PassengerLst.Count(x => x.wPassengerBookingStatus == "RF" && x.wStatus == "A")) {
                    Run_RefundCommand();
                }
            }
        }
        #endregion

        #region Cash Transfer
        private async void AddCashTransfer() {
            if (__oldBookingTravelPkgResult.wPaymentMethod == PaymentMethod &&
                BookingResult.RowID > 0 &&
                BookingResult?.wDebitAgentCodeIn == UcStrCounterAndAccountVM.wDebitAccount &&
                BookingResult?.wDebitCounterRid == UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>()) {
                var _item = new GetBookingByCashTransferResult() {
                    RowID = BookingResult.RowID,
                    wDebitAgentCodeIn = BookingResult.wDebitAgentCodeIn,
                    wDebitCounterRid = UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>()
                };
                var _param = new ModelBase() { bData = _item, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                CreatePopup(typeof(CashTransferDtlView), string.Empty, _param, true, ActionType.UPDATE);

                UcCashTransferVM.BookingRid = BookingResult.RowID;
                await UcCashTransferVM.LoadData();
                if (UcCashTransferVM.CashTransferLst_UserControlData?.Count() > 0) {
                    BookingTravelPkgResult.wReceiptNo = string.Join(",", UcCashTransferVM.CashTransferLst_UserControlData.Select(x => x.wRefNo));
                    IsPaymentMethod_DC = false;
                }

            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingFirst);
            }
        }

        private async void EditCashTransfer(GetCashTransferLst_UserControlResult result) {
            var _param = new ModelBase() {
                bRowID = result.RowID,
                bActionType = ActionType.UPDATE,
                bFunctionCd = FunctionCd
            };
            CreatePopup(typeof(CashTransferDtlView), string.Empty, _param, true, ActionType.UPDATE);

            UcCashTransferVM.BookingRid = BookingTravelPkgResult.wBookingRid;
            await UcCashTransferVM.LoadData();
        }

        private async void OpenRelatedCashTransfer() {
            if (BookingResult.RowID > 0) {
                var _item = new GetCashTransferByBookingResult() {
                    wOutAgentCodeIn = BookingResult.wDebitAgentCodeIn,
                    wCrtDt = BookingResult.wDebitDt
                };
                var _param = new ModelBase() { bData = _item, bFunctionCd = FunctionCd, bRowID = BookingResult.RowID, bRefNo = "" };
                CreatePopup(typeof(UcRelatedCashTransferView), string.Empty, _param, true);
                if (!string.IsNullOrEmpty(_param.bRefNo) && BookingTravelPkgResult.wReceiptNo != _param.bRefNo)
                    BookingTravelPkgResult.wReceiptNo = _param.bRefNo;

                UcCashTransferVM.BookingRid = BookingResult.RowID;
                await UcCashTransferVM.LoadData();
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveHeliBookingFirst);
            }
        }
        #endregion

        #region Event Funtion
        public void TravelPkgTypeChanged() {
            IsPackageEnable = string.Compare(BookingTravelPkgResult.wPkgTypeCd, "PACKAGE", true) == 0;

            if (!IsPackageEnable)
                BookingTravelPkgResult.wTravelPkgTypeRid = 0;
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
                case "PR": // Program
                    BookingTravelPkgResult.wExpAmt = TotalAmount;
                    break;
                case "GC": //Gifts from company
                    BookingTravelPkgResult.wExpAmt = TotalAmount;
                    break;
                default:
                    BookingTravelPkgResult.wExpAmt = 0;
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


        /// <summary>
        /// Check經手人，如果沒有，提示經手人錯誤，如果有，則返回經手人
        /// </summary>
        /// <returns>經手人</returns>
        private long GetUpdByUsrRid() {
            long _wUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
            if (_wUpdBy <= 0) {
                ShowMessage(DialogType.Warning, Lang.global_msgMissActionCode);
            }

            return _wUpdBy;
        }

        /// <summary>
        /// 預訂是否已保存過一次
        /// </summary>
        /// <returns>如果是新建，未保存，Popup Save Error Message</returns>
        private bool IsTravelPkgBookingCreated() {
            bool _isCreated = true;
            if (BookingTravelPkgResult.RowID <= 0 || BookingTravelPkgResult.wBookingRid <= 0 || BookingTravelPkgResult.RowID <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveTravelPackageBookingFirst);
                _isCreated = false;
            }

            return _isCreated;
        }

        private void LockUnLockFields(string pBookingStatus) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            /* ----- Grid Visibility Common Code Started ----- */
            UpdateGridVisibilityHandler(pBookingStatus);
            //暫時任何情況下都讓用戶加入訂務
            //ucAdditionalExpensesLstVM.IsVisibleAddAdditionalExpBtn = AdditionalExpGridStatusHandler.AddVisibility;
            //ucAdditionalExpensesLstVM.IsVisibleDeleteAdditionalExpBtn = AdditionalExpGridStatusHandler.DeleteVisibility;
            //ucAdditionalExpensesLstVM.IsVisibleEditAdditionalExpBtn = AdditionalExpGridStatusHandler.EditVisibility;
            /* ----- Grid Visibility Common Code Ended ----- */

            IsNotCancelled = true;
            IsReceiptShow = false;
            IsBookingEnable = true;

            UcBookingRelatedExpTranVM.IsVisible = true;

            if (ParamIn.bActionType == ActionType.UPDATE)
                this.SetCopyButtonVisible();

            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete && new[] { "P", "A", "I" }.Contains(pBookingStatus));

            if (string.IsNullOrWhiteSpace(pBookingStatus)) {
                IsReceiptShow = true;
                //COPY 狀態無設置
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = this.PaymentMethod != "PR";
                IsPaymentMethod_DC = this.PaymentMethod != "PR"; // Program付款方式不可以修改
                IsProgramIDEnabled = true;
                return;
            }

            if (pBookingStatus.ToLower().Equals("p")) { // In progress
                IsReceiptShow = true;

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
                UcStrCounterAndAccountVM.IsEnableDepositAmt = true;

                //Booking Date fields
                UcDebitDateVM.IsExpenseDateEnable = true;
                UcDebitDateVM.IsDebitDateEnable = true;
                IsPaymentMethod_DC = (this.SelectedProgram?.Key).TryParse<long>() <= 0;
                IsProgramIDEnabled = true;

                //List Functions
                IsAdditionalEnable = true;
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
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;

                //Booking Date fields
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;

                //Booking General Section
                IsBookingEnable = false;
                IsPaymentMethod_DC = false;
                IsProgramIDEnabled = false;

                //List Functions
                IsAdditionalEnable = true;
            } else if (pBookingStatus.ToLower().Equals("cl")) { // Cancelled
                IsNotCancelled = false;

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

                //Booking Date fields
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;

                //Debit Date Control
                UcDebitDateVM.IsCancelVisible = true;

                //Booking General Section
                IsBookingEnable = false;
                IsPaymentMethod_DC = false;
                IsProgramIDEnabled = false;

                //List Functions
                IsAdditionalEnable = true;
            } else if (pBookingStatus.ToLower().Equals("rf")) { // Refund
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

                //Booking Date fields
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;

                //Debit Date Control
                UcDebitDateVM.IsCancelVisible = true;
                if (pBookingStatus.ToLower().Equals("rf")) {
                    UcDebitDateVM.IsCancelDebitVisible = true;
                }

                //Booking General Section
                IsBookingEnable = false;
                IsPaymentMethod_DC = false;
                IsProgramIDEnabled = false;

                //List Functions
                IsAdditionalEnable = true;
            } else if (pBookingStatus.ToLower().Equals("uq")) { // unqualified
                IsNotCancelled = false;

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

                //Booking Date fields
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;

                //Booking General Section
                IsBookingEnable = false;
                IsPaymentMethod_DC = false;
                IsProgramIDEnabled = false;

                //List Functions
                IsAdditionalEnable = true;
            } else if (pBookingStatus.ToLower().Equals("dl")) {//delete
                                                               //Booking Date fields
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;

                //Booking General Section
                IsBookingEnable = false;
                IsPaymentMethod_DC = false;
                IsProgramIDEnabled = false;

                //List Functions
                IsAdditionalEnable = true;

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
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;

                // Booking Date fields
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;
                IsProgramIDEnabled = false;
            }
        }
        #endregion

        #region VALIDATE OR COMPARE
        private void KeepOldValues() {
            __oldBookingTravelPkgResult = (GetBookingTravelPackageByBookingRidResult)RollsMary.Share.Utils.CloneObject(BookingTravelPkgResult);
            __oldBookingTravelPkgResult.wBookingStatus = BookingTravelPkgResult.wBookingStatus;
            __oldBookingTravelPkgResult.wTotalAmt = TotalAmount;
            __oldBookingTravelPkgResult.wPaymentMethod = PaymentMethod;
            __oldBookingTravelPkgResult.wStartDt = wStartDate.GetValueOrDefault();
            __oldBookingTravelPkgResult.wEndDt = wEndDate.GetValueOrDefault();
            UcStrCounterAndAccountVM.SetOldObject();
        }

        private bool ValidateBooking() {
            if (!IsBookingValid() || !IsBookingTravelPkgValid()) {
                return false;
            }

            return true;
        }

        private bool IsBookingValid() {
            if (!IsAutoCompleteTextBoxValid()) return false;

            if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDebitStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTravelPackage, " " + Lang.wDebitServiceCounter)));
                return false;
            } else if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wReqStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTravelPackage, " " + Lang.wStrCntRequestedForBooking)));
                return false;
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTravelPackage, " " + Lang.wAccountRequest)));
                return false;
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTravelPackage, " " + Lang.wDebitAccount)));
                return false;
            }

            //确认消费时要check確認戶主/授權人
            if (string.Compare(BookingTravelPkgResult.wBookingStatus, "C", true) == 0 && UcStrCounterAndAccountVM.UcAgentVM.AgentData?.wType == "AGENT" && string.IsNullOrEmpty(UcStrCounterAndAccountVM.cmbOwnerText)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTravelPackage, " " + Lang.wAccOwnerAuthorizer)));
                return false;
            }

            string _bookingStatus = BookingTravelPkgResult.wBookingStatus.IsNull("P").ToUpper();
            if (_bookingStatus != "P" && _bookingStatus != "RF" && _bookingStatus != "CL" && _bookingStatus != "UQ") {
                if (string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDepartmentRequested) || UcStrCounterAndAccountVM.wDepartmentRequested.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTravelPackage, " " + Lang.wDepReqForBooking)));
                    return false;
                } else if (UcDebitDateVM.wExpenseDateTime == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTravelPackage, " " + Lang.txtExpenseDateTime)));
                    return false;
                } else if (UcDebitDateVM.wDebitDate == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTravelPackage, " " + Lang.txtDebitDate)));
                    return false;
                }
                if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wCoordinator))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTravelPackage, " " + Lang.wCoordinator)));
                    return false;
                } else if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wUser))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTravelPackage, " " + Lang.wUser)));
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

        private bool IsBookingTravelPkgValid() {
            if (wStartDate > wEndDate) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInvalidInputData, string.Concat(Lang.wTravelPackage, " " + Lang.wStartDate, " " + Lang.wEndDate)));
                return false;
            }

            string _bookingStatus = BookingTravelPkgResult.wBookingStatus.IsNull("P").ToUpper();
            if (_bookingStatus != "P" && _bookingStatus != "RF" && _bookingStatus != "UQ" && _bookingStatus != "CL") {
                if (wStartDate == null || wStartDate == DateTime.MinValue) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTravelPackage, " " + Lang.wStartDate)));
                    return false;
                } else if (wEndDate == null || wEndDate == DateTime.MinValue) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTravelPackage, " " + Lang.wEndDate)));
                    return false;
                } else if (string.IsNullOrEmpty(PaymentMethod) || PaymentMethod.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgPaymentMethodError));
                    return false;
                } else if (string.IsNullOrEmpty(BookingTravelPkgResult.wCurrCode) || BookingTravelPkgResult.wCurrCode.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTravelPackage, " " + Lang.wCurrCode)));
                    return false;
                }
                if ((PaymentMethod == "GC" || PaymentMethod == "GC0") && _bookingStatus != "" && UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTravelPackage, " " + Lang.wStaffReqForBooking)));
                    return false;
                }
            }

            if (!string.IsNullOrEmpty(BookingTravelPkgResult.wDeptCd?.Trim()) && !string.IsNullOrEmpty(BookingTravelPkgResult.wDestCd?.Trim())) {
                if (BookingTravelPkgResult.wDeptCd == BookingTravelPkgResult.wDestCd) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInvalidInputData, string.Concat(Lang.wTravelPackage, " " + Lang.wDeparture, " " + Lang.wDestination)));
                    return false;
                }
            }

            return true;
        }

        private bool CompareVoucherChanges() {
            // Voucher check
            if (VoucherLst != null && __oldVoucherLst != null && __oldVoucherLst.Count != VoucherLst.Count)
                return true;

            return false;
        }

        private bool IsAutoCompleteTextBoxValid() {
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
            //出發城市
            if (DepartureCity == null) {
                if (!string.IsNullOrWhiteSpace(DepartureCityName) && CityLst?.Count > 0) {
                    if (CityLst.Count(obj => obj.Title == DepartureCityName) == 0) {
                        DepartureCityName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgDepartureCityError);
                        return false;
                    } else {
                        DepartureCity = CityLst.FirstOrDefault(dl => dl.Title == DepartureCityName);
                    }
                } else if (!string.IsNullOrWhiteSpace(DepartureCityName) && (CityLst == null || CityLst.Count == 0)) {
                    DepartureCityName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgDepartureCityError);
                    return false;
                }
            }
            //目的地
            if (DestinationCity == null) {
                if (!string.IsNullOrWhiteSpace(DestinationCityName) && CityLst?.Count > 0) {
                    if (CityLst.Count(obj => obj.Title == DestinationCityName) == 0) {
                        DestinationCityName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgDestinationError);
                        return false;
                    } else {
                        DestinationCity = CityLst.FirstOrDefault(dl => dl.Title == DestinationCityName);
                    }
                } else if (!string.IsNullOrWhiteSpace(DestinationCityName) && (CityLst == null || CityLst.Count == 0)) {
                    DestinationCityName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgDestinationError);
                    return false;
                }
            }
            //套票
            if (SelectedTravelPackageType == null) {
                if (!string.IsNullOrWhiteSpace(TravelPackageTypeName) && TravelPackageTypeLst != null) {
                    if (TravelPackageTypeLst.Count(obj => obj.Title == TravelPackageTypeName && obj.IsEnabled) == 0) {
                        TravelPackageTypeName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgPackageTypeError);
                        return false;
                    } else {
                        SelectedTravelPackageType = TravelPackageTypeLst.FirstOrDefault(dl => dl.Title == TravelPackageTypeName && dl.IsEnabled);
                    }
                } else if (!string.IsNullOrWhiteSpace(TravelPackageTypeName) && TravelPackageTypeLst == null) {
                    TravelPackageTypeName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgPackageTypeError);
                    return false;
                }
            }
            //供應商
            if (SelectedSupplier == null) {
                if (!string.IsNullOrWhiteSpace(SupplierName) && TravelAgencyLst?.Count > 0) {
                    if (TravelAgencyLst.Count(obj => obj.Title == SupplierName) == 0) {
                        SupplierName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                        return false;
                    } else {
                        SelectedSupplier = TravelAgencyLst.FirstOrDefault(dl => dl.Title == SupplierName);
                    }
                } else if (!string.IsNullOrWhiteSpace(SupplierName) && (TravelAgencyLst == null || TravelAgencyLst.Count == 0)) {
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
        #endregion
    }
}