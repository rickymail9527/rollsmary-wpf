using CRM.Booking.BookingService;
using CRM.Booking.Helper;
using CRM.Booking.Model;
using CRM.Booking.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;
using System.Web;
using System.Windows;
using System.Windows.Input;

namespace CRM.Booking.ViewModel.DeptRequestRoom {
    public sealed class RoomRequestViewModel : MvvmObserver {
        private string __deptCd;
        private bool __isInitial = true;
        private IBookingRepository __repositoty;
        private BackgroundWorker __bgWorker;
        private RoomRequestModel<RoomResponseViewModel> __editRoomRequest;

        private PageNavigatorViewModel __pageVM;
        public PageNavigatorViewModel PageVM {
            get {
                if (__pageVM == null) {
                    __pageVM = new PageNavigatorViewModel { PageSize = 15 };
                    __pageVM.PropertyChanged += (sender, e) => {
                        switch (e.PropertyName) {
                            case nameof(__pageVM.PageNum):
                                this.LoadData();
                                break;
                            default:
                                break;
                        }
                    };

                }
                return __pageVM;
            }
        }

        private bool __canShowBusyCtrl = true;
        public bool CanShowBusyCtrl {
            get { return __canShowBusyCtrl; }
            set { this.SetValue(ref __canShowBusyCtrl, value); }
        }

        private bool __isExpandedAll;
        public bool IsExpandedAll {
            get { return __isExpandedAll; }
            set {
                if (this.SetValue(ref __isExpandedAll, value)) {
                    this.RoomRequestLst.Foreach(item => item.IsExpanded = value);
                }
            }
        }

        private ObservableCollection<Option> __hotelLst;
        public ObservableCollection<Option> HotelLst {
            get { return __hotelLst ?? (__hotelLst = new ObservableCollection<Option>()); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst ?? (__statusLst = new ObservableCollection<Option>()); }
        }

        private ObservableCollection<RoomRequestModel<RoomResponseViewModel>> __roomRequestLst;
        public ObservableCollection<RoomRequestModel<RoomResponseViewModel>> RoomRequestLst {
            get { return __roomRequestLst ?? (__roomRequestLst = new ObservableCollection<RoomRequestModel<RoomResponseViewModel>>()); }
            private set { this.SetValue(ref __roomRequestLst, value); }
        }

        private ObservableCollection<FilterModel> __filterLst;
        public ObservableCollection<FilterModel> FilterLst {
            get { return __filterLst ?? (__filterLst = new ObservableCollection<FilterModel>()); }
        }

        public RoomRequestViewModel() {
            this.__repositoty = new BookingRepository();
        }

        public void OnLoaded(object sender, RoutedEventArgs e) {
            this.InitialDefaultFilter();

            this.PageVM.PageNum = 1;
        }

        public void SetDepartment(string deptCd) {
            this.__deptCd = deptCd;
        }

        public ICommand RoomRequestSaveCommand {
            get { return this.Binding_RelayCommand(CommandLst.SaveCommand); }
        }

        public ICommand RoomRequestDeleteCommand {
            get { return this.Binding_RelayCommand(CommandLst.DelCommand); }
        }

        public override void Set_ViewModel() {
            this.FunctionCd = "DEPTREQUESTROOM";
        }

        public override bool Before_SaveCommand() {
            return base.Before_SaveCommand();
        }

