using CRM.Booking.BookingService;
using CRM.Booking.Helper.OptionLst;
using CRM.Booking.ViewModel.DeptRequestRoom;
using GalaSoft.MvvmLight.Messaging;
using Newtonsoft.Json;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;

namespace CRM.Booking.ViewModels {
    public sealed class DeptRequestRoomViewModel : DeptRoomBase {
        private bool __isSelectCalendarManual = true;
        private bool __isSignalRBusy = false;

        private CalendarViewModel __calendarVM;
        public CalendarViewModel CalendarVM {
            get {
                if (__calendarVM == null) {
                    __calendarVM = new CalendarViewModel();
                    __calendarVM.PropertyChanged += (sender, e) => {
                        switch (e.PropertyName) {
                            case nameof(__calendarVM.SelectedDate): // 2019-03-18：OP#25886
                                this.RoomRequestSummaryVM.SelectedDate = __calendarVM.SelectedDate;
                                break;
                            case nameof(__calendarVM.CalendarDateLst):
                                this.LoadDeptRoomSummary(null, null, __calendarVM.GetCalendarSummaryRt(), null);
                                break;
                        }
                    };
                }

                return __calendarVM;
            }
        }

        private WeekCalendarViewModel __weekCalendarVM;
        public WeekCalendarViewModel WeekCalendarVM {
            get {
                if (__weekCalendarVM == null) {
                    __weekCalendarVM = new WeekCalendarViewModel();
                    __weekCalendarVM.PropertyChanged += (sender, e) => {
                        switch (e.PropertyName) {
                            case "LoadWeekCalendarSummary":
                                this.LoadDeptRoomSummary(null, null, null, __weekCalendarVM.GetWeekCalendarSummaryRt());
                                break;
                        }
                    };
                }

                return __weekCalendarVM;
            }
        }

        private RoomRequestSummaryViewModel __roomRequestSummaryVM;
        public RoomRequestSummaryViewModel RoomRequestSummaryVM {
            get {
                if (__roomRequestSummaryVM == null) {
                    __roomRequestSummaryVM = new RoomRequestSummaryViewModel();
                    __roomRequestSummaryVM.PropertyChanged += (sender, e) => {
                        switch (e.PropertyName) {
                            case nameof(__roomRequestSummaryVM.PageVM.PageNum):
                                this.LoadDeptRoomSummary(null, __roomRequestSummaryVM.GetSummaryLstRt(), null, null);
                                break;
                            // SelectedRegion、SelectedHotelType通過SelectedHotel更新Calendar數據
                            case nameof(__roomRequestSummaryVM.SelectedRegion):
                                this.CalendarVM.SelectedRegion = __roomRequestSummaryVM.SelectedRegion;
                                break;
                            case nameof(__roomRequestSummaryVM.SelectedHotelType):
                                this.CalendarVM.SelectedHotelType = __roomRequestSummaryVM.SelectedHotelType;
                                break;
                            case nameof(__roomRequestSummaryVM.SelectedHotel):
                                this.CalendarVM.SelectedHotel = __roomRequestSummaryVM.SelectedHotel;
                                this.LoadDeptRoomSummary(null, this.IsLoaded ? __roomRequestSummaryVM.GetSummaryLstRt() : null, this.IsLoaded ? this.CalendarVM.GetCalendarSummaryRt() : null, null);
                                break;
                            case nameof(__roomRequestSummaryVM.SelectedRoomReqSummary):
                                var hotel = new Option { KeyID = __roomRequestSummaryVM.SelectedRoomReqSummary?.HotelRid, Title = __roomRequestSummaryVM.SelectedRoomReqSummary?.HotelName };
                                var room = new Option { KeyID = __roomRequestSummaryVM.SelectedRoomReqSummary?.RoomRid, Title = __roomRequestSummaryVM.SelectedRoomReqSummary?.RoomName };

                                this.CalendarVM.SelectedHotel = __roomRequestSummaryVM.SelectedRoomReqSummary == null ? __roomRequestSummaryVM.SelectedHotel : hotel;
                                this.CalendarVM.SelectedRoom = __roomRequestSummaryVM.SelectedRoomReqSummary?.RoomRid > 0 ? room : null;

                                this.LoadDeptRoomSummary(null, null, this.CalendarVM.GetCalendarSummaryRt(), null);
                                break;
                        }
                    };
                }

                return __roomRequestSummaryVM;
            }
        }

