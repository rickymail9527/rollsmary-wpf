using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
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
using System.ComponentModel.DataAnnotations;
using System.Globalization;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;

namespace RollsMary.VIP.ViewModel {
    public sealed class PersonDtlViewModel : MvvmObserver {
        #region PRIVATE VARIABLES
        private readonly IVIPRepository __repository;
        #endregion

        #region PROPERTY
        public long VIPPersonRid { get; private set; }
        public char pActionType { get; private set; }

        private UcAgentViewModel __ucAgentVM;
        public UcAgentViewModel UcAgentVM {
            get { return __ucAgentVM ?? (__ucAgentVM = new UcAgentViewModel() { VisAgentCodeText = Visibility.Collapsed, IsShowAgentRemark = false }); }
        }

        [Required(AllowEmptyStrings = false, ErrorMessage = nameof(Lang.txtVIPAgentCode))]
        public string AgentCodeIn {
            get { return UcAgentVM.AgentData?.wAgentCodeIn; }
        }

        private string __personName;
        [Required(AllowEmptyStrings = false, ErrorMessage = nameof(Lang.txtVIPPersonName))]
        public string PersonName {
            get { return __personName; }
            set { this.SetValue(ref __personName, value); }
        }

        private string __personIdentityCd;
        [Required(AllowEmptyStrings = false, ErrorMessage = nameof(Lang.txtVIPPersonIdentity))]
        public string PersonIdentityCd {
            get { return __personIdentityCd; }
            set { this.SetValue(ref __personIdentityCd, value); }
        }

        private string __authorizerAgentCodeIn;
        [Required(AllowEmptyStrings = false, ErrorMessage = nameof(Lang.txtVIPAuthorizer))]
        public string AuthorizerAgentCodeIn {
            get { return __authorizerAgentCodeIn; }
            set { this.SetValue(ref __authorizerAgentCodeIn, value); }
        }

        private Option __authorizer;
        [Required(AllowEmptyStrings = false, ErrorMessage = nameof(Lang.txtVIPAuthorizer))]
        public Option Authorizer {
            get { return __authorizer; }
            set {
                this.SetValue(ref __authorizer, value);
                if (value == null)
                    this.AuthorizerIdentity = null;
                else
                    this.AuthorizerIdentity = this.AgentIdentityLst.FirstOrDefault(item => item.Key == value.wDescr);
            }
        }

        private Option __authorizerIdentity;
        [Required(AllowEmptyStrings = false, ErrorMessage = nameof(Lang.txtVIPAuthorizerIdentity))]
        public Option AuthorizerIdentity {
            get { return __authorizerIdentity; }
            private set { this.SetValue(ref __authorizerIdentity, value); }
        }

        [Required(AllowEmptyStrings = false, ErrorMessage = nameof(Lang.txtVIPAuthorizerIdentity))]
        private string AuthorizerIdentityCd {
            get { return AuthorizerIdentity?.Key; }
        }

        private string __relationshipCd;
        [Required(AllowEmptyStrings = false, ErrorMessage = nameof(Lang.txtVIPPersonRelationship))]
        public string RelationshipCd {
            get { return __relationshipCd; }
            set { this.SetValue(ref __relationshipCd, value); }
        }

        private string __genderCd;
        [Required(AllowEmptyStrings = false, ErrorMessage = nameof(Lang.txtVIPPersonGender))]
        public string GenderCd {
            get { return __genderCd; }
            set { this.SetValue(ref __genderCd, value); }
        }

        private string __calendarTypeCd;
        [Required(AllowEmptyStrings = false, ErrorMessage = nameof(Lang.txtCalendarType))]
        public string CalendarTypeCd {
            get { return __calendarTypeCd; }
            set { this.SetValue(ref __calendarTypeCd, value); }
        }

        private DateTime? __birthday;
        [Required(ErrorMessage = nameof(Lang.txtVIPBirthday))]
        public DateTime? Birthday {
            get { return __birthday == DateTime.MinValue ? null : __birthday; }
            set { this.SetValue(ref __birthday, value); }
        }

