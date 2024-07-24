using CRM.Booking.BookingReceipt;
using CRM.Booking.BookingService;
using CRM.Booking.Helper;
using CRM.Booking.Model;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Booking.View.UserControls;
using CRM.Booking.ViewModel.UserControls;
using CRM.Share.Global.OptionLst;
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
    public class BookingVisaApplicationDtlViewModel : BookingBase {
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

            if (__ucBookingRelatedExpTranLstVM != null) {
                __ucBookingRelatedExpTranLstVM.Cleanup();
            }

            if (__ucCashTransferVM != null) {
                __ucCashTransferVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BookingVisaApplicationDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region PRIVATE VARIABLES
        private string __oldBookingStatus = "P"; // 订单Get到数据后，Save后的状态，Save时此值需要回传，除了LoadBookingVisaDataCallback，其他地方禁止设置此值 

        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __originalbookingStatus = string.Empty;

        private IBookingRepository __repository;

        private GetBookingResult __oldBookingResult;
        private GetBookingVisaByBookingRidResult __oldBookingVisaResult;
        private GetVisaCollectionResult __oldVisaCollectionResult;

        private List<SetPassengerTravelDocResult> __setPassengerTravelDocLst;
        private ReadOnlyCollection<GetProgramAgentLstResult> __programAgentLst;
        #endregion

        #region PROPERTIY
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

        private GetBookingVisaByBookingRidResult __bookingVisaResult;
        public GetBookingVisaByBookingRidResult BookingVisaResult {
            get { return __bookingVisaResult ?? (__bookingVisaResult = new GetBookingVisaByBookingRidResult()); }
            set { Set(() => BookingVisaResult, ref __bookingVisaResult, value); }
        }

        private GetVisaCollectionResult __visaCollectionResult;
        public GetVisaCollectionResult VisaCollectionResult {
            get { return __visaCollectionResult ?? (__visaCollectionResult = new GetVisaCollectionResult()); }
            set { Set(() => VisaCollectionResult, ref __visaCollectionResult, value); }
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

        private ObservableCollection<Option> __placeOfIssueLst;
        public ObservableCollection<Option> PlaceOfIssueLst {
            get { return __placeOfIssueLst; }
            set { Set(() => PlaceOfIssueLst, ref __placeOfIssueLst, value); }
        }

        private ObservableCollection<Option> __collectionPointLst;
        public ObservableCollection<Option> CollectionPointLst {
            get { return __collectionPointLst; }
            set { Set(() => CollectionPointLst, ref __collectionPointLst, value); }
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
                BookingVisaResult.wTravelAgencyRid = long.Parse((value?.Key).IsNull("0"));
            }
        }

        private Option __selectedCollPoint;
        public Option SelectedCollPoint {
            get { return __selectedCollPoint; }
            set {
                Set(() => SelectedCollPoint, ref __selectedCollPoint, value);
                VisaCollectionResult.wTicCollPoint = (value?.Key).IsNull(string.Empty);
                SelectedCollPointAddress = (value?.wDescr).IsNull(string.Empty);
            }
        }

        private Option __selectedPlaceOfIssue;
        public Option SelectedPlaceOfIssue {
            get { return __selectedPlaceOfIssue; }
            set {
                Set(() => SelectedPlaceOfIssue, ref __selectedPlaceOfIssue, value);
                this.PlaceOfIssue = (value?.Key).IsNull(string.Empty);
            }
        }

        private string __placeOfIssue;
        public string PlaceOfIssue {
            get { return __placeOfIssue; }
            set { Set(() => PlaceOfIssue, ref __placeOfIssue, value); }
        }

        private string __selectedCollPointAddress;
        public string SelectedCollPointAddress {
            get { return __selectedCollPointAddress; }
            set { Set(() => SelectedCollPointAddress, ref __selectedCollPointAddress, value); }
        }

        private string __supplierName;
        public string SupplierName {
            get { return __supplierName; }
            set { Set(() => SupplierName, ref __supplierName, value); }
        }

        private string __placeOfIssueName;
        public string PlaceOfIssueName {
            get { return __placeOfIssueName; }
            set { Set(() => PlaceOfIssueName, ref __placeOfIssueName, value); }
        }

        private string __collPointName;
        public string CollPointName {
            get { return __collPointName; }
            set { Set(() => CollPointName, ref __collPointName, value); }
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

        private bool __isCollectionEnable = true;
        public bool IsCollectionEnable {
            get { return __isCollectionEnable; }
            set { Set(() => IsCollectionEnable, ref __isCollectionEnable, value); }
        }

        private bool __isCollPointEnable = true;
        public bool IsCollPointEnable {
            get { return __isCollPointEnable; }
            set { Set(() => IsCollPointEnable, ref __isCollPointEnable, value); }
        }

        private bool __isEnable = true;
        public bool IsEnable {
            get { return __isEnable; }
            set { Set(() => IsEnable, ref __isEnable, value); }
        }

        //2024-07-23 Osborn add, OP#1330
        private bool __isEnableRemark = true;
        public bool IsEnableRemark {
            get { return __isEnableRemark; }
            set { Set(() => __isEnableRemark, ref __isEnableRemark, value); }
        }

        private bool __isPaymentMethod_DC = true;
        public bool IsPaymentMethod_DC {
            get { return __isPaymentMethod_DC; }
            set { Set(() => IsPaymentMethod_DC, ref __isPaymentMethod_DC, value); }
        }

        private bool __isTicketCollEnable = true;
        public bool IsTicketCollEnable {
            get { return __isTicketCollEnable; }
            set { Set(() => IsTicketCollEnable, ref __isTicketCollEnable, value); }
        }

        private bool __isCounterViewEnable = true;
        public bool IsCounterViewEnable {
            get { return __isCounterViewEnable; }
            set { Set(() => IsCounterViewEnable, ref __isCounterViewEnable, value); }
        }

        private bool __isVisaCollected;
        public bool IsVisaCollected {
            get { return __isVisaCollected; }
            set { Set(() => IsVisaCollected, ref __isVisaCollected, value); }
        }

        private bool __isProgramIDEnabled;
        public bool IsProgramIDEnabled {
            get { return __isProgramIDEnabled; }
            set { Set(() => IsProgramIDEnabled, ref __isProgramIDEnabled, value); }
        }

        private DateTime? __collectDate;
        public DateTime? CollectDate {
            get { return __collectDate; }
            set { Set(() => CollectDate, ref __collectDate, value); }
        }

        private decimal? __totalAmount = 0;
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

        private string __addionalExpInProgressMsg;
        public string AddionalExpInProgressMsg {
            get { return __addionalExpInProgressMsg; }
            set { Set(() => AddionalExpInProgressMsg, ref __addionalExpInProgressMsg, value); }
        }

        private string __handlerBy = string.Empty;
        public string HandlerBy {
            get { return __handlerBy; }
            set { Set(() => HandlerBy, ref __handlerBy, value); }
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
                }
                else if (PaymentMethod == "DA" || PaymentMethod == "DC") {
                    IsVisPaymentMethod_DC = Visibility.Visible;
                    IsVisPaymentMethod_GC = Visibility.Collapsed;
                }
                else {
                    IsVisPaymentMethod_GC = Visibility.Collapsed;
                    IsVisPaymentMethod_DC = Visibility.Collapsed;

                    if (!this.IsInitState)
                        BookingResult.wGiftReasonCd = string.Empty;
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

        private string __receiptNo;
        public string ReceiptNo {
            get { return __receiptNo; }
            set { Set(() => ReceiptNo, ref __receiptNo, value); }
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
        public BookingVisaApplicationDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE FUNCTIONS
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.VISAAPPLICATIONBOOKINGDTL;
            ModuleTitle = "VISAAPPLICATIONBOOKINGDTL";
            TitleName = Lang.typeVISAAPPLICATIONBOOKINGDTL_Core;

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

            __oldBookingResult = new GetBookingResult();
            __oldBookingVisaResult = new GetBookingVisaByBookingRidResult();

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

            if (ParamIn.bPageActionType?.ToString() == "VisaTravelPackage" && ParamIn.bActionType.Equals(ActionType.INSERT)) {
                SetDefaultValueForTravelPkg();

                BookingVisaResult.wApplyDt = DateTime.Now;

                var _travelPkg = (ParamIn.bData as ActionBookingTravelPkgRt);
                if (_travelPkg != null) {
                    UcTravelPackageVM.wTravePkgRid = _travelPkg.pBookingTravelPkgResult.RowID.ToString();
                    BookingResult.wTravePkgRid = _travelPkg.pBookingTravelPkgResult.RowID;
                    await UpdateBookingDetailByTravelPkg(_travelPkg);

                    PaymentMethod = "DA";
                    BookingVisaResult.wCurrCode = "HKD";
                }
            }
            else {
                UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
                UcStrCounterAndAccountVM.IsUpdate = false;
                UcStrCounterAndAccountVM.LoadData(false);
                UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

                if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                    UcStrCounterAndAccountVM.IsEnable = true;
                    UcStrCounterAndAccountVM.IsUser = true;

                    UcDebitDateVM.wExpenseDateTime = DateTime.Now;

                    PaymentMethod = "DA";
                    BookingVisaResult.wCurrCode = "HKD";
                    BookingVisaResult.wApplyDt = DateTime.Now;
                }
                else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    //如果該條record是昨天createb，按金 = 0 ,訂單 = 處理中，按金日期= 昨天的日期，但今天再開的時候，就要自動update至今天的日期
                    if (BookingResult.wDepositAmt == 0 && BookingVisaResult.wBookingStatus == "P") {
                        BookingResult.wDepositDebitDt = DateTime.Now.Date;
                    }

                    await UpdateBookingData();
                    UpdateBookingVisaData();

                    UcDebitDateVM.UcUpdatedbyVM.wUpdByCName = BookingVisaResult.wUpdByCName;
                    UcDebitDateVM.UcUpdatedbyVM.wUpdDt = BookingVisaResult.wUpdDt;
                    UcDebitDateVM.UcUpdatedbyVM.wCreateDate = BookingVisaResult.wCrtDt;
                    UcDebitDateVM.UcUpdatedbyVM.wCreatedByCName = BookingVisaResult.wCreatedByCName;
                    UcDebitDateVM.UcUpdatedbyVM.IsShow = true;
                    UcStrCounterAndAccountVM.IsEnable = false;
                    PaymentMethod = BookingVisaResult.wPaymentMethod;

                    GetDocumentByRefTableRt.pRefRID = BookingVisaResult.wBookingRid;
                    GetDocumentByRefTableRt.pRefTable = "eBooking";

                    TaskSheetLstRt.pRelatedRid = BookingResult.RowID;
                    TaskSheetLstRt.pRelatedType = "eBooking";
                }
                else if (ParamIn.bActionType.Equals(ActionType.COPY)) {
                    var actionBooking = ParamIn.bData as ActionBookingVisaRt;
                    var _bookingResult = new GetBookingResult();
                    var _bookingVisaResult = new GetBookingVisaByBookingRidResult();
                    RollsMary.Share.Utils.CopyClassProperties(actionBooking.pBookingResult, ref _bookingResult);
                    RollsMary.Share.Utils.CopyClassProperties(actionBooking.pBookingVisaResult, ref _bookingVisaResult);
                    BookingResult = _bookingResult;
                    BookingVisaResult = _bookingVisaResult;

                    await UpdateBookingData();
                    UpdateBookingVisaData();

                    UcStrCounterAndAccountVM.IsEnable = true;
                    UcDebitDateVM.IsEnable = true;
                    UcDebitDateVM.wDebitDate = DateTime.Now.Date;
                    UcDebitDateVM.wExpenseDateTime = DateTime.Now;
                    UcDebitDateVM.UcUpdatedbyVM.IsShow = false;

                    // Copy時不能有狀態，否則確認消費Button就會看得見（必須要保證保存一次之後才能確認）
                    BookingVisaResult.wBookingStatus = string.Empty;

                    ParamIn.bActionType = ActionType.INSERT;
                }
            }

            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete && new[] { "P", "A", "I" }.Contains(BookingVisaResult.wBookingStatus));

            if (ParamIn != null) {
                this.PageActionType = ParamIn.bActionType;
                UcStrCounterAndAccountVM.PageActionType = this.PageActionType;
            }

            if (PaymentMethod == "DC" && UcCashTransferVM.CashTransferLst_UserControlData?.Count > 0) {
                IsPaymentMethod_DC = false;
            }

            // 使用戶口Program Setting
            if (BookingVisaResult.wPaymentMethod == "PR") {
                await this.LoadProgramLst(BookingResult.wReqAgentCodeIn);
            }

            if (BookingResult.wProgramCentreRid > 0) {
                SelectedProgram = ProgramLst?.FirstOrDefault(item => item.Key == BookingResult.wProgramCentreRid.ToString());
            }

            if (!string.IsNullOrWhiteSpace(VisaCollectionResult.wTicCollPoint)) {
                SelectedCollPoint = this.CollectionPointLst?.FirstOrDefault(item => item.Key == VisaCollectionResult.wTicCollPoint);
            }

            if (BookingVisaResult.wTravelAgencyRid > 0) {
                SelectedSupplier = this.SupplierLst?.FirstOrDefault(item => item.Key == BookingVisaResult.wTravelAgencyRid.ToString());
            }

            //SMS
            __originalbookingStatus = BookingVisaResult.wBookingStatus;

            KeepOldBookingResult();

            base.Preload();

            UcStrCounterAndAccountVM.IsInitState = false;
            UcTravelPackageVM.IsInitState = false;
            this.IsDirty = false;
            this.IsBusy = false;
        }

        protected override void PreCheckUpdateActionBar() {
            if (BookingVisaResult != null) {
                /*------- Status Management Comman Code Started ----*/
                TypeOfBooking = BookingType.VISA;
                BookingStatus = BookingVisaResult.wBookingStatus;
                UpdateActionBarStausButtonHandler();
                /*------- Status Management Comman Code Ended ----*/

                LockUnLockFields(BookingVisaResult.wBookingStatus);

                IsCollected = VisaCollectionResult.wIsCollected == "true";

                if (BookingVisaResult.wBookingStatus?.ToUpper() == "RF")
                    UcDebitDateVM.IsEnableCancelDebitDate = false;
            }

            base.PreCheckUpdateActionBar();
        }

        public override bool Before_SaveCommand() {
            string _bookingStatus = BookingVisaResult.wBookingStatus ?? "P";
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
            else if (!BeforeSaveBookingVisaResult()) {
                return false;
            }

            ShowAddionalExpInProgressMsg(true);

            return base.Before_SaveCommand();
        }

        public override async void Run_SaveCommand() {
            if (!this.IsBusy) {
                this.SetBookingResult();
                this.SetBookingVisaResult();
                this.SetVisaCollectionResult();

                var hasError = await this.SaveBookingResult(base.UpdateUserRid.GetValueOrDefault(0));
                if (!hasError) {
                    this.PreCheckUpdateActionBar();
                    base.Run_SaveCommand();
                }
            }
        }

        public override void Run_CancelCommand() {
            BookingVisaResult.wBookingStatus = "CL";
            UcDebitDateVM.Status = BookingVisaResult.wBookingStatus;
            UcDebitDateVM.wCancelDate = DateTime.Now.Date;
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            UcDebitDateVM.IsCancelVisible = true;
            UcDebitDateVM.IsCancelDebitVisible = false;

            this.UpdatePassengerStatus(BookingVisaResult.wBookingStatus);

            Quantity = PassengerLst.Count(item => new[] { "P", "C", "RF" }.Contains(item.wPassengerBookingStatus));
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
                    wBookingRid = this.BookingResult.RowID,
                    wBookingType = "eBooking"
                };
                ModelBase _param = new ModelBase() { bData = _result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.VISAAPPLICATIONBOOKINGDTL };
                CreatePopup(typeof(UnqualifiedDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                if (_param.bRefNo == "UNQUILIFED" && _param.bRowID > 0) {
                    Set_CommandEnable(CommandLst.Ext1Command, false);
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                    Set_CommandEnable(CommandLst.Ext3Command, false);

                    BookingVisaResult.wUnqualifiedRid = _param.bRowID;
                    BookingVisaResult.wBookingStatus = "UQ";
                    UcDebitDateVM.Status = BookingVisaResult.wBookingStatus;
                    UcStrCounterAndAccountVM.wDepositAmt = 0;
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    UcDebitDateVM.IsOtherReasonVisible = false;
                    UcDebitDateVM.IsCancelVisible = false;

                    this.UpdatePassengerStatus(BookingVisaResult.wBookingStatus);

                    Quantity = PassengerLst.Count(item => new[] { "P", "C", "RF" }.Contains(item.wPassengerBookingStatus));

                    _result = _param.bData as GetUnqualifiedResult;
                    if (_result?.wUpdBy > 0) {
                        // Update this.BookingResult
                        this.SetBookingResult();
                        this.SetBookingVisaResult();
                        this.SetVisaCollectionResult();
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
            string _oldBookingStatus = BookingVisaResult.wBookingStatus;
            BookingVisaResult.wBookingStatus = "C";

            if (!BeforeSaveBookingResult() || !BeforeSaveBookingVisaResult()) {
                BookingVisaResult.wBookingStatus = _oldBookingStatus;
            }
            else {
                //取消按金金額
                UcStrCounterAndAccountVM.wDepositAmt = 0;
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                UcDebitDateVM.IsOtherReasonVisible = false;
                UcDebitDateVM.IsCancelVisible = false;

                this.UpdatePassengerStatus(BookingVisaResult.wBookingStatus);
                this.CalculateTotalAmount();

                Quantity = PassengerLst.Count(item => new[] { "P", "C", "RF" }.Contains(item.wPassengerBookingStatus));
            }
        }

        public override void Run_RefundCommand() {
            BookingVisaResult.wBookingStatus = "RF";
            UcDebitDateVM.Status = BookingVisaResult.wBookingStatus;
            UcDebitDateVM.IsDebitDateEnable = false;
            UcDebitDateVM.IsExpenseDateEnable = true;
            UcDebitDateVM.IsCancelVisible = true;
            UcDebitDateVM.IsCancelDebitVisible = true;
            UcDebitDateVM.IsCancelReasonEnable = true;
            UcDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
            UcDebitDateVM.wCancelDate = DateTime.Now.Date;
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;

            //case :先Click取票，未Save，再Click退款，此时应该把取票的相关信息（「已取票」、「取票日期」、「經手人」）都清空，如果已经取票并Save，不清空
            if (!IsCollected) {
                VisaCollectionResult.wTicCollPoint = null;
                VisaCollectionResult.wIsCollected = null;
                VisaCollectionResult.wCollDate = null;
                VisaCollectionResult.wCollRemark = null;
                VisaCollectionResult.wSeqNo = null;
                VisaCollectionResult.wCrtBy = 0;
                VisaCollectionResult.wUpdBy = 0;
                VisaCollectionResult.wUpdDt = RollsMary.Share.Utils.Now;

                SelectedCollPoint = null;
                IsVisaCollected = VisaCollectionResult.wIsCollected == "true";
                CollectDate = VisaCollectionResult.wCollDate;
                HandlerBy = "";
            }

            this.UpdatePassengerStatus(BookingVisaResult.wBookingStatus);

            Quantity = PassengerLst.Count(item => new[] { "P", "C", "RF" }.Contains(item.wPassengerBookingStatus));
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                if (__oldBookingVisaResult != null) {
                    if (__oldBookingVisaResult.wOrderNo != BookingVisaResult.wOrderNo ||
                       __oldBookingVisaResult.wApplyDt != BookingVisaResult.wApplyDt ||
                       __oldBookingVisaResult.wRemark != BookingVisaResult.wRemark ||
                       __oldBookingVisaResult.wUseBlackCard != BookingVisaResult.wUseBlackCard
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
            if (string.IsNullOrWhiteSpace(VisaCollectionResult.wTicCollPoint)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketCollection, " " + Lang.wTicketCollectionPoint)));
            }
            else {
                IsVisaCollected = true;
                IsCollPointEnable = true;
                CollectDate = DateTime.Now;
                VisaCollectionResult.wIsCollected = "true";
                VisaCollectionResult.wCollDate = DateTime.Now;

                //完成狀態下點擊了退款，沒有進行保存再點取票
                if (BookingVisaResult.wBookingStatus != "C") {
                    BookingVisaResult.wBookingStatus = "C";

                    this.UpdatePassengerStatus(BookingVisaResult.wBookingStatus);
                    this.CalculateTotalAmount();

                    Quantity = PassengerLst.Count(item => new[] { "P", "C", "RF" }.Contains(item.wPassengerBookingStatus));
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

                case "VISAAPPLICATIONBOOKINGDTL":
                    OnDeletePassenger(pParam.bData as GetPassengerByBookingRidResult);
                    break;
            }
        }

        #region Booking Receipt
        protected override long? BookingRefRid => this.BookingVisaResult.wBookingRid;

        protected override GetBookingReceiptRt GetBookingReceiptRt() {
            return new GetBookingReceiptRt {
                FunctionCd = this.FunctionCd,
                CustomerName = this.UcStrCounterAndAccountVM.wOwnerName,
                CustomerPhone = this.UcStrCounterAndAccountVM.wOwnerAuthTelephone,
                CreateUsrName = this.BookingVisaResult.wCreatedByCName,
                ReceitNo = this.BookingVisaResult.wRefNo,//發票單號為eBooking.wRefNo
                PayMethod = this.PaymentMethodLst.FirstOrDefault(item => item.Key == this.PaymentMethod)?.Title?.Replace($"{this.PaymentMethod} - ", ""),
                Bookings = this.PassengerLst?.Where(item => string.Compare(item.wPassengerBookingStatus, "DL", true) != 0).OrderBy(item => item.wRefNo).Select(item => new BookingRt {
                    BookingRid = this.BookingRefRid,
                    BookingRefNo = item.wRefNo,
                    BookingType = Lang.typeVISA_APPLICATION_Core,
                    UnitPrice = item.wAmount,
                    Quantity = 1,
                    DebitDate = this.UcDebitDateVM.wDebitDate,
                    Contents = new BookingVisaInfo[] {
                            new BookingVisaInfo {
                                BookerName = this.UcStrCounterAndAccountVM.wOwnerName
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
                    if (BookingVisaResult.wBookingStatus.IsNull("P") == "P" && !UcTravelPackageVM.IsInitState) {
                        if (UcTravelPackageVM.IsUseTravelPackage) {
                            PaymentMethod = "TP";
                            BookingVisaResult.wExpAmt = 0;
                        }
                        else if (PaymentMethod == "TP") {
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
                ObservableCollection<Option> _placeOfIssueLst = null;
                ObservableCollection<Option> _giftReasonLst = null;
                ObservableCollection<Option> _supplierLst = null;
                ObservableCollection<Option> _collectionPointList = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => this.LoadProgramAgentLst(),
                        () => _paymentMethodLst = Utils.GetLookupList("PAYMENT_TYPE"),
                        () => _placeOfIssueLst = Utils.GetLookupList("ID_ISSUE_PLACE"),
                        () => _giftReasonLst = Utils.GetLookupList("GIFT_REASON"),
                        () => _supplierLst = TravelAgencyList.GetVisaTravelAgencyLst(),
                        () => _collectionPointList = TicketCollectionPointList.GetVisaTicketCollectionPointLst());
                });

                PaymentMethodLst = new ObservableCollection<Option>(_paymentMethodLst.Foreach(item => item.IsEnabled = item.Key != "PR"));
                PlaceOfIssueLst = _placeOfIssueLst;
                GiftReasonLst = _giftReasonLst;
                SupplierLst = _supplierLst;
                CollectionPointLst = _collectionPointList;
            }
            catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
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
                    GetBookingVisaByBookingRidRp _visaRp = null;

                    await Task.Run(() => {
                        Parallel.Invoke(
                            () => _bookingRp = this.LoadBookingData(pBookingRid),
                            () => _visaRp = this.LoadBookingVisaData(pBookingRid));
                    });

                    if (!hasError)
                        hasError = this.LoadBookingDataCallback(_bookingRp);

                    if (!hasError)
                        hasError = this.LoadBookingVisaDataCallback(_visaRp);

                    // load eBooking、eBookingVisa失敗，不再load其他數據
                    if (!hasError)
                        await this.LoadBookingRelatedData(pBookingRid);
                }
                catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wVisaApplication, ParamIn.bActionType.ToString(), e.Message));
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

        private GetBookingVisaByBookingRidRp LoadBookingVisaData(long pBookingRid) {
            var _rt = new GetBookingVisaByBookingRidRt() {
                pBookingRid = pBookingRid,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetBookingVisaByBookingRid(_rt);
        }

        private bool LoadBookingVisaDataCallback(GetBookingVisaByBookingRidRp _rp) {
            bool hasError = true;
            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        BookingVisaResult = _rp.wLst.First();

                        this.__oldBookingStatus = BookingVisaResult.wBookingStatus; // 唯一设置此值的地方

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
            GetPassengerByBookingRidRp _passengerRp = null;
            GetPassengerTravelDocsRp _travelDocRp = null;
            GetAdditionalExpenseByBookingRidRp _addExpRp = null;
            GetVisaCollectionRp _ticketCollectionRp = null;

            await Task.Run(() => {
                Parallel.Invoke(
                    () => _passengerRp = LoadPassengerData(pBookingRid),
                    () => _travelDocRp = LoadPassengerTravelDocData(pBookingRid),
                    () => _addExpRp = LoadAdditionalExpenseData(pBookingRid),
                    () => _ticketCollectionRp = LoadTicketCollectionData(pBookingRid));
            });

            this.LoadPassengerDataCallback(_passengerRp);
            this.LoadPassengerTravelDocDataCallback(_travelDocRp);
            this.LoadAdditionalExpenseDataCallback(_addExpRp);
            this.LoadTicketCollectionDataCallback(_ticketCollectionRp);

            this.LoadBookingRelatedExpTran(pBookingRid);
            this.LoadCashTransfer(pBookingRid);
        }

        private GetPassengerByBookingRidRp LoadPassengerData(long pBookingRid) {
            var _rt = new GetPassengerByBookingRidRt() {
                pBookingRid = pBookingRid,
                pType = BookingType.VISA.ToString(),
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
            }
            else
                PassengerLst = new ObservableCollection<GetPassengerByBookingRidResult>();
        }

        private GetPassengerTravelDocsRp LoadPassengerTravelDocData(long pBookingRid) {
            var _rt = new GetPassengerTravelDocRt() {
                pBookingRid = pBookingRid,
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetPassengerTravelDocs(_rt);
        }

        private void LoadPassengerTravelDocDataCallback(GetPassengerTravelDocsRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                var _lst = _rp.wLst.Select(item => new SetPassengerTravelDocResult() {
                    RowID = item.RowID,
                    wPassengerDetailsRid = item.wPassengerDetailsRid,
                    wPersonTravelDocRid = item.wPersonTravelDocRid,
                    wSeqNo = PassengerLst.FirstOrDefault(x => x.RowID == item.wPassengerDetailsRid)?.wPassengerSeqNo ?? 0,
                    wUpdBy = item.wUpdBy,
                    wUpdDt = item.wUpdDt,
                });

                __setPassengerTravelDocLst = new List<SetPassengerTravelDocResult>(_lst);
            }
            else {
                __setPassengerTravelDocLst = new List<SetPassengerTravelDocResult>();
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

        private GetVisaCollectionRp LoadTicketCollectionData(long pBookingRid) {
            var _rt = new GetVisaCollectionRt() {
                pBookingRid = pBookingRid,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetVisaCollection(_rt);
        }

        private void LoadTicketCollectionDataCallback(GetVisaCollectionRp _rp) {
            if (_rp?.wLst?.Length > 0) {
                VisaCollectionResult = _rp.wLst.First();

                if (!string.IsNullOrWhiteSpace(VisaCollectionResult.wTicCollPoint)) {
                    SelectedCollPoint = this.CollectionPointLst?.FirstOrDefault(item => item.Key == VisaCollectionResult.wTicCollPoint);
                }

                VisaCollectionResult.wCollDate = VisaCollectionResult.wCollDateTime.TryParse<DateTime>(VisaCollectionResult.wCollDate.GetValueOrDefault());

                IsCollected = VisaCollectionResult.wIsCollected == "true";
                IsVisaCollected = VisaCollectionResult.wIsCollected == "true";
                CollectDate = VisaCollectionResult.wCollDate;
                HandlerBy = VisaCollectionResult.wCollStaff;
            }
            else {
                HandlerBy = string.Empty;
                VisaCollectionResult.wCollDate = null;
            }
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

                    var _rt = new ActionBookingVisaRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bNonceToken = __nonceGuid,
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pBookingResult = this.SetBookingResult(BookingVisaResult.wBookingStatus, pUpdBy);
                    _rt.pBookingVisaResult = this.SetBookingVisaResult(BookingVisaResult.wBookingStatus, pUpdBy);
                    _rt.pVisaCollectionResult = this.SetVisaCollectionResult(BookingVisaResult.wBookingRid, pUpdBy);
                    _rt.pPassengerLst = this.SetPassengerResult(BookingVisaResult.wBookingStatus, pUpdBy);
                    _rt.pPassengerTravelDocLst = this.SetPassengerTravelDocResult(pUpdBy);
                    _rt.pVoucherLst = null;
                    //获取扣數櫃台的貨幣
                    _rt.pBookingVisaResult.wCurrCode = this.GetDebitCounterCurrrCode(BookingResult.wDebitCounterRid);

                    _rt.pBookingResult.wExpDateTime = UcDebitDateVM.wExpenseDateTime?.ToString(ConstantString.STR_DATETIME);
                    _rt.pBookingVisaResult.wApplyDateTime = BookingVisaResult.wApplyDt.ToString(ConstantString.STR_DATETIME);
                    _rt.pVisaCollectionResult.wCollDateTime = VisaCollectionResult.wCollDate?.ToString(ConstantString.STR_DATETIME);

                    this.SetDefaultValue(_rt);

                    var _rp = await Task.Run(() => __repository.ActionBookingVisa(_rt, BookingVisaResult.wBookingRid, ParamIn.bActionType));
                    if (_rp.msg != "OK") {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Visa", ParamIn.bActionType.ToString(), _rp.msg));
                    }
                    else {
                        hasError = false;

                        var pBookingRid = _rp.wBookingRid;

                        if (pBookingRid > 0) {//For Insert case need to update the bookingid values, while updating it is not required
                            IsInitState = true;

                            await this.LoadData(pBookingRid);
                            await UpdateBookingData();
                            PaymentMethod = BookingVisaResult.wPaymentMethod;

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

                            this.KeepOldBookingResult();

                            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete && new[] { "P", "A", "I" }.Contains(BookingVisaResult.wBookingStatus));

                            ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);

                            if (ParamIn.bActionType == ActionType.INSERT) {
                                ParamIn.bActionType = ActionType.UPDATE;
                            }

                            this.IsInitState = false;
                            this.IsDirty = false;

                            // Send SMS
                            //----------------------------------------------------------
                            if (ParamIn.bActionType != ActionType.INSERT) {
                                if (__originalbookingStatus != BookingVisaResult.wBookingStatus &&
                                    (BookingVisaResult.wBookingStatus == "C" || BookingVisaResult.wBookingStatus == "RF")) {
                                    string _smsTemplateType = "";

                                    if (BookingVisaResult.wBookingStatus == "C")
                                        _smsTemplateType = SMSTemplateType.SMS_CRM_VISABOOKING;
                                    else if (BookingVisaResult.wBookingStatus == "RF")
                                        _smsTemplateType = SMSTemplateType.SMS_CRM_VISABOOKING_REFUND;

                                    try {
                                        CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                                            bPageActionType = _smsTemplateType,
                                            bRowID = (long)_rp.wBookingRid,
                                            bRefNo = "SMS_CRM_VISABOOKING",
                                            bGuid = __nonceGuid
                                        }, true);

                                        __originalbookingStatus = BookingVisaResult.wBookingStatus;
                                    }
                                    catch (Exception e) {
                                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), e.Message));
                                    }
                                }
                            }
                        }
                    }
                }
                catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Visa", ParamIn.bActionType.ToString(), e.Message));
                }
                finally {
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
                wDebitDate = BookingResult.wDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE),
                wExpDt = BookingResult.wExpDt,
                wExpDateTime = BookingResult.wExpDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME),
                wCancelDt = BookingResult.wCancelDt,
                wCancelDate = BookingResult.wCancelDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE),
                wCancelBy = pUpdBy,
                wCancelDebitDt = BookingResult.wCancelDebitDt,
                wCancelDebitDate = BookingResult.wCancelDebitDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE),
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
                wGiftReasonCd = BookingResult.wGiftReasonCd,
                wBookingStatus = pBookingStatus,
                wCoordinator = UcStrCounterAndAccountVM.wCoordinator,
                wIsUser = UcStrCounterAndAccountVM.IsUser ? 'Y' : 'N',
                wUser = UcStrCounterAndAccountVM.wUser,
                wProgramCentreRid = BookingResult.wProgramCentreRid
            };

            _bookingResult.wDepositDebitDate = _bookingResult.wDepositDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);

            return _bookingResult;
        }

        private GetBookingVisaResult SetBookingVisaResult(string pBookingStatus, long pUpdBy) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            return new GetBookingVisaResult {
                RowId = BookingVisaResult.RowId,
                wBookingRid = BookingVisaResult.wBookingRid,
                wAdditionalExp = BookingVisaResult.wAdditionalExp,
                wApplyDt = BookingVisaResult.wApplyDt,
                wApplyDateTime = BookingVisaResult.wApplyDateTime,
                wCost = BookingVisaResult.wCost,
                wCurrCode = BookingVisaResult.wCurrCode,
                wExpAmt = BookingVisaResult.wExpAmt,
                wOrderNo = BookingVisaResult.wOrderNo,
                wPaymentMethod = BookingVisaResult.wPaymentMethod,
                wPlaceOfIssue = BookingVisaResult.wPlaceOfIssue,
                wQuantity = BookingVisaResult.wQuantity,
                wReceiptNo = BookingVisaResult.wReceiptNo,
                wRemark = BookingVisaResult.wRemark,
                wTotalAmt = BookingVisaResult.wTotalAmt,
                wTravelAgencyRid = BookingVisaResult.wTravelAgencyRid,
                wUseBlackCard = BookingVisaResult.wUseBlackCard == 'Y' ? 'Y' : 'N',
                wUnqualifiedRid = BookingVisaResult.wUnqualifiedRid,
                wStatus = 'A',
                wBookingStatus = pBookingStatus,
                wOldBookingStatus = this.__oldBookingStatus, // 返回此值用来判断订单是否被其他用户做了状态转换操作（确认消费等）
                wCrtBy = BookingVisaResult.RowId > 0 ? BookingVisaResult.wCrtBy : pUpdBy,
                wCrtDt = BookingVisaResult.RowId > 0 ? BookingVisaResult.wCrtDt : RollsMary.Share.Utils.Now,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now
            };
        }

        private SetVisaCollectionResult SetVisaCollectionResult(long pBookingRid, long pUpdBy) {
            return new SetVisaCollectionResult {
                RowID = VisaCollectionResult.RowID,
                wBookingRid = pBookingRid,
                wCollDate = VisaCollectionResult.wCollDate,
                wCollDateTime = VisaCollectionResult.wCollDateTime,
                wCollRemark = VisaCollectionResult.wCollRemark,
                wCollStaff = VisaCollectionResult.wCollStaff,
                wIsCollected = VisaCollectionResult.wIsCollected,
                wTicCollPoint = VisaCollectionResult.wTicCollPoint,
                wSeqNo = VisaCollectionResult.wSeqNo,
                wCrtBy = VisaCollectionResult.RowID > 0 ? VisaCollectionResult.wCrtBy : pUpdBy,
                wCrtDt = VisaCollectionResult.RowID > 0 ? VisaCollectionResult.wCrtDt : RollsMary.Share.Utils.Now,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now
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
                wType = BookingType.VISA.ToString(),
                wApplicationType = item.wApplicationType,
                wApplicationStatus = item.wApplicationStatus,
                wAmount = item.wAmount,
                wCost = item.wCost,
                wPassengerSeqNo = item.wPassengerSeqNo,
                wCancelBy = item.wCancelBy,
                wCancelDebitDt = item.wCancelDebitDt,
                wCancelDt = item.wCancelDt,
                wCancelReasonCd = item.wCancelReasonCd.IsNull(string.Empty),
                wOtherReason = item.wOtherReason.IsNull(string.Empty),
                wRouteRid = -1,
                wIsWaiting = 'N',
                wPassengerBookingStatus = item.wPassengerBookingStatus,
            }));

            //设置小单取消/退款原因
            foreach (var item in _passengerLst) {
                var passenger = this.PassengerLst.FirstOrDefault(x => x.RowID == item.RowID);
                if (passenger != null && (passenger.wPassengerBookingStatus == "CL" || passenger.wPassengerBookingStatus == "RF")) {
                    //如果小单没有取消/退款原因，使用大单取消/退款原因
                    if (string.IsNullOrWhiteSpace(passenger.wCancelReasonCd) || passenger.wCancelDt == null) {
                        item.wCancelDt = this.UcDebitDateVM.wCancelDate;
                        item.wCancelDebitDt = this.UcDebitDateVM.wCancelDebitDate;
                        item.wCancelReasonCd = this.UcDebitDateVM.wCancelReason ?? string.Empty;
                        item.wOtherReason = this.UcDebitDateVM.wOtherReason ?? string.Empty;
                    }
                    else {
                        //取消/退款日期
                        item.wCancelDt = passenger.wCancelDt;
                        //取消/退款日期
                        item.wCancelDebitDt = passenger.wCancelDebitDt;
                        //取消/退款原因类型
                        //原因不能为null，当null时，使用string.Empty
                        item.wCancelReasonCd = passenger.wCancelReasonCd;
                        //取消/退款其他原因
                        //原因不能为null，当null时，使用string.Empty
                        item.wOtherReason = passenger.wOtherReason;
                    }
                }
            }

            // 如果大单状态是 完成  小单的状态 也要变为 完成
            // 如果大单状态是 取消、退款、不達標  小单的状态 也要变为 取消
            //根据大单改变小单的状态，否则会出现大、小单状态不一致的情况
            //e.g. 新建一张单，保存完成后（此时没有客户）， 完成 --> 不保存 --> 添加客户 --> 保存（大单完成，小单处理中）
            var _passengerBookingStatus = new[] { "CL", "UQ" }.Contains(pBookingStatus) ? "CL" : pBookingStatus;
            _passengerLst.Where(item => item.wStatus == "A").Foreach(item => item.wPassengerBookingStatus = _passengerBookingStatus);

            return _passengerLst.ToArray();
        }

        private SetPassengerTravelDocResult[] SetPassengerTravelDocResult(long pUpdBy) {
            return this.__setPassengerTravelDocLst?.Foreach(item => {
                item.wUpdBy = pUpdBy.ToString();
                item.wUpdDt = RollsMary.Share.Utils.Now;
            }).ToArray();
        }

        private void SetDefaultValue(ActionBookingVisaRt rt) {
            string _bookingStatus = rt.pBookingVisaResult.wBookingStatus.IsNull("P");
            if (_bookingStatus == "P" || _bookingStatus == "UQ" || _bookingStatus == "RF" || _bookingStatus == "CL") {
                rt.pBookingResult.wReqDepartment = rt.pBookingResult.wReqDepartment.IsNull("0");
                rt.pBookingVisaResult.wPaymentMethod = rt.pBookingVisaResult.wPaymentMethod.IsNull("DA");
                rt.pBookingVisaResult.wOrderNo = rt.pBookingVisaResult.wOrderNo.IsNull("0");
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

                var result = __oldBookingVisaResult;

                var _rt = new ActionBookingVisaRt {
                    bActionType = 'D',
                    bNonceToken = __nonceGuid,
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };
                _rt.pBookingResult = SetBookingResult(result, _wUpdBy);
                _rt.pBookingVisaResult = SetBookingVisaResult(result, _wUpdBy);
                _rt.pVoucherLst = null; // 傳空值，刪除所有使用的消費券

                var _rp = await Task.Run(() => __repository.ActionBookingVisa(_rt, result.wBookingRid, ActionType.DELETE));
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Visa Delete", _rp.msg));
                }
                else {
                    hasError = false;
                }
            }
            catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Visa Delete", e.Message));
            }
            finally {
                this.IsBusy = false;
            }

            return hasError;
        }

        private SetBookingResult SetBookingResult(GetBookingVisaByBookingRidResult result, long pUpdBy) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRid,
                wCancelBy = pUpdBy,
                wUpdBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetBookingVisaResult SetBookingVisaResult(GetBookingVisaByBookingRidResult result, long pUpdBy) {
            return result == null ? null : new GetBookingVisaResult {
                RowId = result.RowId,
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
            if (BookingVisaResult.RowId < 1) {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingLeadingFirst);
                return;
            }
            Before_CloseCommand();
            base.Run_CloseCommand();

            var actionBooking = new ActionBookingVisaRt() { bIp = LoginInfo.wCurrentIp };
            actionBooking.pBookingResult = new SetBookingResult {
                wRefNo = "",
                wBookingType = "Visa",
                wDebitCounterRid = UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>(),
                wReqCounterRid = UcStrCounterAndAccountVM.wReqStrCounter.TryParse<long>(),
                wAgentCode = UcStrCounterAndAccountVM.UcAgentVM.wAgentCode,
                wReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested,
                wDebitAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount,
                wApprovalAgentCodeIn = UcStrCounterAndAccountVM.wOwnerCode,
                wReqCustomerRid = UcStrCounterAndAccountVM.wClientRequested.TryParse<long>(),
                wDebitCustomerRid = UcStrCounterAndAccountVM.wDebitClientAccount.TryParse<long>(),
                wReqDepartment = UcStrCounterAndAccountVM.wDepartmentRequested,
                wReqUserRid = UcStrCounterAndAccountVM.wStaffRequested.TryParse<long>(),
                wAsstBooker = UcStrCounterAndAccountVM.ComboText.IsNull(string.Empty),
                wAssBookerTel = UcStrCounterAndAccountVM.wAssistantBookerPhn.IsNull(string.Empty),
                wUseTravelPkg = UcTravelPackageVM.IsUseTravelPackage ? 'Y' : 'N',
                wTravePkgRid = !UcTravelPackageVM.IsUseTravelPackage ? 0 : UcTravelPackageVM.wTravePkgRid.TryParse<long>(),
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

            actionBooking.pBookingVisaResult = new GetBookingVisaResult {
                wPaymentMethod = PaymentMethod,
                wReceiptNo = ReceiptNo,
                wOrderNo = BookingVisaResult.wOrderNo,
                wTravelAgencyRid = BookingVisaResult.wTravelAgencyRid.Equals(0) ? -1 : BookingVisaResult.wTravelAgencyRid,
                wApplyDt = BookingVisaResult.wApplyDt,
                wPlaceOfIssue = PlaceOfIssue,
                wRemark = BookingVisaResult.wRemark.IsNull(string.Empty),
                wAdditionalExp = 0,
                wUseBlackCard = BookingVisaResult.wUseBlackCard,
                wBookingRid = -1,
                wBookingStatus = "P"
            };

            ModelBase _param = new ModelBase() { bData = actionBooking, bActionType = ActionType.COPY, bFunctionCd = FunctionCd, bRowID = ParamIn.bRowID };
            CreatePopup(typeof(BookingVisaApplicationDtlView), string.Empty, _param, true, _param.bActionType);
        }
        #endregion

        #region CashTransfer
        private async void AddCashTransfer() {
            if (__oldBookingVisaResult.wPaymentMethod == PaymentMethod &&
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
            }
            else {
                ShowMessage(DialogType.Information, Lang.global_SaveBookingDetailsFirst);
            }
        }

        private async void EditCashTransfer(object pRecord) {
            var _result = pRecord as GetCashTransferLst_UserControlResult;
            ModelBase _param = new ModelBase() { bRowID = _result.RowID, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            CreatePopup(typeof(CashTransferDtlView), string.Empty, _param, true, ActionType.UPDATE);

            UcCashTransferVM.BookingRid = BookingVisaResult.wBookingRid;
            await UcCashTransferVM.LoadData();
        }

        private async void OpenRelatedCashTransfer() {
            if (BookingResult.RowID > 0) {
                var _result = new GetCashTransferByBookingResult() { wOutAgentCodeIn = BookingResult.wDebitAgentCodeIn, wCrtDt = BookingResult.wDebitDt };
                ModelBase _param = new ModelBase() { bData = _result, bFunctionCd = FunctionCd, bRowID = BookingResult.RowID, bRefNo = "" };
                CreatePopup(typeof(UcRelatedCashTransferView), string.Empty, _param, true);

                if (!string.IsNullOrWhiteSpace(_param.bRefNo) && ReceiptNo != _param.bRefNo)
                    ReceiptNo = _param.bRefNo;

                UcCashTransferVM.BookingRid = BookingResult.RowID;
                await UcCashTransferVM.LoadData();
            }
            else {
                ShowMessage(DialogType.Information, Lang.msg_saveHeliBookingFirst);
            }
        }
        #endregion

        #region AdditonalExpense
        private async void AddAdditonalExpense() {
            if (BookingResult.RowID <= 0) {
                ShowMessage(DialogType.Information, Lang.global_SaveBookingDetailsFirst);
            }
            else {
                ModelBase _param = new ModelBase() { bData = Utils.SetAdditionalExpensesServiceCounter(UcStrCounterAndAccountVM, UcDebitDateVM, UcTravelPackageVM.wEventCodeRid), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "AdditionalExpenseDetails";
                _param.bRowID = BookingResult.RowID;
                _param.bMsg = "Visa";
                CreatePopup(typeof(AdditionalExpensesInfoDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                this.LoadAdditionalExpenseDataCallback(await Task.Run(() => LoadAdditionalExpenseData(BookingVisaResult.wBookingRid)));
            }
        }

        private async void EditAdditonalExpense(object pRecord) {
            var _result = pRecord as AdditionalExpensesDetails;

            ModelBase _param = new ModelBase() { bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bPageActionType = "AdditionalExpenseDetails";
            _param.bRowID = _result.wBookingRefRid;
            _param.bMsg = "Visa";
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), string.Empty, _param, true, ActionType.UPDATE, true, false);

            this.LoadAdditionalExpenseDataCallback(await Task.Run(() => LoadAdditionalExpenseData(BookingVisaResult.wBookingRid)));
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
            }
            else {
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
                }
                else {
                    this.LoadAdditionalExpenseDataCallback(await Task.Run(() => LoadAdditionalExpenseData(BookingVisaResult.wBookingRid)));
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
                BookingVisaResult.wAdditionalExp = _lst.Sum(x => x.wTotalAmt);
            }
            else {
                BookingVisaResult.wAdditionalExp = 0;
            }
        }

        // 未完成其他消费数量
        private void ShowAddionalExpInProgressMsg(bool pDisplayMsg = false) {
            var _unCompletedCount = UcAdditionalExpensesLstVM?.AdditionalExpensesList?.Count(x => x.wBookingStatus == "P");
            if (_unCompletedCount > 0) {
                if (pDisplayMsg && BookingVisaResult.wBookingStatus == "C")
                    ShowMessage(DialogType.Information, string.Format(Lang.Msg_AdditionalExpensesInInProgress, _unCompletedCount));
                else
                    AddionalExpInProgressMsg = string.Format(Lang.Msg_AdditionalExpensesInInProgress, _unCompletedCount);
            }
            else
                AddionalExpInProgressMsg = string.Empty;
        }
        #endregion

        #region Passenger
        private void AddPassenger() {
            if (BookingResult.RowID > 0 && BookingVisaResult.wBookingRid > 0) {
                UcPassengerInfoModel _passenger = SetPassengerDetails(null);
                _passenger.wPassengerSeqNo = (PassengerLst.Max(x => x.wPassengerSeqNo) ?? 0) + 1;
                _passenger.ReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested.TryParse<long>();

                ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bData = _passenger;
                _param.bMsg = BookingType.VISA.ToString();
                _param.bPageActionType = ViewModelCode.UCPASSENGERINFO;
                CreatePopup(typeof(UcPassengerInfoView), string.Empty, _param, true, ActionType.INSERT);

                if (_param.bPageActionType.Equals(ViewModelCode.UCPASSENGERINFO) && _param.bData != null) {
                    SetPassengerLst(_param);
                }
            }
            else {
                ShowMessage(DialogType.Information, Lang.Msg_SaveBookingValidationMessage);
            }
        }

        private void EditPassenger(GetPassengerByBookingRidResult result) {
            ModelBase _param = new ModelBase() { bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bRowID = result.wPersonRid;
            _param.bData = SetPassengerDetails(result);
            _param.bMsg = BookingType.VISA.ToString();
            _param.bPageActionType = ViewModelCode.UCPASSENGERINFO;
            CreatePopup(typeof(UcPassengerInfoView), string.Empty, _param, true, ActionType.UPDATE);

            if (_param.bPageActionType.Equals(ViewModelCode.UCPASSENGERINFO) && _param.bData != null) {
                SetPassengerLst(_param);
            }
        }

        private UcPassengerInfoModel SetPassengerDetails(GetPassengerByBookingRidResult result) {
            var _passenger = new UcPassengerInfoModel();

            _passenger.ReqAgentCode = UcStrCounterAndAccountVM.wAccountRequested;

            if (result != null) {
                //Opend Passenger Info Page from booking page to update data
                _passenger.GetPassengerDetailsResult = (GetPassengerByBookingRidResult)RollsMary.Share.Utils.CloneObject(result);
                _passenger.ReqAgentCodeIn = result.wRequesterAcc;
                _passenger.PassengerBookingStatus = result.wPassengerBookingStatus;
                _passenger.BookingRefNo = Utils.GetPassengerRefNo(BookingResult.wRefNo, result.wPassengerSeqNo);
                _passenger.wPassengerSeqNo = result.wPassengerSeqNo.GetValueOrDefault(0);

                var _setPassengerTravelDocLst = new List<SetPassengerTravelDocResult>();
                if (this.__setPassengerTravelDocLst?.Count > 0)
                    _setPassengerTravelDocLst.AddRange(this.__setPassengerTravelDocLst.Where(x => x.wPassengerDetailsRid == result.RowID || x.wPassengerDetailsRid == result.wPassengerSeqNo));

                _passenger.SetPassengerTravelDocResult = _setPassengerTravelDocLst;
            }
            else {
                _passenger.GetPassengerDetailsResult = new GetPassengerByBookingRidResult() {
                    RowID = 0,
                    wStatus = "A",
                    wPassengerBookingStatus = string.Empty,
                    wCrtDt = RollsMary.Share.Utils.Now
                };

                _passenger.ReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested.TryParse<long>();
                _passenger.GetPassengerDetailsResult.wPassengerSeqNo = (PassengerLst.Max(x => x.wPassengerSeqNo) ?? 0) + 1;
                _passenger.BookingRefNo = Utils.GetPassengerRefNo(BookingResult.wRefNo, _passenger.GetPassengerDetailsResult.wPassengerSeqNo);
            }

            _passenger.BookingType = BookingType.VISA;
            _passenger.wDebitDt = UcDebitDateVM.wDebitDate;
            _passenger.wExpDt = UcDebitDateVM.wExpenseDateTime;
            _passenger.BookingRid = BookingVisaResult.wBookingRid;
            _passenger.BookingStatus = BookingVisaResult.wBookingStatus;

            return _passenger;
        }

        private void SetPassengerLst(ModelBase pRtn) {
            var _passenger = pRtn.bData as UcPassengerInfoModel;

            if (_passenger != null) {
                // 刪除舊的緩存記錄
                if (_passenger.GetPassengerDetailsResult.RowID > 0) {
                    PassengerLst.Remove(PassengerLst.FirstOrDefault(x => x.RowID == _passenger.GetPassengerDetailsResult.RowID));
                }
                else if (PassengerLst.Count > 0) {
                    PassengerLst.Remove(PassengerLst.FirstOrDefault(x => x.wPassengerSeqNo == _passenger.GetPassengerDetailsResult.wPassengerSeqNo));
                }

                _passenger.GetPassengerDetailsResult.wBookingRid = BookingVisaResult.wBookingRid;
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

                this.UpdatePassengerStatus(BookingVisaResult.wBookingStatus);
                Quantity = PassengerLst.Count(item => new[] { "P", "C", "RF" }.Contains(item.wPassengerBookingStatus));
                CalculateTotalAmount();
                RefundBookingByPassengerBookingStatus();
            }
        }

        private void DeletePassenger(GetPassengerByBookingRidResult result) {
            Check_ActionCodeProcess("DELPASSENGER", new ModelBase() { bData = result }, "VISAAPPLICATIONBOOKINGDTL");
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

            Quantity = PassengerLst.Count(item => new[] { "P", "C", "RF" }.Contains(item.wPassengerBookingStatus));
            RefundBookingByPassengerBookingStatus();
            CalculateTotalAmount();
        }

        private void UpdatePassengerStatus(string pBookingStatus) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            var passengerBookingStatus = new[] { "CL", "UQ" }.Contains(pBookingStatus) ? "CL" : pBookingStatus;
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
                //case "ST-CASH": //Sun Travel-Cash
                //case "ST-AP": //Sun Travel-Alipay
                //case "ST-BT": //Sun Travel-Bank Transfer
                //case "ST-CC": //Sun Travel-Credit Card
                //case "ST-WC": // Sun Travel-WeChat
                case "PR":
                    BookingVisaResult.wExpAmt = TotalAmount.GetValueOrDefault(0);
                    break;
                case "GC": //Gifts from company
                    BookingVisaResult.wExpAmt = TotalAmount.GetValueOrDefault(0);
                    break;
                default:
                    BookingVisaResult.wExpAmt = 0;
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

        private void CalculateTotalAmount() {
            TotalAmount = PassengerLst.Where(x => x.wStatus == "A" && new[] { "P", "C", "RF" }.Contains(x.wPassengerBookingStatus)).Sum(x => x.wAmount.GetValueOrDefault(0));
            BookingVisaResult.wCost = PassengerLst.Where(x => x.wStatus == "A" && new[] { "P", "C", "RF" }.Contains(x.wPassengerBookingStatus)).Sum(x => x.wCost);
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
            UcDebitDateVM.Status = BookingVisaResult.wBookingStatus;
            UcDebitDateVM.wCancelDate = BookingResult.wCancelDt;
            UcDebitDateVM.wCancelDebitDate = BookingResult.wCancelDebitDt;
            UcDebitDateVM.wCancelReason = BookingResult.wCancelReasonCd;
            UcDebitDateVM.wOtherReason = BookingResult.wOtherReason;

            //Assign Travel Package Id
            UcTravelPackageVM.IsUseTravelPackage = BookingResult.wUseTravelPkg == 'Y';
            UcTravelPackageVM.wTravePkgRid = BookingResult.wTravePkgRid.ToString();
            UcTravelPackageVM.wEventCodeRid = BookingResult.wEventCodeRid;
            if (UcTravelPackageVM.EventCodeLst?.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0) {
                UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.FirstOrDefault(x => x.Key == UcTravelPackageVM.wEventCodeRid.ToString());
            }
        }

        private void UpdateBookingVisaData() {
            BookingVisaResult.wApplyDt = BookingVisaResult.wApplyDateTime.TryParse<DateTime>(BookingVisaResult.wApplyDt);

            PlaceOfIssue = BookingVisaResult.wPlaceOfIssue;
            PaymentMethod = BookingVisaResult.wPaymentMethod;
            TotalAmount = BookingVisaResult.wTotalAmt;
            Quantity = BookingVisaResult.wQuantity;
            ReceiptNo = BookingVisaResult.wReceiptNo;

            if (BookingVisaResult.wTravelAgencyRid > 0) {
                SelectedSupplier = this.SupplierLst?.FirstOrDefault(item => item.Key == BookingVisaResult.wTravelAgencyRid.ToString());
            }


            if (!string.IsNullOrWhiteSpace(BookingVisaResult.wPlaceOfIssue) && PlaceOfIssueLst?.Count > 0)
                SelectedPlaceOfIssue = PlaceOfIssueLst.FirstOrDefault(x => x.Key == BookingVisaResult.wPlaceOfIssue);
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
            UcStrCounterAndAccountVM.IsUpdate = false;
            UcStrCounterAndAccountVM.IsEnable = true;
            UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
            UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
            UcStrCounterAndAccountVM.IsClientReqEnable = true;
            UcStrCounterAndAccountVM.IsDebitClientEnable = true;

            UcDebitDateVM.IsEnable = true;
            UcDebitDateVM.UcUpdatedbyVM.IsShow = false;
            UcDebitDateVM.wExpenseDateTime = DateTime.Now;

            PaymentMethod = "DA";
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

            if (string.IsNullOrWhiteSpace(pBookingStatus)) {
                //Copy时 狀態無設置
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = this.PaymentMethod != "PR";
                IsPaymentMethod_DC = true;
                IsProgramIDEnabled = true;
                return;
            }

            //Booking Related Expenses Transaction
            UcBookingRelatedExpTranVM.IsVisible = true;

            if (!string.IsNullOrEmpty(pBookingStatus)) {
                UcStrCounterAndAccountVM.IsEnable = true;
                switch (pBookingStatus.ToUpper()) {
                    case "IN PROGRESS":
                    case "P":
                        //Service Counter and Account Fields
                        UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = true; //Debit Service Counter
                        UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true; //Service Counter Requested
                        UcStrCounterAndAccountVM.IsAccReqEnable = true; //Account Requested
                        UcStrCounterAndAccountVM.IsClientReqEnable = true; //Requested Agent
                        UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = this.PaymentMethod != "PR"; //Debit Account
                        UcStrCounterAndAccountVM.IsDebitClientEnable = true; //Debit Agent
                        UcStrCounterAndAccountVM.IsAsstBookerEnable = true; //Assistant Booker
                        UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true; //Assistant Booker Phone
                        UcStrCounterAndAccountVM.IsDeptReqEnable = true; //Department Requested
                        UcStrCounterAndAccountVM.IsStaffReqEnable = true; //Staff Requested
                        UcStrCounterAndAccountVM.IsOwnerEnable = true;
                        UcStrCounterAndAccountVM.IsEnableDepositAmt = true;

                        //Booking Date Fields
                        UcDebitDateVM.IsExpenseDateEnable = true;
                        UcDebitDateVM.IsDebitDateEnable = true;
                        UcTravelPackageVM.IsEnable = true;

                        IsEnable = true;
                        IsTicketCollEnable = false;

                        //Ticket collection:
                        IsCollected = false;
                        IsAdditionalEnable = true;
                        IsPaymentMethod_DC = true;
                        IsProgramIDEnabled = true;
                        break;

                    case "COMPLETED":
                    case "C":
                        //Service Counter and Account Fields
                        UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false; //Debit Service Counter
                        UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true; //Service Counter Requested
                        UcStrCounterAndAccountVM.IsAccReqEnable = false; //Account Requested
                        UcStrCounterAndAccountVM.IsClientReqEnable = false; //Requested Agent
                        UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false; //Debit Account
                        UcStrCounterAndAccountVM.IsDebitClientEnable = false; //Debit Agent
                        UcStrCounterAndAccountVM.IsAsstBookerEnable = true; //Assistant Booker
                        UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true; //Assistant Booker Phone
                        UcStrCounterAndAccountVM.IsDeptReqEnable = true; //Department Requested
                        UcStrCounterAndAccountVM.IsStaffReqEnable = true; //Staff Requested
                        UcStrCounterAndAccountVM.IsOwnerEnable = true;
                        UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                        UcTravelPackageVM.IsEnable = true;

                        //Booking Date Fields
                        UcDebitDateVM.IsExpenseDateEnable = false;
                        UcDebitDateVM.IsDebitDateEnable = false;
                        UcDebitDateVM.IsCancelDebitVisible = false;
                        UcDebitDateVM.IsCancelVisible = false;

                        //Booking Details Fields
                        IsEnable = false;
                        IsPaymentMethod_DC = false;
                        IsTicketCollEnable = false;
                        //IsCollectDateEnable = false;
                        IsCollPointEnable = true;
                        //IsCollected = false;
                        IsAdditionalEnable = true;
                        IsProgramIDEnabled = false;
                        break;

                    case "CANCELLED":
                    case "CL":
                        //Service Counter and Account Fields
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
                        UcStrCounterAndAccountVM.IsStaffReqEnable = false; //Staff Requested
                        UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                        UcTravelPackageVM.IsEnable = false;
                        //Booking Date Fields
                        UcDebitDateVM.IsCancelVisible = true;
                        UcDebitDateVM.IsExpenseDateEnable = false;
                        UcDebitDateVM.IsDebitDateEnable = false;
                        UcDebitDateVM.IsCancelReasonEnable = true;

                        //Booking Details Fields
                        IsEnable = false;
                        IsPaymentMethod_DC = false;
                        IsTicketCollEnable = false;
                        //Ticket collection:
                        IsCollected = false;
                        IsAdditionalEnable = true;
                        IsProgramIDEnabled = false;
                        break;

                    case "REFUNDED":
                    case "RF":
                        //Service Counter and Account Fields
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
                        UcStrCounterAndAccountVM.IsStaffReqEnable = false; //Staff Requested
                        UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                        UcTravelPackageVM.IsEnable = false;
                        //Booking Date Fields
                        UcDebitDateVM.IsCancelVisible = true;
                        UcDebitDateVM.IsCancelDebitVisible = true;
                        UcDebitDateVM.IsCancelReasonEnable = true;
                        UcDebitDateVM.IsDebitDateEnable = false;
                        IsEnable = false;
                        IsPaymentMethod_DC = false;

                        //Additional Expenses
                        UcDebitDateVM.IsExpenseDateEnable = false;

                        //Booking Details Fields
                        IsTicketCollEnable = false;

                        //Ticket collection:
                        IsCollected = false;
                        IsAdditionalEnable = true;
                        IsProgramIDEnabled = false;
                        break;

                    case "UNQUALIFIED":
                    case "UQ":
                        //Service Counter and Account Fields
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
                        UcStrCounterAndAccountVM.IsStaffReqEnable = false; //Staff Requested
                        UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                        UcTravelPackageVM.IsEnable = false;
                        //Booking Date Fields
                        UcDebitDateVM.IsCancelDebitVisible = false;
                        UcDebitDateVM.IsCancelReasonEnable = false;
                        UcDebitDateVM.IsExpenseDateEnable = false;
                        UcDebitDateVM.IsDebitDateEnable = false;
                        UcDebitDateVM.IsCancelVisible = false;

                        //Ticket collection:
                        IsCollected = false;

                        //Additional Expenses
                        UcDebitDateVM.IsExpenseDateEnable = false;

                        //Booking Details Fields
                        IsTicketCollEnable = false;
                        IsAdditionalEnable = true;
                        IsProgramIDEnabled = false;
                        break;

                    case "CHANGE ORDER":
                    case "CO":
                        IsEnable = false;
                        IsPaymentMethod_DC = false;
                        IsTicketCollEnable = false;
                        UcStrCounterAndAccountVM.IsAsstBookerEnable = UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = UcStrCounterAndAccountVM.IsClientReqEnable = true;
                        UcStrCounterAndAccountVM.IsDebitClientEnable = UcStrCounterAndAccountVM.IsDeptReqEnable = UcStrCounterAndAccountVM.IsStaffReqEnable = true;
                        UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                        UcTravelPackageVM.IsEnable = false;
                        //Ticket collection:
                        IsCollected = false;
                        UcDebitDateVM.IsDebitDateEnable = false;
                        IsAdditionalEnable = true;
                        IsProgramIDEnabled = false;
                        break;

                    case "DELETE":
                    case "DL":
                        IsCounterViewEnable = false;
                        IsBookingEnable = false;
                        IsCollectionEnable = false;
                        IsClientEnable = false;
                        IsAdditionalEnable = false;
                        IsProgramIDEnabled = false;
                        break;

                    default:
                        break;
                }
            }
        }

        private void KeepOldBookingResult() {
            __oldBookingResult = (GetBookingResult)RollsMary.Share.Utils.CloneObject(BookingResult);
            __oldBookingVisaResult = (GetBookingVisaByBookingRidResult)RollsMary.Share.Utils.CloneObject(BookingVisaResult);
            __oldVisaCollectionResult = (GetVisaCollectionResult)RollsMary.Share.Utils.CloneObject(VisaCollectionResult);
        }
        #endregion

        #region Validate Or Compare
        private void SetBookingResult() {
            BookingResult.wGUID = Guid.NewGuid();
            BookingResult.wBookingType = "Visa";
            BookingResult.wDebitCounterRid = UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>();
            BookingResult.wReqCounterRid = UcStrCounterAndAccountVM.wReqStrCounter.TryParse<long>();
            BookingResult.wReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested;
            BookingResult.wDebitAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount;
            BookingResult.wApprovalAgentCodeIn = UcStrCounterAndAccountVM.wOwnerCode;
            BookingResult.wReqCustomerRid = UcStrCounterAndAccountVM.wClientRequested.TryParse<long>();
            BookingResult.wDebitCustomerRid = UcStrCounterAndAccountVM.wDebitClientAccount.TryParse<long>();
            BookingResult.wReqDepartment = UcStrCounterAndAccountVM.wDepartmentRequested;
            BookingResult.wReqUserRid = UcStrCounterAndAccountVM.wStaffRequested.TryParse<long>();
            BookingResult.wAsstBooker = UcStrCounterAndAccountVM.ComboText.IsNull(string.Empty);
            BookingResult.wAssBookerTel = UcStrCounterAndAccountVM.wAssistantBookerPhn.IsNull(string.Empty);
            BookingResult.wOtherReason = string.Empty;

            if (UcDebitDateVM.IsEnable) {
                if ((BookingVisaResult.wBookingStatus == "CL" || BookingVisaResult.wBookingStatus == "RF")) {
                    BookingResult.wCancelDt = UcDebitDateVM.wCancelDate.Value;
                    BookingResult.wCancelReasonCd = UcDebitDateVM.wCancelReason;
                    BookingResult.wOtherReason = UcDebitDateVM.wOtherReason.IsNull(string.Empty);
                    BookingResult.wCancelBy = (long)LoginInfo.wUserRid;
                }
                if (BookingVisaResult.wBookingStatus == "RF") {
                    BookingResult.wCancelDebitDt = UcDebitDateVM.wCancelDebitDate;
                }
            }

            BookingResult.wDebitDt = UcDebitDateVM.wDebitDate.Value;
            BookingResult.wExpDt = UcDebitDateVM.wExpenseDateTime.Value;
            BookingResult.wUseTravelPkg = UcTravelPackageVM.IsUseTravelPackage ? 'Y' : 'N';
            BookingResult.wTravePkgRid = !UcTravelPackageVM.IsUseTravelPackage ? 0 : UcTravelPackageVM.wTravePkgRid.TryParse<long>();
            BookingResult.wEventCodeRid = UcTravelPackageVM.wEventCodeRid;
            BookingResult.wDeptFollwedCd = UcStrCounterAndAccountVM.wDeptFollwedCd.IsNull(string.Empty);
            BookingResult.wStaffTelephone = UcStrCounterAndAccountVM.wStaffTelephone.IsNull(string.Empty);
            BookingResult.wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? UcStrCounterAndAccountVM.wStaffFollwedRid : -1;
            BookingResult.wAsstBookerEmail = UcStrCounterAndAccountVM.wAsstBookerEmail.IsNull(string.Empty);
            BookingResult.wOwnerAuthTelephone = UcStrCounterAndAccountVM.wOwnerAuthTelephone.IsNull(string.Empty);
            BookingResult.wDepositAmt = UcStrCounterAndAccountVM.wDepositAmt;
            BookingResult.wDepositDebitDt = UcStrCounterAndAccountVM.wDepositDebitDate ?? DateTime.Today;
            BookingResult.wBookingStatus = BookingVisaResult.wBookingStatus ?? "P";
            BookingResult.wCoordinator = UcStrCounterAndAccountVM.wCoordinator;
            BookingResult.wIsUser = UcStrCounterAndAccountVM.IsUser ? 'Y' : 'N';
            BookingResult.wUser = UcStrCounterAndAccountVM.wUser;
        }

        private void SetBookingVisaResult() {
            BookingVisaResult.wPaymentMethod = PaymentMethod.IsNull(string.Empty);
            BookingVisaResult.wPlaceOfIssue = PlaceOfIssue.IsNull(string.Empty);

            if (BookingVisaResult.wApplyDt == null)
                BookingVisaResult.wApplyDt = DateTime.Now;

            if (string.IsNullOrWhiteSpace(BookingVisaResult.wOrderNo))
                BookingVisaResult.wOrderNo = string.Empty;

            if (string.IsNullOrWhiteSpace(BookingVisaResult.wPaymentMethod))
                BookingVisaResult.wPaymentMethod = "DA";

            if (string.IsNullOrWhiteSpace(BookingVisaResult.wPlaceOfIssue))
                BookingVisaResult.wPlaceOfIssue = string.Empty;

            if (string.IsNullOrWhiteSpace(BookingVisaResult.wBookingStatus))
                BookingVisaResult.wBookingStatus = "P";

            BookingVisaResult.wReceiptNo = ReceiptNo.IsNull(string.Empty);
            BookingVisaResult.wTotalAmt = TotalAmount.GetValueOrDefault();
            BookingVisaResult.wQuantity = Quantity;
            BookingVisaResult.wTravelAgencyRid = BookingVisaResult.wTravelAgencyRid > 0 ? BookingVisaResult.wTravelAgencyRid : -1;
            BookingVisaResult.wRemark = BookingVisaResult.wRemark.IsNull(string.Empty);

            if (BookingVisaResult.wUseBlackCard != 'Y' && BookingVisaResult.wUseBlackCard != 'N')
                BookingVisaResult.wUseBlackCard = 'N';

            if (BookingVisaResult.wStatus != 'A' && BookingVisaResult.wStatus != 'T')
                BookingVisaResult.wStatus = 'A';
        }

        private void SetVisaCollectionResult() {
            if (IsVisaCollected == true) {
                VisaCollectionResult.wIsCollected = "true";
                VisaCollectionResult.wCollDate = CollectDate;
                if (string.IsNullOrEmpty(VisaCollectionResult.wCollRemark))
                    VisaCollectionResult.wCollRemark = string.Empty;

                if (VisaCollectionResult.wCollDate == null)
                    VisaCollectionResult.wCollDate = DateTime.Now;

                if (string.IsNullOrEmpty(VisaCollectionResult.wTicCollPoint))
                    VisaCollectionResult.wTicCollPoint = string.Empty;
            }
            VisaCollectionResult.wBookingRid = BookingResult.RowID;

            if (BookingVisaResult.wBookingStatus == "P") {
                VisaCollectionResult.wCollDate = null;
            }
        }

        private bool BeforeSaveBookingResult() {
            if (!ValidateAutoComplete()) return false;

            Int64 debitCounterRid;
            Int64 reqStrCounter;
            Int64 clientRequested;
            Int64 debitClientAccount;
            Int64 staffRequested;

            Int64.TryParse(UcStrCounterAndAccountVM.wDebitStrCounter, out debitCounterRid);
            Int64.TryParse(UcStrCounterAndAccountVM.wReqStrCounter, out reqStrCounter);
            Int64.TryParse(UcStrCounterAndAccountVM.wClientRequested, out clientRequested);
            Int64.TryParse(UcStrCounterAndAccountVM.wDebitClientAccount, out debitClientAccount);
            Int64.TryParse(UcStrCounterAndAccountVM.wStaffRequested, out staffRequested);

            if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDebitStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wVisaApplication, " " + Lang.wDebitServiceCounter)));
                return false;
            }
            else if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wReqStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wVisaApplication, " " + Lang.wStrCntRequestedForBooking)));
                return false;
            }
            else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wVisaApplication, " " + Lang.wAccountRequest)));
                return false;
            }
            else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wVisaApplication, " " + Lang.wDebitAccount)));
                return false;
            }
            //确认消费时要check確認戶主/授權人
            if (BookingVisaResult.wBookingStatus == "C" && UcStrCounterAndAccountVM.UcAgentVM.AgentData?.wType == "AGENT" && string.IsNullOrEmpty(UcStrCounterAndAccountVM.cmbOwnerText)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wVisaApplication, " " + Lang.wAccOwnerAuthorizer)));
                return false;
            }
            string _bookingStatus = BookingVisaResult.wBookingStatus ?? "P";
            if (_bookingStatus != "P" && _bookingStatus != "RF" && _bookingStatus != "UQ" && _bookingStatus != "CL") {
                if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDepartmentRequested))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wVisaApplication, " " + Lang.wDepReqForBooking)));
                    return false;
                }
                if ((!((!string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) ? Convert.ToInt64(UcTravelPackageVM.wTravePkgRid) : 0) > 0) && UcTravelPackageVM.IsUseTravelPackage)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wVisaApplication, " " + Lang.wTravelPackage)));
                    return false;
                }
                if ((PaymentMethod == "GC" || PaymentMethod == "GC0") && _bookingStatus != "" && UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wVisaApplication, " " + Lang.wStaffReqForBooking)));
                    return false;
                }
                if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wCoordinator))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wVisaApplication, " " + Lang.wCoordinator)));
                    return false;
                }
                else if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wUser))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wVisaApplication, " " + Lang.wUser)));
                    return false;
                }
            }

            if (UcTravelPackageVM.SelectedEventCode == null && !string.IsNullOrEmpty(UcTravelPackageVM.EventCodeText)) {
                if (UcTravelPackageVM.EventCodeLst?.Count > 0) {
                    if (UcTravelPackageVM.EventCodeLst.FirstOrDefault(obj => obj.Title == UcTravelPackageVM.EventCodeText) == null) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.msgEventCodeError));
                        return false;
                    }
                }
            }
            return true;
        }

        private bool BeforeSaveBookingVisaResult() {
            string _bookingStatus = BookingVisaResult.wBookingStatus.IsNull("P");
            if (!new[] { "P", "CL", "UQ", "RF" }.Contains(_bookingStatus)) {
                if (string.IsNullOrEmpty(PaymentMethod)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgPaymentMethodError));
                    return false;
                }
                else if (string.IsNullOrEmpty(BookingVisaResult.wOrderNo)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingVisa, " " + Lang.wOrderNo)));
                    return false;
                }
                else if (BookingVisaResult.wTravelAgencyRid <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.wBookingVisa, " " + Lang.msgSupplierError)));
                    return false;
                }
                else if (TotalAmount == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingVisa, " " + Lang.wTotalAmount)));
                    return false;
                }
                else if (PaymentMethod == "PR" && BookingResult.wProgramCentreRid <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingVisa, " " + Lang.wProgramID)));
                    return false;
                }

                //If clicked on ticket collection
                if (IsVisaCollected) {
                    if (string.IsNullOrWhiteSpace(VisaCollectionResult.wCollRemark)) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketCollection, " " + Lang.wRemarks)));
                        return false;
                    }
                    else if (string.IsNullOrWhiteSpace(VisaCollectionResult.wTicCollPoint)) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingVisa, " " + Lang.wTicketCollectionPoint)));
                        return false;
                    }
                }
            }

            if (this.PaymentMethod == "PR" && UcStrCounterAndAccountVM.UcAgentVM1.AgentData?.wAgentCode_Old != this.PRDebitAgentCode) {
                ShowMessage(DialogType.Caution, Lang.msgProgramPayDebitAgentError);
                return false;
            }

            //所有客户都已经取消或退款
            //没有客户资料，set false
            bool isAllPassengerRefundOrCancel = this.PassengerLst?.Any() == true && this.PassengerLst.ToList().TrueForAll(item => (item.wPassengerBookingStatus == "RF" || item.wPassengerBookingStatus == "CL") && !string.IsNullOrWhiteSpace(item.wCancelReasonCd));
            //如果小单没有全部填写取消/退款原因，大单必填原因
            if (!isAllPassengerRefundOrCancel && !UcDebitDateVM.ValidateCancelStatus(BookingVisaResult.wBookingStatus, Lang.wBookingVisa)) {
                return false;
            }

            return true;
        }

        private bool CompareTicketCollectionChanges() {
            if (__oldVisaCollectionResult.wCollRemark != VisaCollectionResult.wCollRemark) {
                return true;
            }

            return false;
        }

        private bool ValidateAutoComplete() {
            //要求同事
            if (UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.StaffReqName) && UcStrCounterAndAccountVM.StaffReqLst?.Count > 0) {
                    if (UcStrCounterAndAccountVM.StaffReqLst.Count(obj => obj.wCName + obj.Ename == UcStrCounterAndAccountVM.StaffReqName) == 0) {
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
                if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.StaffFollName) && UcStrCounterAndAccountVM.StaffFollLst?.Count > 0) {
                    if (UcStrCounterAndAccountVM.StaffFollLst.Count(obj => obj.wCName + obj.Ename == UcStrCounterAndAccountVM.StaffFollName) == 0) {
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
                if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.DepartmentName) && UcStrCounterAndAccountVM.DepartmentLst?.Count > 0) {
                    if (UcStrCounterAndAccountVM.DepartmentLst.Count(obj => obj.Title == UcStrCounterAndAccountVM.DepartmentName) == 0) {
                        UcStrCounterAndAccountVM.DepartmentName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wDepNotExists);
                        return false;
                    }
                    else {
                        UcStrCounterAndAccountVM.SelectedDepartment = UcStrCounterAndAccountVM.DepartmentLst.FirstOrDefault(w => w.Title == UcStrCounterAndAccountVM.DepartmentName);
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
                if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.FollowUpDeptName) && UcStrCounterAndAccountVM.DepartmentLst?.Count > 0) {
                    if (UcStrCounterAndAccountVM.DepartmentLst.Count(obj => obj.Title == UcStrCounterAndAccountVM.FollowUpDeptName) == 0) {
                        UcStrCounterAndAccountVM.FollowUpDeptName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wDeptFollowedNotExists);
                        return false;
                    }
                    else {
                        UcStrCounterAndAccountVM.FollowUpDeptCd = UcStrCounterAndAccountVM.DepartmentLst.FirstOrDefault(w => w.Title == UcStrCounterAndAccountVM.FollowUpDeptName);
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
                if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.DebitStrCounterName) && UcStrCounterAndAccountVM.ServiceCountLst?.Count > 0) {
                    if (UcStrCounterAndAccountVM.ServiceCountLst.Count(obj => obj.Title == UcStrCounterAndAccountVM.DebitStrCounterName) == 0) {
                        UcStrCounterAndAccountVM.DebitStrCounterName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wDebitServiceCounterNotExists);
                        return false;
                    }
                    else {
                        UcStrCounterAndAccountVM.SelectedDebitStrCounter = UcStrCounterAndAccountVM.ServiceCountLst.FirstOrDefault(dl => dl.Title == UcStrCounterAndAccountVM.DebitStrCounterName);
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
                if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.RequestedStrCounterName) && UcStrCounterAndAccountVM.ServiceCountLst?.Count > 0) {
                    if (UcStrCounterAndAccountVM.ServiceCountLst.Count(obj => obj.Title == UcStrCounterAndAccountVM.RequestedStrCounterName) == 0) {
                        UcStrCounterAndAccountVM.RequestedStrCounterName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wStrCntRequestedForBookingNotExists);
                        return false;
                    }
                    else {
                        UcStrCounterAndAccountVM.SelectedRequestedStrCounter = UcStrCounterAndAccountVM.ServiceCountLst.FirstOrDefault(dl => dl.Title == UcStrCounterAndAccountVM.RequestedStrCounterName);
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
                if (!string.IsNullOrWhiteSpace(SupplierName) && SupplierLst?.Count > 0) {
                    if (SupplierLst.Count(obj => obj.Title == SupplierName) == 0) {
                        SupplierName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                        return false;
                    }
                    else {
                        SelectedSupplier = SupplierLst.FirstOrDefault(dl => dl.Title == SupplierName);
                    }
                }
                else if (!string.IsNullOrWhiteSpace(SupplierName) && (SupplierLst == null || SupplierLst.Count == 0)) {
                    SupplierName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                    return false;
                }
            }
            //簽發地
            if (SelectedPlaceOfIssue == null) {
                if (!string.IsNullOrWhiteSpace(PlaceOfIssueName) && PlaceOfIssueLst?.Count > 0) {
                    if (PlaceOfIssueLst.Count(obj => obj.Title == PlaceOfIssueName) == 0) {
                        PlaceOfIssueName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgPlaceOfIssueError);
                        return false;
                    }
                    else {
                        SelectedPlaceOfIssue = PlaceOfIssueLst.FirstOrDefault(dl => dl.Title == PlaceOfIssueName);
                    }
                }
                else if (!string.IsNullOrWhiteSpace(PlaceOfIssueName) && (PlaceOfIssueLst == null || PlaceOfIssueLst.Count == 0)) {
                    PlaceOfIssueName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgPlaceOfIssueError);
                    return false;
                }
            }
            //取票地點
            if (SelectedCollPoint == null) {
                if (!string.IsNullOrWhiteSpace(CollPointName) && CollectionPointLst?.Count > 0) {
                    if (CollectionPointLst.Count(obj => obj.Title == CollPointName) == 0) {
                        CollPointName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgCollectionPointError);
                        return false;
                    }
                    else {
                        SelectedCollPoint = CollectionPointLst.FirstOrDefault(dl => dl.Title == CollPointName);
                    }
                }
                else if (!string.IsNullOrWhiteSpace(CollPointName) && (CollectionPointLst == null || CollectionPointLst.Count == 0)) {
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
