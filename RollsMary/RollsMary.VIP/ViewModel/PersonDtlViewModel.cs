using GalaSoft.MvvmLight.Command;
using Newtonsoft.Json;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.CRM.Utils;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.VIP.Helper;
using RollsMary.VIP.Provider;
using RollsMary.VIP.Service;
using RollsMary.VIP.VIPService;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.VIP.ViewModel {
    [CustomValidation(typeof(PersonValidator), nameof(PersonValidator.ValidateOtherRelationship), ErrorMessage = nameof(Lang.txtVIPPersonOtherRelationship))]
    [CustomValidation(typeof(PersonValidator), nameof(PersonValidator.ValidateRelateAgentVIPPerson), ErrorMessage = nameof(Lang.msgRelateAgentWithNullVIPPerson))]
    [CustomValidation(typeof(PersonValidator), nameof(PersonValidator.ValidateDuplicateRelateAgent), ErrorMessage = nameof(Lang.msgDuplicateRelateAgent))]
    public sealed class PersonDtlViewModel : MvvmObserver {
        private long __vipPersonRid;
        private char __actionType;
        private string __oldVIPPerson;
        private string __oldRelateAgent;

        private readonly IVIPRepository __repository;

        #region PROPERTY
        private UcAgentViewModel __ucAgentVM;
        public UcAgentViewModel UcAgentVM {
            get { return __ucAgentVM ?? (__ucAgentVM = new UcAgentViewModel() { VisAgentCodeText = Visibility.Collapsed, IsShowAgentRemark = false }); }
        }

        // 戶口
        [Required(AllowEmptyStrings = false, ErrorMessage = nameof(Lang.txtVIPAgentCode))]
        public string AgentCodeIn => UcAgentVM.AgentData?.wAgentCodeIn;

        // 客戶姓名
        private string __personName;
        [Required(AllowEmptyStrings = false, ErrorMessage = nameof(Lang.txtVIPPersonName))]
        public string PersonName {
            get { return __personName; }
            set { this.SetValue(ref __personName, value); }
        }

        // 客戶身份
        private string __personIdentity;
        [Required(AllowEmptyStrings = false, ErrorMessage = nameof(Lang.txtVIPPersonIdentity))]
        public string PersonIdentity {
            get { return __personIdentity; }
            set { this.SetValue(ref __personIdentity, value); }
        }

        // 客戶性別
        private string __gender;
        [Required(AllowEmptyStrings = false, ErrorMessage = nameof(Lang.txtVIPPersonGender))]
        public string Gender {
            get { return __gender; }
            set { this.SetValue(ref __gender, value); }
        }

        // 授權人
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
                this.AuthorizerIdentity = value == null ? null : this.AuthIdentityLst.FirstOrDefault(item => item.Key == value.wDescr);
            }
        }

        private Option __authorizerIdentity;
        public Option AuthorizerIdentity {
            get { return __authorizerIdentity; }
            private set { this.SetValue(ref __authorizerIdentity, value); }
        }

        // 授權人身份
        public string AuthIdentity => AuthorizerIdentity?.Key;

        // 關係
        private string __relationship;
        public string Relationship {
            get { return __relationship; }
            set { this.SetValue(ref __relationship, value); }
        }

        // 其他關係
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

        // 新曆/舊曆
        private string __calendarType;
        [Required(AllowEmptyStrings = false, ErrorMessage = nameof(Lang.txtCalendarType))]
        public string CalendarType {
            get { return __calendarType; }
            set { this.SetValue(ref __calendarType, value); }
        }

        // 慶生日期
        private DateTime? __birthday;
        [Required(ErrorMessage = nameof(Lang.txtBirthday))]
        public DateTime? Birthday {
            get { return __birthday == DateTime.MinValue ? null : __birthday; }
            set { this.SetValue(ref __birthday, value); }
        }

        // 聯繫方式
        private string __contactWay;
        public string ContactWay {
            get { return __contactWay; }
            set { this.SetValue(ref __contactWay, value); }
        }

        // 電話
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

        // 微信昵稱
        private string __weChatName;
        public string WeChatName {
            get { return __weChatName; }
            set { this.SetValue(ref __weChatName, value); }
        }

        // 微信號
        private string __weChatNumber;
        public string WeChatNumber {
            get { return __weChatNumber; }
            set { this.SetValue(ref __weChatNumber, value); }
        }

        // 微信核實
        private bool __isWeChatVerify;
        public bool IsWeChatVerify {
            get { return __isWeChatVerify; }
            set { this.SetValue(ref __isWeChatVerify, value); }
        }

        // 是否送禮
        private bool __isPresentGift;
        public bool IsPresentGift {
            get { return __isPresentGift; }
            set {
                this.SetValue(ref __isPresentGift, value);
                if (!value)
                    this.BudgetRatio = 0;
            }
        }

        // 預算比例
        private decimal? __budgetRatio;
        public decimal? BudgetRatio {
            get { return __budgetRatio; }
            set {
                __budgetRatio = value;
                this.NotifyPropertyChanged(nameof(BudgetRatio));
            }
        }

        // 狀態
        private string __vipPersonStatus;
        [Required(AllowEmptyStrings = false, ErrorMessage = nameof(Lang.global_txtStatus))]
        public string VIPPersonStatus {
            get { return __vipPersonStatus; }
            set { this.SetValue(ref __vipPersonStatus, value); }
        }

        // 狀態備註
        private string __statusRemark;
        public string StatusRemark {
            get { return __statusRemark; }
            set { this.SetValue(ref __statusRemark, value); }
        }

        // 客戶是否是授權人
        private bool __isAuthorizer;
        public bool IsAuthorizer {
            get { return __isAuthorizer; }
            set { this.SetValue(ref __isAuthorizer, value); }
        }

        // 授權人身份
        private ReadOnlyCollection<Option> __authIdentityLst;
        public ReadOnlyCollection<Option> AuthIdentityLst {
            get { return __authIdentityLst; }
            set { this.SetValue(ref __authIdentityLst, value); }
        }

        // 客戶身份 
        private ReadOnlyCollection<Option> __personIdentityLst;
        public ReadOnlyCollection<Option> PersonIdentityLst {
            get { return __personIdentityLst; }
            set { this.SetValue(ref __personIdentityLst, value); }
        }

        // 關係
        private ReadOnlyCollection<Option> __relationshipLst;
        public ReadOnlyCollection<Option> RelationshipLst {
            get { return __relationshipLst; }
            set { this.SetValue(ref __relationshipLst, value); }
        }

        // 性別
        private ReadOnlyCollection<Option> __genderLst;
        public ReadOnlyCollection<Option> GenderLst {
            get { return __genderLst; }
            set { this.SetValue(ref __genderLst, value); }
        }

        // 日曆類別
        private ReadOnlyCollection<Option> __calendarTypeLst;
        public ReadOnlyCollection<Option> CalendarTypeLst {
            get { return __calendarTypeLst; }
            set { this.SetValue(ref __calendarTypeLst, value); }
        }

        // 聯繫方式
        private ReadOnlyCollection<Option> __contactWayLst;
        public ReadOnlyCollection<Option> ContactWayLst {
            get { return __contactWayLst; }
            set { this.SetValue(ref __contactWayLst, value); }
        }

        // 狀態
        private ReadOnlyCollection<Option> __statusLst;
        public ReadOnlyCollection<Option> StatusLst {
            get { return __statusLst; }
            set { this.SetValue(ref __statusLst, value); }
        }

        // 授權人
        private ReadOnlyCollection<Option> __authorizerLst;
        public ReadOnlyCollection<Option> AuthorizerLst {
            get { return __authorizerLst; }
            set { this.SetValue(ref __authorizerLst, value); }
        }

        // 相關戶口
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
            this.__actionType = ParamIn.bActionType.ToString()[0];

            await this.LoadDropDownData();

            if (ParamIn.bActionType == ActionType.INSERT) {
                this.PersonIdentity = this.PersonIdentityLst?.FirstOrDefault(op => op.IsEnabled)?.Key;
                this.ContactWay = this.ContactWayLst?.FirstOrDefault(op => op.IsEnabled)?.Key;
                this.VIPPersonStatus = this.StatusLst?.FirstOrDefault(op => op.IsEnabled)?.Key;
                this.CalendarType = this.CalendarTypeLst?.FirstOrDefault(op => op.IsEnabled)?.Key;

                // 默認戶口
                if (!string.IsNullOrWhiteSpace(ParamIn.bAgentCodeIn)) {
                    this.UcAgentVM.IncludeTerminate = "Y";
                    this.UcAgentVM.wAgentCodeIn = ParamIn.bAgentCodeIn;
                    this.UcAgentVM.IncludeTerminate = string.Empty;
                }

                // 把關係中的不適用T掉
                var _lst = this.RelationshipLst.Where(item => item.Key != "000").ToList();
                this.RelationshipLst = new ReadOnlyCollection<Option>(_lst);

            } else if (ParamIn.bActionType == ActionType.UPDATE) {
                var _result = ParamIn.bData as GetVIPPersonLstResult;
                if (_result == null) {
                    base.PopupClose();
                } else {
                    if (await this.LoadRelatePersonShip(_result.RowID)) {
                        this.UpdateVIPPersonData(_result);
                        this.UpdateToRelateAgent();
                    } else
                        base.PopupClose();
                }
            } else {
                base.PopupClose();
            }

            this.SetOldPersonResult();

            this.IsBusy = false;
        }

        public override bool Before_SaveCommand() {
            var _msg = string.Empty;
            if (!this.IsValid(out _msg)) {
                var _propValue = typeof(Lang).GetProperty(_msg)?.GetValue(null, null);
                var _format = _msg.StartsWith("msg") ? "{0}" : Lang.global_msgInfoFieldInputMissing;

                ShowMessage(DialogType.Error, string.Format(_format, _propValue == null ? _msg : _propValue));
                return false;
            }

            // 非授權人(授權人只能Edit，不能換戶口、身份), Check戶口跟進人，一定要有MD/VIP跟進人才能Save
            if (!this.IsAuthorizer) {
                var _deptLst = LoginInfo.RoleFunctionList.Where(item => item.wFunctionCd == "VIPPERSONLST" && item.wStatus == 'A' && (item.wActionType == "MDFOLLOW" || item.wActionType == "VIPFOLLOW")).Select(item => item.wActionType.Replace("FOLLOW", "")).ToArray();
                var _rp = __repository.GetAgentFollow(new GetAgentFollowForVIPRt { pAgentCodeIn = new[] { this.AgentCodeIn }, pLangCd = "zh-TW" });
                if (_rp?.msg != "OK") {
                    if (_rp != null)
                        ShowMessage(DialogType.Error, _rp.msg);

                    return false;
                } else {
                    // 是否MD/VIP跟進
                    var _vipFollow = _rp.wLst?.FirstOrDefault(item => item.wDeptCd == "VIP")?.wDeptCd;
                    var _mdFollow = _rp.wLst?.FirstOrDefault(item => item.wDeptCd == "MD")?.wDeptCd;
                    // MD/VIP跟進權限
                    var _vipAuth = _deptLst.FirstOrDefault(item => item == "VIP") != null;
                    var _mdAuth = _deptLst.FirstOrDefault(item => item == "MD") != null;

                    // MD客戶身份（MD星級客戶必須要有MD跟進）
                    if (this.PersonIdentity.StartsWith("MD") && string.IsNullOrWhiteSpace(_mdFollow)) {
                        var _personIdentityName = this.PersonIdentityLst.First(item => item.Key == this.PersonIdentity).Title;
                        ShowMessage(DialogType.Warning, string.Format(Lang.msgNoneMDOrVIPFollowForPerson, _personIdentityName, "MD"));
                        return false;
                    }

                    // VIP客戶身份（VIP客戶必須要有VIP跟進）
                    if (!this.PersonIdentity.StartsWith("MD") && string.IsNullOrWhiteSpace(_vipFollow)) {
                        var _personIdentityName = this.PersonIdentityLst.First(item => item.Key == this.PersonIdentity).Title;
                        ShowMessage(DialogType.Warning, string.Format(Lang.msgNoneMDOrVIPFollowForPerson, _personIdentityName, "VIP"));
                        return false;
                    }

                    // 戶口沒有設定MD/VIP跟進人
                    if (string.IsNullOrWhiteSpace(_vipFollow) && string.IsNullOrWhiteSpace(_mdFollow)) {
                        ShowMessage(DialogType.Warning, Lang.msgNoneMDOrVIPFollow);
                        return false;
                    }

                    // 跟進權限
                    // 只有VIP跟進
                    if (!string.IsNullOrWhiteSpace(_vipFollow) && string.IsNullOrWhiteSpace(_mdFollow)) {
                        // 沒有VIP、MD權限
                        if (!_vipAuth && !_mdAuth) {
                            return MessageBox.Show(string.Format(Lang.msgMDORVIPFollowConfirm, _vipFollow), string.Empty, MessageBoxButton.YesNo) == MessageBoxResult.Yes;
                        }
                        // VIP權限
                        else if (_vipAuth && !_mdAuth) {

                        }
                        // MD權限
                        else if (!_vipAuth && _mdAuth) {
                            return MessageBox.Show(string.Format(Lang.msgMDORVIPFollowConfirm, _vipFollow), string.Empty, MessageBoxButton.YesNo) == MessageBoxResult.Yes;
                        }
                        // MD、VIP權限
                        else {

                        }
                    }
                    // 只有MD跟進
                    else if (string.IsNullOrWhiteSpace(_vipFollow) && !string.IsNullOrWhiteSpace(_mdFollow)) {
                        // 沒有VIP、MD權限
                        if (!_vipAuth && !_mdAuth) {
                            return MessageBox.Show(string.Format(Lang.msgMDORVIPFollowConfirm, _mdFollow), string.Empty, MessageBoxButton.YesNo) == MessageBoxResult.Yes;
                        }
                        // VIP權限
                        else if (_vipAuth && !_mdAuth) {
                            return MessageBox.Show(string.Format(Lang.msgMDORVIPFollowConfirm, _mdFollow), string.Empty, MessageBoxButton.YesNo) == MessageBoxResult.Yes;
                        }
                        // MD權限
                        else if (!_vipAuth && _mdAuth) {

                        }
                        // MD、VIP權限
                        else {

                        }
                    }
                    // MD、VIP同時跟進
                    else {
                        // 沒有VIP、MD權限
                        if (!_vipAuth && !_mdAuth) {
                            return MessageBox.Show(string.Format(Lang.msgMDORVIPFollowConfirm, _vipFollow), string.Empty, MessageBoxButton.YesNo) == MessageBoxResult.Yes;
                        }
                        // VIP權限
                        else if (_vipAuth && !_mdAuth) {

                        }
                        // MD權限
                        else if (!_vipAuth && _mdAuth) {

                        }
                        // MD、VIP權限
                        else {

                        }
                    }
                }
            }

            return base.Before_SaveCommand();
        }

        public override async void Run_SaveCommand() {
            if (!this.IsBusy) {
                this.IsBusy = true;

                var _rp = await Task.Run(() => this.SaveResult(base.UpdateUserRid.GetValueOrDefault(0)));
                if (_rp?.msg == "OK") {
                    this.__actionType = 'U';
                    this.__vipPersonRid = _rp.wVIPPersonRid;

                    await this.LoadRelatePersonShip(_rp.wVIPPersonRid);

                    ShowMessage(DialogType.Information, Lang.txtVIPPerson_Save_Success);

                    this.SetOldPersonResult();
                } else {
                    ShowMessage(DialogType.Error, _rp.msg);
                }

                this.IsBusy = false;
            }
        }

        public override bool Before_CloseCommand() {
            if (__actionType == 'I') {
                return MessageBox.Show(Lang.global_MsgAskConfirmSave, Lang.global_txtAskConfirm, MessageBoxButton.YesNo) != MessageBoxResult.Yes;
            } else {
                string _newVIPPerson = JsonConvert.SerializeObject(this.SetVIPPersonResult(0));
                string _newRelateAgent = JsonConvert.SerializeObject(this.SetVIPPersonShipResult(0));

                if (__oldVIPPerson != _newVIPPerson || __oldRelateAgent != _newRelateAgent) {
                    return MessageBox.Show(Lang.global_MsgAskConfirmSave, Lang.global_txtAskConfirm, MessageBoxButton.YesNo) != MessageBoxResult.Yes;
                }

                return true;
            }
        }
        #endregion

        #region Load DropDown Data
        private async Task LoadDropDownData() {
            ReadOnlyCollection<Option> _genderLst = null;
            ReadOnlyCollection<Option> _authIdentityLst = null;
            ReadOnlyCollection<Option> _personIdentityLst = null;
            ReadOnlyCollection<Option> _calendarTypeLst = null;
            ReadOnlyCollection<Option> _relationshipLst = null;
            ReadOnlyCollection<Option> _contactWayLst = null;
            ReadOnlyCollection<Option> _statusLst = null;

            await Task.Run(() => {
                Parallel.Invoke(
                    () => _genderLst = OptionLst.LoadGender(),
                    () => _authIdentityLst = OptionLst.LoadAuthIdentity(),
                    () => _personIdentityLst = OptionLst.LoadPersonIdentity(false),
                    () => _calendarTypeLst = OptionLst.LoadCalendarType(),
                    () => _relationshipLst = OptionLst.LoadRelationship(true, true),
                    () => _contactWayLst = OptionLst.LoadContactWay(true),
                    () => _statusLst = OptionLst.LoadCommonStatus(false));
            });

            this.GenderLst = _genderLst;
            this.AuthIdentityLst = _authIdentityLst;
            this.PersonIdentityLst = _personIdentityLst;
            this.CalendarTypeLst = _calendarTypeLst;
            this.RelationshipLst = _relationshipLst;
            this.ContactWayLst = _contactWayLst;
            this.StatusLst = _statusLst;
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

            if (_lst?.Count > 0)
                _lst.Insert(0, new Option { Key = string.Empty, Title = string.Empty, wDescr = string.Empty });

            return _lst?.Count > 0 ? new ReadOnlyCollection<Option>(_lst) : null;
        }

        private async Task<bool> LoadRelatePersonShip(long pVIPPersonRid) {
            var _rt = new GetVIPPersonShipLstRt {
                pVIPPersonRid = pVIPPersonRid,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = await Task.Run(() => {
                try {
                    return pVIPPersonRid > 0 ? __repository.GetVIPPersonShipLst(_rt) : null;
                } catch (Exception e) {
                    return new GetVIPPersonShipLstRp { msg = e.Message };
                }
            });

            if (_rp?.msg == "OK") {
                this.RelatePersonLst.Clear();
                this.RelatePersonLst.AddRange(_rp?.wLst);

                return true;
            } else {
                ShowMessage(DialogType.Error, _rp.msg);

                return false;
            }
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
                    bActionType = this.__actionType,
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };

                return __repository.ActionVIPPerson(_rt);
            } catch (Exception e) {
                return new ActionVIPPersonRp { msg = e.Message };
            }
        }

        private GetVIPPersonResult[] SetVIPPersonResult(long pUpdBy) {
            bool _isLunar = this.CalendarType == "Lunar";
            var _birthday = this.Birthday.GetValueOrDefault(DateTime.Today);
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
                    RowID = this.__vipPersonRid,
                    wAgentCodeIn = this.AgentCodeIn,
                    wPersonName = this.PersonName,
                    wPersonIdentity = this.PersonIdentity,
                    wGender = this.Gender,
                    wAuthorizerAgentCodeIn = this.AuthorizerAgentCodeIn,
                    wAuthorizerIdentity = this.AuthIdentity,
                    wRelationship = this.Relationship,
                    wOtherRelationship = this.OtherRelationship,
                    wBirthDate = this.BirthDate.GetValueOrDefault(DateTime.Today).Date,
                    wCalendarType = this.CalendarType,
                    wYear = _year,
                    wMonth = _month,
                    wDay = _day,
                    wIsLeapMonth = _isLeapMonth ? 'Y' : 'N',
                    wContactWay = this.ContactWay,
                    wTelNumber = this.TelNumber,
                    wWhatsappNumber = this.WhatsappNumber,
                    wWeChatName = this.WeChatName,
                    wWeChatNumber = this.WeChatNumber,
                    wBudgetRatio = this.BudgetRatio,
                    wIsPresentGift = this.IsPresentGift ? 'Y' : 'N',
                    wIsWeChatVerify = this.IsWeChatVerify ? 'Y' : 'N',
                    wIsAuthorizer = 'N',
                    wVIPPersonStatus = this.VIPPersonStatus[0],
                    wStatusRemark = this.StatusRemark,
                    wCrtBy = pUpdBy,
                    wUpdBy = pUpdBy
                }
            };
        }

        private GetVIPPersonShipResult[] SetVIPPersonShipResult(long pUpdBy) {
            return this.RelatePersonLst.Where(item => !string.IsNullOrWhiteSpace(item.wAgentCodeIn)).Select(item => new GetVIPPersonShipResult {
                wVIPPersonRid = this.__vipPersonRid,
                wVIPPersonRefRid = item.wVIPPersonRefRid,
                wIsBirthday = item.wIsBirthday,
                wUpdBy = pUpdBy
            }).ToArray();
        }
        #endregion

        private void UcAgentVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case nameof(UcAgentVM.AgentData):
                    this.AuthorizerLst = this.LoadAgentAuth(this.AgentCodeIn);
                    this.SetToRelateAgent();
                    break;
                default:
                    break;
            }
        }

        private void SetToRelateAgent() {
            if (!string.IsNullOrWhiteSpace(this.AgentCodeIn)) {
                string _agentCodeIn = UcAgentVM.AgentData.wAgentCodeIn;
                string _agentCode_Display = UcAgentVM.AgentData.wAgentCode_Display;
                string _agentName = string.Compare(LoginInfo.wUsrSysLang, "zh-TW", true) == 0 ? UcAgentVM.AgentData.wCName : UcAgentVM.AgentData.wEName;

                var _self = this.RelatePersonLst.FirstOrDefault(item => item.wIsSelf == "Y" && item.wVIPPersonRid == item.wVIPPersonRefRid);
                if (_self == null) {
                    _self = new GetVIPPersonShipLstResult {
                        wVIPPersonRid = this.__vipPersonRid,
                        wVIPPersonRefRid = this.__vipPersonRid,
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

        public void UpdateToRelateAgent() {
            var _self = this.RelatePersonLst.FirstOrDefault(item => item.wIsSelf == "Y" && item.wVIPPersonRid == item.wVIPPersonRefRid);
            if (_self != null) {
                _self.wVIPPersonRid = this.__vipPersonRid;
                _self.wVIPPersonRefRid = this.__vipPersonRid;
                _self.wPersonName = this.PersonName;
            }
        }

        private void UpdateVIPPersonData(GetVIPPersonLstResult result) {
            this.UcAgentVM.IncludeTerminate = "Y";
            this.UcAgentVM.wAgentCodeIn = result.wAgentCodeIn;
            this.UcAgentVM.IncludeTerminate = string.Empty;

            if (this.UcAgentVM.AgentData == null) {
                this.UcAgentVM.AgentData = new Base.BaseService.GetAgentByAgentCode_UserControlResult {
                    wAgentCodeIn = result.wAgentCodeIn,
                    wAgentCode_Display = result.wAgentCode_Display,
                };
                this.UcAgentVM.wAgentCName = result.wAgentName;
            }

            this.UcAgentVM.wIsEnabled = result.wIsAuthorizer == 'N';

            // 戶主/幕後老闆身份
            if (!string.IsNullOrWhiteSpace(result.wPersonIdentity) && this.PersonIdentityLst.FirstOrDefault(item => item.Key == result.wPersonIdentity) == null) {
                var _op = this.AuthIdentityLst.FirstOrDefault(item => item.Key == result.wPersonIdentity);
                if (_op != null) {
                    var _lst = this.PersonIdentityLst?.ToList() ?? new List<Option>();
                    _lst.Add(new Option { Key = _op.Key, Title = _op.Title, IsEnabled = false });

                    this.PersonIdentityLst = new ReadOnlyCollection<Option>(_lst);
                }
            }

            // 授權人
            if (!string.IsNullOrWhiteSpace(result.wAuthorizerAgentCodeIn) && this.AuthorizerLst?.FirstOrDefault(item => item.Key == result.wAuthorizerAgentCodeIn) == null) {
                var _lst = this.AuthorizerLst?.ToList() ?? new List<Option>() { new Option { Key = string.Empty, Title = string.Empty, wDescr = string.Empty } };
                _lst.Add(new Option { Key = result.wAuthorizerAgentCodeIn, Title = result.wAuthorizerName, wDescr = result.wAuthorizerIdentity, IsEnabled = false });

                this.AuthorizerLst = new ReadOnlyCollection<Option>(_lst);
            }

            // 關係（普通客戶沒有【不適用】選擇）
            if (result.wRelationship != "000") {
                var _lst = this.RelationshipLst.Where(item => item.Key != "000").ToList();

                this.RelationshipLst = new ReadOnlyCollection<Option>(_lst);
            }

            this.__vipPersonRid = result.RowID;
            this.PersonName = result.wPersonName;
            this.PersonIdentity = result.wPersonIdentity;
            this.Gender = result.wGender;
            this.AuthorizerAgentCodeIn = result.wAuthorizerAgentCodeIn;
            this.AuthorizerIdentity = new Option { Key = result.wAuthorizerIdentity, Title = this.AuthIdentityLst.FirstOrDefault(item => item.Key == result.wAuthorizerIdentity)?.Title };
            this.Relationship = result.wRelationship;
            this.OtherRelationship = result.wOtherRelationship;
            this.BirthDate = result.wBirthDate;
            this.CalendarType = result.wCalendarType;
            this.Birthday = result.wCalendarType != "Lunar" ? new DateTime(result.wYear, result.wMonth, result.wDay) : ChineseCalendar.GetSolarDate(result.wYear, result.wMonth, result.wDay, result.wIsLeapMonth == 'Y');
            this.ContactWay = result.wContactWay;
            this.TelNumber = result.wTelNumber;
            this.WhatsappNumber = result.wWhatsappNumber;
            this.WeChatName = result.wWeChatName;
            this.WeChatNumber = result.wWeChatNumber;
            this.IsWeChatVerify = result.wIsWeChatVerify == 'Y';
            this.IsPresentGift = result.wIsPresentGift == 'Y';
            this.IsAuthorizer = result.wIsAuthorizer == 'Y';
            this.BudgetRatio = result.wBudgetRatio;
            this.VIPPersonStatus = result.wVIPPersonStatus.ToString();
            this.StatusRemark = result.wStatusRemark;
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
                wVIPPersonRid = this.__vipPersonRid,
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
                    if (!string.IsNullOrWhiteSpace(result.wAgentCode_Display)) {
                        var _rp = await Task.Run(() => __repository.GetVIPPersonLstByAgentCode(_rt));
                        if (_rp?.wLst?.Length > 0) {
                            var _group = _rp.wLst.GroupBy(item => new { item.wAgentCodeIn, item.wAgentCode_Display, item.wAgentName }).First();

                            result.wAgentCodeIn = _group.Key.wAgentCodeIn;
                            result.wAgentCode_Display = _group.Key.wAgentCode_Display;
                            result.wAgentName = _group.Key.wAgentName;
                            result.wVIPPersonRefRid = 0;
                            result.PersonProvider = new OptionProvider(_group.Select(item => new Option { KeyID = item.wVIPPersonRid, Title = item.wPersonName }).ToList());
                        } else {
                            _hasError = true;

                            ShowMessage(DialogType.Caution, string.Format(Lang.txtNoVIPPersonOfRelateAgent, result.wAgentCode_Display));
                        }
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
                        result.PersonProvider = null;
                    }
                }

            }

            result.wHasChanged = false;
        }

        private void SetOldPersonResult() {
            __oldVIPPerson = JsonConvert.SerializeObject(this.SetVIPPersonResult(0));
            __oldRelateAgent = JsonConvert.SerializeObject(this.SetVIPPersonShipResult(0));
        }
    }

    public static class PersonValidator {
        private static ValidationResult SetValidationResult(bool isValid) {
            return isValid ? ValidationResult.Success : new ValidationResult(string.Empty);
        }

        // 如果關係是【其他】，那麼【其他關係】不可以為空
        public static ValidationResult ValidateOtherRelationship(PersonDtlViewModel person) {
            bool _isValid = string.IsNullOrWhiteSpace(person.Relationship) || person.Relationship != "999" || (person.Relationship == "999" && !string.IsNullOrWhiteSpace(person.OtherRelationship));

            return SetValidationResult(_isValid);
        }

        // 相關戶口不能有空的Item
        public static ValidationResult ValidateRelateAgentVIPPerson(PersonDtlViewModel person) {
            foreach (var item in person.RelatePersonLst.Where(item => !string.IsNullOrWhiteSpace(item.wAgentCodeIn)).Where(item => item.wIsEdit && !string.IsNullOrWhiteSpace(item.wPersonName)))
                item.SelectedPerson = item.PersonProvider?.OptionLst?.FirstOrDefault(x => x.Title == item.wPersonName);

            bool _isValid = !person.RelatePersonLst.Where(item => !string.IsNullOrWhiteSpace(item.wAgentCodeIn)).Any(item => item.wIsSelf != "Y" && item.wVIPPersonRefRid <= 0);

            return SetValidationResult(_isValid);
        }

        // 相關戶口不能重複
        public static ValidationResult ValidateDuplicateRelateAgent(PersonDtlViewModel person) {
            var _isValid = !person.RelatePersonLst.Where(item => !string.IsNullOrWhiteSpace(item.wAgentCodeIn)).GroupBy(item => item.wVIPPersonRefRid).Any(item => item.Count() > 1);

            return SetValidationResult(_isValid);
        }
    }
}