        public async override void Run_SaveCommand() {
            // 定義臨時變量，防止異常保存，其他操作把__editRoomRequest清空了
            var _roomRequest = this.__editRoomRequest;
            if (_roomRequest?.IsBusy == false) {
                _roomRequest.IsBusy = true;
                var pActionType = _roomRequest.RowId > 0 ? 'U' : 'I';
                var _rp = await Task.Factory.StartNew(() => this.SaveDeptRequestRoom(_roomRequest, pActionType));
                if (_rp?.msg == "OK") {
                    var RowId = _rp.wLst?.FirstOrDefault()?.RowID ?? 0;
                    if (RowId > 0) {
                        _roomRequest.RowId = RowId;

                        var _drp = await Task.Factory.StartNew(() => this.LoadDeptRequestRoomByRowId(RowId));
                        if (_drp?.msg == "OK") {
                            if (_drp.wLst?.Length > 0) {
                                this.ConvertToRoomRequestModel(ref _roomRequest, _drp.wLst.First());

                                _roomRequest.IsEdit = false;
                                _roomRequest.IsExpanded = pActionType == 'I';
                            } else {
                                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                            }
                        } else {
                            ShowMessage(DialogType.Error, string.Format("{0} {1}", "Get Dept Request Room", _drp.msg));
                        }
                    }
                } else {
                    ShowMessage(DialogType.Error, string.Format("{0} {1}", "Save Dept Request Room", _rp.msg));
                }

                _roomRequest.IsBusy = false;
            }
        }

        public override bool Before_DelCommand() {
            if (this.__editRoomRequest?.RowId <= 0) {
                this.RoomRequestLst.Remove(this.__editRoomRequest);

                return false;
            }

            return base.Before_DelCommand();
        }

        public async override void Run_DelCommand() {
            // 定義臨時變量，防止異常保存，其他操作把__editRoomRequest清空了
            var _roomRequest = this.__editRoomRequest;
            if (_roomRequest?.IsBusy == false) {
                _roomRequest.IsBusy = true;
                var _rp = await Task.Factory.StartNew(() => this.SaveDeptRequestRoom(_roomRequest, 'D'));
                if (_rp?.msg == "OK") {
                    this.RoomRequestLst.Remove(_roomRequest);
                } else {
                    ShowMessage(DialogType.Error, string.Format("{0} {1}", "Delete Dept Request Room", _rp.msg));
                }

                _roomRequest.IsBusy = false;
            }
        }

        #region Events
        public void ExpandedButton_Click(object sender, RoutedEventArgs e) {
            if (this.RoomRequestLst.All(item => item.IsExpanded))
                this.IsExpandedAll = true;
            else if (this.RoomRequestLst.All(item => !item.IsExpanded))
                this.IsExpandedAll = false;
        }

        public void ExpandedButton_Checked(RoomRequestModel<RoomResponseViewModel> roomRequest) {

        }

        public void RemoveFilter(FilterModel filter) {
            this.FilterLst.Remove(filter);
        }

        public void FilterButton_Click(object sender, RoutedEventArgs e) {
            this.PageVM.PageNum = 1;
        }

        public void CreateRoomRequest() {
            this.RoomRequestLst.Insert(0, new RoomRequestModel<RoomResponseViewModel> { IsEdit = true });
        }

        public void SaveRoomRequest(RoomRequestModel<RoomResponseViewModel> roomRequest) {
            this.__editRoomRequest = roomRequest;
        }

        public void EditRoomRequest(RoomRequestModel<RoomResponseViewModel> roomRequest) {
            if (roomRequest?.IsEditabled == true) {
                roomRequest.IsEdit = true;
            }
        }

        public void DeleteRoomRequest(RoomRequestModel<RoomResponseViewModel> roomRequest) {
            this.__editRoomRequest = roomRequest;
        }
        #endregion

        private void InitialDefaultFilter() {
            this.FilterLst.Add(new FilterModel(FilterType.ComboBox) { Title = Lang.txtEventTitle, IsManual = false, StringFormat = "wEventRid={0}" });
            this.FilterLst.Add(new FilterModel(FilterType.TextBox) { Title = Lang.txtAgentCodeInTitle, IsManual = false, StringFormat = "wAgentCodeIn={0}" });
            this.FilterLst.Add(new FilterModel(FilterType.TextBox) { Title = Lang.txtRequestNoTitle, IsManual = false, StringFormat = "wRequestNo={0}" });
            this.FilterLst.Add(new FilterModel(FilterType.ComboBox) { Title = Lang.txtStatusTitle, IsManual = false, StringFormat = "wRequestStatus={0}" });
            this.FilterLst.Add(new FilterModel(FilterType.Date) { Title = Lang.txtDateTitle, IsManual = false, StringFormat = "wCheckInDate={0}" });
        }

