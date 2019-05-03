using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.ViewModel;
using RollsMary.Share.CRM.Controls;
using RollsMary.Share.CRM.Utils;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper;
using RollsMary.Share.IM.Helper;
using RollsMary.Share.IM.Service;
using RollsMary.Share.IM.View;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.VIP.Helper;
using RollsMary.VIP.Service;
using RollsMary.VIP.VIPService;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Runtime.CompilerServices;
using System.Threading;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;

namespace RollsMary.VIP.ViewModel.Birthday {
    public sealed class BirthdayLstViewModel : MvvmObserver {
        private bool __isInitial = true;
        private Option __region;
        private BackgroundWorker __bgWorker;
        private IVIPRepository __repositoty;
        private BirthdayDtlViewModel __edithBirthday;

        public event EventHandler Saved;

        #region Property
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

        // 篩選條件（IsFilterExpanded = true）
        private Filter __filterVM;
        public Filter FilterVM {
            get { return __filterVM ?? (__filterVM = new Filter()); }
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
                        // 日曆類型（新曆、舊曆）
                        // 什麽都沒選，則同時選擇新曆、舊曆
                        var _calendar = this.FilterVM["CalendarType"] as ComboBoxFilterItem;
                        var _birthdayRange = this.FilterVM["BirthdayRange"] as DateRangeFilterItem;
                        var _dateFormat = "yyyy-MM-dd";
                        if (_birthdayRange != null) {
                            // 日期範圍不能為空
                            if (_birthdayRange.StartDate == null && _birthdayRange.EndDate == null) {

                            } else if (_birthdayRange.StartDate != null && _birthdayRange.EndDate == null) {
                                _birthdayRange.EndDate = _birthdayRange.StartDate;
                            } else if (_birthdayRange.StartDate == null && _birthdayRange.EndDate != null) {
                                _birthdayRange.StartDate = _birthdayRange.EndDate;
                            }

                            // 冇選新/舊曆
                            if (string.IsNullOrWhiteSpace(_calendar.SelectedItem?.Key)) {
                                if (_birthdayRange.StartDate != null && _birthdayRange.EndDate != null) {
                                    // 如果開始、截止日期為同一天，按天顯示，否則按日期範圍顯示
                                    if (_birthdayRange.StartDate.Value.Date == _birthdayRange.EndDate.Value.Date) {
                                        _filterStr += $"{Lang.txtBirthday}：";
                                        // 新曆
                                        _filterStr += $"{_birthdayRange.StartDate.Value.Date.ToString(_dateFormat)} ({Lang.txtSolarCalendarType})";
                                        // 舊曆
                                        _filterStr += $" {ChineseCalendar.GetLunarYearMonthDay(_birthdayRange.StartDate.Value)} ({Lang.txtLunarCalendarType})";
                                    } else {
                                        _filterStr += $"{Lang.txtBirthday}：";
                                        // 新曆
                                        _filterStr += $"{_birthdayRange.StartDate.Value.ToString(_dateFormat)} {Lang.txtTo} {_birthdayRange.EndDate.Value.ToString(_dateFormat)} ({Lang.txtSolarCalendarType})";
                                        // 舊曆
                                        _filterStr += $" {ChineseCalendar.GetLunarYearMonthDay(_birthdayRange.StartDate.Value)} {Lang.txtTo} {ChineseCalendar.GetLunarYearMonthDay(_birthdayRange.EndDate.Value)} ({Lang.txtLunarCalendarType})";
                                    }
                                }
                            } else {
                                if (_birthdayRange.StartDate != null && _birthdayRange.EndDate != null) {
                                    // 如果開始、截止日期為同一天，按天顯示，否則按日期範圍顯示
                                    if (_birthdayRange.StartDate.Value.Date == _birthdayRange.EndDate.Value.Date) {
                                        // 舊曆
                                        if (_calendar.SelectedItem.Key == "Lunar") {
                                            _filterStr += $"{Lang.txtBirthday}：{ChineseCalendar.GetLunarYearMonthDay(_birthdayRange.StartDate.Value)} ({Lang.txtLunarCalendarType})";
                                        }
                                        // 新曆
                                        else {
                                            _filterStr += $"{Lang.txtBirthday}：{_birthdayRange.StartDate.Value.Date.ToString(_dateFormat)} ({Lang.txtSolarCalendarType})";
                                        }
                                    } else {
                                        // 舊曆
                                        if (_calendar.SelectedItem.Key == "Lunar") {
                                            _filterStr += $"{Lang.txtBirthday}：{ChineseCalendar.GetLunarYearMonthDay(_birthdayRange.StartDate.Value)} {Lang.txtTo} {ChineseCalendar.GetLunarYearMonthDay(_birthdayRange.EndDate.Value)} ({Lang.txtLunarCalendarType})";
                                        }
                                        // 新曆
                                        else {
                                            _filterStr += $"{Lang.txtBirthday}：{_birthdayRange.StartDate.Value.ToString(_dateFormat)} {Lang.txtTo} {_birthdayRange.EndDate.Value.ToString(_dateFormat)} ({Lang.txtSolarCalendarType})";
                                        }
                                    }
                                }
                            }
                        }

                        // 地區
                        if (!string.IsNullOrWhiteSpace(this.__region?.Key))
                            _filterStr += $" {Lang.txtRegionTitle}：{this.__region.Title}";

                        _calendar.Inorge = true;
                        _birthdayRange.Inorge = true;
                        _filterStr += "  " + this.FilterVM.FilterString;
                        _calendar.Inorge = false;
                        _birthdayRange.Inorge = false;

                        this.FilterStr = _filterStr;
                    }
                }
            }
        }

        // 是否展開顯示所有Sub Record
        private bool __isExpandedAll;
        public bool IsExpandedAll {
            get { return __isExpandedAll; }
            set {
                if (this.SetValue(ref __isExpandedAll, value)) {
                    this.BirthdayLst.Foreach(item => item.IsGiftDetailVisible = value);
                }
            }
        }

        // 日曆類型，用來通知Calendar更新數據
        private string __calendarType;
        public string CalendarType {
            get { return __calendarType; }
            private set { this.SetValue(ref __calendarType, value); }
        }

        // 可選篩選條件
        private ObservableCollection<FilterItem> __manualFilterLst;
        public ObservableCollection<FilterItem> ManualFilterLst {
            get { return __manualFilterLst ?? (__manualFilterLst = new ObservableCollection<FilterItem>()); }
        }

        private ObservableCollection<Option> __deptLst;
        public ObservableCollection<Option> DeptLst {
            get { return __deptLst ?? (__deptLst = new ObservableCollection<Option>()); }
        }

        private ObservableCollection<Option> __giftTypeLst;
        public ObservableCollection<Option> GiftTypeLst {
            get { return __giftTypeLst ?? (__giftTypeLst = new ObservableCollection<Option>()); }
        }

        private ObservableCollection<Option> __relationshipLst;
        public ObservableCollection<Option> RelationshipLst {
            get { return __relationshipLst ?? (__relationshipLst = new ObservableCollection<Option>()); }
        }

        private ObservableCollection<Option> __approvedStatusLst;
        public ObservableCollection<Option> ApprovedStatusLst {
            get { return __approvedStatusLst ?? (__approvedStatusLst = new ObservableCollection<Option>()); }
        }

        private ObservableCollection<Option> __giftStatusLst;
        public ObservableCollection<Option> GiftStatusLst {
            get { return __giftStatusLst ?? (__giftStatusLst = new ObservableCollection<Option>()); }
        }

        private ObservableCollection<Option> __smsStatusLst;
        public ObservableCollection<Option> SMSStatusLst {
            get { return __smsStatusLst ?? (__smsStatusLst = new ObservableCollection<Option>()); }
        }

        private ObservableCollection<Option> __agentIdentityLst;
        public ObservableCollection<Option> AgentIdentityLst {
            get { return __agentIdentityLst ?? (__agentIdentityLst = new ObservableCollection<Option>()); }
        }

        private ObservableCollection<Option> __regionLst;
        public ObservableCollection<Option> RegionLst {
            get { return __regionLst ?? (__regionLst = new ObservableCollection<Option>()); }
        }

        private ObservableCollection<Option> __ynLst;
        public ObservableCollection<Option> YNLst {
            get { return __ynLst ?? (__ynLst = new ObservableCollection<Option>(OptionLst.LoadYNLst(false))); }
        }

        private ObservableCollection<Option> __genderLst;
        public ObservableCollection<Option> GenderLst {
            get { return __genderLst ?? (__genderLst = new ObservableCollection<Option>()); }
        }

        private ObservableCollection<Option> __contactWayLst;
        public ObservableCollection<Option> ContactWayLst {
            get { return __contactWayLst ?? (__contactWayLst = new ObservableCollection<Option>()); }
        }

        private ObservableCollection<Option> __birthdaySourceLst;
        public ObservableCollection<Option> BirthdaySourceLst {
            get { return __birthdaySourceLst ?? (__birthdaySourceLst = new ObservableCollection<Option>()); }
        }

        private ObservableCollection<Option> __currencyLst;
        public ObservableCollection<Option> CurrencyLst {
            get { return __currencyLst ?? (__currencyLst = new ObservableCollection<Option>()); }
        }

        private ObservableCollection<BirthdayDtlViewModel> __birthdayLst;
        public ObservableCollection<BirthdayDtlViewModel> BirthdayLst {
            get { return __birthdayLst ?? (__birthdayLst = new ObservableCollection<BirthdayDtlViewModel>()); }
        }
        #endregion

        #region ICOMMAND
        public ICommand BirthdaySaveCommand {
            get { return this.Binding_RelayCommand(CommandLst.SaveCommand); }
        }

        private ICommand __showRowDetailCommand;
        public ICommand ShowRowDetailCommand {
            get { return __showRowDetailCommand ?? (__showRowDetailCommand = new RelayCommand<BirthdayDtlViewModel>(ShowRowDetail)); }
        }
        #endregion

        #region CONSTRUCTOR
        public BirthdayLstViewModel() {
            this.__repositoty = new VIPRepository();

            // 篩選條件
            this.InitialDefaultFilter();
            this.InitialManualFilter();
            this.InitialWeChat();
        }
        #endregion

        #region OVERRIDE
        public override void Cleanup() {
            this.__bgWorker?.CancelAsync();
            this.WechatTokenLst.ForEach(item => item.Cancel());

            this.CleanupWeChat();

            base.Cleanup();
        }

        public override void Set_ViewModel() {
            this.FunctionCd = "VIPBIRTHDAY";

            base.Set_ViewModel();
        }

        public override bool Before_SaveCommand() {
            var _edithBirthday = this.__edithBirthday;
            var _message = string.Empty;
            if (!_edithBirthday.IsValid(out _message)) {
                var _propValue = typeof(Lang).GetProperty(_message)?.GetValue(null, null);

                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, _propValue ?? _message));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            this.SaveResult(this.__edithBirthday);
        }
        #endregion

        #region Load Filter
        private void InitialDefaultFilter() {
            this.FilterVM.FilterLst.Add(new TextBoxFilterItem("AgentCode", 1, false) {
                Title = Lang.txtAgentCodeInTitle,
                StringFormat = "pAgentCode=\"{0}\""
            });

            this.FilterVM.FilterLst.Add(new TextBoxFilterItem("PersonName", 2, false) {
                Title = Lang.txtVIPPersonName,
                StringFormat = "pPersonName=\"{0}\""
            });

            this.FilterVM.FilterLst.Add(new ComboBoxFilterItem("CalendarType", 3, false) {
                Title = $"{Lang.txtSolarCalendarType}/{Lang.txtLunarCalendarType}",
                ItemsSource = OptionLst.LoadCalendarType(true),
                StringFormat = "pCalendarType=\"{0}\""
            });

            this.FilterVM.FilterLst.Add(new DateRangeFilterItem("BirthdayRange", 4, false) {
                DisplayMode = CalendarMode.Month,
                Title = Lang.txtBirthday,
                //TitleWidth = 60,
                RangeTitle = Lang.txtTo,
                AllowNull = false,
                StringFormat = "pStartDate=\"{0}\" pEndDate=\"{1}\""
            });

            this.FilterVM.FilterLst.Add(new ComboBoxFilterItem("GiftType", 5, false) {
                Title = Lang.txtBirthdayGiftType,
                ItemsSource = OptionLst.LoadGiftType(true),
                StringFormat = "pGiftType=\"{0}\""
            });

            this.FilterVM["CalendarType"].PropertyChanged += OnCalendarTypeChanged;
            this.FilterVM.FilterRemoved += OnFilterRemoved;

            this.FilterVM["CalendarType"].NotifyPropertyChanged(nameof(ComboBoxFilterItem.SelectedItem));
        }

        private void InitialManualFilter() {
            this.ManualFilterLst.Add(new ComboBoxFilterItem("GiftStatus", 6, true) {
                Title = Lang.txtBirthdayGiftStatus,
                ItemsSource = OptionLst.LoadGiftStatus(true),
                StringFormat = "pGiftStatus=\"{0}\""
            });

            this.ManualFilterLst.Add(new ComboBoxFilterItem("ApprovedStatus", 7, true) {
                Title = Lang.txtApprovedStatus,
                ItemsSource = OptionLst.LoadApprovedStatus(true),
                StringFormat = "pApprovedStatus=\"{0}\""
            });
        }

        private void OnCalendarTypeChanged(object sender, PropertyChangedEventArgs e) {
            if (e.PropertyName == nameof(ComboBoxFilterItem.SelectedItem)) {
                var _filter = sender as ComboBoxFilterItem;
                var _birthdayMonth = this.FilterVM["BirthdayRange"] as DateRangeFilterItem;
                if (_birthdayMonth != null) {
                    _birthdayMonth.IsChineseCalendar = string.IsNullOrWhiteSpace(_filter.SelectedItem?.Key) || _filter.SelectedItem?.Key == "Lunar";
                    _birthdayMonth.IsChineseFormat = _filter.SelectedItem?.Key == "Lunar";
                }
            }
        }

        private void OnFilterRemoved(FilterItem filter) {
            if (filter?.IsManual == true) {
                this.ManualFilterLst.Add(filter);
            }
        }

        public void AddFilter(FilterItem filter) {
            if (filter != null) {
                this.ManualFilterLst.Remove(filter);
                this.FilterVM.FilterLst.Add(filter);
            }
        }
        #endregion

        #region Load Data
        public void LoadData() {
            var _filterLst = new List<string> {
                $"pRegion=\"{this.__region?.Key}\"",
                $"pDeptFollow=\"{string.Join(",", LoginInfo.RoleFunctionList.Where(item => item.wFunctionCd == this.FunctionCd && item.wStatus == 'A' && (item.wActionType == "MDFOLLOW" || item.wActionType == "VIPFOLLOW")).Select(item => item.wActionType.Replace("FOLLOW", "")))}\""
            };

            _filterLst.AddRange(this.FilterVM.FilterLst.Select(item => item.ToString()));

            this.LoadData(_filterLst);
        }

        private void LoadData(IEnumerable<string> filterLst) {
            GetBirthdayLstRp _rp = null;
            GetAgentFollowForVIPResult[] _agentFollowLst = null;
            IEnumerable<Option> _deptLst = null;
            IEnumerable<Option> _giftTypeLst = null;
            IEnumerable<Option> _relationshipLst = null;
            IEnumerable<Option> _approvedStatusLst = null;
            IEnumerable<Option> _giftStatusLst = null;
            IEnumerable<Option> _smsStatusLst = null;
            IEnumerable<Option> _agentIdentityLst = null;
            IEnumerable<Option> _regionLst = null;
            IEnumerable<Option> _genderLst = null;
            IEnumerable<Option> _contactWayLst = null;
            IEnumerable<Option> _currencyLst = null;
            IEnumerable<Option> _birthdaySourceLst = null;

            this.__bgWorker?.CancelAsync();
            this.__bgWorker = BgWorker.DoWork(
                () => {
                    this.IsBusy = true;

                    Parallel.Invoke(
                        () => _deptLst = this.__isInitial ? OptionLst.LoadBirthdayDept(true) : null,
                        () => _giftTypeLst = this.__isInitial ? OptionLst.LoadGiftType(false) : null,
                        () => _relationshipLst = this.__isInitial ? OptionLst.LoadRelationship(false) : null,
                        () => _approvedStatusLst = this.__isInitial ? OptionLst.LoadApprovedStatus(false) : null,
                        () => _giftStatusLst = this.__isInitial ? OptionLst.LoadGiftStatus(false) : null,
                        () => _smsStatusLst = this.__isInitial ? OptionLst.LoadSMSStatus() : null,
                        () => _agentIdentityLst = this.__isInitial ? AgentIdentityDtlLst.Options : null,
                        () => _regionLst = this.__isInitial ? OptionLst.LoadBirthdayRegion(false) : null,
                        () => _genderLst = this.__isInitial ? OptionLst.LoadGender(false, false) : null,
                        () => _contactWayLst = this.__isInitial ? OptionLst.LoadContactWay(true) : null,
                        () => _currencyLst = this.__isInitial ? OptionLst.LoadBirthdayCurrency(true) : null,
                        () => _birthdaySourceLst = this.__isInitial ? OptionLst.LoadBirthdaySource(true) : null,
                        () => _rp = this.LoadVIPPersonBirthday(this.PageVM.PageNum, this.PageVM.PageSize, filterLst)
                    );

                    // 一次性獲取Birthday Record的戶口跟進組別、跟進人（避免重複調此接口）
                    _agentFollowLst = this.LoadAgentFollow(_rp?.wLst?.Select(item => item.wAgentCodeIn).ToArray());
                },
                () => {
                    this.LoadDeptCallback(_deptLst, this.__isInitial);
                    this.LoadGiftTypeCallback(_giftTypeLst, this.__isInitial);
                    this.LoadRelationshipCallback(_relationshipLst, this.__isInitial);
                    this.LoadApprovedStatusCallback(_approvedStatusLst, this.__isInitial);
                    this.LoadGiftStatusCallback(_giftStatusLst, this.__isInitial);
                    this.LoadSMSStatusCallback(_smsStatusLst, this.__isInitial);
                    this.LoadAgentIdentityCallback(_agentIdentityLst, this.__isInitial);
                    this.LoadRegionCallback(_regionLst, this.__isInitial);
                    this.LoadGenderCallback(_genderLst, this.__isInitial);
                    this.LoadContactWayCallback(_contactWayLst, this.__isInitial);
                    this.LoadCurrencyCallback(_currencyLst, this.__isInitial);
                    this.LoadBirthdaySourceCallback(_birthdaySourceLst, this.__isInitial);
                    // 加載數據
                    this.LoadVIPPersonBirthdayCallback(_rp, _agentFollowLst);
                    this.SetPage(_rp);

                    this.IsExpandedAll = false;
                    this.IsBusy = false;

                    this.__isInitial = false;
                },
                (e) => {
                    this.IsBusy = false;

                    ShowMessage(DialogType.Error, e.Message);
                }
            );
        }

        #region Load DropDown
        private void LoadDeptCallback(IEnumerable<Option> deptLst, bool shouldUpdate = false) {
            if (shouldUpdate) {
                this.DeptLst.Clear();
                this.DeptLst.AddRange(deptLst?.Select(item => new Option {
                    Key = item.Key,
                    KeyID = item.KeyID,
                    Title = item.Title,
                    Color = new SolidColorBrush((Color)ColorConverter.ConvertFromString(item.wDescr))
                }));
            }
        }

        private void LoadGiftTypeCallback(IEnumerable<Option> giftTypeLst, bool shouldUpdate = false) {
            if (shouldUpdate) {
                this.GiftTypeLst.Clear();
                this.GiftTypeLst.AddRange(giftTypeLst?.Select(item => new Option {
                    Key = item.Key,
                    Title = item.Title,
                    Color = new SolidColorBrush((Color)ColorConverter.ConvertFromString(item.wDescr))
                }));
            }
        }

        private void LoadRelationshipCallback(IEnumerable<Option> relationshipLst, bool shouldUpdate = false) {
            if (shouldUpdate) {
                this.RelationshipLst.Clear();
                this.RelationshipLst.AddRange(relationshipLst?.Select(item => new Option {
                    Key = item.Key,
                    Title = item.Title
                }));
            }
        }

        private void LoadApprovedStatusCallback(IEnumerable<Option> approvedStatusLst, bool shouldUpdate = false) {
            if (shouldUpdate) {
                this.ApprovedStatusLst.Clear();
                this.ApprovedStatusLst.AddRange(approvedStatusLst?.Select(item => new Option {
                    Key = item.Key,
                    Title = item.Title,
                    Color = new SolidColorBrush((Color)ColorConverter.ConvertFromString(item.wDescr))
                }));
            }
        }

        private void LoadGiftStatusCallback(IEnumerable<Option> giftStatusLst, bool shouldUpdate = false) {
            if (shouldUpdate) {
                this.GiftStatusLst.Clear();
                this.GiftStatusLst.AddRange(giftStatusLst?.Select(item => new Option {
                    Key = item.Key,
                    Title = item.Title,
                    Color = new SolidColorBrush((Color)ColorConverter.ConvertFromString(item.wDescr))
                }));
            }
        }

        private void LoadSMSStatusCallback(IEnumerable<Option> agentIdentityLst, bool shouldUpdate = false) {
            if (shouldUpdate) {
                this.SMSStatusLst.Clear();
                this.SMSStatusLst.AddRange(agentIdentityLst?.Select(item => new Option {
                    Key = item.Key,
                    Title = item.Title,
                    Color = new SolidColorBrush((Color)ColorConverter.ConvertFromString(item.wDescr))
                }));
            }
        }

        private void LoadAgentIdentityCallback(IEnumerable<Option> agentIdentityLst, bool shouldUpdate = false) {
            if (shouldUpdate) {
                this.AgentIdentityLst.Clear();
                this.AgentIdentityLst.AddRange(agentIdentityLst?.Select(item => new Option {
                    Key = item.Key,
                    Title = item.Title,
                    Color = new SolidColorBrush((Color)ColorConverter.ConvertFromString(item.wDescr))
                }));
            }
        }

        private void LoadRegionCallback(IEnumerable<Option> regionLst, bool shouldUpdate = false) {
            if (shouldUpdate) {
                this.RegionLst.Clear();
                this.RegionLst.AddRange(regionLst?.Select(item => new Option {
                    Key = item.Key,
                    Title = item.Title
                }));
            }
        }

        private void LoadGenderCallback(IEnumerable<Option> genderLst, bool shouldUpdate = false) {
            if (shouldUpdate) {
                this.GenderLst.Clear();
                this.GenderLst.AddRange(genderLst?.Select(item => new Option {
                    Key = item.Key,
                    Title = item.Title
                }));
            }
        }

        private void LoadContactWayCallback(IEnumerable<Option> cantactWayLst, bool shouldUpdate = false) {
            if (shouldUpdate) {
                this.ContactWayLst.Clear();
                this.ContactWayLst.AddRange(cantactWayLst?.Select(item => new Option {
                    Key = item.Key,
                    Title = item.Title
                }));
            }
        }

        private void LoadCurrencyCallback(IEnumerable<Option> currencyLst, bool shouldUpdate = false) {
            if (shouldUpdate) {
                this.CurrencyLst.Clear();
                this.CurrencyLst.AddRange(currencyLst?.Select(item => new Option {
                    Key = item.Key,
                    Title = item.Title
                }));
            }
        }

        private void LoadBirthdaySourceCallback(IEnumerable<Option> birthdaySourceLst, bool shouldUpdate = false) {
            if (shouldUpdate) {
                this.BirthdaySourceLst.Clear();
                this.BirthdaySourceLst.AddRange(birthdaySourceLst?.Select(item => new Option {
                    Key = item.Key,
                    Title = item.Title
                }));
            }
        }
        #endregion

        #region Load Birthday
        private GetBirthdayLstRp LoadVIPPersonBirthday(int pPageNum, int pPageSize, IEnumerable<string> filterLst) {
            var _xmlFilter = $"<Filter {(filterLst?.Any() == true ? string.Join(" ", filterLst.Where(filter => !string.IsNullOrWhiteSpace(filter))) : string.Empty)} />";
            var _rt = new GetBirthdayLstRt {
                pXMLFilter = _xmlFilter,
                bPageNum = pPageNum > 0 ? pPageNum : 1,
                bPageSize = pPageSize > 0 ? pPageSize : 15,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return __repositoty.GetBirthdayLst(_rt);
        }

        private GetAgentFollowForVIPResult[] LoadAgentFollow(string[] pAgentCodeInLst) {
            var _rt = new GetAgentFollowForVIPRt {
                pAgentCodeIn = pAgentCodeInLst,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = pAgentCodeInLst?.Length > 0 ? __repositoty.GetAgentFollow(_rt) : null;

            return _rp?.wLst?.Where(item => item.wUsrRid > 0).ToArray();
        }

        private void LoadVIPPersonBirthdayCallback(GetBirthdayLstRp _rp, GetAgentFollowForVIPResult[] pAgentFollowLst) {
            if (_rp != null) {
                if (_rp.msg == "OK") {
                    this.BirthdayLst.Clear();

                    if (_rp.wLst?.Length > 0) {
                        var _lst = _rp.wLst.Select(result => this.ConvertToBirthdayModel(result, pAgentFollowLst)).ToArray();
                        this.BirthdayLst.AddRange(_lst);

                        EnterRoom(_lst);
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, _rp.msg);
                }
            }
        }

        private BirthdayDtlViewModel ConvertToBirthdayModel(GetBirthdayLstResult result, GetAgentFollowForVIPResult[] pAgentFollowLst) {
            var _birthday = new BirthdayDtlViewModel(result.RowID, result.wVIPPersonRid, result.wYear, result.wIsLeapMonth) {
                FollowDeptRid = result.wFollowDeptRid,
                GiftType = result.wGiftType,
                AgentCodeIn = result.wAgentCodeIn,
                AgentCode_Display = result.wAgentCode_Display,
                AgentName = result.wAgentName,
                AgentIdentity = result.wAgentIdentity,
                PersonName = result.wPersonName,
                Relationship = result.wRelationship,
                AuthorizerName = result.wAuthorizerName,
                ApprovedStatus = result.wApprovedStatus,
                GiftStatus = result.wGiftStatus,
                IsChineseCalendar = result.wCalendarType == "Lunar",
                PresetGiftDt = result.wPresetGiftDt,
                CreditAmt = result.wCreditAmt.GetValueOrDefault(0),
                RollingAvgAmt = result.wRollingAvgAmt.GetValueOrDefault(0),
                BudgetRatio = result.wBudgetRatio,
                VIPPersonStatus = result.wVIPPersonStatus,
                SMSStatus = result.wSMSStatus,
                IsPushWeChat = result.wIsPushWeChat == 'Y',
                Region = result.wRegion,
                IsRefusedContact = result.wIsRefusedContact,
                UpdBy = result.wUpdBy,
                UpdDt = result.wUpdDt,
            };

            // 今年慶生日期
            if (_birthday.IsChineseCalendar) {
                _birthday.BirthdayOfThisYear = ChineseCalendar.GetSolarDate(result.wYear, result.wBirthdayMonth, result.wBirthdayDay, result.wIsLeapMonth == 'Y').GetValueOrDefault();
            } else {
                _birthday.BirthdayOfThisYear = new DateTime(result.wYear, result.wBirthdayMonth, result.wBirthdayDay);
            }

            // 慶生日期
            if (_birthday.IsChineseCalendar) {
                _birthday.Birthday = ChineseCalendar.GetSolarDate(result.wBirthdayYear, result.wBirthdayMonth, result.wBirthdayDay, result.wIsLeapMonth == 'Y');
            } else {
                _birthday.Birthday = new DateTime(result.wBirthdayYear, result.wBirthdayMonth, result.wBirthdayDay);
            }

            // VIP客户關係
            // 其他關係
            if (result.wRelationship == "999")
                _birthday.Relationship = result.wOtherRelationship;
            else
                _birthday.Relationship = this.RelationshipLst.FirstOrDefault(item => item.Key == result.wRelationship)?.Title ?? result.wRelationship;

            // 戶口跟進組別、跟進人
            var _lst = pAgentFollowLst?.Where(item => item.wAgentCodeIn == _birthday.AgentCodeIn).ToArray();
            _birthday.AgentFollowLst = _lst?.Length > 0 ? new ReadOnlyCollection<GetAgentFollowForVIPResult>(_lst) : null;

            // 跟進部門
            if (_birthday.FollowDeptRid <= 0) {
                _birthday.FollowDeptRid = this.DeptLst.FirstOrDefault()?.KeyID ?? 0;
            }

            // 如果組別不在當月，Insert一條記錄，此記錄為ReadOnly
            var _team = _birthday.FollowTeamLst?.FirstOrDefault(item => item.KeyID == result.wFollowTeamRid);
            if (_team == null) {
                _team = new Option { KeyID = result.wFollowTeamRid, Title = result.wFollowTeamName, IsEnabled = false };
                _birthday.FollowTeamLst.Add(_team);
            }
            _birthday.FollowTeam = _team;

            // 如果跟進人不在當月，Insert一條記錄，此記錄為ReadOnly
            var _usr = _birthday.FollowUsrLst?.FirstOrDefault(item => item.KeyID == result.wFollowUsrRid);
            if (_usr == null) {
                _usr = new Option { KeyID = result.wFollowUsrRid, Title = result.wFollowUsrName, IsEnabled = false };
                _birthday.FollowUsrLst.Add(_usr);
            }
            _birthday.FollowUsr = _usr;

            return _birthday;
        }

        private void SetPage(GetBirthdayLstRp _rp) {
            if (_rp?.wLst?.Length > 0) {
                this.PageVM.TotalRecord = _rp.wLst.First().wRecordCount;
            } else {
                this.PageVM.TotalRecord = 0;
                this.PageVM.PageNum = 0;
            }
        }
        #endregion
        #endregion

        #region Save Result
        private async void SaveResult(BirthdayDtlViewModel birthday) {
            if (birthday?.IsBusy == false) {
                birthday.IsBusy = true;

                this.IsBusy = true;

                var _rp = await Task.Run(() => this.SaveBirthdayResult(birthday, base.UpdateUserRid.GetValueOrDefault(0)));
                if (_rp?.msg == "OK") {
                    birthday.IsEdit = false;
                    birthday.BirthdayGiftLst.Foreach(item => item.IsEdit = false);

                    birthday.OnLoaded();

                    this.Saved?.Invoke(this, new EventArgs());
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                } else {
                    ShowMessage(DialogType.Error, _rp.msg);
                }

                this.IsBusy = false;

                birthday.IsBusy = false;
            }
        }

        private ActionBirthdayRp SaveBirthdayResult(BirthdayDtlViewModel birthday, long pUpdBy) {
            try {
                // 如果沒有經手人，拋出異常
                if (pUpdBy <= 0)
                    throw new ArgumentException(Lang.global_msgMissActionCode);

                var _rt = new ActionBirthdayRt {
                    pBirthdayLst = birthday.SetBirthdayResult(pUpdBy),
                    pBirthdayGiftLst = birthday.SetBirthdayGiftResult(pUpdBy),
                    pBirthdayGiftImgLst = birthday.SetBirthdayGiftImageResult(pUpdBy),
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };

                return __repositoty.ActionBirthday(_rt);
            } catch (Exception e) {
                return new ActionBirthdayRp { msg = e.Message };
            }
        }
        #endregion

        private void ShowRowDetail(BirthdayDtlViewModel birthday) {
            if (this.BirthdayLst.All(item => item.IsGiftDetailVisible))
                this.IsExpandedAll = true;
            else if (this.BirthdayLst.All(item => !item.IsGiftDetailVisible))
                this.IsExpandedAll = false;
        }

        public void SetBirthday(DateTime pBirthday) {
            var _birthdayRange = this.FilterVM["BirthdayRange"] as DateRangeFilterItem;
            if (_birthdayRange != null) {
                _birthdayRange.StartDate = pBirthday;
                _birthdayRange.EndDate = pBirthday;

                this.PageVM.PageNum = 1;
            }
        }

        public void SetRegion(Option pRegion) {
            if (this.__region != pRegion) {
                this.__region = pRegion;

                this.PageVM.PageNum = 1;
            }
        }

        public void FilterButton_Click(object sender, RoutedEventArgs e) {
            this.CalendarType = (this.FilterVM["CalendarType"] as ComboBoxFilterItem)?.SelectedItem?.Key;

            this.PageVM.PageNum = 1;
        }

        #region EVENT
        public void OnLoaded(object sender, RoutedEventArgs e) {
            // 登录IM
            XMPPChatService.GetSingleton().Login(LoginInfo.wUserId, XMPPHelper.LoginKey);
        }

        public void OnUnloaded(object sender, RoutedEventArgs e) {
            // 註銷IM
            XMPPChatService.GetSingleton().Logout();
        }
        #endregion

        #region Record Action Method
        public void EditBirthday(BirthdayDtlViewModel birthday) {
            if (birthday?.IsEditabled == true) {
                birthday.IsEdit = true;
                // Edit時自動打開Gift Detail
                birthday.IsGiftDetailVisible = true;
                birthday.BirthdayGiftLst.Where(item => item.IsEditabled).Foreach(item => item.IsEdit = true);
                birthday.Clone();
            }
        }

        public void CancelEditBirthday(BirthdayDtlViewModel birthday) {
            if (birthday == null) {

            } else if (birthday.RowID <= 0) {
                this.BirthdayLst.Remove(birthday);
            } else {
                // 恢復顯示舊數據
                bool _isPropertyChanged = birthday.IsPropertyChanged();
                bool _isCancelled = !_isPropertyChanged ? true : MessageBox.Show(Lang.global_MsgAskConfirmSave, Lang.global_txtAskConfirm, MessageBoxButton.YesNo) != MessageBoxResult.Yes;

                if (_isCancelled) {
                    if (_isPropertyChanged)
                        birthday.Restore();

                    birthday.IsEdit = false;
                    birthday.BirthdayGiftLst.Foreach(item => item.IsEdit = false);
                } else {
                    this.SaveBirthday(birthday);
                    this.BirthdaySaveCommand.Execute(birthday);
                }
            }
        }

        public void SaveBirthday(BirthdayDtlViewModel birthday) {
            this.__edithBirthday = birthday;
        }
        #endregion

        #region WeChat
        private Window __wechat;
        private XMPPChatService __xmpp;
        private string __deptCd_CRM; // 登錄部門簡寫

        private List<CancellationTokenSource> __wechatTokenLst;
        private List<CancellationTokenSource> WechatTokenLst {
            [MethodImpl(MethodImplOptions.Synchronized)]
            get { return __wechatTokenLst ?? (__wechatTokenLst = new List<CancellationTokenSource>()); }
        }

        private void InitialWeChat() {
            __xmpp = XMPPChatService.GetSingleton();
            __xmpp.NewGroupChatMessage += OnNewGroupChatMessage;
            __xmpp.UserLeaveRoom += OnUserLeaveRoom;
            var _dept_crm = SysInfo.Department
                            .Where(x => (x.wUserLineGrp ?? string.Empty) == LoginInfo.wLineGrp && x.wIsRealDept == 'Y' && x.wCode?.ToUpper() == LoginInfo.wDept?.ToUpper())
                            .Select(x => x.wDeptCode_CRM).FirstOrDefault();
            __deptCd_CRM = _dept_crm.IsNull(LoginInfo.wDept?.ToUpper());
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
            var _refno = roomid.Substring(roomid.IndexOf("_") + 1);
            var _birthday = BirthdayLst.FirstOrDefault(item => String.Compare(item.RefNo, _refno, true) == 0);
            if (_birthday != null) {
                try {
                    if (user.UserID == LoginInfo.wUserId) {
                        _birthday.ChatContext.UnreadMessageCount = 0;
                    } else {
                        _birthday.ChatContext.UnreadMessageCount += 1;
                    }
                } catch (Exception) {

                } finally {

                }
            }
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        private void OnUserLeaveRoom(RollsMary.Share.IM.Model.User user, string roomid) {
            var _refno = roomid.Substring(roomid.IndexOf("_") + 1);
            var _birthday = BirthdayLst.FirstOrDefault(item => item.RefNo == _refno);
            if (_birthday != null) {
                if (user.Dept == __deptCd_CRM) {
                    _birthday.ChatContext.UnreadMessageCount = 0;
                }
            }
        }

        // 進入聊天室
        private void EnterRoom(params BirthdayDtlViewModel[] list) {
            if (list?.Length > 0) {
                var _cancelToken = new CancellationTokenSource();
                this.WechatTokenLst.Add(_cancelToken);

                Task.Factory.StartNew(state => {
                    var _token = state as CancellationTokenSource;

                    foreach (var item in list.Where(item => item != null)) {
                        if (_token.Token.IsCancellationRequested) {
                            break;
                        } else {
                            // 未讀信息數量
                            item.ChatContext.UnreadMessageCount = (ulong)__xmpp.GetUnreadMessageCount_User(item.RowID, LoginInfo.wUserRid ?? 0, item.RefNo, LoginInfo.wUserId, __deptCd_CRM);
                            // 進入聊天室
                            __xmpp.EnterRoom(__deptCd_CRM + "_" + LoginInfo.wUserId + "_" + LoginInfo.wCName, XMPPHelper.RoomId_Prefix + item.RefNo);
                        }
                    }

                    try {
                        if (this.WechatTokenLst.Contains(_token))
                            this.WechatTokenLst.Remove(_token);
                    } catch { }
                }, _cancelToken, _cancelToken.Token);
            }
        }

        public void WeChatButton_Click(BirthdayDtlViewModel birthday) {
            var _birthday = birthday;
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
                __xmpp.ExitRoom(XMPPHelper.RoomId_Prefix + _birthday.RefNo);
                // 進入聊天室
                __xmpp.EnterRoom(_nickname, XMPPHelper.RoomId_Prefix + _birthday.RefNo);
                // 窗口已關閉
                _birthday.ChatContext.IsOpened = false;
                // 重設未讀數量
                Task.Run(() => {
                    __xmpp.SetUserReadMessageByRoomId(_birthday.RowID, _birthday.RefNo, LoginInfo.wUserRid ?? 0, LoginInfo.wUserId, __deptCd_CRM);
                });

                var _room = this.BirthdayLst.FirstOrDefault(item => item.RefNo == _birthday.RefNo);
                if (_room != null)
                    _room.ChatContext.UnreadMessageCount = 0;

                this.__wechat = null;
            };

            Messenger.Default.Send<Tuple<string, string>>(new Tuple<string, string>(_birthday.RefNo, string.Format($"{{0}} - {Lang.txtVIPBirthdaySpoken}", _birthday.RowID)), "WeChat_Title");

            this.__wechat.Show();
        }
        #endregion
    }
}
