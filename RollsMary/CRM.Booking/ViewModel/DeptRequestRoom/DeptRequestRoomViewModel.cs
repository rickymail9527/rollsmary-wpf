using CRM.Booking.BookingService;
using CRM.Booking.Helper.OptionLst;
using CRM.Booking.ViewModel.DeptRequestRoom;
using GalaSoft.MvvmLight.Messaging;
using Newtonsoft.Json;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;

namespace CRM.Booking.ViewModels {
    public class DeptRequestRoomViewModel : DeptRoomBase {
        private CalendarViewModel __calendarVM;
        public CalendarViewModel CalendarVM {
            get {
                if (__calendarVM == null) {
                    __calendarVM = new CalendarViewModel();
                    __calendarVM.PropertyChanged += (sender, e) => {
                        switch (e.PropertyName) {
                            case nameof(__calendarVM.SelectedDate):
                                // 2019-03-18：OP#25886
                                //this.RoomRequestVM.SetCheckInDate(__calendarVM.SelectedDate ?? DateTime.Now);
                                this.RoomRequestSummaryVM.SetRequestDate(__calendarVM.SelectedDate);
                                break;
                            case nameof(__calendarVM.IsBusy):
                                this.SetBusy();
                                break;
                            default:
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
                            // 2019-03-18：OP#25886
                            //case nameof(__weekCalendarVM.SelectedDate):
                            // this.RoomRequestVM.SetCheckInDate(__weekCalendarVM.SelectedDate);
                            // this.RoomRequestSummaryVM.SetRequestDate(__weekCalendarVM.SelectedDate);
                            //break;
                            // case nameof(__weekCalendarVM.SelectedHotelRid):
                            // this.RoomRequestVM.SetHotel(__weekCalendarVM.SelectedHotelRid);
                            //break;
                            case nameof(__weekCalendarVM.IsBusy):
                                this.SetBusy();
                                break;
                            default:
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
                            // SelectedRegion、SelectedHotelType通過SelectedHotel更新Calendar數據
                            case nameof(__roomRequestSummaryVM.SelectedRegion):
                                this.CalendarVM.SelectedRegigon = __roomRequestSummaryVM.SelectedRegion;
                                break;
                            case nameof(__roomRequestSummaryVM.SelectedHotelType):
                                this.CalendarVM.SelectedHotelType = __roomRequestSummaryVM.SelectedHotelType;
                                break;
                            case nameof(__roomRequestSummaryVM.SelectedHotel):
                                this.CalendarVM.SetRequestHotelRoom(__roomRequestSummaryVM.SelectedHotel, null);
                                break;
                            case nameof(__roomRequestSummaryVM.SelectedRoomReqSummary):
                                var hotel = new Option { KeyID = __roomRequestSummaryVM.SelectedRoomReqSummary?.HotelRid, Title = __roomRequestSummaryVM.SelectedRoomReqSummary?.HotelName };
                                var room = new Option { KeyID = __roomRequestSummaryVM.SelectedRoomReqSummary?.RoomRid, Title = __roomRequestSummaryVM.SelectedRoomReqSummary?.RoomName };
                                this.CalendarVM.SetRequestHotelRoom(__roomRequestSummaryVM.SelectedRoomReqSummary == null ? __roomRequestSummaryVM.SelectedHotel : hotel, __roomRequestSummaryVM.SelectedRoomReqSummary?.RoomRid > 0 ? room : null);
                                break;
                            case nameof(__roomRequestSummaryVM.IsBusy):
                                this.SetBusy();
                                break;
                            default:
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
                                    this.RoomRequestSummaryVM.SetRequestDate(__roomRequestVM.SelectedDate);
                                }
                                break;
                            case nameof(__roomRequestVM.IsBusy):
                                this.SetBusy();
                                break;
                            default:
                                break;
                        }
                    };
                }

                return __roomRequestVM;
            }
        }

