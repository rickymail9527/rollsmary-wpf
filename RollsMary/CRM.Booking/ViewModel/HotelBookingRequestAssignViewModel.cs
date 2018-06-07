using CRM.Booking.BookingService;
using CRM.Booking.Model;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Share.ShareService;
using CRM.Share.View;
using CRM.Share.ViewModel;
using CRM.Share.ViewModel.UserControls;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Timers;
using System.Windows;
using System.Windows.Data;
using System.Windows.Input;

namespace CRM.Booking.ViewModel {
    public class HotelBookingRequestAssignViewModel : BookingBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucStrCounterAndAccountVM != null) {
                __ucStrCounterAndAccountVM.PropertyChanged -= UcStrCounterAndAccountVM_PropertyChanged;
                __ucStrCounterAndAccountVM.Cleanup();
            }
            if (_ucDateVM != null) {
                _ucDateVM.PropertyChanged -= UcDateVM_PropertyChanged;
                _ucDateVM.Cleanup();
            }
            if (_ucDebitDateVM != null) {
                _ucDebitDateVM.PropertyChanged -= UcDebitDateVM_PropertyChanged;
                _ucDebitDateVM.Cleanup();
            }
            if (__ucAgentVM != null) {
                __ucAgentVM.PropertyChanged -= UcAgentVM_PropertyChanged;
                __ucAgentVM.Cleanup();
            }

            if (__ucUpdatedbyVM != null)
                __ucUpdatedbyVM.PropertyChanged -= UcUpdatedbyVM_PropertyChanged;

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<HotelBookingRequestAssignViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IBookingRepository __repository;
        private List<GetHotelRequestDtlResult> __hotelRequestListOldData;
        private SetHotelRequestResult __setHotelRequestOldData;
        #endregion private properties.

        #region PUBLIC PROPERTIES
        private UcAgentViewModel __ucAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (__ucAgentVM == null) {
                    __ucAgentVM = new UcAgentViewModel(this.FunctionCd);
                    __ucAgentVM.PropertyChanged += UcAgentVM_PropertyChanged;
                    __ucAgentVM.wAgentCodeText = Lang.wAgentCodeIn;
                    __ucAgentVM.IsShowAgentRemark = false;
                }
                return __ucAgentVM;
            }
        }

        private UcDebitDateViewModel _ucDebitDateVM;
        public UcDebitDateViewModel UCDebitDateVM {
            get {
                //Load when using control
                if (_ucDebitDateVM == null) {
                    _ucDebitDateVM = new UcDebitDateViewModel();
                    _ucDebitDateVM.PropertyChanged += UcDebitDateVM_PropertyChanged;
                }
                return _ucDebitDateVM;
            }
        }

        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get {
                //Load when using control
                if (__ucUpdatedbyVM == null) {
                    __ucUpdatedbyVM = new UcUpdatedbyViewModel();
                    __ucUpdatedbyVM.PropertyChanged += UcUpdatedbyVM_PropertyChanged;
                }
                return __ucUpdatedbyVM;
            }
        }

        private UcDateViewModel _ucDateVM;
        public UcDateViewModel UcDateVM {
            get {
                //Load when using control
                if (_ucDateVM == null) {
                    _ucDateVM = new UcDateViewModel();
                    _ucDateVM.PropertyChanged += UcDateVM_PropertyChanged;
                    _ucDateVM.IsShowYear = false;
                    _ucDateVM.IsShowYearMth = false;
                    _ucDateVM.IsShowDateText = false;
                    _ucDateVM.IsShowDate = true;
                    _ucDateVM.IsShowTime = true;
                }
                return _ucDateVM;
            }
        }

        private UcStrCounterAndAccountViewModel __ucStrCounterAndAccountVM;
        public UcStrCounterAndAccountViewModel UcStrCounterAndAccountVM {
            get {
                //Load when using control
                if (__ucStrCounterAndAccountVM == null) {
                    __ucStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Visible, false, false);
                    __ucStrCounterAndAccountVM.PropertyChanged += UcStrCounterAndAccountVM_PropertyChanged;
                }
                return __ucStrCounterAndAccountVM;
            }
            set { Set(() => UcStrCounterAndAccountVM, ref __ucStrCounterAndAccountVM, value); }
        }



        private string __hotelBookingLink;
        public string HotelBookingLink {
            get { return __hotelBookingLink; }
            set { Set(() => HotelBookingLink, ref __hotelBookingLink, value); }
        }

        private string __wCreatedBy;
        public string wCreatedBy {
            get { return __wCreatedBy; }
            set { Set(() => wCreatedBy, ref __wCreatedBy, value); }
        }

        private string __requestNumber;
        public string RequestNumber {
            get { return __requestNumber; }
            set { Set(() => RequestNumber, ref __requestNumber, value); }
        }

        private int __numberOfRoom;
        public int NumberOfRoom {
            get { return __numberOfRoom; }
            set { Set(() => NumberOfRoom, ref __numberOfRoom, value < 0 ? 0 : value); }
        }

        private long __serviceCounterId;
        public long ServiceCounterId {
            get { return __serviceCounterId; }
            set { Set(() => ServiceCounterId, ref __serviceCounterId, value); }
        }

        private string __bedType;
        public string BedType {
            get { return __bedType; }
            set { Set(() => BedType, ref __bedType, value); }
        }

        private string __remark;
        public string Remark {
            get { return __remark; }
            set { Set(() => Remark, ref __remark, value); }
        }

        private string __status;
        public string Status {
            get { return __status; }
            set {
                if (Set(() => Status, ref __status, value)) {
                    if (Status == "CL" || Status == "RF") {
                        this.IsCancelVisible = true;
                        this.wCancelDate = DateTime.Now;
                        this.LoadCancelReasonDropDown();
                    } else {
                        this.IsCancelVisible = false;
                    }

                    //是否可修改房間數量
                    this.RaisePropertyChanged("CanAssignHotelQuantity");
                }
            }
        }

        //處理中、部份完成狀態下可以修改可提供房間數量
        public bool CanAssignHotelQuantity => this.Status == "P" || this.Status == "PC";

        private string __region;
        public string Region {
            get { return __region; }
            set { Set(() => Region, ref __region, value); }
        }

        private int __dayOfStay;
        public int DayOfStay {
            get { return __dayOfStay; }
            set { Set(() => DayOfStay, ref __dayOfStay, value); }
        }

        private DateTime __startDate;
        public DateTime StartDate {
            get { return __startDate; }
            set {
                Set(() => StartDate, ref __startDate, value);
                DayOfStay = StartDate <= EndDate ? (int)(EndDate - StartDate).TotalDays : 0;

                if (EndDate < StartDate) {
                    EndDate = StartDate;
                }
            }
        }

        private DateTime __endDate;
        public DateTime EndDate {
            get { return __endDate; }
            set {
                Set(() => EndDate, ref __endDate, value);
                DayOfStay = StartDate <= EndDate ? (int)(EndDate - StartDate).TotalDays : 0;
            }
        }

        private bool __isEnabled;
        public bool IsEnabled {
            get { return __isEnabled; }
            set { Set(() => IsEnabled, ref __isEnabled, value); }
        }

        private bool __isLocked;
        public bool IsLocked {
            get { return __isLocked; }
            set { Set(() => IsLocked, ref __isLocked, value); }
        }

        private bool __isLinkVisible;
        public bool IsLinkVisible {
            get { return __isLinkVisible; }
            set { Set(() => IsLinkVisible, ref __isLinkVisible, value); }
        }

        private long __hotelRequestId;
        public long HotelRequestId {
            get { return __hotelRequestId; }
            set { Set(() => HotelRequestId, ref __hotelRequestId, value); }
        }

        private bool __isAgentHotel;
        public bool IsAgentHotel {
            get { return __isAgentHotel; }
            set { Set(() => IsAgentHotel, ref __isAgentHotel, value); }
        }

        private List<Option> __regionLst;
        public List<Option> RegionLst {
            get { return __regionLst; }
            set { Set(() => RegionLst, ref __regionLst, value); }
        }

        private Timer __timer;
        public Timer Timer {
            get { return __timer; }
            set { Set(() => Timer, ref __timer, value); }
        }

        private List<Option> __bedTypeLst;
        public List<Option> BedTypeLst {
            get { return __bedTypeLst; }
            set { Set(() => BedTypeLst, ref __bedTypeLst, value); }
        }

        private string __hotelBookingNo;
        public string HotelBookingNo {
            get { return __hotelBookingNo; }
            set { Set(() => HotelBookingNo, ref __hotelBookingNo, value); }
        }

        private ObservableCollection<GetHotelRequestDtlResult> __hotelRequestData;
        public ObservableCollection<GetHotelRequestDtlResult> HotelRequestDtlData {
            get { return __hotelRequestData; }
            set { Set(() => HotelRequestDtlData, ref __hotelRequestData, value); }
        }

        private ObservableCollection<GetHotelBookingsByRequestRidResult> __getHotelBookingsByRequestRidResult;
        public ObservableCollection<GetHotelBookingsByRequestRidResult> GetHotelBookingsByRequestRidResult {
            get { return __getHotelBookingsByRequestRidResult; }
            set { Set(() => GetHotelBookingsByRequestRidResult, ref __getHotelBookingsByRequestRidResult, value); }
        }

        private ObservableCollection<GetAssignedRoomBookingDetailsResult> __assignedRoomBookingDetails;
        public ObservableCollection<GetAssignedRoomBookingDetailsResult> AssignedRoomBookingDetails {
            get { return __assignedRoomBookingDetails; }
            set {
                if (Set(() => AssignedRoomBookingDetails, ref __assignedRoomBookingDetails, value))
                    this.SetAssignedRoomBookingDetails(value, this.AssignRoomTaskSheetLst);
            }
        }

        private ObservableCollection<AssignedRoomBookingDetailsModel> __assignedRoomResult;
        public ObservableCollection<AssignedRoomBookingDetailsModel> AssignedRoomResult {
            get { return __assignedRoomResult; }
            set { Set(() => AssignedRoomResult, ref __assignedRoomResult, value); }
        }

        private ObservableCollection<GetAssignedRoomTaskSheetLstResult> __assignRoomTaskSheetLst;
        public ObservableCollection<GetAssignedRoomTaskSheetLstResult> AssignRoomTaskSheetLst {
            get { return __assignRoomTaskSheetLst; }
            set {
                if (Set(() => AssignRoomTaskSheetLst, ref __assignRoomTaskSheetLst, value)) {
                    this.SetAssignedRoomBookingDetails(this.AssignedRoomBookingDetails, value);
                }
            }
        }

        private ObservableCollection<GetHotelRequestDtlResult> __lvData;
        public ObservableCollection<GetHotelRequestDtlResult> lvData {
            get { return __lvData; }
            set { Set(() => lvData, ref __lvData, value); }
        }

        private ObservableCollection<GetHotel_BookingResult> __hotelNameLst;
        public ObservableCollection<GetHotel_BookingResult> HotelNameLst {
            get { return __hotelNameLst; }
            set { Set(() => HotelNameLst, ref __hotelNameLst, value); }
        }

        private GetHotelBookingRequestResult __hotelRequestResultData;
        public GetHotelBookingRequestResult HotelRequestResultData {
            get { return __hotelRequestResultData; }
            set { Set(() => HotelRequestResultData, ref __hotelRequestResultData, value); }
        }

        private GetRoomBookingDetailsResult __roomBookingDetailsResult;
        public GetRoomBookingDetailsResult RoomBookingDetailsResult {
            get { return __roomBookingDetailsResult; }
            set { Set(() => RoomBookingDetailsResult, ref __roomBookingDetailsResult, value); }
        }

        private bool __isEnableAcceptAgentHotel = true;
        public bool IsEnableAcceptAgentHotel {
            get { return __isEnableAcceptAgentHotel; }
            set { Set(() => IsEnableAcceptAgentHotel, ref __isEnableAcceptAgentHotel, value); }
        }

        private bool __isEnableCRMQuantity = true;
        public bool IsEnableCRMQuantity {
            get { return __isEnableCRMQuantity; }
            set { Set(() => IsEnableCRMQuantity, ref __isEnableCRMQuantity, value); }
        }

        private bool __isEnableCheckInDate = true;
        public bool IsEnableCheckInDate {
            get { return __isEnableCheckInDate; }
            set { Set(() => IsEnableCheckInDate, ref __isEnableCheckInDate, value); }
        }

        private bool __isEnableBedType = true;
        public bool IsEnableBedType {
            get { return __isEnableBedType; }
            set { Set(() => IsEnableBedType, ref __isEnableBedType, value); }
        }

        private bool __isEnableCheckOutDate = true;
        public bool IsEnableCheckOutDate {
            get { return __isEnableCheckOutDate; }
            set { Set(() => IsEnableCheckOutDate, ref __isEnableCheckOutDate, value); }
        }

        private bool __isEnableDayOfStay = true;
        public bool IsEnableDayOfStay {
            get { return __isEnableDayOfStay; }
            set { Set(() => IsEnableDayOfStay, ref __isEnableDayOfStay, value); }
        }

        private bool __isEnableAuOtherRemark = true;
        public bool IsEnableAuOtherRemark {
            get { return __isEnableAuOtherRemark; }
            set { Set(() => IsEnableAuOtherRemark, ref __isEnableAuOtherRemark, value); }
        }

        private bool __isEnableHotelBookingNo = true;
        public bool IsEnableHotelBookingNo {
            get { return __isEnableHotelBookingNo; }
            set { Set(() => IsEnableHotelBookingNo, ref __isEnableHotelBookingNo, value); }
        }

        private bool __isEnableAssignedRoomBookingDetails = true;
        public bool IsEnableAssignedRoomBookingDetails {
            get { return __isEnableAssignedRoomBookingDetails; }
            set { Set(() => IsEnableAssignedRoomBookingDetails, ref __isEnableAssignedRoomBookingDetails, value); }
        }

        private bool __isEnableQuantityAssigned = true;
        public bool IsEnableQuantityAssigned {
            get { return __isEnableQuantityAssigned; }
            set { Set(() => IsEnableQuantityAssigned, ref __isEnableQuantityAssigned, value); }
        }

        private long? __wUnqualified;
        public long? wUnqualified {
            get { return __wUnqualified; }
            set { Set(() => wUnqualified, ref __wUnqualified, value); }
        }

        private long? __wCancelBy;
        public long? wCancelBy {
            get { return __wCancelBy; }
            set { Set(() => wCancelBy, ref __wCancelBy, value); }
        }

        private bool __isCancelVisible;
        public bool IsCancelVisible {
            get { return __isCancelVisible; }
            set { Set(() => IsCancelVisible, ref __isCancelVisible, value); }
        }

        private DateTime? __wCancelDate;
        public DateTime? wCancelDate {
            get { return __wCancelDate; }
            set { Set(() => wCancelDate, ref __wCancelDate, value); }
        }

        private string _wCancelReason;
        public string wCancelReason {
            get { return _wCancelReason; }
            set {
                Set(() => wCancelReason, ref _wCancelReason, value);
                IsOtherReasonVisible = (value == "05");
            }
        }

        private bool __isOtherReasonVisible;
        public bool IsOtherReasonVisible {
            get { return __isOtherReasonVisible; }
            set { Set(() => IsOtherReasonVisible, ref __isOtherReasonVisible, value); }
        }

        private string __wOtherReason;
        public string wOtherReason {
            get { return __wOtherReason; }
            set { Set(() => wOtherReason, ref __wOtherReason, value); }
        }

        private List<Option> __unQualifiedReasonLst;
        public List<Option> UnQualifiedReasonLst {
            get { return __unQualifiedReasonLst; }
            set { Set(() => UnQualifiedReasonLst, ref __unQualifiedReasonLst, value); }
        }

        private string __lockMessage;
        public string LockMessage {
            get { return __lockMessage; }
            set { Set(() => LockMessage, ref __lockMessage, value); }
        }
        #endregion

        #region PROPERTY CHANGED EVENTS
        private void UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcAgentViewModel" + "_" + e.PropertyName);
        }

        private void UcDebitDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDebitDateViewModel" + "_" + e.PropertyName);
        }

        private void UcUpdatedbyVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcUpdatedbyViewModel" + "_" + e.PropertyName);
        }

        private void UcDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDateViewModel" + "_" + e.PropertyName);
        }

        private void UcStrCounterAndAccountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcStrCounterAndAccountViewModel" + "_" + e.PropertyName);
        }
        #endregion

        #region  ICOMMAND

        private ICommand __openHotelBooking;
        public ICommand OpenHotelBooking {
            get { return __openHotelBooking ?? (__openHotelBooking = new RelayCommand<object>((param) => OpenHotelBookingPage(param))); }
        }

        private ICommand __openRoomBooking;
        public ICommand OpenRoomBooking {
            get { return __openRoomBooking ?? (__openRoomBooking = new RelayCommand<object>((param) => OpenRoomBookingPage(param))); }
        }

        private ICommand __OpenHotelRequestRelatedBooking;
        public ICommand OpenHotelRequestRelatedBooking {
            get { return __OpenHotelRequestRelatedBooking ?? (__OpenHotelRequestRelatedBooking = new RelayCommand<AssignedRoomBookingDetailsModel>(result => this.OpenHotelRequestRelatedBookingPage(result))); }
        }

        private ICommand __rejectCommand;

        public ICommand RejectCommand {
            get { return __rejectCommand ?? (__rejectCommand = new RelayCommand<GetHotelRequestDtlResult>((param) => RejectAssignedRoom(param))); }
        }

        private ICommand __assignRemarkCommand;
        public ICommand AssignRemarkCommand {
            get { return __assignRemarkCommand ?? (__assignRemarkCommand = new RelayCommand<GetHotelRequestDtlResult>((param) => AssignedRoomRemark(param))); }
        }
        #endregion

        #region CONSTRUCTOR
        public HotelBookingRequestAssignViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.HOTELREQUESTASSIGN;
            ModuleTitle = "HOTELREQUESTASSIGN";
            TitleName = Lang.typeHOTELREQUESTASSIGN_Core;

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

            wCreatedBy = LoginInfo.wUserId;
            Status = "Incomplete";
            StartDate = DateTime.Now.Date;
            EndDate = DateTime.Now.Date;
            DayOfStay = (int)(EndDate - StartDate).TotalDays;
            NumberOfRoom = 0;
            HotelRequestResultData = new GetHotelBookingRequestResult();
            //Update code to get the Service Counter from LoginInfo object
            this.ServiceCounterId = LoginInfo.wServiceCounterRid;
            this.HotelRequestId = ParamIn.bRowID;
            LockMessage = Lang.wLocked;

            await LoadDropDownData();

            var _hasError = await this.LoadData(ParamIn.bRowID);
            if (_hasError) {
                base.PopupClose();
                return;
            }

            this.IsLocked = await CheckIsLockEnabled(ParamIn.bRowID);
            this.IsEnabled = !this.IsLocked;
            if (this.IsLocked) {
                ShowMessage(DialogType.Warning, Lang.wHotelRequestLockedWarning);
                Set_CommandEnable(CommandLst.SaveCommand, false);
            }

            UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
            UcStrCounterAndAccountVM.IsUpdate = true;
            UcStrCounterAndAccountVM.LoadData(true);
            UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;
            UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Collapsed;
            UcStrCounterAndAccountVM.IsVisibleDebitSerCounter = false;
            UcStrCounterAndAccountVM.IsUpdate = false;
            UcStrCounterAndAccountVM.IsEnable = true;

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                UcStrCounterAndAccountVM.IsEnable = true;
                var result = ParamIn.bData as GetHotelBookingRequestResult;
                Status = result.wStatus;
                HotelRequestId = result.RowID;
                HotelBookingNo = result.wRefNo;
                Region = result.wRegionCode;
                RequestNumber = result.wRequestNo;
                DayOfStay = result.wDayOfStay;
                StartDate = result.wStartDate;
                EndDate = result.wEndDate;
                BedType = result.wBedType;
                Remark = result.wRemark;
                NumberOfRoom = result.wNumberOfRoom;
                this.wUnqualified = result.wUnqualifiedRid;
                this.wCancelDate = result.wCancelDt;
                this.wCancelReason = result.wCancelReasonCd;
                this.wOtherReason = result.wOtherReason;
                this.wCancelBy = result.wCancelBy;

                UcUpdatedbyVM.wUpdByCName = result.wUpdByCName;
                UcUpdatedbyVM.wUpdDt = result.wUpdDt;
                UcUpdatedbyVM.wCreateDate = result.wCrtDt;
                UcUpdatedbyVM.wCreatedByCName = result.wCreatedByCName;

                UcUpdatedbyVM.IsShow = true;

                UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = "Y";
                UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = "Y";
                await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(result.wDebitCounterRid.GetValueOrDefault(), result.wReqCounterRid,
                         result.wAgentCodeIn, result.wDebitAgentCodeIn, result.wAsstBooker, result.wAssBookerTel,
                         result.wReqCustomerRid.GetValueOrDefault(), result.wReqDepartment, result.wReqUserRid.GetValueOrDefault(),
                         result.wDebitCustomerRid.GetValueOrDefault(), result.wApprovalAgentCodeIn,
                         result.wCoordinator, result.wIsUser, result.wUser,
                         result.wAsstBookerEmail, result.wDeptFollwedCd, result.wStaffFollwedRid, result.wStaffTelephone, result.wOwnerAuthTelephone);
                UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = string.Empty;
                UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = string.Empty;
                //强制刷新界面，否则后面的代订人电话显示不出来
                System.Windows.Forms.Application.DoEvents();
                UcStrCounterAndAccountVM.wStaffTelephone = result.wStaffTelephone;
                UcStrCounterAndAccountVM.wAssistantBookerPhn = result.wAssBookerTel;

                IsAgentHotel = Char.ToUpper(result.wIsAgentHotel) == 'Y';
                string HotelName = string.Empty;
                List<string> HotelName1 = new List<string>();

                if (!string.IsNullOrWhiteSpace(result.wHotelCodeSCV)) {
                    //取消、不達標，不允許拒絕派房
                    //控制拒绝派房按钮是否可用 --根据结果的列表的当前登录人场馆的 和 是否拒绝派房 的值设置
                    HotelRequestDtlData.Foreach(item => item.isEnabledReject = this.Status != "UQ" && this.Status != "CL" && AssignedRoomBookingDetails?.FirstOrDefault(x => x.ServiceCounterRID == LoginInfo.wServiceCounterRid && x.HotelRid == item.wHotelRid)?.IsRejected != 'Y');
                    lvData = new ObservableCollection<GetHotelRequestDtlResult>();
                    if ((HotelRequestDtlData != null) && (HotelRequestDtlData.Count > 0)) {
                        //與登錄場館匹配的數據
                        lvData = new ObservableCollection<GetHotelRequestDtlResult>(HotelRequestDtlData.Where(item => item.wCounterRid == ServiceCounterId));
                        //不顯示與登錄場館不匹配的數據
                        //與登錄場館不匹配的數據
                        //中央客戶服務部
                        //bool isCRServiceCounter = SysInfo.mServiceCounter.FirstOrDefault(counter => counter.RowID == LoginInfo.wServiceCounterRid)?.wCode == "CR";
                        //foreach (var item in HotelRequestDtlData) {
                        //    if (!(lvData.Any(l => l.wHotelCode == item.wHotelCode))) {
                        //        var value = Utils.CopyTo<GetHotelRequestDtlResult, HotelRequestDtlModel>(item);
                        //        value.IsVisible = Status != "C";
                        //        value.AssignedQty = 0;
                        //        //中央客戶服務部派房不受限制
                        //        value.IsAssignRoomEnabled = isCRServiceCounter;
                        //        lvData.Add(value);
                        //    }
                        //}
                    }
                }

                LockUnLock = Share.Global.Constants.ConstantString.HOTELREQUESTLOCK;
                TypeOfBooking = BookingType.HOTELREQUEST;

                LockUnLockFields(Status);
                UcStrCounterAndAccountVM.wStaffTelephone = result.wStaffTelephone;
                KeepOldValues();
            }

            if (ParamIn != null) {
                this.PageActionType = ParamIn.bActionType;
                UcStrCounterAndAccountVM.PageActionType = ParamIn.bActionType;
            }

            base.Preload();

            //取消、不達標，不需要權限（此兩句不可以在base.Preload()之前）
            Set_CommandEnable(CommandLst.Ext2Command, true);
            Set_CommandEnable(CommandLst.Ext3Command, true);

            this.IsBusy = false;
        }

        protected override void PreCheckUpdateActionBar() {
            if (!string.IsNullOrEmpty(LockUnLock)) {
                if (IsLocked)
                    LockUnLock = Share.Global.Constants.ConstantString.HOTELREQUESTUNLOCK;
                UpdateActionBarHandlerForHotelRequest(this.Status);
            }

            base.PreCheckUpdateActionBar();
        }

        public override bool Before_SaveCommand() {
            //取消、不達標，UnCheck
            if (this.Status == "CL" || this.Status == "UQ") {
                if (string.IsNullOrWhiteSpace(this.wCancelReason) && this.Status == "CL") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRoom, " " + Lang.wCancelReason)));
                    return false;
                }
                return true;
            }

            if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelRequestAssign, " " + Lang.wRequestAccount)));
                return false;
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM.wAgentCName))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelRequestAssign, " " + Lang.wReqCustomerRid)));
                return false;
            } else if ((string.IsNullOrEmpty(Region))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelRequestAssign, " " + Lang.wRegion)));
                return false;
            } else if (DayOfStay.Equals(0)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelRequestAssign, " " + Lang.wDayOfStay)));
                return false;
            } else if (StartDate == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelRequestAssign, " " + Lang.wStartDate)));
                return false;
            } else if (EndDate == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelRequestAssign, " " + Lang.wEndDate)));
                return false;
            } else if (NumberOfRoom <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelRequestAssign, " " + Lang.wQuantity)));
                return false;
            }
            //确认消费时要check確認戶主/授權人 
            //if (this.Status == "C" && UcStrCounterAndAccountVM.UcAgentVM.AgentData?.wType == "AGENT" && string.IsNullOrEmpty(UcStrCounterAndAccountVM.cmbOwnerText)) {
            //    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelRequestAssign, " " + Lang.wAccOwnerAuthorizer)));
            //    return false;
            //}

            int _approvedQty = 0;
            int _assignedQty = 0;
            GetSumOfQuantity(ref _assignedQty, ref _approvedQty);
            int sum = _assignedQty + _approvedQty;
            if (_approvedQty > NumberOfRoom) {
                ShowMessage(DialogType.Warning, Lang.msg_QuantityCanNotBeLessThanApprovedQuantity);
                return false;
            } else if (sum > NumberOfRoom) {
                ShowMessage(DialogType.Warning, Lang.wAssignedQuantityCanNotExceedNoOfRooms);
                return false;
            } else if ((lvData?.Count(l => l.IsVisible == true) ?? 0) > 0 && _assignedQty < 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelRequestAssign, " " + Lang.txtQuantityAssigned)));
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override async void Run_SaveCommand() {
            if (!this.IsBusy) {
                try {
                    IsBusy = true;
                    var hotelRequest = GetSetHotelRequestData();

                    var rt = new SetHotelRequestRt {
                        pLst = new[] { hotelRequest },
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };

                    var _rp = await Task.Factory.StartNew(() => __repository.SetHotelRequest(rt, ParamIn.bActionType));
                    if (_rp.msg == "OK") {
                        //更新訂單狀態
                        this.Status = hotelRequest.wStatus;
                        //如果是退款、取消、不達標狀態，關閉當前Window
                        if (new[] { "RF", "CL", "UQ" }.Contains(this.Status))
                            base.Run_CloseCommand();
                        else {
                            SaveHotelRequestDtlPage();
                            KeepOldValues();
                        }
                    }
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Set Hotel Request ", ParamIn.bActionType.ToString(), ex.Message));
                } finally {
                    IsBusy = false;
                }

                base.Run_SaveCommand();
            }
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty)
                IsDirty = CompareHotelAssignChanges();
            return base.Before_CloseCommand();
        }

        public override async void Run_CloseCommand() {
            if (!await CheckIsLockEnabled(HotelRequestId)) {
                LockUnLock = string.Empty;
                UpdateLock(false);
            }
            base.Run_CloseCommand();
        }

        public override void Run_ResetCommand() {
            this.Preload();
            base.Run_ResetCommand();
        }

        public override void Run_Ext1Command() {
            LockHotelRequestRecord();
            if (!string.IsNullOrEmpty(LockUnLock))
                base.Run_Ext1Command();
        }

        //取消，不需要檢查權限
        public override bool Before_Ext2Command() {
            Run_Ext2Command();
            return false;
        }

        public override void Run_Ext2Command() {
            Status = "CL";
            this.LockUnLockFields("CANCELLED");
        }

        //不達標，不需要檢查權限
        public override bool Before_Ext3Command() {
            Run_Ext3Command();
            return false;
        }

        public override void Run_Ext3Command() {
            if (this.HotelRequestId > 0) {
                this.IsCancelVisible = false;

                var result = new GetUnqualifiedResult {
                    wAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount,
                    wBookingRid = this.HotelRequestId,
                    wBookingType = "eHotelRequest"
                };
                ModelBase _param = new ModelBase() { bData = result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.ROOMBOOKINGDETAILS };
                CreatePopup(typeof(UnqualifiedDtlView), "", _param, true, ActionType.INSERT, true, false);

                if (_param.bRefNo == "UNQUILIFED" && _param.bRowID > 0) {
                    Set_CommandEnable(CommandLst.Ext1Command, false);
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                    Set_CommandEnable(CommandLst.Ext3Command, false);
                    this.wUnqualified = _param.bRowID;
                    this.Status = "UQ";

                    this.LockUnLockFields("UNQUALIFIED");
                }
            }
        }

        public override async void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            long _hotelBookingNo = (ParamIn.bData as GetHotelBookingRequestResult).wBookingRowID;
            if ((_hotelBookingNo > 0) && (!string.IsNullOrWhiteSpace((ParamIn.bData as GetHotelBookingRequestResult).wRefNo))) {
                IsLinkVisible = true;
                this.LoadHotelBookingsByRequestRidCallback(await Task.Factory.StartNew(() => LoadHotelBookingsByRequestRid(HotelRequestId)));
            }
            this.LoadAssignedRoomBookingDetailsCallback(await Task.Factory.StartNew(() => LoadAssignedRoomBookingDetails(HotelRequestId)));
        }
        #endregion

        #region LOAD DATA
        private async Task LoadDropDownData() {
            try {
                List<Option> _regionLst = null;
                List<Option> _bedTypeLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _regionLst = Helper.Utils.GetLookupList("REGION").ToList(),
                        () => _bedTypeLst = Helper.Utils.GetLookupList("BED_TYPE").ToList());
                });

                this.RegionLst = _regionLst;
                this.BedTypeLst = _bedTypeLst;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wHotelRequestAssign, ParamIn.bActionType.ToString(), e.Message));
            }
        }

        private async Task<bool> LoadData(long pHotelRequestRid) {
            bool hasError = false;

            if (pHotelRequestRid > 0) {
                GetHotelBookingRequestRp _reqRp = null;

                await Task.Factory.StartNew(() => _reqRp = LoadHotelBookingRequest(pHotelRequestRid));

                if (!hasError)
                    hasError = this.LoadHotelBookingRequestCallback(_reqRp);

                if (!hasError) {
                    GetAssignedRoomTaskSheetLstRp _taskSheetRp = null;
                    GetAssignedRoomBookingDetailsRp _dtlRp = null;
                    GetHotelBookingsByRequestRidRp _hotelBookingRp = null;
                    GetHotelRequestDtlRp _hoteReqRp = null;

                    await Task.Factory.StartNew(() => {
                        Parallel.Invoke(
                            () => _taskSheetRp = LoadAssignRemark(pHotelRequestRid),
                            () => _dtlRp = LoadAssignedRoomBookingDetails(pHotelRequestRid),
                            () => _hotelBookingRp = LoadHotelBookingsByRequestRid(pHotelRequestRid),
                            () => _hoteReqRp = LoadHotelDataByCode((ParamIn.bData as GetHotelBookingRequestResult)?.wHotelCodeSCV));
                    });

                    this.LoadAssignRemarkCallback(_taskSheetRp);
                    this.LoadAssignedRoomBookingDetailsCallback(_dtlRp);
                    this.LoadHotelBookingsByRequestRidCallback(_hotelBookingRp);
                    this.LoadHotelDataByCodeCallback(_hoteReqRp);
                }

            } else {
                hasError = true;
                ShowMessage(DialogType.Error, string.Format(Lang.txtBookingNoError, pHotelRequestRid));
            }

            return hasError;
        }

        private GetHotelBookingRequestRp LoadHotelBookingRequest(long pHotelRequestRid) {
            var _rt = new GetHotelBookingRequestDtlRt {
                pHotelRequestRid = pHotelRequestRid,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pHotelRequestRid <= 0 ? null : __repository.GetHotelBookingRequestDtl(_rt);
        }

        private bool LoadHotelBookingRequestCallback(GetHotelBookingRequestRp _rp) {
            bool hasError = true;
            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    ParamIn.bData = _rp.wLst.FirstOrDefault();
                    hasError = false;
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, _rp.msg);
            }

            return hasError;
        }

        private GetAssignedRoomTaskSheetLstRp LoadAssignRemark(long? pHotelRequestRid) {
            var _rt = new GetAssignedRoomTaskSheetLstRt() {
                pHotelRequestRid = pHotelRequestRid ?? 0,
                pRelatedType = "eHotelRequestDtl",
                bMainCompNo = LoginInfo.wCompNo,
                pStatus = 'A',
                bPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            };

            return pHotelRequestRid > 0 ? __repository.GetAssignedRoomTaskSheetLst(_rt) : null;
        }

        private void LoadAssignRemarkCallback(GetAssignedRoomTaskSheetLstRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                AssignRoomTaskSheetLst = new ObservableCollection<GetAssignedRoomTaskSheetLstResult>(_rp.wLst);
            }
        }

        private GetAssignedRoomBookingDetailsRp LoadAssignedRoomBookingDetails(long pHotelRequestRid) {
            var _rt = new GetAssignedRoomBookingDetailsRt() {
                pHotelRequestId = pHotelRequestRid,
                bPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            };

            return pHotelRequestRid <= 0 ? null : __repository.GetAssignedRoomBookingDetails(_rt);
        }

        private void LoadAssignedRoomBookingDetailsCallback(GetAssignedRoomBookingDetailsRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                _rp.wLst.Foreach(item => item.RoomBookingRefNo = (!string.IsNullOrWhiteSpace(item.RoomBookingRefNo) && item.RoomBookingRID > 0) ? (item.RoomBookingRefNo + '-' + item.RoomSeqNo) : string.Empty);

                AssignedRoomBookingDetails = new ObservableCollection<GetAssignedRoomBookingDetailsResult>(_rp.wLst);
                CollectionView view = (CollectionView)CollectionViewSource.GetDefaultView(AssignedRoomBookingDetails);
                PropertyGroupDescription groupDescription = new PropertyGroupDescription("ServiceCounterName");
                view.GroupDescriptions.Add(groupDescription);
            }
        }

        private GetHotelBookingsByRequestRidRp LoadHotelBookingsByRequestRid(long pHotelRequestRid) {
            var _rt = new GetHotelBookingsByRequestRidRt() {
                pRequestRid = pHotelRequestRid,
                bIp = LoginInfo.wCurrentIp
            };

            return pHotelRequestRid <= 0 ? null : __repository.GetHotelBookingsByRequestRid(_rt);
        }

        private void LoadHotelBookingsByRequestRidCallback(GetHotelBookingsByRequestRidRp _rp) {
            if (_rp?.msg == "OK" || _rp.wLst?.Length > 0) {
                IsLinkVisible = true;
                GetHotelBookingsByRequestRidResult = new ObservableCollection<GetHotelBookingsByRequestRidResult>(_rp.wLst);
            }
        }

        private GetHotelRequestDtlRp LoadHotelDataByCode(string wCodes) {
            var _rt = new GetHotelRequestDtlRt() {
                pwCodes = wCodes,
                bLangCd = LoginInfo.wUsrSysLang,
                bPageSize = int.MaxValue,
                pwHotelRequestID = HotelRequestId,
                bIp = LoginInfo.wCurrentIp
            };

            return string.IsNullOrWhiteSpace(wCodes) ? null : __repository.GetHotelRequestDtl(_rt);
        }

        private void LoadHotelDataByCodeCallback(GetHotelRequestDtlRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                HotelRequestDtlData = new ObservableCollection<GetHotelRequestDtlResult>(_rp.wLst);
            }
        }

        private void LoadCancelReasonDropDown() {
            string reasonTypeName = reasonTypeName = "UNQUALIFIED_REASON";
            switch (Status?.Trim().ToUpper()) {
                case "UQ":
                    reasonTypeName = "UNQUALIFIED_REASON";
                    break;
                case "CL":
                case "RF":
                case "R":
                    reasonTypeName = "CANCEL_REASON";
                    break;
            }

            var _unQualifiedReasonLst = new List<Option>() { new Option { Title = string.Empty, Key = " " } };
            if (SysInfo.mCRMDBLookup?.Count > 0)
                _unQualifiedReasonLst.AddRange(SysInfo.mCRMDBLookup.Where(item => item.wType == reasonTypeName).Select(result => new Option { Title = result.wCode + " - " + result.wTitle, Key = result.wCode }));

            UnQualifiedReasonLst = _unQualifiedReasonLst;
        }
        #endregion

        #region PRIVATE FUNCTIONS
        private void SetAssignedRoomBookingDetails(IEnumerable<GetAssignedRoomBookingDetailsResult> result, IEnumerable<GetAssignedRoomTaskSheetLstResult> taskSheetLst) {
            if (result?.Any() == true) {
                this.AssignedRoomResult = new ObservableCollection<AssignedRoomBookingDetailsModel>(
                    result.GroupBy(counter => new { CounterRid = counter.ServiceCounterRID, CounterName = counter.ServiceCounterName })
                          .Select(counterGroup => new AssignedRoomBookingDetailsModel {
                              ServiceCounterName = counterGroup.Key.CounterName,
                              AssignedRoomResult = new ObservableCollection<AssignedRoomBookingDetailsModel>(
                                counterGroup.GroupBy(hotel => new { HotelRid = hotel.HotelRid, HotelName = hotel.HotelName })
                                    .Select(hotelGroup => new AssignedRoomBookingDetailsModel {
                                        HotelName = hotelGroup.Key.HotelName,
                                        QtyApproved = hotelGroup.FirstOrDefault()?.QtyApproved ?? 0,
                                        QtyConfirmed = hotelGroup.Sum(room => room.QtyConfirmed),
                                        RefNo = hotelGroup.FirstOrDefault()?.RoomBookingRefNo?.Split('-').FirstOrDefault(),
                                        IsRejected = hotelGroup.FirstOrDefault()?.IsRejected,
                                        Remark = taskSheetLst?.OrderByDescending(log => log.wCrtDt)
                                                              .Where(log => log.wCounterRid == counterGroup.Key.CounterRid && hotelGroup.Key.HotelRid == log.wHotelRid)
                                                              .Select(log => $"{(string.IsNullOrWhiteSpace(log.wTaskTypeTitle) ? null : $"{Lang.global_txtType}：{log.wTaskTypeTitle}\r\n")}" +
                                                                             $"{(string.IsNullOrWhiteSpace(log.wSubTaskTypeTitle) ? null : $"{Lang.global_txtSubType}：{log.wSubTaskTypeTitle}\r\n")}" +
                                                                             $"{(string.IsNullOrWhiteSpace(log.wContent) ? null : $"{Lang.wContent}：{log.wContent}\r\n")}" +
                                                                             $"{(string.IsNullOrWhiteSpace(log.wRemark) ? null : $"{Lang.wRemark}：{log.wRemark}")}").FirstOrDefault(),
                                        AssignedRoomResult = new ObservableCollection<AssignedRoomBookingDetailsModel>(hotelGroup.Where(xx => xx.RoomBookingRID > 0).Select(xx => new AssignedRoomBookingDetailsModel {
                                            RefNo = xx.RoomBookingRefNo,
                                            Status = xx.wStatus,
                                            RoomRid = xx.RoomBookingRID,
                                            RowId = xx.RowID
                                        }))
                                    }))
                          }));
            }
        }

        private void OpenHotelRequestRelatedBookingPage(AssignedRoomBookingDetailsModel pRecord) {
            if (!string.IsNullOrWhiteSpace(pRecord?.RefNo)) {
                var hotel = this.GetHotelBookingsByRequestRidResult?.FirstOrDefault(item => item.wRefNo == pRecord.RefNo);
                if (hotel != null)
                    this.OpenHotelBookingPage(hotel);
                else {
                    var room = this.AssignedRoomBookingDetails?.FirstOrDefault(item => item.RoomBookingRID == pRecord.RoomRid);
                    if (room != null)
                        this.OpenRoomBookingPage(room);
                }
            }
        }

        private async void OpenHotelBookingPage(object pRecord) {
            GetHotelBookingsByRequestRidResult _result = pRecord as GetHotelBookingsByRequestRidResult;
            (ParamIn.bData as GetHotelBookingRequestResult).wBookingRowID = _result.wBookingRid;
            ModelBase _param = new ModelBase() { bRowID = _result.wBookingRid, bData = ParamIn.bData, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.HOTELREQUESTASSIGN };
            CreatePopup(typeof(HotelBookingDtlView), "", _param, true, ActionType.UPDATE);
            var hotelBookingData = _param.bData as GetRoomBookingDetailsResult;
            string _bookingNo = string.Empty;
            if (hotelBookingData != null) {
                _bookingNo = string.Format("{0}-{1}", hotelBookingData.wRefNo, hotelBookingData.wBookingSeqNo.ToString("D3"));
            }
            if ((hotelBookingData != null && hotelBookingData.wHotelBookingRid > 0)) {
                if (!string.IsNullOrWhiteSpace(_bookingNo)) {
                    HotelBookingNo = _bookingNo.Split('-')[0];
                    HotelBookingLink = HotelBookingNo.Trim();
                }
            }
            this.LoadAssignedRoomBookingDetailsCallback(await Task.Factory.StartNew(() => LoadAssignedRoomBookingDetails(HotelRequestId)));
        }

        private void OpenRoomBookingPage(object pRecord) {
            GetAssignedRoomBookingDetailsResult _result = pRecord as GetAssignedRoomBookingDetailsResult;
            if (_result != null && _result.RoomBookingRID > 0) {
                LoadRoomBookingData(_result.RoomBookingRID);
            }
        }

        private async void LoadRoomBookingData(long pRoomBookingRID) {
            try {
                this.IsBusy = true;

                var _rt = new GetRoomBookingDetailsRt() {
                    bPageNum = 1,
                    bPageSize = int.MaxValue,
                    bLangCd = LoginInfo.wUsrSysLang,
                    pRoomBookingRID = pRoomBookingRID,
                    bIp = LoginInfo.wCurrentIp
                };
                GetRoomBookingDetailsRp _u = await __repository.GetRoomBookingDetailsAsync(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        RoomBookingDetailsResult = _u.wLst?.FirstOrDefault();
                        if ((RoomBookingDetailsResult != null)) {
                            ModelBase _param = new ModelBase() { bRowID = pRoomBookingRID, bData = RoomBookingDetailsResult, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.HOTELREQUESTASSIGN };
                            CreatePopup(typeof(RoomBookingDtlView), "", _param, true, ActionType.UPDATE);
                        }
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        private async void SaveHotelRequestDtlPage() {
            if (lvData?.Any() == true) {
                List<SetHotelRequestDtlResult> list = new List<SetHotelRequestDtlResult>(lvData.Where(item => item.IsVisible == true).Select(item => new SetHotelRequestDtlResult {
                    RowID = item.RowID,
                    wTotalProvideRoomQty = item.AssignedQty < 0 ? 0 : item.AssignedQty
                }));
                int _totalAssignedQty = list.Sum(l => l.wTotalProvideRoomQty);
                foreach (var item in list) {
                    item.wCounterRid = LoginInfo.wServiceCounterRid;
                    item.wTotalAssignedQuantity = _totalAssignedQty;
                }
                var _rt = new SetHotelRequestDtlRt {
                    pLst = list.ToArray(),
                    bActionType = 'U',
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = await Task.Factory.StartNew(() => __repository.SetHotelRequestDtl(_rt, ActionType.UPDATE));
                if (_rp.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                    this.LoadAssignedRoomBookingDetailsCallback(await Task.Factory.StartNew(() => LoadAssignedRoomBookingDetails(HotelRequestId)));
                }
                this.LoadHotelBookingsByRequestRidCallback(await Task.Factory.StartNew(() => LoadHotelBookingsByRequestRid(HotelRequestId)));
                GetHotelBookingsByRequestRidResult _getHotelBookingsByRequestRidResult = new GetHotelBookingsByRequestRidResult();
                if (GetHotelBookingsByRequestRidResult != null && GetHotelBookingsByRequestRidResult.Count > 0) {
                    _getHotelBookingsByRequestRidResult = GetHotelBookingsByRequestRidResult.FirstOrDefault(g => g.wCounterRid == LoginInfo.wServiceCounterRid);
                }
                if (((_getHotelBookingsByRequestRidResult == null) || (GetHotelBookingsByRequestRidResult.Count == 0)) && (list.Count > 0)) {
                    var result = ParamIn.bData as GetHotelBookingRequestResult;
                    result.wNumberOfRoom = _totalAssignedQty;
                    result.RowID = HotelRequestId;
                    result.wStartDate = StartDate;
                    result.wEndDate = EndDate;
                    result.wDayOfStay = DayOfStay;
                    result.wAssBookerTel = UcStrCounterAndAccountVM.wAssistantBookerPhn;
                    result.wAsstBooker = UcStrCounterAndAccountVM.wAssistantBooker;
                    result.wDeptFollwedCd = UcStrCounterAndAccountVM.wDeptFollwedCd;
                    result.wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid;
                    result.wAsstBookerEmail = UcStrCounterAndAccountVM.wAsstBookerEmail;
                    result.wReqDepartment = UcStrCounterAndAccountVM.wDepartmentRequested;
                    result.wStaffTelephone = UcStrCounterAndAccountVM.wStaffTelephone;
                    result.wReqUserRid = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wStaffRequested) ? -1 : Convert.ToInt64(UcStrCounterAndAccountVM.wStaffRequested);
                    result.wAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested;
                    result.wDebitAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount;
                    result.wOwnerAuthTelephone = UcStrCounterAndAccountVM.wOwnerAuthTelephone;
                    result.wIsAgentHotel = IsAgentHotel ? 'Y' : 'N';
                    result.wApprovalAgentCodeIn = UcStrCounterAndAccountVM.wOwnerCode;
                    result.wCoordinator = UcStrCounterAndAccountVM.wCoordinator;
                    result.wIsUser = UcStrCounterAndAccountVM.IsUser ? 'Y' : 'N';
                    result.wUser = UcStrCounterAndAccountVM.wUser;
                    //选择可分配房间不为0的酒店
                    result.wHotelCodeSCV = string.Join(",", lvData.Where(item => item.AssignedQty > 0).Select(item => item.wHotelCode));

                    ModelBase _param = new ModelBase() { bRowID = HotelRequestId, bData = result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.HOTELBOOKINGDTL };
                    CreatePopup(typeof(HotelBookingDtlView), "", _param, true, ActionType.INSERT, true, false);
                    this.LoadAssignedRoomBookingDetailsCallback(await Task.Factory.StartNew(() => LoadAssignedRoomBookingDetails(HotelRequestId)));
                }
            } else {
                ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
            }
        }

        private void GetSumOfQuantity(ref int pAssignedQty, ref int pApprovedQty) {
            pAssignedQty = 0;
            pApprovedQty = 0;
            //可提供數量
            if (lvData?.Count > 0) {
                pAssignedQty = lvData?.Where(item => item.IsVisible == true).Sum(item => item.AssignedQty < 0 ? 0 : item.AssignedQty) ?? 0;
            }

            //已提供數量（其他場館）
            if (AssignedRoomBookingDetails?.Count > 0) {
                pApprovedQty = AssignedRoomBookingDetails.Where(item => lvData?.Any(l => l.RowID == item.RowID && l.IsVisible == true) != true)
                                                         .GroupBy(x => x.RowID).Select(y => y.First()).Sum(q => q.QtyApproved);
            }
        }

        private void LockHotelRequestRecord() {
            ObservableCollection<GetHotelRequestDtlResult> data = null;
            if ((HotelRequestDtlData != null) && (HotelRequestDtlData.Count > 0)) {
                data = new ObservableCollection<GetHotelRequestDtlResult>(HotelRequestDtlData.Where(hrd => hrd.wCounterRid == ServiceCounterId).ToList());
                if (data.Count > 0) {
                    Start();
                } else {
                    LockUnLock = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wLockPermissionWarning);
                }
            } else {
                LockUnLock = string.Empty;
                ShowMessage(DialogType.Warning, Lang.wLockPermissionWarning);
            }

        }

        private void LockUnLockFields(string status) {
            if (status.ToLower().Equals("in progress")) { // In progress
                                                          //Service Counter & Account: All Columns Unlock except Create Date/Time and Created by
                                                          //Request Details: Unlock all columns, only Day of Stay will be locked and calculated by the system according to the Start date and End Date
                                                          //Request Hotel:  unlock the Quantity Assigned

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

            } else if (status.ToLower().Equals("completed")) { // Completed
                                                               //Service Counter &Account: Lock the Debit Service Counter, Requested Account, Requested Agent, Debit Account and Debit Agent
                                                               //Request Details: Lock all items
                                                               //Request Hotel: Lock the Quantity Assigned

                //Service Counter and Account Fields
                UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false; //Debit Service Counter
                UcStrCounterAndAccountVM.IsReqServiceCounterEnable = false; //Service Counter Requested 
                UcStrCounterAndAccountVM.IsAccReqEnable = false; //Account Requested
                UcStrCounterAndAccountVM.IsClientReqEnable = false; //Requested Agent
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false; //Debit Account
                UcStrCounterAndAccountVM.IsDebitClientEnable = false; //Debit Agent 
                UcStrCounterAndAccountVM.IsOwnerEnable = true;

                UcStrCounterAndAccountVM.IsAsstBookerEnable = true; //Assistant Booker
                UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true; //Assistant Booker Phone
                UcStrCounterAndAccountVM.IsDeptReqEnable = true; //Department Requested
                UcStrCounterAndAccountVM.IsStaffReqEnable = true; //Staff Requested

                IsEnableCRMQuantity = false;
                IsEnableAcceptAgentHotel = false;
                IsEnableCheckInDate = false;
                IsEnableBedType = false;
                IsEnableCheckOutDate = false;
                IsEnableDayOfStay = false;
                IsEnableAuOtherRemark = false;
                //these 2 fields are made to be false , but due to blocking the booking page we made it true
                IsEnableHotelBookingNo = true;
                IsEnableAssignedRoomBookingDetails = true;

                IsEnableQuantityAssigned = false;

            } else if (status.ToLower().Equals("cancelled")) { // Cancelled
                                                               //Service Counter &Account: Lock all the columns except Requested Service Counter, Requested Department, Requested User, Assistant Booker and Assistant Booker Phone
                                                               //Request Details: Lock all items.The Cancel Date and Cancel Reason should be displayed.
                                                               //Request Hotel: Lock the Quantity Assigned

                UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true; //Service Counter Requested 
                UcStrCounterAndAccountVM.IsDeptReqEnable = true; //Department Requested
                UcStrCounterAndAccountVM.IsClientReqEnable = true; //Requested Agent
                UcStrCounterAndAccountVM.IsAsstBookerEnable = true; //Assistant Booker
                UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true; //Assistant Booker Phone

                UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false; //Debit Service Counter
                UcStrCounterAndAccountVM.IsAccReqEnable = false; //Account Requested
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false; //Debit Account
                UcStrCounterAndAccountVM.IsDebitClientEnable = false; //Debit Agent 
                UcStrCounterAndAccountVM.IsStaffReqEnable = false; //Staff Requested

                IsEnableCRMQuantity = false;
                IsEnableAcceptAgentHotel = false;
                IsEnableCheckInDate = false;
                IsEnableBedType = false;
                IsEnableCheckOutDate = false;
                IsEnableDayOfStay = false;
                IsEnableAuOtherRemark = false;
                //these 2 fields are made to be false , but due to blocking the booking page we made it true
                IsEnableHotelBookingNo = true;
                IsEnableAssignedRoomBookingDetails = true;

                IsEnableQuantityAssigned = false;
                //ToDo: The Cancel Date and Cancel Reason should be displayed.

            } else if (status.ToLower().Equals("partially completed")) { // Partially Completed
                                                                         //Service Counter &Account: Lock the Debit Service Counter, Requested Account, Requested Agent, Debit Account and Debit Agent
                                                                         //Request Details: Lock all items
                                                                         //Request Hotel: unlock the Quantity Assigned. However, if the quantity is amended to less than the completed room booking record. Then, an error message should pop up say that “The quantity should set more than (e.g. 1).

                //Service Counter and Account Fields
                UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false; //Debit Service Counter
                UcStrCounterAndAccountVM.IsReqServiceCounterEnable = false; //Service Counter Requested 
                UcStrCounterAndAccountVM.IsAccReqEnable = false; //Account Requested
                UcStrCounterAndAccountVM.IsClientReqEnable = false; //Requested Agent
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false; //Debit Account
                UcStrCounterAndAccountVM.IsDebitClientEnable = false; //Debit Agent 


                UcStrCounterAndAccountVM.IsAsstBookerEnable = true; //Assistant Booker
                UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true; //Assistant Booker Phone
                UcStrCounterAndAccountVM.IsDeptReqEnable = true; //Department Requested
                UcStrCounterAndAccountVM.IsStaffReqEnable = true; //Staff Requested

                IsEnableCRMQuantity = false;
                IsEnableAcceptAgentHotel = false;
                IsEnableCheckInDate = false;
                IsEnableBedType = false;
                IsEnableCheckOutDate = false;
                IsEnableDayOfStay = false;
                IsEnableAuOtherRemark = false;
                //these 2 fields are made to be false , but due to blocking the booking page we made it true
                IsEnableHotelBookingNo = true;
                IsEnableAssignedRoomBookingDetails = true;

                IsEnableQuantityAssigned = true;

            } else if (status.ToLower().Equals("partially unqualified")) { // Partially Completed
                                                                           //Service Counter &Account: Lock the Debit Service Counter, Requested Account, Requested Agent, Debit Account and Debit Agent
                                                                           //Request Details: Lock all items
                                                                           //Request Hotel: unlock the Quantity Assigned. However, if the quantity is amended to less than the completed room booking record. Then, an error message should pop up say that “The quantity should set more than (e.g.  1).

                //Service Counter and Account Fields
                UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false; //Debit Service Counter
                UcStrCounterAndAccountVM.IsReqServiceCounterEnable = false; //Service Counter Requested 
                UcStrCounterAndAccountVM.IsAccReqEnable = false; //Account Requested
                UcStrCounterAndAccountVM.IsClientReqEnable = false; //Requested Agent
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false; //Debit Account
                UcStrCounterAndAccountVM.IsDebitClientEnable = false; //Debit Agent 


                UcStrCounterAndAccountVM.IsAsstBookerEnable = true; //Assistant Booker
                UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true; //Assistant Booker Phone
                UcStrCounterAndAccountVM.IsDeptReqEnable = true; //Department Requested
                UcStrCounterAndAccountVM.IsStaffReqEnable = true; //Staff Requested

                IsEnableCRMQuantity = false;
                IsEnableAcceptAgentHotel = false;
                IsEnableCheckInDate = false;
                IsEnableBedType = false;
                IsEnableCheckOutDate = false;
                IsEnableDayOfStay = false;
                IsEnableAuOtherRemark = false;
                //these 2 fields are made to be false , but due to blocking the booking page we made it true
                IsEnableHotelBookingNo = true;
                IsEnableAssignedRoomBookingDetails = true;

                IsEnableQuantityAssigned = true;

            } else if (status.ToLower().Equals("unqualified")) { // Unqualified
                                                                 //All the same as Cancelled Status.However, there would be no Cancel Date and Cancel Reason.

                UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true; //Service Counter Requested 
                UcStrCounterAndAccountVM.IsDeptReqEnable = true; //Department Requested
                UcStrCounterAndAccountVM.IsClientReqEnable = true; //Requested Agent
                UcStrCounterAndAccountVM.IsAsstBookerEnable = true; //Assistant Booker
                UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true; //Assistant Booker Phone

                UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false; //Debit Service Counter
                UcStrCounterAndAccountVM.IsAccReqEnable = false; //Account Requested
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false; //Debit Account
                UcStrCounterAndAccountVM.IsDebitClientEnable = false; //Debit Agent 
                UcStrCounterAndAccountVM.IsStaffReqEnable = false; //Staff Requested

                IsEnableCRMQuantity = false;
                IsEnableAcceptAgentHotel = false;
                IsEnableCheckInDate = false;
                IsEnableBedType = false;
                IsEnableCheckOutDate = false;
                IsEnableDayOfStay = false;
                IsEnableAuOtherRemark = false;
                //these 2 fields are made to be false , but due to blocking the booking page we made it true
                IsEnableHotelBookingNo = true;
                IsEnableAssignedRoomBookingDetails = true;

                IsEnableQuantityAssigned = false;
            }

        }

        private void Start() {
            if (!IsLocked) {
                Timer = new Timer(900000);
                Timer.Elapsed += new ElapsedEventHandler(Time_Elapsed);
                Timer.Enabled = true;
                UpdateLock(true);
            } else {
                UpdateLock(false);
            }
        }

        void Time_Elapsed(object sender, ElapsedEventArgs e) {
            ((Timer)sender).Enabled = false;
            UpdateLock(false);
        }

        private void UpdateLock(bool isLock) {
            long serviceCounterId = 0;
            if (isLock) {
                serviceCounterId = ServiceCounterId;
            }
            List<SetLockServiceCounterForHotelRequestResult> list = new List<SetLockServiceCounterForHotelRequestResult>();
            list.Add(
                new SetLockServiceCounterForHotelRequestResult {
                    wLockCounterRid = serviceCounterId,
                    RowId = HotelRequestId
                });
            SetLockServiceCounterForHotelRequestRt rt = new SetLockServiceCounterForHotelRequestRt();
            rt.pLst = list.ToArray();
            rt.bActionType = 'U';
            rt.bIp = LoginInfo.wCurrentIp;
            SetLockServiceCounterForHotelRequestRp _rp = __repository.SetLockServiceCounterForHotelRequest(rt, ActionType.UPDATE);
            if (_rp.msg == "OK") {
                if (isLock)
                    ShowMessage(DialogType.Information, Lang.Msg_HotelRequestLock);
                else {
                    if (!string.IsNullOrEmpty(LockUnLock))
                        ShowMessage(DialogType.Information, Lang.Msg_HotelRequestUnlock);
                }
            }
            IsLocked = isLock;
            IsEnabled = !IsLocked;
        }

        private async Task<bool> CheckIsLockEnabled(long pHotelRequestRid) {
            if (pHotelRequestRid > 0) {
                var _rt = new GetLockServiceCounterForHotelRequestRt() {
                    wHotelRequestRid = pHotelRequestRid,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bPageSize = int.MaxValue,
                    bIp = LoginInfo.wCurrentIp
                };
                var _rp = await Task.Factory.StartNew(() => __repository.GetLockServiceCounterForHotelRequest(_rt));
                if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                    return (_rp.wLst[0].wLockCounterRid != 0 && _rp.wLst[0].wLockCounterRid != LoginInfo.wServiceCounterRid);
                }
            }

            return false;
        }

        private void KeepOldValues() {
            __setHotelRequestOldData = (SetHotelRequestResult)RollsMary.Share.Utils.CloneObject(GetSetHotelRequestData());
            GetHotelRequestDtlOldData();// Set old list data   
            UcStrCounterAndAccountVM.SetOldObject();
        }

        private bool CompareHotelAssignChanges() {
            if (__setHotelRequestOldData == null)
                return true;

            if (__setHotelRequestOldData.wDayOfStay != DayOfStay)
                return true;

            if (__setHotelRequestOldData.wIsAgentHotel != (IsAgentHotel ? 'Y' : 'N'))
                return true;

            if (__setHotelRequestOldData.wNumberOfRoom != NumberOfRoom)
                return true;

            if (__setHotelRequestOldData.wBedType != (string.IsNullOrWhiteSpace(BedType) ? string.Empty : BedType))
                return true;

            if (__setHotelRequestOldData.wRemark != Remark)
                return true;
            if (__hotelRequestListOldData != null && lvData != null) {
                for (int i = 0; i < lvData.Count(); i++) {
                    if (__hotelRequestListOldData[i].AssignedQty != lvData[i].AssignedQty)
                        return true;
                }
            }
            return false;
        }

        private SetHotelRequestResult GetSetHotelRequestData() {
            //派房總數
            int _approvedQty = 0;
            int _assignedQty = 0;
            GetSumOfQuantity(ref _assignedQty, ref _approvedQty);
            int totalAssignedQty = _assignedQty + _approvedQty;
            //當處理中、部份完成狀態
            //可提供房間總數小於等於0，狀態為處理中（P）
            //可提供房間總數大於0，小于要求數量，狀態為部份完成（PC）
            //可提供數量總數大於等於要求數量，狀態為完成（C）
            string status = this.Status == "CL" || this.Status == "UQ" ? this.Status : (totalAssignedQty <= 0 ? "P" : (totalAssignedQty < NumberOfRoom ? "PC" : "C"));

            return new SetHotelRequestResult {
                RowID = HotelRequestId,
                wStartDate = StartDate,
                wEndDate = EndDate,
                wDayOfStay = DayOfStay,
                wIsAgentHotel = IsAgentHotel ? 'Y' : 'N',
                wNumberOfRoom = NumberOfRoom,
                wBedType = string.IsNullOrWhiteSpace(BedType) ? string.Empty : BedType,
                wRemark = Remark,
                wUpdBy = base.UpdateUserRid ?? 0,
                wUpdDt = DateTime.Now,
                wUnqualifiedRid = status == "UQ" ? this.wUnqualified : null,
                wCancelReasonCd = status == "CL" ? this.wCancelReason : null,
                wOtherReason = status == "CL" ? this.wOtherReason : null,
                wCancelDt = status == "CL" ? this.wCancelDate : null,
                wCancelBy = status == "CL" ? base.UpdateUserRid : null,
                wStatus = status,
                wStartDt = StartDate.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE),
                wEndDt = EndDate.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE),
                wCancelDate = status == "CL" ? this.wCancelDate?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE) : null,
            };
        }

        private void GetHotelRequestDtlOldData() {
            __hotelRequestListOldData = new List<GetHotelRequestDtlResult>();
            if (lvData != null && lvData.Count > 0) {
                __hotelRequestListOldData.AddRange(lvData.Select(item => new GetHotelRequestDtlResult {
                    wHotelCode = item.wHotelCode,
                    AssignedQty = item.AssignedQty
                }));
            }
        }

        #endregion

        #region 加「拒絶派房」鍵 ,「派房備註」鍵
        private async void RejectAssignedRoom(GetHotelRequestDtlResult pRecord) {
            var hotelRequestDtl = ParamIn.bData as GetHotelBookingRequestResult;
            bool _isLocked = await CheckIsLockEnabled(hotelRequestDtl.RowID);
            //被鎖單，不允許拒絕派房
            if (_isLocked) {
                ShowMessage(DialogType.Warning, Lang.wHotelRequestLockedWarningForReject + "(" + hotelRequestDtl.wRequestNo + ")");
            } else {
                if (pRecord?.RowID > 0) {
                    var lst = new List<GetTaskSheetResult>() {
                        new GetTaskSheetResult {
                            wRelatedRid = pRecord.RowID,
                            wRelatedType = "eHotelRequestDtl",
                            wRelateAgentCodeIn = (ParamIn.bData as GetHotelBookingRequestResult)?.wAgentCodeIn ?? "0"
                        }
                    };
                    ModelBase _param = new ModelBase() {
                        bRowID = LoginInfo.wUserRid ?? 0,
                        bActionType = ActionType.INSERT,
                        bData = lst,
                        bPageActionType = "eHotelRequestDtl",
                        bAgentCodeIn = (ParamIn.bData as GetHotelBookingRequestResult)?.wAgentCodeIn ?? "0",
                        bType = "Edit"
                    };

                    CreatePopup(typeof(TaskSheetDtlView), "", _param, true, ActionType.INSERT);
                    string serviceCounterId = SysInfo.mSysTable.FirstOrDefault(p => p.wItemCode.Equals("CENTRAL_COUNTER")).wValue;
                    ActionHotelBookingRequestRt rt = new ActionHotelBookingRequestRt() {
                        pResult = new ActionHotelRequestRt(),
                        bIp = LoginInfo.wCurrentIp
                    };
                    rt.pResult.pSetHotelBookingRequestResult = new SetHotelBookingRequestResult() {
                        RowID = 0,
                        wHotelCodeSCV = string.Empty,
                        wApprovalAgentCodeIn = string.Empty,
                        wAssBookerTel = string.Empty,
                        wAsstBooker = string.Empty,
                        wBedType = string.Empty,
                        wCrtBy = 0,
                        wCrtDt = DateTime.Now,
                        wDayOfStay = 0,
                        wDebitAgentCodeIn = string.Empty,
                        wDebitCounterRid = 0,
                        wDebitCustomerRid = 0,
                        wEndDate = DateTime.Now,
                        wIsAgentHotel = 'N',
                        //wIsLock = 'N',
                        wLockCounterRid = 0,
                        wNumberOfRoom = 0,
                        wRegion = string.Empty,
                        wRemark = string.Empty,
                        wReqAgentCodeIn = string.Empty,
                        wReqCounterRid = 0,
                        wReqCustomerRid = 0,
                        wReqDepartment = string.Empty,
                        wRequestNo = string.Empty,
                        wReqUserRid = 0,
                        //wSeqNo = 0,
                        wStartDate = DateTime.Now,
                        wStatus = string.Empty,
                        wUpdBy = 0,
                        wUpdDt = DateTime.Now,
                        wCounterRid = LoginInfo.wServiceCounterRid
                    };
                    rt.pResult.pSetHotelBookingRequestDtlResult = new[] {
                            new SetHotelBookingRequestDtlResult() {
                                //對登錄場館下的指定酒店拒絕派房
                                RowID = pRecord.RowID,
                                wHotelRequestRid = hotelRequestDtl.RowID,
                                wIsReject = 'Y',
                                wUpdBy = base.UpdateUserRid ?? 0,
                                wUpdDt = DateTime.Now,
                            }
                        };
                    rt.bActionType = ActionType.DELETE.ToString().ToCharArray()[0];
                    rt.bMainCompNo = LoginInfo.wCompMainNo;
                    __repository.ActionHotelBookingRequest(rt, ActionType.DELETE);

                    //拒絕派房后不能再進行拒絕派房操作
                    pRecord.isEnabledReject = false;
                    this.LoadAssignedRoomBookingDetailsCallback(await Task.Factory.StartNew(() => LoadAssignedRoomBookingDetails(HotelRequestId)));
                    this.LoadAssignRemarkCallback(await Task.Factory.StartNew(() => this.LoadAssignRemark((ParamIn.bData as GetHotelBookingRequestResult)?.RowID)));
                }
            }
        }

        private async void AssignedRoomRemark(GetHotelRequestDtlResult pRecord) {
            if (pRecord?.RowID > 0) {
                var lst = new List<GetTaskSheetResult>() {
                    new GetTaskSheetResult {
                        wRelatedRid = pRecord.RowID,
                        wRelatedType = "eHotelRequestDtl",
                        wRelateAgentCodeIn = (ParamIn.bData as GetHotelBookingRequestResult)?.wAgentCodeIn ?? "0"
                    }
                };
                ModelBase _param = new ModelBase() {
                    bRowID = LoginInfo.wUserRid ?? 0,
                    bActionType = ActionType.INSERT,
                    bData = lst,
                    bPageActionType = "eHotelRequestDtl",
                    bAgentCodeIn = (ParamIn.bData as GetHotelBookingRequestResult)?.wAgentCodeIn ?? "0",
                    bType = "Edit"
                };

                CreatePopup(typeof(TaskSheetDtlView), "", _param, true, ActionType.INSERT);
                this.LoadAssignRemarkCallback(await Task.Factory.StartNew(() => this.LoadAssignRemark((ParamIn.bData as GetHotelBookingRequestResult)?.RowID)));
            }
        }

        public async void EditAssignRoomRemark(GetAssignedRoomTaskSheetLstResult result) {
            ModelBase _param = new ModelBase() { bData = null, bActionType = ActionType.UPDATE, bPageActionType = "eHotelRequestDtl", bFunctionCd = FunctionCd, bRowID = result.RowID };
            CreatePopup(typeof(TaskSheetDtlView), ViewModelCode.CRM_TASKSHEETDTL, _param, true, ActionType.UPDATE);
            this.LoadAssignRemarkCallback(await Task.Factory.StartNew(() => this.LoadAssignRemark((ParamIn.bData as GetHotelBookingRequestResult)?.RowID)));
        }
        #endregion
    }
}
