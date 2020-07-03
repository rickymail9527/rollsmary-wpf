using CRM.Booking.BookingService;
using CRM.Booking.Helper.OptionLst;
using CRM.Booking.Model;
using RollsMary.Share.Global;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;

namespace CRM.Booking.ViewModel.DeptRequestRoom {
    public sealed class RoomRequestSummaryViewModel : DeptRoomBase {
        #region PROPERTY
        public long SelectedEventRid { private get; set; }

        private PageNavigatorViewModel __pageVM;
        public PageNavigatorViewModel PageVM {
            get {
                if (__pageVM == null) {
                    __pageVM = new PageNavigatorViewModel();
                    __pageVM.PropertyChanged += (sender, e) => {
                        switch (e.PropertyName) {
                            case nameof(__pageVM.PageNum):
                                this.NotifyPropertyChanged(nameof(__pageVM.PageNum));
                                break;
                        }
                    };
                }

                return __pageVM;
            }
        }

        private bool __isExpandedAll;
        public bool IsExpandedAll {
            get { return __isExpandedAll; }
            set {
                if (this.SetValue(ref __isExpandedAll, value) && this.IsLoaded) {
                    // 有子項的才可以展開
                    this.RoomRequestSummaryLst.Foreach(item => item.IsExpanded = value);
                }
            }
        }

        private ReadOnlyCollection<Option> __regionLst;
        public ReadOnlyCollection<Option> RegionLst {
            get { return __regionLst ?? (__regionLst = new ReadOnlyCollection<Option>(new Option[0])); }
            set { this.SetValue(ref __regionLst, value); }
        }

        private Option __selectedRegion;
        public Option SelectedRegion {
            get { return __selectedRegion; }
            set {
                // 當value不為空時，Raise Property Changed Event
                if (this.SetValue(ref __selectedRegion, value, value != null) && value != null && this.IsLoaded) {
                    this.SelectedRoomReqSummary = null;
                    this.LoadHotelLst();
                }
            }
        }

        public ReadOnlyCollection<Option> HotelTypeLst { get; } = new ReadOnlyCollection<Option>(new[] {
                new Option { Key = string.Empty, Title = Lang.txtAllHotelRoomTitle },
                new Option { Key = "HA", Title = Lang.txtHasAllotmentTitle },
                new Option { Key = "NA", Title = Lang.txtNoAllotmentTitle },
                new Option { Key = "LH", Title = Lang.txtLocalHotelTitle },
                new Option { Key = "EH", Title = Lang.txtExternalHotelTitle }
            }
        );

        private Option __selectedHotelType;
        public Option SelectedHotelType {
            get { return __selectedHotelType; }
            set {
                // 當value不為空時，Raise Property Changed Event
                if (this.SetValue(ref __selectedHotelType, value, value != null) && value != null && this.IsLoaded) {
                    this.SelectedRoomReqSummary = null;
                    this.LoadHotelLst();
                }
            }
        }

        private ReadOnlyCollection<Option> __hotelLst;
        public ReadOnlyCollection<Option> HotelLst {
            get { return __hotelLst ?? (__hotelLst = new ReadOnlyCollection<Option>(new Option[0])); }
            private set { this.SetValue(ref __hotelLst, value); }
        }

        private bool __selectedHotelManual = true;
        private Option __selectedHotel;
        public Option SelectedHotel {
            get { return __selectedHotel; }
            set {
                if (value != null) {
                    this.PageVM.Reset();
                    this.SelectedRoomReqSummary = null;
                }

                this.SetValue(ref __selectedHotel, value, value != null && this.__selectedHotelManual); // 當value不為空時，Raise Property Changed Event
            }
        }

        private ObservableCollection<RoomRequestSummaryModel> __roomRequestSummaryLst;
        public ObservableCollection<RoomRequestSummaryModel> RoomRequestSummaryLst {
            get { return __roomRequestSummaryLst ?? (__roomRequestSummaryLst = new ObservableCollection<RoomRequestSummaryModel>()); }
            private set { this.SetValue(ref __roomRequestSummaryLst, value); }
        }

        // 人為選擇/系統自動選擇
        private bool __isSelectedManual = true;
        private RoomRequestSummaryModel __selectedRoomReqSummary;
        public RoomRequestSummaryModel SelectedRoomReqSummary {
            get { return __selectedRoomReqSummary; }
            set { this.SetValue(ref __selectedRoomReqSummary, value, this.IsLoaded && this.__isSelectedManual); }
        }

        private DateTime __selectedDate = DateTime.Today;
        public DateTime SelectedDate {
            get { return __selectedDate; }
            set {
                if (this.SetValue(ref __selectedDate, value.Date) && this.IsLoaded) {
                    this.LoadHotelLst();
                }
            }
        }
        #endregion

