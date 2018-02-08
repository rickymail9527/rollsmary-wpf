using CRM.Booking.BookingReceipt;
using CRM.Booking.BookingService;
using CRM.Booking.Helper;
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
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace CRM.Booking.ViewModel {

    internal class HotelBookingDtlViewModel : BookingBase {
        #region CLEANUP
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucStrCounterAndAccountVM != null) {
                __ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged -= __ucStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                __ucStrCounterAndAccountVM.Cleanup();
            }
            if (__ucDebitDateVM != null) {
                __ucDebitDateVM.PropertyChanged -= __ucDebitDateVM_PropertyChanged;
                __ucDebitDateVM.Cleanup();
            }
            if (__ucTaskSheetLstViewModel != null) {
                __ucTaskSheetLstViewModel.PropertyChanged -= __ucTaskSheetLstViewModel_PropertyChanged;
                __ucTaskSheetLstViewModel.Cleanup();
                __ucTaskSheetLstViewModel = null;
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<HotelBookingDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private ActionBookingHotelRt ActionBookingHotelDataCopy;
        private IBookingRepository __repository;
        private ObservableCollection<Option> __statusList;
        private string __nonceGuid = Guid.NewGuid().ToString();
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        private bool __isCancelDateTimeVisible;
        public bool IsCancelDateTimeVisible {
            get { return this.__isCancelDateTimeVisible; }
            set {
                Set(() => IsCancelDateTimeVisible, ref __isCancelDateTimeVisible, value);
            }
        }

        private bool __isEnableBookingCommand = true;
        public bool IsEnableBookingCommand {
            get { return this.__isEnableBookingCommand; }
            set {
                Set(() => IsEnableBookingCommand, ref __isEnableBookingCommand, value);
            }
        }

        private bool __isEnableBookingDetails = true;
        public bool IsEnableBookingDetails {
            get { return this.__isEnableBookingDetails; }
            set {
                Set(() => IsEnableBookingDetails, ref __isEnableBookingDetails, value);
            }
        }

        private bool __isEnableCancelDateTime = true;
        public bool IsEnableCancelDateTime {
            get { return this.__isEnableCancelDateTime; }
            set {
                Set(() => IsEnableCancelDateTime, ref __isEnableCancelDateTime, value);
            }
        }

        private bool __isEnableHotelBooking;
        public bool IsEnableHotelBooking {
            get { return this.__isEnableHotelBooking; }
            set {
                Set(() => IsEnableHotelBooking, ref __isEnableHotelBooking, value);
            }
        }

        private bool __isEnableRoomBookingDetailsResult = true;
        public bool IsEnableRoomBookingDetailsResult {
            get { return this.__isEnableRoomBookingDetailsResult; }
            set {
                Set(() => IsEnableRoomBookingDetailsResult, ref __isEnableRoomBookingDetailsResult, value);
            }
        }

        private bool __isEnableUCDebitDateVM = true;
        public bool IsEnableUCDebitDateVM {
            get { return this.__isEnableUCDebitDateVM; }
            set {
                Set(() => IsEnableUCDebitDateVM, ref __isEnableUCDebitDateVM, value);
            }
        }

        private bool __isLockPage;
        public bool IsLockPage {
            get {
                return __isLockPage;
            }
            set {
                Set(() => IsLockPage, ref __isLockPage, value);
            }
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
            get { return this.__isUseAgentHotel; }
            set {
                Set(() => IsUseAgentHotel, ref __isUseAgentHotel, value);
                if (!IsUseAgentHotel)
                    IsUseTravelAgency = false;
            }
        }

        private bool __isUseTravelAgency;
        public bool IsUseTravelAgency {
            get { return this.__isUseTravelAgency; }
            set {
                Set(() => IsUseAgentHotel, ref __isUseTravelAgency, value);
                //不能刪除，否則 view 界面不會立刻將改動顯示出來
                RaisePropertyChanged("IsUseTravelAgency");
            }
        }

        private DateTime __endDate = DateTime.Now.Date.AddDays(1);
        public DateTime EndDate {
            get { return this.__endDate; }
            set {
                Set(() => EndDate, ref __endDate, value);
                CalculateDayOfStay(StartDate.Date, EndDate.Date);
            }
        }

        private DateTime __startDate = DateTime.Now.Date;
        public DateTime StartDate {
            get { return this.__startDate; }
            set {
                Set(() => StartDate, ref __startDate, value);
                CalculateDayOfStay(StartDate.Date, EndDate.Date);
            }
        }

        private GetBookingHotelResult __bookingHotelOldData { get; set; }

        private GetBookingHotelResult __bookingHotelResult;
        public GetBookingHotelResult BookingHotelResult {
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
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstViewModel.TaskSheetLstRt); }
        }

        private ICommand __editRoomRoomBookingRecord;
        public ICommand editRoomRoomBookingRecord {
            get {
                if (__editRoomRoomBookingRecord == null) {
                    __editRoomRoomBookingRecord = new RelayCommand<object>((param) => EditRoomRoomBookingRecord(param));
                }
                return __editRoomRoomBookingRecord;
            }
        }

        private ICommand __editTravelAgencyInvoicRecord;
        public ICommand editTravelAgencyInvoicRecord {
            get {
                if (__editTravelAgencyInvoicRecord == null) {
                    __editTravelAgencyInvoicRecord = new RelayCommand<object>((param) => EditTravelAgencyInvoicRecord(param));
                }
                return __editTravelAgencyInvoicRecord;
            }
        }

        private ICommand __removeTravelAgency;
        public ICommand removeTravelAgency {
            get {
                if (__removeTravelAgency == null)
                    __removeTravelAgency = new RelayCommand<object>((param) => RemoveTravelAgency(param));
                return __removeTravelAgency;
            }
        }

        private ICommand __roomBookingCommand;
        public ICommand roomBookingCommand {
            get {
                if (__roomBookingCommand == null) {
                    __roomBookingCommand = new RelayCommand<object>((param) => RoomBookingCommand(param));
                }
                return __roomBookingCommand;
            }
        }

        private ICommand __travelAgencyInvoiceCommand;
        public ICommand travelAgencyInvoiceCommand {
            get {
                if (__travelAgencyInvoiceCommand == null) {
                    __travelAgencyInvoiceCommand = new RelayCommand<object>((param) => TravelAgencyInvoiceCommand());
                }
                return __travelAgencyInvoiceCommand;
            }
        }

        private ICommand _copyOrder;
        public ICommand CopyOrder {
            get {
                if (_copyOrder == null) {
                    _copyOrder = new RelayCommand<object>((param) => CopyOrderDate(param));
                }
                return _copyOrder;
            }
        }

        private int __dayOfStay = 1;
        public int DayOfStay {
            get { return this.__dayOfStay; }
            set { Set(() => DayOfStay, ref __dayOfStay, value); }
        }

        private int __travelAgent;
        public int TravelAgent {
            get { return this.__travelAgent; }
            set {
                Set(() => TravelAgent, ref __travelAgent, value);
            }
        }

        private int? __quantity;
        public int? Quantity {
            get { return this.__quantity; }
            set {
                if (value < 0) {
                    value = 0;
                }
                Set(() => Quantity, ref __quantity, value);
            }
        }

        private List<Option> __bedTypeLst;
        public List<Option> BedTypeLst {
            get { return this.__bedTypeLst; }
            set {
                Set(() => BedTypeLst, ref __bedTypeLst, value);
            }
        }

        private List<Option> __regionLst;
        public List<Option> RegionLst {
            get { return this.__regionLst; }
            set {
                Set(() => RegionLst, ref __regionLst, value);
            }
        }

        private List<Option> __travelAgencyLst;
        public List<Option> TravelAgencyLst {
            get { return this.__travelAgencyLst; }
            set {
                Set(() => TravelAgencyLst, ref __travelAgencyLst, value);
            }
        }

        private long __hotelBookingRId;
        public long HotelBookingRId {
            get { return this.__hotelBookingRId; }
            set { Set(() => HotelBookingRId, ref __hotelBookingRId, value); }
        }

        private long __hotelRequestId;
        public long HotelRequestID {
            get { return this.__hotelRequestId; }
            set { Set(() => HotelRequestID, ref __hotelRequestId, value); }
        }

        private long __rowID;
        public long RowID {
            get { return this.__rowID; }
            set {
                Set(() => RowID, ref __rowID, value);
            }
        }

        private long __travelAgencyRid;
        public long TravelAgencyRid {
            get { return this.__travelAgencyRid; }
            set { Set(() => TravelAgencyRid, ref __travelAgencyRid, value); }
        }

        private ObservableCollection<GetRoomBookingLstByHotelRidResult> __roomBookingDetailsResult;
        public ObservableCollection<GetRoomBookingLstByHotelRidResult> RoomBookingDetailsResult {
            get { return __roomBookingDetailsResult; }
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
            get { return this.__paymentMethodLst; }
            set {
                Set(() => PaymentMethodLst, ref __paymentMethodLst, value);
            }
        }

        private Option __selectedRegion;
        public Option SelectedRegion {
            get {
                return __selectedRegion;
            }
            set {
                Set(() => SelectedRegion, ref __selectedRegion, value);
                Region = value != null ? value.Key : string.Empty;
            }
        }

        private SetBookingResult __setBookingResultOldData { get; set; }

        private string __bedType;
        public string BedType {
            get { return this.__bedType; }
            set {
                Set(() => BedType, ref __bedType, value);
            }
        }

        private string __hotelBookingNo;
        public string HotelBookingNo {
            get { return this.__hotelBookingNo; }
            set { Set(() => HotelBookingNo, ref __hotelBookingNo, value); }
        }

        private string __paymentMethod;
        public string PaymentMethod {
            get { return this.__paymentMethod; }
            set {
                Set(() => PaymentMethod, ref __paymentMethod, value);
            }
        }

        private string __region;
        public string Region {
            get { return this.__region; }
            set {
                Set(() => Region, ref __region, value);
            }
        }

        private string __statusName;
        public string StatusName {
            get { return this.__statusName; }
            set {
                Set(() => StatusName, ref __statusName, value);
            }
        }

        private string __wStatus;
        public string Status {
            get { return this.__wStatus; }
            set {
                Set(() => Status, ref __wStatus, value);
                DisplayStatus(value);
            }
        }
        private string __regionName;
        public string RegionName {
            get { return this.__regionName; }
            set {
                Set(() => RegionName, ref __regionName, value);
            }
        }

        private UcDebitDateViewModel __ucDebitDateVM;
        public UcDebitDateViewModel UCDebitDateVM {
            get {
                //Load when using control
                if (__ucDebitDateVM == null) {
                    __ucDebitDateVM = new UcDebitDateViewModel();
                    __ucDebitDateVM.PropertyChanged += __ucDebitDateVM_PropertyChanged;
                }
                return __ucDebitDateVM;
            }
        }

        private UcStrCounterAndAccountViewModel __ucStrCounterAndAccountVM;
        public UcStrCounterAndAccountViewModel UcStrCounterAndAccountVM {
            get {
                //Load when using control
                if (__ucStrCounterAndAccountVM == null) {
                    __ucStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Visible, false, false);
                    __ucStrCounterAndAccountVM.PropertyChanged += __ucStrCounterAndAccountVM_PropertyChanged;
                    __ucStrCounterAndAccountVM.IsShowDepositAmt = false;
                    __ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged += __ucStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                }
                return __ucStrCounterAndAccountVM;
            }
            set {
                if (__ucStrCounterAndAccountVM != null)
                    __ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged -= __ucStrCounterAndAccountVM_UcAgentVM_PropertyChanged;

                Set(() => UcStrCounterAndAccountVM, ref __ucStrCounterAndAccountVM, value);
                __ucStrCounterAndAccountVM.IsShowDepositAmt = false;

                if (__ucStrCounterAndAccountVM != null)
                    __ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged += __ucStrCounterAndAccountVM_UcAgentVM_PropertyChanged;

                RaisePropertyChanged("UcStrCounterAndAccountVM");
            }
        }

        //UC TaskSheetLst
        private UcTaskSheetLstViewModel __ucTaskSheetLstViewModel;
        public UcTaskSheetLstViewModel UcTaskSheetLstViewModel {
            get {
                if (__ucTaskSheetLstViewModel == null) {
                    __ucTaskSheetLstViewModel = new UcTaskSheetLstViewModel();
                    __ucTaskSheetLstViewModel.PropertyChanged += __ucTaskSheetLstViewModel_PropertyChanged;
                }

                return __ucTaskSheetLstViewModel;
            }
        }

        private Visibility __IsVisAddMode;
        public Visibility IsVisAddMode {
            get { return __IsVisAddMode; }
            set { Set(() => IsVisAddMode, ref __IsVisAddMode, value); }
        }

        private Visibility _isShowCopy;
        public Visibility IsShowCopy {
            get { return _isShowCopy; }
            set { Set(() => IsShowCopy, ref _isShowCopy, value); }
        }
        #endregion PROPERTY

        #region CONSTRUCTOR
        public HotelBookingDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion CONSTRUCTOR

        #region DELEGATE
        //当控件未被锁定，且房间资料没有选择可用酒店时，地区可选择
        public bool IsRegionEnable => this.IsProcessEnable && (this.RoomBookingDetailsResult?.All(item => item.wHotelRid <= 0) ?? true == true);
        #endregion DELEGATE

        #region OVERRIDE FUNCTIONS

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

        public override bool Before_CloseCommand() {
            if (!IsDirty && __bookingHotelOldData != null) {
                if (__bookingHotelOldData.wRemark != BookingHotelResult.wRemark) {
                    IsDirty = true;
                } else if (__bookingHotelOldData.wUseTravelAgency != (IsUseTravelAgency ? 'Y' : 'N')) {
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

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            LoadBookingHotelData();
            LoadRoomBookingData();
            LoadTravelAgencyInvoicData();
            LockUnLockFields();
        }

        public async override void Preload() {
            //Convert object type to GetHotelBookingRequestResult, which come from worklog
            if (ParamIn.bActionType == ActionType.UPDATE && ParamIn.bPageActionType?.Equals("WorkLogLst") == true)
                ParamIn.bData = Utils.CopyTo<object, GetHotelBookingRequestResult>(ParamIn.bData);

            RoomBookingDetailsResult = new ObservableCollection<GetRoomBookingLstByHotelRidResult>();
            if (ParamIn.bActionType.Equals(ActionType.INSERT) || ParamIn.bActionType.Equals(ActionType.COPY)) {
                //UcStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Visible, false, false);
                UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
                UcStrCounterAndAccountVM.IsUpdate = false;
                UcStrCounterAndAccountVM.LoadData(false);
                UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

                UcStrCounterAndAccountVM.IsUpdate = false;
            } else {
                //UcStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Visible, false, false);
                UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
                UcStrCounterAndAccountVM.IsUpdate = false;
                UcStrCounterAndAccountVM.LoadData(false);
                UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;
                UcStrCounterAndAccountVM.IsUpdate = false;
                UcStrCounterAndAccountVM.IsEnable = true;
            }
            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            IsVisAddMode = Visibility.Collapsed;
            IsShowCopy = Visibility.Hidden;
            List<Task> _taskList = new List<Task>();

            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                BookingHotelResult = new GetBookingHotelResult();
                UcStrCounterAndAccountVM.IsEnable = true;
                UcStrCounterAndAccountVM.IsEditMode = true;
                PaymentMethod = "DA";
                UCDebitDateVM.IsEnable = true;
                UCDebitDateVM.wExpenseDateTime = RollsMary.Share.Utils.Now;
                if (__statusList == null)
                    __statusList = Helper.Utils.GetLookupList("HOTEL_BOOKING_STATUS", false, false);
                if (string.IsNullOrEmpty(Status)) { DisplayStatus("P"); }

                _taskList.Add(Task.Factory.StartNew(() => LoadDropDown()));
                UcStrCounterAndAccountVM.wDebitStrCounter = LoginInfo.wServiceCounterRid.ToString();
                if (ParamIn.bRowID < 1) {
                    HotelRequestID = -1;
                    IsEnableHotelBooking = true;
                } else {
                    HotelRequestID = ParamIn.bRowID;
                    UCDebitDateVM.IsEnable = true;
                    UCDebitDateVM.wExpenseDateTime = RollsMary.Share.Utils.Now;
                    IsUseTravelAgency = IsUseAgentHotel = (ParamIn.bData as GetHotelBookingRequestResult).wIsAgentHotel == 'Y' ? true : false;

                    IsBusy = true;
                    try {
                        GetHotelBookingRequestResult _result = ParamIn.bData as GetHotelBookingRequestResult;
                        await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(LoginInfo.wServiceCounterRid, _result.wReqCounterRid,
                                 _result.wAgentCodeIn, _result.wDebitAgentCodeIn, _result.wAsstBooker, _result.wAssBookerTel,
                                 _result.wReqCustomerRid.GetValueOrDefault(), _result.wReqDepartment, _result.wReqUserRid.GetValueOrDefault(),
                                 _result.wDebitCustomerRid.GetValueOrDefault(), _result.wApprovalAgentCodeIn,
                                 _result.wAsstBookerEmail, _result.wDeptFollwedCd, _result.wStaffFollwedRid, _result.wStaffTelephone, _result.wOwnerAuthTelephone);
                        KeepOldValues();
                        UcStrCounterAndAccountVM.SetOldObject();
                    } catch (Exception ex) {
                        ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
                    } finally {
                        IsBusy = false;
                    }

                    StartDate = (ParamIn.bData as GetHotelBookingRequestResult).wStartDate;
                    EndDate = (ParamIn.bData as GetHotelBookingRequestResult).wEndDate;
                    BedType = (ParamIn.bData as GetHotelBookingRequestResult).wBedType;
                    DayOfStay = (ParamIn.bData as GetHotelBookingRequestResult).wDayOfStay;
                    IsUpdatingRegion = true;
                    Region = (ParamIn.bData as GetHotelBookingRequestResult).wRegionCode;
                    if (!string.IsNullOrEmpty(Region) && RegionLst != null && RegionLst.Count > 0) {
                        SelectedRegion = RegionLst.Where(dl => dl.Key == Region).FirstOrDefault();
                    }
                    Quantity = (ParamIn.bData as GetHotelBookingRequestResult).wNumberOfRoom;
                }
                //新增時 只有「中央客戶訂務部」才默認「接受外館酒店」
                IsUseAgentHotel = SysInfo.mServiceCounter.Where(x => x.RowID == LoginInfo.wServiceCounterRid).FirstOrDefault()?.wCode == "CR";
                KeepOldValues();
            } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                //暂时隐藏
                if (LoginInfo.RoleFunctionList.Where(q => q.wFunctionCd == FunctionCd && q.wActionType == "COPY" && q.wActionType != "MENU").Any()) {
                    IsShowCopy = Visibility.Visible;
                }
                UcStrCounterAndAccountVM.IsEnable = true;
                HotelBookingRId = ParamIn.bRowID;
                HotelRequestID = (ParamIn.bData as GetHotelBookingRequestResult).RowID;

                if (__statusList == null)
                    __statusList = Helper.Utils.GetLookupList("HOTEL_BOOKING_STATUS", false, false);

                _taskList.Add(Task.Factory.StartNew(() => LoadDropDown()));

                Quantity = (ParamIn.bData as GetHotelBookingRequestResult).wNumberOfRoom;
                Status = (ParamIn.bData as GetHotelBookingRequestResult).wStatus;
                IsBusy = true;
                try {
                    _taskList.Add(Task.Factory.StartNew(() => LoadTravelAgencyInvoicData()));

                    GetBookingHotelRt _rt = new GetBookingHotelRt() {
                        bPageNum = 1,
                        bPageSize = 999,
                        pHotelRequestRid = HotelRequestID,
                        bLangCd = LoginInfo.wUsrSysLang,
                        bIp = LoginInfo.wCurrentIp
                    };

                    if (HotelBookingRId > 0) {
                        _rt.pHotelBookingRid = HotelBookingRId;
                        _rt.pHotelRequestRid = null;
                    }

                    GetBookingHotelRp _u = await __repository.GetBookingHotelAsync(_rt);

                    if (_u.msg == "OK") {
                        GetBookingHotelResult[] _lst = _u.wLst;
                        BookingHotelResult = new ObservableCollection<GetBookingHotelResult>(_lst)[0];
                        Status = BookingHotelResult.wBookingStatus;
                        await LoadBookingData(BookingHotelResult.wBookingRid);
                        //_taskList.Add(Task.Factory.StartNew(() => LoadBookingData(BookingHotelResult.wBookingRid)));  -- 加上這句的話，UcAgentVM 會 hang 機，具體原因會由 sum 兄幫忙找, 目前解決辦法為 移走 task..

                        HotelBookingRId = BookingHotelResult.RowID;
                        BedType = BookingHotelResult.wBedType;
                        Region = BookingHotelResult.wRegion;

                        if (!string.IsNullOrEmpty(Region) && RegionLst != null && RegionLst.Count > 0) {
                            SelectedRegion = RegionLst.Where(dl => dl.Key == Region).FirstOrDefault();
                        }

                        PaymentMethod = BookingHotelResult.wPaymentMethod;
                        StartDate = BookingHotelResult.wStartDate;
                        EndDate = BookingHotelResult.wEndDate;
                        DayOfStay = BookingHotelResult.wDayOfStay;
                        Quantity = BookingHotelResult.wQuantity;
                        TravelAgencyRid = BookingHotelResult.wTravelAgencyRid;
                        IsUseAgentHotel = BookingHotelResult.wIsAgentHotel == 'Y';
                        IsUseTravelAgency = BookingHotelResult.wUseTravelAgency == 'Y';
                        HotelBookingNo = BookingHotelResult.wRefNo;
                        //IsLockPage = ((LoginInfo.wServiceCounterRid != BookingHotelResult.wCounterRid) && !IsCentralServiceCounter());
                        //所以场馆的人都可以編輯
                        //if (IsLockPage) {
                        //    LockPage();
                        //}

                        _taskList.Add(Task.Factory.StartNew(() => LoadRoomBookingData()));

                        if ((Status == "P" && BookingHotelResult.wRequestRid < 1) || Status == "C")
                            IsEnableHotelBooking = true;

                        LockUnLockFields();
                        SetBookingRecord();
                        KeepOldValues();

                        //UC TaskSheetLst
                        if (BookingHotelResult.RowID > 0) {
                            IsVisAddMode = Visibility.Visible;
                            TaskSheetLstRt.pRelatedRid = BookingHotelResult.wBookingRid;
                            TaskSheetLstRt.pRelatedType = "eBooking";
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                    }
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
                } finally {
                    IsBusy = false;
                }
            } else if (ParamIn.bActionType.Equals(ActionType.COPY)) {
                _taskList.Add(Task.Factory.StartNew(() => LoadDropDown()));
                BookingHotelResult = new GetBookingHotelResult();
                ActionBookingHotelRt tempActionBookingHotelDataCopy = (ParamIn.bData as ActionBookingHotelRt);
                if (tempActionBookingHotelDataCopy != null) {
                    //Load 场馆和户口
                    await LoadBookingDataCopy(tempActionBookingHotelDataCopy);
                    //Load 预订资料
                    PaymentMethod = tempActionBookingHotelDataCopy.pBookingHotelResult.wPaymentMethod;
                    Region = tempActionBookingHotelDataCopy.pBookingHotelResult.wRegion;
                    if (!string.IsNullOrEmpty(Region) && RegionLst != null && RegionLst.Count > 0) {
                        SelectedRegion = RegionLst.Where(dl => dl.Key == Region).FirstOrDefault();
                    }
                    TravelAgencyRid = tempActionBookingHotelDataCopy.pBookingHotelResult.wTravelAgencyRid;
                    IsUseAgentHotel = tempActionBookingHotelDataCopy.pBookingHotelResult.wIsAgentHotel == 'Y';
                    IsUseTravelAgency = tempActionBookingHotelDataCopy.pBookingHotelResult.wUseTravelAgency == 'Y';
                    Quantity = tempActionBookingHotelDataCopy.pBookingHotelResult.wQuantity;
                    StartDate = tempActionBookingHotelDataCopy.pBookingHotelResult.wStartDate;
                    EndDate = tempActionBookingHotelDataCopy.pBookingHotelResult.wEndDate;
                    DayOfStay = tempActionBookingHotelDataCopy.pBookingHotelResult.wDayOfStay;
                    BedType = tempActionBookingHotelDataCopy.pBookingHotelResult.wBedType;
                    BookingHotelResult.wRemark = tempActionBookingHotelDataCopy.pBookingHotelResult.wRemark;
                }
                SetBookingRecord();
                KeepOldValues();
                IsEnableBookingDetails = true;
                UcStrCounterAndAccountVM.IsEnable = true;
                UcStrCounterAndAccountVM.IsEditMode = true;
                UCDebitDateVM.IsEnable = true;
                UCDebitDateVM.wDebitDate = RollsMary.Share.Utils.Now;
                UCDebitDateVM.wExpenseDateTime = RollsMary.Share.Utils.Now;
                if (__statusList == null)
                    __statusList = Helper.Utils.GetLookupList("HOTEL_BOOKING_STATUS", false, false);
                if (string.IsNullOrEmpty(Status)) { DisplayStatus("P"); }
                ParamIn.bData = null;
                ParamIn.bActionType = ActionType.INSERT;
            }

            if (ParamIn != null) {
                this.PageActionType = ParamIn.bActionType;

                if (UcStrCounterAndAccountVM != null)
                    UcStrCounterAndAccountVM.PageActionType = this.PageActionType;
            }

            Task.WaitAll(_taskList.ToArray());

            UcStrCounterAndAccountVM.IsInitState = false;
            base.Preload();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetTravelAgencyInvoiceResult);
        }

        public override void Run_ResetCommand() {
            base.Run_ResetCommand();
        }

        public override void Run_SaveCommand() {
            try {
                IsBusy = true;
                SetBookingDetailObject();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Hotel Booking", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.HOTELBOOKINGDTL;
            ModuleTitle = "HOTELBOOKINGDTL";
            TitleName = Lang.typeHOTELBOOKINGDTL_Core;
            base.Set_ViewModel();
        }

        #endregion OVERRIDE FUNCTIONS

        #region EVENTS

        private void __ucDebitDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDebitDateViewModel" + "_" + e.PropertyName);
        }

        private void __ucStrCounterAndAccountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcStrCounterAndAccountViewModel" + "_" + e.PropertyName);
        }

        private void __ucStrCounterAndAccountVM_UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    TaskSheetLstRt.pRelateAgentCodeIn = __ucStrCounterAndAccountVM.UcAgentVM.wAgentCodeIn;
                    break;
            }
        }

        private void __ucTaskSheetLstViewModel_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcTravelPackageViewModel" + "_" + e.PropertyName);
        }

        #endregion EVENTS

        #region ASYNC CALLS

        private async void LoadBookingHotelData() {
            IsBusy = true;
            try {
                IsInitState = true;
                GetBookingHotelRt _rt = new GetBookingHotelRt() {
                    bPageNum = 1,
                    bPageSize = 999,
                    pHotelRequestRid = HotelRequestID,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                if (HotelBookingRId > 0) {
                    _rt.pHotelBookingRid = HotelBookingRId;
                    _rt.pHotelRequestRid = null;
                }

                GetBookingHotelRp _u = await __repository.GetBookingHotelAsync(_rt);
                if (_u.msg == "OK") {
                    GetBookingHotelResult[] _lst = _u.wLst;
                    BookingHotelResult = new ObservableCollection<GetBookingHotelResult>(_lst)[0];
                    Status = BookingHotelResult.wBookingStatus;
                    HotelBookingRId = BookingHotelResult.RowID;
                    BedType = BookingHotelResult.wBedType;
                    Region = BookingHotelResult.wRegion;
                    if (!string.IsNullOrEmpty(BookingHotelResult.wRegion) && RegionLst != null && RegionLst.Count > 0) {
                        SelectedRegion = RegionLst.Where(dl => dl.Key == BookingHotelResult.wRegion).FirstOrDefault();
                    }
                    PaymentMethod = BookingHotelResult.wPaymentMethod;
                    StartDate = BookingHotelResult.wStartDate;
                    EndDate = BookingHotelResult.wEndDate;
                    DayOfStay = BookingHotelResult.wDayOfStay;
                    Quantity = BookingHotelResult.wQuantity;
                    TravelAgencyRid = BookingHotelResult.wTravelAgencyRid;
                    IsUseAgentHotel = BookingHotelResult.wIsAgentHotel == 'Y';
                    IsUseTravelAgency = BookingHotelResult.wUseTravelAgency == 'Y';
                    HotelBookingNo = BookingHotelResult.wRefNo;

                    if (!string.IsNullOrWhiteSpace(BookingHotelResult.wRefNo)) {
                        if (ParamIn.bData != null) {
                            (ParamIn.bData as GetHotelBookingRequestResult).wBookingRowID = HotelBookingRId;
                            (ParamIn.bData as GetHotelBookingRequestResult).wRefNo = BookingHotelResult.wRefNo;
                        }
                        HotelBookingNo = BookingHotelResult.wRefNo;
                    }
                    KeepOldValues();

                    //新增酒店預訂成功，顯示工作日誌，并設置日誌的關聯值
                    this.IsVisAddMode = Visibility.Visible;
                    this.TaskSheetLstRt.pRelatedRid = BookingHotelResult.wBookingRid;
                    this.TaskSheetLstRt.pRelatedType = "eBooking";
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
                IsInitState = false;
            }
        }

        private async void SetBookingDetailObject() {
            ActionBookingHotelRt _rt = new ActionBookingHotelRt();
            _rt.pBookingResult = GetBookingResultRecord();
            _rt.pBookingHotelResult = GetHotelBookingDetails();
            _rt.bActionType = ParamIn.bActionType == ActionType.INSERT ? 'I' : 'U';
            _rt.bMainCompNo = LoginInfo.wCompMainNo;
            _rt.bNonceToken = __nonceGuid;
            _rt.bIp = LoginInfo.wCurrentIp;

            //输入经手人之后再取值
            _rt.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
            _rt.pBookingHotelResult.wUpdBy = base.UpdateUserRid ?? 0;

            //datime 转string 转到WCF 解决时区
            _rt.pBookingResult.wCancelDate = _rt.pBookingResult.wCancelDt?.ToString(ConstantString.STR_DATETIME) ?? null;
            _rt.pBookingResult.wDepositDebitDate = _rt.pBookingResult.wDepositDebitDt.ToString(ConstantString.STR_DATE) ?? null;
            _rt.pBookingResult.wCancelDebitDate = _rt.pBookingResult.wCancelDebitDt?.ToString(ConstantString.STR_DATE) ?? null;
            _rt.pBookingResult.wDebitDate = _rt.pBookingResult.wDebitDt.ToString(ConstantString.STR_DATE) ?? null;
            _rt.pBookingHotelResult.wStartDt = _rt.pBookingHotelResult.wStartDate.ToString(ConstantString.STR_DATE) ?? null;
            _rt.pBookingHotelResult.wEndDt = _rt.pBookingHotelResult.wEndDate.ToString(ConstantString.STR_DATE) ?? null;
            _rt.pBookingResult.wExpDateTime = _rt.pBookingResult.wExpDt.ToString(ConstantString.STR_DATETIME) ?? null;

            //SetDefualtValue(_rt);
            ActionBookingHotelRp _rp = await Task.Factory.StartNew(() => __repository.ActionBookingHotel(_rt, ParamIn.bActionType));
            ParamOut = ParamIn;
            if (_rp.msg.Equals("OK")) {
                if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                    HotelBookingRId = (long)_rp.pHotelBookingRId;
                }
                LoadBookingHotelData();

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
            if (__bookingHotelOldData == null)
                return false;
            __bookingHotelOldData.wIsAgentHotel = __bookingHotelOldData.wIsAgentHotel == 'Y' ? 'Y' : 'N';
            if (__bookingHotelOldData.wRegion != Region ||
                __bookingHotelOldData.wIsAgentHotel != (IsUseAgentHotel ? 'Y' : 'N') ||
                __bookingHotelOldData.wTravelAgencyRid != TravelAgencyRid ||
                (Quantity.HasValue && __bookingHotelOldData.wQuantity > 0 && __bookingHotelOldData.wQuantity != Quantity) ||
                __bookingHotelOldData.wStartDate != StartDate ||
                __bookingHotelOldData.wEndDate != EndDate ||
                __bookingHotelOldData.wBedType != BedType ||
                __bookingHotelOldData.wPaymentMethod != PaymentMethod ||
                __bookingHotelOldData.wRemark != BookingHotelResult.wRemark) {
                return true;
            }
            if (UCDebitDateVM.wDebitDate != __setBookingResultOldData.wDebitDt ||
                UCDebitDateVM.wExpenseDateTime != __setBookingResultOldData.wExpDt)
                return true;
            return false;
        }

        private void CopyOrderDate(Object pRecord) {
            if (HotelBookingRId < 1) {
                MessageBox.Show(Lang.msg_saveHotelBookingFirst);
                return;
            }
            ActionBookingHotelDataCopy = new ActionBookingHotelRt() { bIp = LoginInfo.wCurrentIp };
            ActionBookingHotelDataCopy.pBookingResult = GetBookingResultRecord();
            ActionBookingHotelDataCopy.pBookingHotelResult = GetHotelBookingDetails();
            Before_CloseCommand();
            base.Run_CloseCommand();
            ModelBase _param = new ModelBase() { bRowID = ParamIn.bRowID, bData = ActionBookingHotelDataCopy, bActionType = ActionType.COPY, bFunctionCd = ViewModelCode.HOTELBOOKINGDTL };
            CreatePopup(typeof(HotelBookingDtlView), "", _param, true, ActionType.INSERT);
        }

        private void DisplayStatus(string pStatus) {
            if (!string.IsNullOrWhiteSpace(pStatus) && __statusList != null && __statusList.Count > 0)
                StatusName = __statusList.FirstOrDefault(x => x.Key == pStatus).Title;
        }

        private void EditRoomRoomBookingRecord(object pRecord) {
            GetRoomBookingLstByHotelRidResult _result = pRecord as GetRoomBookingLstByHotelRidResult;
            ModelBase _param = new ModelBase() { bRowID = _result.RowID, bData = _result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.HOTELBOOKINGDTL };
            CreatePopup(typeof(RoomBookingDtlView), "", _param, true, ActionType.UPDATE);
            LoadBookingHotelData();
            LoadRoomBookingData();
            LoadTravelAgencyInvoicData();
        }

        private void EditTravelAgencyInvoicRecord(object pRecord) {
            GetTravelAgencyInvoiceResult _result = pRecord as GetTravelAgencyInvoiceResult;
            ModelBase _param = new ModelBase() { bRowID = _result.RowID, bData = _result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.TRAVELAGENCYINVOICEDTL };
            CreatePopup(typeof(TravelAgencyInvoiceDtlView), "", _param, true, ActionType.UPDATE);
            //LoadBookingHotelData();
            //LoadRoomBookingData();
            LoadTravelAgencyInvoicData();
        }

        private SetBookingResult GetBookingResultRecord() {
            SetBookingResult _setBookingResult = new SetBookingResult();

            _setBookingResult.wDebitDt = UCDebitDateVM.wDebitDate == null ? RollsMary.Share.Utils.Now : (DateTime)UCDebitDateVM.wDebitDate;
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
            //_setBookingResult.wUpdBy = (long)LoginInfo.wUserRid;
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
            return _setBookingResult;
        }

        private GetBookingHotelResult GetHotelBookingDetails() {
            CalculateDayOfStay(StartDate.Date, EndDate.Date);
            return new GetBookingHotelResult() {
                RowID = HotelBookingRId,
                wRequestRid = HotelRequestID,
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
                //wUpdBy = (long)LoginInfo.wUserRid,
                wUpdBy = base.UpdateUserRid ?? 0,
                wUpdDt = RollsMary.Share.Utils.Now,
                wCounterRid = LoginInfo.wServiceCounterRid
            };
        }

        private bool IsCentralServiceCounter() {
            mSysTableModel _item = SysInfo.mSysTable.FirstOrDefault(p => p.wItemCode.Equals("CENTRAL_COUNTER"));
            bool _isCentralServiceCounter = false;
            if (_item != null && _item.wValue != null) {
                _isCentralServiceCounter = (LoginInfo.wServiceCounterRid == Convert.ToInt64(_item.wValue));
            }
            return _isCentralServiceCounter;
        }

        private void KeepOldValues() {
            __bookingHotelOldData = (GetBookingHotelResult)RollsMary.Share.Utils.CloneObject(BookingHotelResult);
            __bookingHotelOldData.wPaymentMethod = PaymentMethod;
            __bookingHotelOldData.wDayOfStay = DayOfStay;
            __bookingHotelOldData.wBedType = BedType;
            __bookingHotelOldData.wRemark = BookingHotelResult.wRemark;
            __setBookingResultOldData = (SetBookingResult)RollsMary.Share.Utils.CloneObject(GetBookingResultRecord());
            UcStrCounterAndAccountVM.SetOldObject();
        }

        private async Task LoadBookingData(long pBookingRid) {
            if (BookingHotelResult != null) {
                UcStrCounterAndAccountVM.IsEditMode = true;
                IsBusy = true;
                try {
                    GetBookingRp _rp = __repository.GetBooking(new GetBookingRt() { pBookingId = pBookingRid, bIp = LoginInfo.wCurrentIp });
                    if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {
                        BookingResultData = _rp.wLst.FirstOrDefault();
                        UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = "Y";
                        UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = "Y";
                        await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(BookingResultData.wDebitCounterRid, BookingResultData.wReqCounterRid, BookingResultData.wReqAgentCodeIn,
                        BookingResultData.wDebitAgentCodeIn, BookingResultData.wAsstBooker, BookingResultData.wAssBookerTel,
                        BookingResultData.wReqCustomerRid, BookingResultData.wReqDepartment, BookingResultData.wReqUserRid,
                        BookingResultData.wDebitCustomerRid, BookingResultData.wApprovalAgentCodeIn,
                        BookingResultData.wAsstBookerEmail, BookingResultData.wDeptFollwedCd, BookingResultData.wStaffFollwedRid,
                        BookingResultData.wStaffTelephone, BookingResultData.wOwnerAuthTelephone, BookingResultData.wDepositAmt);
                        UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = string.Empty;
                        UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = string.Empty;

                        UCDebitDateVM.wDebitDate = BookingResultData.wDebitDt;
                        //UCDebitDateVM.wExpenseDateTime = BookingResultData.wExpDt;
                        UCDebitDateVM.wExpenseDateTime = string.IsNullOrEmpty(BookingResultData.wExpDateTime) ? BookingResultData.wExpDt : Convert.ToDateTime(BookingResultData.wExpDateTime);

                        UcStrCounterAndAccountVM.SetOldObject();
                    }
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wBookingAirTicket, ParamIn.bActionType.ToString(), ex.Message));
                } finally {
                    IsBusy = false;
                }
            }
        }

        private async Task LoadBookingDataCopy(ActionBookingHotelRt tempActionBookingHotelDataCopy) {
            await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(tempActionBookingHotelDataCopy.pBookingResult.wDebitCounterRid, tempActionBookingHotelDataCopy.pBookingResult.wReqCounterRid,
                tempActionBookingHotelDataCopy.pBookingResult.wReqAgentCodeIn,
                tempActionBookingHotelDataCopy.pBookingResult.wDebitAgentCodeIn, tempActionBookingHotelDataCopy.pBookingResult.wAsstBooker, tempActionBookingHotelDataCopy.pBookingResult.wAssBookerTel,
                tempActionBookingHotelDataCopy.pBookingResult.wReqCustomerRid, tempActionBookingHotelDataCopy.pBookingResult.wReqDepartment, tempActionBookingHotelDataCopy.pBookingResult.wReqUserRid,
                tempActionBookingHotelDataCopy.pBookingResult.wDebitCustomerRid, tempActionBookingHotelDataCopy.pBookingResult.wApprovalAgentCodeIn,
                tempActionBookingHotelDataCopy.pBookingResult.wAsstBookerEmail, tempActionBookingHotelDataCopy.pBookingResult.wDeptFollwedCd, tempActionBookingHotelDataCopy.pBookingResult.wStaffFollwedRid,
                tempActionBookingHotelDataCopy.pBookingResult.wStaffTelephone, tempActionBookingHotelDataCopy.pBookingResult.wOwnerAuthTelephone, tempActionBookingHotelDataCopy.pBookingResult.wDepositAmt);
        }

        private void LoadDropDown() {
            PaymentMethodLst = Helper.Utils.GetLookupList("PAYMENT_TYPE_HOTEL");
            RegionLst = Helper.Utils.GetLookupList("REGION").ToList();
            BedTypeLst = Helper.Utils.GetLookupList("BED_TYPE").ToList();
            if (!string.IsNullOrEmpty(LoginInfo.wServiceCounterRegionCd) && RegionLst != null && RegionLst.Count > 0 && ParamIn.bActionType.Equals(ActionType.INSERT)) {
                SelectedRegion = RegionLst.Where(dl => dl.Key == LoginInfo.wServiceCounterRegionCd).FirstOrDefault();
            }
            IsBusy = true;
            try {
                GetTravelAgencyListRt _rt = new GetTravelAgencyListRt() {
                    pStatus = 'A',
                    bLangCd = LoginInfo.wUsrSysLang,
                    bPageNum = 1,
                    bPageSize = 999,
                    bIp = LoginInfo.wCurrentIp
                };
                List<Option> _travelAgencyLst = new List<Option>();
                GetTravelAgencyListRp _u = __repository.GetTravelAgencyList(_rt);

                if (_u.msg.Equals("OK") && _u.wLst.Count() > 0) {
                    foreach (GetTravelAgencyList_BookingResult item in _u.wLst.Where(l => l.wIsHotel == 'Y').ToList()) {
                        _travelAgencyLst.Add(new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() });
                    }
                    TravelAgencyLst = _travelAgencyLst;
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadRoomBookingData() {
            IsBusy = true;
            try {
                GetRoomBookingLstByHotelRidRt _rt = new GetRoomBookingLstByHotelRidRt() {
                    pBookingHotelRid = HotelBookingRId,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
                GetRoomBookingLstByHotelRidRp _u = __repository.GetRoomBookingLstByHotelRid(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetRoomBookingLstByHotelRidResult[] _lst = _u.wLst;
                        RoomBookingDetailsResult = new ObservableCollection<GetRoomBookingLstByHotelRidResult>(_lst);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadTravelAgencyInvoicData() {
            IsBusy = true;
            try {
                GetTravelAgencyInvoiceRt _rt = new GetTravelAgencyInvoiceRt() {
                    pStatus = ' ',
                    bLangCd = LoginInfo.wUsrSysLang,
                    pHotelBookingRid = HotelBookingRId,
                    bPageNum = 1,
                    bPageSize = 999,
                    pHotelRid = -1,
                    pTravelAgencyInvoiceRefNo = "",
                    pAgentCodeIn = "",
                    bIp = LoginInfo.wCurrentIp
                };
                GetTravelAgencyInvoiceRp _u = __repository.GetTravelAgencyInvoice(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetTravelAgencyInvoiceResult[] _lst = _u.wLst;
                        TravelAgencyInvoiceResult = new ObservableCollection<GetTravelAgencyInvoiceResult>(_lst);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LockPage() {
            Set_CommandEnable(CommandLst.SaveCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.PrintCommand, false);
        }

        private void LockUnLockFields() {
            //Option status = __statusList.Where(x => x.Title.ToLower() == Status.ToLower()).FirstOrDefault();

            if ((Status ?? "p").ToLower().Equals("p")) { // In progress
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
            } else if (Status.ToLower().Equals("c")) { // Completed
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
            } else if (Status.ToLower().Equals("cl")) { // Cancelled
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
            } else if (Status.ToLower().Equals("pc")) { // Partially Completed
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
            } else if (Status.ToLower().Equals("pu")) { // Partially Completed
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
            } else if (Status.ToLower().Equals("uq")) { // Unqualified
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

        private void OnDeleteData(GetTravelAgencyInvoiceResult pRecord) {
            IsBusy = true;
            try {
                IsBusy = true;
                GetTravelAgencyInvoiceResult result = pRecord;
                List<SetTravelAgencyInvoiceResult> list = new List<SetTravelAgencyInvoiceResult>();
                list.Add(
                     new SetTravelAgencyInvoiceResult {
                         RowID = result.RowID,
                         wStatus = 'T',
                         wUpdDt = RollsMary.Share.Utils.Now,
                         //wUpdBy = LoginInfo.wUserRid.GetValueOrDefault(),
                         wUpdBy = base.UpdateUserRid ?? 0,
                     });

                SetTravelAgencyInvoiceRt rt = new SetTravelAgencyInvoiceRt();
                rt.pLst = list.ToArray();
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                rt.bIp = LoginInfo.wCurrentIp;
                SetTravelAgencyInvoiceRp _rp = __repository.SetTravelAgencyInvoice(rt, ActionType.DELETE);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Information, string.Format("{0} {1} - {2}", Lang.typeTRAVELAGENCYINVOICEDTL_Core, ActionType.DELETE, Lang.global_msgOperateSettleDeleted));
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", Lang.typeTRAVELAGENCYINVOICEDTL_Core, ex.Message));
            } finally {
                IsBusy = false;
            }
            LoadTravelAgencyInvoicData();
        }

        private void RemoveTravelAgency(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, ViewModelCode.TRAVELAGENCYINVOICELST);
            }
        }

        private void RoomBookingCommand(object pRecord) {
            if (HotelBookingRId < 1) {
                MessageBox.Show(Lang.msg_saveHotelBookingFirst);
            } else {
                GetRoomBookingDetailsResult RoomBookingRecord = new GetRoomBookingDetailsResult();
                RoomBookingRecord.wRequestRid = HotelRequestID;
                RoomBookingRecord.wHotelBookingRid = HotelBookingRId;
                RoomBookingRecord.wHotelName = (ParamIn.bData as GetHotelBookingRequestResult)?.wHotelCodeSCV;
                ModelBase _param = new ModelBase() { bRowID = HotelBookingRId, bData = RoomBookingRecord, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.ROOMBOOKINGDETAILS };
                CreatePopup(typeof(RoomBookingDtlView), "", _param, true, ActionType.INSERT, true, false);
                LoadBookingHotelData();
                LoadRoomBookingData();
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

            BookingResultData.wDebitDt = UCDebitDateVM.wDebitDate == null ? RollsMary.Share.Utils.Now : (DateTime)UCDebitDateVM.wDebitDate;
            BookingResultData.wExpDt = UCDebitDateVM.wExpenseDateTime == null ? RollsMary.Share.Utils.Now : (DateTime)UCDebitDateVM.wExpenseDateTime;
        }

        private void TravelAgencyInvoiceCommand() {
            if (HotelBookingRId < 1) {
                MessageBox.Show(Lang.msg_saveHotelBookingFirst);
            } else {
                GetTravelAgencyInvoiceResult _travelAgencyInvoiceResult = new GetTravelAgencyInvoiceResult() {
                    wDayOfStay = DayOfStay,
                    wStartDate = StartDate,
                    wEndDate = EndDate,
                    wHotelBookingRid = HotelBookingRId,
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
                ModelBase _param = new ModelBase() { bRowID = -1, bData = _travelAgencyInvoiceResult, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.TRAVELAGENCYINVOICEDTL };
                CreatePopup(typeof(TravelAgencyInvoiceDtlView), "", _param, true, ActionType.INSERT);
            }
        }
        #endregion PRIVATE FUNCTIONS

        #region PUBLIC FUNCTIONS
        //public void SetDefualtValue(ActionBookingHotelRt rt) {
        //    if (Status == null || Status == "P") {
        //        rt.pBookingResult.wReqDepartment = rt.pBookingResult.wReqDepartment == "" ? "-1" : rt.pBookingResult.wReqDepartment;
        //        rt.pBookingHotelResult.wQuantity = Quantity == 0 || Quantity == null ? 0 : (int)Quantity;
        //        rt.pBookingHotelResult.wPaymentMethod = rt.pBookingHotelResult.wPaymentMethod == null || rt.pBookingHotelResult.wPaymentMethod == "" ? "DA" : PaymentMethod;
        //        rt.pBookingHotelResult.wRegion = Region == "" || Region == null ? "" : Region;
        //    }
        //}
        #endregion PUBLIC FUNCTIONS
    }
}