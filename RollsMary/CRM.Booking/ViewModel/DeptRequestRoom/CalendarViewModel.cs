using CRM.Booking.BookingService;
using CRM.Booking.Model;
using CRM.Booking.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Share.CRM.Controls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;

namespace CRM.Booking.ViewModel.DeptRequestRoom {
    public sealed class CalendarViewModel : MvvmObserver {
        private bool __isInitial = true;
        private bool __shouldLoadData;
        private string __deptCd;
        private BackgroundWorker __bgWorker;
        private IBookingRepository __repositoty;

        private bool __showBusyCtrl = true;
        public bool ShowBusyCtrl {
            get { return __showBusyCtrl; }
            set { this.SetValue(ref __showBusyCtrl, value); }
        }

        private DateTime __selectedYearMonth;
        public DateTime SelectedYearMonth {
            get { return __selectedYearMonth; }
            set { this.SetValue(ref __selectedYearMonth, value); }
        }

        private DateTime? __selectedDate;
        public DateTime? SelectedDate {
            get { return __selectedDate; }
            set { this.SetValue(ref __selectedDate, value); }
        }

        private long __selectedEventRid;
        public long SelectedEventRid {
            get { return __selectedEventRid; }
            private set { this.SetValue(ref __selectedEventRid, value); }
        }

        private Option __selectedRegion;
        public Option SelectedRegigon {
            get { return __selectedRegion; }
            private set { this.SetValue(ref __selectedRegion, value); }
        }

        private Option __hotelType;
        public Option SelectedHotelType {
            get { return __hotelType; }
            private set { this.SetValue(ref __hotelType, value); }
        }

        private Option __selectedHotel;
        public Option SelectedHotel {
            get { return __selectedHotel; }
            private set { this.SetValue(ref __selectedHotel, value); }
        }

        private Option __selectedRoom;
        public Option SelectedRoom {
            get { return __selectedRoom; }
            private set { this.SetValue(ref __selectedRoom, value); }
        }

        #region MyRegion
        public CalendarViewModel() {
            this.__repositoty = new BookingRepository();
        }
        #endregion

        #region OVERRIDE
        public override void Cleanup() {
            this.__calendarDateLst = null;
            this.__bgWorker?.CancelAsync();

            base.Cleanup();
        }
        #endregion

        // 日曆行程安排
        // Calendar_ItemsChanged事件中修改，ReadOnly
        private ReadOnlyObservableCollection<CalendarItem> __calendarDateLst;
        public ReadOnlyObservableCollection<CalendarItem> CalendarDateLst {
            get { return __calendarDateLst; }
        }

        // Loaded Event會觸發一次ItemsChanged
        public void Calendar_ItemsChanged(object sender, RoutedPropertyChangedEventArgs<ReadOnlyObservableCollection<CalendarItem>> e) {
            this.__calendarDateLst = e.NewValue;

            this.CalendarDateLst.Foreach(item => item.Schedule = new ScheduleModel());

            if (!this.__isInitial)
                this.LoadData();
        }

        public void SetYearMonth(DateTime yearMonth) {
            this.SelectedYearMonth = yearMonth;
        }

        public void SetEvent(long eventRid) {
            this.SelectedEventRid = eventRid;
        }

        public void SetHotelRegion(Option region) {
            this.SelectedRegigon = region;
        }

        public void SetHotelType(Option hotelType) {
            this.SelectedHotelType = hotelType;
        }

        public void SetRequestDepartment(string deptCd, bool shouldLoadData) {
            this.__shouldLoadData = shouldLoadData;
            if (this.SetValue(ref __deptCd, deptCd, false) && !this.__isInitial)
                this.SelectedHotel = null;
        }

        public void SetRequestHotelRoom(Option hotel, Option roomType) {
            if (hotel != null) {
                this.SelectedHotel = hotel;
                this.SelectedRoom = roomType;
                // 首次加載
                this.LoadData();
            }
        }

        // SignalR
        public void LoadData(DateTime[] dateLst) {
            Application.Current.Dispatcher.Invoke(() => {
                if (this.CalendarDateLst?.Count > 0 && dateLst?.Length > 0) {
                    // 如果要更新的日期在當前Calendar中有顯示才Update
                    if (this.CalendarDateLst.Any(item => dateLst.Any(date => date.Date == item.Date.Date)))
                        this.LoadData(false);
                }
            });
        }

