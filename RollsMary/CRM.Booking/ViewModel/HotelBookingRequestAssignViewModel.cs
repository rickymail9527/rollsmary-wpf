using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Booking.View;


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
    class HotelBookingRequestAssignViewModel : BookingBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcStrCounterAndAccountVM != null) {
                _UcStrCounterAndAccountVM.PropertyChanged -= _UcStrCounterAndAccountVM_PropertyChanged;
                _UcStrCounterAndAccountVM.Cleanup();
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

            if (__ucUpdatedbyVM != null)
                __ucUpdatedbyVM.PropertyChanged -= __ucUpdatedbyVM_PropertyChanged;

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<HotelBookingRequestAssignViewModel>(TypeKey);
            /**************************************************************/
        }
        #region private properties
        private IBookingRepository __repository;
        private GetHotelBookingRequestResult __HotelRequestResultData;
        private GetRoomBookingDetailsResult __RoomBookingDetailsResult;
        private bool __isAgentHotel;
        private bool _isVisibleCnt;

        private string __wCreatedBy;
        private string __region;
        private String __remark;
        private String __status;
        private String __bedType;
        private string __requestNumber;

        private int __dayOfStay;
        private long __hotelRequestId;
        private int __numberOfRoom;

        private DateTime __startDate;
        private DateTime __endDate;

        private ObservableCollection<GetHotel_BookingResult> __hotelNameLst;
        private ObservableCollection<GetHotelRequestDtlResult> __lvData;

        private ObservableCollection<GetHotelRequestDtlResult> __hotelRequestData;

        private ObservableCollection<GetAssignedRoomBookingDetailsResult> __assignedRoomBookingDetails;

        private Timer __timer;

        private bool __isEnabled;
        private bool __isLocked;
        private List<Option> __regionLst;
        private List<Option> __bedTypeLst;

        private UcAgentViewModel __UcAgentVM;
        private UcDebitDateViewModel _UCDebitDateVM;
        private UcDateViewModel _UcDateVM;
        private UcStrCounterAndAccountViewModel _UcStrCounterAndAccountVM;

        private long __serviceCounterId;
        #endregion private properties.

        #region Constructor
        public HotelBookingRequestAssignViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region public properties

        public string wCreatedBy {
            get { return this.__wCreatedBy; }
            set {
                Set(() => wCreatedBy, ref __wCreatedBy, value);
                RaisePropertyChanged("wCreatedBy");
            }
        }

        public string RequestNumber {
            get { return this.__requestNumber; }
            set {
                Set(() => RequestNumber, ref __requestNumber, value);
                RaisePropertyChanged("RequestNumber");
            }
        }

        public int NumberOfRoom {
            get { return this.__numberOfRoom; }
            set {
                if (value < 0) {
                    value = 0;
                }
                Set(() => NumberOfRoom, ref __numberOfRoom, value);
                RaisePropertyChanged("NumberOfRoom");
            }
        }

        public long ServiceCounterId {
            get { return this.__serviceCounterId; }
            set {
                Set(() => ServiceCounterId, ref __serviceCounterId, value);
            }
        }

        public string BedType {
            get { return this.__bedType; }
            set {
                Set(() => BedType, ref __bedType, value);
            }
        }

        public string Remark {
            get { return this.__remark; }
            set {
                Set(() => Remark, ref __remark, value);
            }
        }

        public string Status {
            get { return this.__status; }
            set {
                Set(() => Status, ref __status, value);
            }
        }

        public string Region {
            get { return this.__region; }
            set {
                Set(() => Region, ref __region, value);
                //LoadDistrict();
            }
        }

        public int DayOfStay {
            get { return this.__dayOfStay; }
            set {
                Set(() => DayOfStay, ref __dayOfStay, value);
            }
        }
        public DateTime StartDate {
            get { return this.__startDate; }
            set {
                Set(() => StartDate, ref __startDate, value);
                if (StartDate <= EndDate && StartDate != null && EndDate != null) {
                    DayOfStay = (int)(EndDate - StartDate).TotalDays;
                } else {
                    DayOfStay = 0;
                }
                if (EndDate < StartDate) {
                    EndDate = StartDate;
                }
            }
        }

        public DateTime EndDate {
            get { return this.__endDate; }
            set {
                Set(() => EndDate, ref __endDate, value);
                if (StartDate <= EndDate && StartDate != null && EndDate != null) {
                    DayOfStay = (int)(EndDate - StartDate).TotalDays;
                } else {
                    DayOfStay = 0;
                }
            }
        }


        public bool IsEnabled {
            get {
                return __isEnabled;
            }
            set {
                Set(() => IsEnabled, ref __isEnabled, value);
            }
        }

        public bool IsLocked {
            get {
                return __isLocked;
            }
            set {
                Set(() => IsLocked, ref __isLocked, value);
            }
        }

        private bool __isLinkVisible;
        public bool IsLinkVisible {
            get { return this.__isLinkVisible; }
            set {
                Set(() => IsLinkVisible, ref __isLinkVisible, value);
                RaisePropertyChanged("IsLinkVisible");
            }
        }

        public long HotelRequestId {
            get { return this.__hotelRequestId; }
            set {
                Set(() => HotelRequestId, ref __hotelRequestId, value);
            }
        }

        public bool IsAgentHotel {
            get {
                return __isAgentHotel;
            }
            set {
                Set(() => IsAgentHotel, ref __isAgentHotel, value);
                RaisePropertyChanged("IsAgentHotel");
            }
        }
        public List<Option> RegionLst {
            get { return this.__regionLst; }
            set {
                Set(() => RegionLst, ref __regionLst, value);
                RaisePropertyChanged("RegionLst");
            }
        }

        public Timer Timer {
            get { return this.__timer; }
            set {
                Set(() => Timer, ref __timer, value);
                RaisePropertyChanged("Timer");
            }
        }

        public List<Option> BedTypeLst {
            get { return this.__bedTypeLst; }
            set {
                Set(() => BedTypeLst, ref __bedTypeLst, value);
                RaisePropertyChanged("BedTypeLst");
            }
        }
        private string __hotelBookingNo;
        public string HotelBookingNo {
            get { return this.__hotelBookingNo; }
            set {
                Set(() => HotelBookingNo, ref __hotelBookingNo, value);
            }
        }

        public ObservableCollection<GetHotelRequestDtlResult> HotelRequestDtlData {
            get { return __hotelRequestData; }
            set { Set(() => HotelRequestDtlData, ref __hotelRequestData, value); }
        }

        private ObservableCollection<GetHotelBookingsByRequestRidResult> __getHotelBookingsByRequestRidResult;
        public ObservableCollection<GetHotelBookingsByRequestRidResult> GetHotelBookingsByRequestRidResult {
            get { return __getHotelBookingsByRequestRidResult; }
            set { Set(() => GetHotelBookingsByRequestRidResult, ref __getHotelBookingsByRequestRidResult, value); }
        }

        public ObservableCollection<GetAssignedRoomBookingDetailsResult> AssignedRoomBookingDetails {
            get { return __assignedRoomBookingDetails; }
            set { Set(() => AssignedRoomBookingDetails, ref __assignedRoomBookingDetails, value); }
        }

        public ObservableCollection<GetHotelRequestDtlResult> lvData {
            get { return __lvData; }
            set { Set(() => lvData, ref __lvData, value); }
        }

        public ObservableCollection<GetHotel_BookingResult> HotelNameLst {
            get { return __hotelNameLst; }
            set { Set(() => HotelNameLst, ref __hotelNameLst, value); }
        }

        public GetHotelBookingRequestResult HotelRequestResultData {
            get { return __HotelRequestResultData; }
            set {
                Set(() => HotelRequestResultData, ref __HotelRequestResultData, value);
                RaisePropertyChanged("HotelRequestResultData");
            }
        }

        public GetRoomBookingDetailsResult RoomBookingDetailsResult {
            get { return __RoomBookingDetailsResult; }
            set {
                Set(() => RoomBookingDetailsResult, ref __RoomBookingDetailsResult, value);
                RaisePropertyChanged("RoomBookingDetailsResult");
            }
        }

        private bool __isEnableAcceptAgentHotel = true;
        public bool IsEnableAcceptAgentHotel {
            get { return this.__isEnableAcceptAgentHotel; }
            set {
                Set(() => IsEnableAcceptAgentHotel, ref __isEnableAcceptAgentHotel, value);
                RaisePropertyChanged("IsEnableAcceptAgentHotel");
            }
        }

        private bool __isEnableCRMQuantity = true;
        public bool IsEnableCRMQuantity {
            get { return this.__isEnableCRMQuantity; }
            set {
                Set(() => IsEnableCRMQuantity, ref __isEnableCRMQuantity, value);
                RaisePropertyChanged("IsEnableCRMQuantity");
            }
        }

        private bool __isEnableCheckInDate = true;
        public bool IsEnableCheckInDate {
            get { return this.__isEnableCheckInDate; }
            set {
                Set(() => IsEnableCheckInDate, ref __isEnableCheckInDate, value);
                RaisePropertyChanged("IsEnableCheckInDate");
            }
        }

        private bool __isEnableBedType = true;
        public bool IsEnableBedType {
            get { return this.__isEnableBedType; }
            set {
                Set(() => IsEnableBedType, ref __isEnableBedType, value);
                RaisePropertyChanged("IsEnableBedType");
            }
        }

        private bool __isEnableCheckOutDate = true;
        public bool IsEnableCheckOutDate {
            get { return this.__isEnableCheckOutDate; }
            set {
                Set(() => IsEnableCheckOutDate, ref __isEnableCheckOutDate, value);
                RaisePropertyChanged("IsEnableCheckOutDate");
            }
        }

        private bool __isEnableDayOfStay = true;
        public bool IsEnableDayOfStay {
            get { return this.__isEnableDayOfStay; }
            set {
                Set(() => IsEnableDayOfStay, ref __isEnableDayOfStay, value);
                RaisePropertyChanged("IsEnableDayOfStay");
            }
        }

        private bool __isEnableAuOtherRemark = true;
        public bool IsEnableAuOtherRemark {
            get { return this.__isEnableAuOtherRemark; }
            set {
                Set(() => IsEnableAuOtherRemark, ref __isEnableAuOtherRemark, value);
                RaisePropertyChanged("IsEnableAuOtherRemark");
            }
        }

        private bool __isEnableHotelBookingNo = true;
        public bool IsEnableHotelBookingNo {
            get { return this.__isEnableHotelBookingNo; }
            set {
                Set(() => IsEnableHotelBookingNo, ref __isEnableHotelBookingNo, value);
                RaisePropertyChanged("IsEnableHotelBookingNo");
            }
        }

        private bool __isEnableAssignedRoomBookingDetails = true;
        public bool IsEnableAssignedRoomBookingDetails {
            get { return this.__isEnableAssignedRoomBookingDetails; }
            set {
                Set(() => IsEnableAssignedRoomBookingDetails, ref __isEnableAssignedRoomBookingDetails, value);
                RaisePropertyChanged("IsEnableAssignedRoomBookingDetails");
            }
        }

        private bool __isEnableQuantityAssigned = true;
        public bool IsEnableQuantityAssigned {
            get { return this.__isEnableQuantityAssigned; }
            set {
                Set(() => IsEnableQuantityAssigned, ref __isEnableQuantityAssigned, value);
                RaisePropertyChanged("IsEnableQuantityAssigned");
            }
        }

        #region User control Public properties
        public UcAgentViewModel UcAgentVM {
            get {
                if (__UcAgentVM == null) {
                    __UcAgentVM = new UcAgentViewModel(this.FunctionCd);
                    __UcAgentVM.PropertyChanged += __UcAgentVM_PropertyChanged;
                    __UcAgentVM.wAgentCodeText = Lang.wAgentCodeIn;
                    __UcAgentVM.IsShowAgentRemark = false;
                    //__UcAgentVM.PropertyChanged += UcAgentVM_PropertyChanged;
                }
                return __UcAgentVM;
            }
        }

        private void __UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcAgentViewModel" + "_" + e.PropertyName);
        }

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

        private void _UCDebitDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDebitDateViewModel" + "_" + e.PropertyName);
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

        private void __ucUpdatedbyVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcUpdatedbyViewModel" + "_" + e.PropertyName);
        }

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

        private void _UcDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDateViewModel" + "_" + e.PropertyName);
        }

        public UcStrCounterAndAccountViewModel UcStrCounterAndAccountVM {
            get {
                //Load when using control
                if (_UcStrCounterAndAccountVM == null) {
                    _UcStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Visible, false, false);
                    _UcStrCounterAndAccountVM.PropertyChanged += _UcStrCounterAndAccountVM_PropertyChanged;
                }
                return _UcStrCounterAndAccountVM;
            }
            set {
                Set(() => UcStrCounterAndAccountVM, ref _UcStrCounterAndAccountVM, value);
                RaisePropertyChanged("UcStrCounterAndAccountVM");
            }
        }

        private void _UcStrCounterAndAccountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcStrCounterAndAccountViewModel" + "_" + e.PropertyName);
        }

        private string __hotelBookingLink;
        public string HotelBookingLink {
            get { return this.__hotelBookingLink; }
            set {
                Set(() => HotelBookingLink, ref __hotelBookingLink, value);
                RaisePropertyChanged("HotelBookingLink");
            }
        }


        #endregion
        #endregion

        #region Private function
        private void LoadDropDown() {

            RegionLst = Helper.Utils.GetLookupList("REGION").ToList();
            BedTypeLst = Helper.Utils.GetLookupList("BED_TYPE").ToList();
        }

        private void LoadAssignedRoomBookingDetails() {
            GetAssignedRoomBookingDetailsRt _rt = new GetAssignedRoomBookingDetailsRt() {
                pHotelRequestId = HotelRequestId,
                bPageSize = int.MaxValue
            };
            GetAssignedRoomBookingDetailsRp _u = __repository.GetAssignedRoomBookingDetails(_rt);
            if (_u.msg == "OK") {
                if (_u.wRecordCount > 0) {
                    GetAssignedRoomBookingDetailsResult[] _lst = _u.wLst;
                    AssignedRoomBookingDetails = new ObservableCollection<GetAssignedRoomBookingDetailsResult>(_lst);
                    if (AssignedRoomBookingDetails.Count > 0) {
                        foreach (GetAssignedRoomBookingDetailsResult item in AssignedRoomBookingDetails) {
                            if (!string.IsNullOrWhiteSpace(item.RoomBookingRefNo) && item.RoomBookingRID > 0) {
                                item.RoomBookingRefNo = (item.RoomBookingRefNo + '-' + item.RoomSeqNo);
                            } else {
                                item.RoomBookingRefNo = string.Empty;
                            }
                        }
                    }
                    CollectionView view = (CollectionView)CollectionViewSource.GetDefaultView(AssignedRoomBookingDetails);
                    PropertyGroupDescription groupDescription = new PropertyGroupDescription("ServiceCounterName");
                    view.GroupDescriptions.Add(groupDescription);
                }
            }
        }

        public void LoadHotelDataByCode(string wCodes) {
            GetHotelRequestDtlRt _rt = new GetHotelRequestDtlRt() {
                pwCodes = wCodes,
                bLangCd = LoginInfo.wUsrSysLang,
                bPageSize = int.MaxValue,
                pwHotelRequestID = HotelRequestId
            };
            GetHotelRequestDtlRp _u = __repository.GetHotelRequestDtl(_rt);
            if (_u.msg == "OK") {
                if (_u.wRecordCount > 0) {
                    GetHotelRequestDtlResult[] _lst = _u.wLst;
                    HotelRequestDtlData = new ObservableCollection<GetHotelRequestDtlResult>(_lst);
                }
            }
        }

        #endregion

        #region popup closed events
        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {

            long _hotelBookingNo = (long)((ParamIn.bData as GetHotelBookingRequestResult).wBookingRowID == null ? 0 : (ParamIn.bData as GetHotelBookingRequestResult).wBookingRowID);
            if ((_hotelBookingNo > 0) && (!string.IsNullOrWhiteSpace((ParamIn.bData as GetHotelBookingRequestResult).wRefNo))) {
                IsLinkVisible = true;
                GetHotelBookingsByRequestRid();
            }
            LoadAssignedRoomBookingDetails();
        }
        #endregion

        #region ResetCommand
        public override void Run_ResetCommand() {

            base.Run_ResetCommand();
        }
        #endregion

        #region  SaveHotelRequestDtl

        private ICommand __openHotelBooking;

        public ICommand OpenHotelBooking {
            get {
                if (__openHotelBooking == null) {
                    __openHotelBooking = new RelayCommand<object>((param) => OpenHotelBookingPage(param));
                }
                return __openHotelBooking;
            }
        }

        private ICommand __openRoomBooking;
        public ICommand OpenRoomBooking {
            get {
                if (__openRoomBooking == null) {
                    __openRoomBooking = new RelayCommand<object>((param) => OpenRoomBookingPage(param));
                }
                return __openRoomBooking;
            }
        }

        private void OpenHotelBookingPage(object pRecord) {
            GetHotelBookingsByRequestRidResult _result = pRecord as GetHotelBookingsByRequestRidResult;
            (ParamIn.bData as GetHotelBookingRequestResult).wBookingRowID = _result.BookingHotelRid;
            ModelBase _param = new ModelBase() { bRowID = _result.BookingHotelRid, bData = ParamIn.bData, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.HOTELREQUESTASSIGN };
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
            LoadAssignedRoomBookingDetails();
        }

        private void OpenRoomBookingPage(object pRecord) {
            GetAssignedRoomBookingDetailsResult _result = pRecord as GetAssignedRoomBookingDetailsResult;
            if (_result != null && _result.RoomBookingRID > 0) {
                LoadRoomBookingData(_result.RoomBookingRID);

            }
        }

        private async void LoadRoomBookingData(long pRoomBookingRID) {
            IsBusy = true;
            try {
                GetRoomBookingDetailsRt _rt = new GetRoomBookingDetailsRt() {
                    bPageNum = 1,
                    bPageSize = int.MaxValue,
                    bLangCd = LoginInfo.wUsrSysLang,
                    pRoomBookingRID = pRoomBookingRID
                };
                GetRoomBookingDetailsRp _u = await __repository.GetRoomBookingDetailsAsync(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetRoomBookingDetailsResult[] _lst = _u.wLst;
                        RoomBookingDetailsResult = new ObservableCollection<GetRoomBookingDetailsResult>(_lst)[0];
                        if ((RoomBookingDetailsResult != null)) {
                            ModelBase _param = new ModelBase() { bRowID = HotelRequestId, bData = RoomBookingDetailsResult, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.HOTELREQUESTASSIGN };
                            CreatePopup(typeof(RoomBookingDtlView), "", _param, true, ActionType.UPDATE);
                        }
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

        private void SaveHotelRequestDtlPage() {
            if (lvData.Count > 0) {
                List<SetHotelRequestDtlResult> list = new List<SetHotelRequestDtlResult>();
                foreach (var item in lvData) {
                    if (item.IsVisible == true) {
                        list.Add(
                            new SetHotelRequestDtlResult {
                                RowID = item.RowID,
                                wTotalProvideRoomQty = item.AssignedQty < 0 ? 0 : item.AssignedQty
                            });
                    }
                }
                int _totalAssignedQty = 0;
                if (list != null && list.Count > 0) {
                    _totalAssignedQty = list.Sum(l => l.wTotalProvideRoomQty);
                }
                foreach (var item in list) {
                    item.wCounterRid = LoginInfo.wServiceCounterRid;
                    item.wTotalAssignedQuantity = _totalAssignedQty;
                }
                SetHotelRequestDtlRt _rt = new SetHotelRequestDtlRt();
                _rt.pLst = list.ToArray();
                _rt.bActionType = 'U';
                SetHotelRequestDtlRp _rp = __repository.SetHotelRequestDtl(_rt, ActionType.UPDATE);
                if (_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                    LoadAssignedRoomBookingDetails();
                }
                GetHotelBookingsByRequestRid();
                GetHotelBookingsByRequestRidResult _getHotelBookingsByRequestRidResult = new GetHotelBookingsByRequestRidResult();
                if (GetHotelBookingsByRequestRidResult != null && GetHotelBookingsByRequestRidResult.Count > 0) {
                    _getHotelBookingsByRequestRidResult = GetHotelBookingsByRequestRidResult.FirstOrDefault(g => g.wCounterRid == LoginInfo.wServiceCounterRid);
                }
                if (((_getHotelBookingsByRequestRidResult == null) || (GetHotelBookingsByRequestRidResult.Count == 0)) && (list.Count > 0)) {
                    (ParamIn.bData as GetHotelBookingRequestResult).wNumberOfRoom = _totalAssignedQty;
                    (ParamIn.bData as GetHotelBookingRequestResult).RowID = HotelRequestId;
                    (ParamIn.bData as GetHotelBookingRequestResult).wStartDate = StartDate;
                    (ParamIn.bData as GetHotelBookingRequestResult).wEndDate = EndDate;
                    (ParamIn.bData as GetHotelBookingRequestResult).wDayOfStay = DayOfStay;
                    (ParamIn.bData as GetHotelBookingRequestResult).wAssBookerTel = UcStrCounterAndAccountVM.wAssistantBookerPhn;
                    (ParamIn.bData as GetHotelBookingRequestResult).wAsstBooker = UcStrCounterAndAccountVM.wAssistantBooker;
                    (ParamIn.bData as GetHotelBookingRequestResult).wDeptFollwedCd = UcStrCounterAndAccountVM.wDeptFollwedCd;
                    (ParamIn.bData as GetHotelBookingRequestResult).wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid;
                    (ParamIn.bData as GetHotelBookingRequestResult).wAsstBookerEmail = UcStrCounterAndAccountVM.wAsstBookerEmail;
                    (ParamIn.bData as GetHotelBookingRequestResult).wReqDepartment = UcStrCounterAndAccountVM.wDepartmentRequested;
                    (ParamIn.bData as GetHotelBookingRequestResult).wStaffTelephone = UcStrCounterAndAccountVM.wStaffTelephone;
                    (ParamIn.bData as GetHotelBookingRequestResult).wReqUserRid = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wStaffRequested) ? -1 : Convert.ToInt64(UcStrCounterAndAccountVM.wStaffRequested);
                    (ParamIn.bData as GetHotelBookingRequestResult).wAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested;
                    (ParamIn.bData as GetHotelBookingRequestResult).wDebitAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount;
                    (ParamIn.bData as GetHotelBookingRequestResult).wOwnerAuthTelephone = UcStrCounterAndAccountVM.wOwnerAuthTelephone;
                    (ParamIn.bData as GetHotelBookingRequestResult).wIsAgentHotel = IsAgentHotel ? 'Y' : 'N';
                    (ParamIn.bData as GetHotelBookingRequestResult).wApprovalAgentCodeIn = UcStrCounterAndAccountVM.wOwnerCode;
                    //选择可分配房间不为0的酒店
                    (ParamIn.bData as GetHotelBookingRequestResult).wHotelCodeSCV = string.Join(",", lvData.Where(item => item.AssignedQty > 0).Select(item => item.wHotelCode));

                    ModelBase _param = new ModelBase() { bRowID = HotelRequestId, bData = ParamIn.bData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.HOTELBOOKINGDTL };
                    CreatePopup(typeof(HotelBookingDtlView), "", _param, true, ActionType.INSERT, true, false);
                    LoadAssignedRoomBookingDetails();
                }
            } else {
                ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
            }
        }

        private void GetSumOfQuantity(ref int pAssignedQty, ref int pApprovedQty) {
            pAssignedQty = 0;
            pApprovedQty = 0;
            List<GetAssignedRoomBookingDetailsResult> lst = new List<GetAssignedRoomBookingDetailsResult>();
            if (lvData != null && lvData.Count > 0) {
                pAssignedQty = lvData.Where(l => l.IsVisible == true).Sum(l => l.AssignedQty);
            }
            if (AssignedRoomBookingDetails != null && AssignedRoomBookingDetails.Count > 0) {
                if (lvData != null && lvData.Count > 0) {
                    pApprovedQty = AssignedRoomBookingDetails.Where(a => !lvData.Any(l => l.RowID == a.RowID && l.IsVisible == true)).ToList().
                       GroupBy(x => x.RowID).Select(y => y.First()).Sum(q => q.QtyApproved);
                } else {
                    pApprovedQty = AssignedRoomBookingDetails.Sum(a => a.QtyApproved);
                }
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
        #endregion

        #region Lock unlock actions
        public string __lockMessage;
        public string LockMessage {
            get { return this.__lockMessage; }
            set {
                Set(() => LockMessage, ref __lockMessage, value);
            }
        }

        public override void Run_Ext1Command() {
            LockHotelRequestRecord();
            if (!string.IsNullOrEmpty(LockUnLock))
                base.Run_Ext1Command();
        }
        #endregion

        #region public function

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.HOTELREQUESTASSIGN;
            ModuleTitle = "HOTELREQUESTASSIGN";
            TitleName = Lang.typeHOTELREQUESTASSIGN_Core;
            if (!string.IsNullOrEmpty(LockUnLock)) {
                if (IsLocked)
                    LockUnLock = Share.Global.Constants.ConstantString.HOTELREQUESTUNLOCK;
                UpdateActionBarHandlerForHotelRequest();
            }
            base.Set_ViewModel();
        }

        public override void Preload() {
            //Update code to get the Service Counter from LoginInfo object
            ServiceCounterId = LoginInfo.wServiceCounterRid; //LoginInfo.wServiceCounterRid;
            HotelRequestId = ParamIn.bRowID;
            IsEnabled = !CheckIsLockEnabled();
            if (!IsEnabled) {
                ShowMessage(DialogType.Warning, Lang.wHotelRequestLockedWarning);
                Set_CommandEnable(CommandLst.SaveCommand, false);
            } else {
                //Set_CommandEnable(CommandLst.SaveCommand, true);
            }

            //UcStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Visible, true, false);
            UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
            UcStrCounterAndAccountVM.IsUpdate = true;
            UcStrCounterAndAccountVM.LoadData(true);
            UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

            UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Collapsed;
            UcStrCounterAndAccountVM.IsVisibleDebitSerCounter = false;
            UcStrCounterAndAccountVM.IsUpdate = false;
            UcStrCounterAndAccountVM.IsEnable = true;

            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            HotelRequestResultData = new GetHotelBookingRequestResult();
            wCreatedBy = LoginInfo.wUserId;
            Status = "Incomplete";
            StartDate = DateTime.Now.Date;
            EndDate = DateTime.Now.Date;
            DayOfStay = (int)(EndDate - StartDate).TotalDays;
            NumberOfRoom = 0;
            LoadDropDown();
            LoadAssignedRoomBookingDetails();
            LockMessage = Lang.wLocked;
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                UcStrCounterAndAccountVM.IsEnable = true;
                HotelRequestId = (ParamIn.bData as GetHotelBookingRequestResult).RowID;
                HotelBookingNo = (ParamIn.bData as GetHotelBookingRequestResult).wRefNo;
                Region = (ParamIn.bData as GetHotelBookingRequestResult).wRegionCode;
                RequestNumber = (ParamIn.bData as GetHotelBookingRequestResult).wRequestNo;
                DayOfStay = (ParamIn.bData as GetHotelBookingRequestResult).wDayOfStay;
                StartDate = (ParamIn.bData as GetHotelBookingRequestResult).wStartDate;
                EndDate = (ParamIn.bData as GetHotelBookingRequestResult).wEndDate;
                BedType = (ParamIn.bData as GetHotelBookingRequestResult).wBedType;
                Remark = (ParamIn.bData as GetHotelBookingRequestResult).wRemark;
                Status = (ParamIn.bData as GetHotelBookingRequestResult).wStatus;
                NumberOfRoom = (ParamIn.bData as GetHotelBookingRequestResult).wNumberOfRoom;

                UcUpdatedbyVM.wUpdByCName = (ParamIn.bData as GetHotelBookingRequestResult).wUpdByCName;
                UcUpdatedbyVM.wUpdDt = (ParamIn.bData as GetHotelBookingRequestResult).wUpdDt;
                UcUpdatedbyVM.wCreateDate = (ParamIn.bData as GetHotelBookingRequestResult).wCrtDt;
                UcUpdatedbyVM.wCreatedByCName = (ParamIn.bData as GetHotelBookingRequestResult).wCreatedByCName;

                UcUpdatedbyVM.IsShow = true;

                GetHotelBookingRequestResult _result = ParamIn.bData as GetHotelBookingRequestResult;
                UcStrCounterAndAccountVM.SetServiceCounterAndAccount(_result.wDebitCounterRid.GetValueOrDefault(), _result.wReqCounterRid,
                         _result.wAgentCodeIn, _result.wDebitAgentCodeIn, _result.wAsstBooker, _result.wAssBookerTel,
                         _result.wReqCustomerRid.GetValueOrDefault(), _result.wReqDepartment, _result.wReqUserRid.GetValueOrDefault(),
                         _result.wDebitCustomerRid.GetValueOrDefault(), _result.wApprovalAgentCodeIn,
                         _result.wAsstBookerEmail, _result.wDeptFollwedCd, _result.wStaffFollwedRid, _result.wStaffTelephone, _result.wOwnerAuthTelephone);
                //强制刷新界面，否则后面的代订人电话显示不出来
                System.Windows.Forms.Application.DoEvents();
                UcStrCounterAndAccountVM.wStaffTelephone = _result.wStaffTelephone;
                UcStrCounterAndAccountVM.wAssistantBookerPhn = _result.wAssBookerTel;
                GetHotelBookingsByRequestRid();

                if ((Char.ToUpper((ParamIn.bData as GetHotelBookingRequestResult).wIsAgentHotel) == 'Y')) {
                    IsAgentHotel = true;
                } else {
                    IsAgentHotel = false;
                }
                string HotelName = string.Empty;
                List<string> HotelName1 = new List<string>();
                string HotelNameInput = (ParamIn.bData as GetHotelBookingRequestResult).wHotelCodeSCV;

                if (!string.IsNullOrWhiteSpace(HotelNameInput)) {
                    LoadHotelDataByCode(HotelNameInput);
                    lvData = new ObservableCollection<GetHotelRequestDtlResult>();
                    if ((HotelRequestDtlData != null) && (HotelRequestDtlData.Count > 0)) {
                        lvData = new ObservableCollection<GetHotelRequestDtlResult>(HotelRequestDtlData.Where(hrd => hrd.wCounterRid == ServiceCounterId).ToList());
                        foreach (var item in HotelRequestDtlData) {
                            if (!(lvData.Any(l => l.wHotelCode == item.wHotelCode))) {
                                item.IsVisible = false;
                                item.AssignedQty = 0;
                                lvData.Add(item);
                            }
                        }
                    }
                }
                IsLocked = CheckIsLockEnabled();
                LockUnLock = Share.Global.Constants.ConstantString.HOTELREQUESTLOCK;
                TypeOfBooking = BookingType.HOTELREQUEST;
                Set_ViewModel();
                LockUnLockFields(Status);
                UcStrCounterAndAccountVM.wStaffTelephone = _result.wStaffTelephone;
                KeepOldValues();
            }

            if (ParamIn != null) {
                this.PageActionType = ParamIn.bActionType;

                if (UcStrCounterAndAccountVM != null)
                    UcStrCounterAndAccountVM.PageActionType = this.PageActionType;
            }

            base.Preload();
        }

        private void GetHotelBookingsByRequestRid() {
            if (HotelRequestId > 0) {
                GetHotelBookingsByRequestRidRp _rp = __repository.GetHotelBookingsByRequestRid(new GetHotelBookingsByRequestRidRt() { pRequestRid = HotelRequestId });
                if (_rp != null && (_rp.msg.Equals("OK") || _rp.wRecordCount > 0)) {
                    IsLinkVisible = true;
                    GetHotelBookingsByRequestRidResult[] _lst = _rp.wLst;
                    GetHotelBookingsByRequestRidResult = new ObservableCollection<GetHotelBookingsByRequestRidResult>(_lst);
                }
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

        #endregion

        #region Save Command
        public override async void Run_SaveCommand() {
            try {
                IsBusy = true;
                List<SetHotelRequestResult> list = new List<SetHotelRequestResult>();
                list.Add(GetSetHotelRequestData());

                SetHotelRequestRt rt = new SetHotelRequestRt();
                rt.pLst = list.ToArray();
                rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                SetHotelRequestRp _rp = await Task.Factory.StartNew(() => __repository.SetHotelRequest(rt, ParamIn.bActionType));
                if (_rp.msg == "OK") {
                    SaveHotelRequestDtlPage();
                }
                KeepOldValues();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Set Hotel Request ", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
        #endregion

        #region before_Save
        public override bool Before_SaveCommand() {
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
            } else if (lvData.Where(l => l.IsVisible == true).ToList().Count > 0 && _assignedQty <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wHotelRequestAssign, " " + Lang.txtQuantityAssigned)));
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_CloseCommand() {
            if (!CheckIsLockEnabled()) {
                LockUnLock = string.Empty;
                UpdateLock(false);
            }
            base.Run_CloseCommand();
        }
        #endregion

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

        private bool CheckIsLockEnabled() {
            GetLockServiceCounterForHotelRequestRt _rt = new GetLockServiceCounterForHotelRequestRt() {
                wHotelRequestRid = HotelRequestId,
                bLangCd = LoginInfo.wUsrSysLang,
                bPageSize = int.MaxValue
            };
            GetLockServiceCounterForHotelRequestRp _u = __repository.GetLockServiceCounterForHotelRequest(_rt);
            if (_u.msg == "OK") {
                if (_u.wRecordCount > 0) {
                    return (_u.wLst[0].wLockCounterRid != 0 && _u.wLst[0].wLockCounterRid != LoginInfo.wServiceCounterRid);
                    //return (_u.wLst[0].wLockCounterRid != 0);
                }
            }
            return false;
        }

        #region Close Command

        private List<GetHotelRequestDtlResult> __hotelRequestListOldData { get; set; }
        private SetHotelRequestResult __setHotelRequestOldData { get; set; }

        public override bool Before_CloseCommand() {
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if (IsDirty)
                    return base.Before_CloseCommand();
                else if (CompareHotelAssignChanges()) {
                    return base.Before_CloseCommand();
                }
            }
            return base.Before_CloseCommand();
        }

        private void KeepOldValues() {
            __setHotelRequestOldData = (SetHotelRequestResult)RollsMary.Share.Utils.CloneObject(GetSetHotelRequestData());
            GetHotelRequestDtlOldData();// Set old list data            
        }

        private bool CompareHotelAssignChanges() {
            if (__setHotelRequestOldData.wDayOfStay != DayOfStay)
                return true;
            else if (__setHotelRequestOldData.wIsAgentHotel != (IsAgentHotel ? 'Y' : 'N'))
                return true;
            else if (__setHotelRequestOldData.wNumberOfRoom != NumberOfRoom)
                return true;
            else if (__setHotelRequestOldData.wBedType != (string.IsNullOrWhiteSpace(BedType) ? string.Empty : BedType))
                return true;
            else if (__setHotelRequestOldData.wRemark != Remark)
                return true;
            return false;
        }

        private SetHotelRequestResult GetSetHotelRequestData() {
            SetHotelRequestResult _setHotelRequestResult = new SetHotelRequestResult {
                RowID = HotelRequestId,
                wStartDate = StartDate,
                wEndDate = EndDate,
                wDayOfStay = DayOfStay,
                wIsAgentHotel = IsAgentHotel ? 'Y' : 'N',
                wNumberOfRoom = NumberOfRoom,
                wBedType = string.IsNullOrWhiteSpace(BedType) ? string.Empty : BedType,
                wRemark = Remark,
                //wUpdBy = (long)LoginInfo.wUserRid,
                wUpdBy = base.UpdateUserRid ?? 0,
                wUpdDt = DateTime.Now
            };
            return _setHotelRequestResult;
        }

        private void GetHotelRequestDtlOldData() {
            __hotelRequestListOldData = new List<GetHotelRequestDtlResult>();
            if (lvData != null && lvData.Count > 0) {
                GetHotelRequestDtlResult _hotelRequestDtlResult = null;
                foreach (GetHotelRequestDtlResult item in lvData) {
                    _hotelRequestDtlResult = new GetHotelRequestDtlResult();
                    _hotelRequestDtlResult.wHotelCode = item.wHotelCode;
                    _hotelRequestDtlResult.AssignedQty = item.AssignedQty;
                    __hotelRequestListOldData.Add(_hotelRequestDtlResult);
                }
            }
        }

        #endregion

    }
}