        public void LoadData() {
            string filter = string.Join("&", this.FilterLst.Select(item => item.ToString()));

            this.LoadData(filter);
        }

        private void LoadData(string filter) {
            ObservableCollection<Option> _statusLst = null;
            ObservableCollection<Option> _hotelLst = null;
            ObservableCollection<Option> _hotelRoomLst = null;
            GetDeptRequestRoomLstRp _rp = null;

            this.IsBusy = true;

            this.__bgWorker?.CancelAsync();
            this.__bgWorker = BgWorker.DoWork(
                () => Parallel.Invoke(
                        () => _statusLst = this.__isInitial ? this.LoadStatusData() : null,
                        () => _hotelLst = this.__isInitial ? this.LoadHotelData() : null,
                        () => _hotelRoomLst = this.__isInitial ? this.LoadHotelRoomData() : null,
                        () => _rp = this.LoadDeptRequestRoom(this.PageVM.PageNum, this.PageVM.PageSize, filter)
                    ),
                () => {
                    this.LoadStatusDataCallback(_statusLst, this.__isInitial);
                    this.LoadHotelDataCallback(_hotelLst, this.__isInitial);
                    this.LoadDeptRequestRoomCallback(_rp);
                    this.SetPage(_rp);

                    this.__isInitial = false;
                    this.IsBusy = false;
                },
                e => {
                    this.IsBusy = false;

                    ShowMessage(DialogType.Error, e.Message);
                }
            );
        }

        private ObservableCollection<Option> LoadHotelData() {
            return BaseViewModel.GetHotelLst(includeAllHotel: false);
        }

        private void LoadHotelDataCallback(ObservableCollection<Option> hotelLst, bool shouldUpdateLst = false) {
            if (shouldUpdateLst) {
                this.HotelLst.Clear();

                if (hotelLst?.Any() == true)
                    this.HotelLst.AddRange(hotelLst);
            }
        }

        private ObservableCollection<Option> LoadStatusData() {
            var _statusLst = new ObservableCollection<Option>();
            if (SysInfo.mCRMDBLookup?.Count > 0)
                _statusLst.AddRange(SysInfo.mCRMDBLookup.Where(item => item.wType == "DEPTRESPONSEROOM_STATUS").Select(item => new Option { Key = item.wCode, Title = item.wTitle }));

            return _statusLst;
        }

        private void LoadStatusDataCallback(ObservableCollection<Option> statusLst, bool shouldUpdateLst = false) {
            if (shouldUpdateLst) {
                this.StatusLst.Clear();

                if (statusLst?.Any() == true) {
                    this.StatusLst.AddRange(statusLst);
                }
            }
        }

        private ObservableCollection<Option> LoadHotelRoomData() {
            return BaseRoomRequestModel.GetHotelRoomLst();
        }

        private GetDeptRequestRoomLstRp LoadDeptRequestRoom(int pPageNum, int pPageSize, string filter) {
            try {
                var _rt = new GetDeptRequestRoomLstRt {
                    bPageNum = pPageNum > 0 ? pPageNum : 1,
                    bPageSize = pPageSize > 0 ? pPageSize : 15
                };

                if (!string.IsNullOrWhiteSpace(filter)) {
                    var filterLst = HttpUtility.ParseQueryString(filter);
                    _rt.pEventRid = filterLst.Get("wEventRid").TryParse<long>();
                    _rt.pAgentCodeIn = filterLst.Get("wAgentCodeIn");
                    _rt.pRequestNo = filterLst.Get("wRequestNo");
                    _rt.pRequestStatus = filterLst.Get("wRequestStatus");
                    _rt.pCheckInDate = filterLst.Get("wCheckInDate").TryParse<DateTime>();
                    if (_rt.pCheckInDate == default(DateTime))
                        _rt.pCheckInDate = null;
                }

                return this.__repositoty.GetDeptRequestRoomLst(_rt);
            } catch (Exception e) {
                return new GetDeptRequestRoomLstRp { msg = e.Message };
            }
        }

