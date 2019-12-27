using CRM.Booking.BookingService;
using CRM.Booking.Helper.OptionLst;
using CRM.Booking.Model.DeptRequestRoom;
using CRM.Booking.Service;
using CRM.Booking.View;
using GalaSoft.MvvmLight.Command;
using RollsMary.Share.CRM.Controls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Booking.ViewModel.DeptRequestRoom {
    public class WeekCalendarViewModel : DeptRoomBase {
        private bool __isInitial = true;
        // 向哪個部門申請酒店房間
        private string __deptCd;
        // 日曆權限，是否Load日曆數據
        private bool __isWeekCalendarVisible;
        // 默認地區
        private readonly string __defaultRegion = "MFM";

        private BackgroundWorker __bgWorker;
        private readonly IBookingRepository __repository = new BookingRepository();

        #region PROPERTY
        // 房數列表篩選條件
        private Filter __roomFilterVM;
        public Filter RoomFilterVM {
            get { return __roomFilterVM ?? (__roomFilterVM = new Filter()); }
        }

        // 房額總數列表篩選條件
        private Filter __hotelFilterVM;
        public Filter HotelFilterVM {
            get { return __hotelFilterVM ?? (__hotelFilterVM = new Filter()); }
        }

        private long __selectedEventRid;
        public long SelectedEventRid {
            get { return __selectedEventRid; }
            set { this.SetValue(ref __selectedEventRid, value); }
        }

        private DateTime __selectedWeekDay;
        public DateTime SelectedWeekDay {
            get { return __selectedWeekDay; }
            set { this.SetValue(ref __selectedWeekDay, value); }
        }

        // 房數列表一個禮拜（8列數據，第一列行頭，7列日期）
        private ReadOnlyObservableCollection<WeekDay<HotelRoomModel, HotelRoomModel>> __roomWeekDateLst;
        public ReadOnlyObservableCollection<WeekDay<HotelRoomModel, HotelRoomModel>> RoomWeekDateLst {
            get {
                if (__roomWeekDateLst == null) {
                    __roomWeekDateLst = new ReadOnlyObservableCollection<WeekDay<HotelRoomModel, HotelRoomModel>>(new ObservableCollection<WeekDay<HotelRoomModel, HotelRoomModel>> {
                        new WeekDay<HotelRoomModel, HotelRoomModel>{ ScheduleItems = new ObservableCollection<HotelRoomModel> { }}, // 行頭
                        new WeekDay<HotelRoomModel, HotelRoomModel>{ ScheduleItems = new ObservableCollection<HotelRoomModel> { }},
                        new WeekDay<HotelRoomModel, HotelRoomModel>{ ScheduleItems = new ObservableCollection<HotelRoomModel> { }},
                        new WeekDay<HotelRoomModel, HotelRoomModel>{ ScheduleItems = new ObservableCollection<HotelRoomModel> { }},
                        new WeekDay<HotelRoomModel, HotelRoomModel>{ ScheduleItems = new ObservableCollection<HotelRoomModel> { }},
                        new WeekDay<HotelRoomModel, HotelRoomModel>{ ScheduleItems = new ObservableCollection<HotelRoomModel> { }},
                        new WeekDay<HotelRoomModel, HotelRoomModel>{ ScheduleItems = new ObservableCollection<HotelRoomModel> { }},
                        new WeekDay<HotelRoomModel, HotelRoomModel>{ ScheduleItems = new ObservableCollection<HotelRoomModel> { }},
                    });
                }

                return __roomWeekDateLst;
            }
        }

        // 房額總表一個禮拜（8列數據，第一列行頭，7列日期）
        private ReadOnlyObservableCollection<WeekDay<HotelRoomModel, HotelRoomModel>> __hotelWeekDateLst;
        public ReadOnlyObservableCollection<WeekDay<HotelRoomModel, HotelRoomModel>> HotelWeekDateLst {
            get {
                if (__hotelWeekDateLst == null) {
                    __hotelWeekDateLst = new ReadOnlyObservableCollection<WeekDay<HotelRoomModel, HotelRoomModel>>(new ObservableCollection<WeekDay<HotelRoomModel, HotelRoomModel>> {
                        new WeekDay<HotelRoomModel, HotelRoomModel>{ ScheduleItems = new ObservableCollection<HotelRoomModel> { }}, // 行頭
                        new WeekDay<HotelRoomModel, HotelRoomModel>{ ScheduleItems = new ObservableCollection<HotelRoomModel> { }},
                        new WeekDay<HotelRoomModel, HotelRoomModel>{ ScheduleItems = new ObservableCollection<HotelRoomModel> { }},
                        new WeekDay<HotelRoomModel, HotelRoomModel>{ ScheduleItems = new ObservableCollection<HotelRoomModel> { }},
                        new WeekDay<HotelRoomModel, HotelRoomModel>{ ScheduleItems = new ObservableCollection<HotelRoomModel> { }},
                        new WeekDay<HotelRoomModel, HotelRoomModel>{ ScheduleItems = new ObservableCollection<HotelRoomModel> { }},
                        new WeekDay<HotelRoomModel, HotelRoomModel>{ ScheduleItems = new ObservableCollection<HotelRoomModel> { }},
                        new WeekDay<HotelRoomModel, HotelRoomModel>{ ScheduleItems = new ObservableCollection<HotelRoomModel> { }},
                    });
                }

                return __hotelWeekDateLst;
            }
        }
        #endregion

        #region CONSTRUCTOR
        public WeekCalendarViewModel() {
            this.InitialDefaultFilter();
            this.SetRoomWeekDay(DateTime.Today);
            this.SetHotelWeekDay(DateTime.Today);
        }
        #endregion

        #region FILTER
        private void InitialDefaultFilter() {
            this.InitialRoomFilter();
            this.InitialHotelFilter();
        }

        private void InitialRoomFilter() {
            // 地區
            var _region = new AutoCompleteTextBoxFilterItem("Region", 1) {
                Ignore = true,
                Title = Lang.txtRegionTitle,
                Predicate = (op, filter) => op?.IsEnabled == true && ((op.Key ?? string.Empty).IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || (op.Title ?? string.Empty).IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0),
            };
            _region.PropertyChanged += RoomRegionFilter_PropertyChanged;
            _region.LostFocus += filter => {
                if (filter.SelectedItem == null)
                    filter.SelectedItem = filter.ItemsSource?.FirstOrDefault(item => filter.Predicate?.Invoke(item, this.__defaultRegion) == true);
            };

            var _hotel = new AutoCompleteTextBoxFilterItem("Hotel", 2) {
                Title = Lang.txtHotelTitle,
                OptionType = OptionType.KeyID,
                Predicate = (op, filter) => op?.IsEnabled == true && ((op.Key ?? string.Empty).IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || (op.Title ?? string.Empty).IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0),
                StringFormat = "pHotelRid=\"{0}\""
            };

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
        }

        private async void RoomRegionFilter_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            var filter = sender as AutoCompleteTextBoxFilterItem;
            if (filter != null) {
                switch (e.PropertyName) {
                    case nameof(filter.SelectedItem):
                        var hotelFilter = this.RoomFilterVM.FilterLst.FirstOrDefault(item => item.Name == "Hotel") as AutoCompleteTextBoxFilterItem;
                        if (hotelFilter != null) {
                            var _regionCd = filter.SelectedItem?.Key;
                            hotelFilter.ItemsSource = await Task.Run(() => HotelLst.Get(_regionCd, false, true));
                            hotelFilter.SelectedItem = null;
                        }
                        break;
                    default:
                        break;
                }
            }
        }

        private void InitialHotelFilter() {
            // 地區
            var _region = new AutoCompleteTextBoxFilterItem("Region", 1) {
                OptionType = OptionType.Key,
                Title = Lang.txtRegionTitle,
                Predicate = (op, filter) => op?.IsEnabled == true && ((op.Key ?? string.Empty).IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || (op.Title ?? string.Empty).IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0),
                StringFormat = "pRegion=\"{0}\""
            };
            _region.LostFocus += filter => {
                if (filter.SelectedItem == null)
                    filter.SelectedItem = filter.ItemsSource?.FirstOrDefault(item => filter.Predicate?.Invoke(item, this.__defaultRegion) == true);
            };

            var _startDate = new DateFilterItem("StartDate", 2) {
                AllowNull = false,
                DisplayMode = CalendarMode.Month,
                Title = Lang.wStartDate,
                SelectedDate = DateTime.Today,
                StringFormat = "pHotelStartDate=\"{0}\""
            };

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
        }
        #endregion

        #region OVERRIDE
        public override void Cleanup() {
            this.__roomWeekDateLst = null;
            this.__hotelWeekDateLst = null;
            this.__bgWorker?.CancelAsync();

            base.Cleanup();
        }
        #endregion

        #region Event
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

        public void RoomAllotmentConnect(HotelRoomModel room) {
            if (this.IsRoomAllotmentConnectEnable) {
                var _rt = new GetHotelAllotmentDailyLstRt() {
                    bLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
                _rt.pHotelRid = (this.RoomFilterVM["Hotel"] as AutoCompleteTextBoxFilterItem).SelectedItem.KeyID;
                _rt.pRoomRid = room.RowID;
                _rt.pFromDate = this.SelectedWeekDay;
                _rt.pToDate = this.SelectedWeekDay;

                ModelBase _param = new ModelBase() { bData = _rt, bActionType = ActionType.SEARCH, bFunctionCd = ViewModelCode.ROOMALLOTMENTDAILYRECORDLST };
                CreatePopup(typeof(RoomAllotmentDailyRecordLstView), typeof(RoomAllotmentDailyRecordLstView).Name, _param, true, ActionType.SEARCH);
            }
        }

        #endregion

        #region Command
        private ICommand __weekDaySelectionChangedCommand;
        public ICommand WeekDaySelectionChangedCommand {
            get { return __weekDaySelectionChangedCommand ?? (__weekDaySelectionChangedCommand = new RelayCommand<DateTime>(SetWeekDay)); }
        }

        private void SetWeekDay(DateTime date) {
            this.SelectedWeekDay = date;
        }
        #endregion

        private void SetRoomWeekDay(DateTime startDate) {
            if (startDate.Date != this.RoomWeekDateLst[1].Date) {
                for (int i = 1; i <= 7; i++) {
                    this.RoomWeekDateLst[i].Date = startDate.AddDays(i - 1);
                }
            }
        }

        private void SetHotelWeekDay(DateTime startDate) {
            if (startDate.Date != this.HotelWeekDateLst[1].Date) {
                for (int i = 1; i <= 7; i++) {
                    this.HotelWeekDateLst[i].Date = startDate.AddDays(i - 1);
                }
            }
        }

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

            if (_hotelFilter.SelectedItem != null) {
                this.LoadData();
            }
        }

        public void SetRequestDepartment(string pDeptCd, bool pIsWeekCalendarVisible) {
            this.__isWeekCalendarVisible = pIsWeekCalendarVisible;
            if (this.Set(ref __deptCd, pDeptCd, false))
                this.LoadData();
        }

        // SignalR
        public void LoadData(DateTime[] dateLst) {
            Application.Current.Dispatcher.Invoke(() => {
                if (dateLst?.Length > 0) {
                    // 如果要更新的日期在當前Calendar中有顯示才Update
                    if (this.RoomWeekDateLst.Any(item => dateLst.Any(date => date.Date == item.Date.Date)) || this.HotelWeekDateLst.Any(item => dateLst.Any(date => date.Date == item.Date.Date)))
                        this.LoadData(false);
                }
            });
        }

        // Calendar Changed
        // Hotel Changed
        // SinalR
        // 整個界面刷新
        // 保存更新
        public void LoadData(bool pIsBusy = true) {
            this.IsBusy = pIsBusy;

            ObservableCollection<Option> _regionLst = null;
            ObservableCollection<Option> _hotelLst = null;
            GetDeptRoomWeekCalendarSummaryRp _weekRp = null;

            var _filterLst = new List<string> {
                $"pDeptCd=\"{this.__deptCd}\"",
                $"pEventRid=\"{this.SelectedEventRid}\""
            };

            _filterLst.AddRange(this.RoomFilterVM.FilterLst.Select(item => item.ToString()));
            _filterLst.AddRange(this.HotelFilterVM.FilterLst.Select(item => item.ToString()));

            this.__bgWorker?.CancelAsync();
            this.__bgWorker = BgWorker.DoWork(
                () => Parallel.Invoke(
                    () => _regionLst = this.__isInitial ? RegionLst.Get(true) : null,
                    () => _hotelLst = this.__isInitial ? HotelLst.Get(__defaultRegion, false) : null,
                    // 如果是初始化或沒有權限，不Load Summary數據
                    () => _weekRp = (!this.__isInitial && this.__isWeekCalendarVisible) ? this.LoadDeptRoomWeekCalendarSummaryData(_filterLst) : null
                ),
                () => {
                    // 第一次加載, Load一次Hotel list
                    if (this.__isInitial && _regionLst?.Count > 0) {
                        this.__isInitial = false;

                        var _region = this.RoomFilterVM["Region"] as AutoCompleteTextBoxFilterItem;
                        _region.ItemsSource = _regionLst;
                        _region.SelectedItem = _regionLst.FirstOrDefault(item => item.Key == __defaultRegion);

                        _region = this.HotelFilterVM["Region"] as AutoCompleteTextBoxFilterItem;
                        _region.ItemsSource = _regionLst;
                        _region.SelectedItem = _regionLst.FirstOrDefault(item => item.Key == __defaultRegion);

                    }

                    if (!this.__isInitial && this.__isWeekCalendarVisible) {
                        LoadDeptRoomWeekCalendarSummaryDataCallback(_weekRp);
                    }

                    this.IsBusy = false;
                },
                e => {
                    this.IsBusy = false;

                    ShowMessage(DialogType.Error, e.Message);
                }
            );
        }

        private GetDeptRoomWeekCalendarSummaryRp LoadDeptRoomWeekCalendarSummaryData(IEnumerable<string> filterLst) {
            var _xmlFilter = $"<Filter {(filterLst?.Any() == true ? string.Join(" ", filterLst.Where(filter => !string.IsNullOrWhiteSpace(filter))) : string.Empty)} />";
            var _rt = new GetDeptRoomWeekCalendarSummaryRt {
                pTime = DateTime.UtcNow.ToString("yyyy-MM-dd HH:mm:ss"),
                pFilterXML = _xmlFilter,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return this.__repository.GetDeptRoomWeekCalendarSummary(_rt);
        }

        private void LoadDeptRoomWeekCalendarSummaryDataCallback(GetDeptRoomWeekCalendarSummaryRp rp) {
            if (rp?.wLst?.Length > 0) {
                this.RoomWeekDateLst.Foreach(item => {
                    // 房數列表
                    var _lst = rp.wLst.Where(x => x.wType == "HotelRoom" && x.wDate == item.Date).OrderBy(x => x.wSeqNo).ThenBy(x => x.RowID).Select(x => new HotelRoomModel {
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
