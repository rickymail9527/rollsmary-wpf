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

        private ObservableCollection<GetPassengerDetailsByBookingId_BookingResult> __passengerLst;
        public ObservableCollection<GetPassengerDetailsByBookingId_BookingResult> PassengerLst {
            get { return __passengerLst ?? (__passengerLst = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>()); }
            set { Set(() => PassengerLst, ref __passengerLst, value); }
        }

        private GetBookingFerryByTravelPkgRidResult[] __bookingFerryLst;
        public GetBookingFerryByTravelPkgRidResult[] BookingFerryLst {
            get { return __bookingFerryLst; }
            set { Set(() => BookingFerryLst, ref __bookingFerryLst, value); }
        }

        private GetHeliDetailsByPackageIdResult[] __bookingHeliLst;
        public GetHeliDetailsByPackageIdResult[] BookingHeliLst {
            get { return __bookingHeliLst; }
            set { Set(() => BookingHeliLst, ref __bookingHeliLst, value); }
        }

        private GetCheckInServiceResult[] __bookingCheckInServiceLst;
        public GetCheckInServiceResult[] BookingCheckInServiceLst {
            get { return __bookingCheckInServiceLst; }
            set { Set(() => BookingCheckInServiceLst, ref __bookingCheckInServiceLst, value); }
        }

        private GetBookingAirTicketByTravelPkgRidResult[] __bookingAirTicketLst;
        public GetBookingAirTicketByTravelPkgRidResult[] BookingAirTicketLst {
            get { return __bookingAirTicketLst; }
            set { Set(() => BookingAirTicketLst, ref __bookingAirTicketLst, value); }
        }

        private GetRoomBookingLstResult[] __bookingRoomLst;
        public GetRoomBookingLstResult[] BookingRoomLst {
            get { return __bookingRoomLst; }
            set { Set(() => BookingRoomLst, ref __bookingRoomLst, value); }
        }

        private GetBookingShowByTravelPkgRidResult[] __bookingShowLst;
        public GetBookingShowByTravelPkgRidResult[] BookingShowLst {
            get { return __bookingShowLst; }
            set { Set(() => BookingShowLst, ref __bookingShowLst, value); }
        }

        private GetBookingLeadingResult[] __bookingLeadingLst;
        public GetBookingLeadingResult[] BookingLeadingLst {
            get { return __bookingLeadingLst; }
            set { Set(() => BookingLeadingLst, ref __bookingLeadingLst, value); }
        }

        private GetBookingTourDetailsByPackageIdResult[] __bookingTourGuideLst;
        public GetBookingTourDetailsByPackageIdResult[] BookingTourGuideLst {
            get { return __bookingTourGuideLst; }
            set { Set(() => BookingTourGuideLst, ref __bookingTourGuideLst, value); }
        }

        private GetBookingPickUpResult[] __bookingPickupServiceLst;
        public GetBookingPickUpResult[] BookingPickupServiceLst {
            get { return __bookingPickupServiceLst; }
            set { Set(() => BookingPickupServiceLst, ref __bookingPickupServiceLst, value); }
        }

        private GetBookingRestaurantResult[] __bookingRestaurantLst;
        public GetBookingRestaurantResult[] BookingRestaurantLst {
            get { return __bookingRestaurantLst; }
            set { Set(() => BookingRestaurantLst, ref __bookingRestaurantLst, value); }
        }

        private GetBookingVisaResult[] __bookingVisaLst;
        public GetBookingVisaResult[] BookingVisaLst {
            get { return __bookingVisaLst; }
            set { Set(() => BookingVisaLst, ref __bookingVisaLst, value); }
        }

        private GetBookingPrivatePlaneResult[] __bookingPrivatePlaneLst;
        public GetBookingPrivatePlaneResult[] BookingPrivatePlaneLst {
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
                switch (PaymentMethod) {
                    case "DA": //Debit in account
                    case "GC": //Gifts from company
                    case "ST-CASH": //Sun Travel-Cash
                    case "ST-AP": //Sun Travel-Alipay
                    case "ST-BT": //Sun Travel-Bank Transfer
                    case "ST-CC": //Sun Travel-Credit Card
                        BookingTravelPkgResult.wExpAmt = TotalAmount;
                        break;

                    default:
                        BookingTravelPkgResult.wExpAmt = 0;
                        break;
                }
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
            set {
                Set(() => CityLst, ref __cityLst, value);
                this.CitySuggestionProvider = new CitySuggestionProvider(value);
            }
        }

        private CitySuggestionProvider __citySuggestionProvider;
        public CitySuggestionProvider CitySuggestionProvider {
            get { return __citySuggestionProvider; }
            set { Set(() => CitySuggestionProvider, ref __citySuggestionProvider, value); }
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
            set {
                Set(() => TravelPackageTypeLst, ref __travelPackageTypeLst, value);
                this.TravelPackageTypeProvider = new TravelPackageTypeSuggestionProvider(value?.Where(item => item.IsEnabled));
            }
        }

        private TravelPackageTypeSuggestionProvider __travelPackageTypeProvider;
        public TravelPackageTypeSuggestionProvider TravelPackageTypeProvider {
            get { return __travelPackageTypeProvider; }
            private set { Set(() => TravelPackageTypeProvider, ref __travelPackageTypeProvider, value); }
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
            set {
                Set(() => TravelAgencyLst, ref __travelAgencyLst, value);
                this.SupplierSuggestionProvider = new TravelPackageSupplierSuggestionProvider(value?.Where(item => item.IsEnabled));
            }
        }

        private TravelPackageSupplierSuggestionProvider __supplierSuggestionProvider;
        public TravelPackageSupplierSuggestionProvider SupplierSuggestionProvider {
            get { return __supplierSuggestionProvider; }
            private set { Set(() => SupplierSuggestionProvider, ref __supplierSuggestionProvider, value); }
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
                Set(() => PaymentMethod, ref __paymentMethod, value);
                switch (PaymentMethod) {
                    case "DC":
                    case "BT":
                    case "CASH":
                    case "AP": //Alipay
                    case "OS": //Oversea
                        BookingTravelPkgResult.wExpAmt = 0;
                        break;

                    case "DA": //Debit in account
                    case "ST-CASH": //Sun Travel-Cash
                    case "ST-AP": //Sun Travel-Alipay
                    case "ST-BT": //Sun Travel-Bank Transfer
                    case "ST-CC": //Sun Travel-Credit Card
                        BookingTravelPkgResult.wExpAmt = TotalAmount;
                        break;

                    case "GC": //Gifts from company
                        BookingTravelPkgResult.wExpAmt = TotalAmount;
                        break;

                    default:
                        BookingTravelPkgResult.wExpAmt = 0;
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
                BookingTravelPkgResult.wBookingStatus = "P";
                wStartDate = DateTime.Now.Date;
                wEndDate = DateTime.Now.Date;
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
                BookingTravelPkgResult.wBookingStatus = "P";
                BookingResult = new GetBookingResult();
                var _copyActionBookingTravelPkgResult = (ParamIn.bData as ActionBookingTravelPackageRt);
                if (_copyActionBookingTravelPkgResult != null) {
                    //Load 场馆及户口
                    await UpdateBookingDataByCopy(_copyActionBookingTravelPkgResult.pBookingResult);
                    //Load 预订资料
                    UpdateBookingTravelPkgByCopy(_copyActionBookingTravelPkgResult.pBookingTravelPackageResult);
                }
                ParamIn.bActionType = ActionType.INSERT;
            }

            KeepOldValues();

            if (ParamIn != null) {
                this.PageActionType = ParamIn.bActionType;
                UcStrCounterAndAccountVM.PageActionType = this.PageActionType;
            }

            if (PaymentMethod == "DC" && UcCashTransferVM?.CashTransferLst_UserControlData?.Count > 0)
                IsPaymentMethod_DC = false;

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
                (UcDebitDateVM.wDebitDate < BookingResult.wDepositDebitDt)) {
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
                    OnDeletePassenger(pParam.bData as GetPassengerDetailsByBookingId_BookingResult);
                    break;

                case "BOOKINGFERRYLST":
                    OnDeleteBookingFerry(pParam.bData as GetBookingFerryByTravelPkgRidResult);
                    break;

                case "HELICOPTERTICKETBOOKINGLST":
                    OnDeleteBookingHeli(pParam.bData as GetHeliDetailsByPackageIdResult);
                    break;

                case "BOOKINGAIRTICKETLST":
                    OnDeleteBookingAirTicket(pParam.bData as GetBookingAirTicketByTravelPkgRidResult);
                    break;

                case "BOOKINGSHOWTICKETLST":
                    OnDeleteBookingShowTicket(pParam.bData as GetBookingShowByTravelPkgRidResult);
                    break;

                case "LEADINGSERVICELST":
                    OnDeleteBookingLeading(pParam.bData as GetBookingLeadingResult);
                    break;

                case "TOURGUIDELST":
                    OnDeleteBookingTourGuide(pParam.bData as GetBookingTourDetailsByPackageIdResult);
                    break;

                case "PICKUPSERVICELST":
                    OnDeleteBookingPickupService(pParam.bData as GetBookingPickUpResult);
                    break;

                case "BOOKINGRESTAURANTLIST":
                    OnDeleteBookingRestaurant(pParam.bData as GetBookingRestaurantResult);
                    break;

                case "VISAAPPLICATIONBOOKINGLST":
                    OnDeleteBookingVisa(pParam.bData as GetBookingVisaResult);
                    break;

                case "PRIVATEPLANETICKETBOOKINGLST":
                    OnDeleteBookingPrivatePlane(pParam.bData as GetBookingPrivatePlaneResult);
                    break;

                case "BOOKINGCHECKINLST":
                    OnDeleteBookingCheckInService(pParam.bData as GetCheckInServiceResult);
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
            var tours = this.BookingTourGuideLst?.Select(item => new BookingTourGuideInfo {
                ServiceType = Lang.wIsTourGuide,
                Region = item.wRegion,
                DateTime = item.wStartDt
            });
            var pickup = this.BookingPickupServiceLst?.Select(item => new BookingPickupInfo {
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
                Route = $"{item.DepartureAirport} <> {item.ArrivalAirport}",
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

        private void UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    TaskSheetLstRt.pRelateAgentCodeIn = UcStrCounterAndAccountVM.UcAgentVM.wAgentCodeIn;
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

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                         () => _paymentMethodLst = Utils.GetLookupList(CRMConstant.PaymentType),
                         () => _cityLst = Utils.GetLookupList(CRMConstant.City),
                         () => _travelPackageLst = Utils.GetLookupList(CRMConstant.PackageType),
                         () => _giftReasonLst = Utils.GetLookupList(CRMConstant.GiftReason),
                         () => _travelPackageTypeLst = LoadTravelPackageType(),
                         () => _travelAgencyLst = Share.Global.OptionLst.TravelAgency.GetTravelPkgTravelAgencyLst(true));
                });

                PaymentMethodLst = _paymentMethodLst;
                CityLst = _cityLst;
                TravelPackageLst = _travelPackageLst;
                GiftReasonLst = _giftReasonLst;
                TravelPackageTypeLst = _travelPackageTypeLst;
                TravelAgencyLst = _travelAgencyLst;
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
        #endregion

        #region Load Booking
        private async Task<bool> LoadData(long pBookingRid) {
            bool hasError = false;

            if (pBookingRid > 0) {
                try {
                    GetBookingRp _bookingRp = null;
                    GetBookingTravelPackageByBookingRidRp _travelPkgRp = null;

                    await Task.Factory.StartNew(() => {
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
            var _rt = new GetBookingTravelPackageByBookingRidRt() {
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
            GeteVoucherRp _voucherRp = null;
            GetPassengerDetailsByBookingIdRp _passengerRp = null;
            GetBookingFerryByTravelPkgRidRp _ferryRp = null;
            GetHeliDetailsByPackageIdRp _heliRp = null;
            GetBookingAirTicketByTravelPkgRidRp _airTicketRp = null;
            GetAdditionalExpenseByTravelPkgRidRp _addExpRp = null;
            GetBookingShowByTravelPkgRidRp _showTicketRp = null;
            GetRoomBookingLstRp _roomRp = null;
            GetBookingLeadingRp _leadingRp = null;
            GetBookingTourDetailsByPackageIdRp _tourRp = null;
            GetBookingPickUpRp _pickUpRp = null;
            GetBookingRestaurantRp _restaurantRp = null;
            GetBookingVisaRp _visaRp = null;
            GetBookingPrivatePlaneRp _privatePlaneRp = null;
            GetCheckInServiceRp _checkInRp = null;

            await Task.Factory.StartNew(() => {
                Parallel.Invoke(
                    () => _voucherRp = LoadVoucherData(pBookingRid),
                    () => _passengerRp = LoadPassengerData(pBookingRid),
                    () => _ferryRp = LoadFerryData(pTravelPkgRid),
                    () => _heliRp = LoadHeliData(pTravelPkgRid),
                    () => _airTicketRp = LoadAirTicketData(pTravelPkgRid),
                    () => _addExpRp = LoadAdditionalExpenseData(pTravelPkgRid),
                    () => _showTicketRp = LoadShowTicketData(pTravelPkgRid),
                    () => _roomRp = LoadRoomBookingData(pTravelPkgRid),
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

        private GeteVoucherRp LoadVoucherData(long pBookingRid) {
            var _rt = new GeteVoucherRt() {
                pwBookingRid = pBookingRid,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GeteVoucher(_rt);
        }

        private void LoadVoucherDataCallback(GeteVoucherRp _rp) {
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

        private GetPassengerDetailsByBookingIdRp LoadPassengerData(long pBookingRid) {
            var _rt = new GetPassengerDetailsByBookingIdRt() {
                pBookingRid = pBookingRid,
                pwType = BookingType.TRAVEL_PACKAGE.ToString(),
                bPageNum = 1,
                bPageSize = int.MaxValue,
                pwLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetPassengerDetailsId(_rt);
        }

        private void LoadPassengerDataCallback(GetPassengerDetailsByBookingIdRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                PassengerLst = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>(_rp.wLst);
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

        private GetHeliDetailsByPackageIdRp LoadHeliData(long pTravelPkgRid) {
            var _rt = new GetHeliDetailsByPackageIdRt() {
                pwTravelPackageId = pTravelPkgRid,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pTravelPkgRid <= 0 ? null : __repository.GetHeliDetailsByPackageId(_rt);
        }

        private void LoadHeliDataCallback(GetHeliDetailsByPackageIdRp _rp) {
            BookingHeliLst = new GetHeliDetailsByPackageIdResult[0];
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

        private GetRoomBookingLstRp LoadRoomBookingData(long pTravelPkgRid) {
            var _rt = new GetRoomBookingLstRt {
                pTravelPkgRid = pTravelPkgRid,
                bPageNum = 1,
                bPageSize = int.MaxValue,

                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pTravelPkgRid <= 0 ? null : __repository.GetRoomBookingLst(_rt);
        }

        private void LoadRoomBookingDataCallback(GetRoomBookingLstRp _rp) {
            if (_rp?.msg == "OK")
                BookingRoomLst = _rp.wLst;
            else
                BookingRoomLst = null;
        }

        private GetBookingLeadingRp LoadLeadingData(long pTravelPkgRid) {
            var _rt = new GetBookingLeadingRt() {
                pTravelPackageRid = pTravelPkgRid,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pTravelPkgRid <= 0 ? null : __repository.GetBookingLeading(_rt);
        }

        private void LoadLeadingDataCallback(GetBookingLeadingRp _rp) {
            if (_rp?.msg == "OK")
                BookingLeadingLst = _rp.wLst;
            else
                BookingLeadingLst = null;
        }

        private GetBookingTourDetailsByPackageIdRp LoadTourData(long pTravelPkgRid) {
            var _rt = new GetBookingTourDetailsByPackageIdRt() {
                pwTravelPackageId = pTravelPkgRid,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pTravelPkgRid <= 0 ? null : __repository.GetBookingTourDetailsByPackageId(_rt);
        }

        private void LoadTourDataCallback(GetBookingTourDetailsByPackageIdRp _rp) {
            if (_rp?.msg == "OK")
                BookingTourGuideLst = _rp.wLst;
            else
                BookingTourGuideLst = null;
        }

        private GetBookingPickUpRp LoadPickUpData(long pTravelPkgRid) {
            var _rt = new GetBookingPickUpRt() {
                pTravelPackageRid = pTravelPkgRid,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pTravelPkgRid <= 0 ? null : __repository.GetBookingPickUp(_rt);
        }

        private void LoadPickUpDataCallback(GetBookingPickUpRp _rp) {
            if (_rp?.msg == "OK") {
                BookingPickupServiceLst = _rp.wLst;
                BookingPickupServiceLst.Foreach(result => {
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
                BookingPickupServiceLst = null;
            }
        }

        private GetBookingRestaurantRp LoadRestaurantData(long pTravelPkgRid) {
            var _rt = new GetBookingRestaurantRt() {
                pTravelPackageRid = pTravelPkgRid,
                bLangCd = LoginInfo.wUsrSysLang,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pTravelPkgRid <= 0 ? null : __repository.GetBookingRestaurant(_rt);
        }

        private void LoadRestaurantDataCallback(GetBookingRestaurantRp _rp) {
            BookingRestaurantLst = new GetBookingRestaurantResult[0];
            if (_rp?.msg == "OK")
                BookingRestaurantLst = _rp.wLst;
            else
                BookingRestaurantLst = null;
        }

        private GetBookingVisaRp LoadVisaData(long pTravelPkgRid) {
            var _rt = new GetBookingVisaRt() {
                pBookingStatus = "",
                pTravelPackageRid = pTravelPkgRid,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pTravelPkgRid <= 0 ? null : __repository.GetBookingVisa(_rt);
        }

        private void LoadVisaDataCallback(GetBookingVisaRp _rp) {
            if (_rp?.msg == "OK")
                BookingVisaLst = _rp.wLst;
            else
                BookingVisaLst = null;
        }

        private GetBookingPrivatePlaneRp LoadPrivatePlaneData(long pTravelPkgRid) {
            var _rt = new GetBookingPrivatePlaneRt() {
                pTravelPackageRid = pTravelPkgRid,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pTravelPkgRid <= 0 ? null : __repository.GetBookingPrivatePlane(_rt);
        }

        private void LoadPrivatePlaneDataCallback(GetBookingPrivatePlaneRp _rp) {
            if (_rp?.msg == "OK")
                BookingPrivatePlaneLst = _rp.wLst;
            else
                BookingPrivatePlaneLst = null;
        }

        private GetCheckInServiceRp LoadCheckInServiceData(long pTravelPkgRid) {
            var _rt = new GetCheckInServiceRt() {
                pBookingRid = 0,
                pPackageId = pTravelPkgRid,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pTravelPkgRid <= 0 ? null : __repository.GetCheckinService(_rt);
        }

        private void LoadCheckInServiceDataCallback(GetCheckInServiceRp _rp) {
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

                    var _rt = new ActionBookingTravelPackageRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bNonceToken = __nonceGuid,
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pBookingResult = SetBookingResult(BookingTravelPkgResult.wBookingStatus, pUpdBy);
                    _rt.pBookingTravelPackageResult = SetBookingTravelPkgResult(BookingTravelPkgResult.wBookingStatus, pUpdBy);
                    _rt.pPassengerDetailsResult = SetPassengerResult(BookingTravelPkgResult.wBookingStatus, pUpdBy);
                    _rt.pSetPassengerTravelDocResult = SetPassengerTravelDocResult(BookingTravelPkgResult.wBookingStatus, pUpdBy);
                    _rt.pVoucherResult = SetVoucherResult(BookingTravelPkgResult.wBookingStatus, pUpdBy);

                    SetDefualtValue(_rt);

                    //获取扣數櫃台的貨幣
                    _rt.pBookingTravelPackageResult.wCurrCode = this.GetDebitCounterCurrrCode(_rt.pBookingResult.wDebitCounterRid);

                    //datime 转string 转到WCF 解决时区
                    _rt.pBookingResult.wCancelDate = _rt.pBookingResult.wCancelDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                    _rt.pBookingResult.wDepositDebitDate = _rt.pBookingResult.wDepositDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                    _rt.pBookingResult.wCancelDebitDate = _rt.pBookingResult.wCancelDebitDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                    _rt.pBookingResult.wDebitDate = _rt.pBookingResult.wDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                    _rt.pBookingResult.wExpDateTime = _rt.pBookingResult.wExpDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                    _rt.pBookingTravelPackageResult.wStartDate = _rt.pBookingTravelPackageResult.wStartDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                    _rt.pBookingTravelPackageResult.wEndDate = _rt.pBookingTravelPackageResult.wEndDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);

                    var _rp = await Task.Factory.StartNew(() => __repository.ActionBookingTravelPackage(_rt, ParamIn.bActionType));
                    if (_rp.msg != "OK") {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Travel Package Booking Details", ParamIn.bActionType.ToString(), _rp.msg));
                    } else {
                        hasError = false;

                        if (_rp.wBookingRid > 0) {
                            await this.LoadData(_rp.wBookingRid.GetValueOrDefault());

                            await this.ReloadBookingData(_rp.wBookingRid);

                            this.SendSMS(_rp.wBookingRid.GetValueOrDefault());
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
                wUser = UcStrCounterAndAccountVM.wUser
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

        private SetPassengerDetailsResult[] SetPassengerResult(string pBookingStatus, long pUpdBy) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            var _passengerLst = this.PassengerLst.Select(result => new SetPassengerDetailsResult {
                RowID = result.RowID,
                wBookingRid = result.wBookingRid,
                wRoomBookingRid = result.wRoomBookingRid,
                wCasinoCardRid = result.wCasinoCardRid,
                wPersonRid = result.wPersonRid,
                wPersonTravelDocRid = result.wPersonTravelDocRid,
                wTakeOffDt = result.wTakeOffDt,
                wClientTicketNo = result.wClientTicketNo,
                wStatus = result.wStatus.IsNull("A"),
                wPassengerBookingStatus = result.wPassengerBookingStatus,
                wAirTicketGroupBookingRid = result.wAirTicketGroupBookingRid,
                wDestination = result.wDestination.IsNull(string.Empty),
                wRemark = result.wRemark.IsNull(string.Empty),
                wCheckInServiceBookingRid = result.wCheckInServiceBookingRid,
                wDepartFlightNo = result.wDepartFlightNo.IsNull(string.Empty),
                wAirlineId = result.wAirlineId.IsNull(string.Empty),
                wPrivatePlaneBookingId = result.wPrivatePlaneBookingId,
                wRequesterAcc = result.wRequesterAcc > 0 ? result.wRequesterAcc : -1,
                wClientBookingId = result.wClientBookingId,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
                wCrtBy = result.RowID > 0 ? result.wCrtBy : pUpdBy,
                wCrtDt = result.RowID > 0 ? result.wCrtDt : RollsMary.Share.Utils.Now,
                wType = result.wType.IsNull(BookingType.TRAVEL_PACKAGE.ToString()),
                wAmount = result.wAmount,
                wCost = result.wCost,
                wIsValidDateLessThanSixMnth = result.wIsValidDateLessThanSixMnth == 'Y' ? 'Y' : 'N',
                wRefRid = result.wRefRid,
                wPassengerSeqNo = result.wPassengerSeqNo,
                wCancelBy = result.wCancelBy,
                wCancelDebitDt = result.wCancelDebitDt,
                wCancelDt = result.wCancelDt,
                wChangeOrderCount = result.wChangeOrderCount,
                wCancelReasonCd = result.wCancelReasonCd,
                wOtherReason = result.wOtherReason.IsNull(string.Empty),
                wIsWaiting = result.wIsWaiting,
                wRouteRid = result.wRouteRid,
                wExpiryDt = result.wExpiryDt,
                wOrderNo = string.Empty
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

        private void SetDefualtValue(ActionBookingTravelPackageRt rt) {
            string tempStatus = rt.pBookingTravelPackageResult?.wBookingStatus ?? "P";
            if (tempStatus == "P" || tempStatus == "CL" || tempStatus == "UQ" || tempStatus == "RF") {
                rt.pBookingResult.wReqDepartment = (rt.pBookingResult.wReqDepartment = rt.pBookingResult.wReqDepartment ?? "") == "" ? "-1" : rt.pBookingResult.wReqDepartment;
                rt.pBookingTravelPackageResult.wPaymentMethod = (rt.pBookingTravelPackageResult.wPaymentMethod = rt.pBookingTravelPackageResult.wPaymentMethod ?? "DA") == "" ? "DA" : rt.pBookingTravelPackageResult.wPaymentMethod;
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

                var _rt = new ActionBookingTravelPackageRt {
                    bActionType = 'D',
                    bNonceToken = __nonceGuid,
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };
                _rt.pBookingResult = SetBookingResult(result, _wUpdBy);
                _rt.pBookingTravelPackageResult = SetBookingTravelPkgResult(result, _wUpdBy);

                var _rp = await Task.Factory.StartNew(() => __repository.ActionBookingTravelPackage(_rt, ActionType.DELETE));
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
                var _rt = new ActionBookingTravelPackageRt {
                    pBookingResult = SetBookingResult("P", 0),
                    pBookingTravelPackageResult = SetBookingTravelPkgResult("P", 0)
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
                wStartDate = pBookingTravelPkgResult.wStartDt;
                wEndDate = pBookingTravelPkgResult.wEndDt;
                TotalAmount = pBookingTravelPkgResult.wTotalAmt;
                TotalCost = pBookingTravelPkgResult.wTotalCost;
                wNoOfPassenger = 0;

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
                var _actionRt = new ActionBookingTravelPackageRt {
                    pBookingResult = SetBookingResult("P", 0),
                    pBookingTravelPackageResult = new GetBookingTravelPackageResult { RowID = BookingTravelPkgResult.RowID }
                };
                ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "AdditionalExpenseDetails";
                _param.bMsg = "Travel Package";
                _param.bRowID = BookingTravelPkgResult.wBookingRid;
                _param.bData = _actionRt;
                CreatePopup(typeof(AdditionalExpensesInfoDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                var _rp = await Task.Factory.StartNew(() => LoadAdditionalExpenseData(BookingTravelPkgResult.RowID));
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

                var _rp = await Task.Factory.StartNew(() => LoadAdditionalExpenseData(BookingTravelPkgResult.RowID));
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

                        var _actionRp = await Task.Factory.StartNew(() => __repository.ActionBookingAdditionalExpenses(_rt, result.wBookingRefRid, ActionType.DELETE));
                        if (_actionRp.msg != "OK") {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Additional Expenses Booking", ActionType.DELETE.ToString(), _actionRp.msg));
                        } else {
                            var _rp = await Task.Factory.StartNew(() => LoadAdditionalExpenseData(BookingTravelPkgResult.RowID));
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
                var _actionRt = new ActionBookingTravelPackageRt {
                    pBookingResult = SetBookingResult("P", 0),
                    pBookingTravelPackageResult = new GetBookingTravelPackageResult { RowID = BookingTravelPkgResult.RowID }
                };
                var _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "FerryTravelPackage";
                _param.bData = _actionRt;
                CreatePopup(typeof(BookingFerryDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                var _rp = await Task.Factory.StartNew(() => LoadFerryData(BookingTravelPkgResult.RowID));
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

                var _rp = await Task.Factory.StartNew(() => LoadFerryData(BookingTravelPkgResult.RowID));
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

                        var _actionRp = await Task.Factory.StartNew(() => __repository.ActionBookingFerry(_rt, ActionType.DELETE));
                        if (_actionRp.msg != "OK") {
                            ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Ferry Delete", _actionRp.msg));
                        } else {
                            var _rp = await Task.Factory.StartNew(() => LoadFerryData(BookingTravelPkgResult.RowID));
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
                var _actionRt = new ActionBookingTravelPackageRt {
                    pBookingResult = SetBookingResult("P", 0),
                    pBookingTravelPackageResult = new GetBookingTravelPackageResult { RowID = BookingTravelPkgResult.RowID }
                };
                ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "AirTicketTravelPackage";
                _param.bData = _actionRt;
                CreatePopup(typeof(BookingAirTicketDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                var _rp = await Task.Factory.StartNew(() => LoadAirTicketData(BookingTravelPkgResult.RowID));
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

                var _rp = await Task.Factory.StartNew(() => LoadAirTicketData(BookingTravelPkgResult.RowID));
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

                        var _actionRp = await Task.Factory.StartNew(() => __repository.ActionBookingAirTicket(_rt, ActionType.DELETE));
                        if (_actionRp.msg != "OK") {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Air Ticket Delete", ActionType.DELETE.ToString(), _actionRp.msg));
                        } else {
                            var _rp = await Task.Factory.StartNew(() => LoadAirTicketData(BookingTravelPkgResult.RowID));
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
                var _actionRt = new ActionBookingTravelPackageRt {
                    pBookingResult = SetBookingResult("P", 0),
                    pBookingTravelPackageResult = new GetBookingTravelPackageResult { RowID = BookingTravelPkgResult.RowID }
                };
                var _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "CheckInServiceTravelPackage";
                _param.bData = _actionRt;
                CreatePopup(typeof(BookingCheckInDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                var _rp = await Task.Factory.StartNew(() => LoadCheckInServiceData(BookingTravelPkgResult.RowID));
                this.LoadCheckInServiceDataCallback(_rp);
            }
        }

        public async void EditBookingCheckInService(GetCheckInServiceResult result) {
            if (result?.wBookingRid > 0) {
                var _param = new ModelBase() {
                    bRowID = result.wBookingRid,
                    bActionType = ActionType.UPDATE,
                    bFunctionCd = FunctionCd
                };
                _param.bPageActionType = "CheckInServiceTravelPackage";
                CreatePopup(typeof(BookingCheckInDtlView), string.Empty, _param, true, ActionType.UPDATE);

                var _rp = await Task.Factory.StartNew(() => LoadCheckInServiceData(BookingTravelPkgResult.RowID));
                this.LoadCheckInServiceDataCallback(_rp);
            }
        }

        public void DeleteBookingCheckInService(GetCheckInServiceResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result }, "BOOKINGCHECKINLST");
            }
        }

        private async void OnDeleteBookingCheckInService(GetCheckInServiceResult result) {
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
                        _rt.pGetCheckInServiceResult = SetBookingCheckInServiceResult(result, _wUpdBy);
                        _rt.pVoucherResult = null;

                        var _actionRp = __repository.ActionCheckInService(_rt, ActionType.DELETE);
                        if (_actionRp.msg != "OK") {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Check-In Service  Delete", ActionType.DELETE.ToString(), _actionRp.msg));
                        } else {
                            var _rp = await Task.Factory.StartNew(() => LoadCheckInServiceData(BookingTravelPkgResult.RowID));
                            this.LoadCheckInServiceDataCallback(_rp);
                        }
                    } catch (Exception e) {
                        ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Check-In Service  Delete", e.Message));
                    } finally {
                        this.IsBusy = false;
                    }
                }
            }
        }

        private SetBookingResult SetBookingResult(GetCheckInServiceResult result, long pUpdBy) {
            return result == null ? null : new SetBookingResult() {
                RowID = result.wBookingRid,
                wUpdBy = pUpdBy,
                wCancelBy = pUpdBy,
                wBookingStatus = "DL"
            };

        }

        private GetCheckInServiceResult SetBookingCheckInServiceResult(GetCheckInServiceResult result, long pUpdBy) {
            return result == null ? null : new GetCheckInServiceResult {
                RowID = result.RowID,
                wBookingRid = result.wBookingRid,
                wBookingStatus = "DL",
                wStatus = 'T',
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
            };
        }
        #endregion

        #region 直升機
        public async void AddBookingHeli() {
            if (IsTravelPkgBookingCreated()) {
                var _actionRt = new ActionBookingTravelPackageRt {
                    pBookingResult = SetBookingResult("P", 0),
                    pBookingTravelPackageResult = new GetBookingTravelPackageResult { RowID = BookingTravelPkgResult.RowID }
                };
                var _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "HeliTravelPackage";
                _param.bData = _actionRt;
                CreatePopup(typeof(BookingHeliDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                var _rp = await Task.Factory.StartNew(() => LoadHeliData(BookingTravelPkgResult.RowID));
                this.LoadHeliDataCallback(_rp);
            }
        }

        public async void EditBookingHeli(GetHeliDetailsByPackageIdResult result) {
            if (result?.wBookingRid > 0) {
                var _param = new ModelBase() {
                    bRowID = result.wBookingRid,
                    bActionType = ActionType.UPDATE,
                    bFunctionCd = FunctionCd
                };
                CreatePopup(typeof(BookingHeliDtlView), string.Empty, _param, true, ActionType.UPDATE);

                var _rp = await Task.Factory.StartNew(() => LoadHeliData(BookingTravelPkgResult.RowID));
                this.LoadHeliDataCallback(_rp);
            }
        }

        public void DeleteBookingHeli(GetHeliDetailsByPackageIdResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result }, "HELICOPTERTICKETBOOKINGLST");
            }
        }

        private async void OnDeleteBookingHeli(GetHeliDetailsByPackageIdResult result) {
            if (result != null) {
                long _wUpdBy = this.GetUpdByUsrRid();
                if (_wUpdBy > 0) {
                    try {
                        this.IsBusy = true;

                        var _rt = new ActionBookingHeliRt {
                            bActionType = 'D',
                            bMainCompNo = LoginInfo.wCompMainNo,
                            bNonceToken = __nonceGuid,
                            bIp = LoginInfo.wCurrentIp
                        };
                        _rt.pBookingResult = SetBookingResult(result, _wUpdBy);
                        _rt.pBookingHeliResult = SetBookingHeliResult(result, _wUpdBy);

                        var _actionRp = __repository.ActionBookingHeli(_rt, 0, ActionType.DELETE);
                        if (_actionRp.msg != "OK") {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Heli Delete", ActionType.DELETE.ToString(), _actionRp.msg));
                        } else {
                            var _rp = await Task.Factory.StartNew(() => LoadHeliData(BookingTravelPkgResult.RowID));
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

        private SetBookingResult SetBookingResult(GetHeliDetailsByPackageIdResult result, long pUpdBy) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRid,
                wCancelBy = pUpdBy,
                wUpdBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetBookingHeliResult SetBookingHeliResult(GetHeliDetailsByPackageIdResult result, long pUpdBy) {
            return result == null ? null : new GetBookingHeliResult {
                RowID = result.RowID,
                wBookingRid = result.wBookingRid,
                wBookingStatus = "DL",
                wStatus = 'T',
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
            };
        }
        #endregion

        #region 警察開路
        public async void AddBookingLeading() {
            if (IsTravelPkgBookingCreated()) {
                var _actionRt = new ActionBookingTravelPackageRt {
                    pBookingResult = SetBookingResult("P", 0),
                    pBookingTravelPackageResult = new GetBookingTravelPackageResult { RowID = BookingTravelPkgResult.RowID }
                };
                var _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "LeadingServiceTravelPackage";
                _param.bData = _actionRt;
                CreatePopup(typeof(LeadingServiceDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                var _rp = await Task.Factory.StartNew(() => LoadLeadingData(BookingTravelPkgResult.RowID));
                this.LoadLeadingDataCallback(_rp);
            }
        }

        public async void EditBookingLeading(GetBookingLeadingResult result) {
            if (result?.wBookingRid > 0) {
                var _param = new ModelBase() {
                    bRowID = result.wBookingRid,
                    bData = null,
                    bActionType = ActionType.UPDATE,
                    bFunctionCd = FunctionCd
                };
                CreatePopup(typeof(LeadingServiceDtlView), string.Empty, _param, true, ActionType.UPDATE);

                var _rp = await Task.Factory.StartNew(() => LoadLeadingData(BookingTravelPkgResult.RowID));
                this.LoadLeadingDataCallback(_rp);
            }
        }

        public void DeleteBookingLeading(GetBookingLeadingResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result }, "LEADINGSERVICELST");
            }
        }

        private async void OnDeleteBookingLeading(GetBookingLeadingResult result) {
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
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Leading Details Delete", ActionType.DELETE.ToString(), _actionRp.msg));
                        } else {
                            var _rp = await Task.Factory.StartNew(() => LoadLeadingData(BookingTravelPkgResult.RowID));
                            this.LoadLeadingDataCallback(_rp);
                        }
                    } catch (Exception e) {
                        ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Leading Details Delete", e.Message));
                    } finally {
                        this.IsBusy = false;
                    }
                }
            }
        }

        private SetBookingResult SetBookingResult(GetBookingLeadingResult result, long pUpdBy) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRid,
                wCancelBy = pUpdBy,
                wUpdBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetBookingLeadingResult SetBookingLeadingResult(GetBookingLeadingResult result, long pUpdBy) {
            return result == null ? null : new GetBookingLeadingResult {
                RowID = result.RowID,
                wBookingRid = result.wBookingRid,
                wBookingStatus = "DL",
                wStatus = 'T',
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now
            };
        }
        #endregion

        #region 機場服務
        public async void AddBookingPickupService() {
            if (IsTravelPkgBookingCreated()) {
                var _actionRt = new ActionBookingTravelPackageRt {
                    pBookingResult = SetBookingResult("P", 0),
                    pBookingTravelPackageResult = new GetBookingTravelPackageResult { RowID = BookingTravelPkgResult.RowID }
                };
                var _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.PICKUPSERVICEDTL };
                _param.bPageActionType = "PickupServiceTravelPackage";
                _param.bData = _actionRt;
                CreatePopup(typeof(PickupServiceDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                var _rp = await Task.Factory.StartNew(() => LoadPickUpData(BookingTravelPkgResult.RowID));
                this.LoadPickUpDataCallback(_rp);
            }
        }

        public async void EditBookingPickupService(GetBookingPickUpResult result) {
            if (result?.wBookingRid > 0) {
                var _param = new ModelBase() {
                    bRowID = result.wBookingRid,
                    bActionType = ActionType.UPDATE,
                    bFunctionCd = ViewModelCode.PICKUPSERVICEDTL
                };
                CreatePopup(typeof(PickupServiceDtlView), string.Empty, _param, true, ActionType.UPDATE);

                var _rp = await Task.Factory.StartNew(() => LoadPickUpData(BookingTravelPkgResult.RowID));
                this.LoadPickUpDataCallback(_rp);
            }
        }

        public void DeleteBookingPickupService(GetBookingPickUpResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmCancelBooking, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result }, "PICKUPSERVICELST");
            }
        }

        private async void OnDeleteBookingPickupService(GetBookingPickUpResult result) {
            if (result != null) {
                long _wUpdBy = this.GetUpdByUsrRid();
                if (_wUpdBy > 0) {
                    try {
                        this.IsBusy = true;

                        var _rt = new ActionBookingPickUpRt() {
                            bActionType = 'D',
                            bMainCompNo = LoginInfo.wCompMainNo,
                            bNonceToken = __nonceGuid,
                            bIp = LoginInfo.wCurrentIp
                        };
                        _rt.pBookingResult = SetBookingResult(result, _wUpdBy);
                        _rt.pBookingPickUpResult = SetBookingPickupResult(result, _wUpdBy);

                        var _actionRp = __repository.ActionBookingPickUp(_rt, ActionType.DELETE);
                        if (_actionRp.msg != "OK") {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "PickUp Booking", ActionType.DELETE.ToString(), _actionRp.msg));
                        } else {
                            var _rp = await Task.Factory.StartNew(() => LoadPickUpData(BookingTravelPkgResult.RowID));
                            this.LoadPickUpDataCallback(_rp);
                        }
                    } catch (Exception e) {
                        ShowMessage(DialogType.Error, string.Format("{0} - {1}", "PickUp Booking", e.Message));
                    } finally {
                        this.IsBusy = false;
                    }
                }
            }
        }

        private SetBookingResult SetBookingResult(GetBookingPickUpResult result, long pUpdBy) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRid,
                wCancelBy = pUpdBy,
                wUpdBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetBookingPickUpResult SetBookingPickupResult(GetBookingPickUpResult result, long pUpdBy) {
            return result == null ? null : new GetBookingPickUpResult {
                RowID = result.RowID,
                wBookingRid = result.wBookingRid,
                wBookingStatus = "DL",
                wStatus = 'T',
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now
            };
        }
        #endregion

        #region 私人飛機
        public async void AddBookingPrivatePlane() {
            if (IsTravelPkgBookingCreated()) {
                var _actionRt = new ActionBookingTravelPackageRt {
                    pBookingResult = SetBookingResult("P", 0),
                    pBookingTravelPackageResult = new GetBookingTravelPackageResult { RowID = BookingTravelPkgResult.RowID }
                };
                ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "PrivatePlaneTravelPackage";
                _param.bData = _actionRt;
                CreatePopup(typeof(BookingPrivatePlaneDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                var _rp = await Task.Factory.StartNew(() => LoadPrivatePlaneData(BookingTravelPkgResult.RowID));
                this.LoadPrivatePlaneDataCallback(_rp);
            }
        }

        public async void EditBookingPrivatePlane(GetBookingPrivatePlaneResult result) {
            if (result?.wBookingRid > 0) {
                var _param = new ModelBase() {
                    bRowID = result.wBookingRid,
                    bActionType = ActionType.UPDATE,
                    bFunctionCd = FunctionCd
                };
                CreatePopup(typeof(BookingPrivatePlaneDtlView), string.Empty, _param, true, ActionType.UPDATE);

                var _rp = await Task.Factory.StartNew(() => LoadPrivatePlaneData(BookingTravelPkgResult.RowID));
                this.LoadPrivatePlaneDataCallback(_rp);
            }
        }

        public void DeleteBookingPrivatePlane(GetBookingPrivatePlaneResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result }, "PRIVATEPLANETICKETBOOKINGLST");
            }
        }

        private async void OnDeleteBookingPrivatePlane(GetBookingPrivatePlaneResult result) {
            if (result != null) {
                long _wUpdBy = this.GetUpdByUsrRid();
                if (_wUpdBy > 0) {
                    try {
                        this.IsBusy = true;

                        var _rt = new ActionBookingPrivatePlaneRt {
                            bActionType = 'D',
                            bMainCompNo = LoginInfo.wCompMainNo,
                            bNonceToken = __nonceGuid,
                            bIp = LoginInfo.wCurrentIp
                        };
                        _rt.pBookingResult = SetBookingResult(result, _wUpdBy);
                        _rt.pBookingPrivatePlaneResult = SetBookingPrivatePlaneResult(result, _wUpdBy);

                        var _actionRp = __repository.ActionBookingPrivatePlane(_rt, result.wBookingRid, ActionType.DELETE);
                        if (_actionRp.msg != "OK") {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Ferry Ticket Allotment Delete", ActionType.DELETE.ToString(), _actionRp.msg));
                        } else {
                            var _rp = await Task.Factory.StartNew(() => LoadPrivatePlaneData(BookingTravelPkgResult.RowID));
                            this.LoadPrivatePlaneDataCallback(_rp);
                        }
                    } catch (Exception e) {
                        ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Ferry Ticket Allotment Delete", e.Message));
                    } finally {
                        this.IsBusy = false;
                    }
                }
            }
        }

        private SetBookingResult SetBookingResult(GetBookingPrivatePlaneResult result, long pUpdBy) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRid,
                wUpdBy = pUpdBy,
                wCancelBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetBookingPrivatePlaneResult SetBookingPrivatePlaneResult(GetBookingPrivatePlaneResult result, long pUpdBy) {
            return result == null ? null : new GetBookingPrivatePlaneResult {
                RowID = result.RowID,
                wBookingRid = result.wBookingRid,
                wBookingStatus = "DL",
                wStatus = 'T',
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now
            };
        }
        #endregion

        #region 餐廳
        public async void AddBookingRestaurant() {
            if (IsTravelPkgBookingCreated()) {
                var _actionRt = new ActionBookingTravelPackageRt {
                    pBookingResult = SetBookingResult("P", 0),
                    pBookingTravelPackageResult = new GetBookingTravelPackageResult { RowID = BookingTravelPkgResult.RowID }
                };
                ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.BOOKINGRESTAURANTLIST };
                _param.bPageActionType = "RestaurantTravelPackage";
                _param.bData = _actionRt;
                CreatePopup(typeof(BookingRestaurantDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                var _rp = await Task.Factory.StartNew(() => LoadRestaurantData(BookingTravelPkgResult.RowID));
                this.LoadRestaurantDataCallback(_rp);
            }
        }

        public async void EditBookingRestaurant(GetBookingRestaurantResult result) {
            if (result?.wBookingRid > 0) {
                var _param = new ModelBase() {
                    bRowID = result.wBookingRid,
                    bActionType = ActionType.UPDATE,
                    bFunctionCd = ViewModelCode.BOOKINGRESTAURANTLIST
                };
                CreatePopup(typeof(BookingRestaurantDtlView), string.Empty, _param, true, ActionType.UPDATE);

                var _rp = await Task.Factory.StartNew(() => LoadRestaurantData(BookingTravelPkgResult.RowID));
                this.LoadRestaurantDataCallback(_rp);
            }
        }

        public void DeleteBookingRestaurant(GetBookingRestaurantResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result }, "BOOKINGRESTAURANTLIST");
            }
        }

        private async void OnDeleteBookingRestaurant(GetBookingRestaurantResult result) {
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
                        _rt.pResult = new ActionBookingRestaurantSubRt();
                        _rt.pResult.pBookingResult = SetBookingResult(result, _wUpdBy);
                        _rt.pResult.pSetBookingRestaurantResult = SetBookingRestaurantResult(result, _wUpdBy);

                        var _actionRp = await Task.Factory.StartNew(() => __repository.ActionBookingRestaurant(_rt, ActionType.DELETE));
                        if (_actionRp.msg != "OK") {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Restaurant  Delete", ActionType.DELETE.ToString(), _actionRp.msg));
                        } else {
                            var _rp = await Task.Factory.StartNew(() => LoadRestaurantData(BookingTravelPkgResult.RowID));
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

        private SetBookingResult SetBookingResult(GetBookingRestaurantResult result, long pUpdBy) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRid,
                wUpdBy = pUpdBy,
                wCancelBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetBookingRestaurantResult SetBookingRestaurantResult(GetBookingRestaurantResult result, long pUpdBy) {
            return result == null ? null : new GetBookingRestaurantResult {
                RowID = result.RowID,
                wBookingStatus = "DL",
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now
            };
        }
        #endregion

        #region 門票
        public async void AddBookingShowTicket() {
            if (IsTravelPkgBookingCreated()) {
                var _actionRt = new ActionBookingTravelPackageRt {
                    pBookingResult = SetBookingResult("P", 0),
                    pBookingTravelPackageResult = new GetBookingTravelPackageResult { RowID = BookingTravelPkgResult.RowID }
                };
                var _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "ShowTicketTravelPackage";
                _param.bData = _actionRt;
                CreatePopup(typeof(BookingShowTicketDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                var _rp = await Task.Factory.StartNew(() => LoadShowTicketData(BookingTravelPkgResult.RowID));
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

                var _rp = await Task.Factory.StartNew(() => LoadShowTicketData(BookingTravelPkgResult.RowID));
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

                        var _actionRp = await Task.Factory.StartNew(() => __repository.ActionBookingShowTicket(_rt, ActionType.DELETE));
                        if (_actionRp.msg != "OK") {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking ShowTicket Delete", ActionType.DELETE.ToString(), _actionRp.msg));
                        } else {
                            var _rp = await Task.Factory.StartNew(() => LoadShowTicketData(BookingTravelPkgResult.RowID));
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
        public async void AddBookingTourGuide() {
            if (IsTravelPkgBookingCreated()) {
                var _actionRt = new ActionBookingTravelPackageRt {
                    pBookingResult = SetBookingResult("P", 0),
                    pBookingTravelPackageResult = new GetBookingTravelPackageResult { RowID = BookingTravelPkgResult.RowID }
                };
                var _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "TourGuideTravelPackage";
                _param.bData = _actionRt;
                CreatePopup(typeof(TourGuideDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                var _rp = await Task.Factory.StartNew(() => LoadTourData(BookingTravelPkgResult.RowID));
                this.LoadTourDataCallback(_rp);
            }
        }

        public async void EditBookingTourGuide(GetBookingTourDetailsByPackageIdResult result) {
            if (result?.wBookingRid > 0) {
                var _param = new ModelBase() {
                    bRowID = result.wBookingRid,
                    bActionType = ActionType.UPDATE,
                    bFunctionCd = FunctionCd
                };
                CreatePopup(typeof(TourGuideDtlView), string.Empty, _param, true, ActionType.UPDATE);

                var _rp = await Task.Factory.StartNew(() => LoadTourData(BookingTravelPkgResult.RowID));
                this.LoadTourDataCallback(_rp);
            }
        }

        public void DeleteBookingTourGuide(GetBookingTourDetailsByPackageIdResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result }, "TOURGUIDELST");
            }
        }

        private async void OnDeleteBookingTourGuide(GetBookingTourDetailsByPackageIdResult result) {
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
                        _rt.pBookingTourResult = SetBookingTourGuideResult(result, _wUpdBy);

                        var _actionRp = await Task.Factory.StartNew(() => __repository.ActionBookingTour(_rt, ActionType.DELETE));
                        if (_actionRp.msg != "OK") {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking TourGuide Delete", ActionType.DELETE.ToString(), _actionRp.msg));
                        } else {
                            var _rp = await Task.Factory.StartNew(() => LoadTourData(BookingTravelPkgResult.RowID));
                            this.LoadTourDataCallback(_rp);
                        }
                    } catch (Exception e) {
                        ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking TourGuide Delete", e.Message));
                    } finally {
                        this.IsBusy = false;
                    }
                }
            }
        }

        private SetBookingResult SetBookingResult(GetBookingTourDetailsByPackageIdResult result, long pUpdBy) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRid,
                wUpdBy = pUpdBy,
                wCancelBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetBookingTourGuideResult SetBookingTourGuideResult(GetBookingTourDetailsByPackageIdResult result, long pUpdBy) {
            return result == null ? null : new GetBookingTourGuideResult {
                RowID = result.RowID,
                wBookingRid = result.wBookingRid,
                wBookingStatus = "DL",
                wStatus = 'T',
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
            };
        }
        #endregion

        #region 簽證
        public async void AddBookingVisa() {
            if (IsTravelPkgBookingCreated()) {
                var _actionRt = new ActionBookingTravelPackageRt {
                    pBookingResult = SetBookingResult("P", 0),
                    pBookingTravelPackageResult = new GetBookingTravelPackageResult { RowID = BookingTravelPkgResult.RowID }
                };
                ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "VisaTravelPackage";
                _param.bData = _actionRt;
                CreatePopup(typeof(BookingVisaApplicationDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                var _rp = await Task.Factory.StartNew(() => LoadVisaData(BookingTravelPkgResult.RowID));
                this.LoadVisaDataCallback(_rp);
            }
        }

        public async void EditBookingVisa(GetBookingVisaResult result) {
            if (result?.wBookingRid > 0) {
                var _param = new ModelBase() {
                    bRowID = result.wBookingRid,
                    bActionType = ActionType.UPDATE,
                    bFunctionCd = FunctionCd
                };
                CreatePopup(typeof(BookingVisaApplicationDtlView), string.Empty, _param, true, ActionType.UPDATE);

                var _rp = await Task.Factory.StartNew(() => LoadVisaData(BookingTravelPkgResult.RowID));
                this.LoadVisaDataCallback(_rp);
            }
        }

        public void DeleteBookingVisa(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "VISAAPPLICATIONBOOKINGLST");
            }
        }

        private async void OnDeleteBookingVisa(GetBookingVisaResult result) {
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

                        var _actionRp = await Task.Factory.StartNew(() => __repository.ActionBookingVisa(_rt, result.wBookingRid, ActionType.DELETE));
                        if (_actionRp.msg != "OK") {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Visa Application Delete", ActionType.DELETE.ToString(), _actionRp.msg));
                        } else {
                            var _rp = await Task.Factory.StartNew(() => LoadVisaData(BookingTravelPkgResult.RowID));
                            this.LoadVisaDataCallback(_rp);
                        }
                    } catch (Exception e) {
                        ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Visa Application Delete", e.Message));
                    } finally {
                        this.IsBusy = false;
                    }
                }
            }
        }

        private SetBookingResult SetBookingResult(GetBookingVisaResult result, long pUpdBy) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRid,
                wUpdBy = pUpdBy,
                wCancelBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetBookingVisaResult SetBookingVisaResult(GetBookingVisaResult result, long pUpdBy) {
            return result == null ? null : new GetBookingVisaResult {
                RowId = result.RowId,
                wBookingRid = result.wBookingRid,
                wBookingStatus = "DL",
                wStatus = 'T',
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
            };
        }
        #endregion

        #region 房間
        public async void EditBookingRoom(GetRoomBookingLstResult result) {
            ModelBase _param = new ModelBase() {
                bRowID = result.RowID, // 需要傳eBookingRoom.RowID，不能傳wBookingRid
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.HOTELBOOKINGDTL
            };
            CreatePopup(typeof(RoomBookingDtlView), string.Empty, _param, true, ActionType.UPDATE);

            var _rp = await Task.Factory.StartNew(() => LoadRoomBookingData(BookingTravelPkgResult.RowID));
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

        public void EditPassenger(GetPassengerDetailsByBookingId_BookingResult passenger) {
            var _param = new ModelBase() { bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bRowID = passenger.wPersonRid;
            _param.bPageActionType = "UpdatePassengerInfoPageGridDetails";
            _param.bData = CreateUcPassenger(passenger, false);
            CreatePopup(typeof(UcPassengerInfoView), string.Empty, _param, true, ActionType.UPDATE);

            if (_param.bPageActionType.Equals("UpdatePassengerInfoPageGridDetails") && _param.bData != null)
                UpdatePassengerLst(_param);
        }

        public void DeletePassenger(GetPassengerDetailsByBookingId_BookingResult passenger) {
            Check_ActionCodeProcess("DELPASSENGER", new ModelBase() { bData = passenger }, "BOOKINGTRAVELPACKAGEDTL");
        }

        private void OnDeletePassenger(GetPassengerDetailsByBookingId_BookingResult passenger) {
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
                GetPassengerDetailsByBookingId_BookingResult _passenger = null;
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

        private UcPassengerInfoModel CreateUcPassenger(GetPassengerDetailsByBookingId_BookingResult result, bool isNew) {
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
                _ucPassenger.GetPassengerDetailsResult = new GetPassengerDetailsByBookingId_BookingResult();
                _ucPassenger.GetPassengerDetailsResult.wCrtDt = RollsMary.Share.Utils.Now;
                _ucPassenger.GetPassengerDetailsResult.wCrtBy = base.UpdateUserRid ?? 0;
                _ucPassenger.GetPassengerDetailsResult.RowID = 0;
                _ucPassenger.GetPassengerDetailsResult.wStatus = "A";
            } else {
                if (result != null) {
                    _ucPassenger.BookingClientStatus = result.wPassengerBookingStatus;
                    _ucPassenger.ReqAgentCodeIn = result.wRequesterAcc;
                    _ucPassenger.BookingRefNo = Utils.GetPassengerRefNo(BookingResult.wRefNo, result.wPassengerSeqNo);

                    _ucPassenger.GetPassengerDetailsResult = (GetPassengerDetailsByBookingId_BookingResult)RollsMary.Share.Utils.CloneObject(result);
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

            if (pBookingStatus == null) {
                IsReceiptShow = true;
                return;
            }

            if (pBookingStatus.ToLower().Equals("p")) { // In progress
                IsReceiptShow = true;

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
                UcStrCounterAndAccountVM.IsEnableDepositAmt = true;

                //Booking Date fields
                UcDebitDateVM.IsExpenseDateEnable = true;
                UcDebitDateVM.IsDebitDateEnable = true;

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

                //List Functions
                IsAdditionalEnable = true;
            } else if (pBookingStatus.ToLower().Equals("dl")) {//delete
                                                               //Booking Date fields
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;

                //Booking General Section
                IsBookingEnable = false;
                IsPaymentMethod_DC = false;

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
            } else if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wCoordinator))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTravelPackage, " " + Lang.wCoordinator)));
                return false;
            } else if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wUser))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTravelPackage, " " + Lang.wUser)));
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
                if (PaymentMethod == "GC" && _bookingStatus != "" && UcStrCounterAndAccountVM.SelectedStaffReq == null) {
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
            return true;
        }
        #endregion
    }
}