        private void LoadDeptRequestRoomCallback(GetDeptRequestRoomLstRp rp) {
            if (rp != null) {
                if (rp.msg == "OK") {
                    this.RoomRequestLst.Clear();

                    if (rp.wLst?.Length > 0) {
                        var list = rp.wLst.Select(result => this.ConvertToRoomRequestModel(result)).Where(item => item.RowId > 0);
                        this.RoomRequestLst.AddRange(list);
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, string.Format("{0} {1}", "Get Dept Request Room Lst", rp.msg));
                }
            }
        }

        private void SetPage(GetDeptRequestRoomLstRp rp) {
            if (rp?.wLst?.Length > 0) {
                this.PageVM.TotalRecord = rp.wLst.First().wRecordCount ?? 0;
            } else {
                this.PageVM.TotalRecord = 0;
                this.PageVM.PageNum = 0;
            }
        }

        private GetDeptRequestRoomByRowIdRp LoadDeptRequestRoomByRowId(long pDeptRequestRid) {
            try {
                var _rp = new GetDeptRequestRoomByRowIdRp();
                if (pDeptRequestRid > 0) {
                    var _rt = new GetDeptRequestRoomByRowIdRt {
                        pRowId = pDeptRequestRid
                    };

                    return this.__repositoty.GetDeptRequestRoomByRowId(_rt);
                }

                return _rp;
            } catch (Exception e) {
                return new GetDeptRequestRoomByRowIdRp { msg = e.Message };
            }
        }

        private SetDeptRequsetRoomRp SaveDeptRequestRoom(RoomRequestModel<RoomResponseViewModel> pRoomRequest, char pActionType) {
            try {
                var _rt = new SetDeptRequsetRoomRt {
                    pReturnResultSet = 'Y',
                    bActionType = pActionType,
                    bMainCompNo = LoginInfo.wCompMainNo,
                    pSetDeptReqRoomModel = new[] { this.ConvertToSetDeptRequsetRoomResult(pRoomRequest, pActionType) }
                };

                return this.__repositoty.SetDeptRequsetRoom(_rt);
            } catch (Exception e) {
                return new SetDeptRequsetRoomRp { msg = e.Message };
            }
        }

        private SetDeptRequsetRoomResult ConvertToSetDeptRequsetRoomResult(RoomRequestModel<RoomResponseViewModel> pRoomRequest, char pActionType) {
            return new SetDeptRequsetRoomResult {
                RowID = pActionType == 'I' ? 0 : pRoomRequest.RowId,
                wAgentCodeIn = pRoomRequest.AgentCodeIn,
                wHotelRid = pRoomRequest.HotelRid ?? 0,
                wRoomRid = pRoomRequest.RoomTypeRid ?? 0,
                wBigBedCount = pRoomRequest.BigBedRoomAmt,
                wTwinBedCount = pRoomRequest.DoubleBedRoomAmt,
                wSetRoomCount = pRoomRequest.SuiteRoomAmt,
                wDayOfStay = pRoomRequest.DateOffset,
                wStartDate = pRoomRequest.CheckInDate,
                wEndDate = pRoomRequest.CheckOutDate,
                wRemark = pRoomRequest.Remark,
                wRequestDepartment = pActionType == 'I' ? this.__deptCd : pRoomRequest.RequestDeptCd,
                wRequestNo = pActionType == 'I' ? "" : pRoomRequest.RequestNo,
                wRespFlag = 'Y',
                wDeptFollowedCode = "",
                wStaffFollowedRid = pRoomRequest.StaffFollowedRid.GetValueOrDefault(0),
                wStatus = pActionType == 'I' ? "A" : pRoomRequest.Status,
                wCrtBy = pActionType == 'I' ? this.UpdateUserRid.GetValueOrDefault(0) : pRoomRequest.CrtByRid,
                wCrtDt = pActionType == 'I' ? DateTime.Now : pRoomRequest.CrtDt,
                wUpdBy = this.UpdateUserRid.GetValueOrDefault(0),
                wUpdDt = DateTime.Now
            };
        }

