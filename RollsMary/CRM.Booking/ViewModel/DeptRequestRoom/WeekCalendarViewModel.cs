using CRM.Booking.BookingService;
using CRM.Booking.Helper.OptionLst;
using CRM.Booking.Model;
using CRM.Booking.View;
using RollsMary.Share.CRM.Controls;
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
using System.Windows.Controls;

namespace CRM.Booking.ViewModel.DeptRequestRoom {
    public sealed class WeekCalendarViewModel : DeptRoomBase {
        #region PROPERTY
        // 房數列表篩選條件
        public Filter RoomFilterVM { get; } = new Filter();

        // 房額總數列表篩選條件
        public Filter HotelFilterVM { get; } = new Filter();

        public long SelectedEventRid { get; set; }

        // 房數列表一個禮拜（8列數據，第一列行頭，7列日期）
        public WeekDay<HotelRoomModel, HotelRoomModel>[] RoomWeekDateLst { get; } = new[] {
            new WeekDay<HotelRoomModel, HotelRoomModel>{ ScheduleItems = new ObservableCollection<HotelRoomModel> { }}, // 行頭
            new WeekDay<HotelRoomModel, HotelRoomModel>{ ScheduleItems = new ObservableCollection<HotelRoomModel> { }},
            new WeekDay<HotelRoomModel, HotelRoomModel>{ ScheduleItems = new ObservableCollection<HotelRoomModel> { }},
            new WeekDay<HotelRoomModel, HotelRoomModel>{ ScheduleItems = new ObservableCollection<HotelRoomModel> { }},
            new WeekDay<HotelRoomModel, HotelRoomModel>{ ScheduleItems = new ObservableCollection<HotelRoomModel> { }},
            new WeekDay<HotelRoomModel, HotelRoomModel>{ ScheduleItems = new ObservableCollection<HotelRoomModel> { }},
            new WeekDay<HotelRoomModel, HotelRoomModel>{ ScheduleItems = new ObservableCollection<HotelRoomModel> { }},
            new WeekDay<HotelRoomModel, HotelRoomModel>{ ScheduleItems = new ObservableCollection<HotelRoomModel> { }},
        };

        // 房額總表一個禮拜（8列數據，第一列行頭，7列日期）
        public WeekDay<HotelRoomModel, HotelRoomModel>[] HotelWeekDateLst { get; } = new[] {
            new WeekDay<HotelRoomModel, HotelRoomModel>{ ScheduleItems = new ObservableCollection<HotelRoomModel> { }}, // 行頭
            new WeekDay<HotelRoomModel, HotelRoomModel>{ ScheduleItems = new ObservableCollection<HotelRoomModel> { }},
            new WeekDay<HotelRoomModel, HotelRoomModel>{ ScheduleItems = new ObservableCollection<HotelRoomModel> { }},
            new WeekDay<HotelRoomModel, HotelRoomModel>{ ScheduleItems = new ObservableCollection<HotelRoomModel> { }},
            new WeekDay<HotelRoomModel, HotelRoomModel>{ ScheduleItems = new ObservableCollection<HotelRoomModel> { }},
            new WeekDay<HotelRoomModel, HotelRoomModel>{ ScheduleItems = new ObservableCollection<HotelRoomModel> { }},
            new WeekDay<HotelRoomModel, HotelRoomModel>{ ScheduleItems = new ObservableCollection<HotelRoomModel> { }},
            new WeekDay<HotelRoomModel, HotelRoomModel>{ ScheduleItems = new ObservableCollection<HotelRoomModel> { }},
        };
        #endregion

        #region CONSTRUCTOR
        public WeekCalendarViewModel() {
            this.InitialRoomFilter();
            this.InitialHotelFilter();
        }
        #endregion

        #region EVENTS
        public void OnLoaded(object sender, RoutedEventArgs e) {
            var _region1 = this.RoomFilterVM["Region"] as AutoCompleteTextBoxFilterItem;
            _region1.ItemsSource = DeptRoomOptions.GetRegionLst(true);
            _region1.SelectedItem = _region1.ItemsSource.FirstOrDefault(item => item.Key == DefaultRegion);

            var _region2 = this.HotelFilterVM["Region"] as AutoCompleteTextBoxFilterItem;
            _region2.ItemsSource = DeptRoomOptions.GetRegionLst(true);
            _region2.SelectedItem = _region2.ItemsSource.FirstOrDefault(item => item.Key == DefaultRegion);
        }

        public void OnUnloaded(object sender, RoutedEventArgs e) {

        }