        public override bool ShowBusyCtrl {
            get { return base.ShowBusyCtrl; }
            set {
                // 如果整個頁面Load數據，只顯示一個頁面Loading，否則顯示各自模塊的Loading
                base.ShowBusyCtrl = value;
                this.CalendarVM.ShowBusyCtrl = !value;
                this.WeekCalendarVM.ShowBusyCtrl = !value;
                this.RoomRequestSummaryVM.ShowBusyCtrl = !value;
                this.RoomRequestVM.ShowBusyCtrl = !value;
            }
        }

        // 訂房部門
        private Option __selectedDept;
        public Option SelectedDept {
            get { return __selectedDept; }
            set {
                if (this.SetValue(ref __selectedDept, value) && value != null) {
                    var pDeptCd = value.Key;

                    // 2019-03-06
                    this.FunctionCd = wFunctionCd = $"DEPTREQUESTROOM_{pDeptCd}";

                    // 是否顯房額/日曆
                    this.IsCalendarVisible = LoginInfo.RoleFunctionList.Any(item => item.wFunctionCd == this.FunctionCd && item.wActionType == "SHOWCALENDAR");
                    this.IsWeekCalendarVisible = LoginInfo.RoleFunctionList.Any(item => item.wFunctionCd == this.FunctionCd && item.wActionType == "SHOWEEKCALENDAR");
                    //是否顯示分配率
                    this.IsFollowSummaryVisible = LoginInfo.RoleFunctionList.Any(item => item.wFunctionCd == this.FunctionCd && item.wActionType == "FOLLOWSUMMARY");
                    this.IsRoomAllotmentConnectEnable = LoginInfo.RoleFunctionList.Any(item => item.wFunctionCd == this.FunctionCd && item.wActionType == "ROOMALLOTMENT");
                    // 日曆圖表下拉列表是否可見
                    this.CalendarViewLst.Where(item => item.Key == "Calendar").Foreach(item => item.IsEnabled = this.IsCalendarVisible);
                    // 房數列表、總額列表下拉列表是否可見
                    this.CalendarViewLst.Where(item => item.Key == "Hotel" || item.Key == "HotelRoom").Foreach(item => item.IsEnabled = this.IsWeekCalendarVisible);
                    // 如果房數列表可見默認顯示，否則顯示日曆圖表
                    this.SelectedCalendarView = this.IsWeekCalendarVisible ? this.SelectedCalendarView.IsNull("HotelRoom") : "Calendar";
                    //是否顯示Action Log
                    this.IsActionLogVisible = LoginInfo.RoleFunctionList.Any(item => item.wFunctionCd == this.FunctionCd && item.wActionType == "SHOWACTIONLOG");
                    // 刷新匯出報表權限
                    this.Set_CommandEnable(CommandLst.ExportCommand, false, false);

                    this.CalendarVM.SetRequestDepartment(pDeptCd, this.IsCalendarVisible);
                    this.WeekCalendarVM.SetRequestDepartment(pDeptCd, IsWeekCalendarVisible);
                    this.RoomRequestSummaryVM.SetRequestDepartment(pDeptCd, this.IsCalendarVisible);
                    this.RoomRequestVM.SetRequestDepartment(pDeptCd);
                }
            }
        }

        private ReadOnlyCollection<Option> __deptLst;
        public ReadOnlyCollection<Option> DeptLst {
            get { return __deptLst ?? (__deptLst = new ReadOnlyCollection<Option>(RequestRoomDeptLst.Get())); }
        }

        private string __selectedCalendarView;
        public string SelectedCalendarView {
            get { return __selectedCalendarView; }
            set { this.SetValue(ref __selectedCalendarView, value); }
        }

        private ReadOnlyCollection<Option> __calendarViewLst;
        public ReadOnlyCollection<Option> CalendarViewLst {
            get {
                return __calendarViewLst ?? (__calendarViewLst = new ReadOnlyCollection<Option>(
                    new[] {
                        new Option { Key = "Calendar", Title = Lang.txtDeptReqRoomCalandarView },
                        new Option { Key = "HotelRoom", Title = Lang.txtDeptReqRoomHotelRoomView },
                        new Option { Key = "Hotel", Title = Lang.txtDeptReqRoomHotelView}
                    }
                ));
            }
        }

