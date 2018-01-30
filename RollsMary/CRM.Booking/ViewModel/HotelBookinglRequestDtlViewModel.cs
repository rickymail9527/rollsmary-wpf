using CRM.Booking.BookingService;
using CRM.Booking.Service;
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
using System.Text;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Booking.ViewModel {

    internal class HotelBookingRequestDtlViewModel : BookingBase {
        #region CLEANUP
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcStrCounterAndAccountVM != null) {
                _UcStrCounterAndAccountVM.PropertyChanged -= _UcStrCounterAndAccountVM_PropertyChanged;
                _UcStrCounterAndAccountVM.Cleanup();
            }
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.PropertyChanged -= __ucUpdatedbyVM_PropertyChanged;
                __ucUpdatedbyVM.Cleanup();
            }
            if (_UcDateVM != null) {
                _UcDateVM.PropertyChanged -= _UcDateVM_PropertyChanged;
                _UcDateVM.Cleanup();
            }
            if (_UCDebitDateVM != null) {
                _UCDebitDateVM.PropertyChanged -= _UCDebitDateVM_PropertyChanged;
                _UCDebitDateVM.Cleanup();
            }
            if (__UcAgentVM != null) {
                __UcAgentVM.PropertyChanged -= __UcAgentVM_PropertyChanged;
                __UcAgentVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<HotelBookingRequestDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private IBookingRepository __repository;
        private ICommand __removeSelectedHotel;
        private List<string> newlyAdded = new List<string>();
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        private ActionBookingTravelPackageRt __actionBookingTravelPkgResultData;
        public ActionBookingTravelPackageRt ActionBookingTravelPkgResultData {
            get {
                if (__actionBookingTravelPkgResultData == null) {
                    __actionBookingTravelPkgResultData = new ActionBookingTravelPackageRt();
                }
                return __actionBookingTravelPkgResultData;
            }
            set {
                Set(() => ActionBookingTravelPkgResultData, ref __actionBookingTravelPkgResultData, value);
                RaisePropertyChanged("ActionBookingTravelPkgResultData");
            }
        }

        private bool __checkAllHotelSelect { get; set; }

        private bool __isAgentHotel;
        public bool IsAgentHotel {
            get { return __isAgentHotel; }
            set { Set(() => IsAgentHotel, ref __isAgentHotel, value); }
        }

        private bool __isCancelVisible;
        public bool IsCancelVisible {
            get { return __isCancelVisible; }
            set { Set(() => IsCancelVisible, ref __isCancelVisible, value); }
        }

        private bool __isDeleteHotelsAvailble;
        public bool IsDeleteHotelsAvailble {
            get { return this.__isDeleteHotelsAvailble; }
            set {
                //狀態不是處理中都不能看到刪除鍵
                if (Status != "P") {
                    value = false;
                }
                Set(() => IsDeleteHotelsAvailble, ref __isDeleteHotelsAvailble, value);
            }
        }

        private bool __isEnableRequestDetails = true;
        public bool IsEnableRequestDetails {
            get { return this.__isEnableRequestDetails; }
            set {
                Set(() => IsEnableRequestDetails, ref __isEnableRequestDetails, value);
                RaisePropertyChanged("IsEnableRequestDetails");
            }
        }

        private bool __isLocked;
        public bool IsLocked {
            get {
                return __isLocked;
            }
            set {
                Set(() => IsLocked, ref __isLocked, value);
            }
        }

        private bool __isOtherReasonVisible;
        public bool IsOtherReasonVisible {
            get { return __isOtherReasonVisible; }
            set { Set(() => IsOtherReasonVisible, ref __isOtherReasonVisible, value); }
        }

        private bool __isSelectAllHotels;
        public bool IsSelectAllHotels {
            get { return this.__isSelectAllHotels; }
            set {
                Set(() => IsSelectAllHotels, ref __isSelectAllHotels, value);
                RaisePropertyChanged("IsSelectAllHotels");
                if (!__checkAllHotelSelect)
                    HotelNameLst.Where(x => x.wIsAllowedForDelete == true).ToList().ForEach(y => y.wIsSelected = IsSelectAllHotels);
            }
        }

        private bool __isSelectAllHotelsAvailble;
        public bool IsSelectAllHotelsAvailble {
            get { return this.__isSelectAllHotelsAvailble; }
            set {
                Set(() => IsSelectAllHotelsAvailble, ref __isSelectAllHotelsAvailble, value);
                RaisePropertyChanged("IsSelectAllHotelsAvailble");
            }
        }

        private bool __isSelectedItem;
        public bool IsSelectedItem {
            get { return __isSelectedItem; }
            set { Set(() => IsSelectedItem, ref __isSelectedItem, value); }
        }

        private bool __isShowHotelPanel;
        public bool IsShowHotelPanel {
            get { return __isShowHotelPanel; }
            set { Set(() => IsShowHotelPanel, ref __isShowHotelPanel, value); }
        }

        private bool _isSelectRoom;
        public bool IsSelectRoom {
            get { return _isSelectRoom; }
            set {
                Set(() => IsSelectRoom, ref _isSelectRoom, value);
                OkCommand(null);
            }
        }

        private bool _isVisibleCnt;
        public bool IsVisibleCnt {
            get { return _isVisibleCnt; }
            set { Set(() => IsVisibleCnt, ref _isVisibleCnt, value); }
        }

        private DateTime __EndDate;
        public DateTime EndDate {
            get { return this.__EndDate; }
            set {
                Set(() => EndDate, ref __EndDate, value);
                if (StartDate <= EndDate && StartDate != null && EndDate != null) {
                    DayOfStay = (int)(EndDate - StartDate).TotalDays;
                } else {
                    DayOfStay = 0;
                }
            }
        }

        private DateTime __SelectEndtDate;
        public DateTime SelectEndtDate {
            get { return this.__SelectEndtDate; }
            set {
                Set(() => SelectEndtDate, ref __SelectEndtDate, value);
            }
        }

        private DateTime __StartDate;
        public DateTime StartDate {
            get { return this.__StartDate; }
            set {
                Set(() => StartDate, ref __StartDate, value);
                SelectEndtDate = StartDate.AddDays(1);
                if (StartDate <= EndDate && StartDate != null && EndDate != null) {
                    DayOfStay = (int)(EndDate - StartDate).TotalDays;
                } else {
                    DayOfStay = 0;
                }
                if (EndDate < StartDate) {
                    EndDate = StartDate.AddDays(1);
                    SelectEndtDate = StartDate.AddDays(1);
                }
            }
        }

        private DateTime? __wCancelDate;
        public DateTime? wCancelDate {
            get { return __wCancelDate; }
            set { Set(() => wCancelDate, ref __wCancelDate, value); }
        }

        private GetHotelBookingRequestDetailsByPkgIdResult __getHotelBookingRequestDetailsByPkgId;
        public GetHotelBookingRequestDetailsByPkgIdResult GetHotelBookingRequestDetailsByPkgId {
            get {
                if (__getHotelBookingRequestDetailsByPkgId == null) {
                    __getHotelBookingRequestDetailsByPkgId = new GetHotelBookingRequestDetailsByPkgIdResult();
                }
                return __getHotelBookingRequestDetailsByPkgId;
            }
            set {
                Set(() => GetHotelBookingRequestDetailsByPkgId, ref __getHotelBookingRequestDetailsByPkgId, value);
                RaisePropertyChanged("GetHotelBookingRequestDetailsByPkgId");
            }
        }

        private GetHotelBookingRequestResult __HotelRequestResultData;
        public GetHotelBookingRequestResult HotelRequestResultData {
            get { return __HotelRequestResultData; }
            set { Set(() => HotelRequestResultData, ref __HotelRequestResultData, value); }
        }

        private ICommand __filterHotels;
        public ICommand FilterHotels {
            get {
                if (__filterHotels == null) {
                    __filterHotels = new RelayCommand<object>((param) => FilterHotelsWithName());
                }
                return __filterHotels;
            }
        }

        private ICommand __removeAllHotelsCmd;
        public ICommand RemoveAllHotelsCmd {
            get {
                if (__removeAllHotelsCmd == null) {
                    __removeAllHotelsCmd = new RelayCommand<object>((param) => RemoveAllHotels());
                }
                return __removeAllHotelsCmd;
            }
        }

        private ICommand __selectHotelCmd;
        public ICommand SelectHotelCmd {
            get {
                if (__selectHotelCmd == null) {
                    __selectHotelCmd = new RelayCommand<object>((param) => SelectHotel(param));
                }
                return __selectHotelCmd;
            }
        }

        private ICommand _isAgentHotelChange;
        public ICommand isAgentHotelChange {
            get {
                if (_isAgentHotelChange == null) {
                    _isAgentHotelChange = new RelayCommand<object>((param) => IsAgentHotelChange());
                }
                return _isAgentHotelChange;
            }
        }

        private ICommand _isSelect;
        public ICommand isSelect {
            get {
                if (_isSelect == null) {
                    _isSelect = new RelayCommand<object>((param) => SelectedData(param));
                }
                return _isSelect;
            }
        }

        private ICommand _isSelectRoomChange;
        public ICommand isSelectRoomChange {
            get {
                if (_isSelectRoomChange == null) {
                    _isSelectRoomChange = new RelayCommand<object>((param) => IsSelectRoomChange());
                }
                return _isSelectRoomChange;
            }
        }

        private ICommand _okCommand;
        public ICommand okCommand {
            get {
                if (_okCommand == null) {
                    _okCommand = new RelayCommand<object>((param) => OkCommand(param));
                }
                return _okCommand;
            }
        }

        private int __DayOfStay;
        public int DayOfStay {
            get { return this.__DayOfStay; }
            set {
                Set(() => DayOfStay, ref __DayOfStay, value);
            }
        }

        // Set the field to whichever tab you want to start on
        private int __startUpTab = 0;
        public int StartUpTab {
            get { return this.__startUpTab; }
            set {
                Set(() => StartUpTab, ref __startUpTab, value);
                RaisePropertyChanged("StartUpTab");
            }
        }

        private int? __NumberOfRoom;
        public int? NumberOfRoom {
            get { return this.__NumberOfRoom; }
            set {
                if (value != null && value < 0) {
                    value = 0;
                }
                Set(() => NumberOfRoom, ref __NumberOfRoom, value);
                if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                    RoomAssigned = "0/" + NumberOfRoom.ToString();
                }
                RaisePropertyChanged("NumberOfRoom");
            }
        }

        private List<GetHotelRequestPriorityHotelsResult> __hotelRequestPriorityHotelsList { get; set; }

        private List<Option> __agentLst;
        public List<Option> AgentLst {
            get { return this.__agentLst; }
            set { Set(() => AgentLst, ref __agentLst, value); }
        }

        private List<Option> __bedTypeLst;
        public List<Option> BedTypeLst {
            get { return this.__bedTypeLst; }
            set { Set(() => BedTypeLst, ref __bedTypeLst, value); }
        }

        private List<Option> __districtLst;
        public List<Option> DistrictLst {
            get { return this.__districtLst; }
            set { Set(() => DistrictLst, ref __districtLst, value); }
        }

        private List<Option> __personLst;
        public List<Option> PersonLst {
            get { return this.__personLst; }
            set { Set(() => PersonLst, ref __personLst, value); }
        }

        private List<Option> __regionLst;
        public List<Option> RegionLst {
            get { return this.__regionLst; }
            set { Set(() => RegionLst, ref __regionLst, value); }
        }

        private List<Option> __statusLst;
        public List<Option> StatusLst {
            get { return this.__statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private List<Option> __unQualifiedReasonLst;
        public List<Option> UnQualifiedReasonLst {
            get { return __unQualifiedReasonLst; }
            set { Set(() => UnQualifiedReasonLst, ref __unQualifiedReasonLst, value); }
        }

        private long __Agent;
        public long Agent {
            get { return this.__Agent; }
            set {
                Set(() => Agent, ref __Agent, value);
            }
        }

        private long __wTravelPkgRid = -1;
        public long wTravelPkgRid {
            get { return this.__wTravelPkgRid; }
            set {
                Set(() => wTravelPkgRid, ref __wTravelPkgRid, value);
                RaisePropertyChanged("wTravelPkgRid");
            }
        }

        private long? __wCancelBy;
        public long? wCancelBy {
            get { return __wCancelBy; }
            set { Set(() => wCancelBy, ref __wCancelBy, value); }
        }

        private long? __wUnqualified;
        public long? wUnqualified {
            get { return __wUnqualified; }
            set { Set(() => wUnqualified, ref __wUnqualified, value); }
        }

        private ObservableCollection<GetAssignedHotelBookingDetailsResult> __assignedHotelBookingDetails;
        public ObservableCollection<GetAssignedHotelBookingDetailsResult> AssignedHotelBookingDetails {
            get { return __assignedHotelBookingDetails; }
            set { Set(() => AssignedHotelBookingDetails, ref __assignedHotelBookingDetails, value); }
        }

        private ObservableCollection<GetAssignedRoomTaskSheetLstResult> __assignRoomTaskSheetLst;
        public ObservableCollection<GetAssignedRoomTaskSheetLstResult> AssignRoomTaskSheetLst {
            get { return __assignRoomTaskSheetLst; }
            set { Set(() => AssignRoomTaskSheetLst, ref __assignRoomTaskSheetLst, value); }
        }

        private ObservableCollection<GetHotel_BookingResult> __HotelNameLst;
        public ObservableCollection<GetHotel_BookingResult> HotelNameLst {
            get { return __HotelNameLst; }
            set { Set(() => HotelNameLst, ref __HotelNameLst, value); }
        }

        private ObservableCollection<GetHotel_BookingResult> __lvData;
        public ObservableCollection<GetHotel_BookingResult> lvData {
            get { return __lvData; }
            set { Set(() => lvData, ref __lvData, value); }
        }

        private ObservableCollection<GetServiceCounter_BookingResult> __serviceCounterData;

        private ObservableCollection<GetServiceCoutnerListByHotelResult> __serviceCounterLst;
        public ObservableCollection<GetServiceCoutnerListByHotelResult> ServiceCounterLst {
            get { return __serviceCounterLst; }
            set { Set(() => ServiceCounterLst, ref __serviceCounterLst, value); }
        }

        private ObservableCollection<GetServiceCoutnerListByHotelResult> __tempServiceCounterLst;
        public ObservableCollection<GetServiceCoutnerListByHotelResult> TempServiceCounterLst {
            get { return __tempServiceCounterLst; }
            set { Set(() => TempServiceCounterLst, ref __tempServiceCounterLst, value); }
        }

        private ObservableCollection<TabItem> __tabItem;
        public ObservableCollection<TabItem> TabItems {
            get { return this.__tabItem; }
            set { Set(() => TabItems, ref __tabItem, value); }
        }

        private Option __selectedRegion;
        public Option SelectedRegion {
            get { return __selectedRegion; }
            set {
                Set(() => SelectedRegion, ref __selectedRegion, value);
                Region = value != null ? value.Key : string.Empty;
            }
        }

        private SetHotelBookingRequestResult __setHotelRequestDtlOldData { get; set; }

        private string __BedType;
        public string BedType {
            get { return this.__BedType; }
            set {
                Set(() => BedType, ref __BedType, value);
            }
        }

        private string __hotelCodes { get; set; }

        private string __hotelText;
        public string HotelText {
            get { return this.__hotelText; }
            set {
                Set(() => HotelText, ref __hotelText, value);
            }
        }

        private string __Region;
        public string Region {
            get { return this.__Region; }
            set {
                Set(() => Region, ref __Region, value);

                IsShowHotelPanel = !string.IsNullOrWhiteSpace(Region);
                if (HotelNameLst == null || HotelNameLst.Count < 1) {
                    HotelNameLst = new ObservableCollection<GetHotel_BookingResult>();
                    lvData = new ObservableCollection<GetHotel_BookingResult>();
                }
                LoadDistrictTabs();
                if (ParamIn.bActionType.Equals(ActionType.INSERT) && !string.IsNullOrWhiteSpace(Region)) {
                    LoadDefaultHotel();
                }
            }
        }

        private string __Remark;
        public string Remark {
            get { return this.__Remark; }
            set {
                Set(() => Remark, ref __Remark, value);
            }
        }

        private string __requestNumber;
        public string RequestNumber {
            get { return this.__requestNumber; }
            set { Set(() => RequestNumber, ref __requestNumber, value); }
        }

        private string __RoomAssigned;
        public string RoomAssigned {
            get { return this.__RoomAssigned; }
            set {
                Set(() => RoomAssigned, ref __RoomAssigned, value);
            }
        }

        private string __Status;
        public string Status {
            get { return this.__Status; }
            set {
                if (Set(() => Status, ref __Status, value)) {
                    if (Status == "CL" || Status == "RF") {
                        this.IsCancelVisible = true;
                        this.wCancelDate = RollsMary.Share.Utils.Now;
                        this.LoadCancelReasonDropDown();
                    } else {
                        this.IsCancelVisible = false;
                    }
                }
            }
        }

        private string __wCreatedBy;
        public string wCreatedBy {
            get { return this.__wCreatedBy; }
            set {
                Set(() => wCreatedBy, ref __wCreatedBy, value);
                RaisePropertyChanged("wCreatedBy");
            }
        }

        private string __wHeaderTitle;
        public string wHeaderTitle {
            get {
                return __wHeaderTitle;
            }
            set {
                Set(() => wHeaderTitle, ref __wHeaderTitle, value);
            }
        }

        private string __wOtherReason;
        public string wOtherReason {
            get { return __wOtherReason; }
            set { Set(() => wOtherReason, ref __wOtherReason, value); }
        }

        private string _wCancelReason;
        public string wCancelReason {
            get { return _wCancelReason; }
            set {
                Set(() => wCancelReason, ref _wCancelReason, value);
                IsOtherReasonVisible = (value == "05");
            }
        }

        private TabControl __tabControl;
        public TabControl tabControl {
            get { return this.__tabControl; }
            set { Set(() => tabControl, ref __tabControl, value); }
        }

        private UcAgentViewModel __UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (__UcAgentVM == null) {
                    __UcAgentVM = new UcAgentViewModel(this.FunctionCd);
                    __UcAgentVM.PropertyChanged += __UcAgentVM_PropertyChanged;
                    __UcAgentVM.wAgentCodeText = Lang.wAgentCodeIn;
                    __UcAgentVM.IsShowAgentRemark = false;
                }
                return __UcAgentVM;
            }
        }

        private UcDateViewModel _UcDateVM;
        public UcDateViewModel UcDateVM {
            get {
                //Load when using control
                if (_UcDateVM == null) {
                    _UcDateVM = new UcDateViewModel();
                    _UcDateVM.PropertyChanged += _UcDateVM_PropertyChanged;
                    _UcDateVM.IsShowYear = false;
                    _UcDateVM.IsShowYearMth = false;
                    _UcDateVM.IsShowDateText = false;
                    _UcDateVM.IsShowDate = true;
                    _UcDateVM.IsShowTime = true;
                }
                return _UcDateVM;
            }
        }

        private UcDebitDateViewModel _UCDebitDateVM;
        public UcDebitDateViewModel UCDebitDateVM {
            get {
                //Load when using control
                if (_UCDebitDateVM == null) {
                    _UCDebitDateVM = new UcDebitDateViewModel();
                    _UCDebitDateVM.PropertyChanged += _UCDebitDateVM_PropertyChanged;
                }
                return _UCDebitDateVM;
            }
        }

        private UcStrCounterAndAccountViewModel _UcStrCounterAndAccountVM;
        public UcStrCounterAndAccountViewModel UcStrCounterAndAccountVM {
            get {
                if (_UcStrCounterAndAccountVM == null) {
                    _UcStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Visible, true, false);
                    _UcStrCounterAndAccountVM.PropertyChanged += _UcStrCounterAndAccountVM_PropertyChanged;
                }

                return _UcStrCounterAndAccountVM;
            }
            set { Set(() => UcStrCounterAndAccountVM, ref _UcStrCounterAndAccountVM, value); }
        }

        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get {
                //Load when using control
                if (__ucUpdatedbyVM == null) {
                    __ucUpdatedbyVM = new UcUpdatedbyViewModel();
                    __ucUpdatedbyVM.PropertyChanged += __ucUpdatedbyVM_PropertyChanged;
                }
                return __ucUpdatedbyVM;
            }
        }

        public Option __hotelName;
        public Option HotelName {
            get { return this.__hotelName; }
            set {
                Set(() => HotelName, ref __hotelName, value);
            }
        }

        public string __lockMessage;
        public string LockMessage {
            get { return this.__lockMessage; }
            set { Set(() => LockMessage, ref __lockMessage, value); }
        }
        public string __regionName;
        public string RegionName {
            get { return this.__regionName; }
            set { Set(() => RegionName, ref __regionName, value); }
        }

        public static List<GetHotel_BookingResult> HotelNameLstTemp { get; set; }
        #endregion PROPERTY

        #region CONSTRUCTOR
        public HotelBookingRequestDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
            HotelNameLstTemp = new List<GetHotel_BookingResult>();
            ServiceCounterLst = new ObservableCollection<GetServiceCoutnerListByHotelResult>();
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        public override bool Before_CloseCommand() {
            return base.Before_CloseCommand();
        }

        public override bool Before_SaveCommand() {
            if (!ValidateAutoComplete()) return false;
            //if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDebitStrCounter)) {
            //    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelRequest, " " + Lang.wDebitServiceCounter)));
            //    return false;
            //} else
            if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wReqStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelRequest, " " + Lang.wStrCntRequestedForBooking)));
                return false;
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelRequest, " " + Lang.wAccountRequest)));
                return false;
                //} else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode))) {
                //    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelRequest, " " + Lang.wDebitAccount)));
                //    return false;
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDepartmentRequested))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelRequest, " " + Lang.wDepReqForBooking)));
                return false;
            } else if ((string.IsNullOrEmpty(Region))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelRequest, " " + Lang.wRegion)));
                return false;
            } else if (NumberOfRoom == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelRequest, " " + Lang.wQuantity)));
                return false;
            } else if (NumberOfRoom.Equals(0)) {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.wHotelRequest, " " + Lang.msg_QuantityCanNotBeZero)));
                return false;
            } else if (DayOfStay.Equals(0)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelRequest, " " + Lang.wDayOfStay)));
                return false;
            } else if (StartDate == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelRequest, " " + Lang.wStartDate)));
                return false;
            } else if (EndDate == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelRequest, " " + Lang.wEndDate)));
                return false;
            } else if (Agent.Equals(-1)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelRequest, " " + Lang.wRequestClient)));
                return false;
            } else if (HotelNameLst == null) {
                ShowMessage(DialogType.Caution, Lang.wAddHotel);
                return false;
            } else if ((ServiceCounterLst == null || ServiceCounterLst.Count == 0) && HotelNameLst.Count > 0) {
                ShowMessage(DialogType.Caution, Lang.wNoServiceCounter);
                return false;
            }

            return base.Before_SaveCommand();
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

        public async override void Preload() {
            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                //UcStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Collapsed, true, false);
                UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Collapsed;
                UcStrCounterAndAccountVM.IsUpdate = true;
                UcStrCounterAndAccountVM.LoadData(true);
                UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

                UcStrCounterAndAccountVM.IsUpdate = false;
                HotelNameLst = new ObservableCollection<GetHotel_BookingResult>();
                //Set_CommandEnable(CommandLst.SaveCommand, true);
            } else {
                //UcStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Collapsed, true, false);
                UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Collapsed;
                UcStrCounterAndAccountVM.IsUpdate = true;
                UcStrCounterAndAccountVM.LoadData(true);
                UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

                UcStrCounterAndAccountVM.IsUpdate = false;
                UcStrCounterAndAccountVM.IsEnable = true;

                //bool IsLocked = false;
                IsLocked = await CheckIsLockEnabled((ParamIn.bData as GetHotelBookingRequestResult).RowID);

                if (IsLocked) {
                    Set_CommandEnable(CommandLst.SaveCommand, false);
                    LockMessage = Lang.wLocked;
                    ShowMessage(DialogType.Warning, Lang.wHotelRequestLockedWarning);
                }
                LoadAssignRemark();
            }
            AssignedHotelBookingDetails = new ObservableCollection<GetAssignedHotelBookingDetailsResult>();
            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);

            IsVisibleCnt = true;
            HotelRequestResultData = new GetHotelBookingRequestResult();
            //UcCreateDateVM.wDate = DateTime.Today.Date;
            //UcCreateDateVM.wTime = DateTime.Now;
            wCreatedBy = LoginInfo.wUserId;
            // LoginInfo.wUsrSysLang = "zh-TW";
            LoadStatus();
            //Status = StatusLst.Where(x => x.Key == "P").Select(x => x.Title).FirstOrDefault();
            //            Status = "In Progress";
            StartDate = DateTime.Now.Date;
            EndDate = DateTime.Now.Date.AddDays(1);
            SelectEndtDate = DateTime.Now.Date.AddDays(1);
            DayOfStay = (int)(EndDate - StartDate).TotalDays;
            //NumberOfRoom = 0;
            // UcStrCounterAndAccountVM.IsVisible = false;
            List<Task> _taskList = new List<Task>();
            _taskList.Add(Task.Factory.StartNew(() => LoadDropDown()));

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                UcStrCounterAndAccountVM.IsEnable = true;
                UcStrCounterAndAccountVM.IsEditMode = true;
                GetHotelBookingRequestResult _result = ParamIn.bData as GetHotelBookingRequestResult;
                if ((Char.ToUpper(_result.wIsAgentHotel) == 'Y')) {
                    IsAgentHotel = true;
                } else {
                    IsAgentHotel = false;
                }

                if ((Char.ToUpper(_result.wIsSelectRoom) == 'Y')) {
                    IsSelectRoom = true;
                } else {
                    IsSelectRoom = false;
                }
                HotelRequestResultData.RowID = _result.RowID;
                Region = _result.wRegionCode;
                if (!string.IsNullOrEmpty(_result.wRegionCode) && RegionLst != null && RegionLst.Count > 0) {
                    SelectedRegion = RegionLst.Where(dl => dl.Key == _result.wRegionCode).FirstOrDefault();
                }

                Status = _result.wStatus;
                DayOfStay = _result.wDayOfStay;
                StartDate = _result.wStartDate;
                EndDate = _result.wEndDate;
                SelectEndtDate = _result.wStartDate.AddDays(1);
                BedType = _result.wBedType;
                Remark = _result.wRemark;
                RequestNumber = _result.wRequestNo;
                RoomAssigned = _result.wRoomAssigned;
                NumberOfRoom = _result.wNumberOfRoom;
                //取消原因
                this.wUnqualified = _result.wUnqualifiedRid;
                this.wCancelDate = _result.wCancelDt;
                this.wCancelReason = _result.wCancelReasonCd;
                this.wOtherReason = _result.wOtherReason;
                this.wCancelBy = _result.wCancelBy;

                UcUpdatedbyVM.wUpdByCName = _result.wUpdByCName;
                UcUpdatedbyVM.wUpdDt = _result.wUpdDt;
                UcUpdatedbyVM.wCreateDate = _result.wCrtDt;
                UcUpdatedbyVM.wCreatedByCName = _result.wCreatedByCName;

                UcUpdatedbyVM.IsShow = true;

                if (!string.IsNullOrEmpty(Region)) {
                    IsShowHotelPanel = true;
                }
                IsBusy = true;
                try {
                    UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = "Y";
                    UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = "Y";
                    UcStrCounterAndAccountVM.SetServiceCounterAndAccount(_result.wDebitCounterRid.GetValueOrDefault(), _result.wReqCounterRid,
                        _result.wAgentCodeIn, _result.wDebitAgentCodeIn, _result.wAsstBooker, _result.wAssBookerTel,
                        _result.wReqCustomerRid.GetValueOrDefault(), _result.wReqDepartment, _result.wReqUserRid.GetValueOrDefault(),
                        _result.wDebitCustomerRid.GetValueOrDefault(), _result.wApprovalAgentCodeIn,
                        _result.wAsstBookerEmail, _result.wDeptFollwedCd, _result.wStaffFollwedRid, _result.wStaffTelephone, _result.wOwnerAuthTelephone);
                    UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = string.Empty;
                    UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = string.Empty;
                    UcStrCounterAndAccountVM.wAssistantBookerPhn = (ParamIn.bData as GetHotelBookingRequestResult).wAssBookerTel;
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", Lang.txtHotelRemoved, ex.Message));
                } finally {
                    IsBusy = false;
                }

                //异步线程集合更新失败,改为在LoadAssignedHotel内调用异步接口GetAssignedHotelBookingDetailsAsync
                _taskList.Add(Task.Factory.StartNew(() => LoadAssignedHotel()));
                //LoadAssignedHotel();
                var hotelBookingRequestStatus = (ParamIn.bData as GetHotelBookingRequestResult).wStatus;
                LockUnLockFields(hotelBookingRequestStatus);
            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                //_taskList.Add(Task.Factory.StartNew(() => LoadHotelData()));
                LoadHotelData();
                UcStrCounterAndAccountVM.IsEnable = true;
                ObservableCollection<GetHotelBookingRequestResult> record = ParamIn.bData as ObservableCollection<GetHotelBookingRequestResult>;
                if (record != null && record.Count > 0)
                    HotelRequestResultData.wSeqNo = record.Max(obj => obj.wSeqNo) + 1;// (from obj in record select obj.wSeqNo).fir
                else {
                    HotelRequestResultData.wSeqNo = 1;
                }
                //只有「中央客戶訂務部」才默認「接受外館酒店」
                IsAgentHotel = LoginInfo.wServiceCounterRid == 10000000010006;
                IsSelectRoom = false;
                Status = "P";
            }

            IsDeleteHotelsAvailble = true;
            UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Collapsed;
            UcStrCounterAndAccountVM.IsVisibleDebitSerCounter = false;
            KeepOldValues();

            if (ParamIn != null) {
                this.PageActionType = ParamIn.bActionType;

                if (UcStrCounterAndAccountVM != null)
                    UcStrCounterAndAccountVM.PageActionType = this.PageActionType;
            }

            Task.WaitAll(_taskList.ToArray());
            UcStrCounterAndAccountVM.IsInitState = false;
            IsInitState = false;
            base.Preload();
        }

        public override void Run_ResetCommand() {
            this.Preload();
            base.Run_ResetCommand();
        }

        public override async void Run_SaveCommand() {
            try {
                this.IsBusy = true;
                if (Remark == null)
                    Remark = "";
                long _currentRowId = 0;
                StringBuilder _hotelCodeCSV = new StringBuilder();
                if (ParamIn.bActionType == ActionType.INSERT) {
                    _currentRowId = 0;
                } else {
                    _currentRowId = HotelRequestResultData.RowID;
                }

                long _wClientRequested = 0;
                long _wDebitCounterRid = -1;
                long _wReqStrCounter = 0;
                long _wDebitClientName = -1;
                long _wStaffRequested = 0;

                //long.TryParse(UcStrCounterAndAccountVM.wDebitStrCounter, out _wDebitCounterRid);
                long.TryParse(UcStrCounterAndAccountVM.wReqStrCounter, out _wReqStrCounter);
                long.TryParse(UcStrCounterAndAccountVM.wClientRequested, out _wClientRequested);
                long.TryParse(UcStrCounterAndAccountVM.wStaffRequested, out _wStaffRequested);
                //long.TryParse(UcStrCounterAndAccountVM.wDebitClientAccount, out _wDebitClientName);

                ActionHotelBookingRequestRt rt = new ActionHotelBookingRequestRt();
                rt.pResult = new ActionHotelRequestRt();

                List<SetHotelBookingRequestDtlResult> setHotelBookingRequestDtlResultList = new List<SetHotelBookingRequestDtlResult>();
                var createdByCounterRid = LoginInfo.wServiceCounterRid;
                if ((ServiceCounterLst != null && HotelNameLst != null) && (ServiceCounterLst.Count > 0 && HotelNameLst.Count > 0)) {
                    SetHotelBookingRequestDtlResult currentSetHotelBookingRequestDtlResult;

                    if (ParamIn.bActionType == ActionType.INSERT) {
                        ////foreach (var hotel in HotelNameLst.Distinct()) {
                        //Get the central service counter
                        ////var csc = (from x in ServiceCounterLst
                        ////           where x.wIsCentralServiceCounter == 1 && x.wHotelRowID == 0
                        ////           select x.RowID);
                        //Check whether the CSC has allotments
                        ////bool hasAllotmentsForCSC = (csc.OfType<long>().Count() > 1) ? true : false;
                        //Get the service counters of the hotel
                        ////var serviceCounters = (from x in ServiceCounterLst
                        ////                       where x.wHotelCode == hotel.wCode
                        ////                       select x.RowID);
                        ////var cscCountInList = (from x in ServiceCounterLst
                        ////                      where x.RowID == csc.FirstOrDefault()
                        ////                      select x).Count();
                        ////bool hasMultipleRecordsForCSC = (cscCountInList > 1) ? true : false;
                        //////Add Central Service Counter for the hotels which doesn't have serviceCounter
                        ////if (serviceCounters.OfType<long>().Count() == 0) {
                        ////    serviceCounters = csc;
                        ////} else {
                        ////    serviceCounters = serviceCounters.Append(csc.FirstOrDefault());
                        ////}

                        ////if (hasMultipleRecordsForCSC && serviceCounters.OfType<long>().Count() > 0) {
                        ////    var item = (from x in ServiceCounterLst
                        ////                where x.wIsCentralServiceCounter == 1 && x.wHotelRowID == 0
                        ////                select x).FirstOrDefault();
                        ////    ServiceCounterLst.Remove(item);
                        ////}

                        foreach (var serviceCounter in ServiceCounterLst) {
                            currentSetHotelBookingRequestDtlResult = new SetHotelBookingRequestDtlResult() {
                                RowID = 0,
                                wHotelCode = serviceCounter.wHotelCode,
                                wPriority = HotelNameLst.Where(p => p.wCode == serviceCounter.wHotelCode).FirstOrDefault().wPriority,
                                wHotelRequestRid = _currentRowId,
                                wCounterRid = serviceCounter.RowID,
                                wIsReject = 'N',
                                wCrtDt = RollsMary.Share.Utils.Now,
                                wCrtBy = base.UpdateUserRid ?? 0,
                                //wUpdBy = (long)LoginInfo.wUserRid,
                                wUpdBy = base.UpdateUserRid ?? 0,
                                wUpdDt = RollsMary.Share.Utils.Now,
                                //Following fields need to be updated once confirmed
                                wLine = 0,
                                wSeqNo = 0,
                                wTotalProvideRoomQty = 0,
                                wCrtByCounterRid = LoginInfo.wServiceCounterRid
                            };
                            setHotelBookingRequestDtlResultList.Add(currentSetHotelBookingRequestDtlResult);
                        }

                        ////}
                    } else {
                        if (ParamIn.bData != null && (ParamIn.bData as GetHotelBookingRequestResult) != null)
                            createdByCounterRid = (ParamIn.bData as GetHotelBookingRequestResult).wCounterRid;
                        else if (ParamIn.bData != null && (ParamIn.bData as GetHotelBookingRequestDetailsByPkgIdResult) != null) {
                            createdByCounterRid = (ParamIn.bData as GetHotelBookingRequestDetailsByPkgIdResult).wCounterRid;
                        }

                        foreach (var serviceCounter in ServiceCounterLst) {
                            var line = (from x in AssignedHotelBookingDetails
                                        where x.wCode == serviceCounter.wHotelCode && x.ServiceCounterRID == serviceCounter.RowID
                                        select x.wLine).FirstOrDefault();
                            var seqNo = (from x in AssignedHotelBookingDetails
                                         where x.wCode == serviceCounter.wHotelCode && x.ServiceCounterRID == serviceCounter.RowID
                                         select x.wSeqNo).FirstOrDefault();
                            var isRejected = (from x in AssignedHotelBookingDetails
                                              where x.wCode == serviceCounter.wHotelCode && x.ServiceCounterRID == serviceCounter.RowID
                                              select x.IsRejected).FirstOrDefault();

                            var crtBy = (from x in AssignedHotelBookingDetails
                                         where x.wCode == serviceCounter.wHotelCode && x.ServiceCounterRID == serviceCounter.RowID
                                         select x.wCrtBy).FirstOrDefault();
                            var crtDt = (from x in AssignedHotelBookingDetails
                                         where x.wCode == serviceCounter.wHotelCode && x.ServiceCounterRID == serviceCounter.RowID
                                         select x.wCrtDt).FirstOrDefault();
                            var updBy = (from x in AssignedHotelBookingDetails
                                         where x.wCode == serviceCounter.wHotelCode && x.ServiceCounterRID == serviceCounter.RowID
                                         select x.wUpdBy).FirstOrDefault();
                            var updDt = (from x in AssignedHotelBookingDetails
                                         where x.wCode == serviceCounter.wHotelCode && x.ServiceCounterRID == serviceCounter.RowID
                                         select x.wUpdDt).FirstOrDefault();
                            var rowId = (from x in AssignedHotelBookingDetails
                                         where x.wCode == serviceCounter.wHotelCode && x.ServiceCounterRID == serviceCounter.RowID
                                         select x.RowID).FirstOrDefault();

                            currentSetHotelBookingRequestDtlResult = new SetHotelBookingRequestDtlResult() {
                                RowID = (rowId > 0) ? rowId : 0,
                                wHotelCode = serviceCounter.wHotelCode,
                                wHotelRequestRid = _currentRowId,
                                wCounterRid = serviceCounter.RowID,
                                wIsReject = (isRejected == '\0' ? 'N' : isRejected),
                                wCrtDt = (crtBy == 0 ? RollsMary.Share.Utils.Now : (crtDt != DateTime.MinValue) ? crtDt : RollsMary.Share.Utils.Now),
                                wCrtBy = (crtBy == 0 ? (long)LoginInfo.wUserRid : (crtBy > 0) ? crtBy : 0),
                                //wUpdBy = (long)LoginInfo.wUserRid,
                                wUpdBy = base.UpdateUserRid ?? 0,
                                wUpdDt = RollsMary.Share.Utils.Now,
                                //Following fields need to be updated once confirmed
                                wLine = (line > 0) ? line : 0,
                                wSeqNo = (seqNo > 0) ? seqNo : 0,
                                wTotalProvideRoomQty = serviceCounter.wQuantityApproved,
                                wCrtByCounterRid = LoginInfo.wServiceCounterRid
                            };

                            if (HotelNameLst.Count > 0) {
                                GetHotel_BookingResult _hotelResult = HotelNameLst.ToList().Find(x => x.wCode == currentSetHotelBookingRequestDtlResult.wHotelCode);
                                if (_hotelResult != null)
                                    currentSetHotelBookingRequestDtlResult.wPriority = _hotelResult.wPriority;
                            }
                            setHotelBookingRequestDtlResultList.Add(currentSetHotelBookingRequestDtlResult);
                        }
                    }

                    foreach (var hotel in HotelNameLst.Distinct()) {
                        _hotelCodeCSV.Append(hotel.wCode + ",");
                    }
                }

                SetHotelBookingRequestResult setHotelBookingRequestResult =
                     new SetHotelBookingRequestResult() {
                         wRequestNo = "R0000001", // This will be overridden in set stored procedure
                         wReqCounterRid = _wReqStrCounter,
                         wDebitCounterRid = _wDebitCounterRid,
                         wReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested,
                         //   wDebitAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount,
                         wDebitAgentCodeIn = string.Empty,
                         wReqCustomerRid = _wClientRequested,
                         wDebitCustomerRid = _wDebitClientName,
                         wReqDepartment = UcStrCounterAndAccountVM.wDepartmentRequested,
                         wAsstBooker = UcStrCounterAndAccountVM.ComboText,//UcStrCounterAndAccountVM.wAssistantBooker, //_wAssistantBooker.ToString(),//
                         wAssBookerTel = UcStrCounterAndAccountVM.wAssistantBookerPhn,
                         wReqUserRid = _wStaffRequested,
                         wNumberOfRoom = (int)NumberOfRoom,
                         wRegion = Region,
                         wStartDate = StartDate,
                         RowID = _currentRowId,
                         wHotelCodeSCV = _hotelCodeCSV.ToString(),
                         wEndDate = EndDate,
                         wDayOfStay = DayOfStay,
                         wIsAgentHotel = IsAgentHotel ? 'Y' : 'N',
                         wIsSelectRoom = IsSelectRoom ? 'Y' : 'N',
                         wBedType = string.IsNullOrWhiteSpace(BedType) ? string.Empty : BedType,
                         wRemark = Remark,

                         wCrtDt = RollsMary.Share.Utils.Now,
                         wCrtBy = base.UpdateUserRid ?? 0,
                         //wUpdBy = (long)LoginInfo.wUserRid,
                         wUpdBy = base.UpdateUserRid ?? 0,
                         wUpdDt = RollsMary.Share.Utils.Now,
                         //Following fields need to be updated once confirmed
                         wStatus = Status,
                         wApprovalAgentCodeIn = UcStrCounterAndAccountVM.wOwnerCode,
                         // wIsLock = 'N',
                         wLockCounterRid = 0,
                         // wSeqNo = 0
                         wCounterRid = createdByCounterRid,
                         wTravePkgRid = wTravelPkgRid,
                         wAsstBookerEmail = UcStrCounterAndAccountVM.wAsstBookerEmail,
                         wDeptFollwedCd = UcStrCounterAndAccountVM.wDeptFollwedCd,
                         wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid,
                         wStaffTelephone = UcStrCounterAndAccountVM.wStaffTelephone,
                         wOwnerAuthTelephone = UcStrCounterAndAccountVM.wOwnerAuthTelephone
                     };

                rt.pResult.pSetHotelBookingRequestResult = setHotelBookingRequestResult;
                rt.pResult.pSetHotelBookingRequestDtlResult = setHotelBookingRequestDtlResultList.ToArray<SetHotelBookingRequestDtlResult>();
                rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                ActionHotelBookingRequestRp _rep = await Task.Factory.StartNew(() => __repository.ActionHotelBookingRequest(rt, ParamIn.bActionType));
                if (_rep.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                    KeepOldValues();
                } else
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Hotel Room Name Setting", ParamIn.bActionType.ToString(), _rep.msg));
                Run_CloseCommand();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Hotel Room Name Setting", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.HOTELREQUESTDTL;
            ModuleTitle = "HOTELREQUESTDTL";
            TitleName = Lang.typeHOTELREQUESTLST_Core;
            base.Set_ViewModel();
        }
        #endregion OVERRIDE FUNCTIONS

        #region EVENTS
        private void __UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcAgentViewModel" + "_" + e.PropertyName);
        }

        private void __ucUpdatedbyVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcUpdatedbyViewModel" + "_" + e.PropertyName);
        }

        private void _UcDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDateViewModel" + "_" + e.PropertyName);
        }

        private void _UCDebitDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDebitDateViewModel" + "_" + e.PropertyName);
        }

        private void _UcStrCounterAndAccountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcStrCounterAndAccountViewModel" + "_" + e.PropertyName);
            //新增時 只有「中央客戶訂務部」才默認「接受外館酒店」
            if (e.PropertyName == "wReqStrCounter" && ParamIn.bActionType.Equals(ActionType.INSERT)) {
                IsAgentHotel = (sender as UcStrCounterAndAccountViewModel).wReqStrCounter == "10000000010006";
            }
        }
        #endregion EVENTS

        #region ASYNC CALLS
        private async Task<bool> CheckIsLockEnabled(long hotelRequestId) {
            IsBusy = true;
            try {
                GetLockServiceCounterForHotelRequestRt _rt = new GetLockServiceCounterForHotelRequestRt() {
                    wHotelRequestRid = hotelRequestId,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bPageSize = int.MaxValue
                };
                GetLockServiceCounterForHotelRequestRp _u = await __repository.GetLockServiceCounterForHotelRequestAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        return (_u.wLst[0].wLockCounterRid != 0 && _u.wLst[0].wLockCounterRid != LoginInfo.wServiceCounterRid);
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", Lang.txtHotelRemoved, ex.Message));
            } finally {
                IsBusy = false;
            }
            return false;
        }

        private async void LoadDropDown() {
            RegionLst = Helper.Utils.GetLookupList("REGION").ToList();
            BedTypeLst = Helper.Utils.GetLookupList("BED_TYPE").ToList();
            DistrictLst = Helper.Utils.GetLookupList("DISTRICT", true, false).ToList();

            IsBusy = true;

            try {
                List<Option> _personLst = new List<Option>();
                GetPersonListRp getPersonList = await __repository.GetPersonListAsync();
                _personLst.Add(new Option { Title = string.Empty, Key = " " });
                if (getPersonList.msg.Equals("OK") && getPersonList.wRecordCount > 0) {
                    foreach (var result in getPersonList.wLst)
                        _personLst.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                PersonLst = _personLst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", Lang.txtHotelRemoved, ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private async void OkCommand(object pRecord) {
            StringBuilder hoteCodesCSV = new StringBuilder();

            if (HotelNameLst == null) {
                HotelNameLst = new ObservableCollection<GetHotel_BookingResult>();
            }

            foreach (var gethotelResult in HotelNameLstTemp) {
                if (HotelNameLst.Where(x => x.wCode.Equals(gethotelResult.wCode)).Count() == 0) {
                    HotelNameLst.Add((GetHotel_BookingResult)RollsMary.Share.Utils.CloneObject(gethotelResult));
                    IsSelectAllHotelsAvailble = true;
                    IsSelectAllHotels = false;
                    IsDeleteHotelsAvailble = true;
                    hoteCodesCSV.Append(gethotelResult.wCode + ",");
                    newlyAdded.Add(gethotelResult.wCode);
                }
            }

            LoadHotelData();
            hoteCodesCSV.Clear();
            foreach (var item in HotelNameLst) {
                hoteCodesCSV.Append(item.wCode + ",");
            }

            mSysTableModel _item = SysInfo.mSysTable.FirstOrDefault(p => p.wItemCode.Equals("CENTRAL_COUNTER"));
            string serviceCounterId = _item.wValue;
            string serviceCenterCounterName = (from x in SysInfo.mServiceCounter where x.RowID.ToString() == serviceCounterId select x.wName).FirstOrDefault();

            if (!string.IsNullOrWhiteSpace(hoteCodesCSV.ToString())) {
                if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                    GetServiceCoutnerListByHotel(hoteCodesCSV.ToString());

                    string[] listStrLineElements = hoteCodesCSV.ToString().Split(',');
                    if (listStrLineElements != null && listStrLineElements.Length > 0 && !IsSelectRoom) {
                        foreach (var item in listStrLineElements) {
                            if (!string.IsNullOrWhiteSpace(item)) {
                                var hotelName = (from x in HotelNameLst where x.wCode == item select x.wName).FirstOrDefault();
                                GetServiceCoutnerListByHotelResult counterDetail = new GetServiceCoutnerListByHotelResult();
                                counterDetail.RowID = Int64.Parse(serviceCounterId);
                                counterDetail.wIsCentralServiceCounter = 1;
                                counterDetail.wHotelCode = item;
                                counterDetail.wName = serviceCenterCounterName;
                                counterDetail.wQuantityApproved = 0;
                                counterDetail.wIsRejected = "No";
                                counterDetail.wHotelAssigned = hotelName;
                                counterDetail.wStatus = "P";
                                counterDetail.wIsRejected = "No";

                                if (ServiceCounterLst == null)
                                    ServiceCounterLst = new ObservableCollection<GetServiceCoutnerListByHotelResult>();
                                ServiceCounterLst.Add(counterDetail);
                            }
                        }
                    }
                    TabItems.ToList().FirstOrDefault().DataList.ToList().ForEach(x => x.wIsSelected = false);
                    TabItems.ToList().FirstOrDefault().IsAllSelected = false;
                } else {
                    ServiceCounterLst.Clear();
                    LoadAssignedHotelBookingDetails();

                    List<string> hotelCodes = new List<string>();

                    hotelCodes = hoteCodesCSV.ToString().Split(',').ToList();

                    ObservableCollection<GetServiceCoutnerListByHotelResult> lstToDelete = new ObservableCollection<GetServiceCoutnerListByHotelResult>();

                    foreach (var item in ServiceCounterLst) {
                        if (!hoteCodesCSV.ToString().Contains(item.wHotelCode)) {
                            var itemForRemove = (from x in ServiceCounterLst where x.wHotelCode == item.wHotelCode select x);
                            ObservableCollection<GetServiceCoutnerListByHotelResult> lst = new ObservableCollection<GetServiceCoutnerListByHotelResult>(itemForRemove);
                            foreach (var removeItem in lst) {
                                lstToDelete.Add(removeItem);
                            }
                        }
                    }

                    foreach (var item in lstToDelete) {
                        ServiceCounterLst.Remove(item);
                    }

                    GetServiceCoutnerListByHotelRt _rt = new GetServiceCoutnerListByHotelRt() {
                        pHotelCodes = string.Join(",", newlyAdded.Distinct())
                    };

                    IsBusy = true;
                    try {
                        GetServiceCoutnerListByHotelRp _u = __repository.GetServiceCoutnerListByHotel(_rt);
                        if (_u.msg == "OK") {
                            if (_u.wRecordCount > 0) {
                                GetServiceCoutnerListByHotelResult[] _lst = _u.wLst;
                                TempServiceCounterLst = new ObservableCollection<GetServiceCoutnerListByHotelResult>(_lst);
                            }
                        }
                    } catch (Exception ex) {
                        ShowMessage(DialogType.Error, string.Format("{0} - {1}", Lang.txtHotelRemoved, ex.Message));
                    } finally {
                        IsBusy = false;
                    }

                    foreach (var item in newlyAdded) {
                        var sc = (from x in ServiceCounterLst where x.wHotelCode == item select x);
                        if (sc.Count() == 0) {
                            if (TempServiceCounterLst != null) {
                                var counterRID = (from x in TempServiceCounterLst
                                                  where x.wHotelCode == item
                                                  select x.RowID).ToList();
                                //Add the hotel service counters
                                if (counterRID.Count > 0) {
                                    foreach (var crid in counterRID) {
                                        var hName = (from x in HotelNameLst where x.wCode == item select x.wName).FirstOrDefault();
                                        var serviceCounterName = (from x in TempServiceCounterLst where x.RowID == crid select x.wName).FirstOrDefault();
                                        GetServiceCoutnerListByHotelResult res = new BookingService.GetServiceCoutnerListByHotelResult() {
                                            wHotelCode = item,
                                            RowID = crid,
                                            wQuantityApproved = 0,
                                            wName = serviceCounterName,
                                            wHotelAssigned = hName,
                                            wStatus = "P", //"In Progress",
                                            wIsRejected = "No"
                                        };
                                        ServiceCounterLst.Add(res);
                                    }
                                }
                            }

                            //Add the central service counter
                            //if (IsAgentHotel) {
                            //    var hotelName = (from x in HotelNameLst where x.wCode == item select x.wName).FirstOrDefault();
                            //    GetServiceCoutnerListByHotelResult cres = new BookingService.GetServiceCoutnerListByHotelResult() {
                            //        wHotelCode = item,
                            //        RowID = Int64.Parse(serviceCounterId),
                            //        wQuantityApproved = 0,
                            //        wName = serviceCenterCounterName,
                            //        wHotelAssigned = hotelName,
                            //        wStatus = "P",
                            //        wIsRejected = "No"
                            //    };
                            //    ServiceCounterLst.Add(cres);
                            //}
                        }
                    }
                    foreach (var item in HotelNameLst) {
                        //Add the central service counter
                        if (!IsSelectRoom) {
                            GetServiceCoutnerListByHotelResult cres = new BookingService.GetServiceCoutnerListByHotelResult() {
                                wHotelCode = item.wCode,
                                RowID = Int64.Parse(serviceCounterId),
                                wQuantityApproved = 0,
                                wName = serviceCenterCounterName,
                                wHotelAssigned = item.wName,
                                wStatus = "P",
                                wIsRejected = "No"
                            };

                            if (ServiceCounterLst != null) {
                                if (ServiceCounterLst.Where(x => x.wHotelCode == cres.wHotelCode && x.RowID == Int64.Parse(serviceCounterId) && x.wHotelAssigned == cres.wHotelAssigned).FirstOrDefault() == null) {
                                    ServiceCounterLst.Add(cres);
                                }
                            }
                        }
                    }

                    TabItems.ToList().FirstOrDefault().DataList.ToList().ForEach(x => x.wIsSelected = false);
                    TabItems.ToList().FirstOrDefault().IsAllSelected = false;
                }
                ServiceCounterLst.Distinct();
                IsDeleteHotelsAvailble = true;
            }

            //當 不接受外館酒店的時候就需要移除未派房的，中央訂務部的 record.
            if (IsSelectRoom && ServiceCounterLst != null) {
                var incorrectItems = ServiceCounterLst.Where(x => x.wQuantityApproved == 0 && x.wQuantityConfirmed == 0 && x.RowID == Int64.Parse(serviceCounterId));
                if (incorrectItems != null) {
                    ObservableCollection<GetServiceCoutnerListByHotelResult> deletelst = new ObservableCollection<GetServiceCoutnerListByHotelResult>(incorrectItems);
                    foreach (var item in deletelst) {
                        ServiceCounterLst.Remove(item);
                    }
                }
            }
        }

        public async void LoadAssignRemark() {
            var _rt = new GetAssignedRoomTaskSheetLstRt() {
                pHotelRequestRid = ParamIn.bRowID,
                pRelatedType = "eHotelRequestDtl",
                bMainCompNo = LoginInfo.wCompNo,
                pStatus = 'A',
                bPageSize = int.MaxValue
            };
            var _u = await Task.Factory.StartNew(() => __repository.GetAssignedRoomTaskSheetLst(_rt));
            if (_u.msg == "OK") {
                if (_u.wRecordCount > 0) {
                    AssignRoomTaskSheetLst = new ObservableCollection<GetAssignedRoomTaskSheetLstResult>(_u.wLst);
                }
            }
        }
        #endregion ASYNC CALLS

        #region PRIVATE FUNCTIONS
        private bool CompareHotelAssignChanges() {
            if (__setHotelRequestDtlOldData.wDayOfStay != DayOfStay)
                return true;
            else if (__setHotelRequestDtlOldData.wIsAgentHotel != (IsAgentHotel ? 'Y' : 'N'))
                return true;
            else if (__setHotelRequestDtlOldData.wNumberOfRoom != NumberOfRoom.GetValueOrDefault())
                return true;
            else if (__setHotelRequestDtlOldData.wBedType != (string.IsNullOrWhiteSpace(BedType) ? string.Empty : BedType))
                return true;
            else if (__setHotelRequestDtlOldData.wRemark != Remark)
                return true;
            else if (__hotelCodes != GetHotelName())
                return true;
            return false;
        }

        private void FilterHotelsWithName() {
            if (HotelName != null && HotelName.Title != null)
                LoadDistrictTabs(HotelName.Title);
            else
                LoadDistrictTabs("");
        }

        private string GetHotelName() {
            string _hotelCodes = string.Empty;
            if (HotelNameLst != null && HotelNameLst.Count > 0) {
                List<GetHotel_BookingResult> _hotelList = HotelNameLst.ToList();
                _hotelList.OrderBy(x => x.wCode).ToList();
                _hotelCodes = string.Join("|", _hotelList.Select(x => x.wCode).ToArray());
            }
            return _hotelCodes;
        }

        private void GetServiceCoutnerListByHotel(string hoteCodesCSV) {
            try {
                GetServiceCoutnerListByHotelRt _rt = new GetServiceCoutnerListByHotelRt() {
                    pHotelCodes = hoteCodesCSV
                };
                GetServiceCoutnerListByHotelRp _u = __repository.GetServiceCoutnerListByHotel(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetServiceCoutnerListByHotelResult[] _lst = _u.wLst;
                        ServiceCounterLst = new ObservableCollection<GetServiceCoutnerListByHotelResult>(_lst);
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", Lang.txtHotelRemoved, ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private SetHotelBookingRequestResult GetSetHotelRequestData() {
            SetHotelBookingRequestResult setHotelBookingRequestResult =
                 new SetHotelBookingRequestResult() {
                     wNumberOfRoom = (int)NumberOfRoom.GetValueOrDefault(),
                     wRegion = Region,
                     wStartDate = StartDate,
                     wEndDate = EndDate,
                     wDayOfStay = DayOfStay,
                     wIsAgentHotel = IsAgentHotel ? 'Y' : 'N',
                     wBedType = string.IsNullOrWhiteSpace(BedType) ? string.Empty : BedType,
                     wRemark = Remark,
                     wTravePkgRid = wTravelPkgRid
                 };
            return setHotelBookingRequestResult;
        }

        private void IsAgentHotelChange() {
            //LoadDistrictTabs();
        }

        private void IsSelectRoomChange() {
            LoadDistrictTabs();
        }

        private void KeepOldValues() {
            __setHotelRequestDtlOldData = (SetHotelBookingRequestResult)RollsMary.Share.Utils.CloneObject(GetSetHotelRequestData());
            __hotelCodes = GetHotelName();
            UcStrCounterAndAccountVM.SetOldObject();
            IsDirty = false;
        }

        private void LoadAssignedHotel() {
            try {
                List<string> HotelName1 = new List<string>();
                string HotelNameInput = (ParamIn.bData as GetHotelBookingRequestResult).wHotelCodeSCV;
                GetAssignedHotelBookingDetailsRt _rt = new GetAssignedHotelBookingDetailsRt() {
                    pHotelRequestId = HotelRequestResultData.RowID,
                    bPageSize = int.MaxValue
                };

                GetAssignedHotelBookingDetailsRp _u = __repository.GetAssignedHotelBookingDetails(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetAssignedHotelBookingDetailsResult[] _lst = _u.wLst;
                        AssignedHotelBookingDetails = new ObservableCollection<GetAssignedHotelBookingDetailsResult>(_lst);

                        if (AssignedHotelBookingDetails.Count > 0) {
                            foreach (GetAssignedHotelBookingDetailsResult item in AssignedHotelBookingDetails) {
                                GetServiceCoutnerListByHotelResult result = new GetServiceCoutnerListByHotelResult();
                                result.RowID = (item.ServiceCounterRID > 0) ? item.ServiceCounterRID : 0;
                                result.wHotelAssigned = item.HotelName;
                                result.wQuantityApproved = item.QtyApproved;
                                result.wQuantityConfirmed = item.QtyConfirmed;
                                result.wStatus = item.wStatus;
                                result.wIsRejected = (item.IsRejected == 'N') ? "No" : "Yes";
                                result.wName = item.ServiceCounterName;
                                result.wCrtByCounterRid = item.wCrtByCounterRid.ToString();
                                result.wHotelCode = item.wCode;
                                result.wRemark = this.AssignRoomTaskSheetLst?.OrderByDescending(log => log.wCrtDt)
                                                             .Where(log => log.wCounterRid == result.RowID && log.wHotelName == result.wHotelAssigned)
                                                             .Select(log => $"{(string.IsNullOrWhiteSpace(log.wTaskTypeTitle) ? null : $"{Lang.global_txtType}：{log.wTaskTypeTitle}\r\n")}" +
                                                                            $"{(string.IsNullOrWhiteSpace(log.wSubTaskTypeTitle) ? null : $"{Lang.global_txtSubType}：{log.wSubTaskTypeTitle}\r\n")}" +
                                                                            $"{(string.IsNullOrWhiteSpace(log.wContent) ? null : $"{Lang.wContent}：{log.wContent}\r\n")}" +
                                                                            $"{(string.IsNullOrWhiteSpace(log.wRemark) ? null : $"{Lang.wRemark}：{log.wRemark}")}").FirstOrDefault();
                                Application.Current.Dispatcher.BeginInvoke((Action)(() => {
                                    if (ServiceCounterLst == null) {
                                        ServiceCounterLst = new ObservableCollection<BookingService.GetServiceCoutnerListByHotelResult>();
                                    }
                                    if (ServiceCounterLst.Where(x => x.RowID == result.RowID && x.wHotelCode == result.wHotelCode).ToList().Count == 0) {
                                        ServiceCounterLst.Add(result);
                                    }
                                }));
                            }
                        }
                        GetHotelRt _req = new GetHotelRt() {
                            pStatus = 'A',
                            pwLangCd = LoginInfo.wUsrSysLang,
                            bLangCd = LoginInfo.wUsrSysLang,
                            bPageSize = int.MaxValue
                        };
                        GetHotelRp _res = __repository.GetHotel(_req);
                        if (_res.msg == "OK") {
                            if (_u.wRecordCount > 0) {
                                GetHotel_BookingResult[] _list = _res.wLst;
                                lvData = new ObservableCollection<GetHotel_BookingResult>(_list);
                            }
                            GetHotelRequestPriorityHotelsRt _reqt = new GetHotelRequestPriorityHotelsRt() {
                                pHotelRequestRid = HotelRequestResultData.RowID,
                                pLangCd = LoginInfo.wUsrSysLang,
                            };
                            GetHotelRequestPriorityHotelsRp _resp = __repository.GetHotelRequestPriorityHotels(_reqt);
                            if (_resp.msg == "OK") {
                                if (_u.wLst != null && _u.wLst.Count() > 0) {
                                    __hotelRequestPriorityHotelsList = _resp.wLst.ToList();
                                }
                                if (__hotelRequestPriorityHotelsList == null)
                                    __hotelRequestPriorityHotelsList = new List<GetHotelRequestPriorityHotelsResult>();

                                HotelNameLst = new ObservableCollection<GetHotel_BookingResult>();
                                if (HotelNameInput != String.Empty) {
                                    List<string> stringLst = new List<string>();
                                    stringLst = HotelNameInput.Split(',').ToList();
                                    foreach (var item in stringLst) {
                                        if (!string.IsNullOrWhiteSpace(item))
                                            HotelName1.Add(item);
                                    }
                                    HotelName1 = HotelName1.Distinct().ToList();
                                }

                                HotelNameLst = new ObservableCollection<GetHotel_BookingResult>();
                                foreach (var hotel in lvData) {
                                    foreach (var hotel1 in HotelName1) {
                                        if (hotel.wCode == hotel1) {
                                            GetHotelRequestPriorityHotelsResult _hotelPriority = __hotelRequestPriorityHotelsList.Find(x => x.wHotelCode == hotel.wCode);
                                            if (_hotelPriority != null) {
                                                hotel.wPriority = _hotelPriority.wPriority;
                                            }
                                            HotelNameLst.Add((GetHotel_BookingResult)RollsMary.Share.Utils.CloneObject(hotel));
                                        }
                                    }
                                }
                                __hotelCodes = GetHotelName();
                                IsSelectAllHotelsAvailble = HotelNameLst.Where(x => x.wIsAllowedForDelete == true).Count() > 0;
                                var isRejected = (from x in ServiceCounterLst where x.wIsRejected == "Yes" select x.wIsRejected).FirstOrDefault();
                                if (!string.IsNullOrWhiteSpace(isRejected)) {
                                    Set_CommandEnable(CommandLst.SaveCommand, false);
                                }
                            }
                        }
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", Lang.txtHotelRemoved, ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private void LoadAssignedHotelBookingDetails() {
            try {
                GetAssignedHotelBookingDetailsRt _rt = new GetAssignedHotelBookingDetailsRt() {
                    pHotelRequestId = HotelRequestResultData.RowID,
                    bPageSize = int.MaxValue
                };
                GetAssignedHotelBookingDetailsRp _u = __repository.GetAssignedHotelBookingDetails(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetAssignedHotelBookingDetailsResult[] _lst = _u.wLst;
                        AssignedHotelBookingDetails = new ObservableCollection<GetAssignedHotelBookingDetailsResult>(_lst);

                        if (AssignedHotelBookingDetails.Count > 0) {
                            foreach (GetAssignedHotelBookingDetailsResult item in AssignedHotelBookingDetails) {
                                GetServiceCoutnerListByHotelResult result = new GetServiceCoutnerListByHotelResult();
                                result.RowID = (item.ServiceCounterRID > 0) ? item.ServiceCounterRID : 0;
                                result.wHotelAssigned = item.HotelName;
                                result.wQuantityApproved = item.QtyApproved;
                                result.wQuantityConfirmed = item.QtyConfirmed;
                                result.wStatus = item.wStatus;
                                result.wIsRejected = (item.IsRejected == 'N') ? "No" : "Yes";
                                result.wName = item.ServiceCounterName;
                                result.wCrtByCounterRid = item.wCrtByCounterRid.ToString();
                                result.wHotelCode = item.wCode;
                                result.wRemark = this.AssignRoomTaskSheetLst?.OrderByDescending(log => log.wCrtDt)
                                                             .Where(log => log.wCounterRid == result.RowID && log.wHotelName == result.wHotelAssigned)
                                                             .Select(log => $"{(string.IsNullOrWhiteSpace(log.wTaskTypeTitle) ? null : $"{Lang.global_txtType}：{log.wTaskTypeTitle}\r\n")}" +
                                                                            $"{(string.IsNullOrWhiteSpace(log.wSubTaskTypeTitle) ? null : $"{Lang.global_txtSubType}：{log.wSubTaskTypeTitle}\r\n")}" +
                                                                            $"{(string.IsNullOrWhiteSpace(log.wContent) ? null : $"{Lang.wContent}：{log.wContent}\r\n")}" +
                                                                            $"{(string.IsNullOrWhiteSpace(log.wRemark) ? null : $"{Lang.wRemark}：{log.wRemark}")}").FirstOrDefault();
                                if (ServiceCounterLst == null) {
                                    ServiceCounterLst = new ObservableCollection<BookingService.GetServiceCoutnerListByHotelResult>();
                                }
                                if (ServiceCounterLst.Where(x => x.RowID == result.RowID && x.wHotelCode == result.wHotelCode).ToList().Count == 0) {
                                    ServiceCounterLst.Add(result);
                                }
                            }
                        }
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", Lang.txtHotelRemoved, ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private void LoadCancelReasonDropDown() {
            string reasonTypeName = reasonTypeName = "UNQUALIFIED_REASON";
            if (!string.IsNullOrEmpty(Status)) {
                switch (Status.Trim().ToUpper()) {
                    case "UQ":
                        reasonTypeName = "UNQUALIFIED_REASON";
                        break;

                    case "CL":
                    case "RF":
                    case "R":
                        reasonTypeName = "CANCEL_REASON";
                        break;
                }
            }
            List<Option> _unQualifiedReasonLst = new List<Option>() { new Option { Title = string.Empty, Key = " " } };
            if (SysInfo.mCRMDBLookup?.Any() == true) {
                _unQualifiedReasonLst.AddRange(SysInfo.mCRMDBLookup.Where(obj => obj.wType == reasonTypeName).Select(result => new Option { Title = result.wCode + " - " + result.wTitle, Key = result.wCode }));
            }
            UnQualifiedReasonLst = _unQualifiedReasonLst;
        }

        private void LoadDefaultHotel() {
            HotelNameLst.Clear();
            if (__serviceCounterData == null) {
                try {
                    GetServiceCounterRt _rt = new GetServiceCounterRt() {
                        pDefaultHotelCode = "",
                        pRegion = "",
                        pName = "",
                        pStatus = ' ',
                        bPageNum = 1,
                        bPageSize = 999
                    };
                    GetServiceCounterRp _u = __repository.GetServiceCounter(_rt);
                    if (_u.msg == "OK" && _u.wRecordCount > 0) {
                        __serviceCounterData = new ObservableCollection<GetServiceCounter_BookingResult>(_u.wLst);
                    }
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
                }
            }
            string temp = __serviceCounterData.FirstOrDefault(x => x.RowID == LoginInfo.wServiceCounterRid)?.wDefaultHotelCode;
            if (!string.IsNullOrWhiteSpace(temp) && TabItems != null && TabItems[0] != null && TabItems[0].DataList != null) {
                //TabItems[0].DataList為該地區下全部酒店
                GetHotel_BookingResult defalutHotel = TabItems[0].DataList.FirstOrDefault(x => x.wCode.Equals(temp));
                if (defalutHotel != null) {
                    HotelNameLst.Add((GetHotel_BookingResult)RollsMary.Share.Utils.CloneObject(defalutHotel));
                    OkCommand(null);
                    IsDeleteHotelsAvailble = true;
                }
            }
        }

        private void LoadDistrictTabs(string pHotelName = "") {
            if (HotelNameLst != null && HotelNameLst.Count > 0) {
                string previousRegion = HotelNameLst.FirstOrDefault().wRegionCode;
                if (previousRegion != Region) {
                    if (MessageBox.Show(Lang.txtRegionChangeMessage
                        , Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                        if (HotelNameLstTemp != null && HotelNameLstTemp.Count > 0) { HotelNameLstTemp.Clear(); }
                        HotelNameLst.Clear();
                        if (ServiceCounterLst != null && ServiceCounterLst.Count > 0) { ServiceCounterLst.Clear(); }
                    }
                }
            }

            if (!String.IsNullOrWhiteSpace(Region)) {
                StartUpTab = 0;
                LoadHotelData();
                TabItems = new ObservableCollection<TabItem>();

                if (!string.IsNullOrWhiteSpace(pHotelName) && lvData.Count > 0) {
                    lvData = new ObservableCollection<GetHotel_BookingResult>(lvData.Where(dp => (dp.wCode + " - " + dp.wName).IndexOf(pHotelName, StringComparison.OrdinalIgnoreCase) >= 0));
                }

                tabControl = new TabControl();
                string _currentRegion = Region;
                string[] _districtCodes = lvData.Where(x => x.wRegionCode.Equals(_currentRegion)).Select(p => p.wDistrictCd).Distinct().ToArray<string>();
                //部分在mLookUp中有定義的地區才需要根據lang轉換
                string[] _districtTitles = new string[_districtCodes.Length];
                for (int i = 0; i < _districtCodes.Length; i++) {
                    Option tempDistrict = DistrictLst.Where(x => x.Key == _districtCodes[i]).FirstOrDefault();
                    if (tempDistrict != null) {
                        _districtTitles[i] = tempDistrict.Title;
                    } else {
                        _districtTitles[i] = _districtCodes[i];
                    }
                }
                var matchingRegion = (from x in lvData
                                      where x.wRegionCode == _currentRegion
                                      select x);
                if (IsSelectRoom) {
                    matchingRegion = (from x in lvData
                                      where x.wRegionCode == _currentRegion && x.wIsBase == '1'
                                      select x);
                }
                TabItems.Add(new TabItem { IsAllSelected = false, TabHeader = Lang.txtAll, DataList = new ObservableCollection<GetHotel_BookingResult>(matchingRegion) });
                for (int i = 0; i < _districtCodes.Length; i++) {
                    if (!string.IsNullOrEmpty(_districtCodes[i])) {
                        var matchingResult = (from x in matchingRegion
                                              where x.wDistrictCd == _districtCodes[i]
                                              select x);
                        if (IsSelectRoom) {
                            matchingResult = (from x in matchingRegion
                                              where x.wRegionCode == _currentRegion && x.wIsBase == '1'
                                              select x);
                        }
                        TabItems.Add(new TabItem { IsAllSelected = false, TabHeader = _districtTitles[i], DataList = new ObservableCollection<GetHotel_BookingResult>(matchingResult) });
                    }
                }
                tabControl.Items.Add(TabItems);
            } else {
                tabControl = new TabControl();
                TabItems = new ObservableCollection<TabItem>();
                tabControl.Items.Add(TabItems);
            }
        }

        private void LoadHotelBookingDetailsByTravelPkg(GetHotelBookingRequestDetailsByPkgIdResult objTravelPackage) {
            if (objTravelPackage != null) {
                if ((Char.ToUpper(objTravelPackage.wIsAgentHotel) == 'Y')) {
                    IsAgentHotel = true;
                } else {
                    IsAgentHotel = false;
                }

                HotelRequestResultData.RowID = objTravelPackage.RowID;
                Region = objTravelPackage.wRegionCode;
                if (!string.IsNullOrEmpty(objTravelPackage.wRegionCode) && RegionLst != null && RegionLst.Count > 0) {
                    SelectedRegion = RegionLst.Where(dl => dl.Key == objTravelPackage.wRegionCode).FirstOrDefault();
                }
                DayOfStay = objTravelPackage.wDayOfStay;
                StartDate = objTravelPackage.wStartDate;
                EndDate = objTravelPackage.wEndDate;
                BedType = objTravelPackage.wBedCode;
                Remark = objTravelPackage.wRemark;
                Status = objTravelPackage.wStatus;
                RoomAssigned = objTravelPackage.wRoomAssigned;
                NumberOfRoom = objTravelPackage.wNumberOfRoom;
                // UcCreateDateVM.wDate = objTravelPackage.wCrtDt;
                //UcCreateDateVM.wTime = objTravelPackage.wCrtDt;

                if (!string.IsNullOrEmpty(Region)) {
                    IsShowHotelPanel = true;
                }

                LoadAssignedHotel();
                LockUnLockFields(Status);
            }
        }

        private void LoadHotelData() {
            GetHotelRt _rt = new GetHotelRt() {
                pStatus = 'A',
                pwLangCd = LoginInfo.wUsrSysLang,
                bLangCd = LoginInfo.wUsrSysLang,
                bPageSize = int.MaxValue
            };
            GetHotelRp _u = __repository.GetHotel(_rt);
            if (_u.msg == "OK") {
                if (_u.wRecordCount > 0) {
                    GetHotel_BookingResult[] _lst = _u.wLst;
                    lvData = new ObservableCollection<GetHotel_BookingResult>(_lst);
                }
            }
        }

        private void LoadHotelsWithPriorities() {
            GetHotelRequestPriorityHotelsRt _rt = new GetHotelRequestPriorityHotelsRt() {
                pHotelRequestRid = HotelRequestResultData.RowID,
                pLangCd = LoginInfo.wUsrSysLang,
            };
            GetHotelRequestPriorityHotelsRp _u = __repository.GetHotelRequestPriorityHotels(_rt);
            if (_u.msg == "OK") {
                if (_u.wLst != null && _u.wLst.Count() > 0) {
                    __hotelRequestPriorityHotelsList = _u.wLst.ToList();
                }
            }
            if (__hotelRequestPriorityHotelsList == null)
                __hotelRequestPriorityHotelsList = new List<GetHotelRequestPriorityHotelsResult>();
        }

        private void LoadStatus() {
            StatusLst = Helper.Utils.GetLookupList("HOTEL_BOOKING_STATUS", false, false).ToList();
        }

        private void LockUnLockFields(string status) {
            //status null exception
            if (status == null) {
            } else if (status.ToLower().Equals("p")) { // In progress
            } else if (status.ToLower().Equals("c")) { // Completed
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
                IsEnableRequestDetails = false;
            } else if (status.ToLower().Equals("cl")) { // Cancelled
            } else if (status.ToLower().Equals("pc")) { // Partially Completed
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
                IsEnableRequestDetails = false;
            } else if (status.ToLower().Equals("pu")) { // Partially Completed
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
                IsEnableRequestDetails = false;
            } else if (status.ToLower().Equals("uq")) { // Unqualified
            }
        }

        private bool RemoveAllHotels() {
            if (HotelNameLst != null && HotelNameLst.Where(x => x.wIsSelected == true) != null && HotelNameLst.Where(x => x.wIsSelected == true).Count() <= 0) {
                MessageBox.Show(Lang.Msg_PleaseSelectHotel, Lang.statusPlsSelect, MessageBoxButton.OK);
                return true;
            }

            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                try {
                    bool _isDeleteAll = true;
                    foreach (GetHotel_BookingResult result in HotelNameLst) {
                        if (result.wIsAllowedForDelete.HasValue && result.wIsAllowedForDelete.Value && result.wIsSelected == true) {
                            //Check for room assigned, if assigned cannot delete.
                            var hotelRequestDtl = (from x in ServiceCounterLst
                                                   where x.wHotelCode == result.wCode
                                                   select x.wQuantityApproved);
                            foreach (var item in hotelRequestDtl.ToList()) {
                                if (item > 0) {
                                    ShowMessage(DialogType.Caution, string.Format("{0} - {1}", Lang.txtHotelRemoved, result.wEname + Lang.txtHotelRemoveMessage));
                                    _isDeleteAll = false;
                                    break;
                                }
                            }
                            if (!_isDeleteAll)
                                break;
                        }
                    }

                    if (_isDeleteAll) {
                        List<string> _hotelCodes = new List<string>();
                        foreach (GetHotel_BookingResult result in HotelNameLst) {
                            if (result.wIsAllowedForDelete.HasValue && result.wIsSelected == true) {
                                HotelNameLstTemp.RemoveAll(x => x.wCode == result.wCode);
                                _hotelCodes.Add(result.wCode);
                                //Remove the respective ServiceCounter of the hotel deleted
                                if (ServiceCounterLst != null && ServiceCounterLst.Count > 0) {
                                    var serviceCounter = (from x in ServiceCounterLst
                                                          where x.wHotelCode == result.wCode
                                                          select x);
                                    ObservableCollection<GetServiceCoutnerListByHotelResult> lst = new ObservableCollection<GetServiceCoutnerListByHotelResult>(serviceCounter);
                                    foreach (var item in lst) {
                                        ServiceCounterLst.Remove(item);
                                    }
                                }
                                if (HotelNameLst.Count == 0) {
                                    ServiceCounterLst.Clear();
                                }
                            }
                        }
                        if (_hotelCodes.Count > 0) {
                            HotelNameLst = new ObservableCollection<GetHotel_BookingResult>(HotelNameLst.Where(x => !_hotelCodes.Contains(x.wCode)));
                            IsSelectAllHotels = false;
                            IsDeleteHotelsAvailble = false;
                        }
                        if (HotelNameLst.Count > 0 && HotelNameLst.Where(y => y.wIsAllowedForDelete == true) != null) {
                            IsSelectAllHotelsAvailble = IsDeleteHotelsAvailble = (HotelNameLst.Where(y => y.wIsAllowedForDelete == true).Count() > 0);
                        }
                    }
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", Lang.txtHotelRemoved, ex.Message));
                } finally {
                    IsBusy = false;
                }
            }
            return true;
        }

        private void SelectedData(object pRecord) {
            GetHotel_BookingResult result = (GetHotel_BookingResult)pRecord;
            if (HotelNameLstTemp.Contains(result) == false) {
                HotelNameLstTemp.Add(result);
            } else {
                HotelNameLstTemp.RemoveAll(x => x.wCode == result.wCode);
            }
        }

        private bool SelectHotel(object pRecord) {
            __checkAllHotelSelect = true;
            GetHotel_BookingResult __hotelResult = pRecord as GetHotel_BookingResult;
            if (__hotelResult.wIsSelected.HasValue && __hotelResult.wIsSelected.Value) {
                if (HotelNameLst.Where(x => x.wIsAllowedForDelete == true).Count() == HotelNameLst.Where(x => x.wIsAllowedForDelete == true && x.wIsSelected.HasValue && x.wIsSelected.Value == true).Count())
                    IsSelectAllHotels = true;
            } else
                IsSelectAllHotels = false;
            __checkAllHotelSelect = false;
            return true;
        }
        #endregion PRIVATE FUNCTIONS
    }

    public static class EnumerableExtensions {

        public static IEnumerable<T> Append<T>(
            this IEnumerable<T> source, params T[] tail) {
            return source.Concat(tail);
        }
    }

    public sealed class TabItem {
        private bool _isAllSelected;
        public bool IsAllSelected {
            get { return this._isAllSelected; }
            set {
                _isAllSelected = value;
                SelectAllCommand(TabHeader);
                if (!_isAllSelected && DataList != null && DataList.Count > 0) {
                    DataList.ToList().ForEach(x => x.wIsSelected = false);
                }
            }
        }

        public string Content { get; set; }

        public ObservableCollection<GetHotel_BookingResult> DataList { get; set; }

        public string TabHeader { get; set; }

        private void SelectAllCommand(object pRecord) {
            if (pRecord != null) {
                if (IsAllSelected)
                    HotelBookingRequestDtlViewModel.HotelNameLstTemp = DataList.Select(item => { item.wIsSelected = true; return item; }).ToList();
                else
                    HotelBookingRequestDtlViewModel.HotelNameLstTemp = new List<GetHotel_BookingResult>();
            }
        }

        public override string ToString() {
            return TabHeader.ToString();//if miss it, the typeName will return.
        }
    }
}