        private DateTime? __solarBirthday;
        [Required(ErrorMessage = nameof(Lang.txtSolarBirthday))]
        public DateTime? SolarBirthday {
            get { return __solarBirthday == DateTime.MinValue ? null : __solarBirthday; }
            set { this.SetValue(ref __solarBirthday, value); }
        }

        private DateTime? __lunarBirthday;
        [Required(ErrorMessage = nameof(Lang.txtLunarBirthday))]
        public DateTime? LunarBirthday {
            get { return __lunarBirthday == DateTime.MinValue ? null : __lunarBirthday; }
            set { this.SetValue(ref __lunarBirthday, value); }
        }

        [Required(ErrorMessage = nameof(Lang.txtAgentFollowTeam))]
        [Range(1, long.MaxValue, ErrorMessage = nameof(Lang.txtAgentFollowTeam))]
        public long? FollowTeamRid {
            get { return FollowTeam?.KeyID; }
        }

        private Option __followTeam;
        [Required(ErrorMessage = nameof(Lang.txtAgentFollowTeam))]
        public Option FollowTeam {
            get { return __followTeam; }
            set {
                this.SetValue(ref __followTeam, value);

                var _lst = this.AgentFollowLst?.Where(item => item.wTeamRid == value?.KeyID).Select(item => new Option { KeyID = item.wUsrRid, Title = item.wUsrName }).ToList();
                this.FollowUsrLst = _lst?.Count > 0 ? new ReadOnlyCollection<Option>(_lst) : null;
            }
        }

        [Required(ErrorMessage = nameof(Lang.txtAgentFollowUsr))]
        [Range(1, long.MaxValue, ErrorMessage = nameof(Lang.txtAgentFollowUsr))]
        public long? FollowUsrRid {
            get { return FollowUsr?.KeyID; }
        }

        private Option __followUsr;
        [Required(ErrorMessage = nameof(Lang.txtAgentFollowUsr))]
        public Option FollowUsr {
            get { return __followUsr; }
            set { this.SetValue(ref __followUsr, value); }
        }

        private string __contactWayCd;
        [Required(AllowEmptyStrings = false, ErrorMessage = nameof(Lang.txtContactWay))]
        public string ContactWayCd {
            get { return __contactWayCd; }
            set { this.SetValue(ref __contactWayCd, value); }
        }

        private string __telNumber;
        public string TelNumber {
            get { return __telNumber; }
            set { this.SetValue(ref __telNumber, value); }
        }

        private string __whatsappNumber;
        public string WhatsappNumber {
            get { return __whatsappNumber; }
            set { this.SetValue(ref __whatsappNumber, value); }
        }

        private string __weChatName;
        public string WeChatName {
            get { return __weChatName; }
            set { this.SetValue(ref __weChatName, value); }
        }

        private string __weChatNumber;
        public string WeChatNumber {
            get { return __weChatNumber; }
            set { this.SetValue(ref __weChatNumber, value); }
        }

        private bool __isWeChatVerify;
        public bool IsWeChatVerify {
            get { return __isWeChatVerify; }
            set { this.SetValue(ref __isWeChatVerify, value); }
        }

        private bool __isPresentGift = true;
        public bool IsPresentGift {
            get { return __isPresentGift; }
            set { this.SetValue(ref __isPresentGift, value); }
        }

        private bool __isAuthorizer;
        public bool IsAuthorizer {
            get { return __isAuthorizer; }
            set { this.SetValue(ref __isAuthorizer, value); }
        }

        private decimal? __budgetRatio;
        [Required(ErrorMessage = nameof(Lang.txtBudgetRatio))]
        [Range(0, 1, ErrorMessage = nameof(Lang.txtBudgetRatio))]
        public decimal? BudgetRatio {
            get { return __budgetRatio; }
            set { this.SetValue(ref __budgetRatio, value); }
        }

        private string __statusCd;
        [Required(AllowEmptyStrings = false, ErrorMessage = nameof(Lang.global_txtStatus))]
        public string StatusCd {
            get { return __statusCd; }
            set { this.SetValue(ref __statusCd, value); }
        }

