using CRM.Booking.BookingService;
using CRM.Booking.Helper.OptionLst;
using CRM.Booking.Model;
using CRM.Booking.Model.DeptRequestRoom;
using CRM.Booking.Service;
using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using Newtonsoft.Json;
using RollsMary.Base.IVRService;
using RollsMary.Base.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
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
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Runtime.CompilerServices;
using System.Threading;
using System.Threading.Tasks;
using System.Web;
using System.Windows;
using System.Windows.Controls.Primitives;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Media.Imaging;

namespace CRM.Booking.ViewModel.DeptRequestRoom {
    public sealed class RoomRequestViewModel : DeptRoomBase {
        private string __dailGuid; // 撥號標識，用於重撥
        private string __dailAgentCodeIn; // 撥號用戶
        private BackgroundWorker __dailWorker; // 撥號線程

        private string __deptCd; // 向哪個部門請求房間
        private bool __isInitial = true; // 是否正在初始化
        private string __sortRule; // 排序規則（傳到db作為排序參考）
        private DateTime? __eventStartDate; // 事件開始日期（普通事件，值為null）
        private BackgroundWorker __bgWorker;
        private readonly IBookingRepository __repositoty = new BookingRepository();
        private List<GetEventCalendarSummaryResult> __eventLst = new List<GetEventCalendarSummaryResult>();
        private List<RoomRequestModel<RoomResponseViewModel>> __editRoomRequestHistory = new List<RoomRequestModel<RoomResponseViewModel>>();

        private List<CancellationTokenSource> __wechatTokenLst;
        private List<CancellationTokenSource> WechatTokenLst {
            [MethodImpl(MethodImplOptions.Synchronized)]
            get { return __wechatTokenLst ?? (__wechatTokenLst = new List<CancellationTokenSource>()); }
        }

        private List<CancellationTokenSource> __roomRepTokenLst;
        private List<CancellationTokenSource> RoomRepTokenLst {
            [MethodImpl(MethodImplOptions.Synchronized)]
            get { return (__roomRepTokenLst) ?? (__roomRepTokenLst = new List<CancellationTokenSource>()); }
        }