        #region EVENTS
        public void Reset() {
            if (!string.IsNullOrWhiteSpace(this.DeptCd) && this.IsLoaded) {
                this.__selectedHotelManual = false;
                this.SelectedHotel = this.HotelLst.FirstOrDefault();

                this.LoadHotelLst();
            }
        }

        public async Task OnLoaded(object sender, RoutedEventArgs e) {
            this.RegionLst = DeptRoomOptions.GetRegionLst(true);
            this.SelectedRegion = this.RegionLst.FirstOrDefault();
            this.SelectedHotelType = this.HotelTypeLst.FirstOrDefault();
            await this.LoadHotelLstAsync();
        }

        public void OnUnloaded(object sender, RoutedEventArgs e) {
            this.__roomRequestSummaryLst = null;
        }

        // 子項展開/收起時，計算是否所有子項都展開/收起
        public void ExpandedButton_Checked(object sender, RoutedEventArgs e) {
            if (this.RoomRequestSummaryLst.All(item => item.RoomRequestSummaryLst.Count == 0 || item.IsExpanded)) {
                this.IsExpandedAll = true;
            } else if (this.RoomRequestSummaryLst.All(item => item.RoomRequestSummaryLst.Count == 0 || !item.IsExpanded)) {
                this.IsExpandedAll = false;
            }
        }

        public void SelectedRegionChanged(string text) {
            if (this.SelectedRegion == null) {
                var _region = string.IsNullOrWhiteSpace(text) ? null : this.RegionLst.FirstOrDefault(item => $"{item.Key} - {item.Title}" == text || item.Title == text || item.Key == text);
                this.SelectedRegion = _region ?? this.RegionLst.FirstOrDefault();
            }
        }

        public void SelectedHotelChanged(string text) {
            if (this.SelectedHotel == null) {
                var _hotel = string.IsNullOrWhiteSpace(text) ? null : this.HotelLst.FirstOrDefault(item => $"{item.Key} - {item.Title}" == text || item.Title == text || item.Key == text);
                this.SelectedHotel = _hotel ?? this.HotelLst.FirstOrDefault();
            }
        }
        #endregion

        #region DropDownLst
        // 獲取地區有/無房額的酒店
        private async void LoadHotelLst() {
            await this.LoadHotelLstAsync();
            this.__selectedHotelManual = true;
        }

        private async Task LoadHotelLstAsync() {
            var _rp = default(GetDeptRoomRequestHotelLstRp);

            try {
                var _rt = new GetDeptRoomRequestHotelLstRt {
                    pDeptCd = this.DeptCd,
                    pRegionCd = this.SelectedRegion?.Key,
                    pHotelType = this.SelectedHotelType?.Key,
                    pDate = this.SelectedDate,
                    pLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                _rp = await Task.Run(() => Repository.GetDeptRoomRequestHotelLst(_rt));
            } catch {

            } finally {
                if (_rp?.msg == "OK") {
                    var _lst = new ObservableCollection<Option> { new Option { Key = string.Empty, KeyID = 0, Title = Lang.txtAllHotelRoomTitle } };
                    _lst.AddRange(_rp?.wLst?.Select(item => new Option { Key = item.wCode, KeyID = item.RowID, Title = item.wName }).OrderBy(item => item.Key).ThenBy(item => item.Title));

                    this.HotelLst = new ReadOnlyCollection<Option>(_lst);
                    this.SelectedHotel = this.HotelLst.FirstOrDefault();
                }
            }
        }
        #endregion

        #region Load Data
        // SignalR
        // 如果要更新的日期在當前Calendar中有顯示才Update
        public GetDeptRoomRequestSummaryLstRt GetSummaryLstRt(DateTime[] dateLst) {
            return dateLst?.Any(date => date.Date == this.SelectedDate.Date) == true ? this.GetSummaryLstRt() : null;
        }

        public GetDeptRoomRequestSummaryLstRt GetSummaryLstRt() {
            return this.IsCalendarVisible && (!this.IsWeekCalendarVisible || this.SelectedCalendarView == "Calendar") ? new Func<GetDeptRoomRequestSummaryLstRt>(() => {
                var pPageNum = this.PageVM.PageNum > 0 ? this.PageVM.PageNum : 1;
                var pPageSize = this.PageVM.PageSize > 0 ? this.PageVM.PageSize : 20;

                var _filterLst = new Dictionary<string, string> {
                    { "pDeptCd", $"{this.DeptCd}"},
                    { "pRegionCd", $"{this.SelectedRegion?.Key}"},
                    { "pHotelType", $"{this.SelectedHotelType?.Key}"},
                    { "pHotelRid", $"{this.SelectedHotel?.KeyID}"},
                    { "pEventRid", $"{this.SelectedEventRid}"},
                    { "pDate", $"{this.SelectedDate.ToString("yyyy-MM-dd")}"}
                };

                return new GetDeptRoomRequestSummaryLstRt {
                    pTime = DateTime.UtcNow.ToString("yyyy-MM-dd HH:mm:ss"),
                    pFilterXML = $"<Filter pPageNum=\"{pPageNum}\" pPageSize=\"{pPageSize}\" {string.Join(" ", _filterLst.Where(item => !string.IsNullOrWhiteSpace(item.Value)).Select(item => $"{item.Key}=\"{item.Value}\""))} />",
                    bPageNum = pPageNum,
                    bPageSize = pPageSize,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
            })() : null;
        }

