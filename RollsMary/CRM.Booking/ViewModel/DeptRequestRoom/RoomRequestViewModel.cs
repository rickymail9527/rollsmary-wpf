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
        private List<CancellationTokenSource> WeChatTokenLst { [MethodImpl(MethodImplOptions.Synchronized)] get; } = new List<CancellationTokenSource>();
        private List<RoomRequestModel<RoomResponseViewModel>> EditReqRoomHistory { [MethodImpl(MethodImplOptions.Synchronized)] get; } = new List<RoomRequestModel<RoomResponseViewModel>>();

        #region PROPERTY
        private PageNavigatorViewModel __pageVM;
        public PageNavigatorViewModel PageVM {
            get {
                if (__pageVM == null) {
                    __pageVM = new PageNavigatorViewModel();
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

        public ReadOnlyDictionary<string, RoomRequestQtyFilterModel> QtyFilterLst { get; } = new ReadOnlyDictionary<string, RoomRequestQtyFilterModel>(new Dictionary<string, RoomRequestQtyFilterModel> {
            { "T-UnFollowed", new RoomRequestQtyFilterModel{ Title = $"T-{Lang.txtDeptRoomUnFollowed}" } },
            { "T-UnCompleted", new RoomRequestQtyFilterModel{ Title = $"T-{Lang.txtDeptRoomUnCompleted}" } },
            { "T-Pending", new RoomRequestQtyFilterModel{ Title = $"T-{Lang.txtPending}" } },
            { "P-UnFollowed", new RoomRequestQtyFilterModel{ Title = $"P-{Lang.txtDeptRoomUnFollowed}" } },
            { "P-UnCompleted", new RoomRequestQtyFilterModel{ Title = $"P-{Lang.txtDeptRoomUnCompleted}" } },
            { "P-Pending", new RoomRequestQtyFilterModel{ Title = $"P-{Lang.txtPending}" } },
            { "UnFollowed", new RoomRequestQtyFilterModel{ Title = Lang.txtDeptRoomUnFollowed } }, // Filter未跟進 / 未跟進數量（需求狀態: 處理中,  部門狀態: 需求申請, 跟進人: 沒有）
            { "UnCompleted", new RoomRequestQtyFilterModel{ Title = Lang.txtDeptRoomUnCompleted } }, // Filter未完成 / 未完成數量（需求狀態: 處理中, 跟進人: 有）
            { "Pending", new RoomRequestQtyFilterModel{ Title = Lang.txtPending } }, // Filter未取匙 / 未取匙數量（需求狀態:已完成, 部門狀態:確定派房）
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
        public ObservableCollection<RoomRequestModel<RoomResponseViewModel>> RoomRequestLst { [MethodImpl(MethodImplOptions.Synchronized)] get; } = new ObservableCollection<RoomRequestModel<RoomResponseViewModel>>();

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
                                        _filterStr += $"{item.Title}：{item.StartDate.Value.ToString("yyyy-MM-dd")} {Lang.txtDateTo} {(item.EndDate?.ToString("yyyy-MM-dd") ?? "~")}  ";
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

        #region CONSTRUCTOR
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
            this.__dailWorker?.CancelAsync();
            this.WeChatTokenLst.ForEach(item => item.Cancel());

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
                this.SelectedDate = dateFilter.StartDate ?? DateTime.Today;
            }

            this.LoadSummary();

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
            var _roomReq = new RoomRequestModel<RoomResponseViewModel>(this.LoginDept, this.DeptCd, "ROOM", _eventRid) { // 2019-02-23：OP#25033，跟進部門只能為房務部 
                IsEdit = true,
                CheckInDate = DateTime.Today
                //CheckInDate = _event == null || _event.wStartDate < DateTime.Now.Date ? DateTime.Now.Date : _event.wStartDate
            };

            this.RoomRequestLst.Insert(0, _roomReq);
            // }
        }

        public void EditRoomRequest(RoomRequestModel<RoomResponseViewModel> roomReq) {
            if (roomReq?.IsEditabled == true) {
                var copyRoomRequest = new RoomRequestModel<RoomResponseViewModel>(roomReq.ApplyDeptCd, roomReq.RequestDeptCd, roomReq.FollowedDeptCd, roomReq.EventRid);

                // Copy不Load戶口轉碼
                var _isExpanded = roomReq.IsExpanded;
                roomReq.IsExpanded = false;
                RollsMary.Share.Utils.CopyClassProperties(roomReq, ref copyRoomRequest);
                roomReq.IsExpanded = _isExpanded;

                // Copy不了ImageSource類型
                copyRoomRequest.AgentPortrait = roomReq.AgentPortrait;
                copyRoomRequest.AgentOrgPortrait = roomReq.AgentOrgPortrait;

                // 備份到歷史記錄，方便取消時restore
                this.EditReqRoomHistory.Add(copyRoomRequest);

                roomReq.IsEdit = true;
            }
        }

        public void CancelEditRoomRequest(RoomRequestModel<RoomResponseViewModel> roomReq) {
            if (roomReq == null) {

            } else if (roomReq.RowId <= 0) {
                this.RoomRequestLst.Remove(roomReq);
            } else {
                // 恢復顯示舊數據
                var historyRoomReq = this.EditReqRoomHistory.FirstOrDefault(item => item.RowId == roomReq.RowId);
                if (historyRoomReq != null) {
                    string oldValue = JsonConvert.SerializeObject(historyRoomReq);
                    string newValue = JsonConvert.SerializeObject(roomReq);
                    bool isCancelled = oldValue == newValue ? true : MessageBox.Show(Lang.msgConfirmSaveOrNotBeforeExit, Lang.global_txtAskConfirm, MessageBoxButton.YesNo) != MessageBoxResult.Yes;

                    if (isCancelled) {
                        // 恢復數據后，顯示展開狀態（Copy備份，都是不展開）
                        var _isExpanded = roomReq.IsExpanded;
                        RollsMary.Share.Utils.CopyClassProperties(historyRoomReq, ref roomReq);
                        this.EditReqRoomHistory.Remove(item => item.RowId == historyRoomReq.RowId);

                        roomReq.IsExpanded = _isExpanded;
                        roomReq.IsEdit = false;
                    } else {
                        this.SelectedRoomRequest = roomReq;
                        this.SaveCommand.Execute(roomReq);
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
            this.FilterLst.Add(new FilterModel("Region", FilterType.AutoCompleteTextBox, 7) { Title = Lang.txtRegionTitle, IsManual = false, StringFormat = "pRegionCd=\"{0}\"" });
            this.FilterLst.Add(new FilterModel("Hotel", FilterType.AutoCompleteTextBox, 8) { Title = Lang.txtHotelTitle, OptionType = OptionType.keyID, IsManual = false, StringFormat = "pHotelRid=\"{0}\"" });
            this.FilterLst.Add(new FilterModel("FollowStaff", FilterType.StaffAutoCompleteTextBox, 10) { Title = Lang.txtFollowStaffTitle, IsManual = false, IsKeyVisible = false, StringFormat = "pFollowStaffRid=\"{0}\"" });
            this.FilterLst.Add(new FilterModel("RequestStaff", FilterType.StaffAutoCompleteTextBox, 11) { Title = Lang.txtApplyStaffTitle, IsManual = false, IsKeyVisible = false, StringFormat = "pApplyStaffRid=\"{0}\"" });
        }

        private void InitialManualFilter() {
            
            this.ManualFilterLst.Add(new FilterModel("HotelRoom", FilterType.AutoCompleteTextBox, 9) { Title = Lang.txtRoomTypeTitle, IsManual = true, OptionType = OptionType.keyID, StringFormat = "pHotelRoomRid=\"{0}\"" });
            this.ManualFilterLst.Add(new FilterModel("ImportantLevel", FilterType.ComboBox, 12) { Title = Lang.txtDeptReqRoomAgentImportantLevel, IsManual = true, StringFormat = "pImportantLevel=\"{0}\"" });
        }

        private void SetFilterOptionLst() {
            var filterNames = new[] {
                "EventType",
                "DeptStatus",
                "RequestSatus",
                "Region",
                "Hotel",
                "FollowStaff",
                "RequestStaff"
            };

            foreach (var name in filterNames) {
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
                    case "Region": // 地區變化，需要Filter酒店事列表
                        filter.PropertyChanged -= RegionFilter_PropertyChanged;
                        filter.PropertyChanged += RegionFilter_PropertyChanged;
                        filter.ItemLst = DeptRoomOptions.GetRegionLst(true);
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

                _filter.AddRange(this.QtyFilterLst.Where(item => item.Value.IsSelected).Select(item => $"pIs{item.Key.Replace("-", "")}=\"Y\""));
            }

            return _filter.Where(item => !string.IsNullOrWhiteSpace(item)).ToArray();
        }

        public void SetAgentPendingFilter(RoomRequestModel<RoomResponseViewModel> roomReq) {
            var _checkInDate = this.FilterLst.First(item => item.Name == "CheckInDate");
            var _agent = this.FilterLst.First(item => item.Name == "Agent");
            var _requestSatus = this.FilterLst.First(item => item.Name == "RequestSatus");
            var _startDate = DateTime.Today; // roomReq.CheckInDate.GetValueOrDefault(DateTime.Today);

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
            var _roomReq = this.SelectedRoomRequest;
            var message = string.Empty;
            if (!_roomReq.IsValid(out message)) {
                var propertyValue = typeof(Lang).GetProperty(message).GetValue(null, null);

                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, propertyValue == null ? message : propertyValue));
                return false;
            } else if (this.LoginDept == "CS_ROOM" && _roomReq.RowId > 0 && _roomReq.RequestStatus != "NEW" && _roomReq.FollowedStaffRid.GetValueOrDefault(0) <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtFollowStaffTitle));
                return false;
            } else if (_roomReq.RowId <= 0 && _roomReq.CheckInDate < DateTime.Today) {
                ShowMessage(DialogType.Caution, Lang.txtCheckInDateLessThanTodayError);
                return false;
            } else if (_roomReq.RowId > 0 && (_roomReq.RequestStatus == "NEW" || _roomReq.RequestStatus == "P") && _roomReq.CheckInDate < DateTime.Today) {
                if (MessageBox.Show(Lang.txtCheckInDateLessThanTodayTips, string.Empty, MessageBoxButton.YesNo) != MessageBoxResult.Yes) {
                    return false;
                }
            }

            return base.Before_SaveCommand();
        }

        public async override void Run_SaveCommand() {
            this.IsBusy = true;

            // 定義臨時變量，防止異常保存，其他操作把__editRoomRequest清空了
            var _request = this.SelectedRoomRequest;
            if (_request?.IsBusy == false) {
                _request.IsBusy = true;
                var _actionType = _request.RowId > 0 ? 'U' : 'I';
                var _rp = await Task.Run(() => this.SaveDeptRequestRoom(_request, _actionType));
                if (_rp?.msg == "OK") {
                    _request.RowId = _rp.wLst?.FirstOrDefault()?.RowID ?? 0;

                    if (_request.RowId > 0) {
                        // 發消息給Summary、Calendar Load數據
                        Messenger.Default.Send("Saved_Command", typeof(RoomRequestViewModel));

                        // 刪除Edit Record History（Edit時才會有History, New時沒有）
                        this.EditReqRoomHistory.Remove(item => item.RowId == _request.RowId);

                        // 退出Edit狀態
                        _request.IsEdit = false;
                        // 如果是 Add, 自動打開Response，否則保存原來的狀態
                        _request.IsExpanded = _actionType == 'I' ? true : _request.IsExpanded;

                        await this.LoadData(_request, _request.RowId);

                        // Load回覆信息，必須放在Set _roomRequest.IsExpanded後面，_roomRequest.IsExpanded = true才Load數據
                        this.LoadRoomResponseData(_request);

                        // 如果是Add，進入聊天室，必須要放在LoadData後面，否則會出現沒有RequestNo
                        if (_actionType == 'I') {
                            EnterRoom(_request);
                        }
                    }
                } else {
                    if (_rp != null) {
                        ShowMessage(DialogType.Error, _rp.msg);
                    }
                }

                _request.IsBusy = false;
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
            var _roomReq = this.SelectedRoomRequest;
            if (_roomReq?.IsBusy == false) {
                _roomReq.IsBusy = true;
                var _rp = await Task.Run(() => this.SaveDeptRequestRoom(_roomReq, 'D'));
                if (_rp?.msg == "OK") {
                    this.RoomRequestLst.Remove(_roomReq);

                    Messenger.Default.Send("Saved_Command", typeof(RoomRequestViewModel));
                } else {
                    ShowMessage(DialogType.Error, _rp.msg);
                }

                _roomReq.IsBusy = false;
            }
        }
        #endregion

        #region PUBLIC FUNCTIONS
        public async Task ExportRpt(string deptName) {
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
            var _rp = await Task.Run(() => Repository.GetDeptRequestRoomReport(_rt));

            if (_rp?.msg == "OK") {
                if (_rp.wData?.Length > 0) {
                    Open_Files(_rp.wData, FunctionCd, ExportFileType.EXCEL, 0);
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                if (_rp != null) {
                    ShowMessage(DialogType.Error, _rp.msg);
                }
            }
        }
        #endregion

        #region 打電話給跟進同事
        private string __allowCiscoIVR;
        public string AllowCiscoIVR {
            get {
                if (string.IsNullOrWhiteSpace(__allowCiscoIVR)) {
                    __allowCiscoIVR = SysInfo.mSysTable.FirstOrDefault(item => item.wItemCode == "ALLOW_CISCO_IVR" && item.wType == "SYS" && item.wCompNo == LoginInfo.wCompMainNo)?.wValue ?? string.Empty;
                    if (string.IsNullOrWhiteSpace(__allowCiscoIVR)) {
                        __allowCiscoIVR = SysInfo.mSysTable.FirstOrDefault(item => item.wItemCode == "ALLOW_CISCO_IVR" && item.wType == "SYS")?.wValue ?? string.Empty;
                    }
                }

                return __allowCiscoIVR;
            }
        }

        public void DailToFollowedStaff(RoomRequestModel<RoomResponseViewModel> roomReq) {
            if (roomReq != null) {
                var _wMainCompNo = LoginInfo.wCompMainNo;
                var _wTelExt_Out = LoginInfo.wExt.ToString();
                var _wTelExt_In = LoginInfo.TelExt;
                var _wAgentCodeIn = roomReq.FollowedStaffRid?.ToString();
                var _wTel = roomReq.FollowedStaffTel;
                var _wCountryCode = roomReq.FollowedStaffTelCountryCd;


                this.ClickToDial(_wAgentCodeIn, _wMainCompNo, _wTelExt_Out, _wTelExt_In, _wTel, _wCountryCode);
            }
        }

        public void DailToApplyStaff(RoomRequestModel<RoomResponseViewModel> roomReq) {
            if (roomReq != null) {
                var _wMainCompNo = LoginInfo.wCompMainNo;
                var _wTelExt_Out = LoginInfo.wExt.ToString();
                var _wTelExt_In = LoginInfo.TelExt;
                var _wAgentCodeIn = roomReq.ApplyStaffRid?.ToString();
                var _wTel = roomReq.ApplyStaffTel;
                var _wCountryCode = roomReq.ApplyStaffTelCountryCd;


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

                        var _rp = default(SetCiscoAPIRp);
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
            __deptCd_CRM = (SysInfo.Department.FirstOrDefault(item => (item.wUserLineGrp ?? string.Empty) == LoginInfo.wLineGrp && item.wIsRealDept == 'Y' && item.wCode?.ToUpper() == LoginInfo.wDept?.ToUpper())?.wDeptCode_CRM).IsNull(LoginInfo.wDept?.ToUpper());
        }

        private void OnIMError(string meesage) {
            //ShowMessage(DialogType.Error, meesage);
        }

        private void CleanupWeChat() {
            if (__xmpp != null) {
                __xmpp.NewGroupChatMessage -= OnNewGroupChatMessage;
                __xmpp.UserLeaveRoom -= OnUserLeaveRoom;
                __xmpp.Error -= OnIMError;
                __xmpp = null;
            }
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        private void OnNewGroupChatMessage(RollsMary.Share.IM.Model.User user, string roomid, string message, string[] fileIDs, DateTime stamp) {
            var _requestNo = roomid.Substring(roomid.IndexOf("_") + 1);
            var _roomReq = RoomRequestLst.FirstOrDefault(item => String.Compare(item.RequestNo, _requestNo, true) == 0);
            if (_roomReq != null) {
                try {
                    if (user.Dept == __deptCd_CRM) {
                        _roomReq.RoomResponse.UnreadMessageCount = 0;
                    } else {
                        _roomReq.RoomResponse.UnreadMessageCount += 1;
                    }

                    var _msg = new IMChatMessageModel {
                        IMChatTime = stamp,
                        IMChatDept = user.Dept,
                        IMChatNickName = user.Name + ": ",
                        IMChatMessage = $"{message}{(fileIDs != null ? RollsMary.Share.IM.Resources.Lang.txtPhoto_IM : string.Empty)}"
                    };

                    if (_roomReq.RoomResponse.IMChatMessageLst.All(msg => msg.IMChatTime <= _msg.IMChatTime)) {
                        _roomReq.RoomResponse.IMChatMessageLst.Insert(0, _msg);
                        if (_roomReq.RoomResponse.IMChatMessageLst.Count > 3) {
                            _roomReq.RoomResponse.IMChatMessageLst.RemoveAt(3);
                        }
                    }
                } catch (Exception) {

                } finally {

                }
            }
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        private void OnUserLeaveRoom(RollsMary.Share.IM.Model.User user, string roomid) {
            var _requestNo = roomid.Substring(roomid.IndexOf("_") + 1);
            var _roomReq = RoomRequestLst.FirstOrDefault(item => item.RequestNo == _requestNo);
            if (_roomReq != null) {
                if (user.Dept == __deptCd_CRM) {
                    _roomReq.RoomResponse.UnreadMessageCount = 0;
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
                            item.RoomResponse.UnreadMessageCount = (ulong)(__xmpp?.GetUnreadMessageCount(item.RowId, LoginInfo.wUserRid ?? 0, item.RequestNo, LoginInfo.wUserId, __deptCd_CRM) ?? 0);
                            // 進入聊天室
                            __xmpp?.EnterRoom(__deptCd_CRM + "_" + LoginInfo.wUserId + "_" + LoginInfo.wCName, XMPPHelper.RoomId_Prefix + item.RequestNo);
                        }
                    }

                    try {
                        if (this.WeChatTokenLst.Contains(_token))
                            this.WeChatTokenLst.Remove(_token);
                    } catch { }
                }, _cancelToken, _cancelToken.Token);
            }
        }

        public void WeChatButton_Click(RoomRequestModel<RoomResponseViewModel> _roomReq) {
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
                __xmpp.ExitRoom(XMPPHelper.RoomId_Prefix + _roomReq.RequestNo);
                // 進入聊天室
                __xmpp.EnterRoom(_nickname, XMPPHelper.RoomId_Prefix + _roomReq.RequestNo);
                // 窗口已關閉
                _roomReq.RoomResponse.IsIMChatOpened = false;
                // 重設未讀數量
                Task.Run(() => {
                    __xmpp.SetUserReadMessageByRoomId(_roomReq.RowId, _roomReq.RequestNo, LoginInfo.wUserRid ?? 0, LoginInfo.wUserId, __deptCd_CRM);
                });

                var _room = this.RoomRequestLst.FirstOrDefault(item => item.RequestNo == _roomReq.RequestNo);
                if (_room != null) {
                    _room.RoomResponse.UnreadMessageCount = 0;
                }

                this.__wechat = null;
            };

            Messenger.Default.Send(new Tuple<string, string>(_roomReq.RequestNo, string.Format($"{{0}} - {Lang.txtRoomBookSpoken}", _roomReq.RequestNo)), "WeChat_Title");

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
        // Save
        // SignalR
        // Expand Item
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
            var roomReq = this.RoomRequestLst.FirstOrDefault(item => item.RowId == deptRoomReqRid);

            if (roomReq != null) {
                await this.LoadData(roomReq, deptRoomReqRid);
            }

            if (roomReq != null && updateSubRecord) {
                this.LoadRoomResponseData(roomReq);
            }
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
                        if (this.RoomRequestLst.FirstOrDefault(item => item.RowId == _result.RowId) == null) {
                            this.RoomRequestLst.Add(_result);
                        }
                    }
                }
            } else {
                if (_rp != null) {
                    ShowMessage(DialogType.Error, _rp.msg);
                }
            }
        }

        private GetDeptRequestRoomLstRp LoadDeptRequestRoomByRowId(long pDeptRequestRid, bool isRecordExists) {
            try {
                var _filter = new List<string> { $"pDeptReqRoomRid=\"{pDeptRequestRid}\"" };
                if (!isRecordExists) {
                    _filter.AddRange(this.GetFilter());
                }

                return this.LoadDeptRequestRoom(1, 20, _filter.ToArray(), null);
            } catch (Exception e) {
                return new GetDeptRequestRoomLstRp { msg = e.Message };
            }
        }

        public void LoadData() {
            var _filter = this.GetFilter();

            this.LoadData(_filter, this.__sortRule);
        }

        private async void LoadData(string[] filters, string sortRule) {
            this.IsBusy = this.IsLoaded;

            this.WeChatTokenLst.ForEach(item => item.Cancel());

            var _rp = await Task.Run(() => this.LoadDeptRequestRoom(this.PageVM.PageNum, this.PageVM.PageSize, filters, sortRule));

            this.LoadDeptRequestRoomCallback(_rp);
            this.SetPage(_rp);

            this.IsBusy = false;
        }

        private GetDeptRequestRoomLstRp LoadDeptRequestRoom(int pPageNum, int pPageSize, string[] filters, string sortRule) {
            try {
                string pFilterXML = $"<Filter {string.Join(" ", filters?.Where(filter => !string.IsNullOrWhiteSpace(filter)))} />";
                var _rt = new GetDeptRequestRoomLstRt {
                    pFilterXML = pFilterXML,
                    bSort = sortRule,
                    bPageNum = pPageNum > 0 ? pPageNum : 1,
                    bPageSize = pPageSize > 0 ? pPageSize : 20,
                    bIp = LoginInfo.wCurrentIp
                };

                return Repository.GetDeptRequestRoomLst(_rt);
            } catch (Exception e) {
                return new GetDeptRequestRoomLstRp { msg = e.Message };
            }
        }

        private void LoadDeptRequestRoomCallback(GetDeptRequestRoomLstRp _rp) {
            if (_rp?.msg == "OK") {
                this.EditReqRoomHistory.Clear();
                this.RoomRequestLst.Clear();

                if (_rp.wLst?.Length > 0) {
                    var list = _rp.wLst.Select(result => this.SetRoomRequestModel(result)).Where(item => item.RowId > 0).ToArray();
                    this.RoomRequestLst.AddRange(list);

                    EnterRoom(list);
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }

                Helper.Utils.GCCollection(10000);
            } else {
                if (_rp != null) {
                    ShowMessage(DialogType.Error, _rp.msg);
                }
            }
        }

        private void SetPage(GetDeptRequestRoomLstRp _rp) {
            if (_rp?.wLst?.Length > 0) {
                this.PageVM.TotalRecord = _rp.wLst[0].wRecordCount;
            } else {
                this.PageVM.TotalRecord = 0;
                this.PageVM.PageNum = 0;
            }
        }

        private async void LoadSummary() {
            try {
                var _rt = new GetDeptRoomSummaryRt {
                    pSummaryRt = this.GetSummaryRt(),
                    pIp = LoginInfo.wCurrentIp
                };

                var _rp = await Task.Run(() => Repository.GetDeptRoomSummary(_rt));

                this.LoadDeptReqRoomSummaryCallback(_rp?.SummaryRp);
            } catch {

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

        public void LoadDeptReqRoomSummaryCallback(GetDeptReqRoomSummaryRp _rp) {
            if (_rp?.msg == "OK") {
                this.QtyFilterLst["UnFollowed"].Qty = _rp.wUnFollowedQty;
                this.QtyFilterLst["UnCompleted"].Qty = _rp.wUnCompletedQty;
                this.QtyFilterLst["Pending"].Qty = _rp.wPendingQty;
                this.QtyFilterLst["T-UnFollowed"].Qty = _rp.wTUnFollowedQty;
                this.QtyFilterLst["T-UnCompleted"].Qty = _rp.wTUnCompletedQty;
                this.QtyFilterLst["T-Pending"].Qty = _rp.wTPendingQty;
                this.QtyFilterLst["P-UnFollowed"].Qty = _rp.wPUnFollowedQty;
                this.QtyFilterLst["P-UnCompleted"].Qty = _rp.wPUnCompletedQty;
                this.QtyFilterLst["P-Pending"].Qty = _rp.wPPendingQty;
            } else {
                if (_rp != null) {
                    ShowMessage(DialogType.Error, _rp.msg);
                }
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
                    if (_rp != null) {
                        ShowMessage(DialogType.Error, _rp.msg);
                    }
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
                    pDeptReqRoom = this.SetDeptRequsetRoomResult(pRoomRequest, pActionType)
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
                wIsExtRoom = 'N',
                wServiceRemark = result.ServiceRemark ?? string.Empty,
            };
        }

        private RoomRequestModel<RoomResponseViewModel> SetRoomRequestModel(GetDeptRequestRoomLstResult result) {
            var _request = new RoomRequestModel<RoomResponseViewModel>(result.wApplyDepartment, result.wRequestDepartment, result.wFollowedDeptCode, result.wEventRid) {
                RowId = result.RowID,
                GUID = result.wGUID,
                AgentCodeIn = result.wAgentCodeIn,
                AgentCode_Old = result.wAgentCode_Old,
                AgentCode_Display = result.wAgentCode_Display,
                AgentCName = result.wAgentCode_Name,
                AgentIdentity = result.wAgentIdentity,
                AgentLevel = result.wAgentLevel,
                AgentPortrait = this.ConvertToBitmapImage(result.wAgentPortrait?.ToArray()),
                ImportantLevel = result.wImportantLevel,
                ImportantColor = result.wImportantColor,
                TotalRollingAmt = result.wTotalRollingAmt / 10000, // 單位【萬】
                TotalBookedRoomQty = result.wTotalBookedRoomQty,
                IsExtRoom = result.wIsExtRoom == 'Y',
                RequestNo = result.wRequestNo,
                EventType = result.wEventType,
                HotelRid = result.wHotelRid,
                BigBedRoomQty = result.wBigBedQty,
                DoubleBedRoomQty = result.wTwinBedQty,
                SuiteRoom1Qty = result.wSuiteRoom1Qty,
                SuiteRoom2Qty = result.wSuiteRoom2Qty,
                SuiteRoom3Qty = result.wSuiteRoom3Qty,
                CheckInDate = result.wStartDate,
                CheckOutDate = result.wEndDate,
                FollowedStaffRid = result.wFollowedStaffRid,
                FollowedStaffTel = result.wFollowedStaffDeskTel.IsNull(result.wFollowedStaffTel),
                FollowedStaffTelExt = result.wFollowedStaffTelExt,
                FollowedStaffTelCountryCd = result.wFollowedStaffTelCountryCd,
                ApplyStaffRid = result.wApplyStaffRid,
                ApplyStaffTel = result.wApplyStaffDeskTel.IsNull(result.wApplyStaffTel),
                ApplyStaffTelExt = result.wApplyStaffTelExt,
                ApplyStaffTelCountryCd = result.wApplyStaffTelCountryCd,
                Remark = result.wRemark,
                RequestStatus = result.wReqStatus,
                Status = result.wStatus,
                RequestRoomQty = result.wRequestRoomQty,
                UnCompletedRoomQty = result.wUnCompletedRoomQty,
                CancelledRoomQty = result.wCancelledRoomQty,
                CompletedNotReqRoomQty = result.wCompletedNotReqRoomQty,
                CompletedReqRoomQty = result.wCompletedReqRoomQty,
                CompletedRoomQty = result.wCompletedRoomQty,
                AgentReqRoomQty = result.wAgentReqRoomQty,
                IsNewRequest = result.wIsNewReqRoom == 'Y',
                IsCancel = result.wIsCancel == 'Y',
                IsEditabled = result.wIsBookingExpired != 'Y',
                CrtDt = result.wCrtDt,
                CrtByRid = result.wCrtBy,
                CrtByCName = result.wCrtByCName,
                CrtByEName = result.wCrtByEName,
                UpdDt = result.wUpdDt,
                UpdByRid = result.wUpdBy,
                UpdByCName = result.wUpdByCName,
                UpdByEName = result.wUpdByEName,
                IsTestMode = result.wIsTestMode == 'Y',
                ServiceRemark = result.wServiceRemark,
            };

            if (!string.IsNullOrWhiteSpace(result.wBookedHotelLst)) {
                var _lst = XElement.Parse(result.wBookedHotelLst).Elements("Hotel").Select(item => new BookedHotelModel { HotelName = item.Attribute("wName").Value, BookedQty = item.Attribute("wRoomQty").Value.TryParse<int>() });
                _request.BookedHotelLst = new ObservableCollection<BookedHotelModel>(_lst);
            }

            return _request;
        }

        private void SetRoomRequestModel(ref RoomRequestModel<RoomResponseViewModel> roomRequest, GetDeptRequestRoomLstResult result) {
            if (result == null) return;

            roomRequest.IsEdit = false;
            roomRequest.RowId = result.RowID;
            roomRequest.GUID = result.wGUID;
            roomRequest.AgentCodeIn = result.wAgentCodeIn;
            roomRequest.AgentCode_Old = result.wAgentCode_Old;
            roomRequest.AgentCode_Display = result.wAgentCode_Display;
            roomRequest.AgentCName = result.wAgentCode_Name;
            roomRequest.AgentIdentity = result.wAgentIdentity;
            roomRequest.AgentLevel = result.wAgentLevel;
            roomRequest.AgentPortrait = this.ConvertToBitmapImage(result.wAgentPortrait?.ToArray());
            roomRequest.ImportantLevel = result.wImportantLevel;
            roomRequest.ImportantColor = result.wImportantColor;
            roomRequest.TotalRollingAmt = result.wTotalRollingAmt / 10000; // 單位【萬】
            roomRequest.TotalBookedRoomQty = result.wTotalBookedRoomQty;
            roomRequest.IsExtRoom = result.wIsExtRoom == 'Y';
            roomRequest.RequestNo = result.wRequestNo;
            roomRequest.EventType = result.wEventType;
            roomRequest.HotelRid = result.wHotelRid;
            roomRequest.BigBedRoomQty = result.wBigBedQty;
            roomRequest.DoubleBedRoomQty = result.wTwinBedQty;
            roomRequest.SuiteRoom1Qty = result.wSuiteRoom1Qty;
            roomRequest.SuiteRoom2Qty = result.wSuiteRoom2Qty;
            roomRequest.SuiteRoom3Qty = result.wSuiteRoom3Qty;
            roomRequest.CheckInDate = result.wStartDate;
            roomRequest.CheckOutDate = result.wEndDate;
            roomRequest.FollowedStaffRid = result.wFollowedStaffRid;
            roomRequest.FollowedStaffTel = result.wFollowedStaffDeskTel.IsNull(result.wFollowedStaffTel);
            roomRequest.FollowedStaffTelExt = result.wFollowedStaffTelExt;
            roomRequest.FollowedStaffTelCountryCd = result.wFollowedStaffTelCountryCd;
            roomRequest.ApplyStaffRid = result.wApplyStaffRid;
            roomRequest.ApplyStaffTel = result.wApplyStaffDeskTel.IsNull(result.wApplyStaffTel);
            roomRequest.ApplyStaffTelExt = result.wApplyStaffTelExt;
            roomRequest.ApplyStaffTelCountryCd = result.wApplyStaffTelCountryCd;
            roomRequest.Remark = result.wRemark;
            roomRequest.RequestStatus = result.wReqStatus;
            roomRequest.Status = result.wStatus;
            roomRequest.RequestRoomQty = result.wRequestRoomQty;
            roomRequest.UnCompletedRoomQty = result.wUnCompletedRoomQty;
            roomRequest.CancelledRoomQty = result.wCancelledRoomQty;
            roomRequest.CompletedNotReqRoomQty = result.wCompletedNotReqRoomQty;
            roomRequest.CompletedReqRoomQty = result.wCompletedReqRoomQty;
            roomRequest.CompletedRoomQty = result.wCompletedRoomQty;
            roomRequest.AgentReqRoomQty = result.wAgentReqRoomQty;
            roomRequest.IsNewRequest = result.wIsNewReqRoom == 'Y';
            roomRequest.IsCancel = result.wIsCancel == 'Y';
            roomRequest.IsEditabled = result.wIsBookingExpired != 'Y';
            roomRequest.CrtDt = result.wCrtDt;
            roomRequest.CrtByRid = result.wCrtBy;
            roomRequest.CrtByCName = result.wCrtByCName;
            roomRequest.CrtByEName = result.wCrtByEName;
            roomRequest.UpdDt = result.wUpdDt;
            roomRequest.UpdByRid = result.wUpdBy;
            roomRequest.UpdByCName = result.wUpdByCName;
            roomRequest.UpdByEName = result.wUpdByEName;
            roomRequest.ApplyDeptCd = result.wApplyDepartment;
            roomRequest.IsTestMode = result.wIsTestMode == 'Y';
            roomRequest.ServiceRemark = result.wServiceRemark;

            if (!string.IsNullOrWhiteSpace(result.wBookedHotelLst)) {
                var _lst = XElement.Parse(result.wBookedHotelLst).Elements("Hotel").Select(item => new BookedHotelModel { HotelName = item.Attribute("wName").Value, BookedQty = item.Attribute("wRoomQty").Value.TryParse<int>() });
                roomRequest.BookedHotelLst = new ObservableCollection<BookedHotelModel>(_lst);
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