        private RoomRequestModel<RoomResponseViewModel> ConvertToRoomRequestModel(GetDeptRequestRoomLstResult pResult) {
            var _roomReq = new RoomRequestModel<RoomResponseViewModel>();

            if (pResult != null) {
                _roomReq.RowId = pResult.RowID;
                _roomReq.AgentCodeIn = pResult.wAgentCodeIn;
                _roomReq.AgentCode_Display = pResult.wAgentCode_Display;
                _roomReq.AgentCName = pResult.wAgentCode_Name;
                _roomReq.AgentIdentity = pResult.wAgentIdentity;
                _roomReq.RequestNo = pResult.wRequestNo;
                _roomReq.HotelRid = pResult.wHotelRid;
                _roomReq.RoomTypeRid = pResult.wRoomRid;
                _roomReq.BigBedRoomAmt = pResult.wBigBedCount ?? 0;
                _roomReq.DoubleBedRoomAmt = pResult.wTwinBedCount ?? 0;
                _roomReq.SuiteRoomAmt = pResult.wSetRoomCount ?? 0;
                _roomReq.CheckInDate = pResult.wStartDate;
                _roomReq.CheckOutDate = pResult.wEndDate;
                _roomReq.DeptFollowedCd = pResult.wDeptFollowedCode;
                _roomReq.StaffFollowedRid = pResult.wStaffFollowedRid;
                _roomReq.Remark = pResult.wRemark;
                _roomReq.RequestDeptCd = pResult.wRequestDepartment;
                _roomReq.CrtByRid = pResult.wCrtBy;
                _roomReq.CrtByName = "";
                _roomReq.CrtDt = pResult.wCrtDt;
                _roomReq.UpdByRid = pResult.wUpdBy;
                _roomReq.UpdByName = pResult.wUpdByName;
                _roomReq.UpdDt = pResult.wUpdDt;
                _roomReq.RequestStatus = pResult.wReqStatus;
                _roomReq.Status = pResult.wStatus;
            }

            return _roomReq;
        }

        private void ConvertToRoomRequestModel(ref RoomRequestModel<RoomResponseViewModel> pRoomReq, GetDeptRequestRoomByRowIdResult pResult) {
            if (pResult != null) {
                if (pRoomReq == null)
                    pRoomReq = new RoomRequestModel<RoomResponseViewModel>();

                pRoomReq.RowId = pResult.RowID;
                pRoomReq.AgentCodeIn = pResult.wAgentCodeIn;
                pRoomReq.AgentCode_Display = pResult.wAgentCode_Display;
                pRoomReq.AgentCName = pResult.wAgentCode_Name;
                pRoomReq.AgentIdentity = pResult.wAgentIdentity;
                pRoomReq.RequestNo = pResult.wRequestNo;
                pRoomReq.HotelRid = pResult.wHotelRid;
                pRoomReq.RoomTypeRid = pResult.wRoomRid;
                pRoomReq.BigBedRoomAmt = pResult.wBigBedCount ?? 0;
                pRoomReq.DoubleBedRoomAmt = pResult.wTwinBedCount ?? 0;
                pRoomReq.SuiteRoomAmt = pResult.wSetRoomCount ?? 0;
                pRoomReq.CheckInDate = pResult.wStartDate;
                pRoomReq.CheckOutDate = pResult.wEndDate;
                pRoomReq.DeptFollowedCd = pResult.wDeptFollowedCode;
                pRoomReq.StaffFollowedRid = pResult.wStaffFollowedRid;
                pRoomReq.Remark = pResult.wRemark;
                pRoomReq.RequestDeptCd = pResult.wRequestDepartment;
                pRoomReq.CrtByRid = pResult.wCrtBy;
                pRoomReq.CrtByName = "";
                pRoomReq.CrtDt = pResult.wCrtDt;
                pRoomReq.UpdByRid = pResult.wUpdBy;
                pRoomReq.UpdByName = pResult.wUpdByName;
                pRoomReq.UpdDt = pResult.wUpdDt;
                pRoomReq.RequestStatus = pResult.wReqStatus;
                pRoomReq.Status = pResult.wStatus;
            }
        }
    }
}