        // Calendar Changed
        // Hotel Changed
        // SinalR
        // 整個界面刷新
        // 保存更新
        public void LoadData(bool IsBusy = true) {
            if (this.CalendarDateLst?.Count > 0) {
                GetDeptRoomCalendarSummaryRp _roomSummaryRp = null;
                GetEventCalendarSummaryRp _eventSummaryRp = null;

                this.IsBusy = IsBusy;

                var _startDate = this.CalendarDateLst.First().Date;
                var _endDate = this.CalendarDateLst.Last().Date;
                var _filterLst = new Dictionary<string, string> {
                    { "pDeptCd", $"{this.__deptCd}" },
                    { "pRegionCd", $"{this.SelectedRegigon?.Key}" },
                    { "pHotelType", $"{this.SelectedHotelType?.Key}" },
                    { "pHotelRid", $"{this.SelectedHotel?.KeyID}" },
                    { "pRoomRid", $"{this.SelectedRoom?.KeyID}"},
                    { "pEventRid", $"{this.SelectedEventRid}" },
                    { "pStartDate", $"{_startDate.ToString("yyyy-MM-dd")}" },
                    { "pEndDate", $"{_endDate.ToString("yyyy-MM-dd")}" }
                };

                this.__bgWorker?.CancelAsync();
                this.__bgWorker = BgWorker.DoWork(
                    () => {
                        Parallel.Invoke(
                            () => _roomSummaryRp = !this.__shouldLoadData ? null : this.LoadCalendarSummary(_filterLst),
                            () => _eventSummaryRp = !this.__shouldLoadData ? null : this.LoadEventLstForCalendar(_startDate, _endDate)
                        );
                    },
                    () => {
                        if (this.__shouldLoadData)
                            this.LoadCalendarSummaryCallback(_roomSummaryRp, _eventSummaryRp);

                        this.__isInitial = false;
                        this.IsBusy = false;
                    },
                    e => {
                        this.IsBusy = false;

                        ShowMessage(DialogType.Error, e.Message);
                    });
            }
        }

        private GetDeptRoomCalendarSummaryRp LoadCalendarSummary(Dictionary<string, string> filterLst) {
            var _rt = new GetDeptRoomCalendarSummaryRt {
                pFilterXML = $"<Filter {string.Join(" ", filterLst.Where(item => !string.IsNullOrWhiteSpace(item.Value)).Select(item => $"{item.Key}=\"{item.Value}\""))} />",
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return this.__repositoty.GetDeptRoomCalendarSummary(_rt);
        }

        private GetEventCalendarSummaryRp LoadEventLstForCalendar(DateTime pStartDate, DateTime pEndDate) {
            var _rt = new GetEventCalendarSummaryRt {
                pDeptCd = this.__deptCd,
                pStartDate = pStartDate,
                pEndDate = pEndDate,
                pType = "MD",
                bIp = LoginInfo.wCurrentIp
            };
            return this.__repositoty.GetEventCalendarSummary(_rt);
        }

        private void LoadCalendarSummaryCallback(GetDeptRoomCalendarSummaryRp _roomSummaryRp, GetEventCalendarSummaryRp _eventSummaryRp) {
            var _roomSummaryLst = _roomSummaryRp?.wLst;
            var _eventSummaryLst = _eventSummaryRp?.wLst;

            this.CalendarDateLst.Foreach(item => {
                var _schedule = item.Schedule as ScheduleModel;
                if (_schedule == null) {
                    _schedule = new ScheduleModel();
                    item.Schedule = _schedule;
                }

                var _room = _roomSummaryLst?.FirstOrDefault(x => x.wDate == item.Date);
                if (_room != null) {
                    _schedule.RoomAllotmentAmt = _room.wAllotmentQty.GetValueOrDefault(0);
                    _schedule.RoomRequestAmt = _room.wRequestCount.GetValueOrDefault(0);
                    _schedule.RoomCompletedAmt = _room.wCompleteCount.GetValueOrDefault(0);
                    _schedule.NewRequestAmt = _room.wNewRequestCount.GetValueOrDefault(0);
                }

                _schedule.SpecialDayLst.Clear();
                var _lst = _eventSummaryLst?.Where(x => item.Date >= x.wStartDate.Date && item.Date <= x.wEndDate.Date);
                _schedule.SpecialDayLst.AddRange(_lst?.Select(result => new SpecialDayModel { Date = item.Date, Title = result.wName, Color = result.wColorRGB }));
            });
        }
    }
}
