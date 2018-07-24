using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Share.CRM.Controls;
using RollsMary.Share.CRM.Utils;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper;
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
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;
using System.Windows.Media;

namespace RollsMary.VIP.ViewModel.Birthday {
    public sealed class BirthdayLstViewModel : MvvmObserver {
        private bool __isInitial = true;
        private BackgroundWorker __worker;
        private IVIPRepository __repositoty;
        private BirthdayDtlViewModel __edithBirthday;

        private DateTime __birthday;
        private Option __region;

        public event EventHandler Saved;

        #region Property
        private PageNavigatorViewModel __pageVM;
        public PageNavigatorViewModel PageVM {
            get {
                if (__pageVM == null) {
                    __pageVM = new PageNavigatorViewModel { PageSize = 15 };
                    __pageVM.PropertyChanged += (sender, e) => {
                        switch (e.PropertyName) {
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
                        var _calendar = this.FilterVM["CalendarType"];
                        if (!string.IsNullOrWhiteSpace(_calendar?.SelectedItem?.Key)) {
                            if (_calendar.SelectedItem.Key == "Lunar") {
                                _filterStr += $"{Lang.txtBirthday}：{ChineseCalendar.GetLunarYearMonthDay(this.__birthday)} ({Lang.txtLunarCalendarType})";
                            } else {
                                _filterStr += $"{Lang.txtBirthday}：{this.__birthday.ToString("yyyy-MM-dd")} ({Lang.txtSolarCalendarType})";
                            }
                        } else {
                            _filterStr += $"{Lang.txtBirthday}：{this.__birthday.ToString("yyyy-MM-dd")} ({Lang.txtSolarCalendarType})";
                            _filterStr += " ";
                            _filterStr += $"{ChineseCalendar.GetLunarYearMonthDay(this.__birthday)} ({Lang.txtLunarCalendarType})";
                        }

                        // 地區
                        if (!string.IsNullOrWhiteSpace(this.__region?.Key))
                            _filterStr += $" {Lang.txtRegionTitle}：{this.__region.Title}";

                        _calendar.Inorge = true;
                        _filterStr += "  " + this.FilterVM.FilterString;
                        _calendar.Inorge = false;

                        this.FilterStr = _filterStr;
                    }
                }
            }
        }



        // 是否展開所有Record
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
            get { return __ynLst ?? (__ynLst = new ObservableCollection<Option>(Utils.LoadYNLst(false))); }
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
            __repositoty = new VIPRepository();
        }
        #endregion

        #region OVERRIDE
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

        public async override void Run_SaveCommand() {
            var _edithBirthday = this.__edithBirthday;
            if (_edithBirthday.IsBusy == false) {
                _edithBirthday.IsBusy = true;

                this.IsBusy = true;

                var _rp = await Task.Run(() => this.SaveBirthdayResult(_edithBirthday, base.UpdateUserRid.GetValueOrDefault(0)));
                if (_rp?.msg == "OK") {
                    _edithBirthday.IsEdit = false;
                    _edithBirthday.BirthdayGiftLst.Foreach(item => item.IsEdit = false);

                    _edithBirthday.OnLoaded();

                    this.Saved?.Invoke(this, new EventArgs());
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                } else {
                    ShowMessage(DialogType.Error, _rp.msg);
                }

                this.IsBusy = false;

                _edithBirthday.IsBusy = false;
            }
        }
        #endregion

