using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.CRM.Utils;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.VIP.Helper;
using RollsMary.VIP.Service;
using RollsMary.VIP.VIPService;
using System;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.VIP.ViewModel {
    public sealed class PersonDtlViewModel : MvvmObserver {
        private readonly IVIPRepository __repository;

        #region PROPERTY
        public long VIPPersonRid { get; private set; }
        public char pActionType { get; private set; }

        private UcAgentViewModel __ucAgentVM;
        public UcAgentViewModel UcAgentVM {
            get { return __ucAgentVM ?? (__ucAgentVM = new UcAgentViewModel() { VisAgentCodeText = Visibility.Collapsed, IsShowAgentRemark = false }); }
        }

        [Required(AllowEmptyStrings = false, ErrorMessage = nameof(Lang.txtVIPAgentCode))]
        public string AgentCodeIn => UcAgentVM.AgentData?.wAgentCodeIn;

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

        private string __genderCd;
        [Required(AllowEmptyStrings = false, ErrorMessage = nameof(Lang.txtVIPPersonGender))]
        public string GenderCd {
            get { return __genderCd; }
            set { this.SetValue(ref __genderCd, value); }
        }

        private string __authorizerAgentCodeIn;
        public string AuthorizerAgentCodeIn {
            get { return __authorizerAgentCodeIn; }
            set { this.SetValue(ref __authorizerAgentCodeIn, value); }
        }

        private Option __authorizer;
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
        public Option AuthorizerIdentity {
            get { return __authorizerIdentity; }
            private set { this.SetValue(ref __authorizerIdentity, value); }
        }

        private string AuthorizerIdentityCd => AuthorizerIdentity?.Key;

        private string __relationshipCd;
        public string RelationshipCd {
            get { return __relationshipCd; }
            set { this.SetValue(ref __relationshipCd, value); }
        }

        private string __otherRelationship;
        public string OtherRelationship {
            get { return __otherRelationship; }
            set { this.SetValue(ref __otherRelationship, value); }
        }

        // 出生日期
        private DateTime? __birthdate;
        [Required(ErrorMessage = nameof(Lang.txtVIPBirthday))]
        public DateTime? BirthDate {
            get { return __birthdate == DateTime.MinValue ? null : __birthdate; }
            set {
                this.SetValue(ref __birthdate, value);
                if (value != null && this.Birthday == null) {
                    this.Birthday = value;
                }
            }
        }

        private string __calendarTypeCd;
        [Required(AllowEmptyStrings = false, ErrorMessage = nameof(Lang.txtCalendarType))]
        public string CalendarTypeCd {
            get { return __calendarTypeCd; }
            set { this.SetValue(ref __calendarTypeCd, value); }
        }

        // 慶生日期
        private DateTime? __birthday;
        [Required(ErrorMessage = nameof(Lang.txtBirthday))]
        public DateTime? Birthday {
            get { return __birthday == DateTime.MinValue ? null : __birthday; }
            set { this.SetValue(ref __birthday, value); }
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
        [Range(0, 100, ErrorMessage = nameof(Lang.txtBudgetRatio))]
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

        private ReadOnlyCollection<Option> __statusLst;
        public ReadOnlyCollection<Option> StatusLst {
            get { return __statusLst; }
            set { this.SetValue(ref __statusLst, value); }
        }

        private ReadOnlyCollection<Option> __authorizerLst;
        public ReadOnlyCollection<Option> AuthorizerLst {
            get { return __authorizerLst; }
            set { this.SetValue(ref __authorizerLst, value); }
        }

        private ObservableCollection<GetVIPPersonShipLstResult> __relatePersonLst;
        public ObservableCollection<GetVIPPersonShipLstResult> RelatePersonLst {
            get { return __relatePersonLst ?? (__relatePersonLst = new ObservableCollection<GetVIPPersonShipLstResult>()); }
        }
        #endregion

        #region ICOMMAND
        private ICommand __removeRelatePersonCommand;
        public ICommand RemoveRelatePersonCommand {
            get { return __removeRelatePersonCommand ?? (__removeRelatePersonCommand = new RelayCommand<GetVIPPersonShipLstResult>(RemoveRelatePerson)); }
        }

        private ICommand __addRelatePersonCommand;
        public ICommand AddRelatePersonCommand {
            get { return __addRelatePersonCommand ?? (__addRelatePersonCommand = new RelayCommand(AddRelatePerson)); }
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
            this.IsBusy = true;

            await this.LoadDropDownData();

            if (ParamIn.bActionType == ActionType.INSERT) {
                this.pActionType = 'I';

                this.PersonIdentityCd = this.PersonIdentityLst?.FirstOrDefault()?.Key;
                this.ContactWayCd = this.ContactWayLst?.FirstOrDefault()?.Key;
                this.StatusCd = this.StatusLst?.FirstOrDefault()?.Key;
                this.CalendarTypeCd = this.CalendarTypeLst?.FirstOrDefault()?.Key;
            } else if (ParamIn.bActionType == ActionType.UPDATE) {
                this.pActionType = 'U';

                var _result = ParamIn.bData as GetVIPPersonLstResult;
                if (_result == null) {
                    base.PopupClose();
                } else {
                    await this.LoadRelatePersonShip(_result.RowID);

                    this.UpdateVIPPersonData(_result);
                }
            } else {
                base.PopupClose();
            }

            this.IsBusy = false;
        }

        public override bool Before_SaveCommand() {
            var _msg = string.Empty;
            if (!this.IsValid(out _msg)) {
                var propertyValue = typeof(Lang).GetProperty(_msg).GetValue(null, null);

                ShowMessage(DialogType.Error, string.Format(Lang.global_msgInfoFieldInputMissing, propertyValue == null ? _msg : propertyValue));
                return false;
            } else if (this.RelatePersonLst.Any(item => string.IsNullOrWhiteSpace(item.wAgentCodeIn) || (item.wIsSelf != "Y" && item.wVIPPersonRefRid <= 0))) {
                ShowMessage(DialogType.Error, Lang.msgEmptyRelateAgentOrVIPPerson);
                return false;
            } else if (this.RelatePersonLst.GroupBy(item => item.wVIPPersonRefRid).Any(item => item.Count() > 1)) {
                ShowMessage(DialogType.Error, Lang.msgDuplicateRelateAgent);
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

                    await this.LoadRelatePersonShip(_rp.wVIPPersonRid);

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
                        () => _personIdentityLst = Utils.LoadPersonIdentity(false),
                        () => _calendarTypeLst = Utils.LoadCalendarType(),
                        () => _relationshipLst = Utils.LoadRelationship(false),
                        () => _contactWayLst = Utils.LoadContactWay(false),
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

        private ReadOnlyCollection<Option> LoadStatus() {
            return new ReadOnlyCollection<Option>(Utils.GetCRMLookup("COMMON_STATUS", false));
        }
        #endregion

        #region LoadData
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

        private async Task LoadRelatePersonShip(long pVIPPersonRid) {
            var _rt = new GetVIPPersonShipLstRt {
                pVIPPersonRid = pVIPPersonRid,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = await Task.Run(() => pVIPPersonRid > 0 ? __repository.GetVIPPersonShipLst(_rt) : null);

            this.RelatePersonLst.Clear();
            this.RelatePersonLst.AddRange(_rp?.wLst);
        }
        #endregion

        #region Save Result
        private ActionVIPPersonRp SaveResult(long pUpdBy) {
            try {
                // 如果沒有經手人，拋出異常
                if (pUpdBy <= 0)
                    throw new ArgumentException(Lang.global_msgMissActionCode);

                var _rt = new ActionVIPPersonRt {
                    pVIPPersonLst = SetVIPPersonResult(pUpdBy),
                    pVIPPersonShipLst = SetVIPPersonShipResult(pUpdBy),
                    bActionType = this.pActionType,
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };

                return __repository.ActionVIPPerson(_rt);
            } catch (Exception e) {
                return new ActionVIPPersonRp { msg = e.Message };
            }
        }

        private GetVIPPersonResult[] SetVIPPersonResult(long pUpdBy) {
            bool _isLunar = this.CalendarTypeCd == "Lunar";
            DateTime _birthday = this.Birthday.Value;
            int _year = 0;
            int _month = 0;
            int _day = 0;
            bool _isLeapMonth = false;
            // 農曆
            if (_isLunar) {
                ChineseCalendar.GetLunarDay(_birthday, out _year, out _month, out _day, out _isLeapMonth);
            }
            // 新曆 
            else {
                _year = _birthday.Year;
                _month = _birthday.Month;
                _day = _birthday.Day;
                _isLeapMonth = false; // 新历冇闰月
            }

            return new[] {
                new GetVIPPersonResult {
                    RowID = this.VIPPersonRid,
                    wAgentCodeIn = this.AgentCodeIn,
                    wPersonName = this.PersonName,
                    wPersonIdentity = this.PersonIdentityCd,
                    wGender = this.GenderCd,
                    wAuthorizerAgentCodeIn = this.AuthorizerAgentCodeIn,
                    wAuthorizerIdentity = this.AuthorizerIdentityCd,
                    wRelationship = this.RelationshipCd,
                    wOtherRelationship = this.OtherRelationship,
                    wBirthDate = this.BirthDate.Value.Date,
                    wCalendarType = this.CalendarTypeCd,
                    wYear = _year,
                    wMonth = _month,
                    wDay = _day,
                    wIsLeapMonth = _isLeapMonth ? 'Y' : 'N',
                    wContactWay = this.ContactWayCd,
                    wTelNumber = this.TelNumber,
                    wWhatsappNumber = this.WhatsappNumber,
                    wWeChatName = this.WeChatName,
                    wWeChatNumber = this.WeChatNumber,
                    wBudgetRatio = this.BudgetRatio.Value,
                    wIsPresentGift = this.IsPresentGift ? 'Y' : 'N',
                    wIsWeChatVerify = this.IsWeChatVerify ? 'Y' : 'N',
                    wIsAuthorizer = 'N',
                    wStatus = this.StatusCd[0],
                    wCrtBy = pUpdBy,
                    wCrtDt = DateTime.Now,
                    wUpdBy = pUpdBy,
                    wUpdDt = DateTime.Now
                }
            };
        }

        private GetVIPPersonShipResult[] SetVIPPersonShipResult(long pUpdBy) {
            return this.RelatePersonLst.Select(item => new GetVIPPersonShipResult {
                wVIPPersonRid = this.VIPPersonRid,
                wVIPPersonRefRid = item.wVIPPersonRefRid,
                wIsBirthday = item.wIsBirthday,
                wUpdBy = pUpdBy,
                wUpdDt = DateTime.Now
            }).ToArray();
        }
        #endregion

        private void UcAgentVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case nameof(UcAgentVM.AgentData):
                    this.AuthorizerLst = this.LoadAgentAuth(this.AgentCodeIn);
                    this.SetSelfToRelateAgent();
                    break;
                default:
                    break;
            }
        }

        private void SetSelfToRelateAgent() {
            if (!string.IsNullOrWhiteSpace(this.AgentCodeIn)) {
                string _agentCodeIn = UcAgentVM.AgentData.wAgentCodeIn;
                string _agentCode_Display = UcAgentVM.AgentData.wAgentCode_Display;
                string _agentName = string.Compare(LoginInfo.wUsrSysLang, "zh-TW", true) == 0 ? UcAgentVM.AgentData.wCName : UcAgentVM.AgentData.wEName;

                var _self = this.RelatePersonLst.FirstOrDefault(item => item.wIsSelf == "Y" && item.wVIPPersonRid == item.wVIPPersonRefRid);
                if (_self == null) {
                    _self = new GetVIPPersonShipLstResult {
                        wVIPPersonRid = this.VIPPersonRid,
                        wVIPPersonRefRid = this.VIPPersonRid,
                        wPersonName = this.PersonName,
                        wIsSelf = "Y",
                        wIsBirthday = 'Y'
                    };

                    this.RelatePersonLst.Add(_self);
                }

                _self.wAgentCodeIn = _agentCodeIn;
                _self.wAgentCode_Display = _agentCode_Display;
                _self.wAgentName = _agentName;
            }
        }

        public void UpdateSelfToRelateAgent() {
            var _self = this.RelatePersonLst.FirstOrDefault(item => item.wIsSelf == "Y" && item.wVIPPersonRid == item.wVIPPersonRefRid);
            if (_self != null) {
                _self.wPersonName = this.PersonName;
            }
        }

        private void UpdateVIPPersonData(GetVIPPersonLstResult result) {
            this.UcAgentVM.wAgentCodeIn = result.wAgentCodeIn;
            this.VIPPersonRid = result.RowID;
            this.PersonName = result.wPersonName;
            this.PersonIdentityCd = result.wPersonIdentity;
            this.GenderCd = result.wGender;
            this.AuthorizerAgentCodeIn = result.wAuthorizerAgentCodeIn;
            this.AuthorizerIdentity = new Option { Key = result.wAuthorizerIdentity, Title = this.AgentIdentityLst.FirstOrDefault(item => item.Key == result.wAuthorizerIdentity)?.Title };
            this.RelationshipCd = result.wRelationship;
            this.OtherRelationship = result.wOtherRelationship;
            this.BirthDate = result.wBirthDate;
            this.CalendarTypeCd = result.wCalendarType;
            this.Birthday = result.wCalendarType != "Lunar" ? new DateTime(result.wYear, result.wMonth, result.wDay) : ChineseCalendar.GetSolarDate(result.wYear, result.wMonth, result.wDay, result.wIsLeapMonth == 'Y');
            this.ContactWayCd = result.wContactWay;
            this.TelNumber = result.wTelNumber;
            this.WhatsappNumber = result.wWhatsappNumber;
            this.WeChatName = result.wWeChatName;
            this.WeChatNumber = result.wWeChatNumber;
            this.IsWeChatVerify = result.wIsWeChatVerify == 'Y';
            this.IsPresentGift = result.wIsPresentGift == 'Y';
            this.IsAuthorizer = result.wIsAuthorizer == 'Y';
            this.BudgetRatio = result.wBudgetRatio;
            this.StatusCd = result.wStatus.ToString();
        }

        private void RemoveRelatePerson(GetVIPPersonShipLstResult result) {
            if (result != null) {
                if (MessageBox.Show(Lang.msgDeleteRelateAgent, Lang.txtRelateAgent, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                    this.RelatePersonLst.Remove(result);
                }
            }
        }

        private void AddRelatePerson() {
            var _person = new GetVIPPersonShipLstResult {
                wVIPPersonRid = this.VIPPersonRid,
                wIsBirthday = 'N',
                wIsSelf = "N",
                wIsEdit = true
            };

            this.RelatePersonLst.Add(_person);
        }

        public async void LoadAgentVIPPerson(GetVIPPersonShipLstResult result) {
            if (result.wHasChanged && result.wIsEdit) {
                var _rt = new GetVIPPersonLstByAgentCodeRt {
                    pAgentCode = result.wAgentCode_Display,
                    pLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                var _hasError = false;

                try {
                    var _rp = await Task.Run(() => __repository.GetVIPPersonLstByAgentCode(_rt));
                    if (_rp?.wLst?.Length > 0) {
                        var _group = _rp.wLst.GroupBy(item => new { item.wAgentCodeIn, item.wAgentCode_Display, item.wAgentName }).First();

                        result.wAgentCodeIn = _group.Key.wAgentCodeIn;
                        result.wAgentCode_Display = _group.Key.wAgentCode_Display;
                        result.wAgentName = _group.Key.wAgentName;
                        result.wVIPPersonRefRid = 0;
                        result.PersonLst.Clear();
                        result.PersonLst.AddRange(_group.Select(item => new Option { KeyID = item.wVIPPersonRid, Title = item.wPersonName }));
                    } else {
                        _hasError = true;
                    }
                } catch {
                    _hasError = true;
                } finally {
                    if (_hasError) {
                        result.wAgentCodeIn = string.Empty;
                        result.wAgentCode_Display = string.Empty;
                        result.wAgentName = string.Empty;
                        result.wVIPPersonRefRid = 0;
                        result.PersonLst.Clear();
                    }
                }

            }

            result.wHasChanged = false;
        }
    }
}
