using CRM.Booking.BookingService;
using CRM.Booking.Helper.OptionLst;
using CRM.Booking.Model;
using RollsMary.Share.CRM.Controls;
using RollsMary.Share.Global;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;

namespace CRM.Booking.ViewModel.DeptRequestRoom {
    public sealed class CalendarViewModel : DeptRoomBase {
        #region PROPERTY
        // 日曆行程安排
        // Calendar_ItemsChanged事件中修改，ReadOnly
        private ReadOnlyObservableCollection<CalendarItem> __calendarDateLst;
        public ReadOnlyObservableCollection<CalendarItem> CalendarDateLst => __calendarDateLst;

        private DateTime __selectedYearMonth;
        public DateTime SelectedYearMonth {
            get { return __selectedYearMonth; }
            set { this.SetValue(ref __selectedYearMonth, value); }
        }

        private DateTime __selectedDate = DateTime.Today;
        public DateTime SelectedDate {
            get { return __selectedDate; }
            set { this.SetValue(ref __selectedDate, value); }
        }

        public long SelectedEventRid { get; set; }

        public Option SelectedRegion { get; set; }

        public Option SelectedHotelType { get; set; }

        private Option __selectedHotel;
        public Option SelectedHotel {
            get { return __selectedHotel; }
            set { this.SetValue(ref __selectedHotel, value); }
        }

        private Option __selectedRoom;
        public Option SelectedRoom {
            get { return __selectedRoom; }
            set { this.SetValue(ref __selectedRoom, value); }
        }
        #endregion

        #region EVENTS
        public void OnLoaded(object sender, RoutedEventArgs e) {

        }

        public void OnUnloaded(object sender, RoutedEventArgs e) {
            this.__calendarDateLst = null;
        }

        // Loaded Event會觸發一次ItemsChanged
        public void Calendar_ItemsChanged(ReadOnlyObservableCollection<CalendarItem> newCalendarDateLst) {
            if (newCalendarDateLst != null) {
                newCalendarDateLst.Foreach(date => date.Schedule = new ScheduleModel());

                this.SetValue(ref __calendarDateLst, newCalendarDateLst, this.IsLoaded && newCalendarDateLst.Count(date => date.Date == this.SelectedDate) == 1, nameof(CalendarDateLst));
            }
        }
        #endregion

        #region Load Data
        // SignalR
        // 如果要更新的日期在當前Calendar中有顯示才Update
        public GetDeptRoomCalendarSummaryRt GetCalendarSummaryRt(DateTime[] dateLst) {
            return this.CalendarDateLst?.Any(item => dateLst?.Any(date => date.Date == item.Date.Date) == true) == true ? this.GetCalendarSummaryRt() : null;
        }

        public GetDeptRoomCalendarSummaryRt GetCalendarSummaryRt() {
            return this.IsCalendarVisible && (!this.IsWeekCalendarVisible || this.SelectedCalendarView == "Calendar") && this.CalendarDateLst?.Count > 0 ? new Func<GetDeptRoomCalendarSummaryRt>(() => {
                var _filterLst = new Dictionary<string, string> {
                    { "pDeptCd", $"{this.DeptCd}" },
                    { "pRegionCd", $"{this.SelectedRegion?.Key}" },
                    { "pHotelType", $"{this.SelectedHotelType?.Key}" },
                    { "pHotelRid", $"{this.SelectedHotel?.KeyID}" },
                    { "pRoomRid", $"{this.SelectedRoom?.KeyID}"},
                    { "pEventRid", $"{this.SelectedEventRid}" },
                    { "pStartDate", $"{this.CalendarDateLst.First().Date.ToString("yyyy-MM-dd")}" },
                    { "pEndDate", $"{this.CalendarDateLst.Last().Date.ToString("yyyy-MM-dd")}" }
                };

                return new GetDeptRoomCalendarSummaryRt {
                    pTime = DateTime.UtcNow.ToString("yyyy-MM-dd HH:mm:ss"),
                    pFilterXML = $"<Filter {string.Join(" ", _filterLst.Where(item => !string.IsNullOrWhiteSpace(item.Value)).Select(item => $"{item.Key}=\"{item.Value}\""))} />",
                    pLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
            })() : null;
        }

        public void LoadCalendarSummaryCallback(GetDeptRoomCalendarSummaryRp _rp) {
            if (!(_rp?.wLst?.Length > 0)) return;

            var _eventLst = DeptRoomOptions.Get()?.Options?.wEventLst;

            this.CalendarDateLst?.Foreach(date => {
                var _schedule = date.Schedule as ScheduleModel;
                if (_schedule == null) {
                    _schedule = new ScheduleModel();
                    date.Schedule = _schedule;
                }

                var _room = _rp.wLst.FirstOrDefault(item => item.wDate == date.Date);
                if (_room != null) {
                    _schedule.AllotmentQty = _room.wAllotmentQty;
                    _schedule.RequestQty = _room.wRequestQty;
                    _schedule.CompletedQty = _room.wCompletedQty;
                    _schedule.QueueQty = _room.wQueueQty;
                    _schedule.NewRequestQty = _room.wNewRequestQty;
                }

                _schedule.SpecialDayLst = new ObservableCollection<SpecialDayModel>();
                var _lst = _eventLst?.Where(item => date.Date >= item.wStartDate.Date && date.Date <= item.wEndDate.Date);
                _schedule.SpecialDayLst.AddRange(_lst?.Select(item => new SpecialDayModel { Date = date.Date, Title = item.wName, Color = item.wColorRGB }));
            });
        }
        #endregion
    }
}