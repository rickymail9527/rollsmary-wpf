using CRM.Booking.BookingService;
using CRM.Booking.Helper.OptionLst;
using CRM.Booking.Model;
using CRM.Booking.Service;
using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using Newtonsoft.Json;
using RollsMary.Base.IVRService;
using RollsMary.Base.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper;
using RollsMary.Share.IM.Helper;
using RollsMary.Share.IM.Service;
using RollsMary.Share.IM.View;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using System.Web;
using System.Windows;
using System.Windows.Input;
using System.Windows.Media;

namespace CRM.Booking.ViewModel.DeptRequestRoom {
    public sealed class RoomRequestViewModel : MvvmObserver {
        private string __dailGuid; // 撥號標識，用於重撥
        private string __dailAgentCodeIn; // 撥號用戶
        private BackgroundWorker __dailWorker; // 撥號線程

        private string __deptCd;
        private string __deptCd_CRM;
        private bool __isInitial = true;
        private DateTime? __eventStartDate;
        private IBookingRepository __repositoty;
        private BackgroundWorker __bgWorker;
        private RoomRequestModel<RoomResponseViewModel> __editRoomRequest;
        private List<GetEventCalendarSummaryResult> __eventLst = new List<GetEventCalendarSummaryResult>();
        private List<RoomRequestModel<RoomResponseViewModel>> __editRoomRequestHistory = new List<RoomRequestModel<RoomResponseViewModel>>();

        #region PROPERTY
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

        private long __selectedEventRid;
        public long SelectedEventRid {
            get { return __selectedEventRid; }
            set { this.SetValue(ref __selectedEventRid, value); }
        }

        private DateTime __selectedDate = DateTime.Now.Date;
        public DateTime SelectedDate {
            get { return __selectedDate; }
            private set {
                if (this.SetValue(ref __selectedDate, value == DateTime.MinValue ? DateTime.Now.Date : value.Date, false)) {
                    var dateFilter = this.FilterLst.First(item => item.Name == "CheckInDate");
                    dateFilter.SelectedDate = __selectedDate;
                }
            }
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

        private ObservableCollection<FilterModel> __manualFilterLst;
        public ObservableCollection<FilterModel> ManualFilterLst {
            get { return __manualFilterLst ?? (__manualFilterLst = new ObservableCollection<FilterModel>()); }
        }

        private ObservableCollection<Option> __agentIdentityLst;
        public ObservableCollection<Option> AgentIdentityLst {
            get { return __agentIdentityLst ?? (__agentIdentityLst = new ObservableCollection<Option>()); }
        }

        private ObservableCollection<Option> __deptFollowedLst;
        public ObservableCollection<Option> DeptFollowedLst {
            get { return __deptFollowedLst ?? (__deptFollowedLst = new ObservableCollection<Option>()); }
        }

        public Visibility IsAddEnabled => this.CheckCommand_Enable(CommandLst.AddCommand) ? Visibility.Visible : Visibility.Hidden;
        public Visibility IsSaveEnabled => this.CheckCommand_Enable(CommandLst.SaveCommand) ? Visibility.Visible : Visibility.Hidden;
        public Visibility IsDeleteEnabled => this.CheckCommand_Enable(CommandLst.DelCommand) ? Visibility.Visible : Visibility.Hidden;
        #endregion

        #region ICOMMAND
        public ICommand RoomRequestSaveCommand {
            get { return this.Binding_RelayCommand(CommandLst.SaveCommand); }
        }

        public ICommand RoomRequestDeleteCommand {
            get { return this.Binding_RelayCommand(CommandLst.DelCommand); }
        }

        private ICommand __sortCommand;
        public ICommand SortCommand {
            get { return __sortCommand ?? (__sortCommand = new RelayCommand<object>(param => this.Sort(param))); }
        }
        #endregion

        #region CONSTRUCTOR
        public RoomRequestViewModel() {
            this.__repositoty = new BookingRepository();

            this.InitialDefaultFilter();
            this.InitialManualFilter();

            Messenger.Default.Unregister<long>(typeof(RoomResponseViewModel));
            Messenger.Default.Register<long>(typeof(RoomResponseViewModel), typeof(RoomResponseViewModel), roomReqRid => this.LoadData(roomReqRid));

            __xmpp.NewGroupChatMessage += __xmpp_NewGroupChatMessage;
            __xmpp.UserLeaveRoom += __xmpp_UserLeaveRoom;
            var dept_crm = SysInfo.Department
                            .Where(x => (x.wUserLineGrp ?? string.Empty) == LoginInfo.wLineGrp && x.wIsRealDept == 'Y' && x.wCode?.ToUpper() == LoginInfo.wDept?.ToUpper())
                            .Select(x => x.wDeptCode_CRM).FirstOrDefault();
            __deptCd_CRM = (String.IsNullOrWhiteSpace(dept_crm) ? LoginInfo.wDept?.ToUpper() : dept_crm);
        }


        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            this.FunctionCd = "DEPTREQUESTROOM_DEVELOP";
            base.Set_ViewModel();
        }

        public override bool Before_SaveCommand() {
            var _roomRequest = this.__editRoomRequest;
            var message = string.Empty;
            if (!_roomRequest.IsValid(out message)) {
                var propertyValue = typeof(Lang).GetProperty(message).GetValue(null, null);

                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, propertyValue == null ? message : propertyValue));
                return false;
            }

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
                        _roomRequest.IsEdit = false;

                        // 刪除Edit Record History
                        this.__editRoomRequestHistory.Remove(item => item.RowId == _roomRequest.RowId);

                        Messenger.Default.Send("Saved_Command", typeof(RoomRequestViewModel));

                        this.LoadData(_roomRequest, RowId, pActionType);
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

