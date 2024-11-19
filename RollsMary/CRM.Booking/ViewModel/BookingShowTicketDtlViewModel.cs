using CRM.Booking.BookingReceipt;
using CRM.Booking.BookingService;
using CRM.Booking.Helper;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Booking.View.UserControls;
using CRM.Booking.ViewModel.UserControls;
using CRM.Share.Global.Constants;
using CRM.Share.Global.OptionLst;
using CRM.Share.Model;
using CRM.Share.ShareService;
using CRM.Share.View;
using CRM.Share.View.Popup;
using CRM.Share.ViewModel.UserControls;
using GalaSoft.MvvmLight;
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
    public class BookingShowTicketDtlViewModel : BookingBase {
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
            if (__ucDocumentLstVM != null)
                __ucDocumentLstVM.PropertyChanged -= UcDocumentLstViewModel_PropertyChanged;
            if (__ucCashTransferVM != null) {
                __ucCashTransferVM.PropertyChanged -= UcCashTransferVM_PropertyChanged;
                __ucCashTransferVM.Cleanup();
                __ucCashTransferVM = null;
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BookingShowTicketDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private string __oldBookingStatus = "P"; // 订单Get到数据后，Save后的状态，Save时此值需要回传，除了LoadBookingAirTicketDataCallback，其他地方禁止设置此值 

        private IBookingRepository __repository;

        private string __nonceGuid = string.Empty;
        private string __originalBookingStatus = string.Empty;

        private GetBookingResult __oldBookingResult;
        private GetBookingShowByBookingRidResult __oldBookingShowResult;
        private GetTicketCollectionByBookingRidResult __oldTicketCollectionResult;
        private ObservableCollection<SeteVoucherResult> __oldVoucherLst;

        private GetShow_BookingResult[] __shows;
        private ReadOnlyCollection<GetProgramAgentLstResult> __programAgentLst;
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        private UcAdditionalExpensesLstViewModel __ucAdditionalExpensesLstVM;
        public UcAdditionalExpensesLstViewModel UcAdditionalExpensesLstVM {
            get {
                if (__ucAdditionalExpensesLstVM == null) {
                    __ucAdditionalExpensesLstVM = new UcAdditionalExpensesLstViewModel {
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
                //Load when using control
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
                    __ucDocumentLstVM.PropertyChanged += UcDocumentLstViewModel_PropertyChanged;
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
                    __ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged += UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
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

        private bool __isEnableCurrency = true;
        public bool IsEnableCurrency {
            get { return __isEnableCurrency; }
            set { Set(() => IsEnableCurrency, ref __isEnableCurrency, value); }
        }

        private bool __isEnableExpAmount = true;
        public bool IsEnableExpAmount {
            get { return __isEnableExpAmount; }
            set { Set(() => IsEnableExpAmount, ref __isEnableExpAmount, value); }
        }

        private bool __isPaymentMethod_DC = true;
        public bool IsPaymentMethod_DC {
            get { return __isPaymentMethod_DC; }
            set { Set(() => IsPaymentMethod_DC, ref __isPaymentMethod_DC, value); }
        }

        private bool __isEnableShow = true;
        public bool IsEnableShow {
            get { return __isEnableShow; }
            set { Set(() => IsEnableShow, ref __isEnableShow, value); }
        }

        private bool __isShowDtValid = true;
        public bool IsShowDtValid {
            get { return __isShowDtValid; }
            set { Set(() => IsShowDtValid, ref __isShowDtValid, value); }
        }

        private bool __isEnableTotalQuantity = true;
        public bool IsEnableTotalQuantity {
            get { return __isEnableTotalQuantity; }
            set { Set(() => IsEnableTotalQuantity, ref __isEnableTotalQuantity, value); }
        }

        private bool __isHaveTicketEnabled;
        public bool IsHaveTicketEnabled {
            get { return __isHaveTicketEnabled; }
            set { Set(() => IsHaveTicketEnabled, ref __isHaveTicketEnabled, value); }
        }

        // 處理中，門票類型可編輯
        private bool __isInProgress;
        public bool IsInProgress {
            get { return __isInProgress; }
            set {
                Set(() => IsInProgress, ref __isInProgress, value);
                ShowTicketPriceLst.Foreach(item => {
                    item.IsInProgress = value; // 處理中
                    item.IsPriceEnable = (item.IsInProgress && item.IsScalpedTicket); // 票價（處理中、非官方票，可以編輯單價）
                    item.IsCostEnable = item.IsScalpedTicket; // 非官方票
                });
            }
        }

        // 是否官方票
        private bool __isScalpedTicket;
        public bool IsScalpedTicket {
            get { return __isScalpedTicket; }
            set {
                Set(() => IsScalpedTicket, ref __isScalpedTicket, value);
                ShowTicketPriceLst?.Foreach(item => {
                    item.IsScalpedTicket = value; // 是否官方票
                    item.IsPriceEnable = (item.IsInProgress && item.IsScalpedTicket); // 票價（處理中、非官方票，可以編輯單價）
                    item.IsCostEnable = item.IsScalpedTicket; // 非官方票
                    item.wScalpedAmount = item.IsScalpedTicket ? item.wScalpedAmount : item.wAmount; // 由非官方票變成官方票，把輸入的金額臨時緩存
                    item.wScalpedCost = item.IsScalpedTicket ? item.wScalpedCost : item.wCost;
                    item.wAmount = item.IsScalpedTicket ? item.wScalpedAmount : item.wOfficialAmount;
                    item.wCost = item.IsScalpedTicket ? item.wScalpedCost : item.wOfficialCost;
                });
            }
        }

        private bool __isTicketPriceEnabled;
        public bool IsTicketPriceEnabled {
            get { return __isTicketPriceEnabled; }
            set { Set(() => IsTicketPriceEnabled, ref __isTicketPriceEnabled, value); }
        }

        private bool __isReceiptShow;
        public bool IsReceiptShow {
            get { return __isReceiptShow; }
            set { Set(() => IsReceiptShow, ref __isReceiptShow, value); }
        }

        private bool __isShowExtraName;
        public bool IsShowExtraName {
            get { return __isShowExtraName; }
            set { Set(() => IsShowExtraName, ref __isShowExtraName, value); }
        }

        private bool __isShowFullDay;
        public bool IsShowFullDay {
            get { return __isShowFullDay; }
            set { Set(() => IsShowFullDay, ref __isShowFullDay, value); }
        }

        private bool __isTicketCollection;
        public bool IsTicketCollection {
            get { return __isTicketCollection; }
            set { Set(() => IsTicketCollection, ref __isTicketCollection, value); }
        }

        private bool __isTicketCollectionEnable = true;
        public bool IsTicketCollectionEnable {
            get { return __isTicketCollectionEnable; }
            set { Set(() => IsTicketCollectionEnable, ref __isTicketCollectionEnable, value); }
        }

        private bool __isTicketDetailEnable = true;
        public bool IsTicketDetailEnable {
            get { return __isTicketDetailEnable; }
            set { Set(() => IsTicketDetailEnable, ref __isTicketDetailEnable, value); }
        }

        private bool __isCounterViewEnable = true;
        public bool IsCounterViewEnable {
            get { return __isCounterViewEnable; }
            set { Set(() => IsCounterViewEnable, ref __isCounterViewEnable, value); }
        }

        private bool __isProgramIDEnabled;
        public bool IsProgramIDEnabled {
            get { return __isProgramIDEnabled; }
            set { Set(() => IsProgramIDEnabled, ref __isProgramIDEnabled, value); }
        }

        private char __wHaveTicket = 'N';
        public char wHaveTicket {
            get { return __wHaveTicket; }
            set {
                Set(() => wHaveTicket, ref __wHaveTicket, value);
                if (!this.IsInitState) {
                    BookingShowResult.wGetTicketTime = value == 'Y' ? DateTime.Now : DateTime.MinValue;
                }
            }
        }

        private long __additionalExpenseAmt;
        public long AdditionalExpenseAmt {
            get { return __additionalExpenseAmt; }
            set { Set(() => AdditionalExpenseAmt, ref __additionalExpenseAmt, value); }
        }

        private GetBookingResult __bookingResult;
        public GetBookingResult BookingResult {
            get { return __bookingResult ?? (__bookingResult = new GetBookingResult()); }
            set { Set(() => BookingResult, ref __bookingResult, value); }
        }

        private GetBookingShowByBookingRidResult __bookingShowResult;
        public GetBookingShowByBookingRidResult BookingShowResult {
            get { return __bookingShowResult; }
            set { Set(() => BookingShowResult, ref __bookingShowResult, value); }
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

        private GetTicketCollectionByBookingRidResult __ticketCollectionResult;
        public GetTicketCollectionByBookingRidResult TicketCollectionResult {
            get { return __ticketCollectionResult; }
            set { Set(() => TicketCollectionResult, ref __ticketCollectionResult, value); }
        }

        private ObservableCollection<ShowTicket> __showTicketLst;
        public ObservableCollection<ShowTicket> ShowTicketPriceLst {
            get { return __showTicketLst ?? (__showTicketLst = new ObservableCollection<ShowTicket>()); }
            set { Set(() => ShowTicketPriceLst, ref __showTicketLst, value); }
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

        private ObservableCollection<Option> __showLst;
        public ObservableCollection<Option> ShowLst {
            get { return __showLst; }
            set { Set(() => ShowLst, ref __showLst, value); }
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

        private ObservableCollection<Option> __programLst;
        public ObservableCollection<Option> ProgramLst {
            get { return __programLst; }
            set { Set(() => ProgramLst, ref __programLst, value); }
        }

        // 取票地點
        private Option __selectedCollPoint;
        public Option SelectedCollPoint {
            get { return __selectedCollPoint; }
            set {
                Set(() => SelectedCollPoint, ref __selectedCollPoint, value);
                if (TicketCollectionResult != null) {
                    TicketCollectionResult.wTicCollPoint = value?.Key.IsNull(string.Empty);
                    SelectedCollPointAddress = value?.wDescr.IsNull(string.Empty);
                }
            }
        }

        private string __selectedCollPointAddress;
        public string SelectedCollPointAddress {
            get { return __selectedCollPointAddress; }
            set { Set(() => SelectedCollPointAddress, ref __selectedCollPointAddress, value); }
        }

        private Option __selectedShow;
        public Option SelectedShow {
            get { return __selectedShow; }
            set {
                Set(() => SelectedShow, ref __selectedShow, value);
                if (value != null && !this.IsInitState) {
                    var _show = __shows?.FirstOrDefault(item => item.RowID.ToString() == value.Key);
                    if (_show != null) {
                        // 附加節日
                        wOtherName = string.Empty;
                        IsShowExtraName = _show.wIsExtraName == 'Y';
                        IsShowFullDay = _show.wIsFullDay == 'Y';
                        wHaveTicket = _show.wHaveTicket;
                        //預訂該表演時，直接default 該供應商
                        SelectedSupplier = TravelAgencyLst?.FirstOrDefault(item => item.Key == _show.wSupplier.ToString());
                    }
                }

                if (!this.IsInitState)
                    IsScalpedTicket = false;

                // 初始化或者非處理中狀態，都加載訂單的票價，否則加載最新票價
                LoadShowTicketPriceLst(this.IsInitState || __originalBookingStatus.IsNull("P") != "P" ? BookingShowResult.RowID : 0);
                // 初始化不重新計算總值
                if (!this.IsInitState)
                    CalculateTicketPrice();
            }
        }

        private Option __selectedSupplier;
        public Option SelectedSupplier {
            get { return __selectedSupplier; }
            set {
                Set(() => SelectedSupplier, ref __selectedSupplier, value);
                BookingShowResult.wTravelAgencyRid = value == null ? 0 : value.Key.TryParse<long>();
                //2024-10-14 Osborn fix, OP#1240
                ShowLst = LoadShows(value != null ? value.Key : string.Empty);
            }
        }

        private Option __selectedProgram;
        public Option SelectedProgram {
            get { return __selectedProgram; }
            set {
                Set(() => SelectedProgram, ref __selectedProgram, value);
                BookingResult.wProgramCentreRid = (value?.Key).TryParse<long>();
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

        private string __handleBy;
        public string HandleBy {
            get { return __handleBy; }
            set { Set(() => HandleBy, ref __handleBy, value); }
        }

        private string __paymentMethod;
        public string PaymentMethod {
            get { return __paymentMethod; }
            set {
                var _oldValue = __paymentMethod;
                Set(() => PaymentMethod, ref __paymentMethod, value);
                SetExpAmt();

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

                // Program付款方式Lock住扣數戶口唔比改
                if (!this.IsInitState) {
                    this.UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = this.PaymentMethod != "PR";
                }

                // 由Program付款方式切換到其他付款方式，扣數戶口自動切換回使用戶口
                if (_oldValue == "PR" && value != "PR" && !this.IsInitState) {
                    this.SelectedProgram = null;
                    UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode = UcStrCounterAndAccountVM.UcAgentVM.AgentData?.wAgentCode_Old;
                    UcStrCounterAndAccountVM.UcAgentVM1.wAgentCodeIn = null;
                }

                // 由其他付款方式切換到Program付款方式，扣數戶口自動切換回公司戶口，默認選中首個Program ID
                if (_oldValue != "PR" && value == "PR" && !this.IsInitState) {
                    this.SetProgramPaymentMethodValue();
                }

            }
        }

        private string __wOtherName;
        public string wOtherName {
            get { return __wOtherName; }
            set { Set(() => wOtherName, ref __wOtherName, value); }
        }

        private string __supplierName;
        public string SupplierName {
            get { return __supplierName; }
            set { Set(() => SupplierName, ref __supplierName, value); }
        }

        private string __showTextName;
        public string ShowTextName {
            get { return __showTextName; }
            set { Set(() => ShowTextName, ref __showTextName, value); }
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
            get { return __copyBookingCommand ?? (__copyBookingCommand = new RelayCommand(CopyBooking)); }
        }
        #endregion

        #region CONSTRUCTOR
        public BookingShowTicketDtlViewModel(IBookingRepository repository) {
            __repository = repository;
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.BOOKINGSHOWTICKETDTL;
            ModuleTitle = "BOOKINGSHOWTICKETDTL";
            TitleName = Lang.typeBOOKINGSHOWTICKETDTL_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            BookingResult = new GetBookingResult();
            BookingShowResult = new GetBookingShowByBookingRidResult() { wBookingStatus = "P" };
            TicketCollectionResult = new GetTicketCollectionByBookingRidResult();

            UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
            UcStrCounterAndAccountVM.IsUpdate = false;
            UcStrCounterAndAccountVM.LoadData(false);
            UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;
            UcStrCounterAndAccountVM.IsUpdate = false;

            await this.LoadDropDownData();

            if (ParamIn.bActionType == ActionType.UPDATE) {
                //工作日誌、不達標【相關訂務】： pBookingRid = ParamIn.bRowID;
                long pBookingRid = ParamIn.bRowID;

                bool hasError = await this.LoadData(pBookingRid);

                if (hasError) {
                    base.PopupClose();
                    return;
                }
            }

            if (ParamIn.bActionType == ActionType.INSERT && ParamIn.bPageActionType?.ToString() == "ShowTicketTravelPackage") {
                EnableShowTicketsFieldsForTravelPkg();
                IsInProgress = true;

                var _actionBookingTravelPkgResult = (ParamIn?.bData as ActionBookingTravelPkgRt);
                if (_actionBookingTravelPkgResult != null) {
                    UcTravelPackageVM.wTravePkgRid = _actionBookingTravelPkgResult.pBookingTravelPkgResult.RowID.ToString();
                    BookingResult.wTravePkgRid = _actionBookingTravelPkgResult.pBookingTravelPkgResult.RowID;
                    await UpdateBookingDataByTravelPkg(_actionBookingTravelPkgResult.pBookingResult);
                    SetBookingDefaultValueForTravelPkg();
                }

                BookingShowResult.wShowDt = DateTime.Now;
                BookingShowResult.wGetTicketTime = DateTime.Now;

            }
            else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                UcStrCounterAndAccountVM.IsEnable = true;
                UcDebitDateVM.IsEnable = true;
                PaymentMethod = "DA";
                BookingShowResult.wCurrCode = "HKD";
                BookingShowResult.wStatus = 'A';
                BookingShowResult.wBookingStatus = "P";
                BookingShowResult.wUseBlackCard = 'N';
                BookingShowResult.wTotalQuantity = 0;
                BookingShowResult.wOrderNo = string.Empty;
                BookingShowResult.wShowDt = DateTime.Now;
                BookingShowResult.wGetTicketTime = DateTime.Now;
                UcDebitDateVM.wExpenseDateTime = DateTime.Now;

            }
            else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                //如果該條record是昨天createb，按金 = 0 ,訂單 = 處理中，按金日期= 昨天的日期，但今天再開的時候，就要自動update至今天的日期
                if (BookingResult.wDepositAmt == 0 && BookingShowResult.wBookingStatus == "P") {
                    BookingResult.wDepositDebitDt = DateTime.Now.Date;
                    UcStrCounterAndAccountVM.wDepositDebitDate = DateTime.Now.Date;
                }

                await UpdateBookingData();
                UpdateBookingShowData();

                PaymentMethod = BookingShowResult.wPaymentMethod;

                GetDocumentByRefTableRt.pRefTable = "eBooking";
                GetDocumentByRefTableRt.pRefRID = BookingShowResult.wBookingRid;

                TaskSheetLstRt.pRelatedType = "eBooking";
                TaskSheetLstRt.pRelatedRid = BookingResult.RowID;

                // Booking Related Expenses Transaction
                UcBookingRelatedExpTranVM.BookingRid = BookingShowResult.wBookingRid;
                UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                UcBookingRelatedExpTranVM.Status = 'A';
                UcBookingRelatedExpTranVM.LoadData();

                UcCashTransferVM.BookingRid = BookingShowResult.wBookingRid;
                await UcCashTransferVM.LoadData();

            }
            else if (ParamIn.bActionType.Equals(ActionType.COPY)) {
                UcStrCounterAndAccountVM.IsEnable = true;
                UcDebitDateVM.IsEnable = true;
                BookingShowResult.wBookingStatus = "P";
                BookingShowResult.wStatus = 'A';
                UcDebitDateVM.wExpenseDateTime = DateTime.Now;
                var _copyActionBookingShowResult = (ParamIn.bData as ActionBookingShowTicketRt);
                if (_copyActionBookingShowResult != null) {
                    SetBookingResult _bookingResult = _copyActionBookingShowResult.pBookingResult;
                    GetBookingShowResult _bookingShowResult = _copyActionBookingShowResult.pBookingShowResult;
                    SetTicketCollectionResult _pTicketCollectionResult = _copyActionBookingShowResult.pTicketCollectionResult;

                    //Load 场馆及户口
                    await UpdateBookingDataByCopy(_bookingResult);
                    //Load 预订资料
                    UpdateBookingShowDataByCopy(_bookingShowResult);
                    //Load 取票地点
                    UpdateTicketCollectionDataByCopy(_pTicketCollectionResult);
                    //Load 旅游套票
                    if (_bookingResult != null) {
                        UcTravelPackageVM.wTravePkgRid = _bookingResult.wTravePkgRid.ToString();
                        UcTravelPackageVM.wEventCodeRid = _bookingResult.wEventCodeRid;
                        if (UcTravelPackageVM.EventCodeLst?.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0) {
                            UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.FirstOrDefault(item => item.Key == UcTravelPackageVM.wEventCodeRid.ToString());
                        }
                    }

                    //Load 门票 Grid
                    if (_copyActionBookingShowResult.pShowTicketPriceLst?.Length > 0) {
                        ShowTicketPriceLst = new ObservableCollection<ShowTicket>(_copyActionBookingShowResult.pShowTicketPriceLst.Select(item => new ShowTicket {
                            wRowID = 0,
                            wShowTicketPriceId = item.wShowTicketPriceRid,
                            wTicketType = item.wTicketType,
                            wQuantity = item.wQuantity,
                            wCost = IsScalpedTicket ? item.wUpdatedCost : item.wCost,
                            wAmount = IsScalpedTicket ? item.wUpdatedAmount : item.wAmount,
                            IsInProgress = true,
                            IsScalpedTicket = IsScalpedTicket,
                            IsPriceEnable = IsScalpedTicket,
                            IsCostEnable = IsScalpedTicket
                        }));
                    }
                }

                ParamIn.bActionType = ActionType.INSERT;

            }

            KeepOldValues();
            KeepOldBookingValues();

            // SMS keep status for checking
            __originalBookingStatus = BookingShowResult.wBookingStatus;

            if (string.Compare(BookingShowResult.wBookingStatus, "rf", true) == 0)
                UcDebitDateVM.IsEnableCancelDebitDate = false;


            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete && new[] { "P", "A", "I" }.Contains(BookingShowResult.wBookingStatus));

            if (ParamIn != null) {
                this.PageActionType = ParamIn.bActionType;
                UcStrCounterAndAccountVM.PageActionType = this.PageActionType;
            }

            if (BookingShowResult?.wTravelAgencyRid > 0) {
                SelectedSupplier = this.TravelAgencyLst?.FirstOrDefault(item => item.Key == BookingShowResult.wTravelAgencyRid.ToString());
            }

            if (PaymentMethod == "DC" && UcCashTransferVM?.CashTransferLst_UserControlData?.Count > 0) {
                IsPaymentMethod_DC = false;
            }
            // 使用戶口Program Setting
            if (BookingShowResult.wPaymentMethod == "PR") {
                await this.LoadProgramLst(BookingResult.wReqAgentCodeIn);
            }

            if (BookingResult.wProgramCentreRid > 0) {
                SelectedProgram = ProgramLst?.FirstOrDefault(item => item.Key == BookingResult.wProgramCentreRid.ToString());
            }


            if (!string.IsNullOrEmpty(TicketCollectionResult?.wTicCollPoint)) {
                SelectedCollPoint = this.TicketCollectionPointLst?.FirstOrDefault(item => item.Key == TicketCollectionResult.wTicCollPoint);
            }

            base.Preload();

            UcStrCounterAndAccountVM.IsInitState = false;
            UcTravelPackageVM.IsInitState = false;
            this.IsInitState = false;
            this.IsBusy = false;
        }

        protected override void PreCheckUpdateActionBar() {
            if (!string.IsNullOrWhiteSpace(BookingResult?.wRefNo)) {
                if (TicketCollectionResult != null) {
                    /*------- Status Management Comman Code Started ----*/
                    IsCollected = TicketCollectionResult?.wIsCollected?.ToLower() == "true";

                    TypeOfBooking = BookingType.SHOWTICKET;
                    BookingStatus = BookingShowResult.wBookingStatus;
                    UpdateActionBarStausButtonHandler();
                    /*------- Status Management Comman Code Ended ----*/
                }
            }

            LockUnLockFields(BookingShowResult.wBookingStatus);

            base.PreCheckUpdateActionBar();
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                if (__oldBookingShowResult != null) {
                    if (__oldBookingShowResult.wReceiptNo != BookingShowResult.wReceiptNo ||
                        __oldBookingShowResult.wOrderNo != BookingShowResult.wOrderNo ||
                        __oldBookingShowResult.wShowDt != BookingShowResult.wShowDt ||
                        __oldBookingShowResult.wTotalQuantity != BookingShowResult.wTotalQuantity ||
                        __oldBookingShowResult.wExpenseAmt != BookingShowResult.wExpenseAmt ||
                        __oldBookingShowResult.wRemark != BookingShowResult.wRemark ||
                        __oldBookingShowResult.wGetTicketTime != BookingShowResult.wGetTicketTime ||
                        __oldBookingShowResult.wCurrCode != BookingShowResult.wCurrCode ||
                        __oldBookingShowResult.wUseBlackCard != BookingShowResult.wUseBlackCard)
                        IsDirty = true;
                }
            }
            if (!IsDirty) IsDirty = CompareTicketCollectionChanges();
            if (!IsDirty) IsDirty = CompareVoucherChanges();

            return base.Before_CloseCommand();
        }

        public override bool Before_SaveCommand() {
            // TODO: need to code add code for validation
            if (!ValidateShowBooking()) {
                return false;
            }

            string strStatus = BookingShowResult?.wBookingStatus ?? "P";
            if (strStatus == "C" && __originalBookingStatus != "C"
                && BookingResult?.wDepositAmt > 0
                && Convert.ToDateTime(UcDebitDateVM.wDebitDate).Date != Convert.ToDateTime(UcStrCounterAndAccountVM.wDepositDebitDate).Date) {
                if (MessageBox.Show(Lang.msg_DifferenceDates_IsSave, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                    return false;
                }
            }

            ShowAddionalExpInProgressMsg(true);

            return base.Before_SaveCommand();
        }

        public override void Run_ConfirmPaymentCommand() {
            string _oldBookingStatus = BookingShowResult.wBookingStatus;
            BookingShowResult.wBookingStatus = "C";
            if (IsBookingValid() && IsShowBookingValid()) {
                UcDebitDateVM.Status = BookingShowResult.wBookingStatus;
                //取消按金金額
                UcStrCounterAndAccountVM.wDepositAmt = 0;
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                UcDebitDateVM.IsOtherReasonVisible = false;
                UcDebitDateVM.IsCancelVisible = false;
            }
            else {
                BookingShowResult.wBookingStatus = _oldBookingStatus;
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
            BookingShowResult.wBookingStatus = "RF";
            UcDebitDateVM.IsDebitDateEnable = false;
            UcDebitDateVM.IsExpenseDateEnable = true;
            UcDebitDateVM.IsCancelVisible = true;
            UcDebitDateVM.IsCancelDebitVisible = true;
            UcDebitDateVM.wCancelDate = DateTime.Now.Date;
            UcDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
            UcDebitDateVM.IsCancelReasonEnable = true;
            UcDebitDateVM.Status = BookingShowResult.wBookingStatus;
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            UcDebitDateVM.IsCancelVisible = true;
            UcDebitDateVM.IsCancelDebitVisible = true;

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

                TicketCollectionResult.wIsCollected = TicketCollectionResult.wIsCollected;
                TicketCollectionResult.wCollDate = TicketCollectionResult.wCollDate;
                TicketCollectionResult.wUpdBy = 0;
                TicketCollectionResult.wUpdDt = RollsMary.Share.Utils.Now;
                SelectedCollPoint = null;
                HandleBy = string.Empty;
            }

            base.Run_RefundCommand();
        }

        public async override void Run_SaveCommand() {
            if (!this.IsBusy) {
                var hasError = await SaveBookingResult(base.UpdateUserRid.GetValueOrDefault(0));
                if (!hasError) {
                    LoadShowTicketPriceLst(BookingShowResult.RowID);

                    if (string.Compare(BookingShowResult.wBookingStatus, "rf", true) == 0)
                        UcDebitDateVM.IsEnableCancelDebitDate = false;

                    this.PreCheckUpdateActionBar();
                    base.Run_SaveCommand();
                }
            }
        }

        public override void Run_TicketCollectionCommand() {
            if (string.IsNullOrWhiteSpace(TicketCollectionResult.wTicCollPoint)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.ShowTicketBookingDetails, " " + Lang.wTicketCollectionPoint)));
            }
            else {
                BookingShowResult.wBookingStatus = "C";
                UcDebitDateVM.Status = BookingShowResult.wBookingStatus;
                IsTicketCollection = true;
                TicketCollectionResult.wIsCollected = "true";
                TicketCollectionResult.wCollDate = DateTime.Now;
                UcDebitDateVM.IsOtherReasonVisible = false;
                UcDebitDateVM.IsCancelDebitVisible = false;
                UcDebitDateVM.IsCancelVisible = false;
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
                ModelBase _param = new ModelBase() { bData = result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.BOOKINGSHOWTICKETDTL };
                CreatePopup(typeof(UnqualifiedDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);
                if (_param.bRefNo == "UNQUILIFED" && _param.bRowID > 0) {
                    BookingShowResult.wUnqualifiedRid = _param.bRowID;
                    BookingShowResult.wUnqualifiedRid = _param.bRowID;
                    Set_CommandEnable(CommandLst.Ext1Command, false);
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                    Set_CommandEnable(CommandLst.Ext3Command, false);

                    BookingShowResult.wBookingStatus = "UQ";
                    UcStrCounterAndAccountVM.wDepositAmt = 0;
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    UcDebitDateVM.Status = BookingShowResult.wBookingStatus;
                    UcDebitDateVM.IsDebitDateEnable = false;
                    UcDebitDateVM.IsExpenseDateEnable = true;
                    UcDebitDateVM.IsOtherReasonVisible = false;
                    UcDebitDateVM.IsCancelVisible = false;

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

        public override void Run_CancelCommand() {
            BookingShowResult.wBookingStatus = "CL";
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            UcDebitDateVM.Status = BookingShowResult.wBookingStatus;
            UcDebitDateVM.IsDebitDateEnable = false;
            UcDebitDateVM.IsExpenseDateEnable = true;
            UcDebitDateVM.wCancelDate = DateTime.Now.Date;
            UcDebitDateVM.IsCancelReasonEnable = true;
            UcDebitDateVM.IsCancelDebitVisible = false;
            UcDebitDateVM.IsCancelVisible = true;

            base.Run_CancelCommand();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                case "ADDITIONALEXPENSESLST":
                    OnDeleteAdditionalExpense(pParam.bData as AdditionalExpensesDetails);
                    break;
            }
        }

        #region Booking Receipt
        protected override long? BookingRefRid => this.BookingShowResult?.wBookingRid;

        protected override GetBookingReceiptRt GetBookingReceiptRt() {
            //只有第一行數據顯示日期、服務類型、編號
            int i = 0;
            return new GetBookingReceiptRt {
                FunctionCd = this.FunctionCd,
                CustomerName = this.UcStrCounterAndAccountVM.wOwnerName,
                CustomerPhone = this.UcStrCounterAndAccountVM.wOwnerAuthTelephone,
                CreateUsrName = this.BookingShowResult.wCreatedByCName,
                ReceitNo = this.BookingShowResult.wRefNo,//發票單號為eBooking.wRefNo
                CurrencyType = this.BookingShowResult.wCurrCode,
                PayMethod = this.PaymentMethodLst.FirstOrDefault(item => item.Key == this.PaymentMethod)?.Title?.Replace($"{this.PaymentMethod} - ", ""),
                Bookings = this.ShowTicketPriceLst?.Where(item => item.wQuantity > 0).Select(item => {
                    i++;
                    return new BookingRt {
                        BookingRid = this.BookingRefRid,
                        BookingRefNo = i == 1 ? this.BookingShowResult.wRefNo : null,
                        BookingType = i == 1 ? Lang.wShow : null,
                        UnitPrice = item.wAmount,
                        Quantity = item.wQuantity,
                        DebitDate = i == 1 ? this.UcDebitDateVM.wDebitDate : null,
                        Contents = new BookingShowTicketInfo[] {
                            new BookingShowTicketInfo {
                                BookerName = this.UcStrCounterAndAccountVM.wOwnerName,
                                ShowName = this.ShowLst.FirstOrDefault(show => show.Key == this.SelectedShow.Key)?.Title,
                                TicketType = item.wTicketType,
                                ShowTime = BookingShowResult.wShowDt
                            }
                        }
                    };
                }).ToArray()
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

        private void UcExpenseDateTime_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDateViewModel" + "_" + e.PropertyName);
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

        private void UcTaskSheetLstViewModel_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcTaskSheetLstViewModel" + "_" + e.PropertyName);
        }

        private void UcTravelPackageVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "IsUseTravelPackage":
                    if (BookingShowResult.wBookingStatus.IsNull("P") == "P" && !UcTravelPackageVM.IsInitState) {
                        if (UcTravelPackageVM.IsUseTravelPackage) {
                            PaymentMethod = "TP";
                            BookingShowResult.wExpenseAmt = 0;
                        }
                        else if (PaymentMethod == "TP") {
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

        #region EVENT FUNCTIONS
        // 事件，CallActionMethod（成本、單價、票量變化，計算總成本、總值）
        public void ShowTicketPriceQtyChange() {
            CalculateTicketPrice();
        }
        #endregion

        #region LOADDROPDOWN
        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _paymentMethodLst = null;
                ObservableCollection<Option> _giftReasonLst = null;
                ObservableCollection<Option> _showList = null;
                ObservableCollection<Option> _travelAgencyList = null;
                ObservableCollection<Option> _ticketCollectionPointList = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => this.LoadProgramAgentLst(),
                        () => _paymentMethodLst = Utils.GetLookupList("PAYMENT_TYPE"),
                        () => _giftReasonLst = Utils.GetLookupList(CRMConstant.GiftReason),
                        () => _showList = this.LoadShows(string.Empty),
                        () => _travelAgencyList = TravelAgencyList.GetShowTicketTravelAgencyLst(),
                        () => _ticketCollectionPointList = TicketCollectionPointList.GetShowTicketCollectionPointLst()
                    );
                });

                PaymentMethodLst = new ObservableCollection<Option>(_paymentMethodLst.Foreach(item => item.IsEnabled = item.Key != "PR"));
                GiftReasonLst = _giftReasonLst;
                ShowLst = _showList;
                TravelAgencyLst = _travelAgencyList;
                TicketCollectionPointLst = _ticketCollectionPointList;
            }
            catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Show Ticket Details", ParamIn.bActionType.ToString(), e.Message));
            }
        }
        //2024-10-14 Osborn fix, OP#1240, filter supplier
        private ObservableCollection<Option> LoadShows(string supplierRID) {
            var _showLst = new ObservableCollection<Option>();

            var _rt = new GetShowRt() {
                pName = "",
                pStatus = "",
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetShow(_rt);
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                this.__shows = _rp.wLst;
                //2024-10-14 Osborn add, filter supplier, OP#1240
                _showLst.AddRange(_rp.wLst.Where(item => item.wStatus == 'A' && (item.wSupplier.ToString() == supplierRID || string.IsNullOrEmpty(supplierRID))).Select(item => new Option { Title = item.wName, Key = item.RowID.ToString() }));
            }

            return _showLst;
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

        #region LOAD BOOKING
        private async Task<bool> LoadData(long pBookingRid) {
            bool hasError = false;

            if (pBookingRid > 0) {
                try {
                    GetBookingRp _bookingRp = null;
                    GetBookingShowByBookingRidRp _showTicketRp = null;

                    await Task.Factory.StartNew(() => {
                        Parallel.Invoke(
                            () => _bookingRp = LoadBookingData(pBookingRid),
                            () => _showTicketRp = LoadBookingShowTicketData(pBookingRid));
                    });

                    if (!hasError)
                        hasError = this.LoadBookingDataCallback(_bookingRp);

                    if (!hasError)
                        hasError = this.LoadBookingShowTicketDataCallback(_showTicketRp);

                    // load eBooking、eBookingFerry失敗，不再load其他數據
                    if (!hasError)
                        await this.LoadBookingRelatedData(pBookingRid);
                }
                catch (Exception e) {
                    hasError = true;
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wBookingFerry, ParamIn.bActionType.ToString(), e.Message));
                }
            }
            else {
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
                    }
                    else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                }
                else {
                    ShowMessage(DialogType.Error, _rp.msg);
                }
            }

            return hasError;
        }

        private GetBookingShowByBookingRidRp LoadBookingShowTicketData(long pBookingRid) {
            var _rt = new GetBookingShowByBookingRidRt() {
                pBookingRid = pBookingRid,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetBookingShowByBookingRid(_rt);
        }

        private bool LoadBookingShowTicketDataCallback(GetBookingShowByBookingRidRp _rp) {
            bool hasError = true;
            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        BookingShowResult = _rp.wLst.First(); // eBookingFerry Record
                        this.__oldBookingStatus = BookingShowResult.wBookingStatus; // 唯一设置此值的地方

                        hasError = false;
                    }
                    else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                }
                else {
                    ShowMessage(DialogType.Error, _rp.msg);
                }
            }

            return hasError;
        }

        private async Task LoadBookingRelatedData(long pBookingRid) {
            GetVoucherByBookingRidRp _voucherRp = null;
            GetTicketCollectionByBookingRidRp _tcpRp = null;
            GetAdditionalExpenseByBookingRidRp _addExpRp = null;

            await Task.Factory.StartNew(() => {
                Parallel.Invoke(
                    () => _voucherRp = this.LoadVoucherData(pBookingRid),
                    () => _tcpRp = this.LoadTicketCollectionData(pBookingRid),
                    () => _addExpRp = this.LoadAdditionalExpenseData(pBookingRid));
            });

            this.LoadVoucherDataCallback(_voucherRp);
            this.LoadTicketCollectionDataCallback(_tcpRp);
            this.LoadAdditionalExpenseDataCallback(_addExpRp);
        }

        private GetTicketCollectionByBookingRidRp LoadTicketCollectionData(long pBookingRid) {
            var _rt = new GetTicketCollectionByBookingRidRt() {
                pBookingRid = pBookingRid,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetTicketCollectionByBookingRid(_rt);
        }

        private void LoadTicketCollectionDataCallback(GetTicketCollectionByBookingRidRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                TicketCollectionResult = _rp.wLst.FirstOrDefault();

                HandleBy = TicketCollectionResult.wCollStaff;
                if (!string.IsNullOrWhiteSpace(TicketCollectionResult.wTicCollPoint)) {
                    SelectedCollPoint = this.TicketCollectionPointLst?.FirstOrDefault(item => item.Key == TicketCollectionResult.wTicCollPoint);
                }

                __oldTicketCollectionResult = (GetTicketCollectionByBookingRidResult)RollsMary.Share.Utils.CloneObject(TicketCollectionResult);
            }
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
            }
            else {
                VoucherLst = new ObservableCollection<SeteVoucherResult>();
            }

            __oldVoucherLst = new ObservableCollection<SeteVoucherResult>(VoucherLst);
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

            this.UpdateAdditionalFee();
            this.ShowAddionalExpInProgressMsg();
        }
        #endregion

        #region CashTransfer
        private async void AddCashTransfer() {
            if (__oldBookingShowResult.wPaymentMethod == PaymentMethod &&
                UcStrCounterAndAccountVM != null && BookingResult.RowID > 0 &&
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

                if (UcCashTransferVM != null && UcCashTransferVM.CashTransferLst_UserControlData != null && UcCashTransferVM.CashTransferLst_UserControlData.Count() > 0) {
                    BookingShowResult.wReceiptNo = string.Join(",", UcCashTransferVM.CashTransferLst_UserControlData.Select(obj => obj.wRefNo));
                    IsPaymentMethod_DC = false;
                }
            }
            else {
                ShowMessage(DialogType.Information, Lang.msg_saveFerryBookingFirst);
            }
        }

        private async void EditCashTransfer(GetCashTransferLst_UserControlResult result) {
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            CreatePopup(typeof(CashTransferDtlView), string.Empty, _param, true, ActionType.UPDATE);

            UcCashTransferVM.BookingRid = BookingShowResult.wBookingRid;
            await UcCashTransferVM.LoadData();
        }

        private async void OpenRelatedCashTransfer() {
            if (BookingResult.RowID <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveHeliBookingFirst);
            }
            else {
                var _item = new GetCashTransferByBookingResult() { wOutAgentCodeIn = BookingResult.wDebitAgentCodeIn, wCrtDt = BookingResult.wDebitDt };
                ModelBase _param = new ModelBase() { bData = _item, bFunctionCd = FunctionCd, bRowID = BookingResult.RowID, bRefNo = "" };
                CreatePopup(typeof(UcRelatedCashTransferView), string.Empty, _param, true);

                if (!string.IsNullOrEmpty(_param.bRefNo) && BookingShowResult.wReceiptNo != _param.bRefNo)
                    BookingShowResult.wReceiptNo = _param.bRefNo;

                UcCashTransferVM.BookingRid = BookingResult.RowID;
                await UcCashTransferVM.LoadData();
            }
        }
        #endregion

        #region AdditinalExpense
        private async void AddAdditionalExpense() {
            if (BookingShowResult.wBookingRid <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveFerryBookingFirst);
            }
            else {
                ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "AdditionalExpenseDetails";
                _param.bRowID = BookingShowResult.wBookingRid;
                _param.bData = Utils.SetAdditionalExpensesServiceCounter(UcStrCounterAndAccountVM, null, UcTravelPackageVM.wEventCodeRid);
                _param.bMsg = "Show Ticket";
                CreatePopup(typeof(AdditionalExpensesInfoDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                GetAdditionalExpenseByBookingRidRp _rp = await Task.Factory.StartNew(() => LoadAdditionalExpenseData(BookingShowResult.wBookingRid));
                this.LoadAdditionalExpenseDataCallback(_rp);
            }
        }

        private async void EditAdditonalExpense(AdditionalExpensesDetails result) {
            ModelBase _param = new ModelBase() { bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bPageActionType = "AdditionalExpenseDetails";
            _param.bRowID = result.wBookingRefRid;
            _param.bMsg = "Show Ticket";
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), string.Empty, _param, true, ActionType.UPDATE, true, false);

            GetAdditionalExpenseByBookingRidRp _rp = await Task.Factory.StartNew(() => LoadAdditionalExpenseData(BookingShowResult.wBookingRid));
            this.LoadAdditionalExpenseDataCallback(_rp);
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
            }
            else {
                var _rt = new ActionBookingAdditionalExpensesRt() {
                    bActionType = 'D',
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bNonceToken = __nonceGuid,
                    bIp = LoginInfo.wCurrentIp
                };

                _rt.pBookingResult = SetBookingResult(result, _wUpdBy);
                _rt.pAdditionalExpenseResult = SetAdditionalExpenseResult(result, _wUpdBy);
                _rt.pVoucherLst = null;

                var _rp0 = await Task.Factory.StartNew(() => __repository.ActionBookingAdditionalExpenses(_rt, result.wBookingRefRid, ActionType.DELETE));
                if (string.Compare(_rp0?.msg, "OK", true) != 0) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Additional Expenses Booking", ActionType.DELETE.ToString(), _rp0.msg));
                }
                else {
                    GetAdditionalExpenseByBookingRidRp _rp1 = await Task.Factory.StartNew(() => LoadAdditionalExpenseData(BookingShowResult.wBookingRid));
                    this.LoadAdditionalExpenseDataCallback(_rp1);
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
                AdditionalExpenseAmt = (long)_list.Sum(x => x.wTotalAmt);
            }
            else {
                AdditionalExpenseAmt = 0;
            }
        }

        private void ShowAddionalExpInProgressMsg(bool pDisplayMsg = false) {
            // 未完成其他消费数量
            var _unCompletedCount = UcAdditionalExpensesLstVM.AdditionalExpensesList?.Count(x => x.wBookingStatus == "P");
            if (_unCompletedCount > 0) {
                if (pDisplayMsg && BookingShowResult.wBookingStatus == "C")
                    ShowMessage(DialogType.Information, string.Format(Lang.Msg_AdditionalExpensesInInProgress, _unCompletedCount));
                else
                    AddionalExpInProgressMsg = string.Format(Lang.Msg_AdditionalExpensesInInProgress, _unCompletedCount);
            }
            else
                AddionalExpInProgressMsg = string.Empty;
        }
        #endregion

        #region Voucher
        private void AddVoucher() {
            if (BookingShowResult.wBookingRid <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingShowFirst);
            }
            else {
                ModelBase _param = new ModelBase() { bData = Utils.GeTempUsedVoucherNo(VoucherLst, UcAdditionalExpensesLstVM), bFunctionCd = ViewModelCode.VOUCHERLST };
                CreatePopup(typeof(eVoucherLstView), string.Empty, _param, true);

                AddVoucherLstData(_param);
            }
        }

        private void AddVoucherLstData(ModelBase pRtn) {
            var _voucherLst = pRtn.bData as List<GetVoucherResult>;

            if (_voucherLst?.Count > 0) {
                foreach (var item in _voucherLst) {
                    if (VoucherLst.Count(x => x.wVoucherRid == item.RowID) == 0) {
                        var rt = new SeteVoucherResult() {
                            wBookingRid = BookingShowResult.wBookingRid,
                            wVoucherRid = item.RowID,
                            wVoucherNo = item.wVoucherRefNo.ToString(),
                            wVoucherType = item.wVoucherType,
                            wAmount = item.wVoucherValue,
                            wServiceCounterName = item.wCounterCName,
                            wServiceCounterRid = item.wCounterRID,
                            wLineGrp = item.wCorporateCName.IsNull(string.Empty),
                            wCurrCode = item.wVoucherCurrCode,
                            wRemark = item.wRemark,
                            wTicketType = "SHOWTICKET",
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

        private void RemoveVoucher(SeteVoucherResult voucher) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                VoucherLst.Remove(voucher);
                voucher.wStatus = "T";
            }
        }
        #endregion

        #region Save Booking
        private async Task<bool> SaveBookingResult(long pUpdBy) {
            var hasError = false;

            try {
                // 如果沒有經手人，拋出異常
                if (pUpdBy <= 0)
                    throw new ArgumentException(Lang.global_msgMissActionCode);

                this.IsBusy = true;

                if (string.IsNullOrWhiteSpace(BookingShowResult.wBookingStatus))
                    BookingShowResult.wBookingStatus = "P";

                var _rt = new ActionBookingShowTicketRt {
                    bActionType = ParamIn.bActionType.ToString()[0],
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bNonceToken = Guid.NewGuid().ToString(),
                    bIp = LoginInfo.wCurrentIp
                };
                _rt.pBookingResult = this.SetBookingResult(BookingShowResult.wBookingStatus, pUpdBy);
                _rt.pBookingShowResult = this.SetBookingShowResult(BookingShowResult.wBookingStatus, pUpdBy);
                _rt.pTicketCollectionResult = this.SetTicketCollectionResult(BookingShowResult.wBookingRid, pUpdBy);
                _rt.pVoucherLst = this.SetVoucherResult(BookingShowResult.wBookingStatus, pUpdBy);
                _rt.pShowTicketPriceLst = this.SetShowTicketPriceResult(BookingShowResult.wBookingRid);

                this.SetDefualtValue(_rt, BookingShowResult.wBookingStatus);

                //获取扣數櫃台的貨幣
                _rt.pBookingShowResult.wCurrCode = this.GetDebitCounterCurrrCode(_rt.pBookingResult.wDebitCounterRid);

                //datime 转string 转到WCF 解决时区
                _rt.pBookingResult.wCancelDate = _rt.pBookingResult.wCancelDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                _rt.pBookingResult.wDepositDebitDate = _rt.pBookingResult.wDepositDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                _rt.pBookingResult.wCancelDebitDate = _rt.pBookingResult.wCancelDebitDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                _rt.pBookingResult.wDebitDate = _rt.pBookingResult.wDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                _rt.pBookingResult.wExpDateTime = _rt.pBookingResult.wExpDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                _rt.pBookingShowResult.wGetTicketDateTime = _rt.pBookingShowResult.wGetTicketTime.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                _rt.pBookingShowResult.wShowDateTime = _rt.pBookingShowResult.wShowDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                if (_rt.pTicketCollectionResult != null)
                    _rt.pTicketCollectionResult.wCollDateTime = _rt.pTicketCollectionResult.wCollDate?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);

                var _rp = await Task.Factory.StartNew(() => __repository.ActionBookingShowTicket(_rt, ParamIn.bActionType));
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Details", ParamIn.bActionType.ToString(), _rp.msg));
                }
                else {
                    await this.LoadData(_rp.wBookingRid);

                    await UpdateBookingData();
                    PaymentMethod = BookingShowResult.wPaymentMethod;

                    ShowMessage(DialogType.Information, Lang.booking_Show_Save_Success);

                    TaskSheetLstRt.pRelatedRid = _rp.wBookingRid;
                    TaskSheetLstRt.pRelatedType = "eBooking";

                    GetDocumentByRefTableRt.pRefRID = _rp.wBookingRid;
                    GetDocumentByRefTableRt.pRefTable = "eBooking";

                    // Booking Related Expenses Transaction
                    UcBookingRelatedExpTranVM.BookingRid = _rp.wBookingRid;
                    UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                    UcBookingRelatedExpTranVM.Status = 'A';
                    UcBookingRelatedExpTranVM.LoadData();

                    UcCashTransferVM.BookingRid = _rp.wBookingRid;
                    await UcCashTransferVM.LoadData();

                    // Send SMS
                    this.SendSMS();

                    ParamIn.bActionType = ActionType.UPDATE;

                    KeepOldValues();
                    KeepOldBookingValues();
                    IsInitState = false;

                    hasError = false;
                }
            }
            catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typeBOOKINGSHOWTICKETDTL_Core, ParamIn.bActionType.ToString(), e.Message));
            }
            finally {
                this.IsBusy = false;
            }

            return hasError;
        }

        private SetBookingResult SetBookingResult(string pBookingStatus, long pUpdBy) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            var _bookingResult = new SetBookingResult {
                RowID = BookingResult.RowID,
                wBookingType = "SHOWTICKET",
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

        private GetBookingShowResult SetBookingShowResult(string pBookingStatus, long pUpdBy) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            var _showTicketResult = new GetBookingShowResult {
                RowID = BookingShowResult.RowID,
                wBookingRid = BookingShowResult.wBookingRid,
                wCurrCode = BookingShowResult.wCurrCode,
                wExpenseAmt = BookingShowResult.wExpenseAmt,
                wGetTicketTime = BookingShowResult.wGetTicketTime,
                wHaveTicket = wHaveTicket == 'Y' ? 'Y' : 'N',
                wOrderNo = BookingShowResult.wOrderNo,
                wOtherName = wOtherName.IsNull(string.Empty),
                wPaymentMethod = PaymentMethod,
                wReceiptNo = BookingShowResult.wReceiptNo.IsNull(string.Empty),
                wRemark = BookingShowResult.wRemark.IsNull(string.Empty),
                wScalpedTicket = IsScalpedTicket ? 'Y' : 'N',
                wShowDt = BookingShowResult.wShowDt,
                wShowRid = BookingShowResult.wShowRid,
                wStatus = 'A',
                wSupplier = BookingShowResult.wSupplier.IsNull(string.Empty),
                wTotalAmt = BookingShowResult.wTotalAmt,
                wTotalCost = BookingShowResult.wTotalCost,
                wTotalQuantity = BookingShowResult.wTotalQuantity,
                wTravelAgencyRid = BookingShowResult.wTravelAgencyRid,
                wUseBlackCard = BookingShowResult.wUseBlackCard,
                wUnqualifiedRid = BookingShowResult.wUnqualifiedRid,
                wCrtBy = BookingShowResult.RowID > 0 ? BookingShowResult.wCrtBy : pUpdBy,
                wCrtDt = BookingShowResult.RowID > 0 ? BookingShowResult.wCrtDt : RollsMary.Share.Utils.Now,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
                wBookingStatus = pBookingStatus,
                wOldBookingStatus = this.__oldBookingStatus // 返回此值用来判断订单是否被其他用户做了状态转换操作（确认消费等）
            };

            return _showTicketResult;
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

            if (new[] { "CL", "RF", "UQ" }.Contains(pBookingStatus))
                VoucherLst.Foreach(c => c.wStatus = "T");

            return VoucherLst?.Foreach(item => {
                item.wCrtBy = item.wCrtBy > 0 ? item.wCrtBy : pUpdBy;
                item.wUpdBy = pUpdBy;
                item.wUpdDt = RollsMary.Share.Utils.Now;
            }).ToArray();
        }

        private GetShowTicketPriceByBookingShowIdResult[] SetShowTicketPriceResult(long pBookingShowRid) {
            return this.ShowTicketPriceLst.Select(q => new GetShowTicketPriceByBookingShowIdResult() {
                wBookingShowRid = pBookingShowRid,
                wShowTicketPriceRid = q.wShowTicketPriceId,
                wQuantity = q.wQuantity,
                wAmount = q.wAmount,
                wCost = q.wCost
            }).ToArray();
        }

        private void SetDefualtValue(ActionBookingShowTicketRt rt, string pBookingStatus) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            if (new[] { "P", "UQ", "RF", "CL" }.Contains(pBookingStatus)) {
                rt.pBookingResult.wReqDepartment = rt.pBookingResult.wReqDepartment.IsNull("0");
                rt.pBookingShowResult.wOrderNo = rt.pBookingShowResult.wOrderNo.IsNull("0");
                rt.pBookingShowResult.wCurrCode = rt.pBookingShowResult.wCurrCode.IsNull("HKD");
                rt.pBookingShowResult.wOtherName = rt.pBookingShowResult.wOtherName.IsNull("0");
                rt.pBookingShowResult.wShowRid = rt.pBookingShowResult.wShowRid <= 0 ? -1 : rt.pBookingShowResult.wShowRid;
                rt.pBookingShowResult.wPaymentMethod = rt.pBookingShowResult.wPaymentMethod.IsNull("DA");
            }
        }

        private void SendSMS() {
            if ((BookingShowResult.wBookingStatus != __originalBookingStatus &&
                TicketCollectionResult.wIsCollected != "true" &&
                (BookingShowResult.wBookingStatus == "C" ||
                BookingShowResult.wBookingStatus == "RF") ||
                (IsTicketCollection && TicketCollectionResult.wIsCollected == "true"))) {
                string _smsTemplateType = "";
                if (IsTicketCollection && TicketCollectionResult.wIsCollected == "true")
                    _smsTemplateType = SMSTemplateType.SMS_CRM_SHOWBOOKING_REMIND;
                else if (BookingShowResult.wBookingStatus == "C")
                    _smsTemplateType = SMSTemplateType.SMS_CRM_SHOWBOOKING;
                else if (BookingShowResult.wBookingStatus == "RF")
                    _smsTemplateType = SMSTemplateType.SMS_CRM_SHOWBOOKING_REFUND;

                try {
                    CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                        bPageActionType = _smsTemplateType,
                        bRowID = BookingShowResult.wBookingRid,
                        bRefNo = "SMS_CRM_SHOWBOOKING",
                        bGuid = __nonceGuid
                    }, true);

                    __originalBookingStatus = BookingShowResult.wBookingStatus;
                }
                catch (Exception ex) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), ex.Message));
                }
            }
        }
        #endregion

        #region Delete Booking
        private async Task<bool> DeleteBookingResult() {
            bool hasError = true;

            try {
                // 檢查是否輸入經手人
                long _wUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
                if (_wUpdBy <= 0)
                    throw new ArgumentException(Lang.global_msgMissActionCode);

                this.IsBusy = true;

                var result = __oldBookingShowResult;

                var _rt = new ActionBookingShowTicketRt {
                    bActionType = 'D',
                    bNonceToken = __nonceGuid,
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };
                _rt.pBookingResult = SetBookingResult(result, _wUpdBy);
                _rt.pBookingShowResult = SetBookingShowResult(result, _wUpdBy);
                _rt.pShowTicketPriceLst = null;
                _rt.pTicketCollectionResult = null;
                _rt.pVoucherLst = null;

                var _rp = await Task.Factory.StartNew(() => __repository.ActionBookingShowTicket(_rt, ActionType.DELETE));
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Show Booking Details", ActionType.DELETE.ToString(), _rp.msg));
                }
                else {
                    hasError = false;
                }
            }
            catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Show Ticket Booking", e.Message));
            }
            finally {
                this.IsBusy = false;
            }

            return hasError;
        }

        private SetBookingResult SetBookingResult(GetBookingShowByBookingRidResult result, long pUpdBy) {
            return result == null ? null : new SetBookingResult() {
                RowID = result.wBookingRid,
                wUpdBy = pUpdBy,
                wCancelBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetBookingShowResult SetBookingShowResult(GetBookingShowByBookingRidResult result, long pUpdBy) {
            return result == null ? null : new GetBookingShowResult {
                RowID = result.RowID,
                wBookingRid = result.wBookingRid,
                wBookingStatus = string.Compare(result.wBookingStatus, "C", true) == 0 ? "RF" : "CL",
                wOldBookingStatus = result.wBookingStatus, // 此值不能為空
                wUseBlackCard = 'N',
                wHaveTicket = 'N',
                wScalpedTicket = 'N',
                wOtherName = string.Empty,
                wStatus = 'T',
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
            };
        }
        #endregion

        #region Copy Booking
        private void CopyBooking() {
            if (BookingShowResult.wBookingRid <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingShowFirst);
            }
            else {

                var _rt = new ActionBookingShowTicketRt {
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bNonceToken = Guid.NewGuid().ToString(),
                    bIp = LoginInfo.wCurrentIp
                };
                _rt.pBookingResult = this.SetBookingResult("P", 0);
                _rt.pBookingShowResult = this.SetBookingShowResult("P", 0);
                _rt.pTicketCollectionResult = this.SetTicketCollectionResult(0, 0);
                _rt.pVoucherLst = this.SetVoucherResult("P", 0);
                _rt.pShowTicketPriceLst = this.SetShowTicketPriceResult(0);

                Before_CloseCommand();
                base.Run_CloseCommand();

                ModelBase _param = new ModelBase() { bData = _rt, bActionType = ActionType.COPY, bFunctionCd = ViewModelCode.BOOKINGSHOWTICKETLST };
                CreatePopup(typeof(BookingShowTicketDtlView), string.Empty, _param, true, _param.bActionType);
            }
        }
        #endregion

        #region Update Booking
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
                    BookingResult.wDepositDebitDt);

                UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = string.Empty;
                UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = string.Empty;

                UcDebitDateVM.wDebitDate = BookingResult.wDebitDt;
                UcDebitDateVM.wExpenseDateTime = BookingResult.wExpDateTime.TryParse<DateTime>(BookingResult.wExpDt);
                UcDebitDateVM.Status = BookingShowResult.wBookingStatus;
                //Assign Travel Package Id
                //UcTravelPackageVM.IsUseTravelPackage = BookingResultData.wUseTravelPkg == 'Y' ? true : false;
                UcTravelPackageVM.wTravePkgRid = BookingResult.wTravePkgRid.ToString();
                UcTravelPackageVM.wEventCodeRid = BookingResult.wEventCodeRid;
                if (UcTravelPackageVM.EventCodeLst?.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0)
                    UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.FirstOrDefault(item => item.Key == UcTravelPackageVM.wEventCodeRid.ToString());

                if ((BookingShowResult.wBookingStatus == "CL" || BookingShowResult.wBookingStatus == "RF")) {
                    UcDebitDateVM.wCancelDate = BookingResult.wCancelDt;
                    UcDebitDateVM.wCancelReason = BookingResult.wCancelReasonCd;
                    UcDebitDateVM.wOtherReason = BookingResult.wOtherReason;
                    UcDebitDateVM.wCancelDebitDate = BookingResult.wCancelDebitDt;
                }
            }
        }

        private void UpdateBookingShowData() {
            if (BookingShowResult != null) {
                PaymentMethod = BookingShowResult.wPaymentMethod;

                //----------------不要調亂下面順序----------------------
                IsScalpedTicket = BookingShowResult.wScalpedTicket == 'Y';
                if (__shows?.Length > 0 && BookingShowResult.wShowRid > 0)
                    SelectedShow = __shows.Where(item => item.RowID == BookingShowResult.wShowRid).Select(item => new Option { Title = item.wName, Key = item.RowID.ToString() }).FirstOrDefault();
                // 此句要放到SelectedShow = xx 後面，默認SelectedShow改變，都默認為官方票，如果放到它之前，選擇的是非官方票的值就會被覆蓋
                wOtherName = BookingShowResult.wOtherName;
                wHaveTicket = BookingShowResult.wHaveTicket;
                IsShowFullDay = BookingShowResult.wIsShowFullDay == 'Y';
                //----------------------------------------------------------

                if (!string.IsNullOrEmpty(BookingShowResult.wGetTicketDateTime))
                    this.BookingShowResult.wGetTicketTime = Convert.ToDateTime(BookingShowResult.wGetTicketDateTime);

                if (BookingShowResult.wIsShowFullDay == 'Y')
                    this.BookingShowResult.wShowDt = this.BookingShowResult.wShowDt.Date;

                UcDebitDateVM.UcUpdatedbyVM.wUpdByCName = BookingShowResult.wUpdByCName;
                UcDebitDateVM.UcUpdatedbyVM.wUpdDt = BookingShowResult.wUpdDt;
                UcDebitDateVM.UcUpdatedbyVM.wCreateDate = BookingShowResult.wCrtDt;
                UcDebitDateVM.UcUpdatedbyVM.wCreatedByCName = BookingShowResult.wCreatedByCName;
                UcDebitDateVM.UcUpdatedbyVM.IsShow = true;
            }
        }

        private async Task UpdateBookingDataByTravelPkg(SetBookingResult pBookingResult) {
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
                UcDebitDateVM.wOtherReason = pBookingResult.wOtherReason;
            }
        }

        private async Task UpdateBookingDataByCopy(SetBookingResult pBookingResult) {
            if (pBookingResult != null) {
                UcStrCounterAndAccountVM.IsEditMode = true;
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
            }
        }

        private void UpdateBookingShowDataByCopy(GetBookingShowResult pBookingShowResult) {
            if (pBookingShowResult != null) {
                BookingShowResult.wShowRid = pBookingShowResult.wShowRid;
                BookingShowResult.wShowDt = pBookingShowResult.wShowDt;
                BookingShowResult.wOrderNo = pBookingShowResult.wOrderNo;
                BookingShowResult.wSupplier = pBookingShowResult.wSupplier;
                BookingShowResult.wCurrCode = pBookingShowResult.wCurrCode;
                BookingShowResult.wTravelAgencyRid = pBookingShowResult.wTravelAgencyRid;
                BookingShowResult.wTotalQuantity = pBookingShowResult.wTotalQuantity;
                BookingShowResult.wTotalAmt = pBookingShowResult.wTotalAmt;
                BookingShowResult.wExpenseAmt = pBookingShowResult.wExpenseAmt;
                BookingShowResult.wTotalCost = pBookingShowResult.wTotalCost;
                BookingShowResult.wRemark = pBookingShowResult.wRemark;
                BookingShowResult.wUseBlackCard = pBookingShowResult.wUseBlackCard;
                BookingShowResult.wReceiptNo = pBookingShowResult.wReceiptNo;
                BookingShowResult.wScalpedTicket = pBookingShowResult.wScalpedTicket;
                BookingShowResult.wHaveTicket = pBookingShowResult.wHaveTicket;
                BookingShowResult.wOtherName = pBookingShowResult.wOtherName;
                BookingShowResult.wScalpedTicket = pBookingShowResult.wScalpedTicket;
                BookingShowResult.wGetTicketTime = pBookingShowResult.wGetTicketTime;
                BookingShowResult.wStatus = 'A';
                BookingShowResult.wPaymentMethod = pBookingShowResult.wPaymentMethod;
                //----------------不要調亂下面順序----------------------
                IsScalpedTicket = BookingShowResult.wScalpedTicket == 'Y';
                if (ShowLst?.Count > 0 && pBookingShowResult.wShowRid > 0)
                    SelectedShow = ShowLst.FirstOrDefault(item => item.Key == pBookingShowResult.wShowRid.ToString());
                // 此句要放到SelectedShow = xx 後面，默認SelectedShow改變，都默認為官方票，如果放到它之前，選擇的是非官方票的值就會被覆蓋
                PaymentMethod = BookingShowResult.wPaymentMethod;
                wOtherName = BookingShowResult.wOtherName;
                wHaveTicket = BookingShowResult.wHaveTicket;
                IsShowFullDay = BookingShowResult.wIsShowFullDay == 'Y';
                //-------------------------------------------------------------------
                if (BookingShowResult.wIsShowFullDay == 'Y')
                    BookingShowResult.wShowDt = BookingShowResult.wShowDt.Date;
            }
        }

        private void UpdateTicketCollectionDataByCopy(SetTicketCollectionResult pTicketCollectionResult) {
            if (pTicketCollectionResult != null) {
                TicketCollectionResult = new GetTicketCollectionByBookingRidResult();
                TicketCollectionResult.wTicCollPoint = pTicketCollectionResult.wTicCollPoint;
                if (!string.IsNullOrWhiteSpace(pTicketCollectionResult.wTicCollPoint)) {
                    SelectedCollPoint = this.TicketCollectionPointLst?.FirstOrDefault(item => item.Key == TicketCollectionResult.wTicCollPoint);
                }

                TicketCollectionResult.wCollRemark = pTicketCollectionResult.wCollRemark;
                HandleBy = TicketCollectionResult.wCollStaff;
                __oldTicketCollectionResult = (GetTicketCollectionByBookingRidResult)RollsMary.Share.Utils.CloneObject(TicketCollectionResult);
            }
        }
        #endregion

        #region PRIVATE FUNCTIONS
        private void SetBookingDefaultValueForTravelPkg() {
            BookingShowResult.wCurrCode = "HKD";
            BookingShowResult.wStatus = 'A';
            BookingShowResult.wUseBlackCard = 'N';
            BookingShowResult.wTotalQuantity = 0;
            BookingShowResult.wBookingStatus = "";
            BookingShowResult.wScalpedTicket = 'N';
            BookingShowResult.wHaveTicket = 'N';
            BookingShowResult.wOtherName = string.Empty;
            BookingShowResult.wGetTicketTime = DateTime.MinValue;

            UcDebitDateVM.wExpenseDateTime = DateTime.Now;
        }

        private void EnableShowTicketsFieldsForTravelPkg() {
            UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
            UcStrCounterAndAccountVM.IsUpdate = false;
            UcStrCounterAndAccountVM.LoadData(false);
            UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

            UcStrCounterAndAccountVM.IsUpdate = false;

            UcStrCounterAndAccountVM.IsEnable = true;
            UcDebitDateVM.IsEnable = true;

            UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
            UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
            UcStrCounterAndAccountVM.IsClientReqEnable = true;
            UcStrCounterAndAccountVM.IsDebitClientEnable = true;
        }

        private void LoadShowTicketPriceLst(long pBookingShowRid) {
            if (SelectedShow != null) {
                BookingShowResult.wShowRid = SelectedShow.Key.TryParse<long>();

                var _rt = new GetShowTicketPriceByBookingShowIdRt {
                    bIp = LoginInfo.wCurrentIp,
                    pShowRid = BookingShowResult.wShowRid,
                    //New --> 加載票務
                    //Edit --> P狀態下加載最新票務
                    //     --> 非P狀態下，加載已確認票務
                    pBookingShowRid = pBookingShowRid
                };

                // 兩個值不能同時為0
                var _rp = _rt.pShowRid <= 0 && _rt.pBookingShowRid <= 0 ? null : __repository.GetShowTicketPriceByBookingShowID(_rt);
                if (_rp?.wLst?.Length > 0) {
                    _rp.wLst.Foreach(item => item.wBookingShowRid = BookingShowResult.RowID);

                    var _lst = new ObservableCollection<ShowTicket>();
                    _lst.AddRange(_rp.wLst.Select(item => new ShowTicket() {
                        wRowID = item.wBookingShowTicketRid,
                        wQuantity = item.wQuantity,
                        wTicketType = item.wTicketType,
                        wShowTicketPriceId = item.wShowTicketPriceRid,
                        wCost = IsScalpedTicket ? item.wUpdatedCost : item.wCost,
                        wAmount = IsScalpedTicket ? item.wUpdatedAmount : item.wAmount,
                        wOfficialAmount = item.wAmount,
                        wOfficialCost = item.wCost,
                        wScalpedAmount = item.wUpdatedAmount,
                        wScalpedCost = item.wUpdatedCost,
                        wShowRId = item.wShowRid,
                        wBookingShowId = item.wBookingShowRid,
                        IsInProgress = IsInProgress,
                        IsScalpedTicket = IsScalpedTicket,
                        IsPriceEnable = IsScalpedTicket && IsInProgress,
                        IsCostEnable = IsScalpedTicket,
                    }));

                    ShowTicketPriceLst = _lst;
                }
                else {

                }
            }
            else {
                ShowTicketPriceLst.Clear();
            }
        }

        private void CalculateTicketPrice() {
            BookingShowResult.wTotalAmt = ShowTicketPriceLst.Sum(item => item.wAmount * item.wQuantity);
            BookingShowResult.wTotalCost = ShowTicketPriceLst.Sum(item => item.wCost * item.wQuantity);
            BookingShowResult.wTotalQuantity = ShowTicketPriceLst.Sum(item => item.wQuantity);
            this.SetExpAmt();
            //BookingShowResult.wExpenseAmt = 0;
            //if (BookingShowResult.wPaymentMethod == "DA" ||
            //    BookingShowResult.wPaymentMethod == "ST-CASH" ||
            //    BookingShowResult.wPaymentMethod == "ST-AP" ||
            //    BookingShowResult.wPaymentMethod == "ST-BT" ||
            //    BookingShowResult.wPaymentMethod == "ST-CC") {
            //    BookingShowResult.wExpenseAmt = BookingShowResult.wTotalAmt;
            //}
        }

        private void SetExpAmt() {
            switch (PaymentMethod) {
                case "DA":
                //case "ST-CASH": //Sun Travel-Cash
                //case "ST-AP": //Sun Travel-Alipay
                //case "ST-BT": //Sun Travel-Bank Transfer
                //case "ST-CC": //Sun Travel-Credit Card
                //case "ST-WC": // Sun Travel-WeChat
                case "PR": //Program
                    BookingShowResult.wExpenseAmt = BookingShowResult.wTotalAmt;
                    break;
                case "GC": //Gifts from company
                    BookingShowResult.wExpenseAmt = BookingShowResult.wTotalAmt;
                    break;
                default:
                    BookingShowResult.wExpenseAmt = 0;
                    break;
            }
        }

        private async void SetProgramPaymentMethodValue() {
            var _programAgent = this.__programAgentLst?.FirstOrDefault(ma => ma.wAgentCodeIn == UcStrCounterAndAccountVM.UcAgentVM.wAgentCodeIn);
            if (_programAgent != null) {
                UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode = this.PRDebitAgentCode;
                UcStrCounterAndAccountVM.UcAgentVM1.wAgentCodeIn = null;
                await this.LoadProgramLst(_programAgent.wAgentCodeIn);
            }
            else {
                this.ProgramLst?.Clear();
            }

            this.SelectedProgram = this.ProgramLst?.Where(item => item.Key.TryParse<long>() > 0 && item.IsEnabled).FirstOrDefault();
        }

        private void LockUnLockFields(string pBookingStatus) {
            pBookingStatus = pBookingStatus.IsNull("P");

            /* ----- Grid Visibility Common Code Started ----- */
            UpdateGridVisibilityHandler(pBookingStatus);
            //ucAdditionalExpensesLstVM.IsVisibleAddAdditionalExpBtn = AdditionalExpGridStatusHandler.AddVisibility;
            //ucAdditionalExpensesLstVM.IsVisibleDeleteAdditionalExpBtn = AdditionalExpGridStatusHandler.DeleteVisibility;
            //ucAdditionalExpensesLstVM.IsVisibleEditAdditionalExpBtn = AdditionalExpGridStatusHandler.EditVisibility;
            /* ----- Grid Visibility Common Code Ended ----- */

            IsInProgress = false;
            IsReceiptShow = false;
            IsHaveTicketEnabled = true;

            //Booking Related Expenses Transaction
            UcBookingRelatedExpTranVM.IsVisible = true;

            if (ParamIn.bActionType == ActionType.UPDATE)
                this.SetCopyButtonVisible();

            if (string.IsNullOrWhiteSpace(pBookingStatus)) {
                IsInProgress = true;
                IsReceiptShow = true;
                return;
            }

            if (pBookingStatus.ToLower().Equals("p")) { // PERFORMANCE_TICKET_STATUS
                IsInProgress = true;
                IsReceiptShow = true;
                //Service Counter and Account Fields
                UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = true; //Debit Service Counter
                UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true; //Service Counter Requested
                UcStrCounterAndAccountVM.IsAccReqEnable = true; //Account Requested
                UcStrCounterAndAccountVM.IsClientReqEnable = true; //Requested Agent
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = this.PaymentMethod != "PR";
                UcStrCounterAndAccountVM.IsDebitClientEnable = true; //Debit Agent
                UcStrCounterAndAccountVM.IsEnableDepositAmt = true;

                UcStrCounterAndAccountVM.IsAsstBookerEnable = true; //Assistant Booker
                UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true; //Assistant Booker Phone
                UcStrCounterAndAccountVM.IsDeptReqEnable = true; //Department Requested
                UcStrCounterAndAccountVM.IsStaffReqEnable = true; //Staff Requested
                UcStrCounterAndAccountVM.IsOwnerEnable = true;
                UcTravelPackageVM.IsEnable = true;

                //Booking Date Fields
                UcDebitDateVM.IsExpenseDateEnable = true;
                UcDebitDateVM.IsDebitDateEnable = true;

                //Booking Details Fields
                IsEnableCurrency = false;

                //Ticket Details Fields
                IsEnableTotalQuantity = false;
                IsEnableExpAmount = false;
                IsTicketPriceEnabled = true;
                //Ticket collection:
                IsAdditionalEnable = true;
                IsPaymentMethod_DC = true;
                IsProgramIDEnabled = true;

            }
            else if (pBookingStatus.ToLower().Equals("c")) { // Completed
                                                             //Service Counter and Account Fields
                IsHaveTicketEnabled = true;
                UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false; //Debit Service Counter
                UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true; //Service Counter Requested
                UcStrCounterAndAccountVM.IsAccReqEnable = false; //Account Requested
                UcStrCounterAndAccountVM.IsClientReqEnable = false; //Requested Agent
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false; //Debit Account
                UcStrCounterAndAccountVM.IsDebitClientEnable = false; //Debit Agent
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;

                UcStrCounterAndAccountVM.IsAsstBookerEnable = true; //Assistant Booker
                UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true; //Assistant Booker Phone
                UcStrCounterAndAccountVM.IsDeptReqEnable = true; //Department Requested
                UcStrCounterAndAccountVM.IsStaffReqEnable = true; //Staff Requested
                UcStrCounterAndAccountVM.IsOwnerEnable = true;
                UcTravelPackageVM.IsEnable = true;

                //Booking Date Fields
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;

                //Booking Details Fields
                IsEnableCurrency = false;
                IsEnableShow = false;
                IsTicketPriceEnabled = false;
                //Ticket Details Fields
                IsEnableTotalQuantity = false;
                IsEnableExpAmount = false;
                IsPaymentMethod_DC = false;

                //Cancel invisible
                UcDebitDateVM.IsCancelVisible = false;
                IsAdditionalEnable = true;
                IsProgramIDEnabled = false;
            }
            else if (pBookingStatus.ToLower().Equals("cl")) { // Cancelled
                UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true; //Service Counter Requested
                UcStrCounterAndAccountVM.IsDeptReqEnable = true; //Department Requested
                UcStrCounterAndAccountVM.IsClientReqEnable = true; //Requested Agent
                UcStrCounterAndAccountVM.IsAsstBookerEnable = true; //Assistant Booker
                UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true; //Assistant Booker Phone
                UcStrCounterAndAccountVM.IsOwnerEnable = true;

                UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false; //Debit Service Counter
                UcStrCounterAndAccountVM.IsAccReqEnable = false; //Account Requested
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false; //Debit Account
                UcStrCounterAndAccountVM.IsDebitClientEnable = false; //Debit Agent
                UcStrCounterAndAccountVM.IsStaffReqEnable = true; //Staff Requested
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                UcTravelPackageVM.IsEnable = true;

                //Booking Date Fields
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;

                //Ticket Details Fields
                IsEnableTotalQuantity = false;
                IsEnableExpAmount = false;
                IsPaymentMethod_DC = false;
                IsEnableShow = false;
                IsTicketPriceEnabled = false;
                //Additional Expenses
                //ucAdditionalExpensesLstVM.IsEnableAddAdditionalExpBtn = true;
                //ucAdditionalExpensesLstVM.IsEnableDeleteAdditionalExpBtn = true;
                //ucAdditionalExpensesLstVM.IsEnableEditAdditionalExpBtn = true;

                //

                //UCDebitDateVM.IsCancelDebitVisible = true;
                UcDebitDateVM.IsDebitDateEnable = false;
                //UCDebitDateVM.IsCancelReasonVisible = true;
                UcDebitDateVM.IsCancelVisible = true;
                IsAdditionalEnable = true;
                IsProgramIDEnabled = false;

            }
            else if (pBookingStatus.ToLower().Equals("rf")) { // Refunded
                UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true; //Service Counter Requested
                UcStrCounterAndAccountVM.IsDeptReqEnable = true; //Department Requested
                UcStrCounterAndAccountVM.IsClientReqEnable = true; //Requested Agent
                UcStrCounterAndAccountVM.IsAsstBookerEnable = true; //Assistant Booker
                UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true; //Assistant Booker Phone
                UcStrCounterAndAccountVM.IsOwnerEnable = true;

                UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false; //Debit Service Counter
                UcStrCounterAndAccountVM.IsAccReqEnable = false; //Account Requested
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false; //Debit Account
                UcStrCounterAndAccountVM.IsDebitClientEnable = false; //Debit Agent
                UcStrCounterAndAccountVM.IsStaffReqEnable = true; //Staff Requested
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                UcTravelPackageVM.IsEnable = true;

                //Booking Date Fields
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;

                //Ticket Details Fields
                IsEnableTotalQuantity = false;
                IsEnableExpAmount = false;
                IsPaymentMethod_DC = false;
                IsEnableShow = false;
                IsTicketPriceEnabled = false;
                //Additional Expenses
                //ucAdditionalExpensesLstVM.IsEnableAddAdditionalExpBtn = true;
                //ucAdditionalExpensesLstVM.IsEnableDeleteAdditionalExpBtn = true;
                //ucAdditionalExpensesLstVM.IsEnableEditAdditionalExpBtn = true;

                UcDebitDateVM.IsCancelVisible = true;
                UcDebitDateVM.IsCancelDebitVisible = true;
                UcDebitDateVM.IsCancelReasonEnable = true;
                IsAdditionalEnable = true;
                IsProgramIDEnabled = false;
            }
            else if (pBookingStatus.ToLower().Equals("uq")) { // Unqualified
                UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true; //Service Counter Requested
                UcStrCounterAndAccountVM.IsDeptReqEnable = true; //Department Requested
                UcStrCounterAndAccountVM.IsClientReqEnable = true; //Requested Agent
                UcStrCounterAndAccountVM.IsAsstBookerEnable = true; //Assistant Booker
                UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true; //Assistant Booker Phone
                UcStrCounterAndAccountVM.IsOwnerEnable = true;

                UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false; //Debit Service Counter
                UcStrCounterAndAccountVM.IsAccReqEnable = false; //Account Requested
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false; //Debit Account
                UcStrCounterAndAccountVM.IsDebitClientEnable = false; //Debit Agent
                UcStrCounterAndAccountVM.IsStaffReqEnable = true; //Staff Requested
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                UcTravelPackageVM.IsEnable = true;

                //Booking Date Fields
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;

                //Ticket Details Fields
                IsEnableTotalQuantity = false;
                IsEnableExpAmount = false;
                IsPaymentMethod_DC = false;
                IsEnableShow = false;
                IsTicketPriceEnabled = false;
                //Additional Expenses
                //ucAdditionalExpensesLstVM.IsEnableAddAdditionalExpBtn = true;
                //ucAdditionalExpensesLstVM.IsEnableDeleteAdditionalExpBtn = true;
                //ucAdditionalExpensesLstVM.IsEnableEditAdditionalExpBtn = true;
                IsAdditionalEnable = true;
                IsProgramIDEnabled = false;
            }
            else if (pBookingStatus.ToLower().Equals("dl")) {//delete
                IsCounterViewEnable = false;
                IsBookingEnable = false;
                IsTicketCollectionEnable = false;
                IsTicketDetailEnable = false;
                IsTicketPriceEnabled = false;
                IsAdditionalEnable = false;
                IsProgramIDEnabled = false;
            }
        }
        #endregion

        #region VALIDATE OR COMPARE
        private void KeepOldBookingValues() {
            UcStrCounterAndAccountVM.SetOldObject();
            __oldBookingResult = (GetBookingResult)RollsMary.Share.Utils.CloneObject(BookingResult);
            __oldBookingResult.wTravePkgRid = !UcTravelPackageVM.IsUseTravelPackage ? -1 : UcTravelPackageVM.wTravePkgRid.TryParse<long>(-1);
            __oldBookingResult.wDebitDt = (DateTime)UcDebitDateVM.wDebitDate;
            __oldBookingResult.wExpDt = (DateTime)UcDebitDateVM.wExpenseDateTime;
            __oldBookingResult.wEventCodeRid = UcTravelPackageVM.wEventCodeRid;
        }

        private void KeepOldValues() {
            __oldBookingShowResult = (GetBookingShowByBookingRidResult)RollsMary.Share.Utils.CloneObject(BookingShowResult);
            __oldBookingShowResult.wCurrCode = BookingShowResult.wCurrCode;
            __oldBookingShowResult.wPaymentMethod = PaymentMethod;
            __oldBookingShowResult.wShowDt = UcDebitDateVM.wExpenseDateTime == null ? new DateTime() : UcDebitDateVM.wExpenseDateTime.Value;
            __oldBookingShowResult.wBookingStatus = BookingShowResult.wBookingStatus;
            __oldBookingShowResult.wUseBlackCard = BookingShowResult.wUseBlackCard;
            __oldBookingShowResult.wTotalQuantity = BookingShowResult.wTotalQuantity;
            __oldBookingShowResult.wShowDt = BookingShowResult.wShowDt;
            if (SelectedShow != null) { __oldBookingShowResult.wShowRid = Convert.ToInt64(SelectedShow.Key); }

        }

        private bool CompareTicketCollectionChanges() {
            if ((__oldTicketCollectionResult == null || __oldTicketCollectionResult == default(GetTicketCollectionByBookingRidResult)) && TicketCollectionResult == null)
                return false;
            else if ((__oldTicketCollectionResult != null && __oldTicketCollectionResult.wCollRemark != TicketCollectionResult.wCollRemark) || (__oldTicketCollectionResult == null && !string.IsNullOrWhiteSpace(TicketCollectionResult.wCollRemark)))
                return true;
            else if ((__oldTicketCollectionResult != null && __oldTicketCollectionResult.wIsCollected != TicketCollectionResult.wIsCollected) || (__oldTicketCollectionResult == null && !string.IsNullOrWhiteSpace(TicketCollectionResult.wIsCollected)))
                return true;
            else if ((__oldTicketCollectionResult != null && __oldTicketCollectionResult.wTicCollPoint != TicketCollectionResult.wTicCollPoint) || (__oldTicketCollectionResult == null && !string.IsNullOrWhiteSpace(TicketCollectionResult.wTicCollPoint)))
                return true;

            return false;
        }

        private bool CompareVoucherChanges() {
            // Voucher check
            if (VoucherLst != null && __oldVoucherLst != null && __oldVoucherLst.Count != VoucherLst.Count)
                return true;
            else {
            }
            return false;
        }

        private bool IsAutoCompleteTextBoxValid() {
            //要求同事
            if (UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.StaffReqName) && UcStrCounterAndAccountVM.StaffReqLst != null && UcStrCounterAndAccountVM.StaffReqLst.Count > 0) {
                    if (UcStrCounterAndAccountVM.StaffReqLst.Where(obj => obj.wCName + obj.Ename == UcStrCounterAndAccountVM.StaffReqName).ToList().Count == 0) {
                        UcStrCounterAndAccountVM.StaffReqName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wStaffRequestedNotExists);
                        return false;
                    }
                    else {
                        UcStrCounterAndAccountVM.SelectedStaffReq = UcStrCounterAndAccountVM.StaffReqLst.Select(lst => new Option { Key = lst.wCName, Title = lst.wCName + lst.Ename, KeyID = lst.RowID }).ToList().Where(obj => obj.Title == UcStrCounterAndAccountVM.StaffReqName).FirstOrDefault();
                    }
                }
                else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.StaffReqName) && (UcStrCounterAndAccountVM.StaffReqLst == null || UcStrCounterAndAccountVM.StaffReqLst.Count == 0)) {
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
                    }
                    else {
                        UcStrCounterAndAccountVM.SelectStaffFoll = UcStrCounterAndAccountVM.StaffFollLst.Select(lst => new Option { Key = lst.wCName, Title = lst.wCName + lst.Ename, KeyID = lst.RowID }).ToList().Where(obj => obj.Title == UcStrCounterAndAccountVM.StaffFollName).FirstOrDefault();
                    }
                }
                else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.StaffFollName) && (UcStrCounterAndAccountVM.StaffFollLst == null || UcStrCounterAndAccountVM.StaffFollLst.Count == 0)) {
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
                    }
                    else {
                        UcStrCounterAndAccountVM.SelectedDepartment = UcStrCounterAndAccountVM.DepartmentLst.Where(w => w.Title == UcStrCounterAndAccountVM.DepartmentName).FirstOrDefault();
                    }
                }
                else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.DepartmentName) && UcStrCounterAndAccountVM.DepartmentLst == null) {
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
                    }
                    else {
                        UcStrCounterAndAccountVM.FollowUpDeptCd = UcStrCounterAndAccountVM.DepartmentLst.Where(w => w.Title == UcStrCounterAndAccountVM.FollowUpDeptName).FirstOrDefault();
                    }
                }
                else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.FollowUpDeptName) && UcStrCounterAndAccountVM.DepartmentLst == null) {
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
                    }
                    else {
                        UcStrCounterAndAccountVM.SelectedDebitStrCounter = UcStrCounterAndAccountVM.ServiceCountLst.Where(dl => dl.Title == UcStrCounterAndAccountVM.DebitStrCounterName).FirstOrDefault();
                    }
                }
                else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.DebitStrCounterName) && (UcStrCounterAndAccountVM.ServiceCountLst == null || UcStrCounterAndAccountVM.ServiceCountLst.Count == 0)) {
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
                    }
                    else {
                        UcStrCounterAndAccountVM.SelectedRequestedStrCounter = UcStrCounterAndAccountVM.ServiceCountLst.Where(dl => dl.Title == UcStrCounterAndAccountVM.RequestedStrCounterName).FirstOrDefault();
                    }
                }
                else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.RequestedStrCounterName) && (UcStrCounterAndAccountVM.ServiceCountLst == null || UcStrCounterAndAccountVM.ServiceCountLst.Count == 0)) {
                    UcStrCounterAndAccountVM.RequestedStrCounterName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wStrCntRequestedForBookingNotExists);
                    return false;
                }
            }
            //供應商
            if (SelectedSupplier == null) {
                if (!string.IsNullOrWhiteSpace(SupplierName) && TravelAgencyLst != null && TravelAgencyLst.Count > 0) {
                    if (TravelAgencyLst.Where(obj => obj.Title == SupplierName).ToList().Count == 0) {
                        SupplierName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                        return false;
                    }
                    else {
                        SelectedSupplier = TravelAgencyLst.Where(dl => dl.Title == SupplierName).FirstOrDefault();
                    }
                }
                else if (!string.IsNullOrWhiteSpace(SupplierName) && (TravelAgencyLst == null || TravelAgencyLst.Count == 0)) {
                    SupplierName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                    return false;
                }
            }
            //表演
            if (SelectedShow == null) {
                if (!string.IsNullOrWhiteSpace(ShowTextName) && ShowLst != null && ShowLst.Count > 0) {
                    if (ShowLst.Where(obj => obj.Title == ShowTextName).ToList().Count == 0) {
                        ShowTextName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgShowError);
                        return false;
                    }
                    else {
                        SelectedShow = ShowLst.Where(dl => dl.Title == ShowTextName).FirstOrDefault();
                    }
                }
                else if (!string.IsNullOrWhiteSpace(ShowTextName) && (ShowLst == null || ShowLst.Count == 0)) {
                    ShowTextName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgShowError);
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
                    }
                    else {
                        SelectedCollPoint = TicketCollectionPointLst.Where(dl => dl.Title == CollPointName).FirstOrDefault();
                    }
                }
                else if (!string.IsNullOrWhiteSpace(CollPointName) && (TicketCollectionPointLst == null || TicketCollectionPointLst.Count == 0)) {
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

        private bool ValidateShowBooking() {
            if (!IsBookingValid()) {
                return false;
            }
            else if (!IsShowBookingValid()) {
                return false;
            }
            return true;
        }

        private bool IsBookingValid() {
            if (!IsAutoCompleteTextBoxValid()) return false;
            if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDebitStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wShowTicket, " " + Lang.wDebitServiceCounter)));
                return false;
            }
            else if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wReqStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wShowTicket, " " + Lang.wStrCntRequestedForBooking)));
                return false;
            }
            else if (UcStrCounterAndAccountVM.UcAgentVM.AgentData == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wShowTicket, " " + Lang.wAccountRequest)));
                return false;
            }
            else if (UcStrCounterAndAccountVM.UcAgentVM1.AgentData == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wShowTicket, " " + Lang.wDebitAccount)));
                return false;
            }
            if (BookingShowResult?.wBookingStatus == "C") {
                if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wCoordinator)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wShowTicket, " " + Lang.wCoordinator)));
                    return false;
                }
                else if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wUser)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wShowTicket, " " + Lang.wUser)));
                    return false;
                }
            }
            //确认消费时要check確認戶主/授權人
            if (BookingShowResult?.wBookingStatus == "C" && UcStrCounterAndAccountVM.UcAgentVM.AgentData?.wType == "AGENT" && string.IsNullOrEmpty(UcStrCounterAndAccountVM.cmbOwnerText)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wShowTicket, " " + Lang.wAccOwnerAuthorizer)));
                return false;
            }
            if (BookingShowResult?.wBookingStatus == "C" && (PaymentMethod == "GC" || PaymentMethod == "GC0") && UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wShowTicket, " " + Lang.wStaffReqForBooking)));
                return false;
            }
            if (!new[] { "P", "CL", "UQ", "RF" }.Contains(BookingShowResult.wBookingStatus)) {
                if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDepartmentRequested))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wShowTicket, " " + Lang.wDepReqForBooking)));
                    return false;
                }
                else if (UcDebitDateVM.wExpenseDateTime == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wShowTicket, " " + Lang.txtExpenseDateTime)));
                    return false;
                }
                else if (UcDebitDateVM.wDebitDate == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wShowTicket, " " + Lang.txtDebitDate)));
                    return false;
                }
                else if (string.IsNullOrWhiteSpace(PaymentMethod)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgPaymentMethodError));
                    return false;
                }

                //If clicked on ticket collection
                if (IsTicketCollection) {
                    if (string.IsNullOrWhiteSpace(TicketCollectionResult.wTicCollPoint)) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.ShowTicketBookingDetails, " " + Lang.wTicketCollectionPoint)));
                        return false;
                    }
                    if (string.IsNullOrWhiteSpace(TicketCollectionResult.wCollRemark)) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketCollection, " " + Lang.wRemarks)));
                        return false;
                    }
                    TicketCollectionResult.wIsCollected = "true";
                    TicketCollectionResult.wCollDate = DateTime.Now;
                }
                if (wHaveTicket == 'Y' && (BookingShowResult.wGetTicketTime == null || BookingShowResult.wGetTicketTime == DateTime.MinValue)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.ShowTicketBookingDetails, " " + Lang.wGetTicketTime)));
                    return false;
                }
                if (IsShowExtraName && string.IsNullOrWhiteSpace(wOtherName)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.ShowTicketBookingDetails, " " + Lang.wOtherName)));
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
            if (BookingShowResult.wBookingStatus != "P") {
                if ((!((!string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) ? Convert.ToInt64(UcTravelPackageVM.wTravePkgRid) : 0) > 0) && UcTravelPackageVM.IsUseTravelPackage)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wShowTicket, " " + Lang.wTravelPackage)));
                    return false;
                }
            }
            if (!UcDebitDateVM.ValidateCancelStatus(BookingShowResult.wBookingStatus, Lang.wShowTicket)) {
                return false;
            }

            return true;
        }

        private bool IsShowBookingValid() {
            if (!new[] { "P", "CL", "UQ", "RF" }.Contains(BookingShowResult.wBookingStatus)) {
                if (string.IsNullOrEmpty(BookingShowResult.wOrderNo) || BookingShowResult.wOrderNo.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.ShowTicketBookingDetails, " " + Lang.wOrderNo)));
                    return false;
                }
                else if (string.IsNullOrEmpty(BookingShowResult.wCurrCode) || BookingShowResult.wCurrCode.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.ShowTicketBookingDetails, " " + Lang.msgCurrencyError)));
                    return false;
                }
                else if (BookingShowResult.wShowRid <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.ShowTicketBookingDetails, " " + Lang.msgShowError)));
                    return false;
                }
                else if (!IsShowDtValid) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.ShowTicketBookingDetails, " " + Lang.txtShowDateTime)));
                    return false;
                }
                else if (BookingShowResult.wTotalQuantity <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.ShowTicketBookingDetails, " " + Lang.txtTotalQuantity)));
                    return false;
                }
                else if (BookingShowResult.wTotalAmt < 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.ShowTicketBookingDetails, " " + Lang.txtTotalAmt)));
                    return false;
                }
                else if (string.IsNullOrEmpty(BookingShowResult.wPaymentMethod) || BookingShowResult.wPaymentMethod.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgPaymentMethodError));
                    return false;
                }
                else if (PaymentMethod == "PR" && BookingResult.wProgramCentreRid <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.ShowTicketBookingDetails, " " + Lang.wProgramID)));
                    return false;
                }
            }

            if (this.PaymentMethod == "PR" && UcStrCounterAndAccountVM.UcAgentVM1.AgentData?.wAgentCode_Old != this.PRDebitAgentCode) {
                ShowMessage(DialogType.Caution, Lang.msgProgramPayDebitAgentError);
                return false;
            }

            return true;
        }
        #endregion

        #region PUBLIC CLASS
        public class ShowTicket : ViewModelBase {
            private bool __isCostAndPriceEnable;
            public bool IsPriceEnable {
                get { return __isCostAndPriceEnable; }
                set { Set(() => IsPriceEnable, ref __isCostAndPriceEnable, value); }
            }

            private bool __isCostEnable;
            public bool IsCostEnable {
                get { return __isCostEnable; }
                set { Set(() => IsCostEnable, ref __isCostEnable, value); }
            }

            private bool __isInProgress;
            public bool IsInProgress {
                get { return __isInProgress; }
                set { Set(() => IsInProgress, ref __isInProgress, value); }
            }

            private bool __isScalpedTicket;
            public bool IsScalpedTicket {
                get { return __isScalpedTicket; }
                set { Set(() => IsScalpedTicket, ref __isScalpedTicket, value); }
            }

            private int __wQuantity;
            public int wQuantity {
                get { return __wQuantity; }
                set { Set(() => wQuantity, ref __wQuantity, value); }
            }

            private long __rowID;
            public long wRowID {
                get { return __rowID; }
                set { Set(() => wRowID, ref __rowID, value); }
            }

            private long __wBookingShowId;
            public long wBookingShowId {
                get { return __wBookingShowId; }
                set { Set(() => wBookingShowId, ref __wBookingShowId, value); }
            }

            private decimal __wAmount;
            public decimal wAmount {
                get { return __wAmount; }
                set { Set(() => wAmount, ref __wAmount, value); }
            }

            private decimal __wScalpedAmount;
            public decimal wScalpedAmount {
                get { return __wScalpedAmount; }
                set { Set(() => wScalpedAmount, ref __wScalpedAmount, value); }
            }

            // 官方票價
            private decimal __wOfficialAmount;
            public decimal wOfficialAmount {
                get { return __wOfficialAmount; }
                set { Set(() => wOfficialAmount, ref __wOfficialAmount, value); }
            }

            private decimal __wCost;
            public decimal wCost {
                get { return __wCost; }
                set { Set(() => wCost, ref __wCost, value); }
            }

            private decimal __wScalpedCost;
            public decimal wScalpedCost {
                get { return __wScalpedCost; }
                set { Set(() => wScalpedCost, ref __wScalpedCost, value); }
            }

            private decimal __wOfficialCost;
            public decimal wOfficialCost {
                get { return __wOfficialCost; }
                set { Set(() => wOfficialCost, ref __wOfficialCost, value); }
            }

            private long __wShowRId;
            public long wShowRId {
                get { return __wShowRId; }
                set { Set(() => wShowRId, ref __wShowRId, value); }
            }

            private long __wShowTicketPriceId;
            public long wShowTicketPriceId {
                get { return __wShowTicketPriceId; }
                set { Set(() => wShowTicketPriceId, ref __wShowTicketPriceId, value); }
            }

            private string __wTicketType;
            public string wTicketType {
                get { return __wTicketType; }
                set { Set(() => wTicketType, ref __wTicketType, value); }
            }
        }
        #endregion
    }
}
