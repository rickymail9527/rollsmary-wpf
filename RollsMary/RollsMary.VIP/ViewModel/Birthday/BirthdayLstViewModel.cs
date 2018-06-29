using RollsMary.Base.ViewModel;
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
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Input;
using System.Windows.Media;

namespace RollsMary.VIP.ViewModel.Birthday {
    public sealed class BirthdayLstViewModel : MvvmObserver {
        private bool __isInitial = true;
        private IVIPRepository __repositoty;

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

        private DateTime __birthday;
        public DateTime Birthday {
            get { return __birthday; }
            set { this.SetValue(ref __birthday, value); }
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
            get {
                return __ynLst ?? (__ynLst = new ObservableCollection<Option> {
                    new Option { Key = "N", Title = Lang.global_txtNo },
                    new Option { Key = "Y", Title = Lang.global_txtYes }
                });
            }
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

        public BirthdayLstViewModel() {
            __repositoty = new VIPRepository();
        }

        public void SetBirthday(DateTime pBirthday) {
            this.Birthday = pBirthday;

            this.LoadData();
        }

        #region Load Data
        public void LoadData() {
            string[] filter = null;
            //var reqNoFilter = this.FilterLst.First(item => item.Name == "RequestNo");
            //if (!string.IsNullOrWhiteSpace(reqNoFilter.Text)) {
            //    filter = new[] { reqNoFilter.ToString() };
            //} else {
            //    filter = this.FilterLst.Select(item => item.ToString()).ToArray();
            //}

            this.LoadData(filter);
        }

        private async void LoadData(string[] filters) {
            try {
                this.IsBusy = true;

                GetBirthdayLstRp _rp = null;
                GetAgentFollowForVIPResult[] _agentFollowLst = null;
                IEnumerable<Option> _deptLst = null;
                IEnumerable<Option> _giftTypeLst = null;
                IEnumerable<Option> _giftTypeColorLst = null;
                IEnumerable<Option> _relationshipLst = null;
                IEnumerable<Option> _approvedStatusLst = null;
                IEnumerable<Option> _giftStatusLst = null;
                IEnumerable<Option> _smsStatusLst = null;
                IEnumerable<Option> _agentIdentityLst = null;
                IEnumerable<Option> _regionLst = null;
                IEnumerable<Option> _genderLst = null;
                IEnumerable<Option> _contactWayLst = null;
                IEnumerable<Option> _birthdaySourceLst = null;
                IEnumerable<Option> _currencyLst = null;

                await Task.Run(() => Parallel.Invoke(
                    () => _deptLst = this.__isInitial ? this.LoadDept() : null,
                    () => _giftTypeLst = this.__isInitial ? this.LoadGiftType() : null,
                    () => _giftTypeColorLst = this.__isInitial ? this.LoadGiftTypeColor() : null,
                    () => _relationshipLst = this.__isInitial ? this.LoadRelationship() : null,
                    () => _approvedStatusLst = this.__isInitial ? this.LoadApprovedStatus() : null,
                    () => _giftStatusLst = this.__isInitial ? this.LoadGiftStatus() : null,
                    () => _smsStatusLst = this.__isInitial ? this.LoadSMSStatus() : null,
                    () => _agentIdentityLst = this.__isInitial ? this.LoadAgentIdentity() : null,
                    () => _regionLst = this.__isInitial ? this.LoadRegion() : null,
                    () => _genderLst = this.__isInitial ? Utils.LoadGender(false) : null,
                    () => _contactWayLst = this.__isInitial ? this.LoadContactWay() : null,
                    () => _birthdaySourceLst = this.__isInitial ? this.LoadBirthdaySource() : null,
                    () => _currencyLst = this.__isInitial ? this.LoadCurrency() : null,
                    () => _rp = this.LoadVIPPersonBirthday(this.PageVM.PageNum, this.PageVM.PageSize, filters))
                );

                await Task.Run(() => _agentFollowLst = this.LoadAgentFollow(_rp?.wLst?.Select(item => item.wAgentCodeIn).ToArray()));

                this.LoadDeptCallback(_deptLst, this.__isInitial);
                this.LoadGiftTypeCallback(_giftTypeLst, _giftTypeColorLst, this.__isInitial);
                this.LoadRelationshipCallback(_relationshipLst, this.__isInitial);
                this.LoadApprovedStatusCallback(_approvedStatusLst, this.__isInitial);
                this.LoadGiftStatusCallback(_giftStatusLst, this.__isInitial);
                this.LoadSMSStatusCallback(_smsStatusLst, this.__isInitial);
                this.LoadAgentIdentityCallback(_agentIdentityLst, this.__isInitial);
                this.LoadRegionCallback(_regionLst, this.__isInitial);
                this.LoadGenderCallback(_genderLst, this.__isInitial);
                this.LoadContactWayCallback(_contactWayLst, this.__isInitial);
                this.LoadBirthdaySourceCallback(_birthdaySourceLst, this.__isInitial);
                this.LoadCurrencyCallback(_currencyLst, this.__isInitial);
                this.LoadVIPPersonBirthdayCallback(_rp, _agentFollowLst);
                this.SetPage(_rp);

                this.__isInitial = false;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        private IEnumerable<Option> LoadDept() {
            return SysInfo.Department.Where(item => (item.wUserLineGrp ?? string.Empty) == LoginInfo.wLineGrp && item.wIsRealDept == 'Y').OrderBy(item => item.wSeqNo).Select(item => new Option() { Title = item.wCName, Key = string.IsNullOrWhiteSpace(item.wDeptCode_CRM) ? item.wCode : item.wDeptCode_CRM, KeyID = item.RowID }).ToList();
        }

        private void LoadDeptCallback(IEnumerable<Option> deptLst, bool shouldUpdateLst = false) {
            if (shouldUpdateLst) {
                this.DeptLst.Clear();
                this.DeptLst.AddRange(deptLst?.Select(item => new Option { Key = item.Key, KeyID = item.KeyID, Title = item.Title, Color = new SolidColorBrush((Color)ColorConverter.ConvertFromString(item.Key == "MD" ? "#FFF5A623" : "#FFB5A77E")) }));
            }
        }

        private IEnumerable<Option> LoadGiftType() {
            return Utils.GetCRMLookup("BIRTHDAY_GIFT_TYPE", false, false);
        }

        private IEnumerable<Option> LoadGiftTypeColor() {
            return Utils.GetCRMLookup("BIRTHDAY_GIFT_TYPE_COLOR", false, false);
        }

        private void LoadGiftTypeCallback(IEnumerable<Option> giftTypeLst, IEnumerable<Option> giftTypeColorLst, bool shouldUpdateLst = false) {
            if (shouldUpdateLst) {
                this.GiftTypeLst.Clear();
                this.GiftTypeLst.AddRange(giftTypeLst?.Select(item => new Option {
                    Key = item.Key,
                    Title = item.Title,
                    Color = new SolidColorBrush((Color)ColorConverter.ConvertFromString(giftTypeColorLst?.FirstOrDefault(x => x.Key == item.Key)?.Title ?? "#000000"))
                }));
            }
        }

        private IEnumerable<Option> LoadRelationship() {
            return Utils.GetCRMLookup("VIP_PERSON_RELATIONSHIP", false, false);
        }

        private void LoadRelationshipCallback(IEnumerable<Option> relationshipLst, bool shouldUpdateLst = false) {
            if (shouldUpdateLst) {
                this.RelationshipLst.Clear();
                this.RelationshipLst.AddRange(relationshipLst?.Select(item => new Option { Key = item.Key, Title = item.Title }));
            }
        }

        private IEnumerable<Option> LoadApprovedStatus() {
            return new[] {
                new Option { Key = "N", Title = "未批核", wDescr = "#FFD0021B" },
                new Option { Key = "Y", Title = "已批核", wDescr = "#FF347BCC" }
            };
        }

        private void LoadApprovedStatusCallback(IEnumerable<Option> approvedStatusLst, bool shouldUpdateLst = false) {
            if (shouldUpdateLst) {
                this.ApprovedStatusLst.Clear();
                this.ApprovedStatusLst.AddRange(approvedStatusLst?.Select(item => new Option { Key = item.Key, Title = item.Title, Color = new SolidColorBrush((Color)ColorConverter.ConvertFromString(item.wDescr)) }));
            }
        }

        private IEnumerable<Option> LoadGiftStatus() {
            return new[] {
                new Option { Key = "N", Title = "未送出", wDescr = "#FFD0021B" },
                new Option { Key = "Y", Title = "已送出", wDescr = "#FF347BCC" }
            };
        }

        private void LoadGiftStatusCallback(IEnumerable<Option> giftStatusLst, bool shouldUpdateLst = false) {
            if (shouldUpdateLst) {
                this.GiftStatusLst.Clear();
                this.GiftStatusLst.AddRange(giftStatusLst?.Select(item => new Option { Key = item.Key, Title = item.Title, Color = new SolidColorBrush((Color)ColorConverter.ConvertFromString(item.wDescr)) }));
            }
        }

        private IEnumerable<Option> LoadSMSStatus() {
            return new[] {
                new Option { Key = "N", Title = "未發送", wDescr = "#FFD0021B" },
                new Option { Key = "Y", Title = "已發送", wDescr = "#FF347BCC" }
            };
        }

        private void LoadSMSStatusCallback(IEnumerable<Option> agentIdentityLst, bool shouldUpdateLst = false) {
            if (shouldUpdateLst) {
                this.SMSStatusLst.Clear();
                this.SMSStatusLst.AddRange(agentIdentityLst?.Select(item => new Option { Key = item.Key, Title = item.Title, Color = new SolidColorBrush((Color)ColorConverter.ConvertFromString(item.wDescr)) }));
            }
        }

        private IEnumerable<Option> LoadAgentIdentity() {
            return AgentIdentityDtlLst.Options;
        }

        private void LoadAgentIdentityCallback(IEnumerable<Option> agentIdentityLst, bool shouldUpdateLst = false) {
            if (shouldUpdateLst) {
                this.AgentIdentityLst.Clear();
                this.AgentIdentityLst.AddRange(agentIdentityLst?.Select(item => new Option { Key = item.Key, Title = item.Title, Color = new SolidColorBrush((Color)ColorConverter.ConvertFromString(item.wDescr)) }));
            }
        }

        private IEnumerable<Option> LoadRegion() {
            return Utils.GetCRMLookup("BIRTHDAY_REGION", false, false);
        }

        private void LoadRegionCallback(IEnumerable<Option> regionLst, bool shouldUpdateLst = false) {
            if (shouldUpdateLst) {
                this.RegionLst.Clear();
                this.RegionLst.AddRange(regionLst?.Select(item => new Option {
                    Key = item.Key,
                    Title = item.Title
                }));
            }
        }

        private void LoadGenderCallback(IEnumerable<Option> genderLst, bool shouldUpdateLst = false) {
            if (shouldUpdateLst) {
                this.GenderLst.Clear();
                this.GenderLst.AddRange(genderLst?.Select(item => new Option {
                    Key = item.Key,
                    Title = item.Title
                }));
            }
        }

        private IEnumerable<Option> LoadContactWay() {
            return Utils.GetCRMLookup("VIP_PERSON_CONTACTWAY", false, false);
        }

        private void LoadContactWayCallback(IEnumerable<Option> cantactWayLst, bool shouldUpdateLst = false) {
            if (shouldUpdateLst) {
                this.ContactWayLst.Clear();
                this.ContactWayLst.AddRange(cantactWayLst?.Select(item => new Option {
                    Key = item.Key,
                    Title = item.Title
                }));
            }
        }

        private IEnumerable<Option> LoadCurrency() {
            return Utils.GetCRMLookup("BIRTHDAY_CURRENCY", false, false);
        }

        private void LoadCurrencyCallback(IEnumerable<Option> currencyLst, bool shouldUpdateLst = false) {
            if (shouldUpdateLst) {
                this.CurrencyLst.Clear();
                this.CurrencyLst.AddRange(currencyLst?.Select(item => new Option {
                    Key = item.Key,
                    Title = item.Title
                }));
            }
        }

        private IEnumerable<Option> LoadBirthdaySource() {
            return Utils.GetCRMLookup("VIP_BIRTHDAY_SOURCE", false, false);
        }

        private void LoadBirthdaySourceCallback(IEnumerable<Option> birthdaySourceLst, bool shouldUpdateLst = false) {
            if (shouldUpdateLst) {
                this.BirthdaySourceLst.Clear();
                this.BirthdaySourceLst.AddRange(birthdaySourceLst?.Select(item => new Option {
                    Key = item.Key,
                    Title = item.Title
                }));
            }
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

        private GetBirthdayLstRp LoadVIPPersonBirthday(int pPageNum, int pPageSize, string[] filters) {
            try {
                int _year = 0;
                int _month = 0;
                int _day = 0;
                bool _isLeapMonth = false;
                // 农历
                ChineseCalendar.GetLunarDay(this.Birthday, out _year, out _month, out _day, out _isLeapMonth);

                var _solarBirthday = $"pSolarYear=\"{this.Birthday.Year}\" pSolarMonth=\"{this.Birthday.Month}\" pSolarDay=\"{this.Birthday.Day}\"";
                var _lunarBirthday = $"pLunarYear=\"{_year}\" pLunarMonth=\"{_month}\" pLunarDay=\"{_day}\" pIsLeapMonth=\"{(_isLeapMonth ? 'Y' : 'N')}\"";

                string pFilterXML = $"<Filter {_solarBirthday} {_lunarBirthday} {(filters?.Length > 0 ? string.Join(" ", filters.Where(filter => !string.IsNullOrWhiteSpace(filter))) : null)} />";
                var _rt = new GetBirthdayLstRt {
                    pFilterXML = pFilterXML,
                    bPageNum = pPageNum > 0 ? pPageNum : 1,
                    bPageSize = pPageSize > 0 ? pPageSize : 15,
                    bIp = LoginInfo.wCurrentIp
                };

                return __repositoty.GetBirthdayLst(_rt);
            } catch (Exception e) {
                return new GetBirthdayLstRp { msg = e.Message };
            }
        }

        private void LoadVIPPersonBirthdayCallback(GetBirthdayLstRp rp, GetAgentFollowForVIPResult[] pAgentFollowLst) {
            if (rp != null) {
                if (rp.msg == "OK") {
                    this.BirthdayLst.Clear();

                    if (rp.wLst?.Length > 0) {
                        var list = rp.wLst.Select(result => this.ConvertToBirthdayModel(result, pAgentFollowLst));
                        this.BirthdayLst.AddRange(list);
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, string.Format("{0} {1}", "Get Dept Request Room Lst", rp.msg));
                }
            }
        }

        private BirthdayDtlViewModel ConvertToBirthdayModel(GetBirthdayLstResult result, GetAgentFollowForVIPResult[] pAgentFollowLst) {
            var _birthday = new BirthdayDtlViewModel(result.RowID, result.wVIPPersonRid, result.wYear, result.wIsLeapMonth) {
                FollowDeptRid = result.wFollowDeptRid,
                GiftTypeCd = result.wGiftType,
                AgentCodeIn = result.wAgentCodeIn,
                AgentCode_Display = result.wAgentCode_Display,
                AgentName = result.wAgentName,
                AgentIdentity = result.wAgentIdentity,
                PersonName = result.wPersonName,
                Relationship = result.wRelationship,
                ApprovedStatus = result.wApprovedStatus,
                GiftStatus = result.wGiftStatus,
                IsChineseCalendar = result.wCalendarType == "Lunar",
                PresetGiftDt = result.wPresetGiftDt,
                SMSStatus = result.wSMSStatus,
                IsPushWeChat = result.wIsPushWeChat == 'Y',
                Region = result.wRegion,
                IsRefusedContact = result.wIsRefusedContact,
                UpdBy = result.wUpdBy,
                UpdDt = result.wUpdDt
            };

            // 庆生日期
            if (_birthday.IsChineseCalendar) {
                _birthday.Birthday = ChineseCalendar.GetSolarDate(result.wBirthdayYear, result.wBirthdayMonth, result.wBirthdayDay, result.wIsLeapMonth == 'Y');
            } else {
                _birthday.Birthday = new DateTime(result.wBirthdayYear, result.wBirthdayMonth, result.wBirthdayDay);
            }

            // VIP客户关系
            _birthday.Relationship = this.RelationshipLst.FirstOrDefault(item => item.Key == result.wRelationship)?.Title ?? result.wRelationship;

            #region 戶口跟進組別、跟進人
            // 戶口跟進組別、跟進人
            {
                var _lst = pAgentFollowLst?.Where(item => item.wAgentCodeIn == _birthday.AgentCodeIn).ToArray();
                _birthday.AgentFollowLst = _lst?.Length > 0 ? new ReadOnlyCollection<GetAgentFollowForVIPResult>(_lst) : null;
            }

            // 如果組別不在當月，Insert一條記錄，此記錄為ReadOnly
            var _team = _birthday.FollowTeamLst?.FirstOrDefault(item => item.KeyID == result.wFollowTeamRid);
            if (_team == null) {
                _team = new Option { KeyID = result.wFollowTeamRid, Title = result.wFollowTeamName, IsEnabled = false };

                var _lst = _birthday.FollowTeamLst?.ToList() ?? new List<Option>();
                _lst.Insert(0, _team);
                _birthday.FollowTeamLst = new ReadOnlyCollection<Option>(_lst);
            }
            _birthday.FollowTeam = _team;

            // 如果跟進人不在當月，Insert一條記錄，此記錄為ReadOnly
            var _usr = _birthday.FollowUsrLst?.FirstOrDefault(item => item.KeyID == result.wFollowUsrRid);
            if (_usr == null) {
                _usr = new Option { KeyID = result.wFollowUsrRid, Title = result.wFollowUsrName, IsEnabled = false };

                var _lst = _birthday.FollowUsrLst?.ToList() ?? new List<Option>();
                _lst.Insert(0, _usr);
                _birthday.FollowUsrLst = new ReadOnlyCollection<Option>(_lst);
            }
            _birthday.FollowUsr = _usr;
            #endregion

            return _birthday;
        }

        private void SetPage(GetBirthdayLstRp rp) {
            if (rp?.wLst?.Length > 0) {
                this.PageVM.TotalRecord = rp.wLst.First().wRecordCount ?? 0;
            } else {
                this.PageVM.TotalRecord = 0;
                this.PageVM.PageNum = 0;
            }
        }
        #endregion

        private BirthdayDtlViewModel __edithBirthday;

        public ICommand BirthdaySaveCommand {
            get { return this.Binding_RelayCommand(CommandLst.SaveCommand); }
        }

        public void EditBirthday(BirthdayDtlViewModel pBirthday) {
            if (pBirthday?.IsEditabled == true) {
                pBirthday.IsEdit = true;

                pBirthday.BirthdayGiftLst.Where(item => item.IsEditabled).Foreach(item => item.IsEdit = true);
            }
        }

        public void SaveBirthday(BirthdayDtlViewModel pBirthday) {
            this.__edithBirthday = pBirthday;
        }

        public override void Set_ViewModel() {
            this.FunctionCd = "VIPBIRTHDAY";
            base.Set_ViewModel();
        }

        public override bool Before_SaveCommand() {
            var _edithBirthday = this.__edithBirthday;
            var message = string.Empty;
            if (!_edithBirthday.IsValid(out message)) {
                var propertyValue = typeof(Lang).GetProperty(message).GetValue(null, null);

                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, propertyValue == null ? message : propertyValue));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public async override void Run_SaveCommand() {
            // 定義臨時變量，防止異常保存，其他操作把__edithBirthday清空了
            var _edithBirthday = this.__edithBirthday;
            if (_edithBirthday?.IsBusy == false) {
                _edithBirthday.IsBusy = true;
                var _rp = await Task.Run(() => this.SaveBirthdayResult(_edithBirthday, base.UpdateUserRid.GetValueOrDefault(0)));
                if (_rp?.msg == "OK") {
                    _edithBirthday.IsEdit = false;
                    _edithBirthday.BirthdayGiftLst.Where(item => item.IsEditabled).Foreach(item => item.IsEdit = false);

                    //var RowId = _rp.wLst?.FirstOrDefault()?.RowID ?? 0;
                    //if (RowId > 0) {
                    //    _edithBirthday.RowId = RowId;
                    //    _edithBirthday.IsEdit = false;

                    //    // 刪除Edit Record History
                    //    this.__editRoomRequestHistory.Remove(item => item.RowId == _edithBirthday.RowId);

                    //    Messenger.Default.Send("Saved_Command", typeof(RoomRequestViewModel));

                    //    this.LoadData(_edithBirthday, RowId, pActionType);
                    //}
                } else {
                    ShowMessage(DialogType.Error, string.Format("{0} {1}", "Save Dept Request Room", _rp.msg));
                }

                _edithBirthday.IsBusy = false;
            }
        }

        private ActionBirthdayRp SaveBirthdayResult(BirthdayDtlViewModel pBirthday, long pUpdBy) {
            try {
                // 如果沒有經手人，拋出異常
                if (pUpdBy <= 0)
                    throw new ArgumentException(Lang.global_msgMissActionCode);

                var _rt = new ActionBirthdayRt {
                    pBirthdayLst = this.SetBirthdayResult(pBirthday, pUpdBy),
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

        private GetBirthdayResult[] SetBirthdayResult(BirthdayDtlViewModel pBirthday, long pUpdBy) {
            return new[] {
                new GetBirthdayResult {
                    RowID = pBirthday.RowID,
                    wVIPPersonRid = pBirthday.VIPPersonRid,
                    wYear = pBirthday.Year,
                    wIsLeapMonth = pBirthday.IsLeapMonth,
                    wGiftType = pBirthday.GiftTypeCd,
                    wIsPushWeChat = pBirthday.IsPushWeChat ? 'Y' : 'N',
                    wIsRefusedContact = pBirthday.IsRefusedContact,
                    wPresetGiftDt = pBirthday.PresetGiftDt,
                    wRegion = pBirthday.Region,
                    wFollowDeptRid = pBirthday.FollowDeptRid,
                    wFollowTeamRid = pBirthday.FollowTeamRid.Value,
                    wFollowUsrRid = pBirthday.FollowUsrRid.Value,
                    wApprovedStatus = pBirthday.ApprovedStatus,
                    wGiftStatus = pBirthday.GiftStatus,
                    wSMSStatus = pBirthday.SMSStatus,
                    wCrtBy = pUpdBy,
                    wCrtDt = DateTime.Now,
                    wUpdBy = pUpdBy,
                    wUpdDt = DateTime.Now,
                    wStatus = 'A',
                }
            };
        }
    }
}
