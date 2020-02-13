using CRM.Booking.BookingService;
using CRM.Booking.Helper.OptionLst;
using CRM.Booking.Model;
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
using System.Windows.Input;
using System.Windows.Media.Imaging;
using System.Xml.Linq;

namespace CRM.Booking.ViewModel.DeptRequestRoom {
    public sealed class RoomRequestViewModel : DeptRoomBase {
        private string __dailGuid; // 撥號標識，用於重撥
        private string __dailAgentCodeIn; // 撥號用戶
        private BackgroundWorker __dailWorker; // 撥號線程

        private string __sortRule; // 排序規則（傳到db作為排序參考）
        private BackgroundWorker __bgWorker;
        private List<CancellationTokenSource> WeChatTokenLst { [MethodImpl(MethodImplOptions.Synchronized)] get; } = new List<CancellationTokenSource>();
        private List<CancellationTokenSource> RespRoomTokenLst { [MethodImpl(MethodImplOptions.Synchronized)] get; } = new List<CancellationTokenSource>();
        private List<RoomRequestModel<RoomResponseViewModel>> EditReqRoomHistory { [MethodImpl(MethodImplOptions.Synchronized)] get; } = new List<RoomRequestModel<RoomResponseViewModel>>();

        #region PROPERTY
        private PageNavigatorViewModel __pageVM;
        public PageNavigatorViewModel PageVM {
            get {
                if (__pageVM == null) {
                    __pageVM = new PageNavigatorViewModel { PageSize = 20 };
                    __pageVM.PropertyChanged += (sender, e) => {
                        switch (e.PropertyName) {
                            case nameof(__pageVM.PageSize): // 設置每頁記錄數量，需要重新計算頁碼
                                this.FilterButton_Click(null, null);
                                break;
                            case nameof(__pageVM.PageNum):
                                this.LoadData();
                                break;
                        }
                    };

                }

                return __pageVM;
            }
        }

        public void UnCheckedOtherQtyFilter(string key) => QtyFilterLst.Where(item => item.Key != key).Foreach(item => item.Value.IsSelected = false);
        public ReadOnlyDictionary<string, RoomRequestQtyFilterModel> QtyFilterLst { get; } = new ReadOnlyDictionary<string, RoomRequestQtyFilterModel>(new Dictionary<string, RoomRequestQtyFilterModel> {
            { "UnFollowed", new RoomRequestQtyFilterModel{ } }, // Filter未跟進 / 未跟進數量（需求狀態: 處理中,  部門狀態: 需求申請, 跟進人: 沒有）
            { "UnCompleted", new RoomRequestQtyFilterModel{ } }, // Filter未完成 / 未完成數量（需求狀態: 處理中, 跟進人: 有）
            { "Pending", new RoomRequestQtyFilterModel{ } }, // Filter未取匙 / 未取匙數量（需求狀態:已完成, 部門狀態:確定派房）
            { "T-UnFollowed", new RoomRequestQtyFilterModel{ } },
            { "T-UnCompleted", new RoomRequestQtyFilterModel{ } },
            { "T-Pending", new RoomRequestQtyFilterModel{ } },
            { "P-UnFollowed", new RoomRequestQtyFilterModel{ } },
            { "P-UnCompleted", new RoomRequestQtyFilterModel{ } },
            { "P-Pending", new RoomRequestQtyFilterModel{ } }
        });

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

