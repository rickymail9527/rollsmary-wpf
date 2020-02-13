using CRM.Booking.BookingReceipt;
using CRM.Booking.BookingService;
using CRM.Booking.Helper;
using CRM.Booking.Helper.OptionLst;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Share.ShareService;
using CRM.Share.ViewModel.UserControls;
using GalaSoft.MvvmLight.Command;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace CRM.Booking.ViewModel {
    public class HotelBookingDtlViewModel : BookingBase {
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

            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<HotelBookingDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region PRIVATE VARIABLES
        private IBookingRepository __repository;

        private string __nonceGuid = Guid.NewGuid().ToString();

        // eDeptRespRoom.RowID輔助 Update 部門酒店訂房 eDeptRespRoom.wBookingRid = eBookingHotel.wBookingRid
        // 只有新增部門酒店訂房才會有此值，Edit時，不需要Update eDeptRespRoom.wBookingRid
        private long __wDeptResponseRoomRid;

        private GetBookingResult __oldBookingResult;
        private GetBookingHotelByBookingRidResult __oldBookingHotelResult;
        private ReadOnlyCollection<GetProgramAgentLstResult> __programAgentLst;
        #endregion

        #region PROPERTY
        private UcStrCounterAndAccountViewModel __ucStrCounterAndAccountVM;
        public UcStrCounterAndAccountViewModel UcStrCounterAndAccountVM {
            get {
                if (__ucStrCounterAndAccountVM == null) {
                    __ucStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Visible, false, false) { IsShowDepositAmt = false, IsAutoCompleteCoordinator = true };
                    __ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged += UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                }

                return __ucStrCounterAndAccountVM;
            }
        }

        private UcTaskSheetLstViewModel __ucTaskSheetLstVM;
        public UcTaskSheetLstViewModel UcTaskSheetLstVM {
            get { return __ucTaskSheetLstVM ?? (__ucTaskSheetLstVM = new UcTaskSheetLstViewModel()); }
        }

        private UcDebitDateViewModel __ucDebitDateVM;
        public UcDebitDateViewModel UcDebitDateVM {
            get { return __ucDebitDateVM ?? (__ucDebitDateVM = new UcDebitDateViewModel()); }
        }

        private GetBookingResult __bookingResult;
        public GetBookingResult BookingResult {
            get { return __bookingResult ?? (__bookingResult = new GetBookingResult()); }
            set { Set(() => BookingResult, ref __bookingResult, value); }
        }

        private GetBookingHotelByBookingRidResult __bookingHotelResult;
        public GetBookingHotelByBookingRidResult BookingHotelResult {
            get { return __bookingHotelResult ?? (__bookingHotelResult = new GetBookingHotelByBookingRidResult()); }
            set { Set(() => BookingHotelResult, ref __bookingHotelResult, value); }
        }

        private ObservableCollection<GetBookingRoomByBookingHotelRidResult> __bookingRoomLst;
        public ObservableCollection<GetBookingRoomByBookingHotelRidResult> BookingRoomLst {
            get { return __bookingRoomLst ?? (__bookingRoomLst = new ObservableCollection<GetBookingRoomByBookingHotelRidResult>()); }
            set {
                if (Set(() => BookingRoomLst, ref __bookingRoomLst, value) && value != null) {
                    //刷新地区，地区是否可用
                    value.CollectionChanged += (sender, e) => this.RaisePropertyChanged("IsRegionEnable");
                    this.RaisePropertyChanged("IsRegionEnable");
                }
            }
        }

        private ObservableCollection<GetTravelAgencyInvoiceResult> __travelAgencyInvoiceLst;
        public ObservableCollection<GetTravelAgencyInvoiceResult> TravelAgencyInvoiceLst {
            get { return __travelAgencyInvoiceLst; }
            set { Set(() => TravelAgencyInvoiceLst, ref __travelAgencyInvoiceLst, value); }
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

        private ObservableCollection<Option> __travelAgencyLst;
        public ObservableCollection<Option> TravelAgencyLst {
            get { return __travelAgencyLst; }
            set { Set(() => TravelAgencyLst, ref __travelAgencyLst, value); }
        }

        private ObservableCollection<Option> __bedTypeLst;
        public ObservableCollection<Option> BedTypeLst {
            get { return __bedTypeLst; }
            set { Set(() => BedTypeLst, ref __bedTypeLst, value); }
        }

        private ObservableCollection<Option> __regionLst;
        public ObservableCollection<Option> RegionLst {
            get { return __regionLst; }
            set { Set(() => RegionLst, ref __regionLst, value); }
        }

        private ObservableCollection<Option> __programLst;
        public ObservableCollection<Option> ProgramLst {
            get { return __programLst; }
            set { Set(() => ProgramLst, ref __programLst, value); }
        }

        private DateTime __startDate = DateTime.Today;
        public DateTime StartDate {
            get { return __startDate.Date; }
            set {
                Set(() => StartDate, ref __startDate, value.Date == DateTime.MinValue ? __startDate : value.Date);
                // 如果入住日期大於等於退房日期，退房日期 = 入住日期 + 1天
                if (StartDate >= EndDate)
                    EndDate = StartDate.AddDays(1);

                CalculateDayOfStay(StartDate, EndDate);
            }
        }

        private DateTime __endDate = DateTime.Today.AddDays(1);
        public DateTime EndDate {
            get { return __endDate.Date; }
            set {
                Set(() => EndDate, ref __endDate, value.Date == DateTime.MinValue ? __endDate : value.Date);
                // 如果退房日期小於等於入住日期，入住日期 = 退房日期 - 1天
                if (EndDate <= StartDate)
                    StartDate = EndDate.AddDays(-1);

                CalculateDayOfStay(StartDate, EndDate);
            }
        }

        private int __dayOfStay = 1;
        public int DayOfStay {
            get { return __dayOfStay; }
            set { Set(() => DayOfStay, ref __dayOfStay, value); }
        }

        private int? __quantity;
        public int? Quantity {
            get { return __quantity; }
            set { Set(() => Quantity, ref __quantity, value > 0 ? value : 0); }
        }

        private long __travelAgencyRid;
        public long TravelAgencyRid {
            get { return __travelAgencyRid; }
            set { Set(() => TravelAgencyRid, ref __travelAgencyRid, value); }
        }

        private Option __selectedRegion;
        public Option SelectedRegion {
            get { return __selectedRegion; }
            set { Set(() => SelectedRegion, ref __selectedRegion, value); }
        }

        private Option __selectedProgram;
        public Option SelectedProgram {
            get { return __selectedProgram; }
            set {
                Set(() => SelectedProgram, ref __selectedProgram, value);
                BookingResult.wProgramCentreRid = (value?.Key).TryParse<long>();

                if (!this.IsInitState) {
                    this.IsPaymentMethodEnabled = BookingResult.wProgramCentreRid <= 0; // 是否可以選擇付款方式（如果選擇了Program ID，禁止揀選其他付款方式）
                    this.UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = this.PaymentMethod != "PR"; //BookingResult.wProgramCentreRid <= 0; // 是否可以修改扣數戶口（如果選擇了Program ID，禁止修改其他扣數戶口，只能用公司戶口）

                    if (BookingResult.wProgramCentreRid > 0 && UcStrCounterAndAccountVM.UcAgentVM1.AgentData?.wAgentCode_Old != this.PRDebitAgentCode) {
                        UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode = this.PRDebitAgentCode;
                        UcStrCounterAndAccountVM.UcAgentVM1.wAgentCodeIn = null;
                    }
                }
            }
        }

        private string __bedType;
        public string BedType {
            get { return __bedType; }
            set { Set(() => BedType, ref __bedType, value); }
        }

        private string __paymentMethod;
        public string PaymentMethod {
            get { return __paymentMethod; }
            set {
                var _oldValue = __paymentMethod;
                Set(() => PaymentMethod, ref __paymentMethod, value);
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

        private string __regionName;
        public string RegionName {
            get { return __regionName; }
            set { Set(() => RegionName, ref __regionName, value); }
        }

        private string __programName;
        public string ProgramName {
            get { return __programName; }
            set { Set(() => ProgramName, ref __programName, value); }
        }

        private bool __isProcessEnable = true;
        public bool IsProcessEnable {
            get { return __isProcessEnable; }
            set {
                Set(() => IsProcessEnable, ref __isProcessEnable, value);
                //刷新地区，地区是否可用
                this.RaisePropertyChanged("IsRegionEnable");
            }
        }

        private bool __isUpdatingRegion;
        public bool IsUpdatingRegion {
            get { return __isUpdatingRegion; }
            set { Set(() => IsUpdatingRegion, ref __isUpdatingRegion, value); }
        }

        private bool __isUseAgentHotel;
        public bool IsUseAgentHotel {
            get { return __isUseAgentHotel; }
            set {
                Set(() => IsUseAgentHotel, ref __isUseAgentHotel, value);
                if (!IsUseAgentHotel)
                    IsUseTravelAgency = false;
            }
        }

        private bool __isUseTravelAgency;
        public bool IsUseTravelAgency {
            get { return __isUseTravelAgency; }
            set { Set(() => IsUseTravelAgency, ref __isUseTravelAgency, value); }
        }

        private Visibility __isVisAddMode = Visibility.Collapsed;
        public Visibility IsVisAddMode {
            get { return __isVisAddMode; }
            set { Set(() => IsVisAddMode, ref __isVisAddMode, value); }
        }

        //DELEGATE（当控件未被锁定，且房间资料没有选择可用酒店时，地区可选择）
        public bool IsRegionEnable => this.IsProcessEnable && (this.BookingRoomLst.All(item => item.wHotelRid <= 0));

        private bool __isPaymentMethodEnabled;
        public bool IsPaymentMethodEnabled {
            get { return __isPaymentMethodEnabled; }
            set { Set(() => IsPaymentMethodEnabled, ref __isPaymentMethodEnabled, value); }
        }

        private bool __isProgramIDEnabled;
        public bool IsProgramIDEnabled {
            get { return __isProgramIDEnabled; }
            set { Set(() => IsProgramIDEnabled, ref __isProgramIDEnabled, value); }
        }
        #endregion

        #region ICOMMAND
        private ICommand __addBookingRoomCommand;
        public ICommand AddBookingRoomCommand {
            get { return __addBookingRoomCommand ?? (__addBookingRoomCommand = new RelayCommand<object>(AddBookingRoom)); }
        }

        private ICommand __editBookingRoomCommand;
        public ICommand EditBookingRoomCommnd {
            get { return __editBookingRoomCommand ?? (__editBookingRoomCommand = new RelayCommand<GetBookingRoomByBookingHotelRidResult>(EditBookingRoom)); }
        }

        private ICommand __addTravelAgencyInvoiceCommand;
        public ICommand AddTravelAgencyInvoiceCommand {
            get { return __addTravelAgencyInvoiceCommand ?? (__addTravelAgencyInvoiceCommand = new RelayCommand(AddTravelAgencyInvoice)); }
        }

        private ICommand __editTravelAgencyInvoiceCommand;
        public ICommand EditTravelAgencyInvoiceCommand {
            get { return __editTravelAgencyInvoiceCommand ?? (__editTravelAgencyInvoiceCommand = new RelayCommand<GetTravelAgencyInvoiceResult>(EditTravelAgencyInvoice)); }
        }

        private ICommand __removeTravelAgencyInvoiceCommand;
        public ICommand RemoveTravelAgencyInvoiceCommand {
            get { return __removeTravelAgencyInvoiceCommand ?? (__removeTravelAgencyInvoiceCommand = new RelayCommand<GetTravelAgencyInvoiceResult>(RemoveTravelAgencyInvoice)); }
        }

        private ICommand __copyBookingCommand;
        public ICommand CopyBookingCommand {
            get { return __copyBookingCommand ?? (__copyBookingCommand = new RelayCommand<object>(CopyBooking)); }
        }
        #endregion

        #region CONSTRUCTOR
        public HotelBookingDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE FUNCTIONS
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.HOTELBOOKINGDTL;
            ModuleTitle = "HOTELBOOKINGDTL";
            TitleName = Lang.typeHOTELBOOKINGDTL_Core;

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

            await LoadDropDownData();

            // 派房、工作日誌
            if (ParamIn.bActionType == ActionType.UPDATE) {
                long pBookingRid = ParamIn.bRowID;

                var hasError = await this.LoadData(pBookingRid);

                if (hasError) {
                    base.PopupClose();
                    return;
                }
            }

            UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
            UcStrCounterAndAccountVM.IsUpdate = false;
            UcStrCounterAndAccountVM.LoadData(false);
            UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

            // 新增、查詢派房
            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                UcStrCounterAndAccountVM.IsEnable = true;
                UcStrCounterAndAccountVM.IsEditMode = true;
                UcStrCounterAndAccountVM.wDebitStrCounter = LoginInfo.wServiceCounterRid.ToString();

                UcDebitDateVM.IsEnable = true;
                UcDebitDateVM.wExpenseDateTime = DateTime.Now;

                PaymentMethod = "DA";
                BookingHotelResult.wBookingStatus = "P";
                SelectedRegion = RegionLst?.FirstOrDefault(item => item.Key == LoginInfo.wServiceCounterRegionCd);

                // 新增
                if (ParamIn.bRowID <= 0) {
                    BookingHotelResult.wRequestRid = -1;
                } else { // 派房
                    var result = ParamIn.bData as GetHotelBookingRequestResult;

                    var __serviceCounterRid = LoginInfo.wServiceCounterRid;

                    if (ParamIn.bPageActionType?.ToString() == "DeptRequestRoom") { // 部門酒店訂房
                        this.__wDeptResponseRoomRid = ParamIn.bRowID;
                        // Mapping Hotel's Default Debit Service Counter
                        var _debitCounterRid = HotelLst.GetDebitServiceCounter(result.wHotelRid.TryParse(0L));
                        if (_debitCounterRid > 0) {
                            __serviceCounterRid = _debitCounterRid;
                        }
                    }

                    await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(
                            __serviceCounterRid,
                            result.wReqCounterRid,
                            result.wAgentCodeIn,
                            result.wDebitAgentCodeIn,
                            result.wAsstBooker,
                            result.wAssBookerTel,
                            result.wReqCustomerRid.GetValueOrDefault(),
                            result.wReqDepartment,
                            result.wReqUserRid.GetValueOrDefault(),
                            result.wDebitCustomerRid.GetValueOrDefault(),
                            result.wApprovalAgentCodeIn,
                            result.wCoordinator,
                            result.wIsUser,
                            result.wUser,
                            result.wAsstBookerEmail,
                            result.wDeptFollwedCd,
                            result.wStaffFollwedRid,
                            result.wStaffTelephone,
                            result.wOwnerAuthTelephone
                        );

                    if (ParamIn.bPageActionType?.ToString() != "DeptRequestRoom") { // 酒店查詢派房
                        BookingHotelResult.wRequestRid = ParamIn.bRowID;
                    }

                    IsUseTravelAgency = result.wIsAgentHotel == 'Y';
                    IsUseAgentHotel = result.wIsAgentHotel == 'Y';
                    StartDate = result.wStartDate;
                    EndDate = result.wEndDate;
                    BedType = result.wBedType;
                    IsUpdatingRegion = true;
                    Quantity = result.wNumberOfRoom;
                    SelectedRegion = RegionLst?.FirstOrDefault(item => item.Key == result.wRegionCode);
                }

                //新增時 只有「中央客戶訂務部」才默認「接受外館酒店」
                IsUseAgentHotel = SysInfo.mServiceCounter.FirstOrDefault(item => item.RowID == LoginInfo.wServiceCounterRid)?.wCode == "CR";

            } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                UcStrCounterAndAccountVM.IsEnable = true;

                await this.UpdateBookingData();
                this.UpdateBookingHotelData();

                IsVisAddMode = Visibility.Visible;
                TaskSheetLstRt.pRelatedRid = BookingHotelResult.wBookingRid;
                TaskSheetLstRt.pRelatedType = "eBooking";

            } else if (ParamIn.bActionType.Equals(ActionType.COPY)) {
                BookingHotelResult.wBookingStatus = "P";

                var actionBooking = ParamIn.bData as ActionBookingHotelRt;

                UpdateBookingDataByCopy(actionBooking.pBookingResult);

                await this.UpdateBookingData();
                UpdateBookingHotelByCopy(actionBooking.pBookingHotelResult);

                UcStrCounterAndAccountVM.IsEnable = true;
                UcStrCounterAndAccountVM.IsEditMode = true;
                UcDebitDateVM.IsEnable = true;
                UcDebitDateVM.wDebitDate = DateTime.Now.Date;
                UcDebitDateVM.wExpenseDateTime = DateTime.Now;

                ParamIn.bActionType = ActionType.INSERT;
            }

            if (ParamIn != null) {
                this.PageActionType = ParamIn.bActionType;
                UcStrCounterAndAccountVM.PageActionType = this.PageActionType;
            }

            // 使用戶口Program Setting
            if (BookingHotelResult.wPaymentMethod == "PR") {
                await this.LoadProgramLst(BookingResult.wReqAgentCodeIn);
            }

            if (BookingResult.wProgramCentreRid > 0) {
                SelectedProgram = ProgramLst?.FirstOrDefault(item => item.Key == BookingResult.wProgramCentreRid.ToString());
            }

            KeepOldBookingResult();

            base.Preload();

            UcStrCounterAndAccountVM.IsInitState = false;
            this.IsDirty = false;
            this.IsBusy = false;
        }

        protected override void PreCheckUpdateActionBar() {
            if (BookingHotelResult != null) {
                LockUnLockFields(BookingHotelResult.wBookingStatus);
            }

            base.PreCheckUpdateActionBar();
        }

        public override bool Before_SaveCommand() {
            if (!BeforeSaveBookingResult()) {
                return false;
            } else if (!BeforeSaveBookingHotelResult()) {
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

        public override bool Before_CloseCommand() {
            if (!IsDirty && __oldBookingHotelResult != null) {
                if (__oldBookingHotelResult.wRemark != BookingHotelResult.wRemark) {
                    IsDirty = true;
                } else if (__oldBookingHotelResult.wUseTravelAgency != (IsUseTravelAgency ? 'Y' : 'N')) {
                    IsDirty = true;
                }
            }

            return base.Before_CloseCommand();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            this.OnDeleteTravelAgencyInvoice(pParam.bData as GetTravelAgencyInvoiceResult);
        }

        #region Booking Receipt
        protected override long? BookingRefRid => this.BookingHotelResult.wBookingRid;

        protected override GetBookingReceiptRt GetBookingReceiptRt() {
            return new GetBookingReceiptRt {
                FunctionCd = this.FunctionCd,
                CustomerName = this.UcStrCounterAndAccountVM.wOwnerName,
                CustomerPhone = this.UcStrCounterAndAccountVM.wOwnerAuthTelephone,
                CreateUsrName = this.BookingHotelResult.wCreatedByCName,  //經手人為建立者
                ReceitNo = this.BookingHotelResult.wRefNo,  //發票單號為eBooking.wRefNo
                CurrencyType = "HKD",
                PayMethod = this.PaymentMethodLst.FirstOrDefault(item => item.Key == this.PaymentMethod)?.Title.Replace($"{this.PaymentMethod} - ", ""),
                Bookings = this.BookingRoomLst?.Where(room => string.Compare(room.wBookingStatus, "DL", true) != 0).OrderBy(room => room.wBookingSeqNo).Select(room => new BookingRt {
                    BookingRid = this.BookingRefRid,
                    BookingRefNo = string.Format("{0}-{1}", room.wRefNo, room.wBookingSeqNo.ToString("D3")),
                    BookingType = Lang.wHotelRoom,
                    DebitDate = this.UcDebitDateVM.wDebitDate,
                    Quantity = 1,
                    UnitPrice = room.wTotalAmount,
                    Contents = new BookingRoomInfo[] {
                        new BookingRoomInfo {
                            HotelName = room.wHotelName,
                            BookerName = room.wAsstBooker,
                            RoomType = room.wHotelRoomName,
                            StartDateTime = room.wStartDate,
                            EndDataTime = room.wEndtDate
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
        #endregion

        #region Load DropDown
        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _travelAgencyLst = null;
                ObservableCollection<Option> _paymentMethodLst = null;
                ObservableCollection<Option> _regionLst = null;
                ObservableCollection<Option> _bedTypeLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => this.LoadProgramAgentLst(),
                        () => _travelAgencyLst = this.LoadTravelAgency(),
                        () => _paymentMethodLst = Utils.GetLookupList("PAYMENT_TYPE_HOTEL"),
                        () => _regionLst = Utils.GetLookupList("REGION"),
                        () => _bedTypeLst = Utils.GetLookupList("BED_TYPE"));

                });

                TravelAgencyLst = _travelAgencyLst;
                RegionLst = _regionLst;
                BedTypeLst = _bedTypeLst;
                PaymentMethodLst = new ObservableCollection<Option>(_paymentMethodLst.Foreach(item => item.IsEnabled = item.Key != "PR"));

            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wHotelBooking, ParamIn.bActionType.ToString(), e.Message));
            }
        }

        private ObservableCollection<Option> LoadTravelAgency() {
            return CRM.Share.Global.OptionLst.TravelAgencyList.GetHotelTravelAgencyLst(false);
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
                    GetBookingHotelByBookingRidRp _hotelRp = null;

                    await Task.Run(() => {
                        Parallel.Invoke(
                            () => _bookingRp = this.LoadBookingData(pBookingRid),
                            () => _hotelRp = this.LoadBookingHotelData(pBookingRid, 0));
                    });

                    if (!hasError)
                        hasError = this.LoadBookingDataCallback(_bookingRp);

                    if (!hasError)
                        hasError = this.LoadBookingHotelDataCallback(_hotelRp);

                    // load eBooking、eBookingHotel，不再load其他數據
                    if (!hasError)
                        await this.LoadBookingRelatedData(BookingHotelResult.RowID);
                } catch (Exception e) {
                    hasError = true;
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wHotelBooking, ParamIn.bActionType.ToString(), e.Message));
                }
            } else {
                hasError = true;
                ShowMessage(DialogType.Error, string.Format(Lang.txtBookingNoError, pBookingRid));
            }

            return hasError;
        }

        private async Task LoadData(long pBookingRid, long pBookingHotelRid) {
            try {
                this.IsBusy = true;

                GetBookingHotelByBookingRidRp _hotelRp = null;
                GetBookingRoomByBookingHotelRidRp _roomRp = null;
                GetTravelAgencyInvoiceRp _taRp = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => _hotelRp = this.LoadBookingHotelData(pBookingRid, pBookingHotelRid),
                        () => _roomRp = this.LoadRoomBookingData(pBookingHotelRid),
                        () => _taRp = this.LoadTravelAgencyInvoicData(pBookingHotelRid));
                });

                this.LoadBookingHotelDataCallback(_hotelRp);
                this.LoadRoomBookingDataCallback(_roomRp);
                this.LoadTravelAgencyInvoicDataCallback(_taRp);
                this.UpdateBookingHotelData();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wHotelBooking, ParamIn.bActionType.ToString(), e.Message));
            } finally {
                this.PreCheckUpdateActionBar();

                this.IsDirty = false;
                this.IsBusy = false;
            }
        }

        private async Task LoadBookingRelatedData(long pBookingHotelRid) {
            GetBookingRoomByBookingHotelRidRp _roomRp = null;
            GetTravelAgencyInvoiceRp _taRp = null;

            await Task.Run(() => {
                Parallel.Invoke(
                    () => _roomRp = this.LoadRoomBookingData(pBookingHotelRid),
                    () => _taRp = this.LoadTravelAgencyInvoicData(pBookingHotelRid));
            });

            this.LoadRoomBookingDataCallback(_roomRp);
            this.LoadTravelAgencyInvoicDataCallback(_taRp);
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

        private GetBookingHotelByBookingRidRp LoadBookingHotelData(long pBookingRid, long pBookingHotelRid) {
            var _rt = new GetBookingHotelByBookingRidRt() {
                pBookingRid = pBookingRid,
                pBookingHotelRid = pBookingHotelRid,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return (pBookingRid <= 0 && pBookingHotelRid <= 0) ? null : __repository.GetBookingHotelByBookingRid(_rt);
        }

        private bool LoadBookingHotelDataCallback(GetBookingHotelByBookingRidRp _rp) {
            bool hasError = true;

            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        BookingHotelResult = _rp.wLst.First();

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

        private GetBookingRoomByBookingHotelRidRp LoadRoomBookingData(long pBookingHotelRid) {
            var _rt = new GetBookingRoomByBookingHotelRidRt() {
                pBookingHotelRid = pBookingHotelRid,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingHotelRid <= 0 ? null : __repository.GetBookingRoomByBookingHotelRid(_rt);
        }

        private void LoadRoomBookingDataCallback(GetBookingRoomByBookingHotelRidRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0)
                BookingRoomLst = new ObservableCollection<GetBookingRoomByBookingHotelRidResult>(_rp.wLst);
            else
                BookingRoomLst = new ObservableCollection<GetBookingRoomByBookingHotelRidResult>();
        }

        private GetTravelAgencyInvoiceRp LoadTravelAgencyInvoicData(long pBookingHotelRid) {
            var _rt = new GetTravelAgencyInvoiceRt() {
                pStatus = ' ',
                pHotelRid = -1,
                pHotelBookingRid = pBookingHotelRid,
                bPageNum = 1,
                bPageSize = int.MaxValue,
                pAgentCodeIn = string.Empty,
                pTravelAgencyInvoiceRefNo = string.Empty,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingHotelRid <= 0 ? null : __repository.GetTravelAgencyInvoice(_rt);
        }

        private void LoadTravelAgencyInvoicDataCallback(GetTravelAgencyInvoiceRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0)
                TravelAgencyInvoiceLst = new ObservableCollection<GetTravelAgencyInvoiceResult>(_rp.wLst);
            else
                TravelAgencyInvoiceLst = new ObservableCollection<GetTravelAgencyInvoiceResult>();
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
                    var _rt = new ActionBookingHotelRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bNonceToken = __nonceGuid,
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };

                    _rt.pBookingResult = this.SetBookingResult(BookingHotelResult.wBookingStatus, pUpdBy);
                    _rt.pBookingHotelResult = this.SetBookingHotelResult(BookingHotelResult.wBookingStatus, pUpdBy);

                    //datime 转string 转到WCF 解决时区
                    _rt.pBookingResult.wCancelDate = _rt.pBookingResult.wCancelDt?.ToString(ConstantString.STR_DATETIME);
                    _rt.pBookingResult.wDepositDebitDate = _rt.pBookingResult.wDepositDebitDt.ToString(ConstantString.STR_DATE);
                    _rt.pBookingResult.wCancelDebitDate = _rt.pBookingResult.wCancelDebitDt?.ToString(ConstantString.STR_DATE);
                    _rt.pBookingResult.wDebitDate = _rt.pBookingResult.wDebitDt.ToString(ConstantString.STR_DATE);
                    _rt.pBookingResult.wExpDateTime = _rt.pBookingResult.wExpDt.ToString(ConstantString.STR_DATETIME);
                    _rt.pBookingHotelResult.wStartDt = _rt.pBookingHotelResult.wStartDate.ToString(ConstantString.STR_DATE);
                    _rt.pBookingHotelResult.wEndDt = _rt.pBookingHotelResult.wEndDate.ToString(ConstantString.STR_DATE);

                    var _rp = await Task.Run(() => __repository.ActionBookingHotel(_rt, ParamIn.bActionType));
                    if (_rp.msg == "Booking Already Exists") {
                        ShowMessage(DialogType.Error, Lang.msg_BookingAlreadyCreatedForThisRequest);
                    } else if (_rp.msg != "OK") {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Hotel", ParamIn.bActionType.ToString(), _rp.msg));
                    } else {
                        hasError = false;

                        var pBookingHotelRid = _rp.pHotelBookingRid;
                        var pBookingRid = _rp.pBookingRid;
                        if (pBookingHotelRid > 0) {
                            IsInitState = true;

                            await this.LoadData(pBookingRid.Value);

                            await this.UpdateBookingData();
                            this.UpdateBookingHotelData();

                            IsVisAddMode = Visibility.Visible;
                            TaskSheetLstRt.pRelatedRid = BookingHotelResult.wBookingRid;
                            TaskSheetLstRt.pRelatedType = "eBooking";

                            this.KeepOldBookingResult();

                            ParamIn.bActionType = ActionType.UPDATE;

                            if (IsUseAgentHotel)
                                Set_CommandEnable(CommandLst.PrintCommand, true);

                            ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);

                            this.IsInitState = false;
                            this.IsDirty = false;
                        }
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Hotel", ParamIn.bActionType.ToString(), e.Message));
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
                wBookingType = "HOTEL",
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
                wUseTravelPkg = 'N',
                wTravePkgRid = 0,
                wEventCodeRid = 0,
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

            _bookingResult.wDepositDebitDate = _bookingResult.wDepositDebitDt.ToString(ConstantString.STR_DATE);

            return _bookingResult;
        }

        private GetBookingHotelResult SetBookingHotelResult(string pBookingStatus, long pUpdBy) {
            return new GetBookingHotelResult() {
                RowID = BookingHotelResult.RowID,
                wBookingRid = BookingHotelResult.wBookingRid,
                wRequestRid = BookingHotelResult.wRequestRid,
                wUseTravelAgency = IsUseTravelAgency ? 'Y' : 'N',
                wTravelAgencyRid = IsUseTravelAgency ? TravelAgencyRid : -1,
                wIsAgentHotel = IsUseAgentHotel ? 'Y' : 'N',
                wRoomInProgress = BookingHotelResult.wRoomInProgress,
                wRoomCompleted = BookingHotelResult.wRoomCompleted,
                wRoomNotArrange = BookingHotelResult.wRoomNotArrange,
                wRoomCancelled = BookingHotelResult.wRoomCancelled,
                wRegion = (SelectedRegion?.Key).IsNull(string.Empty),
                wStartDate = StartDate,
                wEndDate = EndDate,
                wDayOfStay = (int)EndDate.Subtract(StartDate).TotalDays,
                wQuantity = Quantity.GetValueOrDefault(),
                wBedType = BedType.IsNull(string.Empty),
                wPaymentMethod = PaymentMethod,
                wReceiptNo = BookingHotelResult.wReceiptNo.IsNull(string.Empty),
                wRemark = BookingHotelResult.wRemark.IsNull(string.Empty),
                wSeqNo = BookingHotelResult.wSeqNo,
                wCounterRid = LoginInfo.wServiceCounterRid,
                wBookingStatus = pBookingStatus,
                wCrtBy = BookingHotelResult.RowID > 0 ? BookingHotelResult.wCrtBy : pUpdBy,
                wCrtDt = BookingHotelResult.RowID > 0 ? BookingHotelResult.wCrtDt : RollsMary.Share.Utils.Now,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
                wStatus = 'A',
                wDeptRespRoomRid = this.__wDeptResponseRoomRid // 酒店部門訂房eDeptRespRoom.RowID #2018-11-23
            };
        }
        #endregion

        #region Copy Booking
        private void CopyBooking(object pRecord) {
            if (BookingResult.RowID <= 0 || BookingHotelResult.wBookingRid <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingFirst);
            } else {
                Before_CloseCommand();
                base.Run_CloseCommand();

                var actionBooking = new ActionBookingHotelRt() { bIp = LoginInfo.wCurrentIp };
                actionBooking.pBookingResult = SetBookingResult("P", 0);
                actionBooking.pBookingHotelResult = SetBookingHotelResult("P", 0);

                var _param = new ModelBase() {
                    bRowID = ParamIn.bRowID,
                    bData = actionBooking,
                    bActionType = ActionType.COPY,
                    bFunctionCd = ViewModelCode.HOTELBOOKINGDTL
                };
                CreatePopup(typeof(HotelBookingDtlView), string.Empty, _param, true, _param.bActionType);
            }
        }
        #endregion

        #region Booking Room
        private async void AddBookingRoom(object pRecord) {
            if (BookingHotelResult.RowID <= 0) {
                MessageBox.Show(Lang.msg_saveHotelBookingFirst);
            } else {
                var _result = new GetBookingRoomByBookingRidResult {
                    wRequestRid = BookingHotelResult.wRequestRid,
                    wHotelBookingRid = BookingHotelResult.RowID,
                    wHotelName = (ParamIn.bData as GetHotelBookingRequestResult)?.wHotelCodeSCV
                };
                var _param = new ModelBase() {
                    bRowID = BookingHotelResult.RowID,
                    bData = _result,
                    bActionType = ActionType.INSERT,
                    bFunctionCd = ViewModelCode.ROOMBOOKINGDETAILS
                };
                CreatePopup(typeof(RoomBookingDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                await this.LoadData(BookingHotelResult.wBookingRid, BookingHotelResult.RowID);
            }
        }

        private async void EditBookingRoom(GetBookingRoomByBookingHotelRidResult result) {
            ModelBase _param = new ModelBase() {
                bRowID = result.RowID,
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.HOTELBOOKINGDTL
            };
            CreatePopup(typeof(RoomBookingDtlView), string.Empty, _param, true, ActionType.UPDATE);

            await this.LoadData(BookingHotelResult.wBookingRid, BookingHotelResult.RowID);
        }
        #endregion

        #region Travel Agency Invoice
        private async void AddTravelAgencyInvoice() {
            if (BookingHotelResult.RowID <= 0) {
                MessageBox.Show(Lang.msg_saveHotelBookingFirst);
            } else {
                var _result = new GetTravelAgencyInvoiceResult() {
                    wDayOfStay = DayOfStay,
                    wStartDate = StartDate,
                    wEndDate = EndDate,
                    wHotelBookingRid = BookingHotelResult.RowID,
                    wBookingRid = BookingHotelResult.wBookingRid,
                    wNumberOfRoom = Quantity.GetValueOrDefault(),
                    wRefNo = BookingHotelResult.wRefNo,
                    wBedType = BedType,
                    wTravelAgencyRid = TravelAgencyRid,
                    wStatus = 'A',
                    wAgentCode = UcStrCounterAndAccountVM.wAccountRequested,
                    wAgentCode_Display = BookingHotelResult.wAgentCode_Display,
                    wRegion = (SelectedRegion?.Key).IsNull(string.Empty),
                    wRemark = BookingHotelResult.wRemark
                };
                var _param = new ModelBase() {
                    bRowID = -1,
                    bData = _result,
                    bActionType = ActionType.INSERT,
                    bFunctionCd = ViewModelCode.TRAVELAGENCYINVOICEDTL
                };
                CreatePopup(typeof(TravelAgencyInvoiceDtlView), string.Empty, _param, true, ActionType.INSERT);

                await this.LoadData(BookingHotelResult.wBookingRid, BookingHotelResult.RowID);
            }
        }

        private async void EditTravelAgencyInvoice(GetTravelAgencyInvoiceResult result) {
            ModelBase _param = new ModelBase() {
                bRowID = result.RowID,
                bData = result,
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.TRAVELAGENCYINVOICEDTL
            };
            CreatePopup(typeof(TravelAgencyInvoiceDtlView), string.Empty, _param, true, ActionType.UPDATE);

            await this.LoadData(BookingHotelResult.wBookingRid, BookingHotelResult.RowID);

        }

        private void RemoveTravelAgencyInvoice(GetTravelAgencyInvoiceResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result }, ViewModelCode.TRAVELAGENCYINVOICELST);
            }
        }

        private async void OnDeleteTravelAgencyInvoice(GetTravelAgencyInvoiceResult result) {
            // Check經手人，如果沒有，提示經手人錯誤
            long _wUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
            if (_wUpdBy <= 0) {
                ShowMessage(DialogType.Warning, Lang.global_msgMissActionCode);
            } else {
                try {
                    this.IsBusy = true;

                    var _result = new SetTravelAgencyInvoiceResult {
                        RowID = result.RowID,
                        wStatus = 'T',
                        wUpdDt = RollsMary.Share.Utils.Now,
                        wUpdBy = _wUpdBy,
                    };

                    var _rt = new SetTravelAgencyInvoiceRt {
                        pLst = new[] { _result },
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };

                    var _rp = await Task.Run(() => __repository.SetTravelAgencyInvoice(_rt, ActionType.DELETE));
                    if (_rp.msg != "OK") {
                        ShowMessage(DialogType.Information, string.Format("{0} {1} - {2}", Lang.typeTRAVELAGENCYINVOICEDTL_Core, ActionType.DELETE, Lang.global_msgOperateSettleDeleted));
                    } else {
                        this.LoadTravelAgencyInvoicDataCallback(await Task.Run(() => this.LoadTravelAgencyInvoicData(BookingHotelResult.RowID)));
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", Lang.typeTRAVELAGENCYINVOICEDTL_Core, e.Message));
                } finally {
                    this.IsBusy = false;
                }
            }
        }
        #endregion

        #region PRIVATE FUNCTIONS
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
        private void CalculateDayOfStay(DateTime pCheckIn, DateTime pCheckOut) {
            int totalDays = 0;
            if (EndDate != DateTime.MinValue && StartDate != DateTime.MinValue && pCheckIn.Date != pCheckOut.Date) {
                TimeSpan ts = pCheckOut.Date - pCheckIn.Date;
                totalDays = (int)Math.Ceiling(ts.TotalDays);
                DayOfStay = (totalDays < 0 ? 0 : totalDays);
            } else {
                DayOfStay = 0;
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
                BookingResult.wDepositAmt);
            UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = string.Empty;
            UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = string.Empty;

            UcDebitDateVM.wDebitDate = BookingResult.wDebitDt;
            UcDebitDateVM.wExpenseDateTime = BookingResult.wExpDateTime.TryParse<DateTime>(BookingResult.wExpDt);
        }

        private void UpdateBookingHotelData() {
            BedType = BookingHotelResult.wBedType;
            PaymentMethod = BookingHotelResult.wPaymentMethod;
            StartDate = BookingHotelResult.wStartDate;
            EndDate = BookingHotelResult.wEndDate;
            Quantity = BookingHotelResult.wQuantity;
            TravelAgencyRid = BookingHotelResult.wTravelAgencyRid;
            IsUseAgentHotel = BookingHotelResult.wIsAgentHotel == 'Y';
            IsUseTravelAgency = BookingHotelResult.wUseTravelAgency == 'Y';
            SelectedRegion = RegionLst.FirstOrDefault(item => item.Key == BookingHotelResult.wRegion);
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

        private void UpdateBookingHotelByCopy(GetBookingHotelResult pBookingHotelResult) {
            PaymentMethod = pBookingHotelResult.wPaymentMethod;
            BookingHotelResult.wPaymentMethod = pBookingHotelResult.wPaymentMethod;
            TravelAgencyRid = pBookingHotelResult.wTravelAgencyRid;
            IsUseAgentHotel = pBookingHotelResult.wIsAgentHotel == 'Y';
            IsUseTravelAgency = pBookingHotelResult.wUseTravelAgency == 'Y';
            Quantity = pBookingHotelResult.wQuantity;
            StartDate = pBookingHotelResult.wStartDate;
            EndDate = pBookingHotelResult.wEndDate;
            BedType = pBookingHotelResult.wBedType;
            BookingHotelResult.wRemark = pBookingHotelResult.wRemark;
            SelectedRegion = RegionLst?.FirstOrDefault(item => item.Key == pBookingHotelResult.wRegion);
        }


        private void LockUnLockFields(string pBookingStatus) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            if (ParamIn.bActionType == ActionType.UPDATE)
                this.SetCopyButtonVisible();

            if (pBookingStatus == "P") { // In progress
                UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = true; //Debit Service Counter
                UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true; //Service Counter Requested
                UcStrCounterAndAccountVM.IsAccReqEnable = true; //Account Requested
                UcStrCounterAndAccountVM.IsClientReqEnable = true; //Requested Agent
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = this.PaymentMethod != "PR";  //Debit Account
                UcStrCounterAndAccountVM.IsDebitClientEnable = true; //Debit Agent

                UcStrCounterAndAccountVM.IsAsstBookerEnable = true; //Assistant Booker
                UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true; //Assistant Booker Phone
                UcStrCounterAndAccountVM.IsDeptReqEnable = true; //Department Requested
                UcStrCounterAndAccountVM.IsStaffReqEnable = true; //Staff Requested
                UcStrCounterAndAccountVM.IsOwnerEnable = true;     //Account Owner/Authorizer

                //Debit Date
                UcDebitDateVM.IsCancelVisible = false;
                UcDebitDateVM.IsCancelDebitVisible = false;
                UcDebitDateVM.IsDebitDateEnable = true;
                IsPaymentMethodEnabled = (this.SelectedProgram?.Key).TryParse<long>() <= 0;
                IsProgramIDEnabled = true;

            } else if (pBookingStatus == "C") { // Completed
                                                //Service Counter &Account: Lock the Debit Service Counter, Requested Account, Requested Agent, Debit Account and Debit Agent
                                                //Request Details: Lock all items
                                                //Request Hotel: Lock the Quantity Assigned

                //Service Counter and Account Fields
                //UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false; //Debit Service Counter
                //UcStrCounterAndAccountVM.IsAccReqEnable = false; //Account Requested
                //UcStrCounterAndAccountVM.IsClientReqEnable = false; //Requested Agent
                //UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false; //Debit Account
                //UcStrCounterAndAccountVM.IsDebitClientEnable = false; //Debit Agent

                UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false; //Debit Service Counter
                UcStrCounterAndAccountVM.IsAccReqEnable = true; //Account Requested
                UcStrCounterAndAccountVM.IsClientReqEnable = true; //Requested Agent
                                                                   //UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = true; //Debit Account
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false; //Debit Agent

                UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true; //Service Counter Requested
                UcStrCounterAndAccountVM.IsAsstBookerEnable = true; //Assistant Booker
                UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true; //Assistant Booker Phone
                UcStrCounterAndAccountVM.IsDeptReqEnable = true; //Department Requested
                UcStrCounterAndAccountVM.IsStaffReqEnable = true; //Staff Requested
                UcStrCounterAndAccountVM.IsOwnerEnable = true;     //Account Owner/Authorizer

                //Debit Date
                UcDebitDateVM.IsCancelVisible = false;
                UcDebitDateVM.IsCancelDebitVisible = false;
                UcDebitDateVM.IsDebitDateEnable = false;
                UcDebitDateVM.IsEnable = false;
                IsProcessEnable = false;
                IsPaymentMethodEnabled = (this.SelectedProgram?.Key).TryParse<long>() <= 0;
                IsProgramIDEnabled = false;
            } else if (pBookingStatus == "CL") { // Cancelled
                                                 //Service Counter & Account: Lock all the columns except Requested Service Counter, Requested Department, Requested User, Assistant Booker and Assistant Booker Phone
                                                 //Request Details: Lock all items.The Cancel Date and Cancel Reason should be displayed.
                                                 //Request Hotel: Lock the Quantity Assigned

                UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true; //Service Counter Requested
                UcStrCounterAndAccountVM.IsDeptReqEnable = true; //Department Requested
                UcStrCounterAndAccountVM.IsClientReqEnable = true; //Requested Agent
                UcStrCounterAndAccountVM.IsAsstBookerEnable = true; //Assistant Booker
                UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true; //Assistant Booker Phone
                UcStrCounterAndAccountVM.IsOwnerEnable = true; //Account Owner/Authorizer

                UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false; //Debit Service Counter
                UcStrCounterAndAccountVM.IsAccReqEnable = false; //Account Requested
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false; //Debit Account
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false; //Debit Agent
                UcStrCounterAndAccountVM.IsStaffReqEnable = true; //Staff Requested

                //Debit Date
                UcDebitDateVM.IsCancelVisible = false;
                UcDebitDateVM.IsCancelDebitVisible = false;
                UcDebitDateVM.IsDebitDateEnable = false;
                IsProcessEnable = false;
                IsPaymentMethodEnabled = (this.SelectedProgram?.Key).TryParse<long>() <= 0;
                IsProgramIDEnabled = false;
            } else if (pBookingStatus == "PC") { // Partially Completed
                                                 //Service Counter &Account: Lock the Debit Service Counter, Requested Account, Requested Agent, Debit Account and Debit Agent
                                                 //Request Details: Lock all items
                                                 //Request Hotel: unlock the Quantity Assigned. However, if the quantity is amended to less than the completed room booking record. Then, an error message should pop up say that “The quantity should set more than (e.g. 1).

                //Service Counter and Account Fields
                UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false; //Debit Service Counter
                UcStrCounterAndAccountVM.IsAccReqEnable = false; //Account Requested
                UcStrCounterAndAccountVM.IsClientReqEnable = false; //Requested Agent
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false; //Debit Account
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false; //Debit Agent

                UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true; //Service Counter Requested
                UcStrCounterAndAccountVM.IsAsstBookerEnable = true; //Assistant Booker
                UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true; //Assistant Booker Phone
                UcStrCounterAndAccountVM.IsDeptReqEnable = true; //Department Requested
                UcStrCounterAndAccountVM.IsStaffReqEnable = true; //Staff Requested
                UcStrCounterAndAccountVM.IsOwnerEnable = true;     //Account Owner/Authorizer

                //Debit Date
                UcDebitDateVM.IsCancelVisible = false;
                UcDebitDateVM.IsCancelDebitVisible = false;
                UcDebitDateVM.IsDebitDateEnable = false;
                IsProcessEnable = false;
                IsPaymentMethodEnabled = (this.SelectedProgram?.Key).TryParse<long>() <= 0;
                IsProgramIDEnabled = false;
            } else if (pBookingStatus == "PU") { // Partially Completed
                                                 //Service Counter &Account: Lock the Debit Service Counter, Requested Account, Requested Agent, Debit Account and Debit Agent
                                                 //Request Details: Lock all items
                                                 //Request Hotel: unlock the Quantity Assigned. However, if the quantity is amended to less than the completed room booking record. Then, an error message should pop up say that “The quantity should set more than (e.g.  1).

                //Service Counter and Account Fields
                UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false; //Debit Service Counter
                UcStrCounterAndAccountVM.IsAccReqEnable = false; //Account Requested
                UcStrCounterAndAccountVM.IsClientReqEnable = false; //Requested Agent
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false; //Debit Account
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false; //Debit Agent

                UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true; //Service Counter Requested
                UcStrCounterAndAccountVM.IsAsstBookerEnable = true; //Assistant Booker
                UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true; //Assistant Booker Phone
                UcStrCounterAndAccountVM.IsDeptReqEnable = true; //Department Requested
                UcStrCounterAndAccountVM.IsStaffReqEnable = true; //Staff Requested
                UcStrCounterAndAccountVM.IsOwnerEnable = true;     //Account Owner/Authorizer

                //Debit Date
                UcDebitDateVM.IsCancelVisible = false;
                UcDebitDateVM.IsCancelDebitVisible = false;
                UcDebitDateVM.IsDebitDateEnable = false;
                IsProcessEnable = false;
                IsPaymentMethodEnabled = (this.SelectedProgram?.Key).TryParse<long>() <= 0;
                IsProgramIDEnabled = false;
                //} else if (status != null && status.Key.ToLower().Equals("uq")) { // Unqualified
            } else if (pBookingStatus == "UQ") { // Unqualified
                                                 //All the same as Cancelled Status.However, there would be no Cancel Date and Cancel Reason.
                UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true; //Service Counter Requested
                UcStrCounterAndAccountVM.IsDeptReqEnable = true; //Department Requested
                UcStrCounterAndAccountVM.IsClientReqEnable = true; //Requested Agent
                UcStrCounterAndAccountVM.IsAsstBookerEnable = true; //Assistant Booker
                UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true; //Assistant Booker Phone
                UcStrCounterAndAccountVM.IsOwnerEnable = true;     //Account Owner/Authorizer

                UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false; //Debit Service Counter
                UcStrCounterAndAccountVM.IsAccReqEnable = false; //Account Requested
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false; //Debit Account
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false; //Debit Agent
                UcStrCounterAndAccountVM.IsStaffReqEnable = true; //Staff Requested

                //Debit Date
                UcDebitDateVM.IsCancelVisible = false;
                UcDebitDateVM.IsCancelDebitVisible = false;
                UcDebitDateVM.IsDebitDateEnable = false;
                IsProcessEnable = false;
                IsPaymentMethodEnabled = (this.SelectedProgram?.Key).TryParse<long>() <= 0;
                IsProgramIDEnabled = false;
            }
        }

        private void KeepOldBookingResult() {
            __oldBookingResult = (GetBookingResult)RollsMary.Share.Utils.CloneObject(BookingResult);
            __oldBookingHotelResult = (GetBookingHotelByBookingRidResult)RollsMary.Share.Utils.CloneObject(BookingHotelResult);
            __oldBookingHotelResult.wPaymentMethod = PaymentMethod;
            __oldBookingHotelResult.wDayOfStay = DayOfStay;
            __oldBookingHotelResult.wBedType = BedType;
            __oldBookingHotelResult.wRemark = BookingHotelResult.wRemark;

            UcStrCounterAndAccountVM.SetOldObject();
        }

        #endregion

        #region Validate Or Compare
        private bool BeforeSaveBookingHotelResult() {
            if (string.IsNullOrWhiteSpace(SelectedRegion?.Key)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelBooking, " " + Lang.wRegion)));
                return false;
            }
            if (string.IsNullOrWhiteSpace(PaymentMethod)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.msgPaymentMethodError));
                return false;
            } else if (StartDate <= DateTime.MinValue) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelBooking, " " + Lang.wCheckInDate)));
                return false;
            } else if (EndDate <= DateTime.MinValue) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelBooking, " " + Lang.wCheckOutDate)));
                return false;
            } else if (!(Quantity > 0)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelBooking, " " + Lang.wQuantity)));
                return false;
            } else if (DayOfStay < 1) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelBooking, " " + Lang.wDayOfStay)));
                return false;
            }
            if ((StartDate != null && StartDate.ToString("yyyy-MM-dd") != "0001-01-01") || (EndDate != null && StartDate.ToString("yyyy-MM-dd") != "0001-01-01")) {
                if (DayOfStay < 1) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelBooking, " " + Lang.wDayOfStay)));
                    return false;
                }
            }
            if (PaymentMethod == "PR" && BookingResult.wProgramCentreRid <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelBooking, " " + Lang.wProgramID)));
                return false;
            }

            if (this.PaymentMethod == "PR" && UcStrCounterAndAccountVM.UcAgentVM1.AgentData?.wAgentCode_Old != this.PRDebitAgentCode) {
                ShowMessage(DialogType.Caution, Lang.msgProgramPayDebitAgentError);
                return false;
            }

            return true;
        }

        private bool BeforeSaveBookingResult() {
            if (!ValidateAutoComplete()) return false;

            if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDebitStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelBooking, " " + Lang.wDebitServiceCounter)));
                return false;
            } else if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wReqStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelBooking, " " + Lang.wStrCntRequestedForBooking)));
                return false;
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelBooking, " " + Lang.wAccountRequest)));
                return false;
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelBooking, " " + Lang.wDebitAccount)));
                return false;
            }
            if (BookingHotelResult.wBookingStatus == "C") {
                if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wCoordinator))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelBooking, " " + Lang.wCoordinator)));
                    return false;
                } else if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wUser))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelBooking, " " + Lang.wUser)));
                    return false;
                }
            }
            if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDepartmentRequested))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelBooking, " " + Lang.wDepReqForBooking)));
                return false;
            } else if (UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>() <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelBooking, " " + Lang.wDebitServiceCounter)));
                return false;
            } else if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDebitAccount)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelBooking, " " + Lang.wDebitAccount)));
                return false;
            } else if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDepartmentRequested)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelBooking, " " + Lang.wDepReqForBooking)));
                return false;
            }
            if (BookingHotelResult.wBookingStatus == "C" && (PaymentMethod == "GC" || PaymentMethod == "RC0") && UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelBooking, " " + Lang.wStaffReqForBooking)));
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
        #endregion
    }
}