        private RoomRequestViewModel __roomRequestVM;
        public RoomRequestViewModel RoomRequestVM {
            get {
                if (__roomRequestVM == null) {
                    __roomRequestVM = new RoomRequestViewModel();
                    __roomRequestVM.PropertyChanged += (sender, e) => {
                        switch (e.PropertyName) {
                            // 事件是實時同步的，不需要立刻Load數據，等SelectedDate Changed再Load
                            case nameof(__roomRequestVM.SelectedEventRid):
                                this.CalendarVM.SelectedEventRid = __roomRequestVM.SelectedEventRid;
                                this.WeekCalendarVM.SelectedEventRid = __roomRequestVM.SelectedEventRid;
                                this.RoomRequestSummaryVM.SelectedEventRid = __roomRequestVM.SelectedEventRid;
                                break;
                            // 2019-03-18：OP#25886
                            case nameof(__roomRequestVM.SelectedDate):
                                if (__roomRequestVM.SelectedEventRid > 0) {
                                    this.CalendarVM.SelectedYearMonth = __roomRequestVM.SelectedDate;
                                    this.WeekCalendarVM.SetRequestDate(__roomRequestVM.SelectedDate);
                                    this.RoomRequestSummaryVM.SelectedDate = __roomRequestVM.SelectedDate;
                                }
                                break;
                        }
                    };
                }

                return __roomRequestVM;
            }
        }

        // 需求部门
        private ReadOnlyCollection<Option> __deptLst;
        public ReadOnlyCollection<Option> DeptLst {
            get { return __deptLst ?? (__deptLst = DeptRoomOptions.GetRequestDeptLst()); }
        }

        // 訂房部門
        private Option __selectedDept;
        public Option SelectedDept {
            get { return __selectedDept; }
            set {
                if (this.SetValue(ref __selectedDept, value) && value != null) {
                    // 2019-03-06
                    this.FunctionCd = wFunctionCd = $"DEPTREQUESTROOM_{value.Key}";

                    // 是否顯房額/日曆
                    this.IsCalendarVisible = LoginInfo.RoleFunctionList.Any(item => item.wFunctionCd == wFunctionCd && item.wActionType == "SHOWCALENDAR");
                    // 是否顯示酒店房數列表
                    this.IsWeekCalendarVisible = LoginInfo.RoleFunctionList.Any(item => item.wFunctionCd == wFunctionCd && item.wActionType == "SHOWEEKCALENDAR");
                    // 是否顯示訂房備註
                    this.IsDeptRoomLogVisible = LoginInfo.RoleFunctionList.Any(item => item.wFunctionCd == wFunctionCd && item.wActionType == "SHOWDEPTROOMLOG");
                    // 是否顯示分配率
                    this.IsFollowSummaryVisible = LoginInfo.RoleFunctionList.Any(item => item.wFunctionCd == wFunctionCd && item.wActionType == "FOLLOWSUMMARY");
                    // 是否显示每日房间配置跳转
                    this.IsRoomAllotmentLinkVisible = LoginInfo.RoleFunctionList.Any(item => item.wFunctionCd == wFunctionCd && item.wActionType == "ROOMALLOTMENT");
                    // 是否顯示Action Log
                    this.IsActionLogVisible = LoginInfo.RoleFunctionList.Any(item => item.wFunctionCd == wFunctionCd && item.wActionType == "SHOWACTIONLOG");
                    // 是否顯示服務備註
                    this.IsServiceRemarkVisible = LoginInfo.RoleFunctionList.Any(item => item.wFunctionCd == "DEPTREQUESTROOM_ROOM" && item.wActionType == "SERVICEREMARK");
                    // 日曆圖表下拉列表是否可見
                    this.CalendarViewLst.Where(item => item.Key == "Calendar").Foreach(item => item.IsEnabled = this.IsCalendarVisible);
                    // 房數列表、總額列表下拉列表是否可見
                    this.CalendarViewLst.Where(item => item.Key == "Hotel" || item.Key == "HotelRoom").Foreach(item => item.IsEnabled = this.IsWeekCalendarVisible);
                    // 如果房數列表可見默認顯示，否則顯示日曆圖表
                    this.__isSelectCalendarManual = false;
                    this.SelectedCalendarView = this.IsWeekCalendarVisible ? (this.CalendarViewLst.FirstOrDefault(item => item.IsEnabled && item.Key == this.SelectedCalendarView)?.Key).IsNull("HotelRoom") : (this.IsCalendarVisible ? "Calendar" : string.Empty);
                    this.__isSelectCalendarManual = true;
                    // 刷新匯出報表權限
                    this.Set_CommandEnable(CommandLst.ExportCommand, false, false);

                    this.DeptCd = value.Key;
                }
            }
        }