        private ReadOnlyCollection<Option> __agentIdentityLst;
        public ReadOnlyCollection<Option> AgentIdentityLst {
            get { return __agentIdentityLst; }
            set { this.SetValue(ref __agentIdentityLst, value); }
        }

        private ReadOnlyCollection<Option> __personIdentityLst;
        public ReadOnlyCollection<Option> PersonIdentityLst {
            get { return __personIdentityLst; }
            set { this.SetValue(ref __personIdentityLst, value); }
        }

        private ReadOnlyCollection<Option> __authorizerLst;
        public ReadOnlyCollection<Option> AuthorizerLst {
            get { return __authorizerLst; }
            set { this.SetValue(ref __authorizerLst, value); }
        }

        private ReadOnlyCollection<Option> __relationshipLst;
        public ReadOnlyCollection<Option> RelationshipLst {
            get { return __relationshipLst; }
            set { this.SetValue(ref __relationshipLst, value); }
        }

        private ReadOnlyCollection<Option> __genderLst;
        public ReadOnlyCollection<Option> GenderLst {
            get { return __genderLst; }
            set { this.SetValue(ref __genderLst, value); }
        }

        private ReadOnlyCollection<Option> __calendarTypeLst;
        public ReadOnlyCollection<Option> CalendarTypeLst {
            get { return __calendarTypeLst; }
            set { this.SetValue(ref __calendarTypeLst, value); }
        }

        private ReadOnlyCollection<Option> __contactWayLst;
        public ReadOnlyCollection<Option> ContactWayLst {
            get { return __contactWayLst; }
            set { this.SetValue(ref __contactWayLst, value); }
        }

        private ReadOnlyCollection<GetAgentFollowForVIPResult> __agentFollowLst;
        public ReadOnlyCollection<GetAgentFollowForVIPResult> AgentFollowLst {
            get { return __agentFollowLst; }
            private set {
                this.SetValue(ref __agentFollowLst, value);

                var _lst = value?.GroupBy(item => new { item.wTeamRid, item.wTeamName }).Select(item => new Option { KeyID = item.Key.wTeamRid, Title = item.Key.wTeamName }).ToList();
                this.FollowTeamLst = _lst?.Count > 0 ? new ReadOnlyCollection<Option>(_lst) : null;
            }
        }

        private ReadOnlyCollection<Option> __followTeamLst;
        public ReadOnlyCollection<Option> FollowTeamLst {
            get { return __followTeamLst; }
            set { this.SetValue(ref __followTeamLst, value); }
        }

        private ReadOnlyCollection<Option> __followUsrLst;
        public ReadOnlyCollection<Option> FollowUsrLst {
            get { return __followUsrLst; }
            set { this.SetValue(ref __followUsrLst, value); }
        }

        private ReadOnlyCollection<Option> __statusLst;
        public ReadOnlyCollection<Option> StatusLst {
            get { return __statusLst; }
            set { this.SetValue(ref __statusLst, value); }
        }
        #endregion

        #region CONSTRUCTOR
        public PersonDtlViewModel() {
            __repository = new VIPRepository();

            this.UcAgentVM.PropertyChanged += UcAgentVM_PropertyChanged;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.VIPPERSONDTL;
            ModuleTitle = ViewModelCode.VIPPERSONDTL;
            TitleName = Lang.typeVIPPERSONDTL_Core;

            base.Set_ViewModel();
        }

        public async override void Preload() {
            await this.LoadDropDownData();

            if (ParamIn.bActionType == ActionType.INSERT) {
                this.pActionType = 'I';

                this.PersonIdentityCd = this.PersonIdentityLst?.FirstOrDefault()?.Key;
                this.ContactWayCd = this.ContactWayLst?.FirstOrDefault()?.Key;
                this.StatusCd = this.StatusLst?.FirstOrDefault()?.Key;
            } else if (ParamIn.bActionType == ActionType.UPDATE) {
                this.pActionType = 'U';

                var _result = ParamIn.bData as GetVIPPersonLstResult;
                if (_result == null) {
                    base.PopupClose();
                } else {
                    await Task.Run(() => this.UcAgentVM.wAgentCodeIn = _result.wAgentCodeIn);

                    this.UpdateVIPPersonData(_result);
                }
            } else {
                base.PopupClose();
            }
        }