        // 過濾器入住時間
        private DateTime __selectedDate = DateTime.Today;
        public DateTime SelectedDate {
            get { return __selectedDate; }
            private set {
                if (this.SetValue(ref __selectedDate, value == DateTime.MinValue ? DateTime.Today : value.Date, false)) {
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
        public ObservableCollection<RoomRequestModel<RoomResponseViewModel>> RoomRequestLst { get; } = new ObservableCollection<RoomRequestModel<RoomResponseViewModel>>();

        // 訂房狀態
        public ReadOnlyCollection<Option> RequestStatusLst { get; private set; }

        // 戶口身份
        public ReadOnlyCollection<Option> AgentIdentityLst { get; private set; }

        // 特别事件
        public ReadOnlyCollection<Event> EventLst { get; private set; }

        // 自定義選篩選條件
        public ObservableCollection<FilterModel> ManualFilterLst { get; } = new ObservableCollection<FilterModel>();

        // 篩選條件集合（IsFilterExpanded = true）
        public ObservableCollection<FilterModel> FilterLst { get; } = new ObservableCollection<FilterModel>();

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
            get { return __sortCommand ?? (__sortCommand = new RelayCommand<object>(this.Sort)); }
        }
        #endregion

        #region Constructor
        public RoomRequestViewModel() {
            this.InitialDefaultFilter();
            this.InitialManualFilter();
        }
        #endregion

        #region EVENTS
        public void Reset() {
            // 刷新權限
            this.FunctionCd = wFunctionCd;
            base.ResetCommand();
            this.PageVM.PageNum = 1;
        }

        public void OnLoaded(object sender, RoutedEventArgs e) {
            this.RequestStatusLst = DeptRoomOptions.GetRequestStatusLst(false);
            this.AgentIdentityLst = DeptRoomOptions.GetAgentIdentityTypeLst();
            this.EventLst = DeptRoomOptions.GetEventLst();
            this.SetFilterOptionLst();
            this.InitialWeChat();
            this.Reset();

            // 登录IM
            XMPPChatService.GetSingleton().Login(LoginInfo.wUserId, XMPPHelper.LoginKey);
        }

        public void OnUnloaded(object sender, RoutedEventArgs e) {
            this.__bgWorker?.CancelAsync();
            this.__dailWorker?.CancelAsync();
            this.WeChatTokenLst.ForEach(item => item.Cancel());
            this.RespRoomTokenLst.ForEach(item => item.Cancel());

            this.CleanupWeChat();
            this.RoomRequestLst.Clear();

            // 註銷IM
            XMPPChatService.GetSingleton().Logout();

            DeptRequestRoomBaseModel.CleanUp();

            Helper.Utils.GCCollection(10000);
        }

        public void FilterButton_Click(object sender, RoutedEventArgs e) {
            // 2019-03-08: OP#25886
            var dateFilter = this.FilterLst.First(item => item.Name == "CheckInDate");
            if (dateFilter.DateType == DateType.Day) {
                if (dateFilter.SelectedDate == null) {
                    dateFilter.SelectedDate = this.SelectedDate;
                } else {
                    this.SelectedDate = dateFilter.SelectedDate.Value;
                }
            } else {
                this.SelectedDate = dateFilter.StartDate ?? DateTime.Now.Date;
            }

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
            var _roomReq = new RoomRequestModel<RoomResponseViewModel>(this.LoginDept, this.DeptCd, "ROOM", _eventRid, Guid.NewGuid()) { // 2019-02-23：OP#25033，跟進部門只能為房務部 
                IsEdit = true,
                CheckInDate = DateTime.Today
                //CheckInDate = _event == null || _event.wStartDate < DateTime.Now.Date ? DateTime.Now.Date : _event.wStartDate
            };

            this.RoomRequestLst.Insert(0, _roomReq);
            // }
        }

        public void EditRoomRequest(RoomRequestModel<RoomResponseViewModel> roomRequest) {
            if (roomRequest?.IsEditabled == true) {
                var copyRoomRequest = new RoomRequestModel<RoomResponseViewModel>(roomRequest.ApplyDeptCd, roomRequest.RequestDeptCd, roomRequest.FollowedDeptCd, roomRequest.EventRid, roomRequest.GUID);

                // Copy不Load戶口轉碼
                var _isExpanded = roomRequest.IsExpanded;
                roomRequest.IsExpanded = false;
                RollsMary.Share.Utils.CopyClassProperties(roomRequest, ref copyRoomRequest);
                roomRequest.IsExpanded = _isExpanded;

                // Copy不了ImageSource類型
                copyRoomRequest.AgentPortrait = roomRequest.AgentPortrait;
                copyRoomRequest.AgentOrgPortrait = roomRequest.AgentOrgPortrait;

                // 備份到歷史記錄，方便取消時restore
                this.EditReqRoomHistory.Add(copyRoomRequest);

                roomRequest.IsEdit = true;
            }
        }

        public void CancelEditRoomRequest(RoomRequestModel<RoomResponseViewModel> roomRequest) {
            if (roomRequest == null) {

            } else if (roomRequest.RowId <= 0) {
                this.RoomRequestLst.Remove(roomRequest);
            } else {
                // 恢復顯示舊數據
                var historyRoomRequest = this.EditReqRoomHistory.FirstOrDefault(item => item.RowId == roomRequest.RowId);
                if (historyRoomRequest != null) {
                    string oldValue = JsonConvert.SerializeObject(historyRoomRequest);
                    string newValue = JsonConvert.SerializeObject(roomRequest);
                    bool isCancelled = oldValue == newValue ? true : MessageBox.Show(Lang.msgConfirmSaveOrNotBeforeExit, Lang.global_txtAskConfirm, MessageBoxButton.YesNo) != MessageBoxResult.Yes;

                    if (isCancelled) {
                        // 恢復數據后，顯示展開狀態（Copy備份，都是不展開）
                        var _isExpanded = roomRequest.IsExpanded;
                        RollsMary.Share.Utils.CopyClassProperties(historyRoomRequest, ref roomRequest);
                        this.EditReqRoomHistory.Remove(item => item.RowId == historyRoomRequest.RowId);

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
                if (_rp != null) {
                    ShowMessage(DialogType.Error, _rp.msg);
                }

                this.IsBusy = false;
            }
        }

        private SetDeptRequsetRoomTestModeRp SetDeptRequsetRoomTestMode() {
            try {
                var _rt = new SetDeptRequsetRoomTestModeRt {
                    pRequestDept = this.DeptCd,
                    pUpdBy = this.UpdateUserRid.GetValueOrDefault(0),
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp,
                };

                return Repository.SetDeptRequsetRoomTestMode(_rt);
            } catch (Exception e) {
                return new SetDeptRequsetRoomTestModeRp { msg = e.Message };
            }
        }
        #endregion

        #region FILTER
        // 2019-05-05：OP#25886，需求列表上的Filter(酒店/跟進人/要求人/部門狀態/酒店單編號)預設 為不隱藏
        private void InitialDefaultFilter() {
            this.FilterLst.Add(new FilterModel("EventType", FilterType.ComboBox, 0) { Title = Lang.txtEventTitle, IsManual = false, IsKeyVisible = false, StringFormat = "pEventType=\"{0}\"" });
            this.FilterLst.Add(new FilterModel("CheckInDate", FilterType.Date, 1) { Title = Lang.txtDateTitle, DateType = DateType.Range, StartDate = DateTime.Today, EndDate = default(DateTime?), IsManual = false, StringFormat = "pCheckInDate=\"{0}\" pCheckOutDate=\"{1}\"" });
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

        private void SetFilterOptionLst() {
            var filterNameLst = new[] {
                "EventType",
                "DeptStatus",
                "RequestSatus",
                "Hotel",
                "FollowStaff",
                "RequestStaff"
            };

            foreach (var name in filterNameLst) {
                var filter = this.FilterLst.FirstOrDefault(item => item.Name == name);

                switch (filter?.Name) {
                    case "EventType": // 事件時間中Calendar等有關聯，需要特別處理
                        filter.ItemLst = DeptRoomOptions.GetEventTypeLst();
                        filter.LostFocus += _filter => {
                            if (_filter.SelectedItem == null) {
                                _filter.SelectedItem = _filter.ItemLst?.FirstOrDefault();
                            }
                        };
                        filter.PropertyChanged += (sender, e) => {
                            if (e.PropertyName == nameof(filter.SelectedItem)) {
                                this.EventType_Changed(filter.SelectedItem);
                            }
                        };
                        filter.SelectedItem = filter.ItemLst.FirstOrDefault();
                        break;
                    case "DeptStatus":
                        filter.ItemLst = DeptRoomOptions.GetDeptStatusLst(true);
                        break;
                    case "RequestSatus":
                        filter.ItemLst = DeptRoomOptions.GetRequestStatusLst(true);
                        break;
                    case "Hotel": // 酒店變化，需要Filter房間類型列表
                        filter.PropertyChanged -= HotelFilter_PropertyChanged;
                        filter.PropertyChanged += HotelFilter_PropertyChanged;
                        var regionFilter = this.FilterLst.FirstOrDefault(item => item.Name == "Region");
                        filter.ItemLst = DeptRoomOptions.GetHotelLst(regionFilter?.SelectedItem?.Key, false, true);
                        break;
                    case "FollowStaff": // 選擇了跟進人Filter，要自動添加跟進部門Filter
                        filter.ItemLst = DeptRoomOptions.GetStaffLst("ROOM");
                        break;
                    case "RequestStaff":
                        filter.ItemLst = DeptRoomOptions.GetStaffLst();
                        break;
                }
            }
        }

        public void AddFilter(FilterModel filter) {
            if (filter != null) {
                switch (filter.Name) {
                    case "Region": // 地區變化，需要Filter酒店事列表
                        filter.PropertyChanged -= RegionFilter_PropertyChanged;
                        filter.PropertyChanged += RegionFilter_PropertyChanged;
                        filter.ItemLst = DeptRoomOptions.GetRegionLst(true);
                        break;
                    case "HotelRoom": // 選擇了房間類型Filter，要自動添加酒店Filter
                        this.AddFilter(this.ManualFilterLst.FirstOrDefault(item => item.Name == "Hotel"));
                        var hotelFilter = this.FilterLst.FirstOrDefault(item => item.Name == "Hotel");
                        filter.ItemLst = DeptRoomOptions.GetHotelRoomLst(hotelFilter?.SelectedItem?.KeyID ?? 0);
                        break;
                    case "ImportantLevel":
                        filter.ItemLst = DeptRoomOptions.GetAgentImportantLevelLst(true);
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
                    default:
                        break;
                }

                this.FilterLst.Remove(filter);
                if (filter.IsManual) {
                    this.ManualFilterLst.Add(filter);
                }
            }
        }

        private void RegionFilter_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            var regionFilter = sender as FilterModel;
            if (regionFilter != null) {
                switch (e.PropertyName) {
                    case nameof(regionFilter.SelectedItem):
                        var hotelFilter = this.FilterLst.FirstOrDefault(item => item.Name == "Hotel");
                        if (hotelFilter != null) {
                            hotelFilter.ItemLst = DeptRoomOptions.GetHotelLst(regionFilter.SelectedItem?.Key, false, true);
                            hotelFilter.SelectedItem = null;
                        }
                        break;
                    default:
                        break;
                }
            }
        }

        private void HotelFilter_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            var hotelFilter = sender as FilterModel;
            if (hotelFilter != null) {
                switch (e.PropertyName) {
                    case nameof(hotelFilter.SelectedItem):
                        var hotelRoomFilter = this.FilterLst.FirstOrDefault(item => item.Name == "HotelRoom");
                        if (hotelRoomFilter != null) {
                            hotelRoomFilter.ItemLst = DeptRoomOptions.GetHotelRoomLst(hotelFilter.SelectedItem?.KeyID ?? 0);
                            hotelRoomFilter.SelectedItem = null;
                        }
                        break;
                    default:
                        break;
                }
            }
        }

        private void EventType_Changed(Option @event) {
            if (@event != null) {
                // 優先 / 节日
                if (@event.Key == "PRIORITY" || @event.Key == "HOLIDAY") {
                    var _event = this.EventLst.Where(item => item.wEndDate >= DateTime.Today).OrderBy(item => item.wStartDate).FirstOrDefault();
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
                    dateFilter.EndDate = default(DateTime?);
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
                _filter.Add($"pDeptCd=\"{this.DeptCd}\"");
                _filter.AddRange(this.FilterLst.Select(item => item.ToString()));

                if (this.IsNewOnly)
                    _filter.Add($"pIsNewOnly=\"Y\"");

                if (this.IsHightlyAgent)
                    _filter.Add($"pIsHightlyAgent=\"Y\"");

                _filter.AddRange(this.QtyFilterLst.Where(item => item.Value.IsSelected).Select(item => $"pIs{item.Key}=\"Y\""));
            }

            return _filter.Where(item => !string.IsNullOrWhiteSpace(item)).ToArray();
        }

        public void SetAgentPendingFilter(RoomRequestModel<RoomResponseViewModel> roomReq) {
            var _checkInDate = this.FilterLst.First(item => item.Name == "CheckInDate");
            var _agent = this.FilterLst.First(item => item.Name == "Agent");
            var _requestSatus = this.FilterLst.First(item => item.Name == "RequestSatus");
            var _startDate = roomReq.CheckInDate.GetValueOrDefault(DateTime.Today);

            if (_checkInDate.StartDate != _startDate || _checkInDate.EndDate != null || _agent.Text != roomReq.AgentCode_Old || _requestSatus.SelectedItem?.Key != "P") {
                _checkInDate.StartDate = _startDate;
                _checkInDate.EndDate = null;
                _agent.Text = roomReq.AgentCode_Old;
                _requestSatus.SelectedItem = _requestSatus.ItemLst.First(item => item.Key == "P");

                this.FilterButton_Click(null, null);
            }
        }
        #endregion

        #region OVERRIDE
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
                        this.EditReqRoomHistory.Remove(item => item.RowId == RowId);

                        _roomRequest.RowId = RowId;
                        // 退出Edit狀態
                        _roomRequest.IsEdit = false;
                        // 如果是 Add, 自動打開Response，否則保存原來的狀態
                        _roomRequest.IsExpanded = _actionType == 'I' ? true : _roomRequest.IsExpanded;

                        await this.LoadData(_roomRequest, RowId);

                        // Load回覆信息，必須放在Set _roomRequest.IsExpanded後面，_roomRequest.IsExpanded = true才Load數據
                        this.LoadRoomResponseData(_roomRequest);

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
                () => _rp = Repository.GetDeptRequestRoomReport(_rt),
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
        #endregion

        #region 打電話給跟進同事
        public string AllowCiscoIVR {
            get {
                var __allowCiscoIVR = SysInfo.mSysTable.FirstOrDefault(item => item.wItemCode == "ALLOW_CISCO_IVR" && item.wType == "SYS" && item.wCompNo == LoginInfo.wCompMainNo)?.wValue ?? string.Empty;
                if (string.IsNullOrWhiteSpace(__allowCiscoIVR)) {
                    __allowCiscoIVR = SysInfo.mSysTable.FirstOrDefault(item => item.wItemCode == "ALLOW_CISCO_IVR" && item.wType == "SYS")?.wValue ?? string.Empty;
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
            var _dept_crm = SysInfo.Department.Where(item => (item.wUserLineGrp ?? string.Empty) == LoginInfo.wLineGrp && item.wIsRealDept == 'Y' && item.wCode?.ToUpper() == LoginInfo.wDept?.ToUpper())
                                               .Select(item => item.wDeptCode_CRM).FirstOrDefault();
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
                this.WeChatTokenLst.Add(_cancelToken);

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
                        if (this.WeChatTokenLst.Contains(_token))
                            this.WeChatTokenLst.Remove(_token);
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
        // 異步加載RoomResponse
        // Save
        // Expand Item
        // Expand List
        // 界面Loaded
        // SignalR
        public void LoadRoomResponseData(RoomRequestModel<RoomResponseViewModel> roomRequest) {
            if (roomRequest?.RowId > 0) {
                roomRequest.RoomResponse.LoadData();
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
                this.LoadRoomResponseData(roomRequest);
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
            GetDeptRequestRoomLstRp _rp = null;

            this.IsBusy = true;

            this.WeChatTokenLst.ForEach(item => item.Cancel());
            this.RespRoomTokenLst.ForEach(item => item.Cancel());

            this.__bgWorker?.CancelAsync();
            this.__bgWorker = BgWorker.DoWork(
                () => _rp = this.LoadDeptRequestRoom(this.PageVM.PageNum, this.PageVM.PageSize, filters, sortRule),
                () => {
                    this.LoadDeptRequestRoomCallback(_rp);
                    this.SetPage(_rp);

                    this.IsBusy = false;
                },
                e => {
                    this.IsBusy = false;

                    ShowMessage(DialogType.Error, e.Message);
                }
            );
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

                return Repository.GetDeptRequestRoomLst(_rt);
            } catch (Exception e) {
                return new GetDeptRequestRoomLstRp { msg = e.Message };
            }
        }

        private void LoadDeptRequestRoomCallback(GetDeptRequestRoomLstRp rp) {
            if (rp?.msg == "OK") {
                this.EditReqRoomHistory.Clear();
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

        public GetDeptReqRoomSummaryRt GetSummaryRt() {
            var _filters = this.GetFilter();

            var _filterXML = $"<Filter {string.Join(" ", _filters.Where(filter => !string.IsNullOrWhiteSpace(filter)))} />";
            return new GetDeptReqRoomSummaryRt {
                pTime = DateTime.UtcNow.ToString("yyyy-MM-dd HH:mm:ss"),
                pFilterXML = _filterXML,
                bIp = LoginInfo.wCurrentIp
            };
        }

        private void LoadDeptReqRoomSummaryCallback(GetDeptReqRoomSummaryRp rp) {
            if (rp?.msg == "OK") {
                this.QtyFilterLst["UnFollowed"].Qty = rp.wUnFollowedQty;
                this.QtyFilterLst["UnCompleted"].Qty = rp.wUnCompletedQty;
                this.QtyFilterLst["UnGetKey"].Qty = rp.wUnGetKeyQty;
            } else {
                ShowMessage(DialogType.Error, rp.msg);
            }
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

                var _rp = await Task.Run(() => Repository.GetAgentPortraitForDeptRoom(_rt));
                if (_rp?.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        var _buffer = _rp.wLst[0]?.wAgentPortrait?.ToArray();
                        if (_buffer?.Length > 0) {
                            foreach (var item in this.RoomRequestLst.Where(item => item.AgentCodeIn == pRoomRequest.AgentCodeIn)) {
                                item.AgentOrgPortrait = this.ConvertToBitmapImage(_buffer);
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

                return Repository.SetDeptRequsetRoom(_rt);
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
                wRequestDepartment = pActionType == 'I' ? this.DeptCd : result.RequestDeptCd,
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
            var roomReq = new RoomRequestModel<RoomResponseViewModel>(result.wApplyDepartment, result.wRequestDepartment, result.wFollowedDeptCode, result.wEventRid, result.wGUID);

            if (result != null) {
                roomReq.RowId = result.RowID;
                roomReq.AgentCodeIn = result.wAgentCodeIn;
                roomReq.AgentCode_Old = result.wAgentCode_Old;
                roomReq.AgentCode_Display = result.wAgentCode_Display;
                roomReq.AgentCName = result.wAgentCode_Name;
                roomReq.AgentIdentity = result.wAgentIdentity;
                roomReq.AgentLevel = result.wAgentLevel;
                roomReq.AgentPortrait = this.ConvertToBitmapImage(result.wAgentPortrait?.ToArray());
                roomReq.ImportantLevel = result.wImportantLevel;
                roomReq.ImportantColor = result.wImportantColor;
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
                roomReq.FollowedStaffDeskTel = result.wFollowedStaffDeskTel;
                roomReq.FollowedStaffTel = result.wFollowedStaffTel;
                roomReq.FollowedStaffTelExt = result.wFollowedStaffTelExt;
                roomReq.FollowedStaffTelCountryCd = result.wFollowedStaffTelCountryCd;
                roomReq.ApplyStaffRid = result.wApplyStaffRid;
                roomReq.ApplyStaffDeskTel = result.wApplyStaffDeskTel;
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
                roomReq.IsTestMode = result.wIsTestMode == 'Y';

                if (!string.IsNullOrWhiteSpace(result.wBookedHotelLst)) {
                    var _lst = XElement.Parse(result.wBookedHotelLst).Elements("Hotel").Select(item => new BookedHotelModel { HotelName = item.Attribute("wName").Value, BookedQty = item.Attribute("wRoomQty").Value.TryParse<int>() });
                    roomReq.BookedHotelLst = new ObservableCollection<BookedHotelModel>(_lst);
                }
            }

            return roomReq;
        }

        private void SetRoomRequestModel(ref RoomRequestModel<RoomResponseViewModel> roomReq, GetDeptRequestRoomLstResult result) {
            if (result == null) return;

            if (roomReq == null) {
                roomReq = new RoomRequestModel<RoomResponseViewModel>(result.wApplyDepartment, result.wRequestDepartment, result.wFollowedDeptCode, result.wEventRid, result.wGUID);
            }

            roomReq.IsEdit = false;
            roomReq.RowId = result.RowID;
            roomReq.AgentCodeIn = result.wAgentCodeIn;
            roomReq.AgentCode_Old = result.wAgentCode_Old;
            roomReq.AgentCode_Display = result.wAgentCode_Display;
            roomReq.AgentCName = result.wAgentCode_Name;
            roomReq.AgentIdentity = result.wAgentIdentity;
            roomReq.AgentLevel = result.wAgentLevel;
            roomReq.AgentPortrait = this.ConvertToBitmapImage(result.wAgentPortrait?.ToArray());
            roomReq.ImportantLevel = result.wImportantLevel;
            roomReq.ImportantColor = result.wImportantColor;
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
            roomReq.FollowedStaffDeskTel = result.wFollowedStaffDeskTel;
            roomReq.FollowedStaffTel = result.wFollowedStaffTel;
            roomReq.FollowedStaffTelExt = result.wFollowedStaffTelExt;
            roomReq.FollowedStaffTelCountryCd = result.wFollowedStaffTelCountryCd;
            roomReq.ApplyStaffRid = result.wApplyStaffRid;
            roomReq.ApplyStaffDeskTel = result.wApplyStaffDeskTel;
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
            roomReq.ApplyDeptCd = result.wApplyDepartment;
            roomReq.IsTestMode = result.wIsTestMode == 'Y';

            if (!string.IsNullOrWhiteSpace(result.wBookedHotelLst)) {
                var _lst = XElement.Parse(result.wBookedHotelLst).Elements("Hotel").Select(item => new BookedHotelModel { HotelName = item.Attribute("wName").Value, BookedQty = item.Attribute("wRoomQty").Value.TryParse<int>() });
                roomReq.BookedHotelLst = new ObservableCollection<BookedHotelModel>(_lst);
            }
        }

        private BitmapImage ConvertToBitmapImage(byte[] fileData) {
            if (fileData?.Length > 0) {
                try {
                    var _img = new BitmapImage();
                    _img.BeginInit();
                    _img.StreamSource = new MemoryStream(fileData);
                    _img.EndInit();

                    return _img;
                } catch { }
            }

            return null;
        }
    }
}