        public void FilterButton_Click(string pCalendarType) {
            // 酒店
            var _hotelFilter = this.RoomFilterVM["Hotel"] as AutoCompleteTextBoxFilterItem;
            if (_hotelFilter.SelectedItem == null && !string.IsNullOrWhiteSpace(_hotelFilter.Text)) {
                _hotelFilter.SelectedItem = _hotelFilter.ItemsSource?.FirstOrDefault(item => item.Key == _hotelFilter.Text || item.Title == _hotelFilter.Text);
            }

            // 地區
            var _regionFilter = this.HotelFilterVM["Region"] as AutoCompleteTextBoxFilterItem;
            if (_regionFilter.SelectedItem == null && !string.IsNullOrWhiteSpace(_regionFilter.Text)) {
                _regionFilter.SelectedItem = _regionFilter.ItemsSource?.FirstOrDefault(item => item.Key == _regionFilter.Text || item.Title == _regionFilter.Text);
            }

            // 酒店不能為空
            if (pCalendarType == "HotelRoom" && _hotelFilter.SelectedItem == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtHotelTitle));
            } else if (pCalendarType == "Hotel" && _regionFilter.SelectedItem == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtRegionTitle));
            } else {
                var _selectedDate = (this.RoomFilterVM["StartDate"] as DateFilterItem).SelectedDate.Value;
                this.SetRoomWeekDay(_selectedDate);

                _selectedDate = (this.HotelFilterVM["StartDate"] as DateFilterItem).SelectedDate.Value;
                this.SetHotelWeekDay(_selectedDate);

                this.LoadData();
            }
        }

        public void SetRoomAllotment(HotelRoomModel room, DateTime date) {
            var _rt = new GetHotelAllotmentDailyLstRt() {
                pHotelRid = room.HotelRID,
                pRoomRid = room.RowID,
                pFromDate = date,
                pToDate = date,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _param = new ModelBase() {
                bData = _rt,
                bActionType = ActionType.SEARCH,
                bFunctionCd = ViewModelCode.ROOMALLOTMENTDAILYRECORDLST
            };
            CreatePopup(typeof(RoomAllotmentDailyRecordLstView), string.Empty, _param, true, ActionType.SEARCH);
        }
        #endregion

        #region FILTER
        #region ROOM FILTER
        private void InitialRoomFilter() {
            // 地區
            var _region = new AutoCompleteTextBoxFilterItem("Region", 1) {
                Ignore = true,
                Title = Lang.txtRegionTitle,
                Predicate = (op, filter) => op?.IsEnabled == true && ((op.Key ?? string.Empty).IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || (op.Title ?? string.Empty).IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0),
            };
            _region.PropertyChanged += (sender, e) => {
                var region = sender as AutoCompleteTextBoxFilterItem;
                switch (e.PropertyName) {
                    case nameof(region.SelectedItem):
                        var hotel = this.RoomFilterVM["Hotel"] as AutoCompleteTextBoxFilterItem;
                        if (hotel != null) {
                            var regionCd = region.SelectedItem?.Key;
                            hotel.ItemsSource = DeptRoomOptions.GetHotelLst(regionCd, false, true);
                            hotel.SelectedItem = null;
                        }
                        break;
                }
            };
            _region.LostFocus += filter => {
                if (filter.SelectedItem == null) {
                    filter.SelectedItem = filter.ItemsSource?.FirstOrDefault(item => filter.Predicate?.Invoke(item, DefaultRegion) == true);
                }
            };

            // 酒店
            var _hotel = new AutoCompleteTextBoxFilterItem("Hotel", 2) {
                Title = Lang.txtHotelTitle,
                OptionType = RollsMary.Share.CRM.Controls.OptionType.KeyID,
                Predicate = (op, filter) => op?.IsEnabled == true && ((op.Key ?? string.Empty).IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || (op.Title ?? string.Empty).IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0),
                StringFormat = "pHotelRid=\"{0}\""
            };

            // 开始日期
            var _startDate = new DateFilterItem("StartDate", 3) {
                AllowNull = false,
                DisplayMode = CalendarMode.Month,
                Title = Lang.wStartDate,
                SelectedDate = DateTime.Today,
                StringFormat = "pRoomStartDate=\"{0}\""
            };

            this.RoomFilterVM.FilterLst.Add(_region);
            this.RoomFilterVM.FilterLst.Add(_hotel);
            this.RoomFilterVM.FilterLst.Add(_startDate);

            this.SetRoomWeekDay(DateTime.Today);
        }

        private void SetRoomWeekDay(DateTime startDate) {
            if (startDate.Date != this.RoomWeekDateLst[1].Date) {
                for (int i = 1; i <= 7; i++) {
                    this.RoomWeekDateLst[i].Date = startDate.AddDays(i - 1);
                }
            }
        }
        #endregion

        #region HOTEL FILTER
        private void InitialHotelFilter() {
            // 地區
            var _region = new AutoCompleteTextBoxFilterItem("Region", 1) {
                OptionType = RollsMary.Share.CRM.Controls.OptionType.Key,
                Title = Lang.txtRegionTitle,
                Predicate = (op, filter) => op?.IsEnabled == true && ((op.Key ?? string.Empty).IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || (op.Title ?? string.Empty).IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0),
                StringFormat = "pRegion=\"{0}\""
            };
            _region.LostFocus += filter => {
                if (filter.SelectedItem == null) {
                    filter.SelectedItem = filter.ItemsSource?.FirstOrDefault(item => filter.Predicate?.Invoke(item, DefaultRegion) == true);
                }
            };

            // 开始日期
            var _startDate = new DateFilterItem("StartDate", 2) {
                AllowNull = false,
                DisplayMode = CalendarMode.Month,
                Title = Lang.wStartDate,
                SelectedDate = DateTime.Today,
                StringFormat = "pHotelStartDate=\"{0}\""
            };

            // 长房
            var _longRoom = new ToggleButtonFilterItem("IncludeLongRoom", 3) {
                AllowNull = false,
                Title = Lang.txtIncludeLongRoom,
                TitleWidth = 0,
                StringFormat = "pIncludeLongRoom=\"{0}\""
            };
            _longRoom.PropertyChanged += (sender, e) => {
                switch (e.PropertyName) {
                    case nameof(_longRoom.IsChecked):
                        this.FilterButton_Click("Hotel");
                        break;
                }
            };

            this.HotelFilterVM.FilterLst.Add(_region);
            this.HotelFilterVM.FilterLst.Add(_startDate);
            this.HotelFilterVM.FilterLst.Add(_longRoom);

            this.SetHotelWeekDay(DateTime.Today);
        }

        private void SetHotelWeekDay(DateTime startDate) {
            if (startDate.Date != this.HotelWeekDateLst[1].Date) {
                for (int i = 1; i <= 7; i++) {
                    this.HotelWeekDateLst[i].Date = startDate.AddDays(i - 1);
                }
            }
        }
        #endregion
        #endregion

        public void SetRequestDate(DateTime startDate) {
            (this.RoomFilterVM["StartDate"] as DateFilterItem).SelectedDate = startDate;
            (this.HotelFilterVM["StartDate"] as DateFilterItem).SelectedDate = startDate;

            this.SetRoomWeekDay(startDate);
            this.SetHotelWeekDay(startDate);

            // 酒店
            var _hotelFilter = this.RoomFilterVM["Hotel"] as AutoCompleteTextBoxFilterItem;
            if (_hotelFilter.SelectedItem == null && !string.IsNullOrWhiteSpace(_hotelFilter.Text)) {
                _hotelFilter.SelectedItem = _hotelFilter.ItemsSource?.FirstOrDefault(item => item.Key == _hotelFilter.Text || item.Title == _hotelFilter.Text);
            }

            this.LoadData();
        }

        #region Load Data
        private void LoadData() {
            this.NotifyPropertyChanged("WeekCalendarSummary");
        }

        // SignalR
        // 如果要更新的日期在當前Calendar中有顯示才Update
        public GetDeptRoomWeekCalendarSummaryRt GetWeekCalendarSummaryRt(DateTime[] dateLst) {
            return this.RoomWeekDateLst?.Any(item => dateLst?.Any(date => date.Date == item.Date.Date) == true) == true || this.HotelWeekDateLst?.Any(item => dateLst?.Any(date => date.Date == item.Date.Date) == true) == true ? this.GetWeekCalendarSummaryRt() : null;
        }

        public GetDeptRoomWeekCalendarSummaryRt GetWeekCalendarSummaryRt() {
            return this.IsWeekCalendarVisible && (this.SelectedCalendarView == "Hotel" || this.SelectedCalendarView == "HotelRoom") ? new Func<GetDeptRoomWeekCalendarSummaryRt>(() => {
                var _filterLst = new List<string> {
                    $"pDeptCd=\"{this.DeptCd}\"",
                    $"pEventRid=\"{this.SelectedEventRid}\""
                };

                _filterLst.AddRange(this.RoomFilterVM.FilterLst.Select(item => item.ToString()));
                _filterLst.AddRange(this.HotelFilterVM.FilterLst.Select(item => item.ToString()));

                return new GetDeptRoomWeekCalendarSummaryRt {
                    pTime = DateTime.UtcNow.ToString("yyyy-MM-dd HH:mm:ss"),
                    pFilterXML = $"<Filter {string.Join(" ", _filterLst.Where(filter => !string.IsNullOrWhiteSpace(filter)))} />",
                    pLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
            })() : null;
        }

        public void LoadWeekCalendarSummaryCallback(GetDeptRoomWeekCalendarSummaryRp rp) {
            if (rp?.wLst?.Length > 0) {
                var _hotelRID = (this.RoomFilterVM["Hotel"] as AutoCompleteTextBoxFilterItem).SelectedItem?.KeyID ?? 0;

                this.RoomWeekDateLst.Foreach(item => {
                    // 房數列表
                    var _lst = rp.wLst.Where(x => x.wType == "HotelRoom" && x.wDate == item.Date).OrderBy(x => x.wSeqNo).ThenBy(x => x.RowID).Select(x => new HotelRoomModel {
                        HotelRID = _hotelRID,
                        RowID = x.RowID,
                        Code = x.wCode,
                        Name = x.wName,
                        AllotmentQty = x.wAllotmentQty,
                        BookedQty = x.wBookedQty,
                        BalanceQty = x.wBalanceQty,
                        PendingQty = x.wPendingQty
                    }).ToArray();

                    item.ScheduleItems = new ObservableCollection<HotelRoomModel>(_lst);
                    item.Summary = _lst.Length == 0 ? null : new HotelRoomModel {
                        AllotmentQty = _lst.Sum(x => x.AllotmentQty),
                        BookedQty = _lst.Sum(x => x.BookedQty),
                        BalanceQty = _lst.Sum(x => x.BalanceQty),
                        PendingQty = _lst.Sum(x => x.PendingQty)
                    };
                });

                this.HotelWeekDateLst.Foreach(item => {
                    var _lst = rp.wLst.Where(x => x.wType == "Hotel" && x.wDate == item.Date).OrderBy(x => x.wSeqNo).ThenBy(x => x.RowID).Select(x => new HotelRoomModel {
                        RowID = x.RowID,
                        Code = x.wCode,
                        Name = x.wName,
                        AllotmentQty = x.wAllotmentQty,
                        BookedQty = x.wBookedQty,
                        BalanceQty = x.wBalanceQty,
                        PendingQty = x.wPendingQty,
                        UnCompletedQty = x.wUnCompletedQty
                    }).ToArray();

                    item.ScheduleItems = new ObservableCollection<HotelRoomModel>(_lst);
                    item.Summary = _lst?.Length == 0 ? null : new HotelRoomModel {
                        AllotmentQty = _lst.Sum(x => x.AllotmentQty),
                        BookedQty = _lst.Sum(x => x.BookedQty),
                        BalanceQty = _lst.Sum(x => x.BalanceQty),
                        PendingQty = _lst.Sum(x => x.PendingQty),
                        UnCompletedQty = _lst.Sum(x => x.UnCompletedQty)
                    };
                });
            } else {
                this.RoomWeekDateLst.Foreach(item => {
                    item.ScheduleItems = null;
                    item.Summary = null;
                });

                this.HotelWeekDateLst.Foreach(item => {
                    item.ScheduleItems = null;
                    item.Summary = null;
                });
            }
        }
        #endregion
    }

    public class WeekDay<TItem, TSummary> : DependencyObject {
        public DateTime Date {
            get { return (DateTime)this.GetValue(DateProperty); }
            set { this.SetValue(DateProperty, value); }
        }
        public static readonly DependencyProperty DateProperty = DependencyProperty.Register("Date", typeof(DateTime), typeof(WeekDay<TItem, TSummary>));

        public TSummary Summary {
            get { return (TSummary)this.GetValue(SummaryProperty); }
            set { this.SetValue(SummaryProperty, value); }
        }
        public static readonly DependencyProperty SummaryProperty = DependencyProperty.Register("Summary", typeof(TSummary), typeof(WeekDay<TItem, TSummary>));

        public ObservableCollection<TItem> ScheduleItems {
            get { return (ObservableCollection<TItem>)this.GetValue(ScheduleItemsProperty); }
            set { this.SetValue(ScheduleItemsProperty, value); }
        }
        public static readonly DependencyProperty ScheduleItemsProperty = DependencyProperty.Register("ScheduleItems", typeof(ObservableCollection<TItem>), typeof(WeekDay<TItem, TSummary>));
    }
}