        public override bool Before_SaveCommand() {
            var _msg = string.Empty;
            if (!this.IsValid(out _msg)) {
                var propertyValue = typeof(Lang).GetProperty(_msg).GetValue(null, null);

                ShowMessage(DialogType.Error, string.Format(Lang.global_msgInfoFieldInputMissing, propertyValue == null ? _msg : propertyValue));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override async void Run_SaveCommand() {
            if (!this.IsBusy) {
                this.IsBusy = true;
                var _rp = await Task.Run(() => this.SaveResult(base.UpdateUserRid.GetValueOrDefault(0)));
                if (_rp?.msg == "OK") {
                    this.VIPPersonRid = _rp.wVIPPersonRid;

                    this.pActionType = 'U';

                    ShowMessage(DialogType.Information, Lang.txtVIPPerson_Save_Success);
                } else {
                    ShowMessage(DialogType.Error, string.Format("{0} {1}", "VIP Person", _rp.msg));
                }

                this.IsBusy = false;
            }
        }
        #endregion

        #region Load DropDown Data
        private async Task LoadDropDownData() {
            try {
                ReadOnlyCollection<Option> _genderLst = null;
                ReadOnlyCollection<Option> _agentIdentityLst = null;
                ReadOnlyCollection<Option> _calendarTypeLst = null;
                ReadOnlyCollection<Option> _personIdentityLst = null;
                ReadOnlyCollection<Option> _relationshipLst = null;
                ReadOnlyCollection<Option> _contactWayLst = null;
                ReadOnlyCollection<Option> _statusLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => _genderLst = Utils.LoadGender(),
                        () => _agentIdentityLst = Utils.LoadAgentIdentity(),
                        () => _personIdentityLst = this.LoadPersonIdentity(),
                        () => _calendarTypeLst = Utils.LoadCalendarType(),
                        () => _relationshipLst = this.LoadRelationship(),
                        () => _contactWayLst = this.LoadContactWay(),
                        () => _statusLst = this.LoadStatus());
                });

                this.GenderLst = _genderLst;
                this.AgentIdentityLst = _agentIdentityLst;
                this.PersonIdentityLst = _personIdentityLst;
                this.CalendarTypeLst = _calendarTypeLst;
                this.RelationshipLst = _relationshipLst;
                this.ContactWayLst = _contactWayLst;
                this.StatusLst = _statusLst;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ReadOnlyCollection<Option> LoadPersonIdentity() {
            return new ReadOnlyCollection<Option>(Utils.GetCRMLookup("VIP_PERSON_IDENTITY", false, false));
        }

        private ReadOnlyCollection<Option> LoadRelationship() {
            return new ReadOnlyCollection<Option>(Utils.GetCRMLookup("VIP_PERSON_RELATIONSHIP", false));
        }

        private ReadOnlyCollection<Option> LoadContactWay() {
            return new ReadOnlyCollection<Option>(Utils.GetCRMLookup("VIP_PERSON_CONTACTWAY", false));
        }

        private ReadOnlyCollection<Option> LoadStatus() {
            return new ReadOnlyCollection<Option>(Utils.GetCRMLookup("COMMON_STATUS", false));
        }

        private ReadOnlyCollection<Option> LoadAgentAuth(string pAgentCodeIn) {
            var _rt = new GetAgentAuthLstForVIPRt {
                pAgentCodeIn = pAgentCodeIn,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            var _rp = string.IsNullOrWhiteSpace(pAgentCodeIn) ? null : __repository.GetAgentAuthLst(_rt);

            var _lst = _rp?.wLst?.Where(item => item.wAuthIdentity != AUTH_IDENTITY.ASSISTANT &&
                                                item.wAuthIdentity != AUTH_IDENTITY.MARKETNG &&
                                                item.wAuthIdentity != AUTH_IDENTITY.DIRECTOR)
                                 .Select(item => new Option { Key = item.wAgentCodeIn, Title = item.wCName, wDescr = item.wAuthIdentity }).ToList();

            return _lst?.Count > 0 ? new ReadOnlyCollection<Option>(_lst) : null;
        }

        private ReadOnlyCollection<GetAgentFollowForVIPResult> LoadAgentFollow(string pAgentCodeIn) {
            var _rt = new GetAgentFollowForVIPRt {
                pAgentCodeIn = new[] { pAgentCodeIn },
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            var _rp = string.IsNullOrWhiteSpace(pAgentCodeIn) ? null : __repository.GetAgentFollow(_rt);

            var _lst = _rp?.wLst;

            return _lst?.Length > 0 ? new ReadOnlyCollection<GetAgentFollowForVIPResult>(_lst) : null;
        }
        #endregion

        #region Save Result
        private SetVIPPersonRp SaveResult(long pUpdBy) {
            try {
                // 如果沒有經手人，拋出異常
                if (pUpdBy <= 0)
                    throw new ArgumentException(Lang.global_msgMissActionCode);

                var _rt = new SetVIPPersonRt {
                    pVIPPersonLst = SetVIPPersonResult(pUpdBy),
                    bActionType = this.pActionType,
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };

                return __repository.SetVIPPerson(_rt);
            } catch (Exception e) {
                return new SetVIPPersonRp { msg = e.Message };
            }
        }

        private GetVIPPersonResult[] SetVIPPersonResult(long pUpdBy) {
            return new[] {
                new GetVIPPersonResult {
                    RowID = this.VIPPersonRid,
                    wAgentCodeIn = this.AgentCodeIn,
                    wAuthorizerAgentCodeIn = this.AuthorizerAgentCodeIn,
                    wAuthorizerIdentity = this.AuthorizerIdentityCd,
                    wBirthday = this.Birthday.Value.Date,
                    wLunarBirthday = this.LunarBirthday.Value.Date,
                    wSolarBirthday = this.SolarBirthday.Value.Date,
                    wBudgetRatio = this.BudgetRatio.Value,
                    wCalendarType = this.CalendarTypeCd,
                    wContactWayCd = this.ContactWayCd,
                    wFollowTeamRid = this.FollowTeamRid.Value,
                    wFollowUsrRid = this.FollowUsrRid.Value,
                    wGenderCd = this.GenderCd,
                    wIsPresentGift = this.IsPresentGift ? 'Y' : 'N',
                    wIsWeChatVerify = this.IsWeChatVerify ? 'Y' : 'N',
                    wPersonIdentity = this.PersonIdentityCd,
                    wPersonName = this.PersonName,
                    wRelationshipCd = this.RelationshipCd,
                    wTelNumber = this.TelNumber,
                    wWhatsappNumber = this.WhatsappNumber,
                    wWeChatName = this.WeChatName,
                    wWeChatNumber = this.WeChatNumber,
                    wStatus = this.StatusCd[0],
                    wCrtBy = pUpdBy,
                    wCrtDt = DateTime.Now,
                    wUpdBy = pUpdBy,
                    wUpdDt = DateTime.Now
                }
            };
        }
        #endregion

        #region Event method
        public void SetLunarBirthday() {
            if (SolarBirthday != null && SolarBirthday != DateTime.MinValue) {
                var calendar = new ChineseLunisolarCalendar();
                try {
                    this.LunarBirthday = new DateTime(
                        calendar.GetYear(SolarBirthday.Value),
                        calendar.GetMonth(SolarBirthday.Value),
                        calendar.GetDayOfMonth(SolarBirthday.Value));
                } catch {
                    ShowMessage(DialogType.Error, Lang.txtDateRange + "：" + calendar.MinSupportedDateTime.ToString("yyyy-MM-dd") + Lang.txtTo + calendar.MaxSupportedDateTime.ToString("yyyy-MM-dd"));

                    this.SolarBirthday = null;
                    this.LunarBirthday = null;
                }
            }
        }

        public void SetSolarBirthday() {
            if (LunarBirthday != null && LunarBirthday != DateTime.MinValue) {
                var calendar = new ChineseLunisolarCalendar();
                try {
                    this.SolarBirthday = calendar.ToDateTime(
                        LunarBirthday.Value.Year,
                        LunarBirthday.Value.Month,
                        LunarBirthday.Value.Day,
                        0, 0, 0, 0);
                } catch {
                    ShowMessage(DialogType.Error, Lang.txtDateRange + "：" + calendar.MinSupportedDateTime.ToString("yyyy-MM-dd") + Lang.txtTo + calendar.MaxSupportedDateTime.ToString("yyyy-MM-dd"));

                    this.SolarBirthday = null;
                    this.LunarBirthday = null;
                }
            }
        }
        #endregion

        private void UcAgentVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case nameof(UcAgentVM.AgentData):
                    this.AuthorizerLst = this.LoadAgentAuth(UcAgentVM.AgentData.wAgentCodeIn);
                    this.AgentFollowLst = this.LoadAgentFollow(UcAgentVM.AgentData.wAgentCodeIn);
                    break;
                default:
                    break;
            }
        }

        private void UpdateVIPPersonData(GetVIPPersonLstResult pResult) {
            this.VIPPersonRid = pResult.RowID;
            this.PersonName = pResult.wPersonName;
            this.PersonIdentityCd = pResult.wPersonIdentity;
            this.AuthorizerAgentCodeIn = pResult.wAuthorizerAgentCodeIn;
            this.AuthorizerIdentity = new Option { Key = pResult.wAuthorizerIdentity, Title = this.AgentIdentityLst.FirstOrDefault(item => item.Key == pResult.wAuthorizerIdentity)?.Title };
            this.RelationshipCd = pResult.wRelationshipCd;
            this.GenderCd = pResult.wGenderCd;
            this.CalendarTypeCd = pResult.wCalendarType;
            this.Birthday = pResult.wBirthday;
            this.SolarBirthday = pResult.wSolarBirthday;
            this.LunarBirthday = pResult.wLunarBirthday;

            // 如果組別不在當月，Insert一條記錄，此記錄為ReadOnly
            var _team = this.FollowTeamLst?.FirstOrDefault(item => item.KeyID == pResult.wFollowTeamRid);
            if (_team == null) {
                _team = new Option { KeyID = pResult.wFollowTeamRid, Title = pResult.wFollowTeamName, IsEnabled = false };

                var _lst = this.FollowTeamLst?.ToList() ?? new List<Option>();
                _lst.Insert(0, _team);
                this.FollowTeamLst = new ReadOnlyCollection<Option>(_lst);
            }
            this.FollowTeam = _team;

            // 如果跟進人不在當月，Insert一條記錄，此記錄為ReadOnly
            var _usr = this.FollowUsrLst?.FirstOrDefault(item => item.KeyID == pResult.wFollowUsrRid);
            if (_usr == null) {
                _usr = new Option { KeyID = pResult.wFollowUsrRid, Title = pResult.wFollowUsrName, IsEnabled = false };

                var _lst = this.FollowUsrLst?.ToList() ?? new List<Option>();
                _lst.Insert(0, _usr);
                this.FollowUsrLst = new ReadOnlyCollection<Option>(_lst);
            }
            this.FollowUsr = _usr;

            this.ContactWayCd = pResult.wContactWayCd;
            this.TelNumber = pResult.wTelNumber;
            this.WhatsappNumber = pResult.wWhatsappNumber;
            this.WeChatName = pResult.wWeChatName;
            this.WeChatNumber = pResult.wWeChatNumber;
            this.IsWeChatVerify = pResult.wIsWeChatVerify == 'Y';
            this.IsPresentGift = pResult.wIsPresentGift == 'Y';
            this.IsAuthorizer = pResult.wIsAuthorizer == 'Y';
            this.BudgetRatio = pResult.wBudgetRatio;
            this.StatusCd = pResult.wStatus.ToString();
        }
    }
}