        public void LoadSummaryLstCallback(GetDeptRoomRequestSummaryLstRp _rp) {
            // 臨時緩存，Clear會清空
            var _selectedRoomReqSummary = this.SelectedRoomReqSummary;

            this.RoomRequestSummaryLst.Clear();

            if (!(_rp?.wLst?.Length > 0)) return;

            this.__isSelectedManual = false;

            // 全部酒店
            var _allHotelLst = _rp.wLst.Where(item => item.wHotelRid <= 0).ToList();

            var _lst = _rp.wLst.Where(item => item.wHotelRid > 0).GroupBy(item => new { item.wHotelRid, item.wHotelName }).Select(group => new RoomRequestSummaryModel {
                HotelRid = group.Key.wHotelRid,
                Title = group.Key.wHotelName,
                HotelName = group.Key.wHotelName,
                RequestQty = group.Sum(item => item.wRequestQty),
                CompletedQty = group.Sum(item => item.wCompletedQty),
                QueueQty = group.Sum(item => item.wQueueQty),
                RoomRequestSummaryLst = new ObservableCollection<RoomRequestSummaryModel>(group.Where(item => item.wRoomRid > 0).Select(item => new RoomRequestSummaryModel {
                    HotelRid = group.Key.wHotelRid,
                    HotelName = group.Key.wHotelName,
                    RoomRid = item.wRoomRid,
                    RoomName = item.wRoomName,
                    Title = item.wRoomName,
                    AllotmentQty = item.wAllotmentQty,
                    RequestQty = item.wRequestQty,
                    CompletedQty = item.wCompletedQty,
                    QueueQty = item.wQueueQty
                }))
            }).ToList();

            // 把【全部酒店】Record放在第一行
            if (_allHotelLst.Count > 0) {
                _lst.Insert(0, new RoomRequestSummaryModel {
                    HotelRid = 0,
                    Title = _allHotelLst.First().wHotelName,
                    HotelName = _allHotelLst.First().wHotelName,
                    AllotmentQty = _allHotelLst.Sum(item => item.wAllotmentQty),
                    RequestQty = _allHotelLst.Sum(item => item.wRequestQty),
                    CompletedQty = _allHotelLst.Sum(item => item.wCompletedQty),
                    QueueQty = _allHotelLst.Sum(item => item.wQueueQty)
                });
            }

            this.RoomRequestSummaryLst = _lst?.Count > 0 ? new ObservableCollection<RoomRequestSummaryModel>(_lst) : new ObservableCollection<RoomRequestSummaryModel>();

            if (_selectedRoomReqSummary != null) {
                var _selectedItem = this.RoomRequestSummaryLst.FirstOrDefault(item => item.HotelRid == _selectedRoomReqSummary.HotelRid);
                if (_selectedItem != null) {
                    if (_selectedRoomReqSummary.RoomRid > 0) {
                        var _subSelectedItem = _selectedItem.RoomRequestSummaryLst?.FirstOrDefault(item => item.RoomRid == _selectedRoomReqSummary.RoomRid);
                        if (_subSelectedItem != null) {
                            _subSelectedItem.IsSelected = true;
                            _selectedItem.IsExpanded = true;
                        } else {
                            _selectedRoomReqSummary = null;
                        }
                    } else {
                        _selectedItem.IsSelected = true;
                    }
                } else {
                    _selectedRoomReqSummary = null;
                }
            }

            // 加載完數據，默認全部收起
            this.IsExpandedAll = false;

            this.__isSelectedManual = true;

            // 页码
            this.SetPage(_rp);
        }

        private void SetPage(GetDeptRoomRequestSummaryLstRp _rp) {
            if (_rp?.wLst?.Length > 0) {
                this.PageVM.TotalRecord = _rp.wLst[0].wRecordCount;
            } else {
                this.PageVM.TotalRecord = 0;
                this.PageVM.PageNum = 0;
            }
        }
        #endregion
    }
}