        #region PROPERTY
        private PageNavigatorViewModel __pageVM;
        public PageNavigatorViewModel PageVM {
            get {
                if (__pageVM == null) {
                    __pageVM = new PageNavigatorViewModel { PageSize = 15 };
                    __pageVM.PropertyChanged += (sender, e) => {
                        switch (e.PropertyName) {
                            case nameof(__pageVM.PageSize):
                                this.FilterButton_Click(null, null);
                                break;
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

        // 是否展開所有訂房記錄
        private bool __isExpandedAll;
        public bool IsExpandedAll {
            get { return __isExpandedAll; }
            set {
                if (this.SetValue(ref __isExpandedAll, value)) {
                    this.RoomRequestLst.Foreach(item => item.IsExpanded = value);
                }
            }
        }

        // 過濾器特別事件
        private long __selectedEventRid;
        public long SelectedEventRid {
            get { return __selectedEventRid; }
            set { this.SetValue(ref __selectedEventRid, value); }
        }

        // 只選擇新建的訂房記錄
        private bool __isNewOnly;
        public bool IsNewOnly {
            get { return __isNewOnly; }
            set { this.SetValue(ref __isNewOnly, value); }
        }

        // Filter重視客戶
        private bool __isHightlyAgent;
        public bool IsHightlyAgent {
            get { return __isHightlyAgent; }
            set { this.SetValue(ref __isHightlyAgent, value); }
        }

        // Filter未跟進
        private bool __isUnFollowed;
        public bool IsUnFollowed {
            get { return __isUnFollowed; }
            set { this.SetValue(ref __isUnFollowed, value); }
        }

        // 未跟進數量（需求狀態: 處理中,  部門狀態: 需求申請, 跟進人: 沒有）
        private int __unFollowedQty;
        public int UnFollowedQty {
            get { return __unFollowedQty; }
            set { this.SetValue(ref __unFollowedQty, value); }
        }

        // Filter未完成
        private bool __isUnCompleted;
        public bool IsUnCompleted {
            get { return __isUnCompleted; }
            set { this.SetValue(ref __isUnCompleted, value); }
        }

        // 未完成數量（需求狀態: 處理中, 跟進人: 有）
        private int __unCompletedQty;
        public int UnCompletedQty {
            get { return __unCompletedQty; }
            set { this.SetValue(ref __unCompletedQty, value); }
        }

        // Filter未取匙
        private bool __isUnGetKey;
        public bool IsUnGetKey {
            get { return __isUnGetKey; }
            set { this.SetValue(ref __isUnGetKey, value); }
        }

        // 未取匙數量（需求狀態:已完成, 部門狀態:確定派房）
        private int __unGetKeyQty;
        public int UnGetKeyQty {
            get { return __unGetKeyQty; }
            set { this.SetValue(ref __unGetKeyQty, value); }
        }

        // 過濾器入住時間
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

        // 保存、刪除訂單記錄（界面Button Click時Call ChangePropertyAction設置值）
        private RoomRequestModel<RoomResponseViewModel> __selectedRoomRequest;
        public RoomRequestModel<RoomResponseViewModel> SelectedRoomRequest {
            get { return __selectedRoomRequest; }
            set { this.SetValue(ref __selectedRoomRequest, value); }
        }

        // 訂房記錄
        private ObservableCollection<RoomRequestModel<RoomResponseViewModel>> __roomRequestLst;
        public ObservableCollection<RoomRequestModel<RoomResponseViewModel>> RoomRequestLst {
            get { return __roomRequestLst ?? (__roomRequestLst = new ObservableCollection<RoomRequestModel<RoomResponseViewModel>>()); }
            private set { this.SetValue(ref __roomRequestLst, value); }
        }

        // 訂房狀態
        private ObservableCollection<Option> __respStatusLst;
        public ObservableCollection<Option> RespStatusLst {
            get { return __respStatusLst ?? (__respStatusLst = new ObservableCollection<Option>()); }
        }

        // 部門狀態
        private ObservableCollection<Option> __deptStatusLst;
        public ObservableCollection<Option> DeptStatusLst {
            get { return __deptStatusLst ?? (__deptStatusLst = new ObservableCollection<Option>()); }
        }

        // 戶口身份
        private ObservableCollection<Option> __agentIdentityLst;
        public ObservableCollection<Option> AgentIdentityLst {
            get { return __agentIdentityLst ?? (__agentIdentityLst = new ObservableCollection<Option>()); }
        }

        // 跟進部門
        private ObservableCollection<Option> __deptFollowedLst;
        public ObservableCollection<Option> DeptFollowedLst {
            get { return __deptFollowedLst ?? (__deptFollowedLst = new ObservableCollection<Option>()); }
        }

        // 自定義選篩選條件
        private ObservableCollection<FilterModel> __manualFilterLst;
        public ObservableCollection<FilterModel> ManualFilterLst {
            get { return __manualFilterLst ?? (__manualFilterLst = new ObservableCollection<FilterModel>()); }
        }

        // 篩選條件集合（IsFilterExpanded = true）
        private ObservableCollection<FilterModel> __filterLst;
        public ObservableCollection<FilterModel> FilterLst {
            get { return __filterLst ?? (__filterLst = new ObservableCollection<FilterModel>()); }
        }

        // 篩選條件字符串（IsFilterExpanded = false）
        private string __filterStr;
        public string FilterStr {
            get { return __filterStr; }
            private set { this.SetValue(ref __filterStr, value); }
        }

        // 是否顯示篩選條件（默認顯示）
        private bool __isFilterExpanded = true;
        public bool IsFilterExpanded {
            get { return __isFilterExpanded; }
            set {
                if (this.SetValue(ref __isFilterExpanded, value)) {
                    if (value) {
                        this.FilterStr = string.Empty;
                    } else {
                        var _filterStr = string.Empty;

                        foreach (var item in this.FilterLst.Where(item => !item.IsNull)) {
                            switch (item.FilterType) {
                                case FilterType.TextBox:
                                    _filterStr += $"{item.Title}：{item.Text}  ";
                                    break;
                                case FilterType.AutoCompleteTextBox:
                                    _filterStr += $"{item.Title}：{item.SelectedItem.Title}  ";
                                    break;
                                case FilterType.ComboBox:
                                    _filterStr += $"{item.Title}：{item.SelectedItem.Title}  ";
                                    break;
                                case FilterType.Date:
                                    if (item.DateType == DateType.Day) {
                                        _filterStr += $"{item.Title}：{item.SelectedDate.Value.ToString("yyyy-MM-dd")}  ";
                                    } else if (item.DateType == DateType.Range) {
                                        _filterStr += $"{item.Title}：{item.StartDate.Value.ToString("yyyy-MM-dd")} {Lang.txtDateTo} {item.EndDate.Value.ToString("yyyy-MM-dd")}  ";
                                    }
                                    break;
                            }
                        }

                        this.FilterStr = _filterStr;
                    }
                }
            }
        }
        #endregion

        #region ICOMMAND
        private ICommand __sortCommand;
        public ICommand SortCommand {
            get { return __sortCommand ?? (__sortCommand = new RelayCommand<object>(param => this.Sort(param))); }
        }
        #endregion

        #region CONSTRUCTOR
        public RoomRequestViewModel() {
            this.InitialDefaultFilter();
            this.InitialManualFilter();
            this.InitialWeChat();
        }
        #endregion

        #region FILTER
        private void InitialDefaultFilter() {

            // 2019-05-05
            // OP#25886
            // 需求列表上的Filter(酒店/跟進人/要求人/部門狀態/酒店單編號 預設 為不隱藏
            this.FilterLst.Add(new FilterModel("EventType", FilterType.ComboBox, 0) { Title = Lang.txtEventTitle, IsManual = false, IsKeyVisible = false, StringFormat = "pEventType=\"{0}\"" });
            this.FilterLst.Add(new FilterModel("CheckInDate", FilterType.Date, 1) { Title = Lang.txtDateTitle, DateType = DateType.Range, StartDate = DateTime.Today, EndDate = this.IsWeekCalendarVisible ? DateTime.Today.AddDays(6) : default(DateTime?), IsManual = false, StringFormat = "pCheckInDate=\"{0}\" pCheckOutDate=\"{1}\"" });
            this.FilterLst.Add(new FilterModel("Agent", FilterType.TextBox, 2) { Title = Lang.txtAgentCodeInTitle, IsManual = false, StringFormat = "pAgentCodeIn=\"{0}\"" });
            this.FilterLst.Add(new FilterModel("RequestNo", FilterType.TextBox, 3) { Title = Lang.txtRequestNoTitle, IsManual = false, StringFormat = "pRequestNo=\"{0}\"" });
            this.FilterLst.Add(new FilterModel("HotelRefNo", FilterType.TextBox, 4) { Title = Lang.txtHotelRefNo, IsManual = false, StringFormat = "pHotelRefNo=\"{0}\"" });
            this.FilterLst.Add(new FilterModel("DeptStatus", FilterType.ComboBox, 5) { Title = Lang.txtDeptRoomDeptStatusTitle, IsManual = false, StringFormat = "pDeptStatus=\"{0}\"" });
            this.FilterLst.Add(new FilterModel("RequestSatus", FilterType.ComboBox, 6) { Title = Lang.txtDeptRoomReqStatusTitle, IsManual = false, StringFormat = "pRequestStatus=\"{0}\"" });
            this.FilterLst.Add(new FilterModel("Hotel", FilterType.AutoCompleteTextBox, 8) { Title = Lang.txtHotelTitle, OptionType = OptionType.keyID, IsManual = false, StringFormat = "pHotelRid=\"{0}\"" });
            this.FilterLst.Add(new FilterModel("FollowStaff", FilterType.StaffAutoCompleteTextBox, 10) { Title = Lang.txtFollowStaffTitle, IsManual = false, IsKeyVisible = false, StringFormat = "pFollowStaffRid=\"{0}\"" });
            this.FilterLst.Add(new FilterModel("RequestStaff", FilterType.StaffAutoCompleteTextBox, 11) { Title = Lang.txtApplyStaffTitle, IsManual = false, IsKeyVisible = false, StringFormat = "pApplyStaffRid=\"{0}\"" });
        }

        private void InitialManualFilter() {
            this.ManualFilterLst.Add(new FilterModel("Region", FilterType.AutoCompleteTextBox, 7) { Title = Lang.txtRegionTitle, IsManual = true, StringFormat = "pRegionCd=\"{0}\"" });
            this.ManualFilterLst.Add(new FilterModel("HotelRoom", FilterType.AutoCompleteTextBox, 9) { Title = Lang.txtRoomTypeTitle, IsManual = true, OptionType = OptionType.keyID, StringFormat = "pHotelRoomRid=\"{0}\"" });
            this.ManualFilterLst.Add(new FilterModel("ImportantLevel", FilterType.ComboBox, 12) { Title = Lang.txtDeptReqRoomAgentImportantLevel, IsManual = true, StringFormat = "pImportantLevel=\"{0}\"" });
        }

        public void AddFilter(FilterModel filter) {
            if (filter != null) {
                switch (filter.Name) {
                    case "Region": // 地區變化，需要Filter酒店事列表
                        filter.PropertyChanged -= RegionFilter_PropertyChanged;
                        filter.PropertyChanged += RegionFilter_PropertyChanged;
                        filter.ItemLst = RegionLst.Get();
                        break;
                    case "HotelRoom": // 選擇了房間類型Filter，要自動添加酒店Filter
                        this.AddFilter(this.ManualFilterLst.FirstOrDefault(item => item.Name == "Hotel"));
                        var hotelFilter = this.FilterLst.FirstOrDefault(item => item.Name == "Hotel");
                        filter.ItemLst = HotelRoomLst.Get(hotelFilter?.SelectedItem?.KeyID ?? 0);
                        break;
                    case "ImportantLevel":
                        filter.ItemLst = AgentImportantLevelLst.Get(true);
                        break;
                    default:
                        break;
                }

                this.ManualFilterLst.Remove(filter);
                this.FilterLst.Add(filter);
            }
        }

        public void RemoveFilter(FilterModel filter) {
            if (filter != null) {
                switch (filter.Name) {
                    case "Region":
                        filter.SelectedItem = null;
                        break;
                    case "Hotel":
                        this.RemoveFilter(this.FilterLst.FirstOrDefault(item => item.Name == "HotelRoom"));
                        break;
                    //case "FollowDept":
                    //    this.RemoveFilter(this.FilterLst.FirstOrDefault(item => item.Name == "FollowStaff"));
                    //    break;
                    default:
                        break;
                }

                this.FilterLst.Remove(filter);
                if (filter.IsManual)
                    this.ManualFilterLst.Add(filter);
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

        private void SetFilterLst(bool shouldUpdateLst = false) {
            if (shouldUpdateLst) {
                var filterNameLst = new[] { "Hotel", "FollowStaff", "RequestStaff" };

                foreach (var name in filterNameLst) {
                    var filter = this.FilterLst.FirstOrDefault(item => item.Name == name);

                    switch (filter?.Name) {
                        case "Hotel": // 酒店變化，需要Filter房間類型列表
                            filter.PropertyChanged -= HotelFilter_PropertyChanged;
                            filter.PropertyChanged += HotelFilter_PropertyChanged;
                            var regionFilter = this.FilterLst.FirstOrDefault(item => item.Name == "Region");
                            filter.ItemLst = Helper.OptionLst.HotelLst.Get(regionFilter?.SelectedItem?.Key);
                            break;

                        //case "FollowDept": // 跟進部門變化，需要Filter跟進人列表
                        //    filter.PropertyChanged -= FollowDeptFilter_PropertyChanged;
                        //    filter.PropertyChanged += FollowDeptFilter_PropertyChanged;
                        //    filter.ItemLst = RequestRoomDeptLst.Get(true);
                        //    break;
                        case "FollowStaff": // 選擇了跟進人Filter，要自動添加跟進部門Filter
                                            // this.AddFilter(this.ManualFilterLst.FirstOrDefault(item => item.Name == "FollowDept"));
                                            // var deptFilter = this.FilterLst.FirstOrDefault(item => item.Name == "FollowDept");
                                            //filter.ItemLst = this.GetDeptStaffLst(deptFilter?.SelectedItem?.Key);
                            filter.ItemLst = DeptRoomStaffLst.Get("ROOM");
                            break;
                        case "RequestStaff":
                            filter.ItemLst = DeptRoomStaffLst.Get(RequestRoomDeptLst.Get(true).Select(item => item.Key).ToArray());
                            break;
                    }
                }
            }
        }

        private void SetFilterEventLst() {
            var _lst = EventTypeLst.Get();

            // 事件時間中Calendar等有關聯，需要特別處理
            var _filter = this.FilterLst.First(item => item.Name == "EventType");
            _filter.ItemLst = _lst;
            _filter.LostFocus += filter => {
                if (filter.SelectedItem == null)
                    filter.SelectedItem = filter.ItemLst?.FirstOrDefault();
            };
            _filter.PropertyChanged += (sender, e) => {
                if (e.PropertyName == nameof(_filter.SelectedItem)) {
                    this.SetEvent(_filter.SelectedItem);
                }
            };
            _filter.SelectedItem = _lst.FirstOrDefault();
        }

        private void SetEvent(Option @event) {
            if (@event != null) {
                // 優先 / 节日
                if (@event.Key == "PRIORITY" || @event.Key == "HOLIDAY") {
                    var _event = this.__eventLst.Where(item => item.wEndDate >= DateTime.Today).OrderBy(item => item.wStartDate).FirstOrDefault();
                    if (_event != null) {
                        @event = new Option {
                            Key = _event.RowID.ToString(),
                            Title = _event.wName,
                            wDescr = $"wStartDate={_event.wStartDate}&wEndDate={_event.wEndDate}"
                        };
                    }
                }

                this.SelectedEventRid = @event.Key.TryParse<long>();

                var dateFilter = this.FilterLst.First(item => item.Name == "CheckInDate");
                if (this.SelectedEventRid > 0) {
                    var filterLst = HttpUtility.ParseQueryString(@event.wDescr.IsNull(string.Empty));
                    var startDate = filterLst.Get("wStartDate").TryParse<DateTime>();
                    var endDate = filterLst.Get("wEndDate").TryParse<DateTime>();

                    dateFilter.StartDate = startDate;
                    dateFilter.EndDate = endDate;
                    dateFilter.IsEnabled = false;
                } else {
                    dateFilter.StartDate = DateTime.Today;
                    dateFilter.EndDate = this.IsWeekCalendarVisible ? DateTime.Today.AddDays(6) : default(DateTime?);
                    dateFilter.IsEnabled = true;
                }
            }
        }

        private string[] GetFilter() {
            var _filter = new List<string>();
            var _requestNo = this.FilterLst.First(item => item.Name == "RequestNo");
            // 精確到單號查找，其他條件都無效
            if (!string.IsNullOrWhiteSpace(_requestNo.Text)) {
                _filter.Add(_requestNo.ToString());
            } else {
                _filter.Add($"pEventRid=\"{this.SelectedEventRid}\"");
                _filter.Add($"pDeptCd=\"{this.__deptCd}\"");
                _filter.AddRange(this.FilterLst.Select(item => item.ToString()));

                if (this.IsNewOnly)
                    _filter.Add($"pIsNewOnly=\"Y\"");

                if (this.IsHightlyAgent)
                    _filter.Add($"pIsHightlyAgent=\"Y\"");

                if (this.IsUnFollowed)
                    _filter.Add($"pIsUnFollowed=\"Y\"");

                if (this.IsUnCompleted)
                    _filter.Add($"pIsUnCompleted=\"Y\"");

                if (this.IsUnGetKey)
                    _filter.Add($"pIsUnGetKey=\"Y\"");
            }

            return _filter.Where(item => !string.IsNullOrWhiteSpace(item)).ToArray();
        }
        #endregion

        #region OVERRIDE
        public override void Cleanup() {
            this.__bgWorker?.CancelAsync();
            this.__dailWorker?.CancelAsync();
            this.WechatTokenLst.ForEach(item => item.Cancel());
            this.RoomRepTokenLst.ForEach(item => item.Cancel());

            this.CleanupWeChat();
            this.RoomRequestLst = null;

            DeptFollowedLst.Clear();

            Helper.Utils.GCCollection(10000);

            base.Cleanup();
        }

        public override bool Before_SaveCommand() {
            var _roomRequest = this.SelectedRoomRequest;
            var message = string.Empty;
            if (!_roomRequest.IsValid(out message)) {
                var propertyValue = typeof(Lang).GetProperty(message).GetValue(null, null);

                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, propertyValue == null ? message : propertyValue));
                return false;
            } else if (this.LoginDept == "CS_ROOM" && _roomRequest.RowId > 0 && _roomRequest.RequestStatus != "NEW" && _roomRequest.FollowedStaffRid.GetValueOrDefault(0) <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtFollowStaffTitle));
                return false;
            } else if (_roomRequest.RowId <= 0 && _roomRequest.CheckInDate < DateTime.Today) {
                ShowMessage(DialogType.Caution, Lang.txtCheckInDateLessThanTodayError);
                return false;
            } else if (_roomRequest.RowId > 0 && (_roomRequest.RequestStatus == "NEW" || _roomRequest.RequestStatus == "P") && _roomRequest.CheckInDate < DateTime.Today) {
                if (MessageBox.Show(Lang.txtCheckInDateLessThanTodayTips, string.Empty, MessageBoxButton.YesNo) != MessageBoxResult.Yes) {
                    return false;
                }
            }

            return base.Before_SaveCommand();
        }

        public async override void Run_SaveCommand() {
            this.IsBusy = true;

            // 定義臨時變量，防止異常保存，其他操作把__editRoomRequest清空了
            var _roomRequest = this.SelectedRoomRequest;
            if (_roomRequest?.IsBusy == false) {
                _roomRequest.IsBusy = true;
                var _actionType = _roomRequest.RowId > 0 ? 'U' : 'I';
                var _rp = await Task.Run(() => this.SaveDeptRequestRoom(_roomRequest, _actionType));
                if (_rp?.msg == "OK") {
                    var RowId = _rp.wLst?.FirstOrDefault()?.RowID ?? 0;
                    if (RowId > 0) {
                        // 發消息給Summary、Calendar Load數據
                        Messenger.Default.Send("Saved_Command", typeof(RoomRequestViewModel));

                        // 刪除Edit Record History（Edit時才會有History, New時沒有）
                        this.__editRoomRequestHistory.Remove(item => item.RowId == RowId);

                        _roomRequest.RowId = RowId;
                        // 退出Edit狀態
                        _roomRequest.IsEdit = false;
                        // 如果是 Add, 自動打開Response，否則保存原來的狀態
                        _roomRequest.IsExpanded = _actionType == 'I' ? true : _roomRequest.IsExpanded;

                        await this.LoadData(_roomRequest, RowId);
                        // 重新獲取未跟進、未完成、未取匙
                        // 如果SignalR連接上，由SignalR推送Update數據
                        if (!SysInfo.SignalRConnected) {
                            this.LoadDeptReqRoomSummary();
                        }

                        // Load回覆信息，必須放在Set _roomRequest.IsExpanded後面，_roomRequest.IsExpanded = true才Load數據
                        this.LoadRoomResponseData(new[] { _roomRequest });

                        // 如果是Add，進入聊天室，必須要放在LoadData後面，否則會出現沒有RequestNo
                        if (_actionType == 'I') {
                            EnterRoom(_roomRequest);
                        }
                    }
                } else {
                    if (_rp != null)
                        ShowMessage(DialogType.Error, _rp.msg);
                }

                _roomRequest.IsBusy = false;
            }

            this.IsBusy = false;
        }

        public override bool Before_DelCommand() {
            // 如果是新加的記錄，就直接刪除，還沒保存到DB, RowID = 0
            if (this.SelectedRoomRequest?.RowId <= 0) {
                this.RoomRequestLst.Remove(this.SelectedRoomRequest);

                return false;
            }

            return base.Before_DelCommand();
        }

        public async override void Run_DelCommand() {
            // 定義臨時變量，防止異常保存，其他操作把__editRoomRequest清空了
            var _roomRequest = this.SelectedRoomRequest;
            if (_roomRequest?.IsBusy == false) {
                _roomRequest.IsBusy = true;
                var _rp = await Task.Run(() => this.SaveDeptRequestRoom(_roomRequest, 'D'));
                if (_rp?.msg == "OK") {
                    this.RoomRequestLst.Remove(_roomRequest);

                    Messenger.Default.Send("Saved_Command", typeof(RoomRequestViewModel));
                } else {
                    ShowMessage(DialogType.Error, _rp.msg);
                }

                _roomRequest.IsBusy = false;
            }
        }
        #endregion

        #region PUBLIC FUNCTIONS
        public void ExportRpt(string deptName) {
            this.IsBusy = true;

            var _date = default(DateTime);
            var dateFilter = this.FilterLst.First(item => item.Name == "CheckInDate");
            if (dateFilter.DateType == DateType.Day) {
                _date = dateFilter.SelectedDate ?? DateTime.Today;
            } else {
                _date = dateFilter.StartDate ?? DateTime.Today;
            }

            var _rt = new GetDeptRequestRoomReportRt {
                pDate = _date,
                pRptName = deptName,
                pXMLFilter = $"<Filter {string.Join(" ", this.GetFilter()?.Where(filter => !string.IsNullOrWhiteSpace(filter)))} />",
                pCompanyName = LoginInfo.wCompCName,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            GetDeptRequestRoomReportRp _rp = null;

            this.__bgWorker?.CancelAsync();
            this.__bgWorker = BgWorker.DoWork(
                () => _rp = this.__repositoty.GetDeptRequestRoomReport(_rt),
                () => {
                    if (_rp?.msg == "OK") {
                        if (_rp.wData?.Length > 0)
                            Open_Files(_rp.wData, FunctionCd, ExportFileType.EXCEL, 0);
                        else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        if (_rp != null)
                            ShowMessage(DialogType.Error, _rp.msg);
                    }

                    this.IsBusy = false;
                },
                e => {
                    this.IsBusy = false;

                    ShowMessage(DialogType.Error, e.Message);
                }
            );
        }

        public void SetRequestDepartment(string pDeptCd) {
            // 刷新權限
            this.FunctionCd = wFunctionCd;
            base.ResetCommand();

            if (this.SetValue(ref __deptCd, pDeptCd, false) && !this.__isInitial)
                this.PageVM.PageNum = 1;
        }

        // 篩選入住日期（如果選擇了特別事件，入住日期不起作用）
        //public void SetCheckInDate(DateTime reqDate) {
        //    if (this.SelectedDate != reqDate) {
        //        this.SelectedDate = reqDate.Date;
        //        if (this.SelectedEventRid <= 0) {
        //            this.PageVM.PageNum = 1;
        //        }
        //    }
        //}

        // 選擇酒店
        //public void SetHotel(long? pHotelRid) {
        //    if (pHotelRid > 0) {
        //        var _regionFilter = this.FilterLst.FirstOrDefault(item => item.Name == "Region");
        //        var _hotelFilter = this.FilterLst.FirstOrDefault(item => item.Name == "Hotel");

        //        if (_hotelFilter == null) {
        //            this.AddFilter(this.ManualFilterLst.FirstOrDefault(item => item.Name == "Hotel"));

        //            _hotelFilter = this.FilterLst.FirstOrDefault(item => item.Name == "Hotel");
        //        }

        //        var _hotel = _hotelFilter.ItemLst.FirstOrDefault(item => item.KeyID == pHotelRid);
        //        if (_hotel == null)
        //            _regionFilter.SelectedItem = null;

        //        _hotel = _hotelFilter.ItemLst.FirstOrDefault(item => item.KeyID == pHotelRid);
        //        _hotelFilter.SelectedItem = _hotel;

        //        this.PageVM.PageNum = 1;
        //    }
        //}
        #endregion

        #region EVENT FUNTIONS
        public void OnLoaded(object sender, RoutedEventArgs e) {
            // 登录IM
            XMPPChatService.GetSingleton().Login(LoginInfo.wUserId, XMPPHelper.LoginKey);

            this.PageVM.PageNum = 1;
        }

        public void OnUnloaded(object sender, RoutedEventArgs e) {
            // 註銷IM
            XMPPChatService.GetSingleton().Logout();
        }

        // ListViewItem展開/收起ToggleButton Click事件
        // 如果一個Item展開/收起，檢查是否所有的Item都展開/收起，設置ListView Header展開/收起ToggleButton
        public void ExpandedButton_Click(object sender, RoutedEventArgs e) {
            if (this.RoomRequestLst.All(item => item.IsExpanded))
                this.IsExpandedAll = true;
            else if (this.RoomRequestLst.All(item => !item.IsExpanded))
                this.IsExpandedAll = false;

            // 如果Item展開，則Load Detail數據
            var _tb = sender as ToggleButton;
            if (_tb?.IsChecked == true) {
                this.LoadRoomResponseData(new[] { _tb.DataContext as RoomRequestModel<RoomResponseViewModel> });
            }
        }

        // ListView Header展開/收起ToggleButton Click事件
        // 如果ToggleButton.IsChecked == true展開顯示所有Item，那麼加載IsLoaded = true的Detail數據
        // 如果ToggleButton.IsChecked == false收起所有Item，那麼取消所有當前正在Load Detail數據的線程
        public void ExpandedAllButton_Click(object sender, RoutedEventArgs e) {
            var _tb = sender as ToggleButton;
            if (_tb?.IsChecked == true) {
                this.LoadRoomResponseData(this.RoomRequestLst.Where(item => item.IsLoaded).ToArray());
            } else {
                this.RoomRepTokenLst.ForEach(item => item.Cancel());
            }
        }

        public void FilterButton_Click(object sender, RoutedEventArgs e) {
            // 如果輸入了需求編號，其它Filter全部清空
            //var reqNoFilter = this.FilterLst.First(item => item.Name == "RequestNo");
            //if (!string.IsNullOrWhiteSpace(reqNoFilter.Text)) {
            //    this.FilterLst.Where(item => item.Name != "RequestNo").Foreach(item => item.Clearup());
            //} else {
            // 2019-03-08: OP#25886
            var dateFilter = this.FilterLst.First(item => item.Name == "CheckInDate");
            if (dateFilter.DateType == DateType.Day) {
                this.__eventStartDate = null;
                if (dateFilter.SelectedDate == null)
                    dateFilter.SelectedDate = this.SelectedDate;
                else
                    this.SelectedDate = dateFilter.SelectedDate.Value;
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

        // 新增房間需求訂單
        public void AddRoomRequest() {
            // 訂單特別事件一旦確認，就不能再次修改
            // filter中特別事件
            var _eventRid = this.SelectedEventRid;
            //var _event = this.__eventLst.FirstOrDefault(item => item.RowID == _eventRid);
            //var _bookingStartDate = _event?.wBookingStartDate?.Date ?? DateTime.MinValue;
            //var _bookingEndDate = _event?.wBookingEndDate?.Date ?? DateTime.MaxValue;

            // 添加訂單時，要先檢驗特別事件房間是否可以下訂
            //if (_bookingStartDate > DateTime.Now.Date) {
            //    ShowMessage(DialogType.Information, string.Format(Lang.txtBookingDeptRoomNotStart, _event.wName, _event.wBookingStartDate?.ToString("yyyy-MM-dd")));
            //} else if (_bookingEndDate < DateTime.Now.Date) {
            //    ShowMessage(DialogType.Information, string.Format(Lang.txtBookingDeptRoomHasEnd, _event.wName, _event.wBookingEndDate?.ToString("yyyy-MM-dd")));
            //} else if (_event != null && _event.wEndDate < DateTime.Now.Date) {
            //    ShowMessage(DialogType.Information, string.Format(Lang.txtBookingDeptRoomHasEnd, _event.wName, _event.wEndDate.ToString("yyyy-MM-dd")));
            //} else {
            var _roomReq = new RoomRequestModel<RoomResponseViewModel>(this.LoginDept, this.__deptCd, "ROOM", _eventRid, this.__eventLst) { // 2019-02-23：OP#25033，跟進部門只能為房務部 
                IsEdit = true,
                CheckInDate = DateTime.Today
                //CheckInDate = _event == null || _event.wStartDate < DateTime.Now.Date ? DateTime.Now.Date : _event.wStartDate
            };

            this.RoomRequestLst.Insert(0, _roomReq);
            // }
        }

        public void EditRoomRequest(RoomRequestModel<RoomResponseViewModel> roomRequest) {
            if (roomRequest?.IsEditabled == true) {
                var copyRoomRequest = new RoomRequestModel<RoomResponseViewModel>(roomRequest.ApplyDeptCd, roomRequest.RequestDeptCd, roomRequest.FollowedDeptCd, roomRequest.EventRid, this.__eventLst);

                // Copy不Load戶口轉碼
                var _isExpanded = roomRequest.IsExpanded;
                roomRequest.IsExpanded = false;
                RollsMary.Share.Utils.CopyClassProperties(roomRequest, ref copyRoomRequest);
                roomRequest.IsExpanded = _isExpanded;

                // Copy不了ImageSource類型
                copyRoomRequest.AgentPortrait = roomRequest.AgentPortrait;
                copyRoomRequest.AgentOrgPortrait = roomRequest.AgentOrgPortrait;

                // 備份到歷史記錄，方便取消時restore
                this.__editRoomRequestHistory.Add(copyRoomRequest);

                roomRequest.IsEdit = true;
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
                    bool isCancelled = oldValue == newValue ? true : MessageBox.Show(Lang.msgConfirmSaveOrNotBeforeExit, Lang.global_txtAskConfirm, MessageBoxButton.YesNo) != MessageBoxResult.Yes;

                    if (isCancelled) {
                        // 恢復數據后，顯示展開狀態（Copy備份，都是不展開）
                        var _isExpanded = roomRequest.IsExpanded;
                        RollsMary.Share.Utils.CopyClassProperties(historyRoomRequest, ref roomRequest);
                        this.__editRoomRequestHistory.Remove(item => item.RowId == historyRoomRequest.RowId);

                        roomRequest.IsExpanded = _isExpanded;
                        roomRequest.IsEdit = false;
                    } else {
                        this.SelectedRoomRequest = roomRequest;
                        this.SaveCommand.Execute(roomRequest);
                    }
                }
            }
        }

        public void TestModeButton_Click(object sender, RoutedEventArgs e) {
            if (!this.IsSaveEnabled) {
                ShowMessage(DialogType.Caution, Lang.global_msgUNAUTHORIZED);
            } else if (MessageBox.Show(Lang.msgTestMode, string.Empty, MessageBoxButton.YesNo) == MessageBoxResult.Yes) {
                Check_ActionCodeProcess("UPDATE", new ModelBase() { bData = "TestMode" }, FunctionCd);
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pParam?.bData?.Equals("TestMode") == true) {
                this.SetTestMode();
            }
        }

        private async void SetTestMode() {
            this.IsBusy = true;

            var _rp = await Task.Run(() => this.SetDeptRequsetRoomTestMode());

            if (_rp?.msg == "OK") {
                this.LoadData();
            } else {
                if (_rp != null)
                    ShowMessage(DialogType.Error, _rp.msg);

                this.IsBusy = false;
            }
        }

        private SetDeptRequsetRoomTestModeRp SetDeptRequsetRoomTestMode() {
            try {
                var _rt = new SetDeptRequsetRoomTestModeRt {
                    pRequestDept = this.__deptCd,
                    pUpdBy = this.UpdateUserRid.GetValueOrDefault(0),
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp,
                };

                return this.__repositoty.SetDeptRequsetRoomTestMode(_rt);
            } catch (Exception e) {
                return new SetDeptRequsetRoomTestModeRp {
                    msg = e.Message
                };
            }
        }
        #endregion

        #region 打電話給跟進同事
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
            if (roomRequest != null) {
                var _wMainCompNo = LoginInfo.wCompMainNo;
                var _wTelExt_Out = LoginInfo.wExt.ToString();
                var _wTelExt_In = LoginInfo.TelExt;
                var _wAgentCodeIn = roomRequest.FollowedStaffRid?.ToString();
                var _wTel = roomRequest.FollowedStaffTel;
                var _wCountryCode = roomRequest.FollowedStaffTelCountryCd;


                this.ClickToDial(_wAgentCodeIn, _wMainCompNo, _wTelExt_Out, _wTelExt_In, _wTel, _wCountryCode);
            }
        }

        public void DailToApplyStaff(RoomRequestModel<RoomResponseViewModel> roomRequest) {
            if (roomRequest != null) {
                var _wMainCompNo = LoginInfo.wCompMainNo;
                var _wTelExt_Out = LoginInfo.wExt.ToString();
                var _wTelExt_In = LoginInfo.TelExt;
                var _wAgentCodeIn = roomRequest.ApplyStaffRid?.ToString();
                var _wTel = roomRequest.ApplyStaffTel;
                var _wCountryCode = roomRequest.ApplyStaffTelCountryCd;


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

        #region WeChat
        private Window __wechat;
        private XMPPChatService __xmpp;
        private string __deptCd_CRM; // 登錄部門簡寫

        private void InitialWeChat() {
            __xmpp = XMPPChatService.GetSingleton();
            __xmpp.NewGroupChatMessage += OnNewGroupChatMessage;
            __xmpp.UserLeaveRoom += OnUserLeaveRoom;
            __xmpp.Error += OnIMError;
            var _dept_crm = SysInfo.Department
                            .Where(x => (x.wUserLineGrp ?? string.Empty) == LoginInfo.wLineGrp && x.wIsRealDept == 'Y' && x.wCode?.ToUpper() == LoginInfo.wDept?.ToUpper())
                            .Select(x => x.wDeptCode_CRM).FirstOrDefault();
            __deptCd_CRM = _dept_crm.IsNull(LoginInfo.wDept?.ToUpper());
        }

        private void OnIMError(string meesage) {
            //ShowMessage(DialogType.Error, meesage);
        }

        private void CleanupWeChat() {
            if (__xmpp != null) {
                __xmpp.NewGroupChatMessage -= OnNewGroupChatMessage;
                __xmpp.UserLeaveRoom -= OnUserLeaveRoom;
                __xmpp = null;
            }
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        private void OnNewGroupChatMessage(RollsMary.Share.IM.Model.User user, string roomid, string message, string[] fileIDs, DateTime stamp) {
            var _requestNo = roomid.Substring(roomid.IndexOf("_") + 1);
            var _reqRoom = RoomRequestLst.FirstOrDefault(item => String.Compare(item.RequestNo, _requestNo, true) == 0);
            if (_reqRoom != null) {
                try {
                    if (user.Dept == __deptCd_CRM) {
                        _reqRoom.RoomResponse.UnreadMessageCount = 0;
                    } else {
                        _reqRoom.RoomResponse.UnreadMessageCount += 1;
                    }

                    var _msg = new IMChatMessageModel {
                        IMChatTime = stamp,
                        IMChatDept = user.Dept,
                        IMChatNickName = user.Name + ": ",
                        IMChatMessage = $"{message}{(fileIDs != null ? RollsMary.Share.IM.Resources.Lang.txtPhoto_IM : string.Empty)}"
                    };

                    if (_reqRoom.RoomResponse.IMChatMessageLst.All(x => x.IMChatTime <= _msg.IMChatTime)) {
                        _reqRoom.RoomResponse.IMChatMessageLst.Insert(0, _msg);
                        if (_reqRoom.RoomResponse.IMChatMessageLst.Count > 3)
                            _reqRoom.RoomResponse.IMChatMessageLst.RemoveAt(3);
                    }
                } catch (Exception) {

                } finally {

                }
            }
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        private void OnUserLeaveRoom(RollsMary.Share.IM.Model.User user, string roomid) {
            var _requestNo = roomid.Substring(roomid.IndexOf("_") + 1);
            var _reqRoom = RoomRequestLst.FirstOrDefault(item => item.RequestNo == _requestNo);
            if (_reqRoom != null) {
                if (user.Dept == __deptCd_CRM) {
                    _reqRoom.RoomResponse.UnreadMessageCount = 0;
                }
            }
        }

        // 進入聊天室
        private void EnterRoom(params RoomRequestModel<RoomResponseViewModel>[] list) {
            if (list?.Length > 0) {
                var _cancelToken = new CancellationTokenSource();
                this.WechatTokenLst.Add(_cancelToken);

                Task.Factory.StartNew(state => {
                    var _token = state as CancellationTokenSource;

                    foreach (var item in list.Where(item => item != null)) {
                        if (_token.Token.IsCancellationRequested) {
                            break;
                        } else {
                            Debug.WriteLine(item.AgentCName);

                            // 未讀信息數量
                            item.RoomResponse.UnreadMessageCount = (ulong)__xmpp.GetUnreadMessageCount(item.RowId, LoginInfo.wUserRid ?? 0, item.RequestNo, LoginInfo.wUserId, __deptCd_CRM);
                            // 進入聊天室
                            __xmpp.EnterRoom(__deptCd_CRM + "_" + LoginInfo.wUserId + "_" + LoginInfo.wCName, XMPPHelper.RoomId_Prefix + item.RequestNo);
                        }
                    }

                    try {
                        if (this.WechatTokenLst.Contains(_token))
                            this.WechatTokenLst.Remove(_token);
                    } catch { }
                }, _cancelToken, _cancelToken.Token);
            }
        }

        public void WeChatButton_Click(RoomRequestModel<RoomResponseViewModel> requestRoom) {
            var _reqRoom = requestRoom;
            // 記錄上一次wechat窗口位置，新窗口load完變釋放掉
            var _wechat = this.__wechat;
            var _nickname = __deptCd_CRM + "_" + LoginInfo.wUserId + "_" + LoginInfo.wCName;
            this.__wechat?.Close();
            this.__wechat = new WeChatWindow(LoginInfo.wUserId, _nickname);
            // 在原來的位置顯示新聊天窗口
            this.__wechat.Loaded += (sender, e) => {
                if (_wechat != null) {
                    var window = sender as Window;
                    window.Top = _wechat.Top;
                    window.Left = _wechat.Left;
                    _wechat = null;
                }
            };
            this.__wechat.Closed += (sender, e) => {
                //触发一次离开chatroom事件，用于更新部门其他用户的未读数
                __xmpp.ExitRoom(XMPPHelper.RoomId_Prefix + _reqRoom.RequestNo);
                // 進入聊天室
                __xmpp.EnterRoom(_nickname, XMPPHelper.RoomId_Prefix + _reqRoom.RequestNo);
                // 窗口已關閉
                _reqRoom.RoomResponse.IsIMChatOpened = false;
                // 重設未讀數量
                Task.Run(() => {
                    __xmpp.SetUserReadMessageByRoomId(_reqRoom.RowId, _reqRoom.RequestNo, LoginInfo.wUserRid ?? 0, LoginInfo.wUserId, __deptCd_CRM);
                });

                var _room = this.RoomRequestLst.FirstOrDefault(item => item.RequestNo == _reqRoom.RequestNo);
                if (_room != null)
                    _room.RoomResponse.UnreadMessageCount = 0;

                this.__wechat = null;
            };

            Messenger.Default.Send<Tuple<string, string>>(new Tuple<string, string>(_reqRoom.RequestNo, string.Format($"{{0}} - {Lang.txtRoomBookSpoken}", _reqRoom.RequestNo)), "WeChat_Title");

            this.__wechat.Show();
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

            this.__sortRule = string.IsNullOrWhiteSpace(propertyName) ? null : $"{propertyName} {(direction == ListSortDirection.Ascending ? "ASC" : "DESC")}";

            this.FilterButton_Click(null, null);
        }
        #endregion

        #region Load Room Response Data
        // 界面懶加載Loaded事件調用，如果RoomResponseLst不為空，不去加載數據
        public void LoadRoomResponseData(RoomRequestModel<RoomResponseViewModel> roomRequest) {
            if (roomRequest?.RowId > 0) {
                roomRequest.IsLoaded = true;

                if (roomRequest.RoomResponse.RoomResponseLst.Count == 0)
                    this.LoadRoomResponseData(new[] { roomRequest });
            }
        }

        // 界面懶加載Unloaded事件調用
        public void UnloadRoomResponseData(RoomRequestModel<RoomResponseViewModel> roomRequest) {
            if (roomRequest != null) {
                roomRequest.IsLoaded = false;
            }
        }

        // 異步加載RoomResponse
        // Save
        // Expand Item
        // Expand List
        // 界面Loaded
        // SignalR
        private void LoadRoomResponseData(RoomRequestModel<RoomResponseViewModel>[] list) {
            if (list?.Length > 0) {
                var _cancelToken = new CancellationTokenSource();
                this.RoomRepTokenLst.Add(_cancelToken);

                Task.Factory.StartNew(state => {
                    var _token = state as CancellationTokenSource;

                    foreach (var item in list.Where(item => item.RowId > 0)) {
                        if (_token.Token.IsCancellationRequested) {
                            break;
                        } else {
                            item.RoomResponse.LoadData();
                        }
                    }

                    try {
                        if (this.RoomRepTokenLst.Contains(_token))
                            this.RoomRepTokenLst.Remove(_token);
                    } catch { }
                }, _cancelToken, _cancelToken.Token);
            }
        }
        #endregion

        #region Load Data
        /// <summary>
        /// 更新指定列表中的記錄
        /// (有跟沒有都要去load一次數據，load到數據后如果有記錄就更新，沒有的話就看selectedate是不是入住日期，如果是，則add new，搜索加上lst的搜索條件)
        /// </summary>
        /// <param name="deptRoomReqRid">記錄RowID</param>
        /// <param name="updateSubRecord">是否同時更新Sub Record</param>
        public async void LoadData(long deptRoomReqRid, bool updateSubRecord) {
            var roomRequest = this.RoomRequestLst.FirstOrDefault(item => item.RowId == deptRoomReqRid);

            if (roomRequest != null)
                await this.LoadData(roomRequest, deptRoomReqRid);

            if (roomRequest != null && updateSubRecord)
                this.LoadRoomResponseData(new[] { roomRequest });
        }

        // 訂房記錄Link Button Click Filter Record
        public void LoadData(string requestNo) {
            var _requestNo = this.FilterLst.First(item => item.Name == "RequestNo");
            if (_requestNo != null) {
                _requestNo.Text = requestNo;
                this.LoadData();
            }
        }

        // Save、Response Message、SignalR
        private async Task LoadData(RoomRequestModel<RoomResponseViewModel> roomRequest, long pDeptRequestRid) {
            var _rp = await Task.Run(() => this.LoadDeptRequestRoomByRowId(pDeptRequestRid, roomRequest != null));
            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    if (roomRequest != null) {
                        this.SetRoomRequestModel(ref roomRequest, _rp.wLst.First());
                    } else {
                        // 此處要判斷集合是否有此record，否則新增會出現兩條record(main and sub record都推送一次)
                        var _result = this.SetRoomRequestModel(_rp.wLst.First());
                        if (this.RoomRequestLst.FirstOrDefault(item => item.RowId == _result.RowId) == null)
                            this.RoomRequestLst.Add(_result);
                    }
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, _rp.msg);
            }
        }

        private GetDeptRequestRoomLstRp LoadDeptRequestRoomByRowId(long pDeptRequestRid, bool isRecordExists) {
            try {
                var _filter = new List<string> { $"pDeptReqRoomRid=\"{pDeptRequestRid}\"" };
                if (!isRecordExists) {
                    _filter.AddRange(this.GetFilter());
                }
                //else {
                //    _filter.Add($"pDeptCd=\"{this.__deptCd}\"");
                //}

                return this.LoadDeptRequestRoom(1, 15, _filter.ToArray(), null);
            } catch (Exception e) {
                return new GetDeptRequestRoomLstRp { msg = e.Message };
            }
        }

        public void LoadData() {
            var _filter = this.GetFilter();

            this.LoadData(_filter, this.__sortRule);
        }

        private void LoadData(string[] filters, string sortRule) {
            List<Option> _agentIdentityLst = null;
            ObservableCollection<Option> _hotelLst = null;
            ObservableCollection<Option> _deptLst = null;
            ObservableCollection<Option> _eventLst = null;
            GetHotelRoom_BookingResult[] _hotelRoomLst = null;
            GetDeptRequestRoomLstRp _lstRp = null;
            GetDeptReqRoomSummaryRp _sumRp = null;

            this.IsBusy = true;

            this.WechatTokenLst.ForEach(item => item.Cancel());
            this.RoomRepTokenLst.ForEach(item => item.Cancel());

            this.__bgWorker?.CancelAsync();
            this.__bgWorker = BgWorker.DoWork(
                () => Parallel.Invoke(
                        () => _hotelLst = this.__isInitial ? HotelLst.Get(null, false) : null,
                        () => _hotelRoomLst = this.__isInitial ? HotelRoomLst.Get() : null, // 初始化獲取一次所有房間類型名稱
                        () => _agentIdentityLst = this.__isInitial ? this.LoadAgentIdentity() : null,
                        () => _deptLst = this.__isInitial ? this.LoadDeptData() : null,
                        () => _eventLst = this.__isInitial ? this.LoadEventData() : null,
                        () => _lstRp = this.LoadDeptRequestRoom(this.PageVM.PageNum, this.PageVM.PageSize, filters, sortRule),
                        () => _sumRp = this.LoadDeptReqRoomSummary(filters)
                    ),
                () => {
                    this.LoadRequestStatusLst(this.__isInitial);
                    this.LoadDeptStatusLst(this.__isInitial);
                    this.LoadEventTypeLst(this.__isInitial);
                    this.LoadAgentIdentityDataCallback(_agentIdentityLst, this.__isInitial);
                    this.LoadDeptDataCallback(_deptLst, this.__isInitial);
                    this.LoadDeptRequestRoomCallback(_lstRp);
                    this.LoadDeptReqRoomSummaryCallback(_sumRp);
                    this.SetPage(_lstRp);
                    this.SetFilterLst(this.__isInitial);

                    this.__isInitial = false;
                    this.IsExpandedAll = false;
                    this.IsBusy = false;
                },
                e => {
                    this.IsBusy = false;

                    ShowMessage(DialogType.Error, e.Message);
                }
            );
        }

        private void LoadRequestStatusLst(bool shouldUpdateLst = false) {
            if (shouldUpdateLst) {
                var statusLst = RequestRoomStatusLst.Get();

                this.RespStatusLst.Clear();
                this.RespStatusLst.AddRange(statusLst);

                var filter = this.FilterLst.FirstOrDefault(item => item.Name == "RequestSatus");
                // filter的狀態需要加一個全部
                if (filter != null) {
                    var list = new ObservableCollection<Option>(statusLst.Select(item => new Option { Key = item.Key, Title = item.Title }));
                    list.Insert(0, new Option { Key = string.Empty, Title = string.Empty });
                    filter.ItemLst = list;
                }
            }
        }

        private void LoadDeptStatusLst(bool shouldUpdateLst = false) {
            if (shouldUpdateLst) {
                var statusLst = Helper.OptionLst.DeptStatusLst.Get();

                this.DeptStatusLst.Clear();
                this.DeptStatusLst.AddRange(statusLst);

                var filter = this.FilterLst.FirstOrDefault(item => item.Name == "DeptStatus");
                // filter的狀態需要加一個全部
                if (filter != null) {
                    var list = new ObservableCollection<Option>(statusLst.Select(item => new Option { Key = item.Key, Title = item.Title }));
                    list.Insert(0, new Option { Key = string.Empty, Title = string.Empty });
                    filter.ItemLst = list;
                }
            }
        }

        private List<Option> LoadAgentIdentity() {
            var _lst = new List<Option> { new Option() { Key = string.Empty, Title = string.Empty, wDescr = "#b9a46d" } };

            var _rt = new GetDeptRoomOptionsRt {
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repositoty.GetDeptRoomOptions(_rt);
            if (_rp?.msg == "OK" && _rp.Options?.AccountTypeLst?.Length > 0) {
                _lst.AddRange(_rp.Options.AccountTypeLst.Select(item => new Option { Key = item.wCode, Title = item.wTitle, wDescr = item.wBackground }));
            }

            return _lst;
        }

        private void LoadAgentIdentityDataCallback(IEnumerable<Option> agentIdentityLst, bool shouldUpdateLst = false) {
            if (shouldUpdateLst) {
                this.AgentIdentityLst.Clear();
                this.AgentIdentityLst.AddRange(agentIdentityLst.Select(item => new Option { Key = item.Key, Title = item.Title, Color = new SolidColorBrush((Color)ColorConverter.ConvertFromString(item.wDescr)) }));
            }
        }

        private ObservableCollection<Option> LoadDeptData() {
            var _deptLst = RequestRoomDeptLst.Get(true);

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

        private void LoadEventTypeLst(bool shouldUpdateLst = false) {
            if (shouldUpdateLst) {
                this.SetFilterEventLst();
            }
        }

        private GetDeptRequestRoomLstRp LoadDeptRequestRoom(int pPageNum, int pPageSize, string[] filters, string sortRule) {
            try {
                string pFilterXML = $"<Filter {string.Join(" ", filters?.Where(filter => !string.IsNullOrWhiteSpace(filter)))} />";
                var _rt = new GetDeptRequestRoomLstRt {
                    pFilterXML = pFilterXML,
                    bSort = sortRule,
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
            if (rp?.msg == "OK") {
                this.__editRoomRequestHistory.Clear();
                this.RoomRequestLst.Clear();

                if (rp.wLst?.Length > 0) {
                    var list = rp.wLst.Select(result => this.SetRoomRequestModel(result)).Where(item => item.RowId > 0).ToArray();
                    this.RoomRequestLst.AddRange(list);

                    EnterRoom(list);
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }

                Helper.Utils.GCCollection(10000);
            } else {
                ShowMessage(DialogType.Error, rp.msg);
            }
        }

        private GetDeptReqRoomSummaryRp LoadDeptReqRoomSummary(string[] filters) {
            try {
                string pFilterXML = $"<Filter {string.Join(" ", filters?.Where(filter => !string.IsNullOrWhiteSpace(filter)))} />";
                var _rt = new GetDeptReqRoomSummaryRt {
                    pFilterXML = pFilterXML,
                    bIp = LoginInfo.wCurrentIp
                };

                return this.__repositoty.GetDeptReqRoomSummary(_rt);
            } catch (Exception e) {
                return new GetDeptReqRoomSummaryRp { msg = e.Message };
            }
        }

        private void LoadDeptReqRoomSummaryCallback(GetDeptReqRoomSummaryRp rp) {
            if (rp?.msg == "OK") {
                this.UnFollowedQty = rp.wUnFollowedQty;
                this.UnCompletedQty = rp.wUnCompletedQty;
                this.UnGetKeyQty = rp.wUnGetKeyQty;
            } else {
                ShowMessage(DialogType.Error, rp.msg);
            }
        }

        public async void LoadDeptReqRoomSummary() {
            var _rp = await Task.Run(() => this.LoadDeptReqRoomSummary(this.GetFilter()));
            this.LoadDeptReqRoomSummaryCallback(_rp);
        }

        private void SetPage(GetDeptRequestRoomLstRp rp) {
            if (rp?.wLst?.Length > 0) {
                this.PageVM.TotalRecord = rp.wLst[0].wRecordCount;
            } else {
                this.PageVM.TotalRecord = 0;
                this.PageVM.PageNum = 0;
            }
        }

        // 戶口頭像
        public async void LoadAgentPortrait(RoomRequestModel<RoomResponseViewModel> pRoomRequest) {
            // 有縮略圖且原圖未加載過
            if (!string.IsNullOrWhiteSpace(pRoomRequest?.AgentCodeIn) && pRoomRequest.AgentPortrait != null && !pRoomRequest.IsOrgPortraitLoaded) {
                var _rt = new GetAgentPortraitForDeptRoomRt {
                    pAgentCodeIn = pRoomRequest.AgentCodeIn,
                    pSizeType = 'M'
                };
                var _rp = await Task.Run(() => __repositoty.GetAgentPortraitForDeptRoom(_rt));

                if (_rp?.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        var _buffer = _rp.wLst.FirstOrDefault()?.wAgentPortrait?.ToArray();
                        if (_buffer?.Length > 0) {
                            foreach (var item in this.RoomRequestLst.Where(item => item.AgentCodeIn == pRoomRequest.AgentCodeIn)) {
                                item.AgentOrgPortrait = this.ConverteToBitmapImage(_buffer);
                                item.IsOrgPortraitLoaded = true;
                            }
                        }
                    }
                } else {
                    if (_rp != null)
                        ShowMessage(DialogType.Error, _rp.msg);
                }
            }
        }
        #endregion

        private SetDeptRequsetRoomRp SaveDeptRequestRoom(RoomRequestModel<RoomResponseViewModel> pRoomRequest, char pActionType) {
            try {
                var _rt = new SetDeptRequsetRoomRt {
                    bActionType = pActionType,
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp,
                    pSetDeptReqRoomModel = new[] { this.SetDeptRequsetRoomResult(pRoomRequest, pActionType) }
                };

                return this.__repositoty.SetDeptRequsetRoom(_rt);
            } catch (Exception e) {
                return new SetDeptRequsetRoomRp { msg = e.Message };
            }
        }

        private SetDeptRequsetRoomResult SetDeptRequsetRoomResult(RoomRequestModel<RoomResponseViewModel> result, char pActionType) {
            return new SetDeptRequsetRoomResult {
                RowID = pActionType == 'I' ? 0 : result.RowId,
                wAgentCodeIn = result.AgentCodeIn,
                wHotelRid = result.HotelRid ?? 0,
                wRoomRid = 0, // 2019-02-24：OP#25033，Main Record拎走房間類型
                wBigBedQty = result.BigBedRoomQty,
                wTwinBedQty = result.DoubleBedRoomQty,
                wSuiteRoom1Qty = result.SuiteRoom1Qty,
                wSuiteRoom2Qty = result.SuiteRoom2Qty,
                wSuiteRoom3Qty = result.SuiteRoom3Qty,
                wDayOfStay = result.DateOffset,
                wStartDate = result.CheckInDate.GetValueOrDefault(),
                wEndDate = result.CheckOutDate.GetValueOrDefault(),
                wRemark = result.Remark,
                wRequestDepartment = pActionType == 'I' ? this.__deptCd : result.RequestDeptCd,
                wRequestNo = pActionType == 'I' ? "" : result.RequestNo,
                wRespFlag = 'Y',
                wDeptFollowedCode = result.FollowedDeptCd,
                wStaffFollowedRid = result.FollowedStaffRid.GetValueOrDefault(0),
                wApplyDepartment = result.ApplyDeptCd,
                wApplyStaffRid = result.ApplyStaffRid.GetValueOrDefault(0),
                wStatus = pActionType == 'I' ? "A" : result.Status,
                wCrtBy = pActionType == 'I' ? this.UpdateUserRid.GetValueOrDefault(0) : result.CrtByRid,
                wCrtDt = pActionType == 'I' ? DateTime.Now : result.CrtDt,
                wUpdBy = this.UpdateUserRid.GetValueOrDefault(0),
                wUpdDt = DateTime.Now,
                wEventRid = result.EventRid,
                wIsNewReqRoom = result.IsNewRequest ? 'Y' : 'N',
                wIsCancel = result.IsCancel ? 'Y' : 'N',
                wGUID = result.GUID,
                wIsTestMode = result.IsTestMode ? 'Y' : 'N',
                wIsExtRoom = 'N'
            };
        }

        private RoomRequestModel<RoomResponseViewModel> SetRoomRequestModel(GetDeptRequestRoomLstResult result) {
            var roomReq = new RoomRequestModel<RoomResponseViewModel>(result.wApplyDepartment, result.wRequestDepartment, result.wFollowedDeptCode, result.wEventRid, this.__eventLst);

            if (result != null) {
                roomReq.RowId = result.RowID;
                roomReq.AgentCodeIn = result.wAgentCodeIn;
                roomReq.AgentCode_Display = result.wAgentCode_Display;
                roomReq.AgentCName = result.wAgentCode_Name;
                roomReq.AgentIdentity = result.wAgentIdentity;
                roomReq.AgentLevel = result.wAgentLevel;
                roomReq.AgentPortrait = this.ConverteToBitmapImage(result.wAgentPortrait?.ToArray());
                roomReq.ImportantLevel = result.wImportantLevel;
                roomReq.TotalRollingAmt = result.wTotalRollingAmt / 10000; // 單位【萬】
                roomReq.TotalBookedRoomQty = result.wTotalBookedRoomQty;
                roomReq.IsExtRoom = result.wIsExtRoom == 'Y';
                roomReq.RequestNo = result.wRequestNo;
                roomReq.EventType = result.wEventType;
                roomReq.HotelRid = result.wHotelRid;
                roomReq.BigBedRoomQty = result.wBigBedQty;
                roomReq.DoubleBedRoomQty = result.wTwinBedQty;
                roomReq.SuiteRoom1Qty = result.wSuiteRoom1Qty;
                roomReq.SuiteRoom2Qty = result.wSuiteRoom2Qty;
                roomReq.SuiteRoom3Qty = result.wSuiteRoom3Qty;
                roomReq.CheckInDate = result.wStartDate;
                roomReq.CheckOutDate = result.wEndDate;
                roomReq.FollowedStaffRid = result.wFollowedStaffRid;
                roomReq.FollowedStaffTel = result.wFollowedStaffTel;
                roomReq.FollowedStaffTelExt = result.wFollowedStaffTelExt;
                roomReq.FollowedStaffTelCountryCd = result.wFollowedStaffTelCountryCd;
                roomReq.ApplyStaffRid = result.wApplyStaffRid;
                roomReq.ApplyStaffTel = result.wApplyStaffTel;
                roomReq.ApplyStaffTelExt = result.wApplyStaffTelExt;
                roomReq.ApplyStaffTelCountryCd = result.wApplyStaffTelCountryCd;
                roomReq.Remark = result.wRemark;
                roomReq.RequestStatus = result.wReqStatus;
                roomReq.Status = result.wStatus;
                roomReq.RequestRoomQty = result.wRequestRoomQty;
                roomReq.UnCompletedRoomQty = result.wUnCompletedRoomQty;
                roomReq.CancelledRoomQty = result.wCancelledRoomQty;
                roomReq.CompletedNotReqRoomQty = result.wCompletedNotReqRoomQty;
                roomReq.CompletedReqRoomQty = result.wCompletedReqRoomQty;
                roomReq.CompletedRoomQty = result.wCompletedRoomQty;
                roomReq.AgentReqRoomQty = result.wAgentReqRoomQty;
                roomReq.IsNewRequest = result.wIsNewReqRoom == 'Y';
                roomReq.IsCancel = result.wIsCancel == 'Y';
                roomReq.IsEditabled = result.wIsBookingExpired != 'Y';
                roomReq.CrtDt = result.wCrtDt;
                roomReq.CrtByRid = result.wCrtBy;
                roomReq.CrtByCName = result.wCrtByCName;
                roomReq.CrtByEName = result.wCrtByEName;
                roomReq.UpdDt = result.wUpdDt;
                roomReq.UpdByRid = result.wUpdBy;
                roomReq.UpdByCName = result.wUpdByCName;
                roomReq.UpdByEName = result.wUpdByEName;
                roomReq.GUID = result.wGUID;
                roomReq.IsTestMode = result.wIsTestMode == 'Y';
            }

            return roomReq;
        }

        private void SetRoomRequestModel(ref RoomRequestModel<RoomResponseViewModel> roomReq, GetDeptRequestRoomLstResult result) {
            if (result != null) {
                if (roomReq == null)
                    roomReq = new RoomRequestModel<RoomResponseViewModel>(result.wApplyDepartment, result.wRequestDepartment, result.wFollowedDeptCode, result.wEventRid, this.__eventLst);

                roomReq.IsEdit = false;
                roomReq.RowId = result.RowID;
                roomReq.AgentCodeIn = result.wAgentCodeIn;
                roomReq.AgentCode_Display = result.wAgentCode_Display;
                roomReq.AgentCName = result.wAgentCode_Name;
                roomReq.AgentIdentity = result.wAgentIdentity;
                roomReq.AgentLevel = result.wAgentLevel;
                roomReq.AgentPortrait = this.ConverteToBitmapImage(result.wAgentPortrait?.ToArray());
                roomReq.ImportantLevel = result.wImportantLevel;
                roomReq.TotalRollingAmt = result.wTotalRollingAmt / 10000; // 單位【萬】
                roomReq.TotalBookedRoomQty = result.wTotalBookedRoomQty;
                roomReq.IsExtRoom = result.wIsExtRoom == 'Y';
                roomReq.RequestNo = result.wRequestNo;
                roomReq.EventType = result.wEventType;
                roomReq.HotelRid = result.wHotelRid;
                roomReq.BigBedRoomQty = result.wBigBedQty;
                roomReq.DoubleBedRoomQty = result.wTwinBedQty;
                roomReq.SuiteRoom1Qty = result.wSuiteRoom1Qty;
                roomReq.SuiteRoom2Qty = result.wSuiteRoom2Qty;
                roomReq.SuiteRoom3Qty = result.wSuiteRoom3Qty;
                roomReq.CheckInDate = result.wStartDate;
                roomReq.CheckOutDate = result.wEndDate;
                roomReq.FollowedStaffRid = result.wFollowedStaffRid;
                roomReq.FollowedStaffTel = result.wFollowedStaffTel;
                roomReq.FollowedStaffTelExt = result.wFollowedStaffTelExt;
                roomReq.FollowedStaffTelCountryCd = result.wFollowedStaffTelCountryCd;
                roomReq.ApplyStaffRid = result.wApplyStaffRid;
                roomReq.ApplyStaffTel = result.wApplyStaffTel;
                roomReq.ApplyStaffTelExt = result.wApplyStaffTelExt;
                roomReq.ApplyStaffTelCountryCd = result.wApplyStaffTelCountryCd;
                roomReq.Remark = result.wRemark;
                roomReq.RequestStatus = result.wReqStatus;
                roomReq.Status = result.wStatus;
                roomReq.RequestRoomQty = result.wRequestRoomQty;
                roomReq.UnCompletedRoomQty = result.wUnCompletedRoomQty;
                roomReq.CancelledRoomQty = result.wCancelledRoomQty;
                roomReq.CompletedNotReqRoomQty = result.wCompletedNotReqRoomQty;
                roomReq.CompletedReqRoomQty = result.wCompletedReqRoomQty;
                roomReq.CompletedRoomQty = result.wCompletedRoomQty;
                roomReq.AgentReqRoomQty = result.wAgentReqRoomQty;
                roomReq.IsNewRequest = result.wIsNewReqRoom == 'Y';
                roomReq.IsCancel = result.wIsCancel == 'Y';
                roomReq.IsEditabled = result.wIsBookingExpired != 'Y';
                roomReq.CrtDt = result.wCrtDt;
                roomReq.CrtByRid = result.wCrtBy;
                roomReq.CrtByCName = result.wCrtByCName;
                roomReq.CrtByEName = result.wCrtByEName;
                roomReq.UpdDt = result.wUpdDt;
                roomReq.UpdByRid = result.wUpdBy;
                roomReq.UpdByCName = result.wUpdByCName;
                roomReq.UpdByEName = result.wUpdByEName;
                roomReq.GUID = result.wGUID;
                roomReq.ApplyDeptCd = result.wApplyDepartment;
                roomReq.IsTestMode = result.wIsTestMode == 'Y';
            }
        }

        private BitmapImage ConverteToBitmapImage(byte[] _fileData) {
            if (_fileData?.Length > 0) {
                try {
                    var ms = new MemoryStream(_fileData);
                    ms.Seek(0, SeekOrigin.Begin);
                    var _img = new BitmapImage();
                    _img.BeginInit();
                    _img.StreamSource = ms;
                    _img.EndInit();

                    return _img;
                } catch {
                    return null;
                }
            } else {
                return null;
            }
        }
    }
}