                    Messenger.Default.Send("Saved_Command", typeof(RoomRequestViewModel));
                } else {
                    ShowMessage(DialogType.Error, string.Format("{0} {1}", "Delete Dept Request Room", _rp.msg));
                }

                _roomRequest.IsBusy = false;
            }
        }
        #endregion

        #region EVENT FUNTIONS
        public void OnLoaded(object sender, RoutedEventArgs e) {
            this.PageVM.PageNum = 1;
        }

        public void SetDepartment(string deptCd) {
            if (deptCd != this.__deptCd) {
                this.__deptCd = deptCd;
                if (!this.__isInitial)
                    this.PageVM.PageNum = 1;
            }
        }

        public void SetCheckInDate(DateTime reqDate) {
            if (this.SelectedDate != reqDate) {
                this.SelectedDate = reqDate.Date;
                if (this.SelectedEventRid <= 0) {
                    this.PageVM.PageNum = 1;
                }
            }
        }

        public void ExpandedButton_Click(object sender, RoutedEventArgs e) {
            if (this.RoomRequestLst.All(item => item.IsExpanded))
                this.IsExpandedAll = true;
            else if (this.RoomRequestLst.All(item => !item.IsExpanded))
                this.IsExpandedAll = false;
        }

        public void ExpandedButton_Checked(RoomRequestModel<RoomResponseViewModel> roomRequest) {

        }

        public void FilterButton_Click(object sender, RoutedEventArgs e) {
            // 如果輸入了需求編號，其它Filter全部清空
            //var reqNoFilter = this.FilterLst.First(item => item.Name == "RequestNo");
            //if (!string.IsNullOrWhiteSpace(reqNoFilter.Text)) {
            //    this.FilterLst.Where(item => item.Name != "RequestNo").Foreach(item => item.Clearup());
            //} else {
            var dateFilter = this.FilterLst.First(item => item.Name == "CheckInDate");
            if (dateFilter.DateType == DateType.Day) {
                this.__eventStartDate = null;
                if (dateFilter.SelectedDate == null)
                    dateFilter.SelectedDate = this.SelectedDate;
                else
                    this.SelectedDate = dateFilter.SelectedDate ?? DateTime.Now.Date;
            } else {
                var startDate = dateFilter.StartDate ?? DateTime.Now.Date;
                if (this.__eventStartDate != startDate) {
                    this.__eventStartDate = startDate;
                    this.SelectedDate = startDate;
                }
            }
            //}

            this.PageVM.PageNum = 1;
            this.NotifyPropertyChanged(nameof(this.SelectedDate));
        }

        public void CreateRoomRequest() {
            var _eventRid = this.SelectedEventRid;
            var _event = this.__eventLst.FirstOrDefault(item => item.RowID == _eventRid);
            var _bookingStartDate = _event?.wBookingStartDate?.Date ?? DateTime.MinValue;
            var _bookingEndDate = _event?.wBookingEndDate?.Date ?? DateTime.MaxValue;

            if (_bookingStartDate > DateTime.Now.Date) {
                ShowMessage(DialogType.Information, string.Format(Lang.txtBookingDeptRoomNotStart, _event.wName, _event.wBookingStartDate?.ToString("yyyy-MM-dd")));
            } else if (_bookingEndDate < DateTime.Now.Date) {
                ShowMessage(DialogType.Information, string.Format(Lang.txtBookingDeptRoomHasEnd, _event.wName, _event.wBookingEndDate?.ToString("yyyy-MM-dd")));
            } else if (_event != null && _event.wEndDate < DateTime.Now.Date) {
                ShowMessage(DialogType.Information, string.Format(Lang.txtBookingDeptRoomHasEnd, _event.wName, _event.wEndDate.ToString("yyyy-MM-dd")));
            } else {
                var _roomReq = new RoomRequestModel<RoomResponseViewModel>(this.__deptCd, _eventRid) {
                    IsEdit = true,
                    CheckInDate = _event == null || _event.wStartDate < DateTime.Now.Date ? DateTime.Now.Date : _event.wStartDate
                };

                this.RoomRequestLst.Insert(0, _roomReq);
            }
        }

        public void SaveRoomRequest(RoomRequestModel<RoomResponseViewModel> roomRequest) {
            this.__editRoomRequest = roomRequest;
        }

        public void EditRoomRequest(RoomRequestModel<RoomResponseViewModel> roomRequest) {
            if (roomRequest?.IsEditabled == true) {
                roomRequest.IsEdit = true;

                var copyRoomRequest = new RoomRequestModel<RoomResponseViewModel>(roomRequest.RequestDeptCd, roomRequest.EventRid);
                RollsMary.Share.Utils.CopyClassProperties(roomRequest, ref copyRoomRequest);
                this.__editRoomRequestHistory.Add(copyRoomRequest);
            }
        }

        public void CancelEditRoomRequest(RoomRequestModel<RoomResponseViewModel> roomRequest) {
            if (roomRequest == null) {

            } else if (roomRequest.RowId <= 0) {
                this.RoomRequestLst.Remove(roomRequest);
            } else {
                // 恢復顯示舊數據
                var historyRoomRequest = this.__editRoomRequestHistory.FirstOrDefault(item => item.RowId == roomRequest.RowId);
                if (historyRoomRequest != null) {
                    string oldValue = JsonConvert.SerializeObject(historyRoomRequest);
                    string newValue = JsonConvert.SerializeObject(roomRequest);
                    bool isCancelled = oldValue == newValue ? true : MessageBox.Show(Lang.global_MsgAskConfirmSave, Lang.global_txtAskConfirm, MessageBoxButton.YesNo) != MessageBoxResult.Yes;

                    if (isCancelled) {
                        RollsMary.Share.Utils.CopyClassProperties(historyRoomRequest, ref roomRequest);
                        this.__editRoomRequestHistory.Remove(item => item.RowId == historyRoomRequest.RowId);

                        roomRequest.IsEdit = false;
                    } else {
                        this.SaveRoomRequest(roomRequest);
                        this.RoomRequestSaveCommand.Execute(roomRequest);
                    }
                }
            }
        }

        public void DeleteRoomRequest(RoomRequestModel<RoomResponseViewModel> roomRequest) {
            this.__editRoomRequest = roomRequest;
        }
        #endregion

        #region Click To Dial
        public string AllowCiscoIVR {
            get {
                var __allowCiscoIVR = SysInfo.mSysTable.FirstOrDefault(x => x.wItemCode == "ALLOW_CISCO_IVR" && x.wType == "SYS" && x.wCompNo == LoginInfo.wCompMainNo)?.wValue ?? string.Empty;
                if (string.IsNullOrWhiteSpace(__allowCiscoIVR)) {
                    __allowCiscoIVR = SysInfo.mSysTable.FirstOrDefault(x => x.wItemCode == "ALLOW_CISCO_IVR" && x.wType == "SYS")?.wValue ?? string.Empty;
                }

                return __allowCiscoIVR;
            }
        }

        public void DailToFollowedStaff(RoomRequestModel<RoomResponseViewModel> roomRequest) {
            this.ClickToDial(roomRequest);
        }

        private void ClickToDial(RoomRequestModel<RoomResponseViewModel> roomRequest) {
            if (roomRequest != null) {
                var _wMainCompNo = LoginInfo.wCompMainNo;
                var _wTelExt_Out = LoginInfo.wExt.ToString();
                var _wTelExt_In = LoginInfo.TelExt;
                var _wAgentCodeIn = roomRequest.StaffFollowedRid?.ToString();
                var _wTel = roomRequest.FollowedStaffTel;
                var _wCountryCode = roomRequest.FollowedStaffTelCountryCd;


                this.ClickToDial(_wAgentCodeIn, _wMainCompNo, _wTelExt_Out, _wTelExt_In, _wTel, _wCountryCode);
            }
        }

        private void ClickToDial(string pAgentCodeIn, int pMainCompNo, string pTelExt_Out, string pTelExt_In, string pTel, string pCountryCode) {
            string _errorMsg = string.Empty;

            this.__dailWorker?.CancelAsync();
            this.__dailWorker = BgWorker.DoWork(
                () => {
                    if (string.IsNullOrWhiteSpace(pAgentCodeIn)) {
                        _errorMsg = Lang.txtMissingDialAgentCodeIn;

                    } else if (pTelExt_Out.TryParse<long>() <= 0) {
                        _errorMsg = Lang.msgInfoIVRMissingTelExt;

                    } else if (!SysInfo.SignalRConnected && AllowCiscoIVR == "Y") {
                        _errorMsg = Lang.glabal_msgRetryForSignalRDisconnected;

                    } else if (string.IsNullOrWhiteSpace(pTel)) {
                        _errorMsg = Lang.txtNo + Lang.global_txtTelNo;

                    } else {
                        var _wTel = pTel;
                        if (pTel.Contains("-"))
                            pTel = pTel.Substring(pTel.IndexOf('-'), pTel.Length - pTel.IndexOf('-')).Replace("-", "");

                        if (string.IsNullOrEmpty(pCountryCode)) {
                            if (_wTel.Contains("-")) {
                                pCountryCode = _wTel.Substring(0, _wTel.IndexOf('-'));
                            }
                        }

                        if (pCountryCode != null)
                            pCountryCode = pCountryCode.Replace("+", "").Trim();

                        var _oldGuid = (pAgentCodeIn == __dailAgentCodeIn ? __dailGuid : string.Empty) ?? string.Empty;
                        var _repository = new IVRRepository();

                        SetCiscoAPIRp _rp = null;
                        if (string.IsNullOrWhiteSpace(_oldGuid)) {
                            var _rt = new SetAPIClickToDialRt() {
                                bMainCompNo = pMainCompNo,
                                pAgentCodeIn = pAgentCodeIn,
                                pTelExt_Out = pTelExt_Out,
                                pTelExt_In = pTelExt_In,
                                pCountryCode = pCountryCode,
                                pTel = pTel,
                                bIp = LoginInfo.wCurrentIp
                            };

                            _rp = _repository.SetAPIClickToDial(_rt);
                        } else {
                            var _rt = new SetAPIRedialRt() {
                                bMainCompNo = pMainCompNo,
                                pAgentCodeIn = pAgentCodeIn,
                                pOldGuid = _oldGuid,
                                pTelExt_Out = pTelExt_Out,
                                pTelExt_In = pTelExt_In,
                                pCountryCode = pCountryCode,
                                pTel = pTel,
                                bIp = LoginInfo.wCurrentIp
                            };

                            _rp = _repository.SetAPIRedial(_rt);
                        }

                        if (string.Compare(_rp?.data?.status, "OK", true) == 0) {
                            this.__dailGuid = _rp.guid;
                            this.__dailAgentCodeIn = pAgentCodeIn;
                        } else {
                            string _errMsg = "";

                            if (_rp?.msg != "OK")
                                _errMsg = "\r\n" + _rp.msg;

                            if (!string.IsNullOrWhiteSpace(_rp?.data?.error))
                                _errMsg += "\r\n" + _rp.data.error;

                            _errorMsg = Lang.txtDial + Lang.msgErrFail + "(" + _wTel + ")" + _errMsg;
                        }
                    }
                },
                () => {
                    if (!string.IsNullOrWhiteSpace(_errorMsg)) {
                        ShowMessage(DialogType.Caution, _errorMsg);
                    } else {
                        ShowMessage(DialogType.Information, Lang.txtDialing);
                    }
                },
                e => {
                    ShowMessage(DialogType.Caution, e.Message);
                });
        }
        #endregion

        #region FILTER
        public void RemoveFilter(FilterModel filter) {
            if (filter != null) {
                switch (filter.Name) {
                    case "Region":
                        filter.SelectedItem = null;
                        break;
                    case "Hotel":
                        this.RemoveFilter(this.FilterLst.FirstOrDefault(item => item.Name == "HotelRoom"));
                        break;
                    default:
                        break;
                }

                this.FilterLst.Remove(filter);
                if (filter.IsManual)
                    this.ManualFilterLst.Add(filter);
            }
        }

        public void AddFilter(FilterModel filter) {
            if (filter != null) {
                switch (filter.Name) {
                    case "Region":
                        filter.PropertyChanged -= RegionFilter_PropertyChanged;
                        filter.PropertyChanged += RegionFilter_PropertyChanged;
                        filter.ItemLst = RegionLst.Get();
                        break;
                    case "Hotel":
                        filter.PropertyChanged -= HotelFilter_PropertyChanged;
                        filter.PropertyChanged += HotelFilter_PropertyChanged;
                        var regionFilter = this.FilterLst.FirstOrDefault(item => item.Name == "Region");
                        filter.ItemLst = Helper.OptionLst.HotelLst.Get(regionFilter?.SelectedItem?.Key);
                        break;
                    case "HotelRoom":
                        this.AddFilter(this.ManualFilterLst.FirstOrDefault(item => item.Name == "Hotel"));
                        var hotelFilter = this.FilterLst.FirstOrDefault(item => item.Name == "Hotel");
                        filter.ItemLst = HotelRoomLst.Get(hotelFilter?.SelectedItem?.KeyID ?? 0);
                        break;
                    case "FollowDept":
                        filter.ItemLst = RequestRoomDeptLst.Get(true);
                        break;
                    default:
                        break;
                }

                this.ManualFilterLst.Remove(filter);
                this.FilterLst.Add(filter);
            }
        }

        private void InitialDefaultFilter() {
            this.FilterLst.Add(new FilterModel("Event", FilterType.ComboBox, 0) { Title = Lang.txtEventTitle, IsManual = false, StringFormat = "pEventRid=\"{0}\"" });
            this.FilterLst.Add(new FilterModel("CheckInDate", FilterType.Date, 1) { Title = Lang.txtDateTitle, IsManual = false, StringFormat = "pCheckInDate=\"{0}\"" });
            this.FilterLst.Add(new FilterModel("Agent", FilterType.TextBox, 2) { Title = Lang.txtAgentCodeInTitle, IsManual = false, StringFormat = "pAgentCodeIn=\"{0}\"" });
            this.FilterLst.Add(new FilterModel("RequestNo", FilterType.TextBox, 3) { Title = Lang.txtRequestNoTitle, IsManual = false, StringFormat = "pRequestNo=\"{0}\"" });
            this.FilterLst.Add(new FilterModel("RequestSatus", FilterType.ComboBox, 4) { Title = Lang.txtStatusTitle, IsManual = false, StringFormat = "pRequestStatus=\"{0}\"" });
        }

        private void InitialManualFilter() {
            this.ManualFilterLst.Add(new FilterModel("Region", FilterType.AutoCompleteTextBox, 5) { Title = Lang.txtRegionTitle, IsManual = true, StringFormat = "pRegionCd=\"{0}\"" });
            this.ManualFilterLst.Add(new FilterModel("Hotel", FilterType.AutoCompleteTextBox, 6) { Title = Lang.txtHotelTitle, IsManual = true, OptionType = OptionType.keyID, StringFormat = "pHotelRid=\"{0}\"" });
            this.ManualFilterLst.Add(new FilterModel("HotelRoom", FilterType.AutoCompleteTextBox, 7) { Title = Lang.txtRoomTypeTitle, IsManual = true, OptionType = OptionType.keyID, StringFormat = "pHotelRoomRid=\"{0}\"" });
            this.ManualFilterLst.Add(new FilterModel("FollowDept", FilterType.ComboBox, 8) { Title = Lang.txtFollowByDeptTitle, IsManual = true, StringFormat = "pFollowDeptCd=\"{0}\"" });
        }

        private void SetEvent(Option @event) {
            if (@event != null) {
                var dateFilter = this.FilterLst.First(item => item.Name == "CheckInDate");
                if (@event.Key.TryParse<long>() <= 0) {
                    dateFilter.StartDate = null;
                    dateFilter.EndDate = null;
                    dateFilter.DateType = DateType.Day;

                    this.SelectedEventRid = 0;
                } else {
                    var filterLst = HttpUtility.ParseQueryString(@event.wDescr ?? string.Empty);
                    var startDate = filterLst.Get("wStartDate").TryParse<DateTime>();
                    var endDate = filterLst.Get("wEndDate").TryParse<DateTime>();

                    dateFilter.StartDate = startDate;
                    dateFilter.EndDate = endDate;
                    dateFilter.DateType = DateType.Range;

                    this.SelectedEventRid = @event.Key.TryParse<long>();
                }
            }
        }

        private void RegionFilter_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            var filter = sender as FilterModel;
            if (filter != null) {
                switch (e.PropertyName) {
                    case nameof(filter.SelectedItem):
                        var hotelFilter = this.FilterLst.FirstOrDefault(item => item.Name == "Hotel");
                        if (hotelFilter != null) {
                            hotelFilter.ItemLst = Helper.OptionLst.HotelLst.Get(filter.SelectedItem?.Key);
                            hotelFilter.SelectedItem = null;
                        }
                        break;
                    default:
                        break;
                }
            }
        }

        private void HotelFilter_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            var filter = sender as FilterModel;
            if (filter != null) {
                switch (e.PropertyName) {
                    case nameof(filter.SelectedItem):
                        var hotelRoomFilter = this.FilterLst.FirstOrDefault(item => item.Name == "HotelRoom");
                        if (hotelRoomFilter != null) {
                            hotelRoomFilter.ItemLst = HotelRoomLst.Get(filter.SelectedItem?.KeyID ?? 0);
                            hotelRoomFilter.SelectedItem = null;
                        }
                        break;
                    default:
                        break;
                }
            }
        }
        #endregion

        #region WeChat
        private Window wechat = null;
        XMPPChatService __xmpp = XMPPChatService.GetSingleton();
        public void WeChatButton_Click(RoomRequestModel<RoomResponseViewModel> roomRequest) {
            var _wechat = this.wechat;

            this.wechat?.Close();
            this.wechat = new WeChatWindow(LoginInfo.wUserId);
            this.wechat.Closed += (sender, e) => {
                //触发一次离开chatroom事件，用于更新部门其他用户的未读数
                __xmpp.ExitRoom(XMPPHelper.RoomId_Prefix + roomRequest.RequestNo);
                __xmpp.EnterRoom(__deptCd_CRM + "_" + LoginInfo.wUserId + "_" + LoginInfo.wCName, XMPPHelper.RoomId_Prefix + roomRequest.RequestNo);

                //roomRequest.RoomResponse.LoadLastMessage(roomRequest.RequestNo);
                roomRequest.RoomResponse.IsIMChatOpened = false;

                Task.Factory.StartNew(() => {

                    __xmpp.SetUserReadMessageByRoomId(roomRequest.RowId, roomRequest.RequestNo, LoginInfo.wUserRid ?? 0, LoginInfo.wUserId, __deptCd_CRM);
                    //foreach (var item in this.RoomRequestLst) {
                    //    item.UnreadMessageCount = __xmpp.GetUnreadMessageCount(item.RowId, LoginInfo.wUserRid ?? 0, item.RequestNo, LoginInfo.wUserId);
                    //}
                });

                var req = this.RoomRequestLst.Where(x => x.RequestNo == roomRequest.RequestNo).FirstOrDefault();
                if (req != null) {
                    req.RoomResponse.UnreadMessageCount = 0;
                }



                this.wechat = null;
            };
            this.wechat.Loaded += (sender, e) => {
                if (_wechat != null) {
                    var window = sender as Window;
                    window.Top = _wechat.Top;
                    window.Left = _wechat.Left;
                    _wechat = null;
                }
            };
            //var title = string.Format("{0} - 訂房對話", roomRequest.RequestNo);
            Messenger.Default.Send<string>(roomRequest.RequestNo, "WeChat_Title");

            this.wechat.Show();
        }

        private Object thisLock = new Object();
        private void __xmpp_NewGroupChatMessage(RollsMary.Share.IM.Model.User user, string roomid, string message, string[] fileIDs, DateTime stamp) {
            var requestno = roomid.Substring(roomid.IndexOf("_") + 1);
            var req = RoomRequestLst?.Where(x => x.RequestNo == requestno).FirstOrDefault();
            if (req != null) {
                Monitor.Enter(thisLock);
                try {
                    if (user.Dept == __deptCd_CRM) {
                        req.RoomResponse.UnreadMessageCount = 0;
                    } else {
                        req.RoomResponse.UnreadMessageCount += 1;
                    }

                    req.RoomResponse.IMChatNickName = user.Name + ": ";
                    req.RoomResponse.IMChatDept = user.Dept;
                    req.RoomResponse.IMChatMessage = message;
                    if (fileIDs != null) {
                        req.RoomResponse.IMChatMessage += RollsMary.Share.IM.Resources.Lang.txtPhoto_IM;
                    }
                } finally {
                    Monitor.Exit(thisLock);
                }
            }

            ////tagging
            //if (message.Contains("@" + LoginInfo.wCName)) {

            //}
        }

        private void __xmpp_UserLeaveRoom(RollsMary.Share.IM.Model.User user, string roomid) {
            var requestno = roomid.Substring(roomid.IndexOf("_") + 1);
            var req = RoomRequestLst.Where(x => x.RequestNo == requestno).FirstOrDefault();
            if (req != null) {
                if (user.Dept == __deptCd_CRM) {
                    Monitor.Enter(thisLock);
                    try {
                        req.RoomResponse.UnreadMessageCount = 0;
                    } finally {
                        Monitor.Exit(thisLock);
                    }
                }
            }
        }
        #endregion

        #region Sort Lst
        private void Sort(object param) {
            if (param != null) {
                var propertyName = (string)param.GetType().GetProperty("PropertyName").GetValue(param);
                var direction = (ListSortDirection)param.GetType().GetProperty("Direction").GetValue(param);
                this.Sort(propertyName, direction);
            }
        }

        private void Sort(string propertyName, ListSortDirection direction) {
            if (!string.IsNullOrWhiteSpace(propertyName)) {
                if (direction == ListSortDirection.Ascending) {
                    var sortLst = this.RoomRequestLst.Where(item => item.RowId > 0).OrderBy(item => item.GetType().GetProperty(propertyName).GetValue(item) as IComparable).ToArray();

                    this.RoomRequestLst.Remove(item => item.RowId > 0);
                    this.RoomRequestLst.AddRange(sortLst);
                } else {
                    var sortLst = this.RoomRequestLst.Where(item => item.RowId > 0).OrderByDescending(item => item.GetType().GetProperty(propertyName).GetValue(item) as IComparable).ToArray();

                    this.RoomRequestLst.Remove(item => item.RowId > 0);
                    this.RoomRequestLst.AddRange(sortLst);
                }
            }
        }
        #endregion

        #region Load Data
        private void LoadData(long roomReqRid) {
            var roomRequest = this.RoomRequestLst.FirstOrDefault(item => item.RowId == roomReqRid);
            if (roomRequest != null) {
                this.LoadData(roomRequest, roomReqRid);
            }
        }

        private async void LoadData(RoomRequestModel<RoomResponseViewModel> roomRequest, long pDeptRequestRid, char? pActionType = null) {
            var _rp = await Task.Factory.StartNew(() => this.LoadDeptRequestRoomByRowId(pDeptRequestRid));
            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    this.ConvertToRoomRequestModel(ref roomRequest, _rp.wLst.First());

                    // 如果是 Add, 自動打開Response，否則保存原來的狀態
                    if (pActionType == 'I') {
                        roomRequest.IsExpanded = true;
                        EnterRoom(new[] { roomRequest });
                    }
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, string.Format("{0} {1}", "Get Dept Request Room", _rp.msg));
            }
        }

        private GetDeptRequestRoomByRowIdRp LoadDeptRequestRoomByRowId(long pDeptRequestRid) {
            try {
                var _rp = new GetDeptRequestRoomByRowIdRp();
                if (pDeptRequestRid > 0) {
                    var _rt = new GetDeptRequestRoomByRowIdRt {
                        pRowId = pDeptRequestRid,
                        bIp = LoginInfo.wCurrentIp
                    };

                    return this.__repositoty.GetDeptRequestRoomByRowId(_rt);
                }

                return _rp;
            } catch (Exception e) {
                return new GetDeptRequestRoomByRowIdRp { msg = e.Message };
            }
        }

        public void LoadData() {
            string[] filter = null;
            var reqNoFilter = this.FilterLst.First(item => item.Name == "RequestNo");
            if (!string.IsNullOrWhiteSpace(reqNoFilter.Text)) {
                filter = new[] { reqNoFilter.ToString() };
            } else {
                filter = this.FilterLst.Select(item => item.ToString()).ToArray();
            }

            this.LoadData(filter);
        }

        private void LoadData(string[] filters) {
            List<Option> _agentIdentityLst = null;
            ObservableCollection<Option> _statusLst = null;
            ObservableCollection<Option> _hotelLst = null;
            ObservableCollection<Option> _hotelRoomLst = null;
            ObservableCollection<Option> _deptLst = null;
            ObservableCollection<Option> _eventLst = null;
            GetDeptRequestRoomLstRp _rp = null;

            this.IsBusy = true;

            this.__bgWorker?.CancelAsync();
            this.__bgWorker = BgWorker.DoWork(
                () => Parallel.Invoke(
                        () => _statusLst = this.__isInitial ? this.LoadStatusData() : null,
                        () => _hotelLst = this.__isInitial ? this.LoadHotelData() : null,
                        () => _hotelRoomLst = this.__isInitial ? this.LoadHotelRoomData() : null,
                        () => _agentIdentityLst = this.__isInitial ? this.LoadAgentIdentityData() : null,
                        () => _deptLst = this.__isInitial ? this.LoadDeptData() : null,
                        () => _eventLst = this.__isInitial ? this.LoadEventData() : null,
                        () => _rp = this.LoadDeptRequestRoom(this.PageVM.PageNum, this.PageVM.PageSize, filters)
                    ),
                () => {
                    this.LoadStatusDataCallback(_statusLst, this.__isInitial);
                    this.LoadAgentIdentityDataCallback(_agentIdentityLst, this.__isInitial);
                    this.LoadDeptDataCallback(_deptLst, this.__isInitial);
                    this.LoadEventDataCallback(_eventLst, this.__isInitial);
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
            return Helper.OptionLst.HotelLst.Get(includeAllHotel: false);
        }

        private ObservableCollection<Option> LoadStatusData() {
            return RequestRoomStatusLst.Get();
        }

        private void LoadStatusDataCallback(ObservableCollection<Option> statusLst, bool shouldUpdateLst = false) {
            if (shouldUpdateLst) {
                this.StatusLst.Clear();

                if (statusLst?.Any() == true) {
                    this.StatusLst.AddRange(statusLst);
                }

                var filter = this.FilterLst.FirstOrDefault(item => item.Name == "RequestSatus");
                // filter的狀態需要加一個全部
                if (filter != null) {
                    var list = new ObservableCollection<Option>(statusLst.Select(item => new Option { Key = item.Key, Title = item.Title }));
                    list.Insert(0, new Option { Key = string.Empty, Title = string.Empty });
                    filter.ItemLst = list;
                }
            }
        }

        private ObservableCollection<Option> LoadHotelRoomData() {
            return HotelRoomLst.Get();
        }

        private List<Option> LoadAgentIdentityData() {
            return AgentIdentityDtlLst.Options;
        }

        private void LoadAgentIdentityDataCallback(IEnumerable<Option> agentIdentityLst, bool shouldUpdateLst = false) {
            if (shouldUpdateLst) {
                this.AgentIdentityLst.Clear();
                this.AgentIdentityLst.AddRange(agentIdentityLst.Select(item => new Option { Key = item.Key, Title = item.Title, Color = new SolidColorBrush((Color)ColorConverter.ConvertFromString(item.wDescr)) }));
            }
        }

        private ObservableCollection<Option> LoadDeptData() {
            var _deptLst = RequestRoomDeptLst.Get();

            this.LoadDeptStaffData(_deptLst?.Select(item => item.Key));

            return _deptLst;
        }

        public void LoadDeptDataCallback(ObservableCollection<Option> deptLst, bool shouldUpdateLst = false) {
            if (shouldUpdateLst) {
                this.DeptFollowedLst.Clear();
                this.DeptFollowedLst.AddRange(deptLst);
            }
        }

        private void LoadDeptStaffData(IEnumerable<string> deptLst) {
            if (deptLst?.Any() == true) {
                Parallel.Invoke(deptLst.Select(deptCd => new Action(() => CRM.Share.Global.OptionLst.UserLst.GetUsers_ByDept(deptCd, "ACTIVE", LoginInfo.wUsrSysLang))).ToArray());
            }
        }

        private ObservableCollection<Option> LoadEventData() {
            var _lst = new ObservableCollection<Option> { new Option { Key = "0", Title = Lang.txtNormalTitle } };

            var _rt = new GetEventCalendarSummaryRt {
                pDeptCd = this.__deptCd,
                pStartDate = null,
                pEndDate = null,
                pType = "MD",
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = this.__repositoty.GetEventCalendarSummary(_rt);
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                _lst.AddRange(_rp.wLst.Select(item => new Option {
                    Key = item.RowID.ToString(),
                    Title = item.wName,
                    wDescr = $"wStartDate={item.wStartDate}&wEndDate={item.wEndDate}"
                }));

                this.__eventLst.Clear();
                this.__eventLst.AddRange(_rp.wLst);
            }

            return _lst;
        }

        private void LoadEventDataCallback(ObservableCollection<Option> eventLst, bool shouldUpdateLst = false) {
            if (shouldUpdateLst) {
                // 事件時間中Calendar等有關聯，需要特別處理
                var eventFilter = this.FilterLst.First(item => item.Name == "Event");
                eventFilter.ItemLst = eventLst;
                eventFilter.PropertyChanged += (sender, e) => {
                    if (e.PropertyName == nameof(eventFilter.SelectedItem)) {
                        if (eventFilter.SelectedItem == null)
                            eventFilter.SelectedItem = eventLst.FirstOrDefault();
                        else
                            this.SetEvent(eventFilter.SelectedItem);
                    }
                };
                eventFilter.SelectedItem = eventLst.FirstOrDefault();
            }
        }

        private GetDeptRequestRoomLstRp LoadDeptRequestRoom(int pPageNum, int pPageSize, string[] filters) {
            try {
                string pFilterXML = $"<Filter pDeptCd=\"{this.__deptCd}\" {string.Join(" ", filters?.Where(filter => !string.IsNullOrWhiteSpace(filter)))} />";
                var _rt = new GetDeptRequestRoomLstRt {
                    pFilterXML = pFilterXML,
                    bPageNum = pPageNum > 0 ? pPageNum : 1,
                    bPageSize = pPageSize > 0 ? pPageSize : 15,
                    bIp = LoginInfo.wCurrentIp
                };

                return this.__repositoty.GetDeptRequestRoomLst(_rt);
            } catch (Exception e) {
                return new GetDeptRequestRoomLstRp { msg = e.Message };
            }
        }

        private void LoadDeptRequestRoomCallback(GetDeptRequestRoomLstRp rp) {
            if (rp != null) {
                if (rp.msg == "OK") {
                    //foreach (var item in RoomRequestLst) {
                    //    __xmpp.ExitRoom(XMPPHelper.RoomId_Prefix + item.RequestNo);
                    //}
                    this.RoomRequestLst.Clear();

                    if (rp.wLst?.Length > 0) {
                        var list = rp.wLst.Select(result => this.ConvertToRoomRequestModel(result)).Where(item => item.RowId > 0);
                        this.RoomRequestLst.AddRange(list);

                        EnterRoom(this.RoomRequestLst);
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, string.Format("{0} {1}", "Get Dept Request Room Lst", rp.msg));
                }
            }
        }

        private async void EnterRoom(IEnumerable<RoomRequestModel<RoomResponseViewModel>> list) {
            //var dept_crm = SysInfo.Department
            //                .Where(x => (x.wUserLineGrp ?? string.Empty) == LoginInfo.wLineGrp && x.wIsRealDept == 'Y' && x.wCode?.ToUpper() == LoginInfo.wDept?.ToUpper())
            //                .Select(x => x.wDeptCode_CRM).FirstOrDefault();
            var query = list.Select(x => new { RowId = x.RowId, RequestNo = x.RequestNo }).ToList();
            foreach (var item in query) {
                var roomid = XMPPHelper.RoomId_Prefix + item.RequestNo;
                await Task.Factory.StartNew(() => {
                    var model = list.Where(x => x.RowId == item.RowId).FirstOrDefault();
                    if (model != null) {
                        //var dept = (String.IsNullOrWhiteSpace(dept_crm) ? LoginInfo.wDept?.ToUpper() : dept_crm);
                        model.RoomResponse.UnreadMessageCount = (ulong)__xmpp.GetUnreadMessageCount(item.RowId, LoginInfo.wUserRid ?? 0, item.RequestNo, LoginInfo.wUserId, __deptCd_CRM);
                        __xmpp.EnterRoom(__deptCd_CRM + "_" + LoginInfo.wUserId + "_" + LoginInfo.wCName, roomid);
                    }
                });
            }
        }
        #endregion

        private void SetPage(GetDeptRequestRoomLstRp rp) {
            if (rp?.wLst?.Length > 0) {
                this.PageVM.TotalRecord = rp.wLst.First().wRecordCount ?? 0;
            } else {
                this.PageVM.TotalRecord = 0;
                this.PageVM.PageNum = 0;
            }
        }

        private SetDeptRequsetRoomRp SaveDeptRequestRoom(RoomRequestModel<RoomResponseViewModel> pRoomRequest, char pActionType) {
            try {
                var _rt = new SetDeptRequsetRoomRt {
                    pReturnResultSet = 'Y',
                    bActionType = pActionType,
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp,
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
                wStartDate = pRoomRequest.CheckInDate.GetValueOrDefault(),
                wEndDate = pRoomRequest.CheckOutDate.GetValueOrDefault(),
                wRemark = pRoomRequest.Remark,
                wRequestDepartment = pActionType == 'I' ? this.__deptCd : pRoomRequest.RequestDeptCd,
                wRequestNo = pActionType == 'I' ? "" : pRoomRequest.RequestNo,
                wRespFlag = 'Y',
                wDeptFollowedCode = pRoomRequest.DeptFollowedCd,
                wStaffFollowedRid = pRoomRequest.StaffFollowedRid.GetValueOrDefault(0),
                wStatus = pActionType == 'I' ? "A" : pRoomRequest.Status,
                wCrtBy = pActionType == 'I' ? this.UpdateUserRid.GetValueOrDefault(0) : pRoomRequest.CrtByRid,
                wCrtDt = pActionType == 'I' ? DateTime.Now : pRoomRequest.CrtDt,
                wUpdBy = this.UpdateUserRid.GetValueOrDefault(0),
                wUpdDt = DateTime.Now,
                wEventRid = pRoomRequest.EventRid
            };
        }

        private RoomRequestModel<RoomResponseViewModel> ConvertToRoomRequestModel(GetDeptRequestRoomLstResult pResult) {
            var _roomReq = new RoomRequestModel<RoomResponseViewModel>(pResult.wRequestDepartment, pResult.wEventRid);

            if (pResult != null) {
                _roomReq.RowId = pResult.RowID;
                _roomReq.AgentCodeIn = pResult.wAgentCodeIn;
                _roomReq.AgentCode_Display = pResult.wAgentCode_Display;
                _roomReq.AgentCName = pResult.wAgentCode_Name;
                _roomReq.AgentIdentity = pResult.wAgentIdentity;
                _roomReq.RequestNo = pResult.wRequestNo;
                _roomReq.HotelRid = pResult.wHotelRid;
                _roomReq.RoomTypeRid = pResult.wRoomRid;
                _roomReq.BigBedRoomAmt = pResult.wBigBedCount;
                _roomReq.DoubleBedRoomAmt = pResult.wTwinBedCount;
                _roomReq.SuiteRoomAmt = pResult.wSetRoomCount;
                _roomReq.CheckInDate = pResult.wStartDate;
                _roomReq.CheckOutDate = pResult.wEndDate;
                _roomReq.DeptFollowedCd = pResult.wDeptFollowedCode;
                _roomReq.StaffFollowedRid = pResult.wStaffFollowedRid;
                _roomReq.FollowedStaffTel = pResult.wStaffFollowedTel;
                _roomReq.FollowedStaffTelExt = pResult.wStaffFollowedTelExt;
                _roomReq.FollowedStaffTelCountryCd = pResult.wStaffFollowedTelCountryCd;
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
                _roomReq.RequestRoomAmt = pResult.wRequestRoomAmt;
                _roomReq.CompletedRoomAmt = pResult.wCompleteRoomAmt;
                _roomReq.ApprovedRoomAmt = pResult.wApprovedRoomAmt;
                _roomReq.IsEditabled = string.Compare(pResult.wIsBookingExpired, "Y", true) != 0;
            }

            return _roomReq;
        }

        private void ConvertToRoomRequestModel(ref RoomRequestModel<RoomResponseViewModel> pRoomReq, GetDeptRequestRoomByRowIdResult pResult) {
            if (pResult != null) {
                if (pRoomReq == null)
                    pRoomReq = new RoomRequestModel<RoomResponseViewModel>(pResult.wRequestDepartment, pResult.wEventRid);

                pRoomReq.RowId = pResult.RowID;
                pRoomReq.AgentCodeIn = pResult.wAgentCodeIn;
                pRoomReq.AgentCode_Display = pResult.wAgentCode_Display;
                pRoomReq.AgentCName = pResult.wAgentCode_Name;
                pRoomReq.AgentIdentity = pResult.wAgentIdentity;
                pRoomReq.RequestNo = pResult.wRequestNo;
                pRoomReq.HotelRid = pResult.wHotelRid;
                pRoomReq.RoomTypeRid = pResult.wRoomRid;
                pRoomReq.BigBedRoomAmt = pResult.wBigBedCount;
                pRoomReq.DoubleBedRoomAmt = pResult.wTwinBedCount;
                pRoomReq.SuiteRoomAmt = pResult.wSetRoomCount;
                pRoomReq.CheckInDate = pResult.wStartDate;
                pRoomReq.CheckOutDate = pResult.wEndDate;
                pRoomReq.DeptFollowedCd = pResult.wDeptFollowedCode;
                pRoomReq.StaffFollowedRid = pResult.wStaffFollowedRid;
                pRoomReq.FollowedStaffTel = pResult.wStaffFollowedTel;
                pRoomReq.FollowedStaffTelExt = pResult.wStaffFollowedTelExt;
                pRoomReq.FollowedStaffTelCountryCd = pResult.wStaffFollowedTelCountryCd;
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
                pRoomReq.RequestRoomAmt = pResult.wRequestRoomAmt;
                pRoomReq.CompletedRoomAmt = pResult.wCompleteRoomAmt;
                pRoomReq.ApprovedRoomAmt = pResult.wApprovedRoomAmt;
                pRoomReq.IsEditabled = string.Compare(pResult.wIsBookingExpired, "Y", true) != 0;
            }
        }
    }
}
