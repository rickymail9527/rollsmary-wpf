using CRM.Booking.BookingReceipt;
using CRM.Booking.BookingService;
using CRM.Booking.Helper;
using CRM.Booking.Provider;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Share.ShareService;
using CRM.Share.ViewModel.UserControls;
using GalaSoft.MvvmLight.Command;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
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
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucStrCounterAndAccountVM != null) {
                __ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged -= UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                __ucStrCounterAndAccountVM.Cleanup();
            }
            if (__ucDebitDateVM != null) {
                __ucDebitDateVM.PropertyChanged -= UcDebitDateVM_PropertyChanged;
                __ucDebitDateVM.Cleanup();
            }
            if (UcTaskSheetLstVM != null) {
                UcTaskSheetLstVM.PropertyChanged -= UcTaskSheetLstViewModel_PropertyChanged;
                UcTaskSheetLstVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<HotelBookingDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private ActionBookingHotelRt __actionBookingHotelDataCopy;
        private IBookingRepository __repository;
        private ObservableCollection<Option> __statusList;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private SetBookingResult __oldSetBookingResult;
        private GetBookingHotelByBookingRidResult __oldBookingHotelResult;
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        private UcDebitDateViewModel __ucDebitDateVM;
        public UcDebitDateViewModel UCDebitDateVM {
            get {
                //Load when using control
                if (__ucDebitDateVM == null) {
                    __ucDebitDateVM = new UcDebitDateViewModel();
                    __ucDebitDateVM.PropertyChanged += UcDebitDateVM_PropertyChanged;
                }
                return __ucDebitDateVM;
            }
        }

        private UcStrCounterAndAccountViewModel __ucStrCounterAndAccountVM;
        public UcStrCounterAndAccountViewModel UcStrCounterAndAccountVM {
            get {
                //Load when using control
                if (__ucStrCounterAndAccountVM == null) {
                    __ucStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Visible, false, false) { IsShowDepositAmt = false };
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

        private RegionSuggestionProvider __regionSuggestionProvider;
        public RegionSuggestionProvider RegionSuggestionProvider {
            get { return __regionSuggestionProvider; }
            private set { Set(() => RegionSuggestionProvider, ref __regionSuggestionProvider, value); }
        }

        private bool __isCancelDateTimeVisible;
        public bool IsCancelDateTimeVisible {
            get { return __isCancelDateTimeVisible; }
            set { Set(() => IsCancelDateTimeVisible, ref __isCancelDateTimeVisible, value); }
        }

        private bool __isEnableBookingCommand = true;
        public bool IsEnableBookingCommand {
            get { return __isEnableBookingCommand; }
            set { Set(() => IsEnableBookingCommand, ref __isEnableBookingCommand, value); }
        }

        private bool __isEnableBookingDetails = true;
        public bool IsEnableBookingDetails {
            get { return __isEnableBookingDetails; }
            set { Set(() => IsEnableBookingDetails, ref __isEnableBookingDetails, value); }
        }

        private bool __isEnableCancelDateTime = true;
        public bool IsEnableCancelDateTime {
            get { return __isEnableCancelDateTime; }
            set { Set(() => IsEnableCancelDateTime, ref __isEnableCancelDateTime, value); }
        }

        private bool __isEnableHotelBooking;
        public bool IsEnableHotelBooking {
            get { return __isEnableHotelBooking; }
            set { Set(() => IsEnableHotelBooking, ref __isEnableHotelBooking, value); }
        }

        private bool __isEnableRoomBookingDetailsResult = true;
        public bool IsEnableRoomBookingDetailsResult {
            get { return __isEnableRoomBookingDetailsResult; }
            set { Set(() => IsEnableRoomBookingDetailsResult, ref __isEnableRoomBookingDetailsResult, value); }
        }

        private bool __isEnableUCDebitDateVM = true;
        public bool IsEnableUCDebitDateVM {
            get { return __isEnableUCDebitDateVM; }
            set { Set(() => IsEnableUCDebitDateVM, ref __isEnableUCDebitDateVM, value); }
        }

        private bool __isLockPage;
        public bool IsLockPage {
            get { return __isLockPage; }
            set { Set(() => IsLockPage, ref __isLockPage, value); }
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

        private DateTime __startDate = DateTime.Now.Date;
        public DateTime StartDate {
            get { return __startDate; }
            set {
                Set(() => StartDate, ref __startDate, value);
                CalculateDayOfStay(StartDate.Date, EndDate.Date);
            }
        }

        private DateTime __endDate = DateTime.Now.Date.AddDays(1);
        public DateTime EndDate {
            get { return __endDate; }
            set {
                Set(() => EndDate, ref __endDate, value);
                CalculateDayOfStay(StartDate.Date, EndDate.Date);
            }
        }

        private GetBookingHotelByBookingRidResult __bookingHotelResult;
        public GetBookingHotelByBookingRidResult BookingHotelResult {
            get { return __bookingHotelResult; }
            set { Set(() => BookingHotelResult, ref __bookingHotelResult, value); }
        }

        private GetBookingResult __bookingResultData;
        public GetBookingResult BookingResultData {
            get { return __bookingResultData; }
            set { Set(() => BookingResultData, ref __bookingResultData, value); }
        }

        private GetTaskSheetLst_Base_ShareRt __taskSheetLstRt;
        public GetTaskSheetLst_Base_ShareRt TaskSheetLstRt {
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstVM.TaskSheetLstRt); }
        }

        private int __dayOfStay = 1;
        public int DayOfStay {
            get { return __dayOfStay; }
            set { Set(() => DayOfStay, ref __dayOfStay, value); }
        }

        private int __travelAgent;
        public int TravelAgent {
            get { return __travelAgent; }
            set {
                Set(() => TravelAgent, ref __travelAgent, value);
            }
        }

        private int? __quantity;
        public int? Quantity {
            get { return __quantity; }
            set { Set(() => Quantity, ref __quantity, value < 0 ? 0 : value); }
        }

        private ObservableCollection<Option> __bedTypeLst;
        public ObservableCollection<Option> BedTypeLst {
            get { return __bedTypeLst; }
            set { Set(() => BedTypeLst, ref __bedTypeLst, value); }
        }

        private ObservableCollection<Option> __regionLst;
        public ObservableCollection<Option> RegionLst {
            get { return __regionLst; }
            set {
                Set(() => RegionLst, ref __regionLst, value);
                this.RegionSuggestionProvider = new RegionSuggestionProvider(value);
            }
        }

        private ObservableCollection<Option> __travelAgencyLst;
        public ObservableCollection<Option> TravelAgencyLst {
            get { return __travelAgencyLst; }
            set { Set(() => TravelAgencyLst, ref __travelAgencyLst, value); }
        }

        private long __bookingRid;
        public long BookingRid {
            get { return __bookingRid; }
            set { Set(() => BookingRid, ref __bookingRid, value); }
        }

        private long __hotelBookingRid;
        public long BookingHotelRid {
            get { return __hotelBookingRid; }
            set { Set(() => BookingHotelRid, ref __hotelBookingRid, value); }
        }

        private long __hotelRequestRid;
        public long HotelRequestRid {
            get { return __hotelRequestRid; }
            set { Set(() => HotelRequestRid, ref __hotelRequestRid, value); }
        }

        private long __rowID;
        public long RowID {
            get { return __rowID; }
            set { Set(() => RowID, ref __rowID, value); }
        }

        private long __travelAgencyRid;
        public long TravelAgencyRid {
            get { return __travelAgencyRid; }
            set { Set(() => TravelAgencyRid, ref __travelAgencyRid, value); }
        }

        private ObservableCollection<GetRoomBookingLstByHotelRidResult> __roomBookingDetailsResult;
        public ObservableCollection<GetRoomBookingLstByHotelRidResult> RoomBookingDetailsResult {
            get { return __roomBookingDetailsResult ?? (__roomBookingDetailsResult = new ObservableCollection<GetRoomBookingLstByHotelRidResult>()); }
            set {
                if (Set(() => RoomBookingDetailsResult, ref __roomBookingDetailsResult, value) && value != null) {
                    //刷新地区，地区是否可用
                    value.CollectionChanged += (sender, e) => this.RaisePropertyChanged("IsRegionEnable");
                    this.RaisePropertyChanged("IsRegionEnable");
                }
            }
        }

        private ObservableCollection<GetTravelAgencyInvoiceResult> __TravelAgencyInvoiceResult;
        public ObservableCollection<GetTravelAgencyInvoiceResult> TravelAgencyInvoiceResult {
            get { return __TravelAgencyInvoiceResult; }
            set { Set(() => TravelAgencyInvoiceResult, ref __TravelAgencyInvoiceResult, value); }
        }

        private ObservableCollection<Option> __paymentMethodLst;
        public ObservableCollection<Option> PaymentMethodLst {
            get { return __paymentMethodLst; }
            set { Set(() => PaymentMethodLst, ref __paymentMethodLst, value); }
        }

        private Option __selectedRegion;
        public Option SelectedRegion {
            get { return __selectedRegion; }
            set {
                Set(() => SelectedRegion, ref __selectedRegion, value);
                Region = value != null ? value.Key : string.Empty;
            }
        }

        private string __bedType;
        public string BedType {
            get { return __bedType; }
            set { Set(() => BedType, ref __bedType, value); }
        }

        private string __hotelBookingNo;
        public string HotelBookingNo {
            get { return __hotelBookingNo; }
            set { Set(() => HotelBookingNo, ref __hotelBookingNo, value); }
        }

        private string __paymentMethod;
        public string PaymentMethod {
            get { return __paymentMethod; }
            set { Set(() => PaymentMethod, ref __paymentMethod, value); }
        }

        private string __region;
        public string Region {
            get { return __region; }
            set { Set(() => Region, ref __region, value); }
        }

        private string __statusName;
        public string StatusName {
            get { return __statusName; }
            set { Set(() => StatusName, ref __statusName, value); }
        }

        private string __wStatus;
        public string Status {
            get { return __wStatus; }
            set {
                Set(() => Status, ref __wStatus, value);
                DisplayStatus(value);
            }
        }

        private string __regionName;
        public string RegionName {
            get { return __regionName; }
            set { Set(() => RegionName, ref __regionName, value); }
        }

        private Visibility __IsVisAddMode;
        public Visibility IsVisAddMode {
            get { return __IsVisAddMode; }
            set { Set(() => IsVisAddMode, ref __IsVisAddMode, value); }
        }

        private Visibility __isShowCopy;
        public Visibility IsShowCopy {
            get { return __isShowCopy; }
            set { Set(() => IsShowCopy, ref __isShowCopy, value); }
        }

        //DELEGATE（当控件未被锁定，且房间资料没有选择可用酒店时，地区可选择）
        public bool IsRegionEnable => this.IsProcessEnable && (this.RoomBookingDetailsResult?.All(item => item.wHotelRid <= 0) ?? true);
        #endregion PROPERTY

        #region ICOMMAND
        private ICommand __editRoomRoomBookingRecord;
        public ICommand editRoomRoomBookingRecord {
            get { return __editRoomRoomBookingRecord ?? (__editRoomRoomBookingRecord = new RelayCommand<object>((param) => EditRoomRoomBookingRecord(param))); }
        }

        private ICommand __editTravelAgencyInvoicRecord;
        public ICommand editTravelAgencyInvoicRecord {
            get { return __editTravelAgencyInvoicRecord ?? (__editTravelAgencyInvoicRecord = new RelayCommand<object>((param) => EditTravelAgencyInvoicRecord(param))); }
        }

        private ICommand __removeTravelAgency;
        public ICommand removeTravelAgency {
            get { return __removeTravelAgency ?? (__removeTravelAgency = new RelayCommand<object>((param) => RemoveTravelAgency(param))); }
        }

        private ICommand __roomBookingCommand;
        public ICommand roomBookingCommand {
            get { return __roomBookingCommand ?? (__roomBookingCommand = new RelayCommand<object>((param) => RoomBookingCommand(param))); }
        }

        private ICommand __travelAgencyInvoiceCommand;
        public ICommand travelAgencyInvoiceCommand {
            get { return __travelAgencyInvoiceCommand ?? (__travelAgencyInvoiceCommand = new RelayCommand<object>((param) => TravelAgencyInvoiceCommand())); }
        }

        private ICommand __copyOrder;
        public ICommand CopyOrder {
            get { return __copyOrder ?? (__copyOrder = new RelayCommand<object>((param) => CopyOrderDate(param))); }
        }
        #endregion

        #region CONSTRUCTOR
        public HotelBookingDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        public override void Set_ViewModel() {
            //Set ViewModel Setting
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

            if (ParamIn.bActionType == ActionType.INSERT || ParamIn.bActionType == ActionType.COPY) {
                UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
                UcStrCounterAndAccountVM.IsUpdate = false;
                UcStrCounterAndAccountVM.LoadData(false);
                UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

                UcStrCounterAndAccountVM.IsUpdate = false;
            } else {
                UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
                UcStrCounterAndAccountVM.IsUpdate = false;
                UcStrCounterAndAccountVM.LoadData(false);
                UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;
                UcStrCounterAndAccountVM.IsUpdate = false;
                UcStrCounterAndAccountVM.IsEnable = true;
            }

            IsVisAddMode = Visibility.Collapsed;
            IsShowCopy = Visibility.Hidden;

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

            // 新增、查詢派房
            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                BookingHotelResult = new GetBookingHotelByBookingRidResult();
                UcStrCounterAndAccountVM.IsEnable = true;
                UcStrCounterAndAccountVM.IsEditMode = true;
                PaymentMethod = "DA";
                UCDebitDateVM.IsEnable = true;
                UCDebitDateVM.wExpenseDateTime = DateTime.Now;

                if (string.IsNullOrEmpty(Status))
                    DisplayStatus("P");

                UcStrCounterAndAccountVM.wDebitStrCounter = LoginInfo.wServiceCounterRid.ToString();
                // 新增
                if (ParamIn.bRowID <= 0) {
                    HotelRequestRid = -1;
                    IsEnableHotelBooking = true;
                } else { // 派房
                    var _result = ParamIn.bData as GetHotelBookingRequestResult;

                    HotelRequestRid = ParamIn.bRowID;
                    UCDebitDateVM.IsEnable = true;
                    UCDebitDateVM.wExpenseDateTime = DateTime.Now;
                    IsUseTravelAgency = IsUseAgentHotel = _result.wIsAgentHotel == 'Y' ? true : false;

                    await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(
                            LoginInfo.wServiceCounterRid,
                            _result.wReqCounterRid,
                            _result.wAgentCodeIn,
                            _result.wDebitAgentCodeIn,
                            _result.wAsstBooker,
                            _result.wAssBookerTel,
                            _result.wReqCustomerRid.GetValueOrDefault(),
                            _result.wReqDepartment,
                            _result.wReqUserRid.GetValueOrDefault(),
                            _result.wDebitCustomerRid.GetValueOrDefault(),
                            _result.wApprovalAgentCodeIn,
                            _result.wCoordinator,
                            _result.wIsUser,
                            _result.wUser,
                            _result.wAsstBookerEmail,
                            _result.wDeptFollwedCd,
                            _result.wStaffFollwedRid,
                            _result.wStaffTelephone,
                            _result.wOwnerAuthTelephone
                        );
                    KeepOldValues();
                    UcStrCounterAndAccountVM.SetOldObject();

                    StartDate = _result.wStartDate;
                    EndDate = _result.wEndDate;
                    BedType = _result.wBedType;
                    DayOfStay = _result.wDayOfStay;
                    IsUpdatingRegion = true;
                    Quantity = _result.wNumberOfRoom;
                    Region = _result.wRegionCode;
                    if (!string.IsNullOrEmpty(Region) && RegionLst?.Count > 0)
                        SelectedRegion = RegionLst.FirstOrDefault(item => item.Key == Region);
                }
                //新增時 只有「中央客戶訂務部」才默認「接受外館酒店」
                IsUseAgentHotel = SysInfo.mServiceCounter.FirstOrDefault(item => item.RowID == LoginInfo.wServiceCounterRid)?.wCode == "CR";
                KeepOldValues();
            } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                //暂时隐藏
                if (LoginInfo.RoleFunctionList.Any(item => item.wFunctionCd == FunctionCd && item.wActionType == "COPY" && item.wActionType != "MENU")) {
                    IsShowCopy = Visibility.Visible;
                }

                UcStrCounterAndAccountVM.IsEnable = true;

                if ((Status == "P" && BookingHotelResult.wRequestRid < 1) || Status == "C")
                    IsEnableHotelBooking = true;

                LockUnLockFields(this.Status);
                SetBookingRecord();
                KeepOldValues();

                //UC TaskSheetLst
                if (BookingHotelResult.RowID > 0) {
                    IsVisAddMode = Visibility.Visible;
                    TaskSheetLstRt.pRelatedRid = BookingHotelResult.wBookingRid;
                    TaskSheetLstRt.pRelatedType = "eBooking";
                }
            } else if (ParamIn.bActionType.Equals(ActionType.COPY)) {
                BookingHotelResult = new GetBookingHotelByBookingRidResult();
                var _actionBookingHotel = (ParamIn.bData as ActionBookingHotelRt);
                if (_actionBookingHotel != null) {
                    //Load 场馆和户口
                    await LoadBookingDataCopy(_actionBookingHotel.pBookingResult);
                    //Load 预订资料
                    PaymentMethod = _actionBookingHotel.pBookingHotelResult.wPaymentMethod;
                    Region = _actionBookingHotel.pBookingHotelResult.wRegion;
                    if (!string.IsNullOrEmpty(Region) && RegionLst?.Count > 0)
                        SelectedRegion = RegionLst.FirstOrDefault(item => item.Key == Region);

                    TravelAgencyRid = _actionBookingHotel.pBookingHotelResult.wTravelAgencyRid;
                    IsUseAgentHotel = _actionBookingHotel.pBookingHotelResult.wIsAgentHotel == 'Y';
                    IsUseTravelAgency = _actionBookingHotel.pBookingHotelResult.wUseTravelAgency == 'Y';
                    Quantity = _actionBookingHotel.pBookingHotelResult.wQuantity;
                    StartDate = _actionBookingHotel.pBookingHotelResult.wStartDate;
                    EndDate = _actionBookingHotel.pBookingHotelResult.wEndDate;
                    DayOfStay = _actionBookingHotel.pBookingHotelResult.wDayOfStay;
                    BedType = _actionBookingHotel.pBookingHotelResult.wBedType;
                    BookingHotelResult.wRemark = _actionBookingHotel.pBookingHotelResult.wRemark;
                }
                SetBookingRecord();
                KeepOldValues();
                IsEnableBookingDetails = true;
                UcStrCounterAndAccountVM.IsEnable = true;
                UcStrCounterAndAccountVM.IsEditMode = true;
                UCDebitDateVM.IsEnable = true;
                UCDebitDateVM.wDebitDate = DateTime.Now.Date;
                UCDebitDateVM.wExpenseDateTime = DateTime.Now;

                if (string.IsNullOrEmpty(Status))
                    DisplayStatus("P");

                ParamIn.bData = null;
                ParamIn.bActionType = ActionType.INSERT;
            }

            if (ParamIn != null) {
                this.PageActionType = ParamIn.bActionType;
                UcStrCounterAndAccountVM.PageActionType = this.PageActionType;
            }

            base.Preload();

            UcStrCounterAndAccountVM.IsInitState = false;
            this.IsInitState = false;
            this.IsDirty = false;
            this.IsBusy = false;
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

        public override bool Before_SaveCommand() {
            if (!BeforeSaveBookingResult()) {
                return false;
            } else if (!BeforeSaveBookingHotelResult()) {
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            this.DeleteTravelAgencyInvoiceData(pParam.bData as GetTravelAgencyInvoiceResult);
        }

        public override void Run_SaveCommand() {
            try {
                this.IsBusy = true;

                this.SaveBookingHotelDetail();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Hotel Booking", ParamIn.bActionType.ToString(), e.Message));
            } finally {
                base.Run_SaveCommand();

                this.IsBusy = false;
            }
        }

        #region Booking Receipt
        protected override long? BookingRefRid => this.BookingHotelResult?.wBookingRid;

        protected override GetBookingReceiptRt GetBookingReceiptRt() {
            return new GetBookingReceiptRt {
                FunctionCd = this.FunctionCd,
                CustomerName = this.UcStrCounterAndAccountVM.wOwnerName,
                CustomerPhone = this.UcStrCounterAndAccountVM.wOwnerAuthTelephone,
                CreateUsrName = this.BookingHotelResult.wCreatedByCName,  //經手人為建立者
                ReceitNo = this.BookingHotelResult.wRefNo,  //發票單號為eBooking.wRefNo
                CurrencyType = "HKD",
                PayMethod = this.PaymentMethodLst.FirstOrDefault(item => item.Key == this.PaymentMethod)?.Title.Replace($"{this.PaymentMethod} - ", ""),
                Bookings = this.RoomBookingDetailsResult?.Where(room => string.Compare(room.wBookingStatus, "DL", true) != 0).OrderBy(room => room.wBookingSeqNo).Select(room => new BookingRt {
                    BookingRid = this.BookingRefRid,
                    BookingRefNo = string.Format("{0}-{1}", room.wRefNo, room.wBookingSeqNo.ToString("D3")),
                    BookingType = Lang.wHotelRoom,
                    DebitDate = this.UCDebitDateVM.wDebitDate,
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
        #endregion OVERRIDE FUNCTIONS

        #region PROPERTY CHANGED EVENTS
        private void UcDebitDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDebitDateViewModel" + "_" + e.PropertyName);
        }

        private void UcStrCounterAndAccountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcStrCounterAndAccountViewModel" + "_" + e.PropertyName);
        }

        private void UcTaskSheetLstViewModel_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcTravelPackageViewModel" + "_" + e.PropertyName);
        }

        private void UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    TaskSheetLstRt.pRelateAgentCodeIn = UcStrCounterAndAccountVM.UcAgentVM.wAgentCodeIn;
                    break;
            }
        }
        #endregion EVENTS

        #region ASYNC CALLS
        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _travelAgencyLst = null;
                ObservableCollection<Option> _regionLst = null;
                ObservableCollection<Option> _bedTypeLst = null;
                ObservableCollection<Option> _paymentMethodLst = null;
                ObservableCollection<Option> _statusLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _paymentMethodLst = Utils.GetLookupList("PAYMENT_TYPE_HOTEL"),
                        () => _regionLst = Utils.GetLookupList("REGION"),
                        () => _bedTypeLst = Utils.GetLookupList("BED_TYPE"),
                        () => _statusLst = Utils.GetLookupList("HOTEL_BOOKING_STATUS", false, false),
                        () => _travelAgencyLst = this.LoadTravelAgency());
                });

                PaymentMethodLst = _paymentMethodLst;
                RegionLst = _regionLst;
                BedTypeLst = _bedTypeLst;
                TravelAgencyLst = _travelAgencyLst;
                __statusList = _statusLst;

                if (!string.IsNullOrWhiteSpace(LoginInfo.wServiceCounterRegionCd) && RegionLst?.Count > 0 && ParamIn.bActionType.Equals(ActionType.INSERT))
                    SelectedRegion = RegionLst.FirstOrDefault(item => item.Key == LoginInfo.wServiceCounterRegionCd);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wHotelBooking, ParamIn.bActionType.ToString(), e.Message));
            }
        }

        private ObservableCollection<Option> LoadTravelAgency() {
            return CRM.Share.Global.OptionLst.TravelAgencyList.GetHotelTravelAgencyLst(false);
        }

        private async Task<bool> LoadData(long pBookingRid) {
            bool hasError = false;

            if (pBookingRid > 0) {
                try {
                    GetBookingRp _bookingRp = null;
                    GetBookingHotelByBookingRidRp _hotelRp = null;

                    await Task.Factory.StartNew(() => {
                        Parallel.Invoke(
                            () => _bookingRp = this.LoadBookingData(pBookingRid),
                            () => _hotelRp = this.LoadBookingHotelData(pBookingRid, 0));
                    });

                    if (!hasError)
                        hasError = await this.LoadBookingDataCallback(_bookingRp);

                    if (!hasError)
                        hasError = this.LoadBookingHotelDataCallback(_hotelRp);

                    if (!hasError) {
                        GetRoomBookingLstByHotelRidRp _roomRp = null;
                        GetTravelAgencyInvoiceRp _taRp = null;

                        await Task.Factory.StartNew(() => {
                            Parallel.Invoke(
                                () => _roomRp = this.LoadRoomBookingData(this.BookingHotelRid),
                                () => _taRp = this.LoadTravelAgencyInvoicData(this.BookingHotelRid));
                        });

                        this.LoadRoomBookingDataCallback(_roomRp);
                        this.LoadTravelAgencyInvoicDataCallback(_taRp);
                    }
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

        private async void LoadData(long pBookingRid, long pBookingHotelRid) {
            try {
                this.IsBusy = true;

                GetBookingHotelByBookingRidRp _hotelRp = null;
                GetRoomBookingLstByHotelRidRp _roomRp = null;
                GetTravelAgencyInvoiceRp _taRp = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _hotelRp = this.LoadBookingHotelData(pBookingRid, pBookingHotelRid),
                        () => _roomRp = this.LoadRoomBookingData(this.BookingHotelRid),
                        () => _taRp = this.LoadTravelAgencyInvoicData(this.BookingHotelRid));
                });

                this.LoadBookingHotelDataCallback(_hotelRp);
                this.LoadRoomBookingDataCallback(_roomRp);
                this.LoadTravelAgencyInvoicDataCallback(_taRp);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wHotelBooking, ParamIn.bActionType.ToString(), e.Message));
            } finally {
                LockUnLockFields(this.Status);

                this.IsDirty = false;
                this.IsBusy = false;
            }
        }

        private GetBookingRp LoadBookingData(long pBookingRid) {
            var _rt = new GetBookingRt() {
                pBookingRid = pBookingRid,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetBooking(_rt);
        }

        private async Task<bool> LoadBookingDataCallback(GetBookingRp _rp) {
            bool hasError = true;

            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        UcStrCounterAndAccountVM.IsEditMode = true;

                        BookingResultData = _rp.wLst.First(); // eBooking Record
                        UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = "Y";
                        UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = "Y";
                        await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(BookingResultData.wDebitCounterRid, BookingResultData.wReqCounterRid, BookingResultData.wReqAgentCodeIn,
                        BookingResultData.wDebitAgentCodeIn, BookingResultData.wAsstBooker, BookingResultData.wAssBookerTel,
                        BookingResultData.wReqCustomerRid, BookingResultData.wReqDepartment, BookingResultData.wReqUserRid,
                        BookingResultData.wDebitCustomerRid, BookingResultData.wApprovalAgentCodeIn,
                        BookingResultData.wCoordinator, BookingResultData.wIsUser, BookingResultData.wUser,
                        BookingResultData.wAsstBookerEmail, BookingResultData.wDeptFollwedCd, BookingResultData.wStaffFollwedRid,
                        BookingResultData.wStaffTelephone, BookingResultData.wOwnerAuthTelephone, BookingResultData.wDepositAmt);
                        UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = string.Empty;
                        UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = string.Empty;

                        UCDebitDateVM.wDebitDate = BookingResultData.wDebitDt;
                        UCDebitDateVM.wExpenseDateTime = string.IsNullOrEmpty(BookingResultData.wExpDateTime) ? BookingResultData.wExpDt : Convert.ToDateTime(BookingResultData.wExpDateTime);

                        UcStrCounterAndAccountVM.SetOldObject();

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
                        BookingHotelResult = _rp.wLst[0];

                        BookingRid = BookingHotelResult.wBookingRid;
                        BookingHotelRid = BookingHotelResult.RowID;
                        HotelRequestRid = BookingHotelResult.wRequestRid;
                        Status = BookingHotelResult.wBookingStatus;
                        BedType = BookingHotelResult.wBedType;
                        PaymentMethod = BookingHotelResult.wPaymentMethod;
                        StartDate = BookingHotelResult.wStartDate;
                        EndDate = BookingHotelResult.wEndDate;
                        DayOfStay = BookingHotelResult.wDayOfStay;
                        Quantity = BookingHotelResult.wQuantity;
                        TravelAgencyRid = BookingHotelResult.wTravelAgencyRid;
                        IsUseAgentHotel = BookingHotelResult.wIsAgentHotel == 'Y';
                        IsUseTravelAgency = BookingHotelResult.wUseTravelAgency == 'Y';
                        HotelBookingNo = BookingHotelResult.wRefNo;
                        Region = BookingHotelResult.wRegion;
                        if (!string.IsNullOrEmpty(Region) && RegionLst?.Count > 0)
                            SelectedRegion = RegionLst.FirstOrDefault(item => item.Key == BookingHotelResult.wRegion);

                        if (!this.IsInitState) {
                            this.IsInitState = true;

                            if (!string.IsNullOrWhiteSpace(BookingHotelResult.wRefNo)) {
                                if (ParamIn.bData != null) {
                                    (ParamIn.bData as GetHotelBookingRequestResult).wBookingRowID = BookingHotelRid;
                                    (ParamIn.bData as GetHotelBookingRequestResult).wRefNo = BookingHotelResult.wRefNo;
                                }
                                HotelBookingNo = BookingHotelResult.wRefNo;
                            }
                            KeepOldValues();

                            //新增酒店預訂成功，顯示工作日誌，并設置日誌的關聯值
                            this.IsVisAddMode = Visibility.Visible;
                            this.TaskSheetLstRt.pRelatedRid = BookingHotelResult.wBookingRid;
                            this.TaskSheetLstRt.pRelatedType = "eBooking";

                            this.IsInitState = false;
                        }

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

        private GetRoomBookingLstByHotelRidRp LoadRoomBookingData(long pBookingHotelRid) {
            var _rt = new GetRoomBookingLstByHotelRidRt() {
                pBookingHotelRid = pBookingHotelRid,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingHotelRid <= 0 ? null : __repository.GetRoomBookingLstByHotelRid(_rt);
        }

        private void LoadRoomBookingDataCallback(GetRoomBookingLstByHotelRidRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0)
                RoomBookingDetailsResult = new ObservableCollection<GetRoomBookingLstByHotelRidResult>(_rp.wLst);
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
                TravelAgencyInvoiceResult = new ObservableCollection<GetTravelAgencyInvoiceResult>(_rp.wLst);
        }

        private async void SaveBookingHotelDetail() {
            var _rt = new ActionBookingHotelRt {
                bNonceToken = __nonceGuid,
                bActionType = ParamIn.bActionType == ActionType.INSERT ? 'I' : 'U',
                pBookingResult = GetBookingResultRecord(),
                pBookingHotelResult = GetHotelBookingDetails(),
                bMainCompNo = LoginInfo.wCompMainNo,
                bIp = LoginInfo.wCurrentIp
            };

            //输入经手人之后再取值
            _rt.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
            _rt.pBookingHotelResult.wUpdBy = base.UpdateUserRid ?? 0;
            //datime 转string 转到WCF 解决时区
            _rt.pBookingResult.wCancelDate = _rt.pBookingResult.wCancelDt?.ToString(ConstantString.STR_DATETIME);
            _rt.pBookingResult.wDepositDebitDate = _rt.pBookingResult.wDepositDebitDt.ToString(ConstantString.STR_DATE);
            _rt.pBookingResult.wCancelDebitDate = _rt.pBookingResult.wCancelDebitDt?.ToString(ConstantString.STR_DATE);
            _rt.pBookingResult.wDebitDate = _rt.pBookingResult.wDebitDt.ToString(ConstantString.STR_DATE);
            _rt.pBookingHotelResult.wStartDt = _rt.pBookingHotelResult.wStartDate.ToString(ConstantString.STR_DATE);
            _rt.pBookingHotelResult.wEndDt = _rt.pBookingHotelResult.wEndDate.ToString(ConstantString.STR_DATE);
            _rt.pBookingResult.wExpDateTime = _rt.pBookingResult.wExpDt.ToString(ConstantString.STR_DATETIME);
            _rt.pBookingResult.wBookingStatus = BookingHotelResult?.wBookingStatus ?? "P";

            //SetDefualtValue(_rt);
            var _rp = await Task.Factory.StartNew(() => __repository.ActionBookingHotel(_rt, ParamIn.bActionType));
            ParamOut = ParamIn;
            if (_rp.msg == "OK") {
                if (ParamIn.bActionType == ActionType.INSERT)
                    BookingHotelRid = (long)_rp.pHotelBookingRid;

                this.LoadBookingHotelDataCallback(await Task.Factory.StartNew(() => this.LoadBookingHotelData(this.BookingRid, this.BookingHotelRid)));

                if (IsUseAgentHotel)
                    Set_CommandEnable(CommandLst.PrintCommand, true);
                ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);

                ParamIn.bActionType = ActionType.UPDATE;
            } else if (_rp.msg.Contains("Booking Already Exists")) {
                ShowMessage(DialogType.Error, Lang.msg_BookingAlreadyCreatedForThisRequest);
            } else
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Details", ParamIn.bActionType.ToString(), _rp.msg));
        }
        #endregion ASYNC CALLS

        #region PRIVATE FUNCTIONS
        private bool BeforeSaveBookingHotelResult() {
            if (string.IsNullOrWhiteSpace(Region)) {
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
            } else if (!Quantity.HasValue || Quantity.Value <= 0) {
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
            return true;
        }

        private bool BeforeSaveBookingResult() {
            SetBookingRecord();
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
            if (Status == "C") {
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
            } else if (!(BookingResultData.wDebitCounterRid > 0)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelBooking, " " + Lang.wDebitServiceCounter)));
                return false;
            } else if (string.IsNullOrEmpty(BookingResultData.wDebitAgentCodeIn) || BookingResultData.wDebitAgentCodeIn.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelBooking, " " + Lang.wDebitAccount)));
                return false;
            } else if (string.IsNullOrEmpty(BookingResultData.wReqDepartment) || BookingResultData.wReqDepartment.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelBooking, " " + Lang.wDepReqForBooking)));
                return false;
            }
            if (Status == "C" && (PaymentMethod == "GC" || PaymentMethod == "RC0") && UcStrCounterAndAccountVM.SelectedStaffReq == null) {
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
            return true;
        }

        private void CalculateDayOfStay(DateTime pCheckIn, DateTime pCheckOut) {
            int totalDays = 0;
            if (EndDate != DateTime.MinValue && StartDate != DateTime.MinValue && pCheckIn.Date != pCheckOut.Date) {
                TimeSpan ts = pCheckOut - pCheckIn;
                totalDays = (int)Math.Ceiling(ts.TotalDays);
                if (ts.TotalDays < 1 && ts.TotalDays > 0)
                    totalDays = 1;
                else
                    totalDays = (int)(ts.TotalDays);

                DayOfStay = (totalDays < 0 ? 0 : totalDays);
            } else
                DayOfStay = 0;
        }

        private bool CompareHotelBookingChanges() {
            if (__oldBookingHotelResult == null)
                return false;
            __oldBookingHotelResult.wIsAgentHotel = __oldBookingHotelResult.wIsAgentHotel == 'Y' ? 'Y' : 'N';
            if (__oldBookingHotelResult.wRegion != Region ||
                __oldBookingHotelResult.wIsAgentHotel != (IsUseAgentHotel ? 'Y' : 'N') ||
                __oldBookingHotelResult.wTravelAgencyRid != TravelAgencyRid ||
                (Quantity.HasValue && __oldBookingHotelResult.wQuantity > 0 && __oldBookingHotelResult.wQuantity != Quantity) ||
                __oldBookingHotelResult.wStartDate != StartDate ||
                __oldBookingHotelResult.wEndDate != EndDate ||
                __oldBookingHotelResult.wBedType != BedType ||
                __oldBookingHotelResult.wPaymentMethod != PaymentMethod ||
                __oldBookingHotelResult.wRemark != BookingHotelResult.wRemark) {
                return true;
            }
            if (UCDebitDateVM.wDebitDate != __oldSetBookingResult.wDebitDt ||
                UCDebitDateVM.wExpenseDateTime != __oldSetBookingResult.wExpDt)
                return true;
            return false;
        }

        private void CopyOrderDate(object pRecord) {
            if (BookingHotelRid > 0) {
                __actionBookingHotelDataCopy = new ActionBookingHotelRt() { bIp = LoginInfo.wCurrentIp };
                __actionBookingHotelDataCopy.pBookingResult = GetBookingResultRecord();
                __actionBookingHotelDataCopy.pBookingHotelResult = GetHotelBookingDetails();
                Before_CloseCommand();
                base.Run_CloseCommand();
                ModelBase _param = new ModelBase() { bRowID = ParamIn.bRowID, bData = __actionBookingHotelDataCopy, bActionType = ActionType.COPY, bFunctionCd = ViewModelCode.HOTELBOOKINGDTL };
                CreatePopup(typeof(HotelBookingDtlView), "", _param, true, ActionType.INSERT);
            } else {
                MessageBox.Show(Lang.msg_saveHotelBookingFirst);
            }
        }

        private void EditRoomRoomBookingRecord(object pRecord) {
            GetRoomBookingLstByHotelRidResult _result = pRecord as GetRoomBookingLstByHotelRidResult;
            ModelBase _param = new ModelBase() { bRowID = _result.RowID, bData = _result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.HOTELBOOKINGDTL };
            CreatePopup(typeof(RoomBookingDtlView), "", _param, true, ActionType.UPDATE);

            this.LoadData(this.BookingRid, this.BookingHotelRid);
        }

        private void EditTravelAgencyInvoicRecord(object pRecord) {
            GetTravelAgencyInvoiceResult _result = pRecord as GetTravelAgencyInvoiceResult;
            ModelBase _param = new ModelBase() { bRowID = _result.RowID, bData = _result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.TRAVELAGENCYINVOICEDTL };
            CreatePopup(typeof(TravelAgencyInvoiceDtlView), "", _param, true, ActionType.UPDATE);

            this.LoadData(this.BookingRid, this.BookingHotelRid);
        }

        private void DisplayStatus(string pStatus) {
            if (!string.IsNullOrWhiteSpace(pStatus) && __statusList?.Count > 0)
                StatusName = __statusList.FirstOrDefault(item => item.Key == pStatus)?.Title;
        }

        private SetBookingResult GetBookingResultRecord() {
            var _setBookingResult = new SetBookingResult();

            _setBookingResult.wDebitDt = UCDebitDateVM.wDebitDate == null ? DateTime.Now : (DateTime)UCDebitDateVM.wDebitDate;
            _setBookingResult.wExpDt = (DateTime)UCDebitDateVM.wExpenseDateTime;

            _setBookingResult.RowID = BookingHotelResult.wBookingRid;
            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitStrCounter))
                _setBookingResult.wDebitCounterRid = Convert.ToInt64(UcStrCounterAndAccountVM.wDebitStrCounter);

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wReqStrCounter))
                _setBookingResult.wReqCounterRid = Convert.ToInt64(UcStrCounterAndAccountVM.wReqStrCounter);

            _setBookingResult.wReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested;

            _setBookingResult.wDebitAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount;
            _setBookingResult.wApprovalAgentCodeIn = UcStrCounterAndAccountVM.wOwnerCode; // need to change Acount Owner/Authorizier - query how to get

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wClientRequested))
                _setBookingResult.wReqCustomerRid = Convert.ToInt64(UcStrCounterAndAccountVM.wClientRequested);

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitClientAccount))
                _setBookingResult.wDebitCustomerRid = Convert.ToInt64(UcStrCounterAndAccountVM.wDebitClientAccount);

            _setBookingResult.wReqDepartment = UcStrCounterAndAccountVM.wDepartmentRequested;

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wStaffRequested))
                _setBookingResult.wReqUserRid = Convert.ToInt64(UcStrCounterAndAccountVM.wStaffRequested);

            _setBookingResult.wAsstBooker = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.ComboText) ? "" : UcStrCounterAndAccountVM.ComboText;
            _setBookingResult.wAssBookerTel = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wAssistantBookerPhn) ? "" : UcStrCounterAndAccountVM.wAssistantBookerPhn;
            _setBookingResult.wCancelBy = (long)LoginInfo.wUserRid;
            _setBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
            _setBookingResult.wDepositAmt = UcStrCounterAndAccountVM.wDepositAmt;
            if (BookingResultData != null) {
                _setBookingResult.wUpdDt = BookingResultData.wUpdDt;
                _setBookingResult.wCrtDt = BookingResultData.wCrtDt;
                _setBookingResult.wCrtBy = base.UpdateUserRid ?? 0;
                _setBookingResult.wRefNo = BookingResultData.wRefNo;
                _setBookingResult.wGUID = BookingResultData.wGUID;
                _setBookingResult.wBookingType = BookingResultData.wBookingType;
            }

            _setBookingResult.wDeptFollwedCd = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDeptFollwedCd) ? string.Empty : UcStrCounterAndAccountVM.wDeptFollwedCd;
            _setBookingResult.wStaffTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wStaffTelephone) ? string.Empty : UcStrCounterAndAccountVM.wStaffTelephone;
            _setBookingResult.wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? UcStrCounterAndAccountVM.wStaffFollwedRid : -1;
            _setBookingResult.wAsstBookerEmail = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wAsstBookerEmail) ? string.Empty : UcStrCounterAndAccountVM.wAsstBookerEmail;
            _setBookingResult.wOwnerAuthTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wOwnerAuthTelephone) ? string.Empty : UcStrCounterAndAccountVM.wOwnerAuthTelephone;
            _setBookingResult.wOtherReason = UCDebitDateVM.wOtherReason == null ? string.Empty : UCDebitDateVM.wOtherReason;
            _setBookingResult.wCoordinator = UcStrCounterAndAccountVM.wCoordinator;
            _setBookingResult.wIsUser = UcStrCounterAndAccountVM.IsUser ? 'Y' : 'N';
            _setBookingResult.wUser = UcStrCounterAndAccountVM.wUser;

            return _setBookingResult;
        }

        private GetBookingHotelResult GetHotelBookingDetails() {
            CalculateDayOfStay(StartDate.Date, EndDate.Date);
            return new GetBookingHotelResult() {
                RowID = BookingHotelRid,
                wRequestRid = HotelRequestRid,
                wBookingRid = BookingHotelResult.wBookingRid,
                wUseTravelAgency = IsUseTravelAgency ? 'Y' : 'N',
                wTravelAgencyRid = IsUseTravelAgency ? TravelAgencyRid : -1,
                wRoomInProgress = BookingHotelResult.wRoomInProgress,
                wRoomCompleted = BookingHotelResult.wRoomCompleted,
                wRoomNotArrange = BookingHotelResult.wRoomNotArrange,
                wRoomCancelled = BookingHotelResult.wRoomCancelled,
                wRegion = Region,
                wIsAgentHotel = IsUseAgentHotel ? 'Y' : 'N',
                wStartDate = StartDate.Date,
                wEndDate = EndDate.Date,
                wQuantity = Quantity.GetValueOrDefault(),
                // double casted as unable to refer  wStartDate ,wEndDate
                wDayOfStay = DayOfStay,
                wBedType = string.IsNullOrWhiteSpace(BedType) ? string.Empty : BedType,
                wPaymentMethod = PaymentMethod,
                wReceiptNo = BookingHotelResult.wReceiptNo == null ? string.Empty : BookingHotelResult.wReceiptNo,
                wRemark = string.IsNullOrWhiteSpace(BookingHotelResult.wRemark) ? string.Empty : BookingHotelResult.wRemark,
                wSeqNo = BookingHotelResult.wSeqNo,
                wUpdBy = base.UpdateUserRid ?? 0,
                wUpdDt = RollsMary.Share.Utils.Now,
                wCounterRid = LoginInfo.wServiceCounterRid
            };
        }

        private bool IsCentralServiceCounter() {
            var _item = SysInfo.mSysTable.FirstOrDefault(item => item.wItemCode == "CENTRAL_COUNTER");
            return string.IsNullOrWhiteSpace(_item?.wValue) ? false : (LoginInfo.wServiceCounterRid == Convert.ToInt64(_item.wValue));
        }

        private void KeepOldValues() {
            __oldSetBookingResult = (SetBookingResult)RollsMary.Share.Utils.CloneObject(GetBookingResultRecord());
            __oldBookingHotelResult = (GetBookingHotelByBookingRidResult)RollsMary.Share.Utils.CloneObject(BookingHotelResult);
            __oldBookingHotelResult.wPaymentMethod = PaymentMethod;
            __oldBookingHotelResult.wDayOfStay = DayOfStay;
            __oldBookingHotelResult.wBedType = BedType;
            __oldBookingHotelResult.wRemark = BookingHotelResult.wRemark;

            UcStrCounterAndAccountVM.SetOldObject();
        }

        private async Task LoadBookingDataCopy(SetBookingResult pBookingResult) {
            if (pBookingResult != null) {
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
                    pBookingResult.wDepositAmt);
            }
        }

        private void LockUnLockFields(string pStatus) {
            pStatus = (string.IsNullOrWhiteSpace(pStatus) ? "P" : pStatus).ToLower();

            if (pStatus == "p") { // In progress
                UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = true; //Debit Service Counter
                UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true; //Service Counter Requested
                UcStrCounterAndAccountVM.IsAccReqEnable = true; //Account Requested
                UcStrCounterAndAccountVM.IsClientReqEnable = true; //Requested Agent
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = true; //Debit Account
                UcStrCounterAndAccountVM.IsDebitClientEnable = true; //Debit Agent

                UcStrCounterAndAccountVM.IsAsstBookerEnable = true; //Assistant Booker
                UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true; //Assistant Booker Phone
                UcStrCounterAndAccountVM.IsDeptReqEnable = true; //Department Requested
                UcStrCounterAndAccountVM.IsStaffReqEnable = true; //Staff Requested
                UcStrCounterAndAccountVM.IsOwnerEnable = true;     //Account Owner/Authorizer

                //Debit Date
                UCDebitDateVM.IsCancelVisible = false;
                UCDebitDateVM.IsCancelDebitVisible = false;
                UCDebitDateVM.IsDebitDateEnable = true;
                IsCancelDateTimeVisible = false;
            } else if (pStatus == "c") { // Completed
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
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = true; //Debit Account
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false; //Debit Agent

                UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true; //Service Counter Requested
                UcStrCounterAndAccountVM.IsAsstBookerEnable = true; //Assistant Booker
                UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true; //Assistant Booker Phone
                UcStrCounterAndAccountVM.IsDeptReqEnable = true; //Department Requested
                UcStrCounterAndAccountVM.IsStaffReqEnable = true; //Staff Requested
                UcStrCounterAndAccountVM.IsOwnerEnable = true;     //Account Owner/Authorizer

                IsEnableUCDebitDateVM = false;
                IsEnableCancelDateTime = false;
                IsEnableCancelDateTime = true;
                //IsEnableBookingDetails = false;
                IsEnableBookingDetails = true;
                IsEnableBookingCommand = true;
                IsEnableRoomBookingDetailsResult = true;

                //Debit Date
                UCDebitDateVM.IsCancelVisible = false;
                UCDebitDateVM.IsCancelDebitVisible = false;
                UCDebitDateVM.IsDebitDateEnable = false;
                UCDebitDateVM.IsEnable = false;
                IsCancelDateTimeVisible = false;
                IsProcessEnable = false;
            } else if (pStatus == "cl") { // Cancelled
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

                IsEnableUCDebitDateVM = false;
                IsEnableCancelDateTime = true;
                IsEnableBookingDetails = false;
                IsEnableBookingCommand = true;
                IsEnableRoomBookingDetailsResult = true;
                //ToDo: The Cancel Date and Cancel Reason should be displayed.

                //Debit Date
                UCDebitDateVM.IsCancelVisible = false;
                UCDebitDateVM.IsCancelDebitVisible = false;
                UCDebitDateVM.IsDebitDateEnable = false;
                IsCancelDateTimeVisible = true;
                IsProcessEnable = false;
            } else if (pStatus == "pc") { // Partially Completed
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

                IsEnableUCDebitDateVM = false;
                IsEnableCancelDateTime = false;
                IsEnableBookingDetails = false;
                IsEnableBookingCommand = true;
                IsEnableRoomBookingDetailsResult = true;

                //Debit Date
                UCDebitDateVM.IsCancelVisible = false;
                UCDebitDateVM.IsCancelDebitVisible = false;
                UCDebitDateVM.IsDebitDateEnable = false;
                IsCancelDateTimeVisible = false;
                IsProcessEnable = false;
            } else if (pStatus == "pu") { // Partially Completed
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

                IsEnableUCDebitDateVM = false;
                IsEnableCancelDateTime = false;
                IsEnableBookingDetails = false;
                IsEnableBookingCommand = true;
                IsEnableRoomBookingDetailsResult = true;

                //Debit Date
                UCDebitDateVM.IsCancelVisible = false;
                UCDebitDateVM.IsCancelDebitVisible = false;
                UCDebitDateVM.IsDebitDateEnable = false;
                IsCancelDateTimeVisible = false;
                IsProcessEnable = false;

                //} else if (status != null && status.Key.ToLower().Equals("uq")) { // Unqualified
            } else if (pStatus == "uq") { // Unqualified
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

                IsEnableUCDebitDateVM = false;
                IsEnableCancelDateTime = false;
                IsEnableBookingDetails = false;
                IsEnableBookingCommand = true;
                IsEnableRoomBookingDetailsResult = true;

                //Debit Date
                UCDebitDateVM.IsCancelVisible = false;
                UCDebitDateVM.IsCancelDebitVisible = false;
                UCDebitDateVM.IsDebitDateEnable = false;
                IsCancelDateTimeVisible = false;
                IsProcessEnable = false;
            }
        }

        private async void DeleteTravelAgencyInvoiceData(GetTravelAgencyInvoiceResult result) {
            if (result?.RowID > 0) {
                try {
                    this.IsBusy = true;

                    var list = new[] {
                        new SetTravelAgencyInvoiceResult {
                             RowID = result.RowID,
                             wStatus = 'T',
                             wUpdDt = RollsMary.Share.Utils.Now,
                             wUpdBy = base.UpdateUserRid ?? 0,
                        }
                    };

                    var rt = new SetTravelAgencyInvoiceRt {
                        pLst = list,
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };

                    var _rp = await Task.Factory.StartNew(() => __repository.SetTravelAgencyInvoice(rt, ActionType.DELETE));
                    if (_rp.msg != "OK") {
                        ShowMessage(DialogType.Information, string.Format("{0} {1} - {2}", Lang.typeTRAVELAGENCYINVOICEDTL_Core, ActionType.DELETE, Lang.global_msgOperateSettleDeleted));
                    } else {
                        this.LoadTravelAgencyInvoicDataCallback(await Task.Factory.StartNew(() => this.LoadTravelAgencyInvoicData(this.BookingHotelRid)));
                    }
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", Lang.typeTRAVELAGENCYINVOICEDTL_Core, ex.Message));
                } finally {
                    this.IsBusy = false;
                }
            }
        }

        private void RemoveTravelAgency(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, ViewModelCode.TRAVELAGENCYINVOICELST);
            }
        }

        private void RoomBookingCommand(object pRecord) {
            if (BookingHotelRid > 0) {
                GetRoomBookingDetailsResult RoomBookingRecord = new GetRoomBookingDetailsResult();
                RoomBookingRecord.wRequestRid = HotelRequestRid;
                RoomBookingRecord.wHotelBookingRid = BookingHotelRid;
                RoomBookingRecord.wHotelName = (ParamIn.bData as GetHotelBookingRequestResult)?.wHotelCodeSCV;
                ModelBase _param = new ModelBase() { bRowID = BookingHotelRid, bData = RoomBookingRecord, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.ROOMBOOKINGDETAILS };
                CreatePopup(typeof(RoomBookingDtlView), "", _param, true, ActionType.INSERT, true, false);

                this.LoadData(this.BookingRid, this.BookingHotelRid);
            } else {
                MessageBox.Show(Lang.msg_saveHotelBookingFirst);
            }
        }

        private void TravelAgencyInvoiceCommand() {
            if (BookingHotelRid > 0) {
                var _result = new GetTravelAgencyInvoiceResult() {
                    wDayOfStay = DayOfStay,
                    wStartDate = StartDate,
                    wEndDate = EndDate,
                    wHotelBookingRid = BookingHotelRid,
                    wBookingRid = BookingHotelResult.wBookingRid,
                    wNumberOfRoom = Quantity.GetValueOrDefault(),
                    wRefNo = HotelBookingNo,
                    wBedType = BedType,
                    wTravelAgencyRid = TravelAgencyRid,
                    wStatus = 'A',
                    wAgentCode = UcStrCounterAndAccountVM.wAccountRequested,
                    wAgentCode_Display = BookingHotelResult.wAgentCode_Display,
                    wRegion = Region,
                    wRemark = BookingHotelResult.wRemark
                };
                ModelBase _param = new ModelBase() { bRowID = -1, bData = _result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.TRAVELAGENCYINVOICEDTL };
                CreatePopup(typeof(TravelAgencyInvoiceDtlView), "", _param, true, ActionType.INSERT);

                this.LoadData(this.BookingRid, this.BookingHotelRid);
            } else {
                MessageBox.Show(Lang.msg_saveHotelBookingFirst);
            }
        }

        private void SetBookingRecord() {
            // Need to discuss with
            BookingResultData = new GetBookingResult();
            BookingResultData.wRefNo = "H"; //
            BookingResultData.wGUID = Guid.NewGuid();
            BookingResultData.wBookingType = "HOTEL";// booking type is HOTEL need to modified with enum or mLookup table

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitStrCounter))
                BookingResultData.wDebitCounterRid = Convert.ToInt64(UcStrCounterAndAccountVM.wDebitStrCounter);

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wReqStrCounter))
                BookingResultData.wReqCounterRid = Convert.ToInt64(UcStrCounterAndAccountVM.wReqStrCounter);

            BookingResultData.wReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested;

            BookingResultData.wDebitAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount;
            BookingResultData.wApprovalAgentCodeIn = UcStrCounterAndAccountVM.wOwnerCode; // need to change Acount Owner/Authorizier - query how to get

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wClientRequested))
                BookingResultData.wReqCustomerRid = Convert.ToInt64(UcStrCounterAndAccountVM.wClientRequested);

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitClientAccount))
                BookingResultData.wDebitCustomerRid = Convert.ToInt64(UcStrCounterAndAccountVM.wDebitClientAccount);

            BookingResultData.wReqDepartment = UcStrCounterAndAccountVM.wDepartmentRequested;

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wStaffRequested))
                BookingResultData.wReqUserRid = Convert.ToInt64(UcStrCounterAndAccountVM.wStaffRequested);

            BookingResultData.wAsstBooker = UcStrCounterAndAccountVM.ComboText;
            BookingResultData.wAssBookerTel = UcStrCounterAndAccountVM.wAssistantBookerPhn;

            BookingResultData.wDebitDt = UCDebitDateVM.wDebitDate == null ? DateTime.Now : (DateTime)UCDebitDateVM.wDebitDate;
            BookingResultData.wExpDt = UCDebitDateVM.wExpenseDateTime == null ? DateTime.Now : (DateTime)UCDebitDateVM.wExpenseDateTime;
            BookingResultData.wCoordinator = UcStrCounterAndAccountVM.wCoordinator;
            BookingResultData.wIsUser = UcStrCounterAndAccountVM.IsUser ? 'Y' : 'N';
            BookingResultData.wUser = UcStrCounterAndAccountVM.wUser;
        }
        #endregion PRIVATE FUNCTIONS
    }
}