        #region Load Data
        public void LoadData() {
            var _filterLst = new List<string> {
                $"pBirthday=\"{this.__birthday.ToString("yyyy-MM-dd")}\"",
                $"pRegion=\"{this.__region?.Key}\""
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

            this.__worker?.CancelAsync();
            this.__worker = BgWorker.DoWork(
                () => {
                    this.IsBusy = true;

                    Parallel.Invoke(
                        () => _deptLst = this.__isInitial ? Utils.LoadBirthdayDept(true) : null,
                        () => _giftTypeLst = this.__isInitial ? Utils.LoadGiftType(false) : null,
                        () => _relationshipLst = this.__isInitial ? Utils.LoadRelationship(false) : null,
                        () => _approvedStatusLst = this.__isInitial ? Utils.LoadApprovedStatus(false) : null,
                        () => _giftStatusLst = this.__isInitial ? Utils.LoadGiftStatus(false) : null,
                        () => _smsStatusLst = this.__isInitial ? Utils.LoadSMSStatus() : null,
                        () => _agentIdentityLst = this.__isInitial ? AgentIdentityDtlLst.Options : null,
                        () => _regionLst = this.__isInitial ? Utils.LoadBirthdayRegion(false) : null,
                        () => _genderLst = this.__isInitial ? Utils.LoadGender(false, false) : null,
                        () => _contactWayLst = this.__isInitial ? Utils.LoadContactWay(true) : null,
                        () => _currencyLst = this.__isInitial ? Utils.LoadBirthdayCurrency(true) : null,
                        () => _birthdaySourceLst = this.__isInitial ? Utils.LoadBirthdaySource(true) : null,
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
                    // 篩選條件
                    this.SetFilter(this.__isInitial);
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

        #region Load Filter
        private void SetFilter(bool shouldUpdate = false) {
            if (shouldUpdate) {
                this.FilterVM.FilterLst.Add(new FilterItem("AgentCode", FilterType.TextBox, 1, false) {
                    Title = Lang.txtAgentCodeInTitle,
                    StringFormat = "pAgentCode=\"{0}\""
                });

                this.FilterVM.FilterLst.Add(new FilterItem("CalendarType", FilterType.ComboBox, 2, false) {
                    Title = $"{Lang.txtSolarCalendarType}/{Lang.txtLunarCalendarType}",
                    ItemsSource = Utils.LoadCalendarType(true),
                    StringFormat = "pCalendarType=\"{0}\""
                });

                this.FilterVM.FilterLst.Add(new FilterItem("ApprovedStatus", FilterType.ComboBox, 3, false) {
                    Title = Lang.txtApprovedStatus,
                    ItemsSource = Utils.LoadApprovedStatus(true),
                    StringFormat = "pApprovedStatus=\"{0}\""
                });

                this.FilterVM.FilterLst.Add(new FilterItem("GiftType", FilterType.ComboBox, 4, false) {
                    Title = Lang.txtBirthdayGiftType,
                    ItemsSource = Utils.LoadGiftType(true),
                    StringFormat = "pGiftType=\"{0}\""
                });

                this.FilterVM.FilterLst.Add(new FilterItem("GiftStatus", FilterType.ComboBox, 5, false) {
                    Title = Lang.txtBirthdayGiftStatus,
                    ItemsSource = Utils.LoadGiftStatus(true),
                    StringFormat = "pGiftStatus=\"{0}\""
                });
            }
        }
        #endregion

        #region Load Birthday
        private GetBirthdayLstRp LoadVIPPersonBirthday(int pPageNum, int pPageSize, IEnumerable<string> filterLst) {
            var _xmlFilter = $"<Filter {(filterLst?.Any() == true ? string.Join(" ", filterLst.Where(filter => !string.IsNullOrWhiteSpace(filter))) : null)} />";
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

            return _rp?.wLst;
        }

        private void LoadVIPPersonBirthdayCallback(GetBirthdayLstRp _rp, GetAgentFollowForVIPResult[] pAgentFollowLst) {
            if (_rp != null) {
                if (_rp.msg == "OK") {
                    this.BirthdayLst.Clear();

                    if (_rp.wLst?.Length > 0) {
                        var _lst = _rp.wLst.Select(result => this.ConvertToBirthdayModel(result, pAgentFollowLst));
                        this.BirthdayLst.AddRange(_lst);
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, _rp.msg);
                }
            }
        }

        private BirthdayDtlViewModel ConvertToBirthdayModel(GetBirthdayLstResult result, GetAgentFollowForVIPResult[] pAgentFollowLst) {
            var _birthday = new BirthdayDtlViewModel(result.RowID, result.wVIPPersonRid, result.wYear, result.wIsLeapMonth, this.__birthday) {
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
                CreditAmt = result.wCreditAmt,
                RollingAvgAmt = result.wRollingAvgAmt.GetValueOrDefault(0),
                SMSStatus = result.wSMSStatus,
                IsPushWeChat = result.wIsPushWeChat == 'Y',
                Region = result.wRegion,
                IsRefusedContact = result.wIsRefusedContact,
                UpdBy = result.wUpdBy,
                UpdDt = result.wUpdDt,
            };

            // 庆生日期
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

            // 跟進部門
            //_birthday.DeptLst.AddRange(this.DeptLst.Select(item => new Option {
            //    Key = item.Key,
            //    KeyID = item.KeyID,
            //    Title = item.Title,
            //    Color = item.Color
            //}));

            // 戶口跟進組別、跟進人
            {
                var _lst = pAgentFollowLst?.Where(item => item.wAgentCodeIn == _birthday.AgentCodeIn).ToArray();
                _birthday.AgentFollowLst = _lst?.Length > 0 ? new ReadOnlyCollection<GetAgentFollowForVIPResult>(_lst) : null;
            }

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
                this.PageVM.TotalRecord = _rp.wLst.First().wRecordCount ?? 0;
            } else {
                this.PageVM.TotalRecord = 0;
                this.PageVM.PageNum = 0;
            }
        }
        #endregion
        #endregion

        #region Save Result
        private ActionBirthdayRp SaveBirthdayResult(BirthdayDtlViewModel pBirthday, long pUpdBy) {
            try {
                // 如果沒有經手人，拋出異常
                if (pUpdBy <= 0)
                    throw new ArgumentException(Lang.global_msgMissActionCode);

                var _rt = new ActionBirthdayRt {
                    pBirthdayLst = pBirthday.SetBirthdayResult(pUpdBy),
                    pBirthdayGiftLst = pBirthday.SetBirthdayGiftResult(pUpdBy),
                    pBirthdayGiftImgLst = pBirthday.SetBirthdayGiftImageResult(pUpdBy),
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
            if (this.__birthday != pBirthday) {
                this.__birthday = pBirthday;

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
            this.CalendarType = this.FilterVM["CalendarType"]?.SelectedItem?.Key;

            this.PageVM.PageNum = 1;
        }

        public void EditBirthday(BirthdayDtlViewModel birthday) {
            if (birthday?.IsEditabled == true) {
                birthday.IsEdit = true;
                // Edit時自動打開Gift Detail
                birthday.IsGiftDetailVisible = true;
                birthday.BirthdayGiftLst.Where(item => item.IsEditabled).Foreach(item => item.IsEdit = true);
            }
        }

        public void SaveBirthday(BirthdayDtlViewModel birthday) {
            this.__edithBirthday = birthday;
        }
        public async void DownloadExcel(object sender, RoutedEventArgs e) {
            //需要改傳入的參數
            //// 生日名單 報表測試
            //string _rptParam = string.Format("pReport={0}&pYear={1}&pMonth={2}", "rBirthdayReport", "2018", "7");
            //禮品卡名單（轉碼少於一億）報表測試
            //string _rptParam = string.Format("pReport={0}&pYear={1}&pMonth={2}", "rBirthdayReport002", "2018", "7");
            //退款表（澳門） 
            //string _rptParam = string.Format("pReport={0}&pYear={1}&pMonth={2}&pRegion={3}", "rMFMBirthdayRefundReport", "2018", "7", "MFM");
            //退款表（馬尼拉） 
            //string _rptParam = string.Format("pReport={0}&pYear={1}&pMonth={2}&pRegion={3}", "rMNLBirthdayRefundReport", "2018", "7", "MNL");
            //批核表（澳門VIP）
            //string _rptParam = string.Format("pReport={0}&pYear={1}&pMonth={2}&pRegion={3}", "rMFMBirthdayApprovalReport", "2018", "7", "MFM");
            //批核表（馬尼拉）
            //string _rptParam = string.Format("pReport={0}&pYear={1}&pMonth={2}&pRegion={3}", "rMNLBirthdayApprovalReport", "2018", "7", "MNL");
            //批核表（星級及玩家）
            string _rptParam = string.Format("pReport={0}&pYear={1}&pMonth={2}&pRegion={3}", "rStarBirthdayApprovalReport", "2018", "7", "");
            try {
                GenAccessTokenRp _rp = await __repositoty.GenAccessToken(_rptParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    GetExcelExportRp _grp = await __repositoty.GetExcelExport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0)
                            throw new CustomException(Lang.global_msgNoRecord);
                        Open_Files(_grp.pData, base.FunctionCd, ExportFileType.EXCEL, 0);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg + _grp.msgInfo);
                    }

                }
            } catch (Exception ex) {
                throw ex;
            }
        }
    }
}
