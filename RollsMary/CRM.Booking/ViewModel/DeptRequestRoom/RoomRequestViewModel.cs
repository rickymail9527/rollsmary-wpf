using CRM.Booking.BookingService;
using CRM.Booking.Helper.OptionLst;
using CRM.Booking.Model;
using CRM.Booking.Service;
using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using Newtonsoft.Json;
using RollsMary.Base.IVRService;
using RollsMary.Base.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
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
    public sealed class RoomRequestViewModel : MvvmObserver {
        private string __dailGuid; // 撥號標識，用於重撥
        private string __dailAgentCodeIn; // 撥號用戶
        private BackgroundWorker __dailWorker; // 撥號線程

        private string __deptCd;
        private string __deptCd_CRM;
        private bool __isInitial = true;
        private string __sortRule;
        private DateTime? __eventStartDate;
        private IBookingRepository __repositoty;
        private BackgroundWorker __bgWorker;
        private RoomRequestModel<RoomResponseViewModel> __editRoomRequest;
        private List<CancellationTokenSource> __wechatTokenLst = new List<CancellationTokenSource>();
        private List<CancellationTokenSource> __roomRepTokenLst = new List<CancellationTokenSource>();
        private List<GetEventCalendarSummaryResult> __eventLst = new List<GetEventCalendarSummaryResult>();
        private List<RoomRequestModel<RoomResponseViewModel>> __editRoomRequestHistory = new List<RoomRequestModel<RoomResponseViewModel>>();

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

        private bool __showBusyCtrl = true;
        public bool ShowBusyCtrl {
            get { return __showBusyCtrl; }
            set { this.SetValue(ref __showBusyCtrl, value); }
        }

        // 展開所有訂房記錄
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

        // 篩選已處理、未處理
        private bool __isNewOnly;
        public bool IsNewOnly {
            get { return __isNewOnly; }
            set { this.SetValue(ref __isNewOnly, value); }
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

        // 訂房記錄
        private ObservableCollection<RoomRequestModel<RoomResponseViewModel>> __roomRequestLst;
        public ObservableCollection<RoomRequestModel<RoomResponseViewModel>> RoomRequestLst {
            get { return __roomRequestLst ?? (__roomRequestLst = new ObservableCollection<RoomRequestModel<RoomResponseViewModel>>()); }
            private set { this.SetValue(ref __roomRequestLst, value); }
        }

        // 篩選條件
        private ObservableCollection<FilterModel> __filterLst;
        public ObservableCollection<FilterModel> FilterLst {
            get { return __filterLst ?? (__filterLst = new ObservableCollection<FilterModel>()); }
        }

        // 可選篩選條件
        private ObservableCollection<FilterModel> __manualFilterLst;
        public ObservableCollection<FilterModel> ManualFilterLst {
            get { return __manualFilterLst ?? (__manualFilterLst = new ObservableCollection<FilterModel>()); }
        }

        // 酒店訂房狀態
        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst ?? (__statusLst = new ObservableCollection<Option>()); }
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

        // 允許添加訂房（同時剔新增、更新權限）
        public Visibility IsAddEnabled => this.CheckCommand_Enable(CommandLst.AddCommand) && this.CheckCommand_Enable(CommandLst.SaveCommand) ? Visibility.Visible : Visibility.Hidden;
        // 允許保存訂房
        public Visibility IsSaveEnabled => this.CheckCommand_Enable(CommandLst.SaveCommand) ? Visibility.Visible : Visibility.Hidden;
        // 允許刪除訂房
        public Visibility IsDeleteEnabled => this.CheckCommand_Enable(CommandLst.DelCommand) ? Visibility.Visible : Visibility.Hidden;
        #endregion

        #region ICOMMAND
        public ICommand RoomRequestSaveCommand => this.Binding_RelayCommand(CommandLst.SaveCommand);

        public ICommand RoomRequestDeleteCommand => this.Binding_RelayCommand(CommandLst.DelCommand);

        private ICommand __sortCommand;
        public ICommand SortCommand {
            get { return __sortCommand ?? (__sortCommand = new RelayCommand<object>(param => this.Sort(param))); }
        }
        #endregion

        #region CONSTRUCTOR
        public RoomRequestViewModel() {
            this.__repositoty = new BookingRepository();

            this.InitialDefaultFilter();
            this.InitialManualFilter();
            this.InitialWeChat();
        }
        #endregion

        #region FILTER
        private void InitialDefaultFilter() {
            this.FilterLst.Add(new FilterModel("Event", FilterType.ComboBox, 0) { Title = Lang.txtEventTitle, IsManual = false, StringFormat = "pEventRid=\"{0}\"" });
            this.FilterLst.Add(new FilterModel("CheckInDate", FilterType.Date, 1) { Title = Lang.txtDateTitle, IsManual = false, StringFormat = "pCheckInDate=\"{0}\"" });
            this.FilterLst.Add(new FilterModel("Agent", FilterType.TextBox, 2) { Title = Lang.txtAgentCodeInTitle, IsManual = false, StringFormat = "pAgentCodeIn=\"{0}\"" });
            this.FilterLst.Add(new FilterModel("RequestNo", FilterType.TextBox, 3) { Title = Lang.txtRequestNoTitle, IsManual = false, StringFormat = "pRequestNo=\"{0}\"" });
            this.FilterLst.Add(new FilterModel("RequestSatus", FilterType.ComboBox, 4) { Title = Lang.txtStatusTitle, IsManual = false, StringFormat = "pRequestStatus=\"{0}\"" });
        }

        private void InitialManualFilter() {
            this.ManualFilterLst.Add(new FilterModel("Region", FilterType.AutoCompleteTextBox, 5) { Title = Lang.txtRegionTitle, IsManual = true, StringFormat = "pRegionCd=\"{0}\"" });
            this.ManualFilterLst.Add(new FilterModel("Hotel", FilterType.AutoCompleteTextBox, 6) { Title = Lang.txtHotelTitle, IsManual = true, OptionType = OptionType.keyID, StringFormat = "pHotelRid=\"{0}\"" });
            this.ManualFilterLst.Add(new FilterModel("HotelRoom", FilterType.AutoCompleteTextBox, 7) { Title = Lang.txtRoomTypeTitle, IsManual = true, OptionType = OptionType.keyID, StringFormat = "pHotelRoomRid=\"{0}\"" });
            this.ManualFilterLst.Add(new FilterModel("FollowDept", FilterType.ComboBox, 8) { Title = Lang.txtFollowByDeptTitle, IsManual = true, StringFormat = "pFollowDeptCd=\"{0}\"" });
        }

        public void AddFilter(FilterModel filter) {
            if (filter != null) {
                switch (filter.Name) {
                    case "Region":
                        filter.PropertyChanged -= RegionFilter_PropertyChanged;
                        filter.PropertyChanged += RegionFilter_PropertyChanged;
                        filter.ItemLst = RegionLst.Get();
                        break;
                    case "Hotel":
                        filter.PropertyChanged -= HotelFilter_PropertyChanged;
                        filter.PropertyChanged += HotelFilter_PropertyChanged;
                        var regionFilter = this.FilterLst.FirstOrDefault(item => item.Name == "Region");
                        filter.ItemLst = Helper.OptionLst.HotelLst.Get(regionFilter?.SelectedItem?.Key);
                        break;
                    case "HotelRoom":
                        this.AddFilter(this.ManualFilterLst.FirstOrDefault(item => item.Name == "Hotel"));
                        var hotelFilter = this.FilterLst.FirstOrDefault(item => item.Name == "Hotel");
                        filter.ItemLst = HotelRoomLst.Get(hotelFilter?.SelectedItem?.KeyID ?? 0);
                        break;
                    case "FollowDept":
                        filter.ItemLst = RequestRoomDeptLst.Get(true);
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

        private void SetEvent(Option @event) {
            if (@event != null) {
                var dateFilter = this.FilterLst.First(item => item.Name == "CheckInDate");
                if (@event.Key.TryParse<long>() <= 0) {
                    dateFilter.StartDate = null;
                    dateFilter.EndDate = null;
                    dateFilter.DateType = DateType.Day;

                    this.SelectedEventRid = 0;
                } else {
                    var filterLst = HttpUtility.ParseQueryString(@event.wDescr ?? string.Empty);
                    var startDate = filterLst.Get("wStartDate").TryParse<DateTime>();
                    var endDate = filterLst.Get("wEndDate").TryParse<DateTime>();

                    dateFilter.StartDate = startDate;
                    dateFilter.EndDate = endDate;
                    dateFilter.DateType = DateType.Range;

                    this.SelectedEventRid = @event.Key.TryParse<long>();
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
                _filter.Add($"pDeptCd=\"{this.__deptCd}\"");
                _filter.AddRange(this.FilterLst.Select(item => item.ToString()));

                if (this.IsNewOnly)
                    _filter.Add($"pIsNewOnly=\"Y\"");
            }

            return _filter.ToArray();
        }
        #endregion

        #region OVERRIDE
        public override void Cleanup() {
            this.__bgWorker?.CancelAsync();
            this.__dailWorker?.CancelAsync();
            this.__wechatTokenLst.ForEach(item => item.Cancel());
            this.__roomRepTokenLst.ForEach(item => item.Cancel());

            this.CleanupWeChat();
            this.RoomRequestLst = null;

            Helper.Utils.GCCollection(10000);

            base.Cleanup();
        }

        public override bool Before_SaveCommand() {
            var _roomRequest = this.__editRoomRequest;
            var message = string.Empty;
            if (!_roomRequest.IsValid(out message)) {
                var propertyValue = typeof(Lang).GetProperty(message).GetValue(null, null);

                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, propertyValue == null ? message : propertyValue));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public async override void Run_SaveCommand() {
            this.IsBusy = true;

            // 定義臨時變量，防止異常保存，其他操作把__editRoomRequest清空了
            var _roomRequest = this.__editRoomRequest;
            if (_roomRequest?.IsBusy == false) {
                _roomRequest.IsBusy = true;
                var _actionType = _roomRequest.RowId > 0 ? 'U' : 'I';
                var _rp = await Task.Run(() => this.SaveDeptRequestRoom(_roomRequest, _actionType));
                if (_rp?.msg == "OK") {
                    var RowId = _rp.wLst?.FirstOrDefault()?.RowID ?? 0;
                    if (RowId > 0) {
                        _roomRequest.RowId = RowId;
                        _roomRequest.IsEdit = false;

                        // 刪除Edit Record History（Edit時才會有History, New時沒有）
                        this.__editRoomRequestHistory.Remove(item => item.RowId == _roomRequest.RowId);

                        Messenger.Default.Send("Saved_Command", typeof(RoomRequestViewModel));

                        this.LoadData(_roomRequest, RowId, _actionType);
                        this.LoadRoomResponseData(new[] { _roomRequest });
                    }
                } else {
                    ShowMessage(DialogType.Error, _rp.msg);
                }

                _roomRequest.IsBusy = false;
            }

            this.IsBusy = false;
        }

        public override bool Before_DelCommand() {
            if (this.__editRoomRequest?.RowId <= 0) {
                this.RoomRequestLst.Remove(this.__editRoomRequest);

                return false;
            }

            return base.Before_DelCommand();
        }

        public async override void Run_DelCommand() {
            // 定義臨時變量，防止異常保存，其他操作把__editRoomRequest清空了
            var _roomRequest = this.__editRoomRequest;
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

            var _rt = new GetDeptRequestRoomReportRt {
                pDate = this.SelectedDate,
                pRptName = deptName,
                pCompanyName = LoginInfo.wCompCName,
                pXMLFilter = $"<Filter {string.Join(" ", this.GetFilter()?.Where(filter => !string.IsNullOrWhiteSpace(filter)))} />",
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

        public void SetDepartment(string deptCd) {
            // 刷新權限
            this.FunctionCd = $"DEPTREQUESTROOM_{deptCd}";
            this.Set_CommandEnable(CommandLst.AddCommand, false, false);
            this.Set_CommandEnable(CommandLst.SaveCommand, false, false);
            this.Set_CommandEnable(CommandLst.DelCommand, false, false);
            this.NotifyPropertyChanged(nameof(this.IsAddEnabled));
            this.NotifyPropertyChanged(nameof(this.IsSaveEnabled));
            this.NotifyPropertyChanged(nameof(this.IsDeleteEnabled));

            if (this.SetValue(ref __deptCd, deptCd, false) && !this.__isInitial)
                this.PageVM.PageNum = 1;
        }

        // 篩選入住日期（如果選擇了特別事件，入住日期不起作用）
        public void SetCheckInDate(DateTime reqDate) {
            if (this.SelectedDate != reqDate) {
                this.SelectedDate = reqDate.Date;
                if (this.SelectedEventRid <= 0) {
                    this.PageVM.PageNum = 1;
                }
            }
        }
        #endregion

        #region EVENT FUNTIONS
        public void OnLoaded(object sender, RoutedEventArgs e) {
            this.PageVM.PageNum = 1;
        }

        public void ExpandedButton_Click(object sender, RoutedEventArgs e) {
            if (this.RoomRequestLst.All(item => item.IsExpanded))
                this.IsExpandedAll = true;
            else if (this.RoomRequestLst.All(item => !item.IsExpanded))
                this.IsExpandedAll = false;

            var _tb = sender as ToggleButton;
            if (_tb != null) {
                if (_tb.IsChecked == true) {
                    this.LoadRoomResponseData(new[] { _tb.DataContext as RoomRequestModel<RoomResponseViewModel> });
                }
            }
        }

        public void ExpandedAllButton_Click(object sender, RoutedEventArgs e) {
            var _tb = sender as ToggleButton;
            if (_tb != null) {
                if (_tb.IsChecked == true) {
                    this.LoadRoomResponseData(this.RoomRequestLst.Where(item => item.IsLoaded).ToArray());
                } else {
                    this.__roomRepTokenLst.ForEach(item => item.Cancel());
                }
            }
        }

        public void FilterButton_Click(object sender, RoutedEventArgs e) {
            // 如果輸入了需求編號，其它Filter全部清空
            //var reqNoFilter = this.FilterLst.First(item => item.Name == "RequestNo");
            //if (!string.IsNullOrWhiteSpace(reqNoFilter.Text)) {
            //    this.FilterLst.Where(item => item.Name != "RequestNo").Foreach(item => item.Clearup());
            //} else {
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

        public void CreateRoomRequest() {
            var _eventRid = this.SelectedEventRid;
            var _event = this.__eventLst.FirstOrDefault(item => item.RowID == _eventRid);
            var _bookingStartDate = _event?.wBookingStartDate?.Date ?? DateTime.MinValue;
            var _bookingEndDate = _event?.wBookingEndDate?.Date ?? DateTime.MaxValue;

            if (_bookingStartDate > DateTime.Now.Date) {
                ShowMessage(DialogType.Information, string.Format(Lang.txtBookingDeptRoomNotStart, _event.wName, _event.wBookingStartDate?.ToString("yyyy-MM-dd")));
            } else if (_bookingEndDate < DateTime.Now.Date) {
                ShowMessage(DialogType.Information, string.Format(Lang.txtBookingDeptRoomHasEnd, _event.wName, _event.wBookingEndDate?.ToString("yyyy-MM-dd")));
            } else if (_event != null && _event.wEndDate < DateTime.Now.Date) {
                ShowMessage(DialogType.Information, string.Format(Lang.txtBookingDeptRoomHasEnd, _event.wName, _event.wEndDate.ToString("yyyy-MM-dd")));
            } else {
                var _roomReq = new RoomRequestModel<RoomResponseViewModel>(this.__deptCd, _eventRid) {
                    IsEdit = true,
                    CheckInDate = _event == null || _event.wStartDate < DateTime.Now.Date ? DateTime.Now.Date : _event.wStartDate
                };

                this.RoomRequestLst.Insert(0, _roomReq);
            }
        }

        public void SaveRoomRequest(RoomRequestModel<RoomResponseViewModel> roomRequest) {
            this.__editRoomRequest = roomRequest;
        }

        public void EditRoomRequest(RoomRequestModel<RoomResponseViewModel> roomRequest) {
            if (roomRequest?.IsEditabled == true) {
                roomRequest.IsEdit = true;

                var copyRoomRequest = new RoomRequestModel<RoomResponseViewModel>(roomRequest.RequestDeptCd, roomRequest.EventRid);

                // Copy不Load戶口轉碼
                var _isExpanded = roomRequest.IsExpanded;
                roomRequest.IsExpanded = false;
                RollsMary.Share.Utils.CopyClassProperties(roomRequest, ref copyRoomRequest);
                roomRequest.IsExpanded = _isExpanded;

                // Copy不了ImageSource類型
                copyRoomRequest.AgentPortrait = roomRequest.AgentPortrait;
                copyRoomRequest.AgentOrgPortrait = roomRequest.AgentOrgPortrait;
                this.__editRoomRequestHistory.Add(copyRoomRequest);
            }
        }

        public void DeleteRoomRequest(RoomRequestModel<RoomResponseViewModel> roomRequest) {
            this.__editRoomRequest = roomRequest;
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
                        this.SaveRoomRequest(roomRequest);
                        this.RoomRequestSaveCommand.Execute(roomRequest);
                    }
                }
            }
        }
        #endregion

        #region Click To Dial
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
            this.ClickToDial(roomRequest);
        }

        private void ClickToDial(RoomRequestModel<RoomResponseViewModel> roomRequest) {
            if (roomRequest != null) {
                var _wMainCompNo = LoginInfo.wCompMainNo;
                var _wTelExt_Out = LoginInfo.wExt.ToString();
                var _wTelExt_In = LoginInfo.TelExt;
                var _wAgentCodeIn = roomRequest.StaffFollowedRid?.ToString();
                var _wTel = roomRequest.FollowedStaffTel;
                var _wCountryCode = roomRequest.FollowedStaffTelCountryCd;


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

        private void InitialWeChat() {
            __xmpp = XMPPChatService.GetSingleton();
            __xmpp.NewGroupChatMessage += OnNewGroupChatMessage;
            __xmpp.UserLeaveRoom += OnUserLeaveRoom;
            var _dept_crm = SysInfo.Department
                            .Where(x => (x.wUserLineGrp ?? string.Empty) == LoginInfo.wLineGrp && x.wIsRealDept == 'Y' && x.wCode?.ToUpper() == LoginInfo.wDept?.ToUpper())
                            .Select(x => x.wDeptCode_CRM).FirstOrDefault();
            __deptCd_CRM = string.IsNullOrWhiteSpace(_dept_crm) ? LoginInfo.wDept?.ToUpper() : _dept_crm;
        }

        private void CleanupWeChat() {
            if (__xmpp != null) {
                __xmpp.NewGroupChatMessage -= OnNewGroupChatMessage;
                __xmpp.UserLeaveRoom -= OnUserLeaveRoom;
                __xmpp = null;
            }
        }

        public void WeChatButton_Click(RoomRequestModel<RoomResponseViewModel> roomRequest) {
            // 記錄上一次wechat窗口位置，新窗口load完變釋放掉
            var _wechat = this.__wechat;
            var _nickname = __deptCd_CRM + "_" + LoginInfo.wUserId + "_" + LoginInfo.wCName;
            this.__wechat?.Close();
            this.__wechat = new WeChatWindow(LoginInfo.wUserId, _nickname);
            this.__wechat.Closed += (sender, e) => {
                //触发一次离开chatroom事件，用于更新部门其他用户的未读数
                __xmpp.ExitRoom(XMPPHelper.RoomId_Prefix + roomRequest.RequestNo);
                __xmpp.EnterRoom(_nickname, XMPPHelper.RoomId_Prefix + roomRequest.RequestNo);

                //roomRequest.RoomResponse.LoadLastMessage(roomRequest.RequestNo);
                roomRequest.RoomResponse.IsIMChatOpened = false;

                Task.Run(() => {

                    __xmpp.SetUserReadMessageByRoomId(roomRequest.RowId, roomRequest.RequestNo, LoginInfo.wUserRid ?? 0, LoginInfo.wUserId, __deptCd_CRM);
                    //foreach (var item in this.RoomRequestLst) {
                    //    item.UnreadMessageCount = __xmpp.GetUnreadMessageCount(item.RowId, LoginInfo.wUserRid ?? 0, item.RequestNo, LoginInfo.wUserId);
                    //}
                });

                var req = this.RoomRequestLst.FirstOrDefault(x => x.RequestNo == roomRequest.RequestNo);
                if (req != null) {
                    req.RoomResponse.UnreadMessageCount = 0;
                }

                this.__wechat = null;
            };
            this.__wechat.Loaded += (sender, e) => {
                if (_wechat != null) {
                    var window = sender as Window;
                    window.Top = _wechat.Top;
                    window.Left = _wechat.Left;
                    _wechat = null;
                }
            };
            //var title = string.Format("{0} - 訂房對話", roomRequest.RequestNo);
            Messenger.Default.Send<string>(roomRequest.RequestNo, "WeChat_Title");

            this.__wechat.Show();
        }


        [MethodImpl(MethodImplOptions.Synchronized)]
        private void OnNewGroupChatMessage(RollsMary.Share.IM.Model.User user, string roomid, string message, string[] fileIDs, DateTime stamp) {
            var requestno = roomid.Substring(roomid.IndexOf("_") + 1);
            var req = RoomRequestLst?.Where(x => x.RequestNo == requestno).FirstOrDefault();
            if (req != null) {
                try {
                    if (user.Dept == __deptCd_CRM) {
                        req.RoomResponse.UnreadMessageCount = 0;
                    } else {
                        req.RoomResponse.UnreadMessageCount += 1;
                    }

                    req.RoomResponse.IMChatNickName = user.Name + ": ";
                    req.RoomResponse.IMChatDept = user.Dept;
                    req.RoomResponse.IMChatMessage = message;
                    if (fileIDs != null) {
                        req.RoomResponse.IMChatMessage += RollsMary.Share.IM.Resources.Lang.txtPhoto_IM;
                    }
                } catch (Exception) {

                } finally {

                }
            }
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        private void OnUserLeaveRoom(RollsMary.Share.IM.Model.User user, string roomid) {
            var requestno = roomid.Substring(roomid.IndexOf("_") + 1);
            var req = RoomRequestLst.Where(x => x.RequestNo == requestno).FirstOrDefault();
            if (req != null) {
                if (user.Dept == __deptCd_CRM) {
                    try {
                        req.RoomResponse.UnreadMessageCount = 0;
                    } catch (Exception) {

                    } finally {

                    }
                }
            }
        }

        private void EnterRoom(params RoomRequestModel<RoomResponseViewModel>[] list) {
            if (list?.Length > 0) {
                var _cancelToken = new CancellationTokenSource();
                this.__wechatTokenLst.Add(_cancelToken);

                Task.Factory.StartNew(state => {
                    var _token = state as CancellationTokenSource;

                    foreach (var item in list.Where(item => item != null)) {
                        if (_token.Token.IsCancellationRequested) {
                            break;
                        } else {
                            var _roomid = XMPPHelper.RoomId_Prefix + item.RequestNo;

                            if (item != null) {
                                Debug.WriteLine(item.AgentCName);
                                item.RoomResponse.UnreadMessageCount = (ulong)__xmpp.GetUnreadMessageCount(item.RowId, LoginInfo.wUserRid ?? 0, item.RequestNo, LoginInfo.wUserId, __deptCd_CRM);
                                __xmpp.EnterRoom(__deptCd_CRM + "_" + LoginInfo.wUserId + "_" + LoginInfo.wCName, _roomid);
                            }
                        }
                    }

                    this.__wechatTokenLst.Remove(_token);
                }, _cancelToken, _cancelToken.Token).ContinueWith(task => task.Dispose());
            }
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

        #region Load Data
        // 界面懶加載Loaded事件調用，如果RoomResponseLst不為空，不去加載數據
        public void LoadRoomResponseData(RoomRequestModel<RoomResponseViewModel> roomRequest) {
            if (roomRequest != null) {
                roomRequest.IsLoaded = true;

                if (roomRequest.RoomResponse.RoomResponseLst.Count <= 0)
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
        private void LoadRoomResponseData(params RoomRequestModel<RoomResponseViewModel>[] list) {
            if (list?.Length > 0) {
                var _cancelToken = new CancellationTokenSource();
                this.__roomRepTokenLst.Add(_cancelToken);

                Task.Factory.StartNew(state => {
                    var _token = state as CancellationTokenSource;

                    foreach (var item in list.Where(item => item != null)) {
                        if (_token.Token.IsCancellationRequested) {
                            break;
                        } else {
                            item.RoomResponse.LoadData();
                        }
                    }

                    this.__roomRepTokenLst.Remove(_token);
                }, _cancelToken, _cancelToken.Token).ContinueWith(task => task.Dispose());
            }
        }

        /// <summary>
        /// 更新指定列表中的記錄
        /// (有跟沒有都要去load一次數據，load到數據后如果有記錄就更新，沒有的話就看selectedate是不是入住日期，如果是，則add new，搜索加上lst的搜索條件)
        /// </summary>
        /// <param name="deptRoomReqRid">記錄RowID</param>
        /// <param name="updateSubRecord">是否同時更新Sub Record</param>
        public void LoadData(long deptRoomReqRid, bool updateSubRecord) {
            var roomRequest = this.RoomRequestLst.FirstOrDefault(item => item.RowId == deptRoomReqRid);

            this.LoadData(roomRequest, deptRoomReqRid);

            if (roomRequest != null && updateSubRecord)
                this.LoadRoomResponseData(new[] { roomRequest });
        }

        public void LoadData(string requestNo) {
            var _requestNo = this.FilterLst.First(item => item.Name == "RequestNo");
            if (_requestNo != null) {
                _requestNo.Text = requestNo;
                this.LoadData();
            }
        }

        private async void LoadData(RoomRequestModel<RoomResponseViewModel> roomRequest, long pDeptRequestRid, char? pActionType = null) {
            var _rp = await Task.Run(() => this.LoadDeptRequestRoomByRowId(pDeptRequestRid, roomRequest != null));
            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    if (roomRequest != null) {
                        this.SetRoomRequestModel(ref roomRequest, _rp.wLst.First());
                    } else {
                        // 此處要判斷集合是否有些record，否則新增會出現兩條record(main and sub record都推送一次)
                        var _result = this.SetRoomRequestModel(_rp.wLst.First());
                        if (this.RoomRequestLst.FirstOrDefault(item => item.RowId == _result.RowId) == null)
                            this.RoomRequestLst.Add(_result);
                    }

                    // 如果是 Add, 自動打開Response，否則保存原來的狀態
                    if (pActionType == 'I') {
                        roomRequest.IsExpanded = true;
                        EnterRoom(roomRequest);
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
                } else {
                    _filter.Add($"pDeptCd=\"{this.__deptCd}\"");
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
            List<Option> _agentIdentityLst = null;
            ObservableCollection<Option> _statusLst = null;
            ObservableCollection<Option> _hotelLst = null;
            ObservableCollection<Option> _hotelRoomLst = null;
            ObservableCollection<Option> _deptLst = null;
            ObservableCollection<Option> _eventLst = null;
            GetDeptRequestRoomLstRp _rp = null;

            this.IsBusy = true;

            this.__wechatTokenLst.ForEach(item => item.Cancel());
            this.__roomRepTokenLst.ForEach(item => item.Cancel());

            this.__bgWorker?.CancelAsync();
            this.__bgWorker = BgWorker.DoWork(
                () => Parallel.Invoke(
                        () => _statusLst = this.__isInitial ? RequestRoomStatusLst.Get() : null,
                        () => _hotelLst = this.__isInitial ? Helper.OptionLst.HotelLst.Get(null, false) : null,
                        () => _hotelRoomLst = this.__isInitial ? HotelRoomLst.Get() : null,
                        () => _agentIdentityLst = this.__isInitial ? AgentIdentityDtlLst.Options : null,
                        () => _deptLst = this.__isInitial ? this.LoadDeptData() : null,
                        () => _eventLst = this.__isInitial ? this.LoadEventData() : null,
                        () => _rp = this.LoadDeptRequestRoom(this.PageVM.PageNum, this.PageVM.PageSize, filters, sortRule)
                    ),
                () => {
                    this.LoadStatusDataCallback(_statusLst, this.__isInitial);
                    this.LoadAgentIdentityDataCallback(_agentIdentityLst, this.__isInitial);
                    this.LoadDeptDataCallback(_deptLst, this.__isInitial);
                    this.LoadEventDataCallback(_eventLst, this.__isInitial);
                    this.LoadDeptRequestRoomCallback(_rp);
                    this.SetPage(_rp);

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

        private void LoadStatusDataCallback(ObservableCollection<Option> statusLst, bool shouldUpdateLst = false) {
            if (shouldUpdateLst) {
                this.StatusLst.Clear();

                if (statusLst?.Any() == true) {
                    this.StatusLst.AddRange(statusLst);
                }

                var filter = this.FilterLst.FirstOrDefault(item => item.Name == "RequestSatus");
                // filter的狀態需要加一個全部
                if (filter != null) {
                    var list = new ObservableCollection<Option>(statusLst.Select(item => new Option { Key = item.Key, Title = item.Title }));
                    list.Insert(0, new Option { Key = string.Empty, Title = string.Empty });
                    filter.ItemLst = list;
                }
            }
        }

        private void LoadAgentIdentityDataCallback(IEnumerable<Option> agentIdentityLst, bool shouldUpdateLst = false) {
            if (shouldUpdateLst) {
                this.AgentIdentityLst.Clear();
                this.AgentIdentityLst.AddRange(agentIdentityLst.Select(item => new Option { Key = item.Key, Title = item.Title, Color = new SolidColorBrush((Color)ColorConverter.ConvertFromString(item.wDescr)) }));
            }
        }

        private ObservableCollection<Option> LoadDeptData() {
            var _deptLst = RequestRoomDeptLst.Get();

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

        private void LoadEventDataCallback(ObservableCollection<Option> eventLst, bool shouldUpdateLst = false) {
            if (shouldUpdateLst) {
                // 事件時間中Calendar等有關聯，需要特別處理
                var eventFilter = this.FilterLst.First(item => item.Name == "Event");
                eventFilter.ItemLst = eventLst;
                eventFilter.PropertyChanged += (sender, e) => {
                    if (e.PropertyName == nameof(eventFilter.SelectedItem)) {
                        if (eventFilter.SelectedItem == null)
                            eventFilter.SelectedItem = eventLst.FirstOrDefault();
                        else
                            this.SetEvent(eventFilter.SelectedItem);
                    }
                };
                eventFilter.SelectedItem = eventLst.FirstOrDefault();
            }
        }

        private GetDeptRequestRoomLstRp LoadDeptRequestRoom(int pPageNum, int pPageSize, string[] filters, string sortRule) {
            try {
                string pFilterXML = $"<Filter {string.Join(" ", filters?.Where(filter => !string.IsNullOrWhiteSpace(filter)))} />";
                var _rt = new GetDeptRequestRoomLstRt {
                    pXMLFilter = pFilterXML,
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

                Helper.Utils.GCCollection(3000);
            } else {
                ShowMessage(DialogType.Error, rp.msg);
            }
        }

        private void SetPage(GetDeptRequestRoomLstRp rp) {
            if (rp?.wLst?.Length > 0) {
                this.PageVM.TotalRecord = rp.wLst.First().wRecordCount ?? 0;
            } else {
                this.PageVM.TotalRecord = 0;
                this.PageVM.PageNum = 0;
            }
        }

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
                wRoomRid = result.RoomTypeRid ?? 0,
                wBigBedCount = result.BigBedRoomAmt,
                wTwinBedCount = result.DoubleBedRoomAmt,
                wSetRoomCount = result.SuiteRoomAmt,
                wDayOfStay = result.DateOffset,
                wStartDate = result.CheckInDate.GetValueOrDefault(),
                wEndDate = result.CheckOutDate.GetValueOrDefault(),
                wRemark = result.Remark,
                wRequestDepartment = pActionType == 'I' ? this.__deptCd : result.RequestDeptCd,
                wRequestNo = pActionType == 'I' ? "" : result.RequestNo,
                wRespFlag = 'Y',
                wDeptFollowedCode = result.DeptFollowedCd,
                wStaffFollowedRid = result.StaffFollowedRid.GetValueOrDefault(0),
                wStatus = pActionType == 'I' ? "A" : result.Status,
                wCrtBy = pActionType == 'I' ? this.UpdateUserRid.GetValueOrDefault(0) : result.CrtByRid,
                wCrtDt = pActionType == 'I' ? DateTime.Now : result.CrtDt,
                wUpdBy = this.UpdateUserRid.GetValueOrDefault(0),
                wUpdDt = DateTime.Now,
                wEventRid = result.EventRid,
                wIsNewReqRoom = result.IsNewRequest ? 'Y' : 'N',
                wIsCancel = result.IsCancel ? 'Y' : 'N'
            };
        }

        private RoomRequestModel<RoomResponseViewModel> SetRoomRequestModel(GetDeptRequestRoomLstResult result) {
            var roomReq = new RoomRequestModel<RoomResponseViewModel>(result.wRequestDepartment, result.wEventRid);

            if (result != null) {
                roomReq.RowId = result.RowID;
                roomReq.AgentCodeIn = result.wAgentCodeIn;
                roomReq.AgentCode_Display = result.wAgentCode_Display;
                roomReq.AgentCName = result.wAgentCode_Name;
                roomReq.AgentIdentity = result.wAgentIdentity;
                roomReq.AgentPortrait = this.ConverteToBitmapImage(result.wAgentPortrait?.ToArray());
                roomReq.RequestNo = result.wRequestNo;
                roomReq.HotelRid = result.wHotelRid;
                roomReq.RoomTypeRid = result.wRoomRid;
                roomReq.BigBedRoomAmt = result.wBigBedCount;
                roomReq.DoubleBedRoomAmt = result.wTwinBedCount;
                roomReq.SuiteRoomAmt = result.wSetRoomCount;
                roomReq.CheckInDate = result.wStartDate;
                roomReq.CheckOutDate = result.wEndDate;
                roomReq.DeptFollowedCd = result.wDeptFollowedCode;
                roomReq.StaffFollowedRid = result.wStaffFollowedRid;
                roomReq.FollowedStaffTel = result.wStaffFollowedTel;
                roomReq.FollowedStaffTelExt = result.wStaffFollowedTelExt;
                roomReq.FollowedStaffTelCountryCd = result.wStaffFollowedTelCountryCd;
                roomReq.Remark = result.wRemark;
                roomReq.CrtByRid = result.wCrtBy;
                roomReq.CrtByName = "";
                roomReq.CrtDt = result.wCrtDt;
                roomReq.UpdByRid = result.wUpdBy;
                roomReq.UpdByName = result.wUpdByName;
                roomReq.UpdDt = result.wUpdDt;
                roomReq.RequestStatus = result.wReqStatus;
                roomReq.Status = result.wStatus;
                roomReq.RequestRoomAmt = result.wRequestRoomAmt;
                roomReq.CompletedRoomAmt = result.wCompleteRoomAmt;
                roomReq.ApprovedRoomAmt = result.wApprovedRoomAmt;
                roomReq.IsNewRequest = result.wIsNewReqRoom == 'Y';
                roomReq.IsCancel = result.wIsCancel == 'Y';
                roomReq.IsEditabled = string.Compare(result.wIsBookingExpired, "Y", true) != 0;
            }

            return roomReq;
        }

        private void SetRoomRequestModel(ref RoomRequestModel<RoomResponseViewModel> roomReq, GetDeptRequestRoomLstResult result) {
            if (result != null) {
                if (roomReq == null)
                    roomReq = new RoomRequestModel<RoomResponseViewModel>(result.wRequestDepartment, result.wEventRid);

                roomReq.RowId = result.RowID;
                roomReq.AgentCodeIn = result.wAgentCodeIn;
                roomReq.AgentCode_Display = result.wAgentCode_Display;
                roomReq.AgentCName = result.wAgentCode_Name;
                roomReq.AgentIdentity = result.wAgentIdentity;
                roomReq.AgentPortrait = this.ConverteToBitmapImage(result.wAgentPortrait?.ToArray());
                roomReq.RequestNo = result.wRequestNo;
                roomReq.HotelRid = result.wHotelRid;
                roomReq.RoomTypeRid = result.wRoomRid;
                roomReq.BigBedRoomAmt = result.wBigBedCount;
                roomReq.DoubleBedRoomAmt = result.wTwinBedCount;
                roomReq.SuiteRoomAmt = result.wSetRoomCount;
                roomReq.CheckInDate = result.wStartDate;
                roomReq.CheckOutDate = result.wEndDate;
                roomReq.DeptFollowedCd = result.wDeptFollowedCode;
                roomReq.StaffFollowedRid = result.wStaffFollowedRid;
                roomReq.FollowedStaffTel = result.wStaffFollowedTel;
                roomReq.FollowedStaffTelExt = result.wStaffFollowedTelExt;
                roomReq.FollowedStaffTelCountryCd = result.wStaffFollowedTelCountryCd;
                roomReq.Remark = result.wRemark;
                roomReq.CrtByRid = result.wCrtBy;
                roomReq.CrtByName = "";
                roomReq.CrtDt = result.wCrtDt;
                roomReq.UpdByRid = result.wUpdBy;
                roomReq.UpdByName = result.wUpdByName;
                roomReq.UpdDt = result.wUpdDt;
                roomReq.RequestStatus = result.wReqStatus;
                roomReq.Status = result.wStatus;
                roomReq.RequestRoomAmt = result.wRequestRoomAmt;
                roomReq.CompletedRoomAmt = result.wCompleteRoomAmt;
                roomReq.ApprovedRoomAmt = result.wApprovedRoomAmt;
                roomReq.IsNewRequest = result.wIsNewReqRoom == 'Y';
                roomReq.IsCancel = result.wIsCancel == 'Y';
                roomReq.IsEditabled = string.Compare(result.wIsBookingExpired, "Y", true) != 0;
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