        #region CONSTRUCTOR
        public DeptRequestRoomViewModel() {
            base.Cleanup();
            // 選擇默認登錄部門
            this.SelectedDept = DeptLst.FirstOrDefault(item => item.Key == LoginInfo.wDept?.ToUpper()) ?? DeptLst.FirstOrDefault();

            // 選擇不同的日曆
            this.PropertyChanged += (sender, e) => {
                switch (e.PropertyName) {
                    case nameof(this.SelectedCalendarView):
                        if (this.__isSelectCalendarManual) { // 自動切換日曆，通過DeptCd Change Update Data
                            this.LoadDeptRoomSummary(null, this.RoomRequestSummaryVM.GetSummaryLstRt(), this.CalendarVM.GetCalendarSummaryRt(), this.WeekCalendarVM.GetWeekCalendarSummaryRt());
                        }
                        break;
                    case nameof(this.DeptCd):
                        this.RoomRequestSummaryVM.Reset();
                        this.RoomRequestVM.Reset();
                        this.LoadDeptRoomSummary(this.RoomRequestVM.GetSummaryRt(), this.RoomRequestSummaryVM.GetSummaryLstRt(), this.CalendarVM.GetCalendarSummaryRt(), this.WeekCalendarVM.GetWeekCalendarSummaryRt());
                        break;
                }
            };
        }
        #endregion

        #region OVERRIDE
        public override void Run_ExportCommand() {
            this.ExportRpt();
        }

        private async void ExportRpt() {
            this.IsBusy = true;
            await this.RoomRequestVM.ExportRpt(this.SelectedDept.Title);
            this.IsBusy = false;
        }
        #endregion

        #region EVENTS
        public async void OnLoaded(object sender, RoutedEventArgs e) {
            this.IsBusy = true;

            await Task.Run(() => DeptRoomOptions.Get(true));

            this.CalendarVM.OnLoaded(sender, e);
            this.WeekCalendarVM.OnLoaded(sender, e);
            await this.RoomRequestSummaryVM.OnLoaded(sender, e);
            this.RoomRequestVM.OnLoaded(sender, e);

            this.RegisterMessenger();

            this.LoadDeptRoomSummary(this.RoomRequestVM.GetSummaryRt(), this.RoomRequestSummaryVM.GetSummaryLstRt(), this.CalendarVM.GetCalendarSummaryRt(), this.WeekCalendarVM.GetWeekCalendarSummaryRt());

            base.OnLoaded();

            this.IsBusy = false;
        }