        #region CONSTRUCTOR
        public DeptRequestRoomViewModel() {
            // 選擇默認登錄部門
            this.SelectedDept = DeptLst.FirstOrDefault(item => item.Key == LoginInfo.wDept?.ToUpper()) ?? DeptLst.First();
        }
        #endregion

        #region OVERRIDE
        public override void Cleanup() {
            this.CalendarVM.Cleanup();
            this.WeekCalendarVM.Cleanup();
            this.RoomRequestSummaryVM.Cleanup();
            this.RoomRequestVM.Cleanup();

            base.Cleanup();
        }

        public override void Run_ExportCommand() {
            this.ShowBusyCtrl = true;

            this.RoomRequestVM.ExportRpt(this.SelectedDept.Title);
        }
        #endregion

        #region Events
        public void OnLoaded(object sender, RoutedEventArgs e) {
            this.ShowBusyCtrl = true;
            this.IsBusy = true;

            this.RegisterMessenger();
        }

        public void OnUnloaded(object sender, RoutedEventArgs e) {
            this.UnRegisterMessenger();

            this.Cleanup();
        }

        public void RefreshDataButton_Click(object sender, RoutedEventArgs e) {
            this.ShowBusyCtrl = true;
            this.IsBusy = true;

            this.CalendarVM.LoadData();
            this.WeekCalendarVM.LoadData();
            this.RoomRequestSummaryVM.LoadData();
            this.RoomRequestVM.LoadData();
        }
        #endregion

        #region Message
        private void RegisterMessenger() {
            this.UnRegisterMessenger();

            this.RegisterSaveMessenger();
            this.RegisterSignalRMessenger();
        }

        private void UnRegisterMessenger() {
            Messenger.Default.Unregister(typeof(DeptRequestRoomViewModel));
        }

        #region Save Message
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
                        this.CalendarVM.LoadData();
                        this.WeekCalendarVM.LoadData();
                        this.RoomRequestSummaryVM.LoadData();
                    }
                    break;
                default:
                    break;
            }
        }

        private void OnRecievedRoomResponseMessage(long roomReqRid) {
            // 如果SignalR連接上，由SignalR推送Update數據
            if (!SysInfo.SignalRConnected) {
                this.RoomRequestVM.LoadData(roomReqRid, false);
                this.RoomRequestVM.LoadDeptReqRoomSummary();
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
                            //case "DeptReqRoom": {
                            //        var _repLst = JsonConvert.DeserializeObject<List<GetDeptRequestRoomLstResult>>(_changedData);
                            //        this.UpdateCalendarAndSummary();
                            //        this.UpdateRoomRequest(_repLst.Select(item => item.RowID).ToArray());
                            //    }
                            //    break;
                            default:
                                break;
                        }
                    } catch { }
                }
            }
        }

        private void UpdateCalendarAndSummary() {
            Application.Current.Dispatcher.Invoke(() => {
                this.CalendarVM.LoadData(false);
                this.WeekCalendarVM.LoadData(false);
                this.RoomRequestSummaryVM.LoadData(false);
            });
        }

        private void UpdateCalendarAndSummary(DateTime[] pChangeDateLst) {
            if (pChangeDateLst?.Length > 0) {
                Application.Current.Dispatcher.Invoke(() => {
                    this.CalendarVM.LoadData(pChangeDateLst);
                    this.WeekCalendarVM.LoadData(pChangeDateLst);
                    this.RoomRequestSummaryVM.LoadData(pChangeDateLst);
                });
            }
        }

        private void UpdateRoomRequest(long[] pDeptReqRoomRidLst) {
            if (pDeptReqRoomRidLst?.Length > 0) {
                Application.Current.Dispatcher.Invoke(() => {
                    foreach (var rowid in pDeptReqRoomRidLst.Where(id => id > 0).Distinct())
                        this.RoomRequestVM.LoadData(rowid, true);

                    this.RoomRequestVM.LoadDeptReqRoomSummary();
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

        private void SetBusy() {
            if (this.ShowBusyCtrl) {
                this.IsBusy = CalendarVM.IsBusy || WeekCalendarVM.IsBusy || RoomRequestSummaryVM.IsBusy || RoomRequestVM.IsBusy;
                this.ShowBusyCtrl = this.IsBusy;
            }
        }
    }
}