        public void OnUnloaded(object sender, RoutedEventArgs e) {
            this.UnRegisterMessenger();

            this.CalendarVM.OnUnloaded(sender, e);
            this.WeekCalendarVM.OnUnloaded(sender, e);
            this.RoomRequestSummaryVM.OnUnloaded(sender, e);
            this.RoomRequestVM.OnUnloaded(sender, e);

            base.OnUnloaded();
        }

        public void RefreshDataButton_Click(object sender, RoutedEventArgs e) {
            this.RoomRequestVM.LoadData();

            this.LoadDeptRoomSummary(this.RoomRequestVM.GetSummaryRt(), this.RoomRequestSummaryVM.GetSummaryLstRt(), this.CalendarVM.GetCalendarSummaryRt(), this.WeekCalendarVM.GetWeekCalendarSummaryRt());
        }
        #endregion

        #region MESSAGE
        private void RegisterMessenger() {
            this.UnRegisterMessenger();

            this.RegisterSaveMessenger();
            this.RegisterSignalRMessenger();
        }

        private void UnRegisterMessenger() {
            Messenger.Default.Unregister(typeof(DeptRequestRoomViewModel));
        }

        #region SAVE MESSAGE
        private void RegisterSaveMessenger() {
            Messenger.Default.Register<string>(typeof(DeptRequestRoomViewModel), typeof(RoomRequestViewModel), this.OnRecievedDeptRoomMessage);
            Messenger.Default.Register<string>(typeof(DeptRequestRoomViewModel), typeof(RoomResponseViewModel), this.OnRecievedDeptRoomMessage);
            Messenger.Default.Register<long>(typeof(DeptRequestRoomViewModel), typeof(RoomResponseViewModel), this.OnRecievedRoomResponseMessage);
            Messenger.Default.Register<string>(typeof(DeptRequestRoomViewModel), typeof(DeptReqRoomLogViewModel), this.OnRecievedDeptRoomLogMessage);
        }

        private void OnRecievedDeptRoomMessage(string message) {
            switch (message) {
                case "Saved_Command":
                    // 如果SignalR連接上，由SignalR推送Update數據
                    if (!SysInfo.SignalRConnected) {
                        this.LoadDeptRoomSummary(this.RoomRequestVM.GetSummaryRt(), this.RoomRequestSummaryVM.GetSummaryLstRt(), this.CalendarVM.GetCalendarSummaryRt(), this.WeekCalendarVM.GetWeekCalendarSummaryRt());
                    }
                    break;
            }
        }

        private void OnRecievedRoomResponseMessage(long roomReqRid) {
            // 如果SignalR連接上，由SignalR推送Update數據
            if (!SysInfo.SignalRConnected) {
                this.RoomRequestVM.LoadData(roomReqRid, false);
            }
        }

        private void OnRecievedDeptRoomLogMessage(string rquestNo) {
            this.RoomRequestVM.LoadData(rquestNo);
        }
        #endregion

        #region SignalR Message
        public void RegisterSignalRMessenger() {
            Messenger.Default.Register<Tuple<string, string>>(typeof(DeptRequestRoomViewModel), "CRM", OnDeptRoomDataChanged);
        }

        private void OnDeptRoomDataChanged(Tuple<string, string> message) {
            if (message != null) {
                var _queryName = message.Item1;
                var _changedData = message.Item2;

                if (!string.IsNullOrWhiteSpace(_changedData)) {
                    try {
                        switch (_queryName) {
                            case "AllotmentHotelDaily": {
                                    var _dateLst = JsonConvert.DeserializeObject<DateTime[]>(_changedData);
                                    this.UpdateCalendarAndSummary(_dateLst);
                                }
                                break;
                            case "DeptRespRoom": {
                                    var _repLst = JsonConvert.DeserializeObject<List<GetDeptResponseRoomLstResult>>(_changedData);
                                    var _dateLst = _repLst.Select(item => this.SplitDaily(item.wStartDate, item.wEndDate)).SelectMany(dateLst => dateLst, (dateLst, date) => date).Distinct().ToArray();
                                    this.UpdateCalendarAndSummary(_dateLst);
                                    this.UpdateRoomRequest(_repLst.Select(item => item.wDeptReqRoomRid).ToArray());
                                }
                                break;
                        }
                    } catch { }
                }
            }
        }

        private void UpdateCalendarAndSummary(DateTime[] pChangeDateLst) {
            if (pChangeDateLst?.Length > 0 && !this.__isSignalRBusy) {
                Application.Current.Dispatcher.Invoke(() => {
                    this.LoadDeptRoomSummary(this.RoomRequestVM.GetSummaryRt(), this.RoomRequestSummaryVM.GetSummaryLstRt(pChangeDateLst), this.CalendarVM.GetCalendarSummaryRt(pChangeDateLst), this.WeekCalendarVM.GetWeekCalendarSummaryRt(pChangeDateLst));
                });
            }
        }

        private void UpdateRoomRequest(long[] pDeptReqRoomRidLst) {
            if (pDeptReqRoomRidLst?.Length > 0) {
                Application.Current.Dispatcher.Invoke(() => {
                    pDeptReqRoomRidLst.Where(id => id > 0).Distinct().Foreach(rowid => this.RoomRequestVM.LoadData(rowid, true));
                });
            }
        }

        // 把日期段轉換成日期數組
        private List<DateTime> SplitDaily(DateTime pStartDate, DateTime pEndDate) {
            pStartDate = pStartDate.Date;
            pEndDate = pEndDate.Date;

            var _lst = new List<DateTime>();
            while (pStartDate <= pEndDate) {
                _lst.Add(pStartDate);
                pStartDate = pStartDate.AddDays(1);
            }

            return _lst;
        }
        #endregion
        #endregion

        private async void LoadDeptRoomSummary(GetDeptReqRoomSummaryRt pSummaryRt, GetDeptRoomRequestSummaryLstRt pSummaryLstRt, GetDeptRoomCalendarSummaryRt pCalendarSummaryRt, GetDeptRoomWeekCalendarSummaryRt pWeekSummaryRt) {
            try {
                this.__isSignalRBusy = true;

                if (pSummaryRt != null || pSummaryLstRt != null || pCalendarSummaryRt != null || pWeekSummaryRt != null) {
                    this.CalendarVM.IsBusy = pCalendarSummaryRt != null && !this.IsBusy;
                    this.WeekCalendarVM.IsBusy = pWeekSummaryRt != null && !this.IsBusy;
                    this.RoomRequestSummaryVM.IsBusy = pSummaryLstRt != null && !this.IsBusy;

                    var _rt = new GetDeptRoomSummaryRt {
                        pSummaryRt = pSummaryRt,
                        pSummaryLstRt = pSummaryLstRt,
                        pCalendarSummaryRt = pCalendarSummaryRt,
                        pWeekSummaryRt = pWeekSummaryRt,
                        pIp = LoginInfo.wCurrentIp
                    };

                    var _rp = await Task.Run(() => Repository.GetDeptRoomSummary(_rt));

                    this.CalendarVM.LoadCalendarSummaryCallback(_rp?.CalendarSummaryRp);
                    this.WeekCalendarVM.LoadWeekCalendarSummaryCallback(_rp?.WeekSummaryRp);
                    this.RoomRequestSummaryVM.LoadSummaryLstCallback(_rp?.SummaryLstRp);
                    this.RoomRequestVM.LoadDeptReqRoomSummaryCallback(_rp?.SummaryRp);
                }
            } catch {

            } finally {
                this.__isSignalRBusy = false;
                this.CalendarVM.IsBusy = false;
                this.WeekCalendarVM.IsBusy = false;
                this.RoomRequestSummaryVM.IsBusy = false;
            }
        }
